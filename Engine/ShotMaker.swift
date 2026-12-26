import Foundation

/// Turns words into shots. Exact film terms are certain, Apple Intelligence decides the unclear words,
/// and iPhones without it use the fixed rules alone.
enum ShotMaker {
    static func shots(from text: String, progress: @MainActor (String) -> Void = { _ in }) async -> [Shot] {
        let smart = SmartReader.isAvailable
        if smart { await progress("Finding the shots") }
        var parts: [String] = []
        for part in ShotReader.split(text) {
            let found = await split(part)
            parts += found
        }
        var shots: [Shot] = []
        for (i, part) in parts.enumerated() {
            if Task.isCancelled { break }
            if smart { await progress(parts.count == 1 ? "Reading your words" : "Reading shot \(i + 1) of \(parts.count)") }
            if let answer = await SmartReader.read(part) { shots.append(makeShot(part, answer: answer)) }
            else { shots.append(ShotReader.makeShot(part)) }
        }
        return shots
    }

    static func change(_ shot: Shot, with text: String) async -> Shot? {
        if !isSimple(text), let answer = await SmartReader.read(text, changing: shot),
           let changed = change(shot, with: text, answer: answer) { return changed }
        var copy = shot
        guard ShotReader.change(&copy, with: text) else { return nil }
        copy.readByAI = []
        return copy
    }

    // MARK: Everything below works without the model, so it can be tested anywhere.

    static func makeShot(_ text: String, answer: SmartAnswer) -> Shot {
        let (reading, notes) = combine(FilmTerms.read(text), answer, text: text)
        var shot = ShotReader.makeShot(text, reading: reading)
        shot.readByAI = notes
        return shot
    }

    static func change(_ shot: Shot, with text: String, answer: SmartAnswer) -> Shot? {
        // "Closer", "lower" and "slower" are worked out from the shot as it is now, so the model must not set them too.
        var answer = answer
        let s = Search(text: ShotReader.plain(text))
        if s.has(#"\b(?:closer|tighter|wider|further|farther)\b"#) {
            if isSimple(answer.framingWords) { answer.framingWords = "" }
            if isSimple(answer.moveWords) { answer.moveWords = "" }
        }
        if s.has(#"\b(?:lower|higher)\b"#), isSimple(answer.angleWords) { answer.angleWords = "" }
        if s.has(#"\b(?:slower|longer|faster|quicker|shorter)\b"#) { answer.speedWords = ""; answer.seconds = 0 }

        let (reading, notes) = combine(FilmTerms.read(text), answer, text: text, changing: shot)
        var copy = shot
        guard ShotReader.change(&copy, with: text, reading: reading) else { return nil }
        copy.readByAI = notes
        return copy
    }

    /// Exact film terms always win. Apple Intelligence decides the rest, but only where it can point at real words. Each decision is listed.
    static func combine(_ exact: Reading, _ answer: SmartAnswer, text: String, changing shot: Shot? = nil) -> (Reading, [String]) {
        var r = exact, notes: [String] = []
        let said = ShotReader.plain(text), known = Set(words(SmartReader.forModel(text)))

        /// True if the quote is really in the description and has a word that can be about this topic.
        /// With `beyond`, a film term already covers the topic, so the quote has to say more than that.
        func isStated(_ quote: String, _ topic: Topic, beyond filmTerm: Bool = false) -> Bool {
            let list = words(quote)
            guard list.filter({ known.contains($0) }).count * 3 >= list.count * 2 else { return false }
            return list.contains { word in
                if !filmTerm, topicWords[topic]?.contains(word) == true { return true }
                return Int(word) == nil && !topicWords.values.contains { $0.contains(word) }
            }
        }
        func clean(_ quote: String) -> String { quote.trimmingCharacters(in: CharacterSet.letters.union(.decimalDigits).inverted) }
        /// Where the quoted words are in the description, or -1.
        func position(_ quote: String) -> Int {
            guard let range = said.range(of: plainQuote(clean(quote))) else { return -1 }
            return NSRange(range, in: said).location
        }
        func note(_ choice: String, _ quote: String) {
            let shown = clean(quote)
            notes.append(shown.count <= 45 && position(quote) >= 0 ? "\(choice) (“\(shown)”)" : choice)
        }

        if isStated(answer.moveWords, .move, beyond: r.move != nil) {
            if let move = CameraMove(rawValue: answer.move) {
                // "Wide to close-up" can only be a move that gets closer.
                let growth = (r.sizes.last ?? 0) - (r.sizes.first ?? 0)
                let fits = growth == 0 || (move.changesSize && move.goesIn == (growth > 0))
                if r.move == nil, fits {
                    r.move = move
                    r.moveAt = position(answer.moveWords)
                    note(move.rawValue, answer.moveWords)
                } else if r.move == nil, move != .still, !move.changesSize {
                    r.extra.append(move)
                } else if !r.knowsDirection, r.move == move.mirrored, r.move != move {
                    r.move = move
                    note(move.rawValue, answer.moveWords)
                }
            } else if answer.move == SmartAnswer.other, r.move == nil, r.cannotDraw == nil {
                r.cannotDraw = clean(answer.moveWords)
            }
        }

        if isStated(answer.framingWords, .framing, beyond: !r.sizes.isEmpty) {
            (r.start, r.end) = framing(r, answer, sizeAt: r.sizes.isEmpty ? position(answer.framingWords) : r.sizeAt, text: said)
            var names = [r.start, r.end].compactMap { $0 }
            if r.move?.changesSize == false || names.first == names.last { names = Array(names.prefix(1)) }
            // A film term is not a decision of the model.
            if names.contains(where: { !r.sizes.contains($0.rawValue) }) {
                note(names.map(\.label).joined(separator: " to "), answer.framingWords)
            }
        }

        if r.angle == nil, isStated(answer.angleWords, .angle), let angle = CameraAngle(rawValue: answer.angle) {
            r.angle = angle
            note(angle == .low || angle == .high ? angle.rawValue + " angle" : angle.rawValue, answer.angleWords)
        }
        if r.side == nil, isStated(answer.sideWords, .side), let side = ViewSide(rawValue: answer.side) {
            r.side = side
            switch side {
            case .front, .left, .right: note("from the \(side.rawValue)", answer.sideWords)
            case .behind: note("from behind", answer.sideWords)
            case .overShoulder: note(side.rawValue, answer.sideWords)
            }
        }

        if isStated(answer.actionWords, .action, beyond: r.action != nil) {
            if var action = PersonAction(rawValue: answer.action) {
                // Nobody walks toward a camera that is behind or beside them.
                if action.goesToward, r.side == .behind || r.side == .left || r.side == .right { action = action.isRun ? .runsForward : .walksForward }
                // "She walks" is certain, but not where to. Then the model may only choose another way of walking.
                let sameKind = !r.knowsPath && action.travels && action.isRun == r.action?.isRun
                if r.action == nil || (sameKind && r.action != action) {
                    r.action = action
                    note(action.rawValue, answer.actionWords)
                }
            } else if answer.action == SmartAnswer.other, r.action == nil, r.cannotDraw == nil {
                r.cannotDraw = clean(answer.actionWords)
            }
        }
        // Nobody enters the frame if the camera goes along.
        if let action = r.action, action.entersFrame, r.move == .follow { r.action = action.isRun ? .runsForward : .walksForward }

        if r.side == .overShoulder { r.people = 2 }
        if r.people == nil, isStated(answer.peopleWords, .people) {
            if answer.people > 1 {
                r.people = 2
                note("\(answer.people) people", answer.peopleWords)
                if answer.people > 2, r.cannotDraw == nil { r.cannotDraw = "\(answer.people) people" }
            } else if answer.people == 1, shot?.people == 2 {
                r.people = 1
                note("1 person", answer.peopleWords)
            }
        }

        if r.feel == nil, isStated(answer.feelWords, .feel), let feel = CameraFeel(rawValue: answer.feel) {
            r.feel = feel
            note(feel.rawValue, answer.feelWords)
        }
        if r.seconds == nil {
            if answer.seconds > 0, Search(text: said).has(#"\b(?:secs?|seconds?|minutes?|moments?|beats?)\b"#) {
                r.seconds = Double(min(30, answer.seconds))
                notes.append(answer.seconds == 1 ? "1 second" : "\(min(30, answer.seconds)) seconds")
            } else if isStated(answer.speedWords, .speed), answer.speed == "slow" || answer.speed == "fast" {
                let slow = answer.speed == "slow"
                r.seconds = slow ? 6 : 2
                // "Take your time" as a change means slower than it is now.
                if let now = shot?.seconds {
                    let wanted = slow ? max(6, now * 1.5) : min(2, now / 1.5)
                    r.seconds = min(30, max(1, (wanted * 10).rounded() / 10))
                }
                note(answer.speed, answer.speedWords)
            }
        }
        return (r, notes)
    }

    /// How the shot starts and ends. A framing in film terms stays where the editor put it, so Apple Intelligence can only add the other end.
    private static func framing(_ r: Reading, _ answer: SmartAnswer, sizeAt: Int, text: String) -> (Framing?, Framing?) {
        let start = Framing.allCases.first { $0.label == answer.start }, end = Framing.allCases.first { $0.label == answer.end }
        let own = r.sizes.first.map(Framing.clamped)
        if own != nil, r.sizes.count > 1 || r.move?.changesSize == false { return (nil, nil) }

        if let move = r.move, move.changesSize {
            guard let one = own ?? (start == end ? start : nil) else { return (start, end) }
            // Only one framing is known, so its place in the sentence tells which end it is.
            let known = r.moveAt >= 0 && sizeAt >= 0
            let isEnd = known ? ShotReader.namesEnd(sizeAt: sizeAt, moveAt: r.moveAt, in: text) : (one.rawValue > 2) == move.goesIn
            let other = isEnd ? start : end
            let isCloser = (other ?? one).rawValue > one.rawValue
            let added = other != one && isCloser == (isEnd != move.goesIn) ? other : nil
            if isEnd { return (added, one) }
            return (one, added)
        }

        // Two different framings need words that say the view changes.
        let changes = #"\b(?:start|begin|open|end|finish)(?:s|es|ing|ning)?\b|\b(?:then|until|till)\b|\bfrom\b.*\bto\b"#
        if let start, let end, start != end, own == nil || own == start || own == end, Search(text: text).has(changes) { return (start, end) }
        if own != nil { return (nil, nil) }
        return (start, start == nil ? end : nil)
    }

    private static func plainQuote(_ quote: String) -> String { quote.lowercased().replacingOccurrences(of: "’", with: "'") }

    private static func words(_ text: String) -> [String] {
        plainQuote(text).split { !$0.isLetter && !$0.isNumber && $0 != "'" }.map(String.init)
    }

    private enum Topic { case move, speed, feel, framing, angle, side, action, people, nothing }

    private static func list(_ words: String) -> Set<String> { Set(words.split(separator: " ").map(String.init)) }

    /// What a word can be about. "Push in" says nothing about the angle, so the model can't give it as the reason for one.
    private static let topicWords: [Topic: Set<String>] = [
        .move: list("push pushes pushing pull pulls pulling zoom zooms zooming dolly track tracks tracking pan pans panning tilt tilts tilting slide slides sliding truck slider orbit orbits orbiting circle circles arc crane jib boom steadicam gimbal follow follows following static locked tripod in out up down back away off around across alongside left right"),
        .speed: list("slow slowly fast quick quickly whip sec secs second seconds"),
        .feel: list("handheld shaky smooth steady steadicam gimbal"),
        .framing: list("extreme wide long full body medium waist close closeup ups face faces eyes establishing cu ecu"),
        .angle: list("low high overhead eye level above below bird's top down"),
        .side: list("behind over shoulder profile front alongside"),
        .action: list("walk walks walking run runs running sit sits sitting stand stands standing turn turns turning wave waves waving jump jumps jumping"),
        .people: list("two three four five six seven eight nine ten both they them their we us couple bride groom friends family group people men women kids children together everyone alone only just single nobody without"),
        .nothing: list("a an the and or but of to into on at as is are be it its this that for then so just now also too her him his she he they them their we us our you i one two three four five six seven eight nine ten camera shot shots film filmed scene view angle from start starts end ends person people man woman couple make instead please more less bit little")
    ]

    /// Corrections made of these words are always clear, so there is no need to wait for the model.
    private static let simpleWords: Set<String> = [
        "a", "an", "and", "the", "it", "make", "but", "bit", "little", "much", "more", "please", "camera", "shot", "angle", "from", "at", "to",
        "slower", "faster", "quicker", "longer", "shorter", "closer", "tighter", "wider", "further", "farther", "lower", "higher",
        "handheld", "smooth", "static", "second", "seconds", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"
    ]

    static func isSimple(_ text: String) -> Bool {
        words(text).allSatisfy { simpleWords.contains($0) || Int($0) != nil }
    }

    // MARK: Splitting a scene into shots

    private static func split(_ text: String) async -> [String] {
        let pieces = clauses(of: text)
        guard pieces.count > 1, let cuts = await SmartReader.cuts(in: pieces.map { String(text[$0]) }) else { return [text] }
        return join(pieces, of: text, cuts: cuts)
    }

    /// Sentences, and parts that start with "then" or "next". Each one could be a shot of its own.
    static func clauses(of text: String) -> [Range<String.Index>] {
        let joins = #"(?<=[.!?;])(?<!\b(?:mr|mrs|ms|dr|st)\.)\s+|(?<!\band),?\s+(?=(?:and )?(?:then|after that|finally)\b)|,\s+(?=(?:and )?next\b(?! to\b))"#
        var result: [Range<String.Index>] = [], start = text.startIndex
        for match in Search(text: text).matches(joins) {
            guard let gap = Range(match.range, in: text) else { continue }
            result.append(start..<gap.lowerBound)
            start = gap.upperBound
        }
        result.append(start..<text.endIndex)
        return result.filter { text[$0].rangeOfCharacter(from: .letters) != nil }
    }

    /// Puts the clauses of one shot back together, in the editor's own words. `cuts` holds the clauses where the model sees a new shot.
    static func join(_ clauses: [Range<String.Index>], of text: String, cuts: Set<Int>) -> [String] {
        var shots: [Range<String.Index>] = []
        for (i, clause) in clauses.enumerated() {
            if let last = shots.last, !startsNewShot(String(text[clause]), after: String(text[last]), model: cuts.contains(i)) {
                shots[shots.count - 1] = last.lowerBound..<clause.upperBound
            } else {
                shots.append(clause)
            }
        }
        return shots.map { String(text[$0]) }
    }

    private static func startsNewShot(_ clause: String, after shot: String, model: Bool) -> Bool {
        let now = FilmTerms.read(clause), before = FilmTerms.read(shot), opening = FilmTerms.opening(of: clause)
        // "End on her eyes" finishes the shot before it.
        if Search(text: ShotReader.plain(clause)).has(#"^\W*(?:(?:and|then|finally)\W+)*(?:end|ends|ending|finish|finishes) (?:on|with|in|at)\b"#) { return false }
        // "Wide shot of the beach. Close-up of her feet." Nobody states the framing twice for one shot.
        let newSentence = shot.last.map { ".!?;".contains($0) } ?? false
        if newSentence, (opening.framing && !before.sizes.isEmpty) || (opening.angle && before.angle != nil) { return true }
        // "Handheld." or "Five seconds." belongs to the shot before it.
        if words(clause).count < 3 { return false }
        // "Start wide, then slowly push in." The move completes the shot.
        if let move = now.move, move != .still, before.move == nil, !opening.framing, !opening.angle { return false }
        return model
    }
}
