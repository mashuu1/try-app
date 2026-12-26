import SwiftUI

struct ProjectListView: View {
    @ObservedObject var store: ProjectStore
    @State private var path: [UUID] = []
    @State private var deleting: Project?

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(store.projects) { project in
                    NavigationLink(value: project.id) {
                        HStack(spacing: 12) {
                            if let shot = project.shots.first {
                                SceneCanvas(shot: shot, u: 0.6)
                                    .frame(width: 80, height: 45)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                                    .accessibilityHidden(true)
                            }
                            VStack(alignment: .leading) {
                                Text(project.name)
                                Text(project.shots.count == 1 ? "1 shot" : "\(project.shots.count) shots")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .onDelete { offsets in deleting = offsets.first.map { store.projects[$0] } }
            }
            .overlay {
                if store.projects.isEmpty {
                    ContentUnavailableView {
                        Label("No projects yet", systemImage: "video")
                    } description: {
                        Text("Describe a shot and watch how the camera should move.")
                    } actions: {
                        Button("New project", action: add).buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Shot visualizer")
            .toolbar {
                Button("New project", systemImage: "plus", action: add)
            }
            .navigationDestination(for: UUID.self) { id in
                if let project = $store.projects.first(where: { $0.wrappedValue.id == id }) {
                    ProjectView(project: project)
                }
            }
            .confirmationDialog("Delete this project?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible, presenting: deleting) { project in
                Button("Delete project", role: .destructive) { store.projects.removeAll { $0.id == project.id } }
            } message: { project in
                Text("“\(project.name)” and its shots will be removed from this iPhone. This can’t be undone.")
            }
            .alert("Problem with saved projects", isPresented: Binding(get: { store.problem != nil }, set: { if !$0 { store.problem = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.problem ?? "")
            }
        }
        .onAppear {
            guard Demo.isOn, Demo.screen != "list" else { return }
            DispatchQueue.main.async { path = store.projects.prefix(1).map(\.id) }
        }
    }

    private func add() {
        let project = Project()
        store.projects.insert(project, at: 0)
        path = [project.id]
    }
}
