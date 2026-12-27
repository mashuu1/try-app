import Foundation
import SwiftUI

enum FrameShape: String, Codable, CaseIterable {
    case horizontal, vertical
    var ratio: Double { self == .horizontal ? 1.7778 : 0.5625 }
}

struct Shot: Identifiable, Codable, Hashable {
    struct Undo: Codable, Hashable { var name: String, plan: String }
    var id = UUID()
    /// Everything about the shot, as the drawing rules wrote it. They read it again to draw it.
    var plan: String
    /// The editor's own words.
    var text: String
    var seconds: Double
    /// The shot before the last suggestion was used.
    var undo: Undo?

    init?(plan: String) {
        struct Known: Decodable { var text: String?, dur: Double? }
        guard let known = try? JSONDecoder().decode(Known.self, from: Data(plan.utf8)), let seconds = known.dur else { return nil }
        self.plan = plan
        self.text = known.text ?? ""
        self.seconds = seconds
    }

    /// The same shot with new contents.
    func changed(to plan: String) -> Shot? {
        guard var new = Shot(plan: plan) else { return nil }
        new.id = id
        return new
    }
}

struct Project: Identifiable, Codable, Hashable {
    var id = UUID()
    var name = "New project"
    var shape = FrameShape.horizontal
    var example = false
    var shots: [Shot] = []
    /// Suggestions the person has hidden.
    var hush: [String] = []

    var seconds: Double { shots.reduce(0) { $0 + $1.seconds } }
}

/// What people choose in the introduction and in Settings.
struct Choices: Codable, Equatable {
    var look = "auto"
    var arrows = true
    var tips = false
    var shape = FrameShape.horizontal
    var name = ""
    /// edit, film or both. Empty until someone answers.
    var role = ""
    var done = false

    init() {}

    /// A setting that is new in this version starts with its usual value, and the others are kept.
    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self)
        look = try saved.decodeIfPresent(String.self, forKey: .look) ?? look
        arrows = try saved.decodeIfPresent(Bool.self, forKey: .arrows) ?? arrows
        tips = try saved.decodeIfPresent(Bool.self, forKey: .tips) ?? tips
        shape = try saved.decodeIfPresent(FrameShape.self, forKey: .shape) ?? shape
        name = try saved.decodeIfPresent(String.self, forKey: .name) ?? name
        role = try saved.decodeIfPresent(String.self, forKey: .role) ?? role
        done = try saved.decodeIfPresent(Bool.self, forKey: .done) ?? done
    }
}

enum Page: String, CaseIterable { case projects, storyboard, describe, settings }

/// A shot that is open on the Storyboard page.
struct Opened: Hashable {
    var shot: UUID
    var playsAll = false
}

/// A question before something is deleted.
struct Question {
    var title: String
    var note: String
    var yes: () -> Void
}

/// Everything the app knows. It is kept in two small places on the iPhone. There is no account, server or database.
@MainActor
final class Store: ObservableObject {
    @Published var projects: [Project] = [] { didSet { save() } }
    @Published var choices = Choices() { didSet { saveChoices() } }

    @Published var page = Page.projects
    @Published var path: [Opened] = []
    /// The project on the Storyboard and Describe pages.
    @Published var open: UUID?
    /// The words on the Describe page, kept while someone looks at another page.
    @Published var draft = ""
    /// Someone is typing the name of a new project.
    @Published var naming = false
    @Published var newName = ""
    /// Where the introduction is: -1 the opening, 0 welcome, 1 to 3 the questions, nil the app itself.
    @Published var step: Int?
    @Published var message: String?
    @Published var question: Question?

    private let file: URL
    private let defaults: UserDefaults
    private var loading = true

    init(file: URL? = nil, defaults: UserDefaults = .standard) {
        self.file = file ?? URL.documentsDirectory.appending(path: "projects.json")
        self.defaults = defaults
        if let data = defaults.data(forKey: "choices"), let saved = try? JSONDecoder().decode(Choices.self, from: data) { choices = saved }
        load()
        open = projects.first?.id
        step = choices.done ? nil : -1
        loading = false
    }

    // MARK: Projects

    var project: Project? { projects.first { $0.id == open } ?? projects.first }

    func change(_ id: UUID?, _ edit: (inout Project) -> Void) {
        guard let index = projects.firstIndex(where: { $0.id == id }) else { return }
        edit(&projects[index])
    }

    func show(_ project: Project) {
        open = project.id
        path = []
        page = .storyboard
    }

    func create(_ name: String) {
        let project = Project(name: name, shape: choices.shape)
        projects.insert(project, at: 0)
        newName = ""
        open = project.id
        path = []
        page = .describe
    }

    /// Adds shots to the open project, or to a new one if there is none.
    func add(_ shots: [Shot]) {
        if project == nil { projects = [Project(shape: choices.shape)] }
        let id = project?.id
        open = id
        change(id) {
            $0.shots += shots
            $0.example = false
        }
        path = []
        page = .storyboard
    }

    func askToDelete(_ project: Project) {
        let count = project.shots.count
        let note = count == 0 ? "" : count == 1 ? "Its shot will be deleted too. " : "Its \(count) shots will be deleted too. "
        question = Question(title: "Delete “\(project.name)”?", note: note + "You can’t undo this.") { [weak self] in
            guard let self else { return }
            projects.removeAll { $0.id == project.id }
            if open == project.id { open = projects.first?.id }
            path = []
            page = .projects
        }
    }

    func askToDelete(shot id: UUID, in project: Project) {
        guard let index = project.shots.firstIndex(where: { $0.id == id }) else { return }
        let others = project.shots.count - 1
        let note = others == 0 ? "The storyboard will stay, but empty." : others == 1 ? "The other shot will stay." : "The other \(others) shots will stay."
        question = Question(title: "Delete shot \(index + 1)?", note: note + " You can’t undo this.") { [weak self] in
            guard let self else { return }
            path = []
            change(project.id) { $0.shots.removeAll { $0.id == id } }
        }
    }

    func askToStartOver() {
        let count = projects.count
        let what = count == 0 ? "Your name and your settings" : count == 1 ? "Your storyboard, your name and your settings" : "Your \(count) storyboards, your name and your settings"
        question = Question(title: "Delete all your data?", note: what + " will be gone, and D.Raft starts from the beginning. You can’t undo this.") { [weak self] in
            guard let self else { return }
            projects = []
            open = nil
            path = []
            draft = ""
            newName = ""
            choices = Choices()
            page = .projects
            step = -1
        }
    }

    // MARK: Messages

    private var hiding: Task<Void, Never>?

    /// A short message at the bottom. It goes away by itself.
    func say(_ text: String) {
        withAnimation(.easeOut(duration: 0.2)) { message = text }
        hiding?.cancel()
        hiding = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 3_200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) { self?.message = nil }
        }
    }

    // MARK: Examples

    static let examples: [(name: String, shape: FrameShape, text: String)] = [
        ("Garden scene", .horizontal, "Start wide, then slowly push in to her face as she turns around. Cut to a medium shot, the camera follows from behind as she walks for 5 seconds. Cut to a low angle, orbit right around her. Cut to over the shoulder, two people, medium, static. Cut to a close-up, pull out to a wide shot. Cut to she sits, medium, slide left"),
        ("Coffee shop opening", .vertical, "Wide shot, she walks in, pan right. Cut to a medium shot, he waves, handheld. Cut to a close-up, tilt up")
    ]
    private var needsExamples = false

    /// The very first time, two example storyboards show what the app makes.
    func addExamples() async {
        guard needsExamples else { return }
        needsExamples = false
        var made: [Project] = []
        for example in Store.examples {
            let shots = await ShotMaker.shots(from: example.text, shape: example.shape)
            if !shots.isEmpty { made.append(Project(name: example.name, shape: example.shape, example: true, shots: shots)) }
        }
        projects += made
        if open == nil { open = projects.first?.id }
    }

    // MARK: Saving

    private func load() {
        guard FileManager.default.fileExists(atPath: file.path) else {
            needsExamples = true
            return
        }
        do {
            projects = try JSONDecoder().decode([Project].self, from: Data(contentsOf: file))
        } catch {
            // Keep the unreadable file, so nothing is lost when the next save happens.
            let backup = file.deletingLastPathComponent().appending(path: "projects-backup-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: file, to: backup)
            message = "Your saved projects couldn’t be opened. A copy was kept on this iPhone."
        }
    }

    private func save() {
        guard !loading else { return }
        do {
            try JSONEncoder().encode(projects).write(to: file, options: .atomic)
        } catch {
            message = "Your last change couldn’t be saved. Check that this iPhone has free storage."
        }
    }

    private func saveChoices() {
        guard !loading else { return }
        defaults.set(try? JSONEncoder().encode(choices), forKey: "choices")
    }
}

extension Int {
    /// “1 shot”, “6 shots”.
    var shots: String { self == 1 ? "1 shot" : "\(self) shots" }
}

extension Double {
    /// “4”, “2.5”.
    var short: String { formatted(.number.precision(.fractionLength(0...1)).locale(Locale(identifier: "en_US"))) }
    var seconds: String { self == 1 ? "1 second" : "\(short) seconds" }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    /// Starts with a capital letter.
    var capital: String { prefix(1).uppercased() + dropFirst() }
}
