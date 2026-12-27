import SwiftUI

@main
struct DRaftApp: App {
    @StateObject private var store = Store(file: Demo.file, defaults: Demo.defaults)

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .task { await Demo.show(store) }
        }
    }
}

/// Opens one page with sample content, for automatic screenshots. Used only when the app starts with "-demo".
enum Demo {
    static let isOn = ProcessInfo.processInfo.arguments.contains("-demo")
    /// The page to photograph, set with "-screen board", for example.
    static let screen = isOn ? UserDefaults.standard.string(forKey: "screen") ?? "projects" : ""
    static let file: URL? = isOn ? FileManager.default.temporaryDirectory.appending(path: "demo-\(UUID().uuidString).json") : nil
    /// A demo starts fresh and leaves the real settings alone.
    static let defaults: UserDefaults = isOn ? UserDefaults(suiteName: "demo-" + UUID().uuidString) ?? .standard : .standard

    @MainActor static func show(_ store: Store) async {
        guard isOn else { return }
        let steps = ["opening": -1, "welcome": 0, "name": 1, "role": 2, "shape": 3]
        store.choices.name = "Sam"
        store.choices.role = "edit"
        store.choices.tips = screen == "tips"
        store.step = steps[screen]
        guard store.step == nil else { return }
        store.choices.done = true
        while store.projects.isEmpty { try? await Task.sleep(nanoseconds: 50_000_000) }
        let project = store.projects[0]
        store.open = project.id
        switch screen {
        case "naming":
            store.naming = true
        case "board", "send":
            store.page = .storyboard
        case "shot", "tips":
            store.page = .storyboard
            store.path = [Opened(shot: project.shots[0].id)]
        case "describe":
            store.draft = "Low angle, a dragon flies over the city. Cut to a close-up, she looks up"
            store.page = .describe
        case "settings":
            store.page = .settings
        default:
            store.page = .projects
        }
    }
}
