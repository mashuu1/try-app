import SwiftUI
import UIKit

/// The colors of the app. Record red is only ever the camera, plus the logo, switches and deleting.
enum Look {
    static let bg = pair(0xF4F4F2, 0x161616)
    static let card = pair(0xFFFFFF, 0x242423)
    static let ink = pair(0x161616, 0xF4F4F2)
    static let mute = pair(0x63635F, 0xA8A8A3)
    static let line = pair(0xE2E2DE, 0x383836)
    static let fill = pair(0xE7E7E3, 0x343432)
    static let onKey = pair(0xFFFFFF, 0x161616)
    static let red = pair(0xE8352B, 0xE8352B)

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in traits.userInterfaceStyle == .dark ? solid(dark) : solid(light) })
    }

    private static func solid(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
    }
}

// MARK: Letters

/// Allo in one size and weight. It grows with the text size chosen in iPhone Settings.
private struct Letters: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: CGFloat
    private let round: CGFloat

    init(size: CGFloat, weight: CGFloat, round: CGFloat) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: .body)
        self.weight = weight
        self.round = round
    }

    func body(content: Content) -> some View {
        content.font(Font(Allo.font(size, weight: weight, round: round) as CTFont))
    }
}

/// The slanted letters, for the editor's own words and for notes.
private struct SlantedLetters: ViewModifier {
    @ScaledMetric private var size: CGFloat

    init(size: CGFloat) { _size = ScaledMetric(wrappedValue: size, relativeTo: .body) }

    func body(content: Content) -> some View {
        content.font(Font(Allo.oblique(size) as CTFont))
    }
}

extension View {
    func allo(_ size: CGFloat, _ weight: CGFloat = 420, round: CGFloat = 50) -> some View {
        modifier(Letters(size: size, weight: weight, round: round))
    }

    func slanted(_ size: CGFloat) -> some View { modifier(SlantedLetters(size: size)) }

    /// The name of a page.
    func title() -> some View {
        allo(38, 850, round: 100).tracking(-0.7).foregroundStyle(Look.ink).accessibilityAddTraits(.isHeader)
    }

    /// The name of a part of a page.
    func heading() -> some View {
        allo(22, 750, round: 100).tracking(-0.2).foregroundStyle(Look.ink).accessibilityAddTraits(.isHeader)
    }

    func quiet(_ size: CGFloat = 15) -> some View { allo(size).foregroundStyle(Look.mute) }

    func note() -> some View { slanted(14).foregroundStyle(Look.mute) }

    /// Slides out of the way under the clock and the Dynamic Island.
    func quietTop() -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear.frame(height: 0).background(Look.bg)
        }
    }

    /// The black frame around a drawing.
    func framed() -> some View {
        clipShape(RoundedRectangle(cornerRadius: 4))
            .padding(2)
            .background(Look.ink, in: RoundedRectangle(cornerRadius: 6))
    }

    func card(_ corner: CGFloat = 22) -> some View {
        background(Look.card, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}

// MARK: Icons and the name

/// Icons, the name and the letters of the opening, as points (Resources/art.json, made by design/iphone/build.py).
struct Art: Decodable {
    struct Piece: Decodable {
        var d: String
        /// Filled, with holes, and in record red.
        var f: Bool, o: Bool, r: Bool
        /// The width of its line, and whether the ends and corners are round.
        var w: CGFloat, c: Bool, j: Bool
    }
    struct Letter: Decodable { var x: CGFloat, pieces: [Piece] }
    struct Name: Decodable { var cut: String, pieces: [Piece] }

    var icons: [String: [Piece]]
    var name: Name
    var letters: [Letter]
    var camera: [String]

    static let all: Art = {
        guard let file = Bundle.main.url(forResource: "art", withExtension: "json"), let data = try? Data(contentsOf: file),
              let art = try? JSONDecoder().decode(Art.self, from: data) else {
            return Art(icons: [:], name: Name(cut: "", pieces: []), letters: [], camera: [])
        }
        return art
    }()
}

extension Path {
    /// Only M, L, C and Z, all measured from the corner.
    init(points: String) {
        self.init()
        var step = "M"
        var numbers: [CGFloat] = []
        for part in points.split(separator: " ") {
            if let number = Double(part) {
                numbers.append(CGFloat(number))
            } else {
                step = String(part)
                numbers = []
                if step == "Z" { closeSubpath() }
            }
            if step == "M", numbers.count == 2 {
                move(to: CGPoint(x: numbers[0], y: numbers[1]))
                numbers = []
            } else if step == "L", numbers.count == 2 {
                addLine(to: CGPoint(x: numbers[0], y: numbers[1]))
                numbers = []
            } else if step == "C", numbers.count == 6 {
                addCurve(to: CGPoint(x: numbers[4], y: numbers[5]), control1: CGPoint(x: numbers[0], y: numbers[1]), control2: CGPoint(x: numbers[2], y: numbers[3]))
                numbers = []
            }
        }
    }
}

extension GraphicsContext {
    /// Draws one piece of an icon or letter. `scale` makes its line as much larger as `place` makes the piece.
    func paint(_ piece: Art.Piece, _ place: CGAffineTransform, scale: CGFloat, color: GraphicsContext.Shading) {
        let path = Path(points: piece.d).applying(place)
        if piece.f { fill(path, with: color, style: FillStyle(eoFill: piece.o)) }
        if piece.w > 0 {
            let style = StrokeStyle(lineWidth: piece.w * scale, lineCap: piece.c ? .round : .butt, lineJoin: piece.j ? .round : .miter)
            stroke(path, with: color, style: style)
        }
    }
}

/// One of the app's own icons. It takes the color of the text around it.
struct Icon: View {
    let name: String
    var size: CGFloat = 24

    init(_ name: String, size: CGFloat = 24) {
        self.name = name
        self.size = size
    }

    var body: some View {
        Canvas { context, area in
            let scale = area.width / 24
            for piece in Art.all.icons[name] ?? [] {
                context.paint(piece, CGAffineTransform(scaleX: scale, y: scale), scale: scale, color: .foreground)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    /// The same icon as a picture, because the tab bar only takes pictures.
    static func picture(_ name: String, label: String, size: CGFloat = 28) -> UIImage {
        let picture = UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { made in
            let context = made.cgContext
            let scale = size / 24
            context.scaleBy(x: scale, y: scale)
            context.setFillColor(UIColor.black.cgColor)
            context.setStrokeColor(UIColor.black.cgColor)
            for piece in Art.all.icons[name] ?? [] {
                let path = Path(points: piece.d).cgPath
                if piece.f {
                    context.addPath(path)
                    context.fillPath(using: piece.o ? .evenOdd : .winding)
                }
                if piece.w > 0 {
                    context.setLineWidth(piece.w)
                    context.setLineCap(piece.c ? .round : .butt)
                    context.setLineJoin(piece.j ? .round : .miter)
                    context.addPath(path)
                    context.strokePath()
                }
            }
        }
        let icon = picture.withRenderingMode(.alwaysTemplate)
        icon.accessibilityLabel = label
        return icon
    }
}

/// A button in the iPhone's own bar at the top.
struct BarButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(uiImage: Icon.picture(icon, label: label, size: 24))
        }
        .tint(Look.ink)
        .accessibilityLabel(label)
    }
}

/// The name, drawn afloat. The red D is always record red.
struct NameLogo: View {
    var width: CGFloat = 73

    var body: some View {
        Canvas { context, area in
            let scale = area.width / 400
            let place = CGAffineTransform(scaleX: scale, y: scale).translatedBy(x: -6, y: -10)
            // The letters end where the water begins.
            var above = Path(CGRect(x: -20, y: -20, width: 460, height: 200))
            above.addPath(Path(points: Art.all.name.cut))
            for piece in Art.all.name.pieces {
                let color: GraphicsContext.Shading = piece.r ? .color(Look.red) : .foreground
                if piece.w > 15 {
                    var dry = context
                    dry.clip(to: above.applying(place), style: FillStyle(eoFill: true))
                    dry.paint(piece, place, scale: scale, color: color)
                } else {
                    context.paint(piece, place, scale: scale, color: color)
                }
            }
        }
        .frame(width: width, height: width * 0.32)
        .foregroundStyle(Look.ink)
        .accessibilityElement()
        .accessibilityLabel("D.Raft")
    }
}

// MARK: Buttons

/// Dims while a finger is on it.
struct Pressed: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.55 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct RoundButton: View {
    enum Kind { case quiet, solid, record }
    let icon: String
    let label: String
    var kind = Kind.quiet
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Icon(icon)
                .foregroundStyle(kind == .quiet ? Look.ink : kind == .solid ? Look.onKey : Color.white)
                .frame(width: 48, height: 48)
                .background(kind == .quiet ? Look.card : kind == .solid ? Look.ink : Look.red, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(Pressed())
        .accessibilityLabel(label)
    }
}

struct WideButton: View {
    let text: String
    var busy = false
    let action: () -> Void
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(text).allo(17, 600).multilineTextAlignment(.center)
                if busy { ProgressView().tint(Look.onKey) }
            }
            .foregroundStyle(enabled ? Look.onKey : Look.mute)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(enabled ? Look.ink : Look.fill, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(Pressed())
    }
}

/// Speak instead of typing.
struct MicButton: View {
    @ObservedObject var dictation: Dictation
    var label = "Speak instead"

    var body: some View {
        RoundButton(icon: dictation.listening ? "stop" : "mic", label: dictation.listening ? "Stop listening" : label, kind: dictation.listening ? .record : .quiet) {
            dictation.toggle()
        }
    }
}

/// A friendly page with nothing on it yet.
struct EmptyPage: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        VStack(spacing: 8) {
            Icon(icon, size: 64).padding(.bottom, 10)
            Text(title).allo(32, 750, round: 100)
            Text(text).quiet(17)
        }
        .foregroundStyle(Look.ink)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}
