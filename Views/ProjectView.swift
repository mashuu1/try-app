import SwiftUI

struct ProjectView: View {
    @Binding var project: Project
    @State private var selected: UUID?
    @State private var time = 0.0
    @State private var playing = false
    @State private var playingAll = false
    @State private var lastTick: Date?
    @State private var describing = false
    @State private var sending = false
    @State private var correction = ""
    @State private var correcting = false
    @State private var notice: String?
    @StateObject private var dictation = Dictation()
    @State private var deletingShot = false
    @FocusState private var typing: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var index: Int? {
        project.shots.firstIndex { $0.id == selected } ?? (project.shots.isEmpty ? nil : 0)
    }

    var body: some View {
        Group {
            if let index, project.shots.indices.contains(index) {
                VStack(spacing: 0) {
                    player(project.shots[index])
                    strip
                    details(index)
                }
            } else {
                ContentUnavailableView {
                    Label("No shots yet", systemImage: "camera.viewfinder")
                } description: {
                    Text("Say or type what the camera should do.")
                } actions: {
                    Button("Describe shots") { describing = true }.buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle($project.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Send to videographer", systemImage: "square.and.arrow.up") { pause(); sending = true }
                    .disabled(project.shots.isEmpty)
                Button("Add shots", systemImage: "plus") { pause(); describing = true }
            }
        }
        .sheet(isPresented: $describing) {
            DescribeView { shots in
                project.shots += shots
                selected = shots.first?.id
                time = 0
                lastTick = nil
                playing = !reduceMotion
            }
        }
        .sheet(isPresented: $sending) { SendView(project: project) }
        .onAppear {
            if project.shots.isEmpty || Demo.screen == "describe" { describing = true }
            if Demo.screen == "send" { sending = true }
        }
        .onDisappear { pause(); dictation.finish() }
        .onChange(of: dictation.text) { _, heard in if !heard.isEmpty { correction = heard } }
        .onChange(of: dictation.problem) { _, problem in if let problem { notice = problem } }
    }

    // MARK: Preview

    private func player(_ shot: Shot) -> some View {
        VStack(spacing: 4) {
            TimelineView(.animation(paused: !playing)) { timeline in
                SceneCanvas(shot: shot, u: min(1, time / shot.seconds))
                    .onChange(of: timeline.date) { _, now in tick(now) }
            }
            .aspectRatio(CGFloat(project.shape.ratio), contentMode: .fit)
            .frame(height: typing ? 150 : project.shape == .vertical ? 290 : nil)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))

            HStack(spacing: 14) {
                Button(playing ? "Pause" : "Play", systemImage: playing ? "pause.fill" : "play.fill") {
                    playing ? pause() : play(all: false)
                }
                .labelStyle(.iconOnly).font(.title2).frame(width: 44, height: 44)
                Slider(value: Binding(get: { min(time, shot.seconds) }, set: { pause(); time = $0 }), in: 0...shot.seconds, label: { Text("Position in shot") })
                Text(String(format: "%.1f s", min(time, shot.seconds))).monospacedDigit().font(.subheadline).foregroundStyle(.secondary)
                if project.shots.count > 1 {
                    Button("Play all") { play(all: true) }.font(.subheadline).lineLimit(1).frame(minHeight: 44)
                }
            }
            .padding(.horizontal)
        }
        // Takes the height it needs before the list below, so no gaps appear around the preview.
        .layoutPriority(1)
    }

    private var strip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(project.shots.enumerated()), id: \.element.id) { i, shot in
                    let current = i == index
                    Button { pause(); choose(shot.id) } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            SceneCanvas(shot: shot, u: shot.stillMoment(ratio: project.shape.ratio))
                                .frame(width: CGFloat(54 * project.shape.ratio), height: 54)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(current ? Ink.camera : Color(.separator), lineWidth: current ? 2 : 1))
                            Text(project.shape == .horizontal ? "\(i + 1). \(shot.move.rawValue.sentence)" : "\(i + 1)").font(.caption).lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Shot \(i + 1), \(shot.move.rawValue)")
                    .accessibilityAddTraits(current ? .isSelected : [])
                    .contextMenu {
                        moveButtons(i)
                        Button("Delete shot", systemImage: "trash", role: .destructive) { pause(); choose(shot.id); deletingShot = true }
                    }
                }
            }
            .padding(.horizontal).padding(.vertical, 6)
        }
    }

    @ViewBuilder private func moveButtons(_ i: Int) -> some View {
        if i > 0 { Button("Move earlier", systemImage: "arrow.left") { move(i, to: i - 1) } }
        if i + 1 < project.shots.count { Button("Move later", systemImage: "arrow.right") { move(i, to: i + 1) } }
    }

    private func move(_ i: Int, to j: Int) {
        guard project.shots.indices.contains(i), project.shots.indices.contains(j) else { return }
        pause()
        if selected == nil { selected = index.map { project.shots[$0].id } }
        project.shots.swapAt(i, j)
    }

    // MARK: Details

    private func details(_ index: Int) -> some View {
        let shot = project.shots[index]
        return List {
            Section {
                HStack {
                    TextField("Slower, and from a lower angle", text: $correction)
                        .focused($typing).submitLabel(.done).onSubmit { correct(shot) }
                        .onChange(of: typing) { _, on in if on { SmartReader.prepare() } }
                    MicButton(dictation: dictation)
                    if correcting { ProgressView() }
                    else { Button("Apply") { correct(shot) }.buttonStyle(.borderless).disabled(correction.trimmingCharacters(in: .whitespaces).isEmpty) }
                }
            } header: {
                Text("Change shot \(index + 1)")
            } footer: {
                if let text = notice ?? ShotReader.missed(shot) { Text(text) }
            }
            Section {
                ForEach(shot.instructions(shape: project.shape), id: \.self) { Text($0) }
            } header: {
                Text("How to film it")
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    if !shot.readByAI.isEmpty { Text("Apple Intelligence understood: \(shot.readByAI.joined(separator: ", ")). Change it if that’s wrong.") }
                    ForEach(shot.openQuestions, id: \.self) { Text($0) }
                }
            }
            Section("From above") {
                MapCanvas(shot: shot, shape: project.shape, u: min(1, time / shot.seconds))
                    .frame(height: 220).listRowInsets(EdgeInsets())
            }
            settings(index)
            Section {
                moveButtons(index)
                Button("Delete shot", systemImage: "trash", role: .destructive) { pause(); deletingShot = true }
            }
        }
        .listStyle(.insetGrouped)
        .scrollDismissesKeyboard(.interactively)
        .confirmationDialog("Delete shot \(index + 1)?", isPresented: $deletingShot, titleVisibility: .visible) {
            Button("Delete shot", role: .destructive) { time = 0; selected = nil; project.shots.removeAll { $0.id == shot.id } }
        } message: {
            Text("This can’t be undone.")
        }
    }

    private func settings(_ index: Int) -> some View {
        Section("Settings") {
            Picker("Camera move", selection: setting(index, \.move)) { ForEach(CameraMove.allCases) { Text($0.rawValue.sentence).tag($0) } }
            if project.shots[index].move.changesSize {
                Picker("Starts as", selection: setting(index, \.from)) { ForEach(Framing.allCases) { Text($0.label.sentence).tag($0) } }
            }
            Picker(project.shots[index].move.changesSize ? "Ends as" : "Framing", selection: setting(index, \.to)) {
                ForEach(Framing.allCases) { Text($0.label.sentence).tag($0) }
            }
            Picker("Angle", selection: setting(index, \.angle)) { ForEach(CameraAngle.allCases) { Text($0.rawValue.sentence).tag($0) } }
            Picker("Seen from", selection: setting(index, \.side)) { ForEach(ViewSide.allCases) { Text($0.rawValue.sentence).tag($0) } }
            Picker("Person", selection: setting(index, \.action)) { ForEach(PersonAction.allCases) { Text($0.rawValue.sentence).tag($0) } }
            Picker("Camera feel", selection: setting(index, \.feel)) { ForEach(CameraFeel.allCases) { Text($0.rawValue.sentence).tag($0) } }
            Picker("People", selection: setting(index, \.people)) { Text("1").tag(1); Text("2").tag(2) }
            Stepper("Length: \(project.shots[index].lengthText)", value: setting(index, \.seconds), in: 1...30, step: 0.5)
            Picker("Frame", selection: $project.shape) { ForEach(FrameShape.allCases) { Text($0.rawValue.sentence).tag($0) } }
        }
    }

    private func setting<Value: Equatable>(_ index: Int, _ key: WritableKeyPath<Shot, Value>) -> Binding<Value> {
        let id = project.shots[index].id, current = project.shots[index][keyPath: key]
        return Binding(
            get: { project.shots.first { $0.id == id }?[keyPath: key] ?? current },
            set: { value in
                guard let i = project.shots.firstIndex(where: { $0.id == id }), project.shots[i][keyPath: key] != value else { return }
                var shot = project.shots[i]
                shot[keyPath: key] = value
                if project.shots[i].people == 2, shot.people == 1, shot.side == .overShoulder { shot.side = .front }
                shot.tidy()
                shot.guesses = []; shot.leftOut = []; shot.readByAI = []; shot.edited = true
                project.shots[i] = shot
                time = min(time, shot.seconds)
            }
        )
    }

    private func correct(_ shot: Shot) {
        let words = correction.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !words.isEmpty, !correcting else { return }
        dictation.finish()
        typing = false
        correcting = true
        notice = nil
        Task {
            let changed = await ShotMaker.change(shot, with: words)
            correcting = false
            guard let changed, let i = project.shots.firstIndex(where: { $0.id == shot.id }) else {
                notice = "I didn’t understand that change. Try “slower”, “closer” or “handheld”."
                return
            }
            project.shots[i] = changed
            correction = ""
            if project.shots[i].id == selected || selected == nil { time = 0; lastTick = nil; playing = !reduceMotion }
        }
    }

    // MARK: Playback

    private func choose(_ id: UUID) { selected = id; time = 0; notice = nil }

    private func pause() { playing = false; playingAll = false; lastTick = nil }

    private func play(all: Bool) {
        guard let index else { return }
        if all, let first = project.shots.first { choose(first.id) }
        else if time >= project.shots[index].seconds { time = 0 }
        lastTick = nil
        playingAll = all
        playing = true
    }

    private func tick(_ now: Date) {
        guard playing, let index else { return }
        if let lastTick { time += min(0.1, max(0, now.timeIntervalSince(lastTick))) }
        lastTick = now
        guard time >= project.shots[index].seconds else { return }
        if playingAll, index + 1 < project.shots.count { choose(project.shots[index + 1].id) } else { pause(); time = project.shots[index].seconds }
    }
}

struct MicButton: View {
    @ObservedObject var dictation: Dictation

    var body: some View {
        Button(dictation.listening ? "Stop listening" : "Speak", systemImage: dictation.listening ? "stop.circle.fill" : "mic.fill") { dictation.toggle() }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .foregroundStyle(dictation.listening ? Ink.camera : Color.accentColor)
            .frame(minWidth: 44, minHeight: 44)
    }
}
