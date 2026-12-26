import SwiftUI
import simd

enum Ink {
    static let person = Color(red: 0.13, green: 0.16, blue: 0.18)
    static let friend = Color(red: 0.48, green: 0.29, blue: 0.16)
    static let scenery = Color(red: 0.56, green: 0.63, blue: 0.67)
    static let grid = Color(red: 0.74, green: 0.86, blue: 0.93)
    static let camera = Color(red: 0.79, green: 0.23, blue: 0.17)
    static let subject = Color(red: 0.18, green: 0.53, blue: 0.71)
}

/// What the camera sees at one moment of a shot, drawn with stick figures.
struct SceneCanvas: View {
    let shot: Shot
    let u: Double

    var body: some View {
        Canvas { context, size in
            // Video frames don't clip drawings on their own.
            context.clip(to: Path(CGRect(origin: .zero, size: size)))
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white))
            let ratio = size.height > 0 ? Double(size.width / size.height) : 1
            ScenePainter(context: context, size: size, camera: shot.camera(at: u, ratio: ratio)).paint(shot, at: u, ratio: ratio)
        }
        .clipped()
        .accessibilityElement()
        .accessibilityLabel("Preview: \(shot.from.label), \(shot.move.rawValue), person \(shot.action.rawValue)")
    }
}

private struct SceneItem {
    let depth: Double
    let draw: () -> Void
}

private struct ScenePainter {
    let context: GraphicsContext
    let width: Double
    let height: Double
    let camera: CameraPose
    private let near = 0.08
    private var zoom: Double { height / 2 / tan(camera.fov / 2) }

    init(context: GraphicsContext, size: CGSize, camera: CameraPose) {
        self.context = context
        width = Double(size.width)
        height = Double(size.height)
        self.camera = camera
    }

    private func view(_ p: Vec) -> Vec {
        let q = p - camera.position
        return Vec(simd_dot(q, camera.right), simd_dot(q, camera.up), simd_dot(q, camera.forward))
    }

    private func screen(_ v: Vec) -> CGPoint {
        CGPoint(x: width / 2 + v.x / v.z * zoom, y: height / 2 - v.y / v.z * zoom)
    }

    /// Cuts off the part of a line that is behind the camera.
    private func clip(_ a: Vec, _ b: Vec) -> (Vec, Vec)? {
        let a = view(a), b = view(b)
        if a.z < near && b.z < near { return nil }
        func cut(_ p: Vec, _ q: Vec) -> Vec { p + (q - p) * ((near - p.z) / (q.z - p.z)) }
        return (a.z < near ? cut(a, b) : a, b.z < near ? cut(b, a) : b)
    }

    private func line(_ a: Vec, _ b: Vec, _ color: Color, _ thickness: Double) {
        guard let (p, q) = clip(a, b) else { return }
        let thick = limit(thickness * zoom / ((p.z + q.z) / 2), 0.7, height * 0.09)
        var path = Path()
        path.move(to: screen(p))
        path.addLine(to: screen(q))
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: CGFloat(thick), lineCap: .round))
    }

    func paint(_ shot: Shot, at u: Double, ratio: Double) {
        var grid = Path()
        func addLine(_ a: Vec, _ b: Vec) {
            guard let (p, q) = clip(a, b) else { return }
            grid.move(to: screen(p))
            grid.addLine(to: screen(q))
        }
        for i in stride(from: -14.0, through: 20, by: 2) {
            if i <= 14 { for k in stride(from: -14.0, to: 20, by: 2) { addLine(Vec(i, 0, k), Vec(i, 0, k + 2)) } }
            for k in stride(from: -14.0, to: 14, by: 2) { addLine(Vec(k, 0, i), Vec(k + 2, 0, i)) }
        }
        context.stroke(grid, with: .color(Ink.grid), lineWidth: CGFloat(max(0.5, height / 430)))

        // Farther things are drawn first.
        var items: [SceneItem] = []
        func tree(_ x: Double, _ z: Double) {
            items.append(SceneItem(depth: view(Vec(x, 1, z)).z) {
                line(Vec(x, 0, z), Vec(x, 2.6, z), Ink.scenery, 0.07)
                for (side, top) in [(-0.8, 2.3), (0.8, 2.3), (0, 3.6)] { line(Vec(x, 1.4, z), Vec(x + side, top, z), Ink.scenery, 0.04) }
            })
        }
        for z in stride(from: -13.0, through: 19, by: 4) { tree(-9, z); tree(9, z) }
        for x in [-5.0, 0, 5] { tree(x, -14); tree(x + 1.5, 20) }

        func addPerson(_ pose: PersonPose, _ color: Color, _ action: PersonAction) {
            items.append(SceneItem(depth: view(Vec(pose.x, 1, pose.z)).z) { body(pose, color, action) })
        }
        let main = shot.person(at: u, ratio: ratio)
        if shot.people == 2, shot.side == .overShoulder {
            addPerson(main, Ink.person, shot.action)
            // The one whose shoulder we look over stays with the camera, so the other can walk up to them.
            var other = main
            other.x = camera.base.x + 0.1; other.z = camera.base.z + 1.6; other.heading = .pi; other.moving = false
            addPerson(other, Ink.friend, .stands)
        } else if shot.people == 2 {
            let dx = 0.42 * cos(main.heading), dz = 0.42 * sin(main.heading)
            var one = main, two = main
            one.x -= dx; one.z += dz
            two.x += dx; two.z -= dz; two.time += 0.2
            addPerson(one, Ink.person, shot.action)
            addPerson(two, Ink.friend, shot.action)
        } else {
            addPerson(main, Ink.person, shot.action)
        }
        for item in items.sorted(by: { $0.depth > $1.depth }) { item.draw() }
    }

    private func body(_ p: PersonPose, _ color: Color, _ action: PersonAction) {
        let sn = sin(p.heading), cs = cos(p.heading), sits = action == .sits
        /// Side, height and forward distance, measured from the person.
        func at(_ side: Double, _ y: Double, _ ahead: Double) -> Vec {
            Vec(p.x + cs * side + sn * ahead, y, p.z - sn * side + cs * ahead)
        }
        let lift: Double = sits ? -0.42 : action == .jumps ? max(0, sin(p.time * 4)) * 0.45 : 0
        let running = p.speed > 2, phase = p.time * (running ? 11 : 6), swing = p.moving ? (running ? 0.45 : 0.32) : 0
        let limb = 0.055

        if sits {
            line(Vec(p.x - 0.25, 0.45, p.z), Vec(p.x + 0.25, 0.45, p.z), Ink.scenery, 0.06)
            for k in [-0.25, 0.25] { line(Vec(p.x + k, 0, p.z), Vec(p.x + k, 0.45, p.z), Ink.scenery, 0.04) }
        }
        for k in [-1.0, 1] {
            let w = sin(phase) * k * swing, up = p.moving ? max(0, cos(phase) * k) * 0.14 : 0
            let hip = at(0.09 * k, 0.9 + lift, 0)
            let knee = sits ? at(0.11 * k, 0.5, 0.42) : at(0.1 * k, 0.48 + lift + up, w * 0.6 + 0.05)
            let footAhead = sits ? 0.45 : w - up * 0.6, footHeight = sits ? 0.03 : 0.04 + lift + up
            let foot = at(0.1 * k, footHeight, footAhead)
            line(hip, knee, color, limb)
            line(knee, foot, color, limb)
            line(foot, at(0.1 * k, footHeight, footAhead + 0.14), color, limb)
            let waving = action == .waves && k == 1
            let shoulder = at(0.19 * k, 1.4 + lift, 0)
            let elbow = waving ? at(0.42, 1.5, 0.05) : at(0.25 * k, 1.13 + lift, -w * 0.5)
            let hand = waving ? at(0.42 + sin(p.time * 8) * 0.16, 1.82, 0.1) : at(0.24 * k, 0.88 + lift, -w + 0.08)
            line(shoulder, elbow, color, limb * 0.85)
            line(elbow, hand, color, limb * 0.85)
        }
        line(at(0, 0.9 + lift, 0), at(0, 1.48 + lift, 0), color, limb)
        line(at(-0.19, 1.4 + lift, 0), at(0.19, 1.4 + lift, 0), color, limb)
        line(at(-0.09, 0.9 + lift, 0), at(0.09, 0.9 + lift, 0), color, limb)

        let head = view(at(0, 1.64 + lift, 0))
        guard head.z > near else { return }
        let center = screen(head), radius = CGFloat(0.14 * zoom / head.z)
        let circle = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        context.fill(circle, with: .color(.white))
        context.stroke(circle, with: .color(color), lineWidth: CGFloat(limit(0.022 * zoom / head.z, 0.7, height * 0.03)))

        let facing = sn * (camera.position.x - p.x) + cs * (camera.position.z - p.z)
        // Exactly from the side, the face shows.
        if facing > -0.01 {
            for k in [-1.0, 1] {
                let v = view(at(0.048 * k, 1.67 + lift, 0.12))
                guard v.z > near else { continue }
                let eye = screen(v), r = radius * 0.1
                context.fill(Path(ellipseIn: CGRect(x: eye.x - r, y: eye.y - r, width: r * 2, height: r * 2)), with: .color(color))
            }
            line(at(0, 1.65 + lift, 0.13), at(0, 1.61 + lift, 0.16), color, 0.012)
            line(at(-0.04, 1.565 + lift, 0.115), at(0.04, 1.565 + lift, 0.115), color, 0.012)
        } else {
            // Hair lines show that the person faces away.
            var hair = Path()
            for k: CGFloat in [-0.5, 0, 0.5] {
                hair.move(to: CGPoint(x: center.x + k * radius, y: center.y - radius * 0.75))
                hair.addLine(to: CGPoint(x: center.x + k * radius * 0.9, y: center.y + radius * 0.1))
            }
            context.stroke(hair, with: .color(color), lineWidth: max(0.7, radius * 0.07))
        }
    }
}
