import Foundation
#if canImport(FoundationModels)
import FoundationModels

/// "not stated" lets the model leave a choice open instead of inventing one.
@available(iOS 26.0, *)
@Generable(description: "Filming choices stated in one shot description")
struct SmartReading {
    @Guide(description: "Framing at the start of the shot", .anyOf(["not stated", "extreme wide", "wide", "full body", "medium", "close-up", "extreme close-up"]))
    var startFraming: String
    @Guide(description: "Framing at the end of the shot", .anyOf(["not stated", "extreme wide", "wide", "full body", "medium", "close-up", "extreme close-up"]))
    var endFraming: String
    @Guide(description: "How the camera moves", .anyOf(["not stated", "static", "push in", "pull out", "zoom in", "zoom out", "pan left", "pan right", "tilt up", "tilt down", "slide left", "slide right", "orbit left", "orbit right", "follow", "rise", "lower"]))
    var cameraMove: String
    @Guide(description: "Camera angle", .anyOf(["not stated", "eye level", "low", "high", "overhead"]))
    var angle: String
    @Guide(description: "Where the camera is, relative to the person", .anyOf(["not stated", "front", "behind", "left side", "right side", "over the shoulder"]))
    var side: String
    @Guide(description: "What the person does", .anyOf(["not stated", "stands", "walks in", "walks forward", "walks toward camera", "walks away", "runs in", "runs forward", "runs toward camera", "runs away", "turns around", "sits", "waves", "jumps"]))
    var action: String
    @Guide(description: "Camera feel", .anyOf(["not stated", "smooth", "handheld"]))
    var feel: String
    @Guide(description: "Length in seconds, or 0 if not stated", .range(0...30))
    var seconds: Int
}
#endif

/// Uses Apple Intelligence on the phone when it is available. Nothing is sent to a server.
enum SmartReader {
    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) { return SystemLanguageModel.default.isAvailable }
        #endif
        return false
    }

    /// Returns nil if the model is unavailable or can't answer, so the fixed rules are used alone.
    static func read(_ text: String) async -> Reading? {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, *), SystemLanguageModel.default.isAvailable else { return nil }
        let session = LanguageModelSession(instructions: """
            You read an editor's description of one video shot and record the filming choices it states. \
            Descriptions may be informal. Use "not stated" for anything the editor did not say or clearly imply. Never invent a choice.
            """)
        guard let answer = try? await session.respond(to: text, generating: SmartReading.self).content else { return nil }
        var r = Reading()
        r.sizes = [answer.startFraming, answer.endFraming].compactMap { label in
            Framing.allCases.first { $0.label == label }?.rawValue
        }
        r.move = CameraMove(rawValue: answer.cameraMove)
        r.angle = CameraAngle(rawValue: answer.angle)
        r.side = ViewSide(rawValue: answer.side)
        r.action = PersonAction(rawValue: answer.action)
        r.feel = CameraFeel(rawValue: answer.feel)
        r.seconds = answer.seconds > 0 ? Double(answer.seconds) : nil
        return r
        #else
        return nil
        #endif
    }
}

enum ShotMaker {
    static func shots(from text: String) async -> [Shot] {
        var result: [Shot] = []
        for part in ShotReader.split(text) {
            let rules = ShotReader.read(part)
            if let smart = await SmartReader.read(part) {
                let (reading, notes) = fillGaps(in: rules, with: smart)
                var shot = ShotReader.makeShot(part, reading: reading)
                shot.readByAI = notes
                result.append(shot)
            } else {
                result.append(ShotReader.makeShot(part, reading: rules))
            }
        }
        return result
    }

    /// Tries the fixed rules first, then Apple Intelligence for wording they don't know.
    static func change(_ shot: Shot, with text: String) async -> Shot? {
        var copy = shot
        if ShotReader.change(&copy, with: text) { return copy }
        guard let smart = await SmartReader.read(text) else { return nil }
        return ShotReader.change(&copy, with: text, reading: smart) ? copy : nil
    }

    /// Clear filming words always win. AI only fills in what they left open, and each addition is listed.
    static func fillGaps(in rules: Reading, with smart: Reading) -> (Reading, [String]) {
        var r = rules, notes: [String] = []
        if r.sizes.isEmpty, !smart.sizes.isEmpty {
            r.sizes = smart.sizes
            notes.append(Set(smart.sizes).count > 1
                ? smart.sizes.map { Framing.clamped($0).label }.joined(separator: " to ")
                : Framing.clamped(smart.sizes[0]).label)
        }
        if r.move == nil, let v = smart.move { r.move = v; notes.append(v.rawValue) }
        if r.angle == nil, let v = smart.angle { r.angle = v; notes.append(v == .eyeLevel ? v.rawValue : v.rawValue + " angle") }
        if r.side == nil, let v = smart.side { r.side = v; if v != .front { notes.append(v.rawValue) } }
        if r.action == nil, let v = smart.action { r.action = v; notes.append(v.rawValue) }
        if r.feel == nil, let v = smart.feel { r.feel = v; notes.append(v.rawValue) }
        if r.seconds == nil, let v = smart.seconds { r.seconds = v; notes.append("\(Int(v)) seconds") }
        return (r, notes)
    }
}
