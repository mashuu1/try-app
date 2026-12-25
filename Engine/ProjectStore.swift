import Foundation

/// Keeps every project in one file on the phone. No account, server or database.
@MainActor
final class ProjectStore: ObservableObject {
    @Published var projects: [Project] = [] { didSet { save() } }
    @Published var problem: String?
    private let file: URL
    private var loading = true

    init(file: URL? = nil) {
        self.file = file ?? URL.documentsDirectory.appending(path: "projects.json")
        load()
        loading = false
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            projects = try JSONDecoder().decode([Project].self, from: Data(contentsOf: file))
        } catch {
            // Keep the unreadable file so nothing is lost when the next save happens.
            let backup = file.deletingLastPathComponent().appending(path: "projects-backup-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: file, to: backup)
            problem = "Your saved projects couldn’t be opened. A copy was kept on this iPhone."
        }
    }

    private func save() {
        guard !loading else { return }
        do {
            try JSONEncoder().encode(projects).write(to: file, options: .atomic)
        } catch {
            problem = "Your last change couldn’t be saved. Check that this iPhone has free storage."
        }
    }
}
