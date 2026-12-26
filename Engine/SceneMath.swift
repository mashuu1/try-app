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
}

struct CameraPose {
    var position: Vec, forward: Vec, right: Vec, up: Vec
    /// Vertical field of view in radians.
    var fov: Double
}

extension Shot {
    /// `u` runs from 0 at the start of the shot to 1 at the end.
    func person(at u: Double) -> PersonPose {
        let speed: Double = action.isRun ? 3 : action.travels ? 1.2 : 0
        let length = speed * seconds
        var p = PersonPose(speed: speed, moving: speed > 0, time: u * seconds)
        if action.entersFrame {
            let k = min(1, u / 0.8)
            p.x = -length * 0.8 * (1 - k)
            p.heading = k < 1 ? .pi / 2 : mix(.pi / 2, 0, ease((u - 0.8) / 0.2))
            p.moving = k < 1
        } else if action.goesToward {
            p.z = -length * (1 - u)
        } else if action.goesAway {
            p.z = -length * u
            p.heading = .pi
        } else if action.goesForward {
            p.z = length * u
        } else if action == .turnsAround {
            p.heading = mix(.pi, 0, ease(limit((u - 0.15) / 0.6, 0, 1)))
        }
        return p
    }

    func camera(at u: Double, steady: Bool = false) -> CameraPose {
        let e = ease(u), p = person(at: u), sign: Double = move.isLeft ? -1 : 1
        let base = move == .follow ? Vec(p.x, 0, p.z) : Vec(0, 0, 0)
        var distance = mix(from.distance, to.distance, e)
        var aim = mix(from.aim, to.aim, e)
        var fov = 40 * Double.pi / 180
        if move.isZoom {
            let wanted = distance
            distance = Framing.clamped(min(from.rawValue, to.rawValue)).distance
            fov = 2 * atan(tan(20 * Double.pi / 180) * wanted / distance)
        }
        if action == .sits { aim -= 0.4 }

        var around: Double
        switch side {
        case .front: around = 0.3
        case .behind: around = .pi - 0.2
        case .left: around = .pi / 2
        case .right: around = -.pi / 2
        case .overShoulder: around = 0.22; distance = max(distance, 2.7)
        }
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
        let sideways = Vec(cos(around), 0, -sin(around))
        if move.isSlide {
            let k = sign * mix(-1, 1, e) * max(0.5, distance * 0.35)
            position += sideways * k
            look += sideways * k
        }
        if move.isPan { look += sideways * (-sign * (1 - e) * distance * 0.9) }
        if move.isTilt { look.y += (move == .tiltUp ? -1 : 1) * (1 - e) * distance * 0.6 }
        if feel == .handheld, !steady {
            let t = u * seconds, j = distance * 0.018
            look.x += j * (sin(t * 5.1) + sin(t * 8.7 + 1))
            look.y += j * (sin(t * 6.3 + 2) + 0.7 * sin(t * 11))
            position.y += 0.02 * sin(t * 7)
        }
        let forward = simd_normalize(look - position)
        let flat = (forward.x * forward.x + forward.z * forward.z).squareRoot()
        let right = Vec(-forward.z / flat, 0, forward.x / flat)
        return CameraPose(position: position, forward: forward, right: right, up: simd_cross(right, forward), fov: fov)
    }

    /// Plain filming directions for the videographer.
    func instructions(shape: FrameShape) -> [String] {
        // The tiny addition makes exact halves such as 0.55 always round up.
        func m(_ v: Double) -> String { String(format: "%.1f m", ((v + 1e-7) * 10).rounded() / 10) }
        let a = camera(at: 0, steady: true), b = camera(at: 1, steady: true), start = person(at: 0)
        var path = 0.0, last = a.position
        for i in 1...40 {
            let next = camera(at: Double(i) / 40, steady: true).position
            path += simd_distance(next, last)
            last = next
        }
        let target = action.entersFrame ? PersonPose() : start
        let gap = hypot(a.position.x - target.x, a.position.z - target.z)
        let time = " over \(lengthText)", direction = move.isLeft ? "left" : "right"
        var lines = ["Start \(m(gap)) from \(action.entersFrame ? "the spot where the person will stop" : "the person"), with the lens \(m(a.position.y)) off the ground."]
        switch move {
        case .still: lines.append("Keep the camera in place for \(lengthText).")
        case .pushIn: lines.append("Move straight in \(m(path))\(time).")
        case .pullOut: lines.append("Move straight back \(m(path))\(time).")
        case .zoomIn, .zoomOut: lines.append("Stay in place and \(move.rawValue)\(time).")
        case .panLeft, .panRight: lines.append("Stay in place and turn the camera \(direction)\(time), ending on the person.")
        case .tiltUp, .tiltDown: lines.append("Stay in place and \(move.rawValue)\(time), ending on the person.")
        case .slideLeft, .slideRight: lines.append("Slide \(m(path)) to the \(direction)\(time) without turning the camera.")
        case .orbitLeft, .orbitRight: lines.append("Circle \(direction) around the person for \(m(path))\(time), about a third of a full circle.")
        case .follow: lines.append("Move with the person for \(m(path))\(time), keeping the same distance.")
        case .rise: lines.append("Raise the camera \(m(path))\(time), keeping the person in frame.")
        case .lower: lines.append("Lower the camera \(m(path))\(time), keeping the person in frame.")
        }
        func article(_ f: Framing) -> String { (f.label.hasPrefix("e") ? "an " : "a ") + f.label }
        lines.append(move.changesSize ? "Go from \(article(from)) to \(article(to)) shot." : "Hold \(article(from)) framing.")
        var who = (people == 2 ? "People: " : "Person: ") + action.rawValue
        switch side {
        case .front: who += "."
        case .behind: who += ". Filmed from behind."
        case .overShoulder: who += ". Filmed over the other person’s shoulder."
        case .left, .right: who += ". Filmed from their \(side.rawValue)."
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
