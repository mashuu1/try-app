import AVFoundation
import SwiftUI
import UIKit
import XCTest
@testable import DRaft

/// Compares the iPhone with results saved from the clickable design (design/tests/iphone/expected.py).
final class EngineTests: XCTestCase {
    struct Expected: Decodable {
        struct Part: Decodable {
            var label: String, seconds: Double, saying: String, missed: String, guess: String, asked: [String], ai: [String]
            var left: String, how: [String]
        }
        struct Read: Decodable { var text: String, ratio: Double, parts: [Part] }
        struct Drawing: Decodable {
            var text: String, kind: String, ratio: Double, moment: Double, arrows: Bool, width: Int, height: Int
            var count: Int, sum: Double, texts: [String], pages: Int
        }
        struct Picture: Decodable {
            var text: String, kind: String, ratio: Double, moment: Double, arrows: Bool, width: Int, height: Int
            var detail: Double, across: Int, down: Int, green: String
        }
        struct Answer: Decodable { var text: String, answer: SmartAnswer, unclear: Bool, part: Part }
        struct Change: Decodable { var text: String, change: String, answer: SmartAnswer, part: Part? }
        struct Scene: Decodable { var text: String, clauses: [String], cuts: [Int], shots: [String] }
        struct Review: Decodable { var text: String, tips: [String], solved: [Int], says: [String], ideas: [String] }
        var reads: [Read], drawings: [Drawing], pictures: [Picture], answers: [Answer], changes: [Change], scenes: [Scene], review: Review
    }

    private struct Part: Encodable { var text: String, answer: SmartAnswer? }

    private static let expected: Expected? = {
        guard let file = Bundle(for: EngineTests.self).url(forResource: "expected", withExtension: "json"), let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(Expected.self, from: data)
    }()

    private func expected() throws -> Expected { try XCTUnwrap(EngineTests.expected, "expected.json could not be read") }

    /// At most this many mistakes of one kind are listed, so the first ones can be read.
    private func report(_ problems: [String], of count: Int, _ what: String) {
        XCTAssertGreaterThan(count, 0, what)
        if !problems.isEmpty { XCTFail("\(problems.count) of \(count) \(what): " + problems.prefix(6).joined(separator: " ## ")) }
    }

    private func check(_ plan: String, _ ratio: Double, _ want: Expected.Part) async -> String? {
        guard let facts = await Brain.reader.ask(Facts.self, "facts", [plan, ratio]) else { return "no facts" }
        let left = await Brain.reader.ask("left", [plan, ratio])
        let how = await Brain.reader.ask([String].self, "how", [plan, ratio])
        if facts.label != want.label { return "\(facts.label) instead of \(want.label)" }
        if abs(facts.seconds - want.seconds) > 0.001 { return "\(facts.seconds) seconds instead of \(want.seconds)" }
        if [facts.saying, facts.missed, facts.guess] != [want.saying, want.missed, want.guess] { return "says \(facts.saying), \(facts.missed), \(facts.guess)" }
        if facts.ai != want.ai || facts.asked != want.asked { return "read \(facts.ai) \(facts.asked) instead of \(want.ai) \(want.asked)" }
        if left != want.left { return "left out \(left ?? "nothing") instead of \(want.left)" }
        if how != want.how { return "directions \(how ?? [])" }
        return nil
    }

    // MARK: Words

    func testReadingsMatchTheDesign() async throws {
        let list = try expected().reads
        var problems: [String] = []
        for item in list {
            let shots = await ShotMaker.shots(from: item.text, shape: item.ratio > 1 ? .horizontal : .vertical)
            guard shots.count == item.parts.count else {
                problems.append("\(item.text): \(shots.count) shots instead of \(item.parts.count)")
                continue
            }
            for (shot, part) in zip(shots, item.parts) {
                if let problem = await check(shot.plan, item.ratio, part) { problems.append("\(item.text): \(problem)") }
            }
        }
        report(problems, of: list.count, "descriptions are read differently")
    }

    func testAppleIntelligenceAnswers() async throws {
        let all = try expected()
        var problems: [String] = []
        for item in all.answers {
            let plans = await Brain.reader.ask([String].self, "read", [ShotMaker.json([Part(text: item.text, answer: item.answer)]), 1.7778]) ?? []
            guard let plan = plans.first else {
                problems.append("\(item.text): no shot")
                continue
            }
            if let problem = await check(plan, 1.7778, item.part) { problems.append("\(item.text): \(problem)") }
            let unclear = await Brain.reader.ask("unclear", [item.text]) == "true"
            if unclear != item.unclear { problems.append("\(item.text): unclear is \(unclear)") }
        }
        for item in all.changes {
            let plans = await Brain.reader.ask([String].self, "read", [ShotMaker.json([Part(text: item.text, answer: nil)]), 1.7778]) ?? []
            let plan = await Brain.reader.ask("change", [plans.first ?? "", item.change, ShotMaker.json(item.answer), 1.7778]) ?? ""
            if let want = item.part {
                if let problem = await check(plan, 1.7778, want) { problems.append("\(item.text) + \(item.change): \(problem)") }
            } else if !plan.isEmpty {
                problems.append("\(item.text) + \(item.change): should change nothing")
            }
        }
        for item in all.scenes {
            let clauses = await Brain.reader.ask([String].self, "clauses", [item.text])
            let shots = await Brain.reader.ask([String].self, "gather", [item.text, ShotMaker.json(item.cuts)])
            if clauses != item.clauses || shots != item.shots { problems.append("\(item.text): \(clauses ?? []) \(shots ?? [])") }
        }
        report(problems, of: all.answers.count + all.changes.count + all.scenes.count, "answers count differently")
    }

    func testChangingAShot() async throws {
        let shots = await ShotMaker.shots(from: "Medium shot, push in, she walks", shape: .horizontal)
        let shot = try XCTUnwrap(shots.first)
        let slower = await ShotMaker.change(shot, with: "slower, from a lower angle", shape: .horizontal)
        let changed = try XCTUnwrap(slower)
        XCTAssertEqual(changed.id, shot.id)
        XCTAssertGreaterThan(changed.seconds, shot.seconds)
        let nothing = await ShotMaker.change(shot, with: "blorp", shape: .horizontal)
        XCTAssertNil(nothing, "A word that means nothing changes nothing")
    }

    func testOrderToShootIsReworded() {
        XCTAssertEqual(SmartReader.forModel("Shoot him from behind"), "film him from behind")
        XCTAssertEqual(SmartReader.forModel("A long shot from the roof"), "A long shot from the roof")
    }

    func testSuggestions() async throws {
        let want = try expected().review
        let shots = await ShotMaker.shots(from: want.text, shape: .horizontal)
        let plans = ShotMaker.json(shots.map(\.plan))
        let tips = await Brain.reader.ask([Tip].self, "review", [plans, "[]", 1.7778])
        XCTAssertEqual(tips?.map(\.id), want.tips)
        struct Solved: Decodable { var from: Int, plan: String }
        for (id, count) in zip(want.tips, want.solved) {
            let solved = await Brain.reader.ask([Solved].self, "solve", [plans, "[]", id, 1.7778])
            XCTAssertEqual(solved?.count, count, id)
            XCTAssertTrue(solved?.allSatisfy { Shot(plan: $0.plan) != nil } ?? false, id)
        }
        let high = await ShotMaker.shots(from: "High angle, she sits alone", shape: .horizontal)
        let advice = await Brain.reader.ask(Advice.self, "advice", [try XCTUnwrap(high.first).plan, 1.7778])
        XCTAssertEqual(advice?.says.map(\.name), want.says)
        XCTAssertEqual(advice?.ideas.map(\.key), want.ideas)
        XCTAssertNotNil(advice?.ideas.first.flatMap { Shot(plan: $0.next) })
    }

    // MARK: Drawings

    private func order(_ text: String, _ kind: String, _ ratio: Double, _ moment: Double, _ arrows: Bool, _ width: Int, _ height: Int, detail: Double = 1) async throws -> Order {
        let shots = await ShotMaker.shots(from: text, shape: ratio > 1 ? .horizontal : .vertical)
        let kinds: [String: Order.Kind] = ["panel": .panel, "moving": .moving, "waiting": .waiting, "greeting": .greeting, "map": .map]
        return Order(kind: try XCTUnwrap(kinds[kind]), plan: try XCTUnwrap(shots.first).plan, width: width, height: height, moment: moment, arrows: arrows, ratio: ratio, detail: CGFloat(detail))
    }

    func testNumbersMatchTheDesign() async throws {
        let list = try expected().drawings
        var problems: [String] = []
        for item in list {
            let wanted = try await order(item.text, item.kind, item.ratio, item.moment, item.arrows, item.width, item.height)
            guard let sketch = await Brain.pen.numbers(wanted) else {
                problems.append("\(item.text) (\(item.kind)): no drawing")
                continue
            }
            let sum = sketch.steps.reduce(0) { abs($1) < 100_000 ? $0 + $1 : $0 }
            // Letters are measured by the iPhone itself, so only their number has to be the same.
            let same = sketch.steps.count == item.count && sketch.texts == item.texts && sketch.pages.count == item.pages && (!item.texts.isEmpty || abs(sum - item.sum) < 0.01)
            if !same { problems.append("\(item.text) (\(item.kind)): \(sketch.steps.count) numbers, sum \(sum) instead of \(item.count), \(item.sum)") }
        }
        report(problems, of: list.count, "drawings have other numbers")
    }

    /// Draws with Core Graphics and compares small squares of 5 by 5 dots with the browser’s picture.
    func testPicturesLookLikeTheDesign() async throws {
        let list = try expected().pictures
        var problems: [String] = []
        for item in list {
            let wanted = try await order(item.text, item.kind, item.ratio, item.moment, item.arrows, item.width, item.height, detail: item.detail)
            let made = await Brain.pen.picture(wanted)
            let picture = try XCTUnwrap(made, item.text)
            let want = [UInt8](try XCTUnwrap(Data(base64Encoded: item.green)))
            let got = try EngineTests.squares(of: picture, across: item.across, down: item.down)
            var sum = 0, far = 0, place = (0, 0), worst = 0
            for i in 0..<min(want.count, got.count) {
                let off = abs(Int(want[i]) - Int(got[i]))
                sum += off
                if off > 40 { far += 1 }
                if off > worst {
                    worst = off
                    place = (i % item.across, i / item.across)
                }
            }
            let mean = Double(sum) / Double(max(1, want.count)), share = Double(far) / Double(max(1, want.count)) * 100
            print(String(format: "picture %@ (%@): mean %.2f, far %.2f%%, worst %d", item.text, item.kind, mean, share, worst))
            if mean > 1.2 || share > 0.6 || want.count != got.count {
                problems.append(String(format: "%@ (%@): mean %.2f, far off %.2f%%, worst %d at %d,%d", item.text, item.kind, mean, share, worst, place.0, place.1))
                let attachment = XCTAttachment(image: UIImage(cgImage: picture))
                attachment.name = "differs-\(item.kind)-\(item.text.prefix(30))"
                attachment.lifetime = .keepAlways
                add(attachment)
            }
        }
        report(problems, of: list.count, "pictures look different")
    }

    /// The average green of every square, on white paper. Green shows black lines and red arrows.
    private static func squares(of picture: CGImage, across: Int, down: Int) throws -> [UInt8] {
        let data = try XCTUnwrap(picture.dataProvider?.data) as Data
        let row = picture.bytesPerRow
        XCTAssertGreaterThanOrEqual(picture.width, across * 5)
        XCTAssertGreaterThanOrEqual(picture.height, down * 5)
        guard picture.width >= across * 5, picture.height >= down * 5 else { return [] }
        return data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) -> [UInt8] in
            var out: [UInt8] = []
            for y in 0..<down {
                for x in 0..<across {
                    var sum = 0
                    for j in 0..<5 {
                        for i in 0..<5 {
                            let at = (y * 5 + j) * row + (x * 5 + i) * 4
                            sum += Int(bytes[at + 1]) + 255 - Int(bytes[at + 3])
                        }
                    }
                    out.append(UInt8(min(255, (sum + 12) / 25)))
                }
            }
            return out
        }
    }

    /// Sixty pictures a second leave 16 milliseconds for each.
    func testSpeed() async throws {
        // An iPhone runs the rules without the shortcuts that a Mac may take. The build tries it both ways.
        let how = ProcessInfo.processInfo.environment["JSC_useJIT"] == "0" ? "without shortcuts" : "with shortcuts"
        for (name, text) in [("one person", "Medium shot, push in, she walks"), ("a crowd", "Wide shot, a crowd in the street at night, pan right")] {
            let shots = await ShotMaker.shots(from: text, shape: .horizontal)
            let plan = try XCTUnwrap(shots.first).plan
            func frame(_ i: Int) -> Order { Order(kind: .moving, plan: plan, width: 1102, height: 620, moment: Double(i) / 30, detail: 1.2) }
            let begin = Date()
            for i in 0..<30 { _ = await Brain.pen.numbers(frame(i)) }
            let middle = Date()
            for i in 0..<30 { _ = await Brain.pen.picture(frame(i)) }
            let rules = middle.timeIntervalSince(begin) / 30 * 1000, all = Date().timeIntervalSince(middle) / 30 * 1000
            print(String(format: "speed: %@, %@: %.1f ms for the rules, %.1f ms with the drawing", name, how, rules, all))
        }
    }

    func testLettersAndIcons() throws {
        XCTAssertEqual(UIFont(name: "AlloVariable-Regular", size: 20)?.familyName.isEmpty, false, "The font is missing")
        XCTAssertNotNil(UIFont(name: "Allo-Oblique", size: 20))
        let light = Lettering.shared.outline("Rough draft", weight: 250, size: 40).width, heavy = Lettering.shared.outline("Rough draft", weight: 850, size: 40).width
        XCTAssertGreaterThan(heavy, light * 1.03, "The font has only one weight")
        XCTAssertGreaterThan(Art.all.icons.count, 25)
        XCTAssertEqual(Art.all.letters.count, 5)
        XCTAssertFalse(Path(points: Art.all.name.cut).isEmpty)
    }

    // MARK: Projects

    @MainActor func testProjectsSurviveRestart() async throws {
        let file = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + ".json")
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "test-" + UUID().uuidString))
        let store = Store(file: file, defaults: defaults)
        XCTAssertEqual(store.step, -1, "The first start begins with the opening")
        await store.addExamples()
        XCTAssertEqual(store.projects.map(\.shots.count), [6, 3])
        store.create("My film")
        let shots = await ShotMaker.shots(from: "Wide shot, she sits. Cut to a close-up", shape: .horizontal)
        store.add(shots)
        store.choices.name = "Sam"
        store.choices.done = true

        let again = Store(file: file, defaults: defaults)
        XCTAssertEqual(again.projects, store.projects)
        XCTAssertEqual(again.projects.first?.name, "My film")
        XCTAssertEqual(again.projects.first?.shots.count, 2)
        XCTAssertEqual(again.choices, store.choices)
        XCTAssertNil(again.step)
        await again.addExamples()
        XCTAssertEqual(again.projects.count, 3, "The examples only come once")

        try Data("broken".utf8).write(to: file)
        let recovered = Store(file: file, defaults: defaults)
        XCTAssertTrue(recovered.projects.isEmpty)
        XCTAssertNotNil(recovered.message)
    }

    @MainActor func testDeletingAsksFirst() async throws {
        let file = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + ".json")
        let store = Store(file: file, defaults: try XCTUnwrap(UserDefaults(suiteName: "test-" + UUID().uuidString)))
        await store.addExamples()
        let project = store.projects[0]
        store.askToDelete(shot: project.shots[0].id, in: project)
        XCTAssertEqual(store.question?.title, "Delete shot 1?")
        XCTAssertEqual(store.projects[0].shots.count, 6)
        store.question?.yes()
        XCTAssertEqual(store.projects[0].shots.count, 5)
        store.askToDelete(store.projects[0])
        store.question?.yes()
        XCTAssertEqual(store.projects.count, 1)
        store.askToStartOver()
        store.question?.yes()
        XCTAssertTrue(store.projects.isEmpty)
        XCTAssertEqual(store.step, -1)
        XCTAssertEqual(store.choices, Choices())
    }

    // MARK: The video

    @MainActor func testVideoIsMade() async throws {
        for shape in FrameShape.allCases {
            var shots = await ShotMaker.shots(from: "Wide shot, push in, she waves", shape: shape)
            XCTAssertEqual(shots.count, 1)
            shots[0].seconds = 1
            let url = try await VideoMaker.make(Project(name: "A/B: test", shape: shape, shots: shots), from: "Sam", framesPerSecond: 12) { _ in }
            let asset = AVURLAsset(url: url)
            let duration = try await asset.load(.duration).seconds
            XCTAssertEqual(duration, 2, accuracy: 0.2)
            let tracks = try await asset.loadTracks(withMediaType: .video)
            XCTAssertEqual(tracks.count, 1)
            // Saved with the test results, so the look can be checked without an iPhone.
            let image = try await AVAssetImageGenerator(asset: asset).image(at: CMTime(value: 1, timescale: 2)).image
            let attachment = XCTAttachment(image: UIImage(cgImage: image))
            attachment.name = "video-frame-\(shape.rawValue)"
            attachment.lifetime = .keepAlways
            add(attachment)
            // The preview has a drawing on it.
            let area = VideoPage.film(shape)
            let film = try XCTUnwrap(image.cropping(to: CGRect(x: area.minX * 2 + 4, y: area.minY * 2 + 4, width: area.width * 2 - 8, height: area.height * 2 - 8)))
            XCTAssertGreaterThan(try EngineTests.ink(of: film), 0.002, "The \(shape.rawValue) preview in the video is empty")
        }
    }

    /// The share of dark dots.
    private static func ink(of picture: CGImage) throws -> Double {
        let width = 200, height = 200
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue))
        context.draw(picture, in: CGRect(x: 0, y: 0, width: width, height: height))
        let bytes = try XCTUnwrap(context.data).assumingMemoryBound(to: UInt8.self)
        var dark = 0
        for i in 0..<width * height where bytes[i] < 110 { dark += 1 }
        return Double(dark) / Double(width * height)
    }
}
