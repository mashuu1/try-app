import Foundation

/// What a description actually states. Anything left nil was not mentioned.
struct Reading {
    var sizes: [Int] = []
    var sizeAt = -1
    var move: CameraMove?
    var moveAt = -1
    var extra: [CameraMove] = []
    var angle: CameraAngle?
    var side: ViewSide?
    var action: PersonAction?
    var feel: CameraFeel?
    var people: Int?
    var seconds: Double?
    var cannotDraw: String?
}

private struct Search {
    let text: String
    private var whole: NSRange { NSRange(text.startIndex..., in: text) }
    func matches(_ pattern: String) -> [NSTextCheckingResult] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            assertionFailure("Bad pattern: \(pattern)")
            return []
        }
        return regex.matches(in: text, range: whole)
    }
    func has(_ pattern: String) -> Bool { !matches(pattern).isEmpty }
    func position(_ pattern: String) -> Int? { matches(pattern).first?.range.location }
    func group(_ index: Int, of pattern: String) -> String? {
        guard let match = matches(pattern).first, let range = Range(match.range(at: index), in: text) else { return nil }
        return String(text[range])
    }
}

/// Reads filming words with fixed rules. Works on every phone, without AI.
enum ShotReader {
    static func split(_ text: String) -> [String] {
        let pattern = #"(?:[,.;]?\s*(?:and |then )*(?:we )?\bcuts? to\b|\n+|\bnext shot\b:?)"#
        var parts: [String] = [], start = text.startIndex
        for match in Search(text: text).matches(pattern) {
            guard let range = Range(match.range, in: text) else { continue }
            parts.append(String(text[start..<range.lowerBound]))
            start = range.upperBound
        }
        parts.append(String(text[start...]))
        return parts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.rangeOfCharacter(from: .letters) != nil }
    }

    static func read(_ text: String) -> Reading {
        let s = Search(text: " " + text.lowercased().replacingOccurrences(of: "’", with: "'") + " ")
        var r = Reading()

        let sizeWords: [(String, Int)] = [
            (#"\b(extreme|very) (wide|long)|\bestablishing"#, 0), (#"\bwide\b|\blong shot"#, 1),
            (#"\bfull[- ](body|shot)|head to toe"#, 2), (#"\b(medium|mid)\b|\bwaist"#, 3),
            (#"\bclose[- ]?ups?\b|\b(her|his|their|the) faces?\b"#, 4),
            (#"\bextreme close|\b(her|his|their|the) eyes?\b"#, 5)
        ]
        var found: [(at: Int, order: Int, size: Int)] = []
        for (pattern, size) in sizeWords {
            for match in s.matches(pattern) { found.append((match.range.location, found.count, size)) }
        }
        found.sort { ($0.at, $0.order) < ($1.at, $1.order) }
        r.sizes = dropping(4, beside: 5, in: found.map(\.size))
        r.sizes = dropping(1, beside: 0, in: r.sizes)
        r.sizeAt = found.first?.at ?? -1

        let left = s.has(#"\bleft\b"#)
        let moveWords: [(String, CameraMove)] = [
            (#"\bzoom(s|ing)? out"#, .zoomOut), (#"\bzoom"#, .zoomIn),
            (#"\b(push|dolly|move|creep|track)(es|s|ing)? (slowly |quickly |straight )?(in|closer)\b|\bpush(es|ing)?\b"#, .pushIn),
            (#"\b(pull|dolly|move|zoom)(s|ing)? (slowly |quickly |straight )?(out|back|away)\b"#, .pullOut),
            (#"\b(orbit|circl|arc)(s|es|e|ing)?\b|\baround (her|him|them)\b"#, left ? .orbitLeft : .orbitRight),
            (#"\bfollow|\btracking\b|\btracks?\b"#, .follow),
            (#"\bpan(s|ning)?\b"#, left ? .panLeft : .panRight),
            (#"\btilt(s|ing)? down"#, .tiltDown), (#"\btilt"#, .tiltUp),
            (#"\b(slid(e|es|ing)|truck(s|ing)?|slider)\b"#, left ? .slideLeft : .slideRight),
            (#"\b(crane|boom|jib|drone)(s|ing)? down|\bdescend"#, .lower),
            (#"\b(crane|boom|jib|drone|rise|rises|rising)\b"#, .rise),
            (#"\b(static|still|locked|tripod|no movement)\b"#, .still)
        ]
        var hits: [(at: Int, order: Int, move: CameraMove)] = []
        for (order, item) in moveWords.enumerated() {
            if let at = s.position(item.0) { hits.append((at, order, item.1)) }
        }
        hits.sort { ($0.at, $0.order) < ($1.at, $1.order) }
        if let first = hits.first {
            r.move = first.move
            r.moveAt = first.at
            for hit in hits where hit.move != first.move && hit.move != .still && !r.extra.contains(hit.move) {
                r.extra.append(hit.move)
            }
        }

        if s.has(#"\boverhead\b|bird'?s?[- ]eye|top[- ]down|from above"#) { r.angle = .overhead }
        else if s.has(#"\blow\b|from below"#) { r.angle = .low }
        else if s.has(#"\bhigh\b"#) { r.angle = .high }
        else if s.has(#"eye[- ]level"#) { r.angle = .eyeLevel }

        if s.has(#"over[- ](the|her|his)[- ]shoulder|\bots\b"#) { r.side = .overShoulder; r.people = 2 }
        else if s.has(#"\bbehind\b|from the back"#) { r.side = .behind }
        else if s.has(#"from (the|her|his|their) left"#) { r.side = .left }
        else if s.has(#"from (the|her|his|their) (right|side)|\bprofile\b|side view|alongside"#) { r.side = .right }
        else if s.has(#"from (the )?front"#) { r.side = .front }

        let run = s.has(#"\b(run|runs|running|jog|jogs|jogging|sprints?)\b"#)
        let walk = s.has(#"\b(walk|walks|walking|enters?|leaves?|exits?|approach(es)?)\b"#)
        if run || walk {
            if s.has(#"(toward|towards|to) (the |us|me)?\s?(camera|us|me)\b|approach"#) { r.action = run ? .runsToward : .walksToward }
            else if s.has(#"(walk|run)(s|ning|ing)? (away|off|out)|leaves?|exits?"#) { r.action = run ? .runsAway : .walksAway }
            else if s.has(#"(walk|run|jog)(s|ning|ging|ing)? (in|into)\b|enters?"#), r.move != .follow { r.action = run ? .runsIn : .walksIn }
            else { r.action = run ? .runsForward : .walksForward }
        }
        else if s.has(#"\b(she|he|they|who|person|man|woman|subject|and) turn(s|ing)?\b|turn(s|ing)? (around|to)"#) { r.action = .turnsAround }
        else if s.has(#"\b(sit|sits|sitting|seated)\b"#) { r.action = .sits }
        else if s.has(#"\b(wave|waves|waving)\b"#) { r.action = .waves }
        else if s.has(#"\bjump(s|ing)?\b"#) { r.action = .jumps }
        else if s.has(#"\bstand(s|ing)?\b"#) { r.action = .stands }

        if s.has(#"\b(two|2) (people|persons|men|women|friends|characters|actors|girls|boys)\b|\bcouple\b|\bboth of them\b|\bbride and groom\b"#) { r.people = 2 }
        if s.has(#"hand[- ]?held|\bshaky\b"#) { r.feel = .handheld }
        else if s.has(#"\bsmooth|\bgimbal|\bsteady"#) { r.feel = .smooth }

        let words = ["one": 1.0, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10]
        if let amount = s.group(1, of: #"\b(\d+(?:\.\d+)?|one|two|three|four|five|six|seven|eight|nine|ten)[- ]?(?:s|secs?|seconds?)\b"#) {
            r.seconds = min(30, max(1, words[amount] ?? Double(amount) ?? 4))
        }
        else if s.has(#"\bslow(ly)?\b"#) { r.seconds = 6 }
        else if s.has(#"\b(fast|quick|quickly|whip)\b"#) { r.seconds = 2 }

        r.cannotDraw = s.group(0, of: #"\b(fight|danc|crowd|hug|kiss|car|driv|bike|dog|cat|horse)\w*"#)
        return r
    }

    /// "Extreme close-up" also matches "close-up", so the plainer word is dropped.
    private static func dropping(_ plain: Int, beside extreme: Int, in sizes: [Int]) -> [Int] {
        guard sizes.contains(extreme) else { return sizes }
        return sizes.enumerated().filter { i, size in
            !(size == plain && ((i > 0 && sizes[i - 1] == extreme) || (i + 1 < sizes.count && sizes[i + 1] == extreme)))
        }.map(\.element)
    }

    static func makeShot(_ text: String, reading r: Reading? = nil) -> Shot {
        let r = r ?? read(text)
        var s = Shot(text: text), guesses: [String] = [], sizes = r.sizes
        s.leftOut = r.extra
        s.cannotDraw = r.cannotDraw

        if let move = r.move { s.move = move }
        else {
            if let first = sizes.first, let last = sizes.last, first != last { s.move = last > first ? .pushIn : .pullOut }
            guesses.append(s.move == .still ? "the camera stays still" : "the camera moves between the two framings")
        }
        if sizes.isEmpty {
            sizes = [s.move.goesIn ? 1 : s.move.goesOut ? 4 : 2]
            guesses.append("it starts as a \(Framing.clamped(sizes[0]).label) shot")
        }
        var from = sizes[0], to = sizes[sizes.count - 1]
        if !s.move.changesSize { to = from }
        else {
            let inward = s.move.goesIn
            let startsThere = Search(text: text).has(#"\b(from|starting|start|begin)( \w+)? (an? |the |her |his )?(extreme|very|wide|full|medium|mid|close|face|eyes?)"#)
            if sizes.count == 1 {
                if r.sizeAt > r.moveAt, r.moveAt >= 0, !startsThere { from = min(5, max(0, to + (inward ? -2 : 2))) }
                else { to = min(5, max(0, from + (inward ? 2 : -2))) }
            }
            if from == to { if inward { from = max(0, to - 1) } else { to = max(0, from - 1) } }
        }
        s.from = .clamped(from); s.to = .clamped(to)

        if let seconds = r.seconds { s.seconds = seconds } else { guesses.append("it lasts 4 seconds") }
        if let angle = r.angle { s.angle = angle } else { guesses.append("the camera is at eye level") }
        s.side = r.side ?? .front
        s.action = r.action ?? (s.move == .follow ? .walksForward : .stands)
        if s.move == .follow, !s.action.travels { s.action = .walksForward }
        s.feel = r.feel ?? .smooth
        s.people = r.people ?? 1
        s.guesses = guesses
        return s
    }

    /// Applies a correction such as "slower, and from a lower angle". Returns false if nothing changed.
    static func change(_ shot: inout Shot, with text: String, reading: Reading? = nil) -> Bool {
        let r = reading ?? read(text), t = Search(text: text), before = shot
        let relativeTime = t.has("slower|faster|quicker")
        if let v = r.move { shot.move = v }
        if let v = r.seconds, !relativeTime { shot.seconds = v }
        if let v = r.angle { shot.angle = v }
        if let v = r.side { shot.side = v }
        if let v = r.action { shot.action = v }
        if let v = r.feel { shot.feel = v }
        if let v = r.people { shot.people = v }
        if let first = r.sizes.first, let last = r.sizes.last {
            if r.sizes.count > 1 { shot.from = .clamped(first) }
            shot.to = .clamped(r.sizes.count > 1 ? last : first)
        }
        func round1(_ v: Double) -> Double { min(30, max(1, (v * 10).rounded() / 10)) }
        if t.has(#"\b(slower|longer)\b"#) { shot.seconds = round1(shot.seconds * 1.5) }
        if t.has(#"\b(faster|quicker|shorter)\b"#) { shot.seconds = round1(shot.seconds / 1.5) }
        if t.has(#"\b(closer|tighter)\b"#), r.move == nil { shot.to = .clamped(shot.to.rawValue + 1) }
        if t.has(#"\b(wider|further|farther)\b"#) { shot.to = .clamped(shot.to.rawValue - 1) }
        let ladder = CameraAngle.ladder, step = ladder.firstIndex(of: shot.angle) ?? 1
        if t.has(#"\blower\b"#) { shot.angle = ladder[max(0, step - 1)] }
        if t.has(#"\bhigher\b"#) { shot.angle = ladder[min(3, step + 1)] }
        shot.tidy()
        guard shot != before else { return false }
        shot.guesses = []
        shot.edited = true
        return true
    }
}
