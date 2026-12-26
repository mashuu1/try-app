import AVFoundation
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

    private func reference() throws -> Reference {
        let url = try XCTUnwrap(Bundle(for: EngineTests.self).url(forResource: "reference", withExtension: "json"))
        return try JSONDecoder().decode(Reference.self, from: Data(contentsOf: url))
    }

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

    func testAIOnlyFillsGaps() {
        var smart = Reading()
        smart.move = .pullOut; smart.feel = .handheld; smart.sizes = [4, 4]
        let (reading, notes) = ShotMaker.fillGaps(in: ShotReader.read("push in, make it feel nervous"), with: smart)
        XCTAssertEqual(reading.move, .pushIn)
        XCTAssertEqual(reading.feel, .handheld)
        XCTAssertEqual(notes, ["close-up", "handheld"])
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
