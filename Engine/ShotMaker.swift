import Foundation

/// Turns words into shots. The drawing rules read everything first. Apple Intelligence is only asked about words they leave open,
/// and its answer only counts where it can point at those words (design/iphone/smart.js).
enum ShotMaker {
    private struct Part: Encodable {
        var text: String
        var answer: SmartAnswer?
    }

    /// Fast enough to follow the typing. “Cut to” starts a new shot.
    static func shots(from text: String, shape: FrameShape) async -> [Shot] {
        await read(await parts(of: text).map { Part(text: $0) }, shape)
    }

    /// The same with Apple Intelligence, for a pause in the typing. Nil means it had nothing to add.
    static func carefulShots(from text: String, shape: FrameShape) async -> [Shot]? {
        guard SmartReader.isAvailable else { return nil }
        var texts: [String] = [], better = false
        for part in await parts(of: text) {
            let clauses = await Brain.reader.ask([String].self, "clauses", [part]) ?? []
            if clauses.count > 1, let cuts = await SmartReader.cuts(in: clauses), !cuts.isEmpty,
               let shots = await Brain.reader.ask([String].self, "gather", [part, json(cuts)]), shots.count > 1 {
                texts += shots
                better = true
            } else {
                texts.append(part)
            }
        }
        var list: [Part] = []
        for text in texts {
            if Task.isCancelled { return nil }
            var part = Part(text: text)
            if await Brain.reader.ask("unclear", [text]) == "true" { part.answer = await SmartReader.read(text) }
            if part.answer != nil { better = true }
            list.append(part)
        }
        guard better, !Task.isCancelled else { return nil }
        let shots = await read(list, shape)
        return shots.isEmpty ? nil : shots
    }

    /// The changed shot, or nil if nothing in the words was understood.
    static func change(_ shot: Shot, with words: String, shape: FrameShape) async -> Shot? {
        var answer = ""
        if SmartReader.isAvailable, await Brain.reader.ask("unclear", [words, shot.plan]) == "true" {
            let now = await Brain.reader.ask(Facts.self, "facts", [shot.plan, shape.ratio])?.label ?? shot.text
            if let found = await SmartReader.read(words, changing: now) { answer = json(found) }
        }
        guard let plan = await Brain.reader.ask("change", [shot.plan, words, answer, shape.ratio]), !plan.isEmpty else { return nil }
        return shot.changed(to: plan)
    }

    private static func parts(of text: String) async -> [String] {
        await Brain.reader.ask([String].self, "split", [text]) ?? []
    }

    private static func read(_ parts: [Part], _ shape: FrameShape) async -> [Shot] {
        guard !parts.isEmpty else { return [] }
        let plans = await Brain.reader.ask([String].self, "read", [json(parts), shape.ratio]) ?? []
        return plans.compactMap { Shot(plan: $0) }
    }

    static func json<Value: Encodable>(_ value: Value) -> String {
        guard let data = try? JSONEncoder().encode(value) else { return "null" }
        return String(decoding: data, as: UTF8.self)
    }
}

/// What the app says about one shot.
struct Facts: Decodable {
    var text = ""
    var seconds = 4.0
    /// Its framing and camera move in a few words.
    var saying = ""
    var label = ""
    var asked: [String] = []
    var missed = ""
    var guess = ""
    var ai: [String] = []
}

/// Suggestions from film theory, only when the person switched them on.
struct Advice: Decodable {
    struct Meaning: Decodable, Hashable { var name: String, say: String }
    struct Idea: Decodable, Hashable { var key: String, name: String, why: String, by: String, next: String }
    var says: [Meaning]
    var feels: [String]
    var now: String
    var ideas: [Idea]
}

/// The same for a whole storyboard.
struct Tip: Decodable, Hashable, Identifiable {
    var id: String, name: String, by: String, why: String, doing: String
}
