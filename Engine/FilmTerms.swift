import Foundation

/// Reads exact film terms only, such as "push in" or "low angle". Those are certain, so Apple Intelligence may not change them.
/// Everyday words are left open, because they often mean something else: "a high wall", "she is still walking".
enum FilmTerms {
    // MARK: Building blocks

    private static let camera = #"\b(?:camera|steadicam|gimbal|drone)(?: (?!(?:and|as|while|who)\b)\w+){0,2}"#
    private static let how = #"(?:slowly |quickly |gently |straight )?"#
    /// Places where a short order such as "pan" or "follow" can start.
    private static let order = #"(?:^\W*|[.,;:] |\b(?:then|we|slowly|slow|quick|fast) )"#
    /// "Pull out a bit" is a camera move, "pull out a chair" is not.
    private static let noObject = #"(?! (?:a(?! (?:bit|little|touch|tad|lot)\b)|an|the|his|her|their|my|some|of|front|line|circles|between)\b)"#
    private static let crane = #"(?<!\b(?:a|the|loud|big|huge|tall|old|red|yellow) )\b(?:crane|craning|boom|booming|jib)"#
    private static let filmed = #"(?:^\W*|[.,;:] |\b(?:camera|follow|following|tracking shot|track|shot|film|filmed|filming|push in|view)(?: \w+){0,3} |\bseen? (?:(?:her|him|them|it|the \w+) )?)"#
    private static let seen = #"(?:^\W*|\b(?:shot|film|filmed|filming|view|seen?)(?: (?:her|him|them|it))? )"#
    private static let ending = #"(?:\b(?:push|zoom|dolly|track)(?:es|s|ing)? \#(how)(?:in )?\#(how)(?:on|to|onto|into|toward|towards) |\b(?:end|ends|ending|finish|finishes|start|starts|starting|close|tight) on )"#
    private static let person = #"(?:\b(?:she|he|they|him|them|who|person|man|woman|girl|boy|guy|kid|child|couple|bride|groom|actor|actress|subject)(?:'s|'re| is| are)?(?: \w+ly| just| then)? |\b(?:and|then) (?=(?:walk|run|jog|sprint|turn|sit|jump)s\b))"#
    private static let going = #"\b(?:walk|run|jog|sprint)(?:s|ing|ning|ging)? (?:slowly |quickly |straight |right )?"#

    /// A size or angle used on its own, as in "Wide, push in" or "start low". "A wide smile" and "the door opens wide" don't count.
    private static let alone = #"(?:\#(order)(?:(?:open|opens|go|goes|stay|stays|hold|holds)(?: out| on| in| with| at)? )?|\b(?:static|handheld) |\b(?:start|starts|starting|begin|begins|end|ends|ending|finish|finishes|from)(?: out| on| in| with| at| as)? )"#
    private static let aloneEnd = #"(?=\W*$|[.,;:]| (?:then|on|of|as|while|to|and (?:then |slowly )?(?:push|pull|zoom|dolly|track|tilt|pan|crane|orbit|slide|move|go|end|hold|stay))\b)"#
    /// "Pull back to a wide." is a size, "she walks to a wide, empty street" is not.
    private static let toA = #"\b(?:to|into|on|with|as|from) an? "#
    private static let toAEnd = #"(?=\W*$|[.;:]|, (?:then|and|slow|slowly|push|pull|zoom|pan|tilt|orbit|static|handheld|locked|low|high|overhead|bird|eye|\d)| (?:then|on|of|as|while|to|and (?:then |slowly )?(?:push|pull|zoom|dolly|track|tilt|pan|crane|orbit|slide|move|go|end|hold|stay))\b)"#

    // MARK: Film terms

    /// Moves to the left are found by `sideWords`, so the table lists only the ones to the right.
    private static let moves: [(String, CameraMove)] = [
        (#"\bzoom(?:s|ing)? \#(how)(?:back )?out\b(?! of\b)"#, .zoomOut),
        (#"\bzoom(?:s|ing)? \#(how)(?:in|into|on|onto)\b|\bzoom(?:s|ing)? \#(how)to (?:an? |the |her |his |their )?(?:extreme |medium )?(?:close|faces?|eyes?)\b|\b(?:slow|quick|fast|crash|snap) zoom\b(?! \#(how)(?:back )?out\b)"#, .zoomIn),
        (#"(?<!\bthey )\b(?:push|dolly|track)(?:ing)? \#(how)in\b\#(noObject)|\bpush-in\b|\#(camera) (?:pushes|dollies|tracks|moves|creeps) \#(how)(?:in\b\#(noObject)|closer\b)"#, .pushIn),
        (#"(?<!\bthey )\b(?:pull|dolly|track)(?:ing)? \#(how)(?:out|back)\b\#(noObject)|\bpull-(?:out|back)\b|\#(camera) (?:pulls|dollies) \#(how)(?:out|back|away)\b|\#(camera) (?:tracks|moves) \#(how)(?:out|back|away)\b(?! to\b)"#, .pullOut),
        (#"\borbit(?:s|ing)?\b|\#(order)(?:circle|arc) \#(how)(?:around|left|right)\b|\barc shot\b|\#(camera) (?:circles|circling|arcs|arcing)\b"#, .orbitRight),
        (#"\b(?:tracking|follow|following) shot\b|\#(camera) (?:follow|track)(?:s|ing)\b(?! \#(how)(?:in|out|back|closer|left|right|to the)\b)|\#(order)follow\b|\#(order)track (?:with|alongside|behind|her|him|them)\b"#, .follow),
        (#"(?<!\b(?:a|the|frying) )\bpan(?:s|ning)? \#(how)(?:to the )?(?:left|right)\b|\bwhip pan\b|\#(camera) pans\b(?! (?:up|down)\b)|\#(order)pan\b(?! (?:up|down)\b)"#, .panRight),
        // Many people say "pan up" when they mean a tilt.
        (#"(?<!\b(?:a|the|frying) )\b(?:tilt|pan) \#(how)up\b|\#(camera) (?:tilt|pan)(?:s|ing|ning) \#(how)up\b"#, .tiltUp),
        (#"(?<!\b(?:a|the|frying) )\b(?:tilt|pan) \#(how)down\b|\#(camera) (?:tilt|pan)(?:s|ing|ning) \#(how)down\b"#, .tiltDown),
        (#"(?<!\b(?:a|the|they|food|fire) )\b(?:slide|sliding|truck|trucking|track|tracking|dolly) \#(how)(?:to the )?(?:left|right)\b|\bslider (?:shot|move)\b|\#(camera) (?:slides|trucks)\b|\#(camera) (?:tracks|moves) \#(how)(?:to the )?(?:left|right)\b"#, .slideRight),
        (#"\#(crane) \#(how)up\b|\bcrane shot\b|\#(camera) rises\b"#, .rise),
        (#"\#(crane) \#(how)down\b|\#(camera) (?:lowers|descends)\b"#, .lower),
        (#"(?<!\b(?:tv|radio|phone|the|of) )\bstatic\b(?! (?:electricity|noise|on the (?:\w+ )?(?:tv|radio|screen|phone))\b)|\block(?:ed)?[- ]off\b|\blocked[- ]down (?:shot|camera|frame)\b|\#(order)locked[- ]down\b|\b(?:on|from) (?:a |the )?tripod\b|\btripod shot\b|\#(order)tripod\b|\bno (?:camera )?(?:movement|motion)\b|\bstill (?:shot|frame|camera)\b|\#(camera) (?:still|fixed)(?=\W*$|[.,;:]| (?:and|while|as|for|on)\b)"#, .still)
    ]
    /// Finds the side only if it belongs to the move: "pan right from the man on the left" goes right.
    private static let sideWords = #"(?: (?:slowly|quickly|smoothly|gently|over|across|around|her|him|them|to|the))* (left|right)\b"#

    private static let framings: [(String, Framing)] = [
        (#"\bextreme[- ](?:wide|long)\b|\b(?:very|super|ultra)[- ](?:wide|long)[- ](?:shot|angle|frame|view)\b|\#(alone)(?:very|super|ultra)[- ]wide\#(aloneEnd)|\bestablishing shot\b|\#(order)establishing\b|\b(?:ews|els)\b"#, .extremeWide),
        (#"(?<!\b(?:medium|mid|extreme|very|super|ultra)[- ])\b(?:wide[- ](?:shot|angle|frame|view)|long shot)\b|\#(alone)wide\#(aloneEnd)|\#(toA)wide\#(toAEnd)|\bws\b"#, .wide),
        (#"\bfull[- ](?:body|shot)\b|\bfull[- ]length shot\b|\b(?:medium|mid)[- ](?:wide|long)\b|\bcowboy shot\b"#, .fullBody),
        (#"\b(?:medium|mid)[- ]?shot\b|\bwaist[- ]up\b|\#(alone)medium\#(aloneEnd)|\#(toA)medium\#(toAEnd)"#, .medium),
        (#"(?<!\bextreme[- ])\b(?:close[- ]?ups|close-?up|close up(?! (?:to|the|shop|store)\b))\b|\bm?cu\b|\#(ending)(?:her|his|their|the) faces?\b"#, .closeUp),
        (#"\bextreme close(?:[- ]?ups?)?\b|\bmacro shot\b|\b(?:ecu|xcu)\b|\#(ending)(?:her|his|their|the) eyes?\b"#, .extremeCloseUp)
    ]
    private static let angles: [(String, CameraAngle)] = [
        (#"\boverhead (?:shot|angle|view|camera)\b|\bbird'?s?[- ]eye\b|\btop[- ]down\b|\#(filmed)from (?:directly |right |straight )?above\b|\#(alone)overhead\#(aloneEnd)"#, .overhead),
        (#"\blow[- ](?:angle|shot|view)\b|\bworm'?s?[- ]eye\b|\#(filmed)from below\b|\#(alone)low\#(aloneEnd)"#, .low),
        (#"\bhigh[- ](?:angle|shot|view)\b|\#(alone)high\#(aloneEnd)"#, .high),
        (#"\beye[- ]level\b"#, .eyeLevel)
    ]
    private static let sides: [(String, ViewSide)] = [
        (#"\bover-the-shoulder\b|\#(filmed)over the shoulder\b|\bover[- ](?:the|her|his)[- ]shoulder (?:shot|view|angle)\b|\bots\b"#, .overShoulder),
        (#"\#(filmed)from behind\b(?! (?:the|a|an|his|her|their|some|my)\b)"#, .behind),
        (#"(?:\bfrom (?:her|his|their)|\#(seen)from the) left(?: side)?(?=\W*$|[.,;:]| (?:as|while|and)\b)"#, .left),
        (#"(?:\bfrom (?:her|his|their)|\#(seen)from the) right(?: side)?(?=\W*$|[.,;:]| (?:as|while|and)\b)|\b(?:profile|side) (?:shot|view|angle)\b(?! mirror)|\bin profile\b|\b(?:camera|tracking shot|track|truck|follow)(?: \w+){0,2} alongside\b"#, .right),
        (#"\bfront(?:al)? (?:shot|view|angle)\b|\bfrom the front(?=\W*$|[.,;:]| (?:as|while|and)\b)"#, .front)
    ]
    private static let actions: [(String, PersonAction)] = [
        (#"\#(person)(?:run|runs|running|jogs?|jogging|sprints?|sprinting)\b(?! (?:an?|the|his|her|their|my)\b)"#, .runsForward),
        (#"\#(person)walk(?:s|ing)?\b"#, .walksForward),
        (#"\#(person)turn(?:s|ing)? (?:around|to (?:the )?(?:camera|us)|to (?:face|look))\b"#, .turnsAround),
        (#"\#(person)(?:sit|sits|sitting|seated)\b"#, .sits),
        (#"\#(person)wav(?:e|es|ing)\b"#, .waves),
        (#"\#(person)jump(?:s|ing)?\b"#, .jumps),
        (#"\#(person)stand(?:s|ing)?\b"#, .stands)
    ]

    // MARK: Reading

    /// Whether a clause begins with a view, as in "Then a close-up of his hands" or "Low angle, he jumps".
    static func opening(of text: String) -> (framing: Bool, angle: Bool) {
        let s = Search(text: ShotReader.plain(text))
        let skipped = s.matches(#"^\W*(?:(?:and|then|next|finally|after that|now|we see|we have|an?|the|another|one)\W+)*"#).first?.range.length ?? 0
        func opens(_ pattern: String) -> Bool { (s.position(pattern) ?? Int.max) <= skipped }
        return (framings.contains { opens($0.0) }, angles.contains { opens($0.0) })
    }

    static func read(_ text: String) -> Reading {
        let s = Search(text: ShotReader.plain(text))
        var r = Reading()

        var sizes: [(at: Int, order: Int, size: Int)] = []
        for (pattern, framing) in framings {
            for match in s.matches(pattern) { sizes.append((match.range.location, sizes.count, framing.rawValue)) }
        }
        sizes.sort { ($0.at, $0.order) < ($1.at, $1.order) }
        for found in sizes where r.sizes.last != found.size { r.sizes.append(found.size) }
        r.sizeAt = sizes.first?.at ?? -1

        var hits: [(at: Int, order: Int, move: CameraMove)] = []
        for (order, item) in moves.enumerated() {
            if let at = s.position(item.0) { hits.append((at, order, item.1)) }
        }
        if hits.isEmpty, let at = ShotReader.goesAround(s) { hits.append((at, 0, .orbitRight)) }
        hits.sort { ($0.at, $0.order) < ($1.at, $1.order) }
        // "Static, then push in" is a push in.
        if let first = hits.first(where: { $0.move != .still }) ?? hits.first {
            r.move = first.move
            r.moveAt = first.at
            for hit in hits where hit.move != first.move && hit.move != .still && !r.extra.contains(hit.move) {
                r.extra.append(hit.move)
            }
            if first.move != first.move.mirrored {
                let verb = first.move.isPan ? #"\bpan\w*"# : first.move.isSlide ? #"\b(?:slid|truck|track|dolly|move)\w*"# : #"\b(?:orbit|circl|arc)\w*"#
                let side: String? = s.has(#"\bleft to right\b"#) ? "right" : s.has(#"\bright to left\b"#) ? "left" : s.group(1, of: verb + sideWords)
                r.knowsDirection = side != nil
                if side == "left" || (side == nil && s.has(#"\bleft\b"#)) { r.move = first.move.mirrored }
            }
        }

        r.angle = angles.first { s.has($0.0) }?.1
        r.side = sides.first { s.has($0.0) }?.1
        r.action = actions.first { s.has($0.0) }?.1
        if let action = r.action, action.travels {
            let run = action.isRun
            if s.has(going + #"(?:up )?(?:toward|towards|to|at) (?:the )?(?:camera|us|me|lens)\b"#) { r.action = run ? .runsToward : .walksToward }
            else if s.has(going + #"(?:away|off|out)\b(?! of (?!frame|shot|the)\w)"#) { r.action = run ? .runsAway : .walksAway }
            else if s.has(going + #"(?:in|into)(?=\W*$|[.,;:]| (?:and|then|frame|shot|the (?:room|frame|shot|house))\b)"#) { r.action = run ? .runsIn : .walksIn }
            else { r.knowsPath = false }
        }

        let two = #"\b(?:two|2) (?:people|persons|men|women|friends|characters|actors|girls|boys|kids)\b|\btwo of (?:them|us)\b|\bboth of them\b|\bbride and groom\b|\btwo[- ]shot\b"#
        let couple = #"\bcouple\b(?! (?:of|more|seconds?|minutes?|hours?|days?|steps?|times|feet|meters)\b)"#
        if r.side == .overShoulder || s.has(two) || s.has(couple) { r.people = 2 }

        if s.has(#"\bhand[- ]?held\b|\bshaky[- ]?cam\b"#) { r.feel = .handheld }
        else if s.has(#"\bgimbal\b|\bsteadicam\b|\bsmooth (?:camera|shot|move|movement|push|pull|pan|tilt|zoom|orbit)\b"#) { r.feel = .smooth }

        // "Five seconds" is a length, "five seconds later" is not. Neither is "the 80s".
        let number = #"\b(\d{1,2}(?:\.\d+)?|one|two|three|four|five|six|seven|eight|nine|ten)[- ]?(?:secs?|seconds?)\b(?! (?:later|ago|before|after|left)\b)"#
        if let amount = s.group(1, of: number) ?? s.group(1, of: #"\b([1-9]|1\d|2[1-9]) ?s\b"#) { r.seconds = ShotReader.length(amount) }
        else if s.has(#"\bslow(?:ly)? (?:push|pull|zoom|pan|tilt|orbit|dolly|track|slide|crane|arc)|\b(?:push|pull|zoom|pan|tilt|orbit|dolly|track|slide|crane)\w*(?: in| out| up| down| back| left| right| around)* slowly\b"#) { r.seconds = 6 }
        else if s.has(#"\b(?:fast|quick|quickly|whip|crash|snap) (?:push|pull|zoom|pan|tilt|orbit|dolly|track|slide|crane)"#) { r.seconds = 2 }

        r.cannotDraw = s.group(0, of: #"\b(?:fight|danc|hug|kiss|driv|crowd)\w*|\b(?:cars?|bikes?|dogs?|cats?|horses?)\b"#)
        return r
    }
}
