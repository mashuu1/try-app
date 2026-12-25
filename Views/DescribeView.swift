import SwiftUI

struct DescribeView: View {
    let onDone: ([Shot]) -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dictation = Dictation()
    @State private var text = ""
    @State private var beforeSpeech = ""
    @State private var working: Task<Void, Never>?
    @State private var notice: String?
    @FocusState private var typing: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Start wide, then slowly push in to her face as she turns around", text: $text, axis: .vertical)
                        .lineLimit(5...12).focused($typing)
                    HStack {
                        MicButton(dictation: dictation)
                        Text(dictation.listening ? "Listening" : "Speak instead").foregroundStyle(.secondary)
                    }
                } footer: {
                    Text(notice ?? "Say or type “cut to” to start the next shot.")
                }
                Section {
                    Button(action: make) {
                        HStack {
                            Text("Make storyboard")
                            if working != nil { Spacer(); ProgressView() }
                        }
                    }
                    .disabled(working != nil || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("Describe the shots")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
        .onChange(of: dictation.listening) { _, on in if on { beforeSpeech = text; notice = nil } }
        .onChange(of: dictation.text) { _, heard in
            if !heard.isEmpty { text = beforeSpeech.isEmpty ? heard : beforeSpeech + " " + heard }
        }
        .onChange(of: dictation.problem) { _, problem in if let problem { notice = problem } }
        .onDisappear { working?.cancel(); dictation.finish() }
    }

    private func make() {
        dictation.finish()
        typing = false
        working = Task {
            let shots = await ShotMaker.shots(from: text)
            guard !Task.isCancelled else { return }
            working = nil
            if shots.isEmpty { notice = "Describe at least one shot first." }
            else { onDone(shots); dismiss() }
        }
    }
}
