import Foundation
#if canImport(FoundationModels)
import FoundationModels

/// Each choice comes after the words that state it. The model has to find those words first, and a choice without real words is ignored.
@available(iOS 26.0, *)
@Generable(description: "The filming choices in a description of one shot")
struct SmartReading {
    @Guide(description: "Words copied from the description that say how the camera moves, or empty")
    var moveWords: String
    @Guide(description: "How the camera moves", .anyOf(["not stated", "static", "push in", "pull out", "zoom in", "zoom out", "pan left", "pan right", "tilt up", "tilt down", "slide left", "slide right", "orbit left", "orbit right", "follow", "rise", "lower", "something else"]))
    var move: String
    @Guide(description: "Words copied from the description that say how slow or fast it goes, or empty")
    var speedWords: String
    @Guide(description: "Speed of the shot", .anyOf(["not stated", "slow", "fast"]))
    var speed: String
    @Guide(description: "Words copied from the description that say how shaky or steady the camera is, or empty")
    var feelWords: String
    @Guide(description: "Feel of the camera", .anyOf(["not stated", "smooth", "handheld"]))
    var feel: String
    @Guide(description: "Words copied from the description that say how close or far the view is, or empty")
    var framingWords: String
    @Guide(description: "View when the shot starts", .anyOf(["not stated", "extreme wide", "wide", "full body", "medium", "close-up", "extreme close-up"]))
    var startFraming: String
    @Guide(description: "View when the shot ends", .anyOf(["not stated", "extreme wide", "wide", "full body", "medium", "close-up", "extreme close-up"]))
    var endFraming: String
    @Guide(description: "Words copied from the description that say how high or low the camera is, or empty")
    var angleWords: String
    @Guide(description: "Camera angle", .anyOf(["not stated", "eye level", "low", "high", "overhead"]))
    var angle: String
    @Guide(description: "Words copied from the description that say on which side of the person the camera is, or empty")
    var sideWords: String
    @Guide(description: "Side the person is filmed from", .anyOf(["not stated", "front", "behind", "left side", "right side", "over the shoulder"]))
    var side: String
    @Guide(description: "Words copied from the description that say what the person does, or empty")
    var actionWords: String
    @Guide(description: "What the person does", .anyOf(["not stated", "stands", "walks in", "walks forward", "walks toward camera", "walks away", "runs in", "runs forward", "runs toward camera", "runs away", "turns around", "sits", "stands up", "kneels", "lies down", "falls", "waves", "jumps", "dances", "points", "looks up", "looks down", "laughs", "cries", "talks", "drinks", "eats", "reads", "writes", "sleeps", "something else"]))
    var action: String
    @Guide(description: "Words copied from the description that say who is in the shot, or empty")
    var peopleWords: String
    @Guide(description: "How many people are in the shot, or 0 if not stated", .range(0...20))
    var people: Int
    @Guide(description: "Length of the shot in seconds, or 0 if not stated", .range(0...30))
    var seconds: Int
}

@available(iOS 26.0, *)
@Generable(description: "Which parts of a scene start a new shot")
struct SmartSplit {
    @Guide(description: "One entry for every numbered part, in the same order", .maximumCount(20))
    var parts: [SmartPart]
}

@available(iOS 26.0, *)
@Generable(description: "One numbered part of the scene")
struct SmartPart {
    @Guide(description: "Number of the part", .range(1...20))
    var number: Int
    @Guide(description: "What the camera shows in this part, in a few words")
    var shows: String
    @Guide(description: "True if this part cuts to a new shot, false if the shot before it goes on")
    var isNewShot: Bool
}
#endif

/// The model's answer in plain values. The drawing rules decide what of it counts (design/iphone/smart.js), so that part is tested without the model.
struct SmartAnswer: Codable {
    var moveWords = "", move = ""
    var speedWords = "", speed = ""
    var feelWords = "", feel = ""
    var framingWords = "", start = "", end = ""
    var angleWords = "", angle = ""
    var sideWords = "", side = ""
    var actionWords = "", action = ""
    var peopleWords = "", people = 0
    var seconds = 0
}

/// Uses Apple Intelligence on the phone when it is available. Nothing is sent to a server.
/// The functions return nil if the model is missing, refuses or fails, so the fixed rules take over.
enum SmartReader {
    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) { return SystemLanguageModel.default.isAvailable }
        #endif
        return false
    }

    private static let readingRules = """
        You are an experienced camera operator. A video editor describes one shot in everyday words. Record the filming choices those words state.
        For each choice, first copy the words that state it, then pick the closest option. If no words state it, leave the words empty and pick "not stated". Never guess.

        push in: the camera gets closer. pull out: the camera backs away. pan: the camera turns to the left or right. tilt: the camera turns up or down, for example from shoes to face. slide: the camera moves sideways. orbit: the camera goes around the person. follow: the camera travels along with the person. rise and lower: the whole camera goes up or down. static: the camera stays where it is.
        low: the camera looks up from below. high: the camera looks down. overhead: the camera looks straight down.

        Examples:
        "We drift closer to the old man" states push in with the words "drift closer".
        "He looks so small from up there" states a high angle with the words "from up there".
        "She rushes out the door" states runs away with the words "rushes out the door".
        "A long road beside a high wall" states nothing, because it only describes the place.
        """
    private static let changeRules = "The shot already exists. Record only what the editor wants to be different."
    private static let cutRules = """
        You are an experienced film editor. A person describes a scene in numbered parts. Decide for each part whether it cuts to a new shot.
        It is a new shot if we suddenly see another place, another person, another view or a later moment.
        It is the same shot if the camera keeps filming, for example when the camera starts to move or the person does the next thing.

        Example: "1. A man reads a newspaper. 2. The camera moves closer. 3. A train arrives." Part 2 goes on with the shot, part 3 is a new shot.
        """

    /// Loads the model while the editor is still typing, so the first answer comes sooner.
    @MainActor static func prepare() {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), isAvailable {
            let session = LanguageModelSession(instructions: readingRules)
            session.prewarm()
            warm = session
        }
        #endif
    }
    /// The model is loaded for this session, so it has to stay around.
    @MainActor private static var warm: AnyObject?

    /// `shot` describes the shot as it is now, when the words change one.
    static func read(_ text: String, changing shot: String? = nil) async -> SmartAnswer? {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, *), isAvailable else { return nil }
        var rules = readingRules, prompt = "The shot: " + forModel(text)
        if let shot {
            rules += "\n\n" + changeRules
            prompt = "The shot now: \(shot)\nThe change: " + forModel(text)
        }
        let session = LanguageModelSession(instructions: rules)
        // Greedy means the same words always give the same shot.
        let options = GenerationOptions(sampling: .greedy)
        guard let a = try? await session.respond(to: prompt, generating: SmartReading.self, options: options).content else { return nil }
        return SmartAnswer(
            moveWords: a.moveWords, move: a.move,
            speedWords: a.speedWords, speed: a.speed,
            feelWords: a.feelWords, feel: a.feel,
            framingWords: a.framingWords, start: a.startFraming, end: a.endFraming,
            angleWords: a.angleWords, angle: a.angle,
            sideWords: a.sideWords, side: a.side,
            actionWords: a.actionWords, action: a.action,
            peopleWords: a.peopleWords, people: a.people,
            seconds: a.seconds
        )
        #else
        return nil
        #endif
    }

    /// Positions of the parts that start a new shot.
    static func cuts(in clauses: [String]) async -> [Int]? {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, *), isAvailable else { return nil }
        var found: Set<Int> = [], first = 0
        // A long scene is read in pieces that share one clause, because the model can only hold a few pages.
        while first < clauses.count - 1 {
            let piece = clauses[first..<min(first + 16, clauses.count)]
            let list = piece.enumerated().map { "\($0.offset + 1). \(forModel($0.element))" }.joined(separator: "\n")
            let session = LanguageModelSession(instructions: cutRules)
            let options = GenerationOptions(sampling: .greedy)
            guard let answer = try? await session.respond(to: list, generating: SmartSplit.self, options: options).content else { return nil }
            for part in answer.parts where part.isNewShot && part.number > 1 && part.number <= piece.count {
                found.insert(first + part.number - 1)
            }
            first += 15
        }
        return found.sorted()
        #else
        return nil
        #endif
    }

    /// "Shoot him from behind" is an order to film, but a safety filter could take it for violence.
    static func forModel(_ text: String) -> String {
        let order = #"(?i)(^\W*|[.,;:!?] |\b(?:we|then|let's|let’s|camera|slowly|i) )shoot(?= (?:her|him|them|it|this|the|from|on|in|at|up|down|with|through|over)\b)"#
        let filmed = #"(?i)(^\W*|[.,;:!?] |\b(?:is|are|be|being|scene) )shot(?= (?:from|on|in|at|with|through|over)\b)"#
        return text.replacingOccurrences(of: order, with: "$1film", options: .regularExpression)
            .replacingOccurrences(of: filmed, with: "$1filmed", options: .regularExpression)
    }
}
