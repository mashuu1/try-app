import SwiftUI

/// Words in, drawings out, while someone is still typing or speaking.
struct DescribePage: View {
    @EnvironmentObject private var store: Store
    @StateObject private var dictation = Dictation()
    @State private var shots: [Shot] = []
    @State private var facts: [Facts] = []
    @State private var notes: [String] = []
    /// The words that the drawings belong to, once everything in them has been read.
    @State private var finished: String?
    @State private var adding = false
    @State private var before = ""
    @FocusState private var typing: Bool

    private var shape: FrameShape { store.project?.shape ?? store.choices.shape }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Describe a shot").title().padding(.top, 10).padding(.bottom, 20)
                box
                HStack(spacing: 14) {
                    MicButton(dictation: dictation)
                    Text("Tap to speak. Say or type “cut to” to start the next shot.").quiet()
                }
                .padding(.top, 16)
                if !shots.isEmpty {
                    Text(facts.allSatisfy { $0.missed.contains("any film") } ? "Standard shot" : "Drawn from your words")
                        .heading()
                        .padding(.top, 30)
                        .padding(.bottom, 11)
                    drawings
                    ForEach(Array(notes.enumerated()), id: \.offset) { _, note in Text(note).note().padding(.top, 10) }
                }
                WideButton(text: label, busy: adding, action: add)
                    .disabled(shots.isEmpty || adding)
                    .padding(.top, 24)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .quietTop()
        .background(Look.bg)
        .task(id: Words(text: store.draft, shape: shape, adding: adding)) { await read() }
        .onAppear { SmartReader.prepare() }
        .onDisappear { dictation.finish() }
        .onChange(of: dictation.listening) { _, on in if on { before = store.draft.trimmed } }
        .onChange(of: dictation.text) { _, heard in if !heard.isEmpty { store.draft = before.isEmpty ? heard : before + " " + heard } }
        .onChange(of: dictation.problem) { _, problem in if let problem { store.say(problem) } }
    }

    private struct Words: Equatable {
        var text: String
        var shape: FrameShape
        var adding: Bool
    }

    private static let example = "Start wide, then slowly push in to her face as she turns around"

    private var box: some View {
        TextField(DescribePage.example, text: $store.draft, prompt: Text(DescribePage.example).foregroundColor(Look.mute), axis: .vertical)
            .allo(19)
            .foregroundStyle(Look.ink)
            .lineLimit(4...14)
            .focused($typing)
            .padding(18)
            .frame(minHeight: 148, alignment: .topLeading)
            .card()
            .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Look.ink, lineWidth: typing ? 2 : 0) }
            .contentShape(Rectangle())
            .onTapGesture { typing = true }
            .accessibilityLabel("Shot description")
    }

    private var drawings: some View {
        let column = GridItem(.flexible(), spacing: 14, alignment: .top)
        return LazyVGrid(columns: Array(repeating: column, count: shape == .vertical ? 3 : 2), spacing: 18) {
            // Counted instead of named, so a drawing stays on screen until its next version is ready.
            ForEach(Array(shots.enumerated()), id: \.offset) { index, shot in
                PanelCell(shot: shot, number: index + 1, text: facts.indices.contains(index) ? facts[index].saying : "", ratio: shape.ratio, arrows: store.choices.arrows)
            }
        }
    }

    private var label: String {
        let place = store.project?.name ?? "a new project"
        return shots.count > 1 ? "Add \(shots.count) shots to \(place)" : "Add to \(place)"
    }

    /// First the drawings, then the words that aren’t drawn, and at a real pause Apple Intelligence has a look at what is still open.
    private func read() async {
        guard !adding else { return }
        let text = store.draft, shape = self.shape
        try? await Task.sleep(nanoseconds: 120_000_000)
        guard !Task.isCancelled else { return }
        await show(await ShotMaker.shots(from: text, shape: shape), shape)
        try? await Task.sleep(nanoseconds: 580_000_000)
        guard !Task.isCancelled else { return }
        if let better = await ShotMaker.carefulShots(from: text, shape: shape) { await show(better, shape) }
        guard !Task.isCancelled else { return }
        finished = text
        await explain(shape)
    }

    private func show(_ found: [Shot], _ shape: FrameShape) async {
        var all: [Facts] = []
        for shot in found { all.append(await Brain.reader.ask(Facts.self, "facts", [shot.plan, shape.ratio]) ?? Facts()) }
        guard !Task.isCancelled else { return }
        shots = found
        facts = all
        notes = []
    }

    private func explain(_ shape: FrameShape) async {
        var list: [String] = []
        for (index, shot) in shots.enumerated() {
            let left = await Brain.reader.ask("left", [shot.plan, shape.ratio]) ?? ""
            let read = facts[index].ai.isEmpty ? "" : "Apple Intelligence read: " + facts[index].ai.joined(separator: ", ") + "."
            let note = [read, left, facts[index].missed].filter { !$0.isEmpty }.joined(separator: " ")
            if !note.isEmpty { list.append(shots.count > 1 ? "Shot \(index + 1): \(note)" : note) }
            guard !Task.isCancelled else { return }
        }
        notes = list
    }

    private func add() {
        let text = store.draft, shape = self.shape
        dictation.finish()
        typing = false
        adding = true
        Task {
            var list = shots
            if finished != text {
                if let better = await ShotMaker.carefulShots(from: text, shape: shape) {
                    list = better
                } else {
                    list = await ShotMaker.shots(from: text, shape: shape)
                }
            }
            adding = false
            guard !list.isEmpty else { return }
            store.draft = ""
            shots = []
            notes = []
            store.add(list)
        }
    }
}
