import Foundation
import JavaScriptCore
import UIKit

/// The drawing rules. They are one tested file (Resources/raft.js), the same one that draws the clickable design, so both always draw alike.
/// The iPhone's own JavaScriptCore runs it inside the app: no web page and no internet. Core Graphics draws what it answers (Sketch.swift).
final class Brain {
    /// One reads the words and the other draws, so a moving picture never waits for a long sentence.
    static let reader = Brain(name: "D.Raft reads")
    static let pen = Brain(name: "D.Raft draws")

    private let worker: Worker
    // Everything below is only touched by the worker.
    private var context: JSContext?
    private var raft: JSValue?
    private var problem: String?

    init(name: String) {
        worker = Worker(name: name)
        worker.add { [weak self] in self?.load() }
    }

    private func load() {
        guard let file = Bundle.main.url(forResource: "raft", withExtension: "js"),
              let code = try? String(contentsOf: file, encoding: .utf8),
              let context = JSContext() else { return }
        context.exceptionHandler = { [weak self] _, error in
            self?.problem = error?.toString() ?? "unknown problem"
        }
        let width: @convention(block) (String, Double, Double) -> Double = { text, weight, size in
            Double(Lettering.shared.outline(text, weight: CGFloat(weight), size: CGFloat(size)).width)
        }
        context.setObject(unsafeBitCast(width, to: AnyObject.self), forKeyedSubscript: "textWidth" as NSString)
        _ = context.evaluateScript(code, withSourceURL: file)
        if let problem { NSLog("D.Raft: the drawing rules did not start. %@", problem) }
        self.context = context
        raft = context.objectForKeyedSubscript("raft")
    }

    private func call(_ name: String, _ values: [Any]) -> JSValue? {
        problem = nil
        let result = raft?.invokeMethod(name, withArguments: values)
        if let problem {
            NSLog("D.Raft: %@ did not work. %@", name, problem)
            return nil
        }
        return result
    }

    // MARK: Words

    /// Asks the rules for a text. Nil means they could not answer.
    func ask(_ name: String, _ values: [Any]) async -> String? {
        await withCheckedContinuation { (done: CheckedContinuation<String?, Never>) in
            worker.add { done.resume(returning: self.call(name, values)?.toString()) }
        }
    }

    /// Asks the rules for an answer with several parts.
    func ask<Answer: Decodable>(_ type: Answer.Type, _ name: String, _ values: [Any]) async -> Answer? {
        guard let text = await ask(name, values) else { return nil }
        return try? JSONDecoder().decode(type, from: Data(text.utf8))
    }

    // MARK: Drawings

    /// Draws in the background. The finished picture arrives on the main thread.
    func draw(_ order: Order, done: @escaping (CGImage?) -> Void) {
        worker.add {
            let picture = self.sketch(order)?.image(detail: order.detail)
            DispatchQueue.main.async { done(picture) }
        }
    }

    func picture(_ order: Order) async -> CGImage? {
        await withCheckedContinuation { (done: CheckedContinuation<CGImage?, Never>) in
            worker.add { done.resume(returning: self.sketch(order)?.image(detail: order.detail)) }
        }
    }

    func numbers(_ order: Order) async -> Sketch? {
        await withCheckedContinuation { (done: CheckedContinuation<Sketch?, Never>) in
            worker.add { done.resume(returning: self.sketch(order)) }
        }
    }

    /// Only for the worker.
    private func sketch(_ order: Order) -> Sketch? {
        let key = String(order.plan.hashValue)
        if call("has", [key])?.toBool() != true { _ = call("hold", [key, order.plan]) }
        let width = Double(order.width), height = Double(order.height)
        let answer: JSValue?
        switch order.kind {
        case .moving: answer = call("picture", [key, width, height, order.moment, order.arrows])
        case .panel: answer = call("panel", [key, width, height, order.arrows])
        case .waiting: answer = call("posedAt", [key, width, height, order.arrows])
        case .greeting: answer = call("greeting", [key, width, height, order.moment])
        case .map: answer = call("map", [key, width, height, order.moment, order.ratio])
        }
        guard let answer, let context else { return nil }
        return Sketch(answer, in: context)
    }
}

/// What to draw, and how large.
struct Order: Hashable {
    enum Kind { case moving, panel, waiting, greeting, map }
    var kind = Kind.panel
    /// The shot, as the rules wrote it.
    var plan: String
    /// In units of the drawing.
    var width: Int
    var height: Int
    /// From 0, the start of the shot, to 1, its end.
    var moment = 0.0
    var arrows = false
    /// The shape of the video, needed for the map.
    var ratio = 1.7778
    /// Dots on the screen for one unit.
    var detail: CGFloat = 1.3
}

extension Sketch {
    /// Copies the numbers out of the rules' memory.
    init?(_ value: JSValue, in context: JSContext) {
        guard let raw = context.jsGlobalContextRef,
              let list = value.objectForKeyedSubscript("d"),
              let numbers = JSValueToObject(raw, list.jsValueRef, nil) else { return nil }
        self.init()
        let count = JSObjectGetTypedArrayLength(raw, numbers, nil)
        if count > 0, let bytes = JSObjectGetTypedArrayBytesPtr(raw, numbers, nil) {
            steps = Array(UnsafeBufferPointer(start: bytes.assumingMemoryBound(to: Double.self), count: count))
        }
        width = value.objectForKeyedSubscript("w")?.toDouble() ?? 0
        height = value.objectForKeyedSubscript("h")?.toDouble() ?? 0
        texts = (value.objectForKeyedSubscript("texts")?.toArray() as? [String]) ?? []
        if let list = value.objectForKeyedSubscript("pages") {
            let count = Int(list.objectForKeyedSubscript("length")?.toInt32() ?? 0)
            for i in 0..<count {
                guard let page = list.objectForKeyedSubscript(String(i)), let sketch = Sketch(page, in: context) else { return nil }
                pages.append(sketch)
            }
        }
    }
}

/// Does its jobs one after the other on a thread of its own. The rules need more room than the iPhone gives its shared background threads.
final class Worker {
    private let lock = NSCondition()
    private var jobs: [() -> Void] = []

    init(name: String) {
        let thread = Thread { [weak self] in
            while let job = self?.next() {
                autoreleasepool { job() }
            }
        }
        thread.name = name
        thread.stackSize = 16 * 1024 * 1024
        thread.qualityOfService = .userInitiated
        thread.start()
    }

    func add(_ job: @escaping () -> Void) {
        lock.lock()
        jobs.append(job)
        lock.signal()
        lock.unlock()
    }

    private func next() -> (() -> Void)? {
        lock.lock()
        while jobs.isEmpty { lock.wait() }
        let job = jobs.removeFirst()
        lock.unlock()
        return job
    }
}
