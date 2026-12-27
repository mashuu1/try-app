import QuartzCore
import SwiftUI

/// Finished drawings, so a page that is opened again doesn't draw them twice.
@MainActor
enum Shelf {
    private static let made: NSCache<NSNumber, CGImage> = {
        let cache = NSCache<NSNumber, CGImage>()
        cache.countLimit = 80
        return cache
    }()

    static func drawing(_ order: Order) async -> CGImage? {
        let key = NSNumber(value: order.hashValue)
        if let found = made.object(forKey: key) { return found }
        guard let picture = await Brain.pen.picture(order) else { return nil }
        made.setObject(picture, forKey: key)
        return picture
    }
}

/// One drawing on paper: the moment that tells the shot best, with a red arrow for the camera move.
struct Panel: View {
    let plan: String
    /// Units of the drawing. 300 high is right for a storyboard.
    let width: Int
    let height: Int
    let arrows: Bool
    @State private var picture: CGImage?

    init(_ shot: Shot, ratio: Double, height: Int = 300, arrows: Bool) { self.init(plan: shot.plan, ratio: ratio, height: height, arrows: arrows) }

    init(plan: String, ratio: Double, height: Int = 300, arrows: Bool) {
        self.plan = plan
        self.width = Int((Double(height) * ratio).rounded())
        self.height = height
        self.arrows = arrows
    }

    private var order: Order { Order(kind: .panel, plan: plan, width: width, height: height, arrows: arrows) }

    var body: some View {
        Paper(picture: picture)
            .task(id: order) { picture = await Shelf.drawing(order) }
    }
}

/// White paper with a drawing on it. In dark mode it is a little less bright.
struct Paper: View {
    let picture: CGImage?

    var body: some View {
        Color.white
            .overlay {
                if let picture { Image(decorative: picture, scale: 1).resizable().interpolation(.high).scaledToFill() }
            }
            .clipped()
            .modifier(EveningPaper())
    }
}

private struct EveningPaper: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View { content.colorMultiply(Color(white: scheme == .dark ? 0.94 : 1)) }
}

/// A moving drawing. Pictures are made in the background, and only the newest one that is needed is drawn next.
final class Film: ObservableObject {
    @Published private(set) var picture: CGImage?
    private var busy = false
    private var waiting: Order?
    private var last: Order?

    func show(_ order: Order) {
        guard !busy else {
            waiting = order
            return
        }
        guard order != last else { return }
        last = order
        busy = true
        Brain.pen.draw(order) { [weak self] picture in
            guard let self else { return }
            if let picture { self.picture = picture }
            self.busy = false
            if let next = self.waiting {
                self.waiting = nil
                self.show(next)
            }
        }
    }
}

struct FilmView: View {
    @ObservedObject var film: Film
    var body: some View { Paper(picture: film.picture) }
}

/// Calls back for every new picture of the screen, with the seconds since the last one.
final class Ticker: NSObject {
    var tick: (Double) -> Void = { _ in }
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0

    var running: Bool { link != nil }

    func start() {
        guard link == nil else { return }
        last = 0
        let link = CADisplayLink(target: self, selector: #selector(next(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func next(_ link: CADisplayLink) {
        let gone = last > 0 ? min(0.1, max(0, link.timestamp - last)) : 0
        last = link.timestamp
        tick(gone)
    }
}

/// Plays one shot: the moving preview and the map seen from above.
final class Projector: ObservableObject {
    /// From 0, the start of the shot, to 1, its end.
    @Published private(set) var moment = 0.0
    @Published private(set) var playing = false
    let film = Film()
    let map = Film()
    /// What happens when the shot has played to its end.
    var ended: () -> Void = {}

    private(set) var seconds = 4.0
    private var plan = ""
    private var shape = FrameShape.horizontal
    private let clock = Ticker()

    init() {
        clock.tick = { [weak self] gone in self?.move(gone) }
    }

    func load(_ shot: Shot, shape: FrameShape) {
        plan = shot.plan
        seconds = max(0.5, shot.seconds)
        self.shape = shape
        moment = 0
        draw()
    }

    /// New contents without starting again.
    func refresh(_ shot: Shot) {
        plan = shot.plan
        seconds = max(0.5, shot.seconds)
        draw()
    }

    func play() {
        if moment >= 1 { moment = 0 }
        playing = true
        clock.start()
    }

    func pause() {
        playing = false
        clock.stop()
    }

    func jump(to moment: Double) {
        pause()
        self.moment = min(1, max(0, moment))
        draw()
    }

    private func move(_ gone: Double) {
        moment = min(1, moment + gone / seconds)
        draw()
        if moment >= 1 {
            pause()
            ended()
        }
    }

    private func draw() {
        guard !plan.isEmpty else { return }
        let width = Int((620 * shape.ratio).rounded())
        film.show(Order(kind: .moving, plan: plan, width: width, height: 620, moment: moment, detail: shape == .horizontal ? 1.2 : 2))
        map.show(Order(kind: .map, plan: plan, width: 400, height: 220, moment: moment, ratio: shape.ratio, detail: 3))
    }
}

/// Shows shots one after the other for the introduction: first the words, then the panel with its arrow, then the camera moves.
final class Reel: ObservableObject {
    @Published private(set) var words = ""
    let film = Film()
    var calm = false

    private var shots: [Shot] = []
    private var index = 0
    private var time = 0.0
    private var size = CGSize.zero
    private var greeting = false
    private let clock = Ticker()

    init() {
        clock.tick = { [weak self] gone in self?.move(gone) }
    }

    func play(_ shots: [Shot], greeting: Bool = false) {
        self.shots = shots
        self.greeting = greeting
        index = 0
        time = 0
        move(0)
        if !calm { clock.start() }
    }

    func stop() { clock.stop() }

    func fit(_ size: CGSize) {
        self.size = size
        if !clock.running { move(0) }
    }

    private func move(_ gone: Double) {
        guard shots.indices.contains(index), size.width > 1, size.height > 1 else { return }
        time += gone
        let shot = shots[index]
        var order = Order(kind: .waiting, plan: shot.plan, width: Int(size.width * 2), height: Int(size.height * 2), detail: 1.5)
        if greeting {
            order.kind = .greeting
            order.moment = calm ? 0.1 : (time / (1.25 * Double.pi)).truncatingRemainder(dividingBy: 1)
            film.show(order)
            return
        }
        if calm {
            show(shot.text)
            order.arrows = true
            film.show(order)
            return
        }
        let typed = Double(shot.text.count) * 0.034
        let moves = typed + 0.8
        let run = min(shot.seconds, 4)
        show(String(shot.text.prefix(Int((time / 0.034).rounded(.up)))))
        if time < moves {
            order.arrows = time >= typed
        } else {
            order.kind = .moving
            order.moment = min(1, (time - moves) / run)
        }
        film.show(order)
        if time > moves + run + 0.7 {
            index = (index + 1) % shots.count
            time = 0
        }
    }

    private func show(_ text: String) { if words != text { words = text } }
}
