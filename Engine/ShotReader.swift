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
    /// How the shot starts and ends, when Apple Intelligence could tell. These replace `sizes`.
    var start: Framing?
    var end: Framing?
    /// False if the words name a pan or a walk, but not to which side or where to.
    var knowsDirection = true
    var knowsPath = true
}

struct Search {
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
    static func plain(_ text: String) -> String { " " + text.lowercased().replacingOccurrences(of: "’", with: "'") + " " }

    static func length(_ amount: String) -> Double {
        let words = ["one": 1.0, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10]
        return min(30, max(1, words[amount] ?? Double(amount) ?? 4))
    }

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

    /// One shot that shows different angles: the camera has to go around the person. "Continuous" is often misspelled.
    private static let aroundThem = #"\b(?:(?:different|various|multiple|several|changing|all) (?:camera )?(?:angles|viewpoints|perspectives)|every angle|from (?:all|every|both|different) sides?)\b|\b(?:contin[iuo]+s(?:ly)?|one[- ]take|single[- ]take|oner)\b.*\bdifferent angle\b"#
    private static let cuts = #"(?<!\b(?:no|without|any) )\b(?:cuts?|cutting|montage)\b"#
    /// Where the words ask for different angles in one shot. Only counts if they name no other camera move.
    static func goesAround(_ s: Search) -> Int? { s.has(cuts) ? nil : s.position(aroundThem) }

    static func read(_ text: String) -> Reading {
        let s = Search(text: plain(text))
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
        if hits.isEmpty, let at = goesAround(s) { hits.append((at, 0, left ? .orbitLeft : .orbitRight)) }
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

        if let amount = s.group(1, of: #"\b(\d+(?:\.\d+)?|one|two|three|four|five|six|seven|eight|nine|ten)[- ]?(?:s|secs?|seconds?)\b"#) {
            r.seconds = length(amount)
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

    private static let staysStill = "the camera stays still", goesAlong = "the camera moves with the person"

    /// What the camera does if nobody says it: it stays still, or goes along with people who would walk right through the picture.
    private static func unsaidMove(_ action: PersonAction?, _ side: ViewSide?, _ angle: CameraAngle?) -> CameraMove {
        let forward = action == .walksForward || action == .runsForward
        return forward && (side == .left || side == .right || angle == .overhead) ? .follow : .still
    }

    /// What to tell the editor when the words say neither how the camera moves nor how close it is.
    static func missed(_ s: Shot) -> String? {
        guard s.guesses.contains(staysStill) || s.guesses.contains(goesAlong),
              s.guesses.contains(where: { $0.hasPrefix("it starts as") }) else { return nil }
        let nothing = s.guesses.count == 4 && s.side == .front && s.action == .stands && s.feel == .smooth && s.people == 1 && s.cannotDraw == nil
        return nothing ? "I didn’t catch any film words, so this is a standard shot. Try “close-up”, “push in” or “from behind”."
            : "I didn’t catch a camera move or framing, so I picked them. Try “close-up” or “push in”."
    }

    static func makeShot(_ text: String, reading r: Reading? = nil) -> Shot {
        let r = r ?? read(text)
        let ends = [r.start, r.end].compactMap { $0?.rawValue }
        var s = Shot(text: text), guesses: [String] = [], sizes = ends.isEmpty ? r.sizes : ends
        s.leftOut = r.extra
        s.cannotDraw = r.cannotDraw

        if let move = r.move { s.move = move }
        else {
            if let first = sizes.first, let last = sizes.last, first != last { s.move = last > first ? .pushIn : .pullOut }
            else { s.move = unsaidMove(r.action, r.side, r.angle) }
            guesses.append(s.move == .still ? staysStill : s.move == .follow ? goesAlong : "the camera moves between the two framings")
        }
        if sizes.isEmpty {
            sizes = [s.move.goesIn ? 1 : s.move.goesOut ? 4 : 2]
            guesses.append("it starts as a \(Framing.clamped(sizes[0]).label) shot")
        }
        var from = sizes[0], to = sizes[sizes.count - 1]
        if !ends.isEmpty { (from, to) = framing(from: r.start, to: r.end, move: s.move) }
        else if !s.move.changesSize { to = from }
        else {
            let inward = s.move.goesIn
            if sizes.count == 1 {
                if namesEnd(sizeAt: r.sizeAt, moveAt: r.moveAt, in: text) { from = min(5, max(0, to + (inward ? -2 : 2))) }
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

    /// "Push in to a close-up" names how the shot ends. "Close-up, push in" and "push in from a wide" name how it starts.
    static func namesEnd(sizeAt: Int, moveAt: Int, in text: String) -> Bool {
        let startsThere = #"\b(from|starting|start|begin)( \w+)? (an? |the |her |his )?(extreme|very|wide|full|medium|mid|close|face|eyes?)"#
        return moveAt >= 0 && sizeAt >= moveAt && !Search(text: text).has(startsThere)
    }

    /// Fills in the end that wasn't stated, and makes sure the view changes the way the camera moves.
    static func framing(from start: Framing?, to end: Framing?, move: CameraMove) -> (Int, Int) {
        let known = (start ?? end ?? .fullBody).rawValue
        guard move.changesSize else { return (known, known) }
        let step = move.goesIn ? 2 : -2
        func fit(_ size: Int) -> Int { min(5, max(0, size)) }
        var from = start?.rawValue ?? fit(known - step), to = end?.rawValue ?? fit(known + step)
        if (to - from) * step < 0 { swap(&from, &to) }
        if from == to { from = fit(to - step) }
        if from == to { to = fit(from + step) }
        return (from, to)
    }

    /// Applies a correction such as "slower, and from a lower angle". Returns false if nothing changed.
    static func change(_ shot: inout Shot, with text: String, reading: Reading? = nil) -> Bool {
        let r = reading ?? read(text), t = Search(text: text), before = shot
        let relativeTime = t.has("slower|faster|quicker")
        let unsaid = r.move == nil && (shot.guesses.contains(staysStill) || shot.guesses.contains(goesAlong))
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
        if let start = r.start, let end = r.end, start != end, r.move == nil, !shot.move.changesSize {
            shot.move = end.rawValue > start.rawValue ? .pushIn : .pullOut
        }
        if let v = r.start { shot.from = v; if !shot.move.changesSize { shot.to = v } }
        if let v = r.end, shot.move.changesSize || r.start == nil { shot.to = v }
        func round1(_ v: Double) -> Double { min(30, max(1, (v * 10).rounded() / 10)) }
        if t.has(#"\b(slower|longer)\b"#) { shot.seconds = round1(shot.seconds * 1.5) }
        if t.has(#"\b(faster|quicker|shorter)\b"#) { shot.seconds = round1(shot.seconds / 1.5) }
        let named = r.start != nil || r.end != nil
        if t.has(#"\b(closer|tighter)\b"#), r.move == nil, !named { shot.to = .clamped(shot.to.rawValue + 1) }
        if t.has(#"\b(wider|further|farther)\b"#), !named { shot.to = .clamped(shot.to.rawValue - 1) }
        let ladder = CameraAngle.ladder, step = ladder.firstIndex(of: shot.angle) ?? 1
        if t.has(#"\blower\b"#) { shot.angle = ladder[max(0, step - 1)] }
        if t.has(#"\bhigher\b"#) { shot.angle = ladder[min(3, step + 1)] }
        if unsaid, !shot.move.changesSize { shot.move = unsaidMove(shot.action, shot.side, shot.angle) }
        shot.tidy()
        guard shot != before else { return false }
        let assumed = unsaid && shot.move != before.move && !shot.move.changesSize
        shot.guesses = assumed ? [shot.move == .follow ? goesAlong : staysStill] : []
        shot.edited = true
        return true
    }
}
