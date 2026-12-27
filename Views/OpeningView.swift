import SwiftUI

/// The opening. The name, the raft and the water come in from top to bottom, and last the words to tap.
/// After the tap the words leave one by one, and one big wave lifts the raft away and rolls out of the top.
struct OpeningView: View {
    let next: () -> Void
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var began: Date?
    @State private var left: Date?

    var body: some View {
        TimelineView(.animation(paused: calm)) { line in
            let time = seconds(at: line.date)
            let gone = left.map { line.date.timeIntervalSince($0) } ?? -1
            ZStack(alignment: .bottom) {
                Canvas { context, size in
                    RaftScene.draw(in: context, size: size, time: time, gone: gone, calm: calm)
                }
                TapHint(time: time, gone: gone, calm: calm).padding(.bottom, 34)
            }
        }
        .background(Look.bg)
        .contentShape(Rectangle())
        .onTapGesture(perform: tap)
        .ignoresSafeArea()
        .onAppear { if began == nil { began = Date().addingTimeInterval(0.3) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("D.Raft. Tap to continue")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { next() }
    }

    private func seconds(at date: Date) -> Double {
        if calm { return RaftScene.told + 2 }
        guard let began else { return 0 }
        return max(0, date.timeIntervalSince(began))
    }

    /// An early tap skips to the finished name, the next one continues.
    private func tap() {
        guard !calm else { return next() }
        let time = seconds(at: Date())
        guard left == nil, time > 0.3, let began else { return }
        if time < RaftScene.told {
            self.began = began.addingTimeInterval(time - RaftScene.told)
        } else {
            left = Date()
            DispatchQueue.main.asyncAfter(deadline: .now() + RaftScene.gone) { next() }
        }
    }
}

/// Every picture of the opening depends only on two times in seconds: since it opened, and since the tap (below 0 before it).
/// It is the same scene as in the clickable design, on a sheet 436 wide.
enum RaftScene {
    /// How long one part takes to fade in, when the words to tap begin, and when the wave has left the screen.
    static let soft = 0.7
    static let told = 1.45
    static let gone = 1.6

    static func ramp(_ x: Double, _ from: Double, _ to: Double) -> Double { min(1, max(0, (x - from) / (to - from))) }
    static func drift(_ x: Double) -> Double { 1 - (1 - x) * (1 - x) * (1 - x) }
    static func glide(_ x: Double) -> Double { x * x * (3 - 2 * x) }
    static func arrives(_ time: Double, _ from: Double) -> Double { drift(ramp(time, from, from + soft)) }
    static func leaves(_ gone: Double, _ from: Double) -> Double { glide(ramp(gone, from, from + 0.34)) }

    // MARK: Shapes

    /// Small waves, each 28 wide, or the large ones of the end.
    private static func swell(from x: CGFloat, count: Int, width: CGFloat, height: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: x, y: 0))
        for i in 0..<count {
            let start = x + CGFloat(i) * width
            let tip = i % 2 == 0 ? -height : height
            path.addQuadCurve(to: CGPoint(x: start + width, y: 0), control: CGPoint(x: start + width / 2, y: tip))
        }
        return path
    }

    /// The water below a line of waves.
    private static func sea(_ line: Path, from x: CGFloat, to end: CGFloat) -> Path {
        var path = line
        path.addLine(to: CGPoint(x: end, y: 2000))
        path.addLine(to: CGPoint(x: x, y: 2000))
        path.closeSubpath()
        return path
    }

    private static let waves = swell(from: -112, count: 26, width: 28, height: 15)
    private static let water = sea(waves, from: -112, to: 616)
    private static let farWaves = swell(from: -224, count: 34, width: 28, height: 15)
    private static let bigWaves = swell(from: -436, count: 6, width: 218, height: 72)
    private static let bigWater = sea(bigWaves, from: -436, to: 872)
    private static let mast: Path = {
        var path = Path(CGRect(x: 53, y: 23, width: 12, height: 95))
        path.addEllipse(in: CGRect(x: 53, y: 17, width: 12, height: 12))
        return path
    }()
    private static let sail: Path = {
        var path = Path()
        path.move(to: CGPoint(x: 79, y: 23))
        path.addLine(to: CGPoint(x: 110, y: 23))
        path.addRelativeArc(center: CGPoint(x: 110, y: 66), radius: 43, startAngle: .degrees(-90), delta: .degrees(180))
        path.addLine(to: CGPoint(x: 79, y: 109))
        path.addRelativeArc(center: CGPoint(x: 79, y: 101), radius: 8, startAngle: .degrees(90), delta: .degrees(90))
        path.addLine(to: CGPoint(x: 71, y: 31))
        path.addRelativeArc(center: CGPoint(x: 79, y: 31), radius: 8, startAngle: .degrees(180), delta: .degrees(90))
        path.closeSubpath()
        return path
    }()
    private static let camera: Path = {
        var path = Path()
        for part in Art.all.camera { path.addPath(Path(points: part)) }
        return path
    }()
    private static let ropes: [CGFloat] = [46.75, 163.9, 281.1, 398.25]

    // MARK: The scene

    static func draw(in context: GraphicsContext, size: CGSize, time t: Double, gone o: Double, calm: Bool) {
        guard size.width > 0 else { return }
        let k = size.width / 436
        let h = Double(size.height / k)
        let ink = GraphicsContext.Shading.color(Look.ink)
        let paper = GraphicsContext.Shading.color(Look.bg)
        let deep = GraphicsContext.Shading.color(Look.fill)
        let sheet = CGAffineTransform(scaleX: k, y: k)

        let sway = calm ? 0 : sin(t * 1.9)
        let lean = calm ? 0 : sin(t * 1.9 + 1)
        let flow = calm ? 0 : t
        let level = h * 0.56

        // The wave: one long swell that climbs from below the screen to above it, with the next page right behind its back.
        // The raft floats on whichever water is higher.
        func climb(_ from: Double, _ to: Double) -> Double { h + 60 - (h + 120) * glide(ramp(o, from, to)) }
        let wet = o > 0.4
        let top = climb(0.4, 1.36)
        let run = (t * 190).truncatingRemainder(dividingBy: 436)
        let turn = 2 * Double.pi * (222 + run) / 436
        let gap = level - (top - 36 * sin(turn))
        let up = wet ? (gap + (gap * gap + 900).squareRoot()) / 2 : 0
        let ride = wet ? ramp(gap, -60, 60) : 0

        /// One part. It fades in as it rises, always sharp, and leaves further up and out of focus.
        func part(_ place: CGAffineTransform, _ come: Double, _ leave: Double = 0, full: Double = 1, paint: (GraphicsContext, CGAffineTransform) -> Void) {
            let seen = come * (1 - leave) * full
            guard seen > 0.002 else { return }
            let moved = place.translatedBy(x: 0, y: CGFloat(14 * (1 - come) - 12 * leave))
            var group = context
            group.opacity = seen
            if leave > 0 { group.addFilter(.blur(radius: CGFloat(leave * 9) * k)) }
            group.drawLayer { layer in paint(layer, moved) }
        }
        func thick(_ width: CGFloat) -> StrokeStyle { StrokeStyle(lineWidth: width * k, lineCap: .round, lineJoin: .round) }

        // The raft
        let height = level - 172 - up + 18 * ride + 2.5 * sway
        let tipped = 0.5 * lean * (1 - ride) - 9 * cos(turn) * ride
        let raft = sheet
            .translatedBy(x: -4.5 + 222, y: CGFloat(height) + 137)
            .rotated(by: CGFloat(tipped * Double.pi / 180))
            .translatedBy(x: -222, y: -137)
        part(raft, arrives(t, 0)) { layer, place in layer.fill(mast.applying(place), with: ink) }
        let wind = raft.translatedBy(x: 71, y: 0).scaledBy(x: CGFloat(1 + 0.012 * sway), y: 1).translatedBy(x: -71, y: 0)
        part(wind, arrives(t, 0.07)) { layer, place in
            layer.fill(sail.applying(place), with: .color(Look.red))
            layer.fill(camera.applying(place), with: paper)
        }

        // The name. “f” and “t” share one bar, so they come in as one piece.
        let letters = Art.all.letters
        func write(_ i: Int, on layer: GraphicsContext, _ place: CGAffineTransform) {
            let spot = place.translatedBy(x: letters[i].x, y: 109)
            for piece in letters[i].pieces { layer.paint(piece, spot, scale: k, color: ink) }
        }
        if o < 0 {
            for i in letters.indices.prefix(3) {
                part(raft, arrives(t, 0.16 + Double(i) * 0.08)) { layer, place in write(i, on: layer, place) }
            }
            part(raft, arrives(t, 0.4)) { layer, place in
                for i in letters.indices.dropFirst(3) { write(i, on: layer, place) }
            }
        } else {
            for i in letters.indices {
                part(raft, 1, leaves(o, Double(i) * 0.06)) { layer, place in write(i, on: layer, place) }
            }
        }

        // The logs
        for (i, y) in [CGFloat(115), CGFloat(137)].enumerated() {
            part(raft, arrives(t, 0.62 + Double(i) * 0.1)) { layer, place in
                let log = Path(roundedRect: CGRect(x: 28, y: y, width: 389, height: 17), cornerRadius: 8.5)
                layer.fill(log.applying(place), with: ink)
                for rope in ropes {
                    layer.fill(Path(CGRect(x: rope - 2.75, y: y - 1, width: 5.5, height: 19)).applying(place), with: paper)
                }
            }
        }

        // The water
        let near = -(flow * 46).truncatingRemainder(dividingBy: 56)
        part(sheet.translatedBy(x: CGFloat(near), y: CGFloat(level)), arrives(t, 0.86)) { layer, place in
            layer.fill(water.applying(place), with: deep)
            layer.stroke(waves.applying(place), with: ink, style: thick(8.5))
        }
        let speeds: [Double] = [30, 21, 14], starts: [Double] = [0, 70, 120], depths: [Double] = [58, 112, 168], shades: [Double] = [0.16, 0.12, 0.09]
        let dashes: [[CGFloat]] = [[52, 116], [88, 80], [36, 132]]
        for i in 0..<3 {
            let x = -(flow * speeds[i] + starts[i]).truncatingRemainder(dividingBy: 168)
            part(sheet.translatedBy(x: CGFloat(x), y: CGFloat(level + depths[i])), arrives(t, 1 + Double(i) * 0.1), full: shades[i]) { layer, place in
                // Measured along the wave, which is 1.1673 times as long as it is wide.
                let style = StrokeStyle(lineWidth: 6 * k, lineCap: .round, lineJoin: .round, dash: dashes[i].map { $0 * 1.1673 * k })
                layer.stroke(farWaves.applying(place), with: ink, style: style)
            }
        }

        // The big wave, and the next page behind it
        guard wet else { return }
        let late = (run + 150).truncatingRemainder(dividingBy: 436)
        let tide = sheet.translatedBy(x: CGFloat(-run), y: CGFloat(top))
        let back = sheet.translatedBy(x: CGFloat(-late), y: CGFloat(climb(0.64, gone)))
        context.fill(bigWater.applying(tide), with: deep)
        context.stroke(bigWaves.applying(tide), with: ink, style: thick(8.5))
        context.fill(bigWater.applying(back), with: paper)
        context.stroke(bigWaves.applying(back), with: ink, style: thick(8.5))
    }
}

/// “Tap anywhere to continue”, with a finger that taps.
private struct TapHint: View {
    let time: Double
    let gone: Double
    let calm: Bool

    var body: some View {
        let come = RaftScene.arrives(time, RaftScene.told)
        let leave = RaftScene.leaves(gone, 0.2)
        HStack(spacing: 8) {
            Canvas { context, size in finger(context, size) }
                .frame(width: 35, height: 35)
                .offset(y: -3)
            Text("Tap anywhere to continue").allo(18, 600)
        }
        .foregroundStyle(Look.ink)
        .padding(20)
        .opacity(come * (1 - leave))
        .blur(radius: CGFloat(leave * 9))
        .offset(y: CGFloat(14 * (1 - come) - 12 * leave))
    }

    private func finger(_ context: GraphicsContext, _ size: CGSize) {
        let pieces = Art.all.icons["tap"] ?? []
        let k = size.width / 24
        let sheet = CGAffineTransform(scaleX: k, y: k)
        let since = time - RaftScene.told - RaftScene.soft
        let moves = !calm && since >= 0
        let part = moves ? (since / 1.9).truncatingRemainder(dividingBy: 1) : 0.5
        let press = part < 0.2 ? RaftScene.glide(part / 0.2) : RaftScene.glide(RaftScene.ramp(0.38 - part, 0, 0.18))
        for (i, piece) in pieces.enumerated() {
            if i < pieces.count - 1 {
                context.paint(piece, sheet.translatedBy(x: 0, y: CGFloat(moves ? press * 1.3 : 0)), scale: k, color: .foreground)
            } else {
                // The ring around the fingertip
                let grow = RaftScene.glide(RaftScene.ramp(part, 0.14, 0.32)), fade = RaftScene.glide(RaftScene.ramp(part, 0.78, 1))
                let scale = CGFloat(0.55 + 0.45 * grow + 0.18 * fade)
                var ring = context
                ring.opacity = grow * (1 - fade)
                let place = sheet.translatedBy(x: 10, y: 7.9).scaledBy(x: scale, y: scale).translatedBy(x: -10, y: -7.9)
                ring.paint(piece, place, scale: k * scale, color: .foreground)
            }
        }
    }
}
