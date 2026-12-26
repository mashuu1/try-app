import Foundation
import simd

typealias Vec = SIMD3<Double>

func mix(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
func ease(_ t: Double) -> Double { t * t * (3 - 2 * t) }
func limit(_ v: Double, _ low: Double, _ high: Double) -> Double { max(low, min(high, v)) }

/// Where the person stands and which way they face. X is right, Z is toward the default camera.
struct PersonPose {
    var x = 0.0, z = 0.0, heading = 0.0
    var speed = 0.0, moving = false, time = 0.0
    /// Meters along their path, measured from the spot the camera is set up for.
    var place = 0.0
}

/// How someone walks without leaving the picture: straight ahead, from `start` to `end`.
/// Both are meters from the spot the camera is set up for.
struct Walk {
    var speed: Double, heading: Double, start: Double, end: Double
    /// From the middle of the picture to its side, in meters.
    var edge: Double
    /// Slower than normal if the picture is too small for a normal walk.
    var pace = 1.0
    /// The part of the shot in which they walk.
    var until = 1.0
    var enters = false
    /// The camera travels with them.
    var along = false
    /// The camera stays where it is and turns to keep them in the picture.
    var turns = false
}

struct CameraPose {
    var position: Vec, forward: Vec, right: Vec, up: Vec
    /// Vertical field of view in radians.
    var fov: Double
    /// The spot on the ground the camera is set up for. It moves if the camera travels with someone.
    var base: Vec
}

extension Shot {
    /// Half of the camera's normal field of view, as a slope.
    private static let halfView = tan(20 * Double.pi / 180)

    /// Where the camera stands, as an angle around the person. 0 is in front of them.
    private var cameraAngle: Double {
        switch side {
        case .front: return 0.3
        case .behind: return .pi - 0.2
        case .left: return .pi / 2
        case .right: return -.pi / 2
        case .overShoulder: return 0.22
        }
    }

    private var filmsFromBeside: Bool { side == .left || side == .right }

    /// `ratio` is the picture's width divided by its height. Returns nil if nobody walks.
    func walk(ratio: Double) -> Walk? {
        guard action.travels else { return nil }
        let speed: Double = action.isRun ? 3 : 1.2
        let full = speed * seconds
        let toward = action.goesToward, away = action.goesAway
        let beside = filmsFromBeside, behind = side == .behind, above = angle == .overhead
        let still = move == .still, sweeps = move.isPan || move.isSlide
        let way: Double = move == .panLeft || move == .slideLeft || move == .orbitRight ? -1 : 1
        let face: Double = beside ? cameraAngle : behind ? .pi : 0
        let distance: Double = side == .overShoulder ? max(from.distance, 2.7) : from.distance
        let edge = Self.halfView * distance * ratio
        func path(_ heading: Double, _ start: Double, _ end: Double) -> Walk {
            Walk(speed: speed, heading: atan2(sin(heading), cos(heading)), start: start, end: end, edge: edge)
        }

        // Walking in starts just outside the picture. If the camera moves sideways, it goes along until they stop.
        if action.entersFrame {
            let far = sweeps ? 0.8 * full : min(0.8 * full, edge + 0.4)
            let across = way * Double.pi / 2
            let heading: Double = sweeps ? cameraAngle + across : beside ? 0 : face + across
            var walk = path(heading, -far, 0)
            walk.enters = true
            walk.until = far / full
            walk.along = move == .follow
            return walk
        }

        let across = beside && !toward && !sweeps
        let leaves = !toward && !across && (away || behind)
        // From high up, only a little closer or farther fits in the picture.
        let deep: Double = above ? 0.8 * Self.halfView * distance : angle == .high ? 1.1 * distance : full

        // The camera moves sideways: people go the same way, and also closer or farther if the words say so.
        if sweeps {
            let slant = asin(min(0.5.squareRoot(), deep / full))
            let lean: Double = toward ? -slant : leaves ? slant : 0
            var walk = path(cameraAngle + way * (Double.pi / 2 + lean), leaves ? 0 : -full, leaves ? full : 0)
            walk.turns = move.isPan
            return walk
        }

        let heading: Double = across ? 0 : leaves ? face + .pi : face
        let catchesUp = move == .pushIn && leaves, staysAhead = move == .pullOut && !across && !leaves
        if move == .follow || move.isOrbit || (above && !still) || catchesUp || staysAhead {
            var walk = path(heading, toward ? -full : 0, toward ? 0 : full)
            walk.along = true
            return walk
        }

        // A camera that doesn't turn sees only so much. People walk slower there, at least at half speed,
        // and stop before the edge. Only someone who walks past goes on.
        let room: Double = !still ? full : across ? 1.8 * edge : above ? 2 * deep : deep
        let pace = limit(room / full, 0.5, 1)
        let length = across ? full * pace : min(full, room)
        var walk: Walk
        if still && (across || above) {
            walk = path(heading, -length / 2, length / 2)
        } else {
            // Walking away, and moving back from someone who walks past, starts with the stated framing. Everything else ends with it.
            let turn: Double = side == .overShoulder ? 0.1 : 0
            if leaves || (across && move == .pullOut) {
                walk = path(heading + turn, 0, length)
            } else {
                walk = path(heading + turn, -length, 0)
            }
            walk.turns = !still
        }
        walk.pace = pace
        walk.until = length / full / pace
        return walk
    }

    /// `u` runs from 0 at the start of the shot to 1 at the end.
    func person(at u: Double, ratio: Double = FrameShape.horizontal.ratio) -> PersonPose {
        var p = PersonPose(time: u * seconds)
        guard let walk = self.walk(ratio: ratio) else {
            if action == .turnsAround { p.heading = mix(.pi, 0, ease(limit((u - 0.15) / 0.6, 0, 1))) }
            return p
        }
        let k = min(1, u / walk.until)
        p.place = mix(walk.start, walk.end, k)
        p.x = sin(walk.heading) * p.place
        p.z = cos(walk.heading) * p.place
        p.heading = walk.heading
        // After walking in they turn around to the front.
        if walk.enters, !filmsFromBeside { p.heading = mix(walk.heading, 0, ease(limit((u - walk.until) / 0.2, 0, 1))) }
        p.speed = walk.speed
        p.moving = k < 1 || walk.until == 1
        p.time *= walk.pace
        return p
    }

    /// The moment a small picture of the shot shows, with the person in it.
    func stillMoment(ratio: Double) -> Double {
        if move.changesSize { return 1 }
        guard let walk = self.walk(ratio: ratio) else { return 0.6 }
        if walk.enters || move.isTilt { return 1 }
        if walk.along { return 0.6 }
        return walk.end == 0 ? 1 : walk.start == 0 ? 0 : 0.5
    }

    func camera(at u: Double, steady: Bool = false, ratio: Double = FrameShape.horizontal.ratio) -> CameraPose {
        let e = ease(u), p = person(at: u, ratio: ratio), sign: Double = move.isLeft ? -1 : 1
        let walk = self.walk(ratio: ratio)
        let along = walk?.along ?? false, turns = walk?.turns ?? false
        let base = along ? Vec(p.x, 0, p.z) : Vec(0, 0, 0)
        var distance = mix(from.distance, to.distance, e)
        var aim = mix(from.aim, to.aim, e)
        var fov = 40 * Double.pi / 180
        if move.isZoom {
            let wanted = distance
            distance = Framing.clamped(min(from.rawValue, to.rawValue)).distance
            fov = 2 * atan(tan(20 * Double.pi / 180) * wanted / distance)
        }
        if action == .sits { aim -= 0.4 }

        var around = cameraAngle
        // Someone who walks straight to the camera, or straight away from it, would drift out of a tall picture.
        if let walk, !walk.enters, !walk.along, !move.isPan, !move.isSlide {
            if side == .front { around = 0.15 }
            if side == .behind { around = .pi - 0.15 }
        }
        if side == .overShoulder { distance = max(distance, 2.7) }
        if move.isOrbit { around += sign * mix(-Double.pi / 3, Double.pi / 3, e) }

        var height: Double
        var reach = distance
        switch angle {
        case .low: height = max(0.2, aim - distance * 0.35)
        case .high: height = aim + distance * 0.55
        case .overhead: height = aim + distance; reach = 0.5
        case .eyeLevel: height = 1.55
        }
        if move == .rise { height += e * 2.5 }
        if move == .lower { height += (1 - e) * 2.5 }

        var position = base + Vec(sin(around) * reach, height, cos(around) * reach)
        var look = base + Vec(0, aim, 0)
        // How much farther away they are than the spot the camera is set up for.
        var farther = 1.0
        if turns {
            let target = Vec(p.x, aim, p.z)
            farther = simd_distance(target, position) / simd_distance(look, position)
            look = target
        }
        let sideways = Vec(cos(around), 0, -sin(around))
        if move.isPan || move.isSlide {
            var k = -sign * (1 - e) * distance * 0.9
            if move.isSlide { k = sign * mix(-1, 1, e) * max(0.5, distance * 0.35) }
            if let walk, walk.enters {
                // The camera waits until they are nearly in the middle of the picture, then goes with them.
                let lag = min(walk.edge + 0.4, -walk.start / 2), wait = walk.start + lag
                let near = max(0, lag - abs(p.place - wait))
                k = sign * (max(p.place, wait) + near * near / lag / 4)
            } else if walk != nil {
                k = move.isSlide ? p.x * sideways.x + p.z * sideways.z : 0
            }
            look += sideways * k
            if move.isSlide { position += sideways * k }
        }
        if move.isTilt {
            let turn: Double = move == .tiltUp ? -0.6 : 0.6
            look.y += turn * (1 - e) * distance * farther
        }
        // Keeps the stated framing while they walk.
        if move.isZoom, turns { fov = 2 * atan(tan(fov / 2) / farther) }
        if feel == .handheld, !steady {
            let t = u * seconds, j = distance * 0.018 * farther
            look.x += j * (sin(t * 5.1) + sin(t * 8.7 + 1))
            look.y += j * (sin(t * 6.3 + 2) + 0.7 * sin(t * 11))
            position.y += 0.02 * sin(t * 7)
        }
        let forward = simd_normalize(look - position)
        let flat = (forward.x * forward.x + forward.z * forward.z).squareRoot()
        let right = Vec(-forward.z / flat, 0, forward.x / flat)
        return CameraPose(position: position, forward: forward, right: right, up: simd_cross(right, forward), fov: fov, base: base)
    }

    /// Plain filming directions for the videographer.
    func instructions(shape: FrameShape) -> [String] {
        // The tiny addition makes exact halves such as 0.55 always round up.
        func m(_ v: Double) -> String { String(format: "%.1f m", ((v + 1e-7) * 10).rounded() / 10) }
        let ratio = shape.ratio, walk = self.walk(ratio: ratio), above = angle == .overhead
        let along = walk?.along ?? false, turns = walk?.turns ?? false
        let a = camera(at: 0, steady: true, ratio: ratio), b = camera(at: 1, steady: true, ratio: ratio)
        // Circling someone who walks, or filming them from above, is measured around them.
        let around = along && (move.isOrbit || (above && move != .follow))
        func spot(_ c: CameraPose) -> Vec { around ? c.position - c.base : c.position }
        var path = 0.0, last = spot(a)
        for i in 1...40 {
            let next = spot(camera(at: Double(i) / 40, steady: true, ratio: ratio))
            path += simd_distance(next, last)
            last = next
        }
        let slides = move.isSlide && walk != nil && walk?.enters == false
        var target = person(at: 0, ratio: ratio), mark = "the person"
        if let walk, !along, !slides, walk.end == 0 || (walk.start < 0 && walk.end > 0) {
            target = PersonPose()
            mark = "the spot where the person will " + (walk.end == 0 ? "stop" : "pass")
        }
        let gap = hypot(a.position.x - target.x, a.position.z - target.z)
        let time = " over \(lengthText)", direction = move.isLeft ? "left" : "right"
        var keep = ""
        if along, above { keep = ", moving with the person" }
        else if along, move == .pushIn { keep = ", catching up with the person" }
        else if along, move == .pullOut { keep = ", staying ahead of the person" }
        else if turns { keep = ", keeping the person in frame" }
        let onSpot = along ? move.rawValue.sentence : "Stay in place and " + move.rawValue
        var lines = ["Start \(m(gap)) from \(mark), with the lens \(m(a.position.y)) off the ground."]
        switch move {
        case .still: lines.append("Keep the camera in place for \(lengthText).")
        case .pushIn: lines.append("Move straight in \(m(path))\(time)\(keep).")
        case .pullOut: lines.append("Move straight back \(m(path))\(time)\(keep).")
        case .zoomIn, .zoomOut: lines.append("\(onSpot)\(time)\(keep).")
        case .panLeft, .panRight: lines.append("Stay in place and turn the camera \(direction)\(time)\(turns ? keep : ", ending on the person").")
        case .tiltUp, .tiltDown: lines.append("\(onSpot)\(time)\(along ? keep : turns && filmsFromBeside ? ", turning with the person" : ", ending on the person").")
        case .slideLeft, .slideRight: lines.append("Slide \(m(path)) to the \(direction)\(time) without turning the camera\(slides ? ", keeping up with the person" : "").")
        case .orbitLeft, .orbitRight: lines.append("Circle \(direction) around the person for \(m(path))\(time), about a third of a full circle\(along ? ", while moving along with them" : "").")
        case .follow: lines.append("Move with the person for \(m(path))\(time), keeping the same distance.")
        case .rise: lines.append("Raise the camera \(m(path))\(time)\(along ? keep : ", keeping the person in frame").")
        case .lower: lines.append("Lower the camera \(m(path))\(time)\(along ? keep : ", keeping the person in frame").")
        }
        func article(_ f: Framing) -> String { (f.label.hasPrefix("e") ? "an " : "a ") + f.label }
        lines.append(move.changesSize ? "Go from \(article(from)) to \(article(to)) shot." : "Hold \(article(from)) framing.")
        var who = (people == 2 ? "People: " : "Person: ") + action.rawValue
        if let walk, walk.pace < 0.8 { who += ", slowly" }
        switch side {
        case .front: who += "."
        case .behind: who += ". Filmed from behind."
        case .overShoulder: who += ". Filmed over the other person’s shoulder."
        case .left, .right:
            // Someone who walks to the right shows their right side.
            let sideways = walk != nil && (move.isPan || move.isSlide)
            who += ". Filmed from their \(sideways ? direction + " side" : side.rawValue)."
        }
        lines.append(who)
        if abs(b.position.y - a.position.y) > 0.15, move != .rise, move != .lower {
            lines.append("The lens ends \(m(b.position.y)) off the ground.")
        }
        if feel == .handheld { lines.append("Handheld, with some natural shake.") }
        func lens(_ c: CameraPose) -> Int { Int(((shape == .horizontal ? 10.125 : 16) / tan(c.fov / 2)).rounded()) }
        let first = lens(a), end = lens(b)
        lines.append("Lens: about \(first) mm\(first == end ? "" : " to \(end) mm") on a full-frame camera.")
        return lines
    }

    var lengthText: String { secondsText + (seconds == 1 ? " second" : " seconds") }

    var secondsText: String { seconds == seconds.rounded() ? String(Int(seconds)) : String(format: "%.1f", seconds) }

    /// Things the videographer should confirm instead of treating as decided.
    var openQuestions: [String] {
        var q: [String] = []
        if !guesses.isEmpty { q.append("The editor didn’t say, so the app assumed " + guesses.joined(separator: ", ") + ".") }
        if !leftOut.isEmpty { q.append("Also mentioned, but not shown: " + leftOut.map(\.rawValue).joined(separator: ", ") + ".") }
        if let cannotDraw { q.append("The drawing doesn’t show “\(cannotDraw)”.") }
        return q
    }
}
