import SwiftUI

/// The same moment from above: where the camera goes and where the person is.
struct MapCanvas: View {
    let shot: Shot
    let shape: FrameShape
    let u: Double

    var body: some View {
        Canvas { context, size in
            context.clip(to: Path(CGRect(origin: .zero, size: size)))
            draw(context, size)
        }
            .clipped()
            .accessibilityElement()
            .accessibilityLabel("Map from above. \(shot.instructions(shape: shape).prefix(2).joined(separator: " "))")
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white))
        let width = Double(size.width), height = Double(size.height)
        let steps = (0...40).map { Double($0) / 40 }
        let ratio = shape.ratio
        let cameras = steps.map { shot.camera(at: $0, steady: true, ratio: ratio).position }
        let people = steps.map { shot.person(at: $0, ratio: ratio) }
        let xs = cameras.map(\.x) + people.map(\.x), zs = cameras.map(\.z) + people.map(\.z)
        let x0 = (xs.min() ?? 0) - 1, x1 = (xs.max() ?? 0) + 1, z0 = (zs.min() ?? 0) - 1, z1 = (zs.max() ?? 0) + 1
        let scale = min(width / (x1 - x0), height / (z1 - z0), 60)
        func point(_ x: Double, _ z: Double) -> CGPoint {
            CGPoint(x: width / 2 + (x - (x0 + x1) / 2) * scale, y: height / 2 + (z - (z0 + z1) / 2) * scale)
        }

        var grid = Path()
        for i in -40...40 {
            let p = point(Double(i), Double(i))
            grid.move(to: CGPoint(x: p.x, y: 0)); grid.addLine(to: CGPoint(x: p.x, y: size.height))
            grid.move(to: CGPoint(x: 0, y: p.y)); grid.addLine(to: CGPoint(x: size.width, y: p.y))
        }
        context.stroke(grid, with: .color(Ink.grid.opacity(0.7)), lineWidth: 0.7)

        func route(_ points: [CGPoint], _ color: Color) {
            var path = Path()
            path.addLines(points)
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 2.5, dash: [6, 5]))
            guard let end = points.last else { return }
            let before = points[max(0, points.count - 8)]
            let endX = Double(end.x), endY = Double(end.y), dx = endX - Double(before.x), dy = endY - Double(before.y)
            guard hypot(dx, dy) > 2 else { return }
            let a = atan2(dy, dx)
            var arrow = Path()
            arrow.addLines([(9.0, 0.0), (7, 2.2), (7, -2.2)].map { r, turn in
                CGPoint(x: endX + r * cos(a + turn), y: endY + r * sin(a + turn))
            })
            arrow.closeSubpath()
            context.fill(arrow, with: .color(color))
        }
        route(people.map { point($0.x, $0.z) }, Ink.subject)
        route(cameras.map { point($0.x, $0.z) }, Ink.camera)

        let now = shot.camera(at: u, ratio: ratio), spot = point(now.position.x, now.position.z)
        let aim = atan2(now.forward.z, now.forward.x), half = atan(tan(now.fov / 2) * ratio)
        var sight = Path()
        sight.move(to: spot)
        for turn in [-half, half] { sight.addLine(to: CGPoint(x: Double(spot.x) + 130 * cos(aim + turn), y: Double(spot.y) + 130 * sin(aim + turn))) }
        sight.closeSubpath()
        context.fill(sight, with: .color(Ink.camera.opacity(0.14)))

        var icon = context
        icon.translateBy(x: spot.x, y: spot.y)
        icon.rotate(by: .radians(aim))
        icon.fill(Path(CGRect(x: -9, y: -6, width: 14, height: 12)), with: .color(Ink.camera))
        var lens = Path()
        lens.addLines([CGPoint(x: 4, y: 0), CGPoint(x: 11, y: -6), CGPoint(x: 11, y: 6)])
        lens.closeSubpath()
        icon.fill(lens, with: .color(Ink.camera))

        func dot(_ x: Double, _ z: Double, _ heading: Double) {
            let c = point(x, z)
            context.fill(Path(ellipseIn: CGRect(x: c.x - 6, y: c.y - 6, width: 12, height: 12)), with: .color(Ink.subject))
            var nose = Path()
            nose.move(to: c)
            nose.addLine(to: CGPoint(x: Double(c.x) + 13 * sin(heading), y: Double(c.y) + 13 * cos(heading)))
            context.stroke(nose, with: .color(Ink.subject), lineWidth: 3)
        }
        let p = shot.person(at: u, ratio: ratio)
        if shot.people == 2, shot.side == .overShoulder {
            dot(p.x, p.z, p.heading)
            dot(now.base.x + 0.1, now.base.z + 1.6, .pi)
        } else if shot.people == 2 {
            let dx = 0.42 * cos(p.heading), dz = 0.42 * sin(p.heading)
            dot(p.x - dx, p.z + dz, p.heading)
            dot(p.x + dx, p.z - dz, p.heading)
        } else {
            dot(p.x, p.z, p.heading)
        }
    }
}
