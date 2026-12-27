import CoreText
import UIKit

/// A drawing as numbers. The drawing rules (Resources/raft.js) write every line and shape down, and this draws them with Core Graphics.
/// The meaning of each number is listed at the top of design/iphone/brain.js.
struct Sketch {
    var width = 0.0
    var height = 0.0
    var steps: [Double] = []
    var texts: [String] = []
    /// Drawings used as pictures inside this one, for example the soft background behind someone.
    var pages: [Sketch] = []

    private static let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    private static let black = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1)

    /// `detail` is how many dots of the screen one unit of the drawing gets.
    func image(detail: CGFloat) -> CGImage? {
        guard let context = sheet(detail: detail) else { return nil }
        draw(in: context, detail: detail)
        return context.makeImage()
    }

    /// Empty paper. As on a screen, y goes down.
    private func sheet(detail: CGFloat) -> CGContext? {
        guard width > 0, height > 0 else { return nil }
        let across = max(1, Int((CGFloat(width) * detail).rounded())), down = max(1, Int((CGFloat(height) * detail).rounded()))
        let look = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        guard let context = CGContext(data: nil, width: across, height: down, bitsPerComponent: 8, bytesPerRow: 0, space: Sketch.space, bitmapInfo: look) else { return nil }
        context.clear(CGRect(x: 0, y: 0, width: across, height: down))
        context.translateBy(x: 0, y: CGFloat(down))
        context.scaleBy(x: CGFloat(across) / CGFloat(width), y: -CGFloat(down) / CGFloat(height))
        return context
    }

    // MARK: Drawing

    private enum Ink {
        case plain(CGColor)
        case line(CGGradient, CGPoint, CGPoint)
        case ring(CGGradient, CGPoint, CGFloat, CGPoint, CGFloat)
    }

    private struct Pen {
        var place = CGAffineTransform.identity
        var fill = Ink.plain(Sketch.black)
        var stroke = Sketch.black
        var width: CGFloat = 1
        var cap = CGLineCap.butt
        var join = CGLineJoin.miter
        var dash: [CGFloat] = []
        var weight: CGFloat = 400
        var size: CGFloat = 10
        var align = 0
        var middle = false
        var soft: CGFloat = 0
    }

    /// The path is kept in the units of the whole drawing, because filling it must not use it up: the next step may draw its outline.
    func draw(in context: CGContext, detail: CGFloat) {
        var pen = Pen()
        var kept: [Pen] = []
        var path = CGMutablePath()
        var ready: [Int: CGImage] = [:]
        var at = 0
        let steps = self.steps

        func next() -> CGFloat {
            guard at < steps.count else { return 0 }
            at += 1
            return CGFloat(steps[at - 1])
        }
        func point() -> CGPoint {
            let x = next()
            let y = next()
            return CGPoint(x: x, y: y)
        }
        func box() -> CGRect {
            let corner = point()
            let across = next()
            let down = next()
            return CGRect(x: corner.x, y: corner.y, width: across, height: down)
        }
        func color() -> CGColor { Sketch.color(Double(next())) }
        func shade() -> CGGradient? {
            var colors: [CGColor] = [], places: [CGFloat] = []
            for _ in 0..<Int(next()) {
                places.append(next())
                colors.append(color())
            }
            return CGGradient(colorsSpace: Sketch.space, colors: colors as CFArray, locations: places)
        }

        while at < steps.count {
            let step = Int(next())
            switch step {
            case 1:
                context.saveGState()
                kept.append(pen)
            case 2:
                if let last = kept.popLast() {
                    context.restoreGState()
                    pen = last
                }
            case 3:
                let p = point()
                pen.place = pen.place.translatedBy(x: p.x, y: p.y)
            case 4:
                let p = point()
                pen.place = pen.place.scaledBy(x: p.x, y: p.y)
            case 5:
                pen.place = pen.place.rotated(by: next())
            case 6:
                path = CGMutablePath()
            case 7:
                path.move(to: point(), transform: pen.place)
            case 8:
                let p = point()
                if path.isEmpty { path.move(to: p, transform: pen.place) } else { path.addLine(to: p, transform: pen.place) }
            case 9:
                let a = point()
                let b = point()
                let end = point()
                if path.isEmpty { path.move(to: a, transform: pen.place) }
                path.addCurve(to: end, control1: a, control2: b, transform: pen.place)
            case 10:
                let a = point()
                let end = point()
                if path.isEmpty { path.move(to: a, transform: pen.place) }
                path.addQuadCurve(to: end, control: a, transform: pen.place)
            case 11:
                let middle = point()
                let radius = next()
                let from = next()
                let to = next()
                let back = next() > 0
                path.addRelativeArc(center: middle, radius: max(0, radius), startAngle: from, delta: Sketch.turn(from, to, back), transform: pen.place)
            case 12:
                let middle = point()
                let across = next()
                let down = next()
                let turned = next()
                let from = next()
                let to = next()
                let back = next() > 0
                let place = pen.place.translatedBy(x: middle.x, y: middle.y).rotated(by: turned).scaledBy(x: across, y: down)
                path.addRelativeArc(center: .zero, radius: 1, startAngle: from, delta: Sketch.turn(from, to, back), transform: place)
            case 13:
                path.addRect(box(), transform: pen.place)
            case 14:
                if !path.isEmpty { path.closeSubpath() }
            case 15:
                Sketch.fill(path, pen, .winding, in: context)
            case 16:
                Sketch.fill(path, pen, .evenOdd, in: context)
            case 17:
                Sketch.stroke(path, pen, in: context)
            case 18:
                if path.isEmpty {
                    context.clip(to: CGRect.zero)
                } else {
                    context.addPath(path)
                    context.clip()
                }
            case 19:
                let shape = CGMutablePath()
                shape.addRect(box(), transform: pen.place)
                Sketch.fill(shape, pen, .winding, in: context)
            case 20:
                let shape = CGMutablePath()
                shape.addRect(box(), transform: pen.place)
                Sketch.stroke(shape, pen, in: context)
            case 21:
                pen.fill = .plain(color())
            case 22:
                pen.stroke = color()
            case 23:
                let a = point()
                let b = point()
                if let colors = shade() { pen.fill = .line(colors, a, b) }
            case 24:
                let a = point()
                let inner = next()
                let b = point()
                let outer = next()
                if let colors = shade() { pen.fill = .ring(colors, a, inner, b, outer) }
            case 25:
                pen.width = next()
            case 26:
                let kind = Int(next())
                pen.cap = kind == 1 ? .round : kind == 2 ? .square : .butt
            case 27:
                let kind = Int(next())
                pen.join = kind == 1 ? .round : kind == 2 ? .bevel : .miter
            case 28:
                context.setAlpha(next())
            case 29:
                var lengths: [CGFloat] = []
                for _ in 0..<Int(next()) { lengths.append(next()) }
                pen.dash = lengths
            case 30:
                pen.weight = next()
                pen.size = next()
            case 31:
                pen.align = Int(next())
            case 32:
                pen.middle = next() > 0
            case 33, 34:
                let index = Int(next())
                let p = point()
                guard texts.indices.contains(index) else { break }
                let letters = Lettering.shared.outline(texts[index], weight: pen.weight, size: pen.size)
                let left = pen.align == 1 ? letters.width / 2 : pen.align == 2 ? letters.width : 0
                let lower = pen.middle ? pen.size * Allo.middle : 0
                let shape = CGMutablePath()
                shape.addPath(letters.path, transform: pen.place.translatedBy(x: p.x - left, y: p.y + lower))
                if step == 33 { Sketch.fill(shape, pen, .winding, in: context) } else { Sketch.stroke(shape, pen, in: context) }
            case 35:
                let index = Int(next())
                let area = box()
                guard pages.indices.contains(index) else { break }
                let page = pages[index]
                var made: CGImage? = pen.soft > 0 ? nil : ready[index]
                if made == nil {
                    if pen.soft > 0 {
                        made = page.softImage(pen.soft, detail: detail)
                    } else {
                        let larger = min(1.5, max(1, area.width / CGFloat(max(1, page.width))))
                        made = page.image(detail: detail * larger)
                        ready[index] = made
                    }
                }
                guard let picture = made else { break }
                context.saveGState()
                context.concatenate(pen.place)
                context.translateBy(x: area.minX, y: area.maxY)
                context.scaleBy(x: 1, y: -1)
                context.interpolationQuality = .high
                context.draw(picture, in: CGRect(x: 0, y: 0, width: area.width, height: area.height))
                context.restoreGState()
            case 36:
                pen.soft = next()
            default:
                return // a number this version doesn't know: stop instead of drawing something wrong
            }
        }
        for _ in kept { context.restoreGState() }
    }

    private static func fill(_ path: CGPath, _ pen: Pen, _ rule: CGPathFillRule, in context: CGContext) {
        guard !path.isEmpty else { return }
        switch pen.fill {
        case .plain(let color):
            context.setFillColor(color)
            context.addPath(path)
            context.fillPath(using: rule)
        case .line(let colors, let a, let b):
            context.saveGState()
            context.addPath(path)
            context.clip(using: rule)
            context.concatenate(pen.place)
            context.drawLinearGradient(colors, start: a, end: b, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            context.restoreGState()
        case .ring(let colors, let a, let inner, let b, let outer):
            context.saveGState()
            context.addPath(path)
            context.clip(using: rule)
            context.concatenate(pen.place)
            context.drawRadialGradient(colors, startCenter: a, startRadius: inner, endCenter: b, endRadius: outer, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            context.restoreGState()
        }
    }

    private static func stroke(_ path: CGPath, _ pen: Pen, in context: CGContext) {
        guard !path.isEmpty, pen.width > 0 else { return }
        let m = pen.place
        let size = abs(m.a * m.d - m.b * m.c).squareRoot()
        guard size > 0 else { return }
        let across = m.a * m.a + m.b * m.b
        let down = m.c * m.c + m.d * m.d
        let slanted = m.a * m.c + m.b * m.d
        let even = abs(across - down) < 0.0001 * max(across, down) && abs(slanted) < 0.0001 * max(across, down)
        context.setStrokeColor(pen.stroke)
        context.setLineCap(pen.cap)
        context.setLineJoin(pen.join)
        if even {
            context.setLineWidth(pen.width * size)
            context.setLineDash(phase: 0, lengths: pen.dash.map { $0 * size })
            context.addPath(path)
            context.strokePath()
        } else {
            // Squeezed in one direction, so the line itself gets thinner there too.
            var back = m.inverted()
            guard let own = path.copy(using: &back) else { return }
            context.saveGState()
            context.concatenate(m)
            context.setLineWidth(pen.width)
            context.setLineDash(phase: 0, lengths: pen.dash)
            context.addPath(own)
            context.strokePath()
            context.restoreGState()
        }
    }

    /// How far an arc goes from one angle to another. `back` goes the other way around.
    private static func turn(_ from: CGFloat, _ to: CGFloat, _ back: Bool) -> CGFloat {
        let full = 2 * CGFloat.pi
        let way = back ? from - to : to - from
        if way >= full { return back ? -full : full }
        var rest = way.truncatingRemainder(dividingBy: full)
        if rest < 0 { rest += full }
        return back ? -rest : rest
    }

    /// One number holds red, green, blue and how solid the color is.
    private static func color(_ number: Double) -> CGColor {
        let value = Int64(number)
        let red = CGFloat((value >> 24) & 255) / 255
        let green = CGFloat((value >> 16) & 255) / 255
        let blue = CGFloat((value >> 8) & 255) / 255
        return CGColor(srgbRed: red, green: green, blue: blue, alpha: CGFloat(value & 255) / 255)
    }

    // MARK: Out of focus

    /// Three box blurs in a row look like a real lens. The softer the picture, the fewer dots it needs.
    private func softImage(_ radius: CGFloat, detail: CGFloat) -> CGImage? {
        let dots = min(detail, 3.46 / radius)
        let spread = Double(radius * dots)
        let reach = Int((((4 * spread * spread + 1).squareRoot() - 1) / 2).rounded())
        guard let context = sheet(detail: dots) else { return nil }
        draw(in: context, detail: dots)
        if reach > 0, let data = context.data {
            Sketch.blur(data.assumingMemoryBound(to: UInt8.self), width: context.width, height: context.height, row: context.bytesPerRow, reach: reach)
        }
        return context.makeImage()
    }

    private static func blur(_ dots: UnsafeMutablePointer<UInt8>, width: Int, height: Int, row: Int, reach: Int) {
        let size = 2 * reach + 1
        var line = [Int](repeating: 0, count: max(width, height))

        /// One color of one row or column.
        func pass(from start: Int, step: Int, count: Int) {
            for i in 0..<count { line[i] = Int(dots[start + i * step]) }
            var sum = 0
            for i in 0..<min(reach, count) { sum += line[i] }
            for i in 0..<count {
                if i + reach < count { sum += line[i + reach] }
                if i - reach - 1 >= 0 { sum -= line[i - reach - 1] }
                dots[start + i * step] = UInt8(min(255, (sum + reach) / size))
            }
        }
        for _ in 0..<3 {
            for y in 0..<height {
                for color in 0..<4 { pass(from: y * row + color, step: 4, count: width) }
            }
            for x in 0..<width {
                for color in 0..<4 { pass(from: x * 4 + color, step: row, count: height) }
            }
        }
    }
}

/// Letters as shapes, so the text in a drawing is filled and outlined like everything else.
final class Lettering {
    static let shared = Lettering()

    final class Outline {
        let path: CGPath
        let width: CGFloat
        init(path: CGPath, width: CGFloat) {
            self.path = path
            self.width = width
        }
    }

    private let made = NSCache<NSString, Outline>()

    func outline(_ text: String, weight: CGFloat, size: CGFloat) -> Outline {
        let key = "\(weight) \(size) \(text)" as NSString
        if let found = made.object(forKey: key) { return found }
        let font = Allo.font(size, weight: weight)
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font]))
        let path = CGMutablePath()
        for run in CTLineGetGlyphRuns(line) as! [CTRun] {
            let count = CTRunGetGlyphCount(run)
            guard count > 0 else { continue }
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var places = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: 0), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: 0), &places)
            let attributes = CTRunGetAttributes(run) as NSDictionary
            let used = attributes[kCTFontAttributeName as String] as! CTFont
            for i in 0..<count {
                guard let letter = CTFontCreatePathForGlyph(used, glyphs[i], nil) else { continue }
                path.addPath(letter, transform: CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: places[i].x, ty: -places[i].y))
            }
        }
        let outline = Outline(path: path, width: CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)))
        made.setObject(outline, forKey: key)
        return outline
    }
}

/// The app's typeface. One file holds every weight, and `round` goes from crisp (0) to soft (100).
enum Allo {
    /// From the bottom of the letters to the middle of the line, as a part of the size.
    static let middle: CGFloat = 0.3638
    private static let made = NSCache<NSString, UIFont>()

    static func font(_ size: CGFloat, weight: CGFloat = 420, round: CGFloat = 50) -> UIFont {
        let key = "\(size) \(weight) \(round)" as NSString
        if let found = made.object(forKey: key) { return found }
        // The four letters of each axis, as numbers: wght, ROND and opsz.
        let axes: [Int: CGFloat] = [0x77676874: weight, 0x524F4E44: round, 0x6F70737A: min(32, max(9, size))]
        let variation = UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String)
        let descriptor = UIFontDescriptor(fontAttributes: [.name: "AlloVariable-Regular", variation: axes])
        let font = UIFont(descriptor: descriptor, size: size)
        made.setObject(font, forKey: key)
        return font
    }

    static func oblique(_ size: CGFloat) -> UIFont {
        UIFont(name: "Allo-Oblique", size: size) ?? UIFont.italicSystemFont(ofSize: size)
    }
}
