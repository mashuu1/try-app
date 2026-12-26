import AVFoundation
import simd
import UIKit
import XCTest
@testable import ShotVisualizer

/// Compares the Swift engine with results saved from the tested browser prototype.
final class EngineTests: XCTestCase {
    struct Reference: Decodable {
        struct Frame: Decodable { let u: Double, pos: [Double], f: [Double], up: [Double], fov: Double, person: [Double], moving: Bool }
        struct Expected: Decodable {
            let from: Int, to: Int, move: String, seconds: Double, angle: String, side: String, action: String, feel: String, people: Int
            let guesses: [String], leftOut: [String], cannot: String?, frames: [Frame], how: [String]
        }
        struct Read: Decodable { let text: String, shot: Expected }
        struct Change: Decodable { let text: String, change: String, changed: Bool, shot: Expected }
        struct Split: Decodable { let text: String, parts: [String] }
        let reads: [Read], changes: [Change], splits: [Split]
    }

    /// Descriptions with right and wrong answers from Apple Intelligence, so its real model isn't needed here.
    struct Understanding: Decodable {
        struct Expected: Decodable {
            let from: Int, to: Int, move: String, seconds: Double, angle: String, side: String, action: String, feel: String, people: Int
            let guesses: [String], leftOut: [String], cannot: String?, understood: [String]
        }
        struct Read: Decodable { let text: String, answer: SmartAnswer, shot: Expected }
        struct Change: Decodable { let text: String, change: String, answer: SmartAnswer, shot: Expected? }
        struct Scene: Decodable { let text: String, clauses: [String], cuts: Set<Int>, shots: [String] }
        let reads: [Read], changes: [Change], scenes: [Scene]
    }

    private func load<T: Decodable>(_ type: T.Type, from name: String) throws -> T {
        let url = try XCTUnwrap(Bundle(for: EngineTests.self).url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(type, from: Data(contentsOf: url))
    }

    private func reference() throws -> Reference { try load(Reference.self, from: "reference") }
    private func understanding() throws -> Understanding { try load(Understanding.self, from: "understanding") }

    private func compare(_ s: Shot, _ e: Reference.Expected, _ name: String) {
        XCTAssertEqual([s.from.rawValue, s.to.rawValue, s.people], [e.from, e.to, e.people], name)
        XCTAssertEqual([s.move.rawValue, s.angle.rawValue, s.side.rawValue, s.action.rawValue, s.feel.rawValue], [e.move, e.angle, e.side, e.action, e.feel], name)
        XCTAssertEqual(s.seconds, e.seconds, accuracy: 1e-6, name)
        XCTAssertEqual(s.guesses, e.guesses, name)
        XCTAssertEqual(s.leftOut.map(\.rawValue), e.leftOut, name)
        XCTAssertEqual(s.cannotDraw, e.cannot, name)
        XCTAssertEqual(s.instructions(shape: .horizontal), e.how, name)
        for frame in e.frames {
            let c = s.camera(at: frame.u), p = s.person(at: frame.u)
            let got = [c.position.x, c.position.y, c.position.z, c.forward.x, c.forward.y, c.forward.z, c.up.x, c.up.y, c.up.z, c.fov, p.x, p.z, p.heading]
            for (a, b) in zip(got, frame.pos + frame.f + frame.up + [frame.fov] + frame.person) {
                XCTAssertEqual(a, b, accuracy: 1e-5, "\(name) at \(frame.u)")
            }
            XCTAssertEqual(p.moving, frame.moving, name)
        }
    }

    private func compare(_ s: Shot, _ e: Understanding.Expected, _ name: String) {
        XCTAssertEqual([s.from.rawValue, s.to.rawValue, s.people], [e.from, e.to, e.people], name)
        XCTAssertEqual([s.move.rawValue, s.angle.rawValue, s.side.rawValue, s.action.rawValue, s.feel.rawValue], [e.move, e.angle, e.side, e.action, e.feel], name)
        XCTAssertEqual(s.seconds, e.seconds, accuracy: 1e-6, name)
        XCTAssertEqual(s.guesses, e.guesses, name)
        XCTAssertEqual(s.leftOut.map(\.rawValue), e.leftOut, name)
        XCTAssertEqual(s.cannotDraw, e.cannot, name)
        XCTAssertEqual(s.readByAI, e.understood, name)
    }

    func testReadingMatchesPrototype() throws {
        for item in try reference().reads { compare(ShotReader.makeShot(item.text), item.shot, item.text) }
    }

    func testCorrectionsMatchPrototype() throws {
        for item in try reference().changes {
            var shot = ShotReader.makeShot(item.text)
            XCTAssertEqual(ShotReader.change(&shot, with: item.change), item.changed, "\(item.text) + \(item.change)")
            compare(shot, item.shot, "\(item.text) + \(item.change)")
        }
    }

    func testSplittingMatchesPrototype() throws {
        for item in try reference().splits { XCTAssertEqual(ShotReader.split(item.text), item.parts) }
    }

    func testOneSecondIsSingular() {
        let shot = ShotReader.makeShot("push in for 1 second")
        XCTAssertTrue(shot.instructions(shape: .horizontal)[1].hasSuffix("over 1 second."))
    }

    func testSaysWhenWordsAreMissed() {
        func missed(_ text: String) -> String? { ShotReader.missed(ShotReader.makeShot(text)) }
        XCTAssertEqual(missed("banana")?.contains("any film words"), true)
        XCTAssertEqual(missed("she sits")?.contains("camera move or framing"), true)
        XCTAssertNil(missed("wide shot"))
        XCTAssertNil(missed("continuous shot from different angles"))
        var shot = ShotReader.makeShot("banana")
        XCTAssertTrue(ShotReader.change(&shot, with: "push in"))
        XCTAssertNil(ShotReader.missed(shot))
    }

    func testFilmTermsWinAndAIDecidesTheRest() throws {
        for item in try understanding().reads { compare(ShotMaker.makeShot(item.text, answer: item.answer), item.shot, item.text) }
    }

    func testAIReadsCorrections() throws {
        for item in try understanding().changes {
            let name = "\(item.text) + \(item.change)", shot = ShotMaker.makeShot(item.text, answer: SmartAnswer())
            let changed = ShotMaker.change(shot, with: item.change, answer: item.answer)
            XCTAssertEqual(changed == nil, item.shot == nil, name)
            if let changed, let expected = item.shot { compare(changed, expected, name) }
        }
        XCTAssertTrue(ShotMaker.isSimple("A bit slower, 5 seconds"))
        XCTAssertFalse(ShotMaker.isSimple("Make it feel nervous"))
    }

    func testScenesAreSplitIntoShots() throws {
        for item in try understanding().scenes {
            let clauses = ShotMaker.clauses(of: item.text)
            XCTAssertEqual(clauses.map { String(item.text[$0]) }, item.clauses, item.text)
            XCTAssertEqual(ShotMaker.join(clauses, of: item.text, cuts: item.cuts), item.shots, item.text)
        }
    }

    func testOrderToShootIsReworded() {
        XCTAssertEqual(SmartReader.forModel("Shoot him from behind"), "film him from behind")
        XCTAssertEqual(SmartReader.forModel("A long shot from the roof"), "A long shot from the roof")
    }

    func testWalkingAwayIsSeenFromBehind() {
        let shot = ShotReader.makeShot("Full body from behind, she walks away")
        func distance(_ u: Double) -> Double {
            let camera = shot.camera(at: u).position, person = shot.person(at: u)
            return hypot(camera.x - person.x, camera.z - person.z)
        }
        XCTAssertGreaterThan(distance(1), distance(0) + 3)
    }

    /// Follows the middle of the body for the whole shot, in both picture shapes.
    func testWalkersStayInThePicture() {
        let moves = CameraMove.allCases.filter { !$0.isTilt }
        let actions: [PersonAction] = [.walksForward, .walksToward, .walksAway, .runsForward, .runsToward, .runsAway]
        for shape in FrameShape.allCases {
            for move in moves {
                for side in ViewSide.allCases {
                    for action in actions {
                        // Someone who walks past a camera that doesn't move leaves the picture.
                        let passes = move == .still && (side == .left || side == .right) && !action.goesToward
                        if passes { continue }
                        var shot = Shot(from: .medium, to: .medium, move: move, side: side, action: action)
                        shot.tidy()
                        for step in 0...10 {
                            let u = Double(step) / 10
                            let camera = shot.camera(at: u, ratio: shape.ratio), person = shot.person(at: u, ratio: shape.ratio)
                            let toBody = Vec(person.x, 1.3, person.z) - camera.position
                            let depth = simd_dot(toBody, camera.forward), across = abs(simd_dot(toBody, camera.right))
                            let edge = depth * tan(camera.fov / 2) * shape.ratio
                            let name = "\(shape.rawValue), \(shot.summary) at \(u)"
                            XCTAssertGreaterThan(depth, 0, name)
                            XCTAssertLessThanOrEqual(across, edge, name)
                        }
                    }
                }
            }
        }
    }

    @MainActor func testProjectsSurviveRestart() throws {
        let file = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + ".json")
        let store = ProjectStore(file: file)
        store.projects = [Project(name: "Test", shots: [ShotReader.makeShot("wide, she sits")])]
        XCTAssertEqual(ProjectStore(file: file).projects, store.projects)
        try Data("broken".utf8).write(to: file)
        let recovered = ProjectStore(file: file)
        XCTAssertTrue(recovered.projects.isEmpty)
        XCTAssertNotNil(recovered.problem)
    }

    @MainActor func testVideoIsMade() async throws {
        var shot = ShotReader.makeShot("wide, push in")
        shot.seconds = 1
        let url = try await VideoMaker.make(Project(name: "A/B: test", shots: [shot]), framesPerSecond: 12) { _ in }
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        XCTAssertEqual(duration, 2, accuracy: 0.2)
        let tracks = try await asset.loadTracks(withMediaType: .video)
        XCTAssertEqual(tracks.count, 1)
        // Saved with the test results, so the look can be checked without an iPhone.
        let image = try await AVAssetImageGenerator(asset: asset).image(at: CMTime(value: 1, timescale: 2)).image
        let attachment = XCTAttachment(image: UIImage(cgImage: image))
        attachment.name = "video-frame"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
