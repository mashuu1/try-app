import SwiftUI

@main
struct ShotVisualizerApp: App {
    @StateObject private var store = ProjectStore(file: Demo.file)

    var body: some Scene {
        WindowGroup {
            ProjectListView(store: store)
                .onAppear { Demo.fill(store) }
        }
    }
}

/// Sample content for automatic screenshots. Used only when the app starts with "-demo".
enum Demo {
    static let isOn = ProcessInfo.processInfo.arguments.contains("-demo")
    /// Which screen to photograph, set with "-screen list", "describe" or "send".
    static let screen = isOn ? UserDefaults.standard.string(forKey: "screen") : nil
    static let text = "Start wide, then slowly push in to her face as she turns around. Cut to a medium shot, the camera follows from behind as she walks for 5 seconds. Cut to a low angle, orbit right around her."
    static var file: URL? { isOn ? FileManager.default.temporaryDirectory.appending(path: "demo-\(UUID().uuidString).json") : nil }

    @MainActor static func fill(_ store: ProjectStore) {
        guard isOn, store.projects.isEmpty else { return }
        store.projects = [Project(name: "Garden scene", shots: ShotReader.split(text).map { ShotReader.makeShot($0) })]
    }
}
