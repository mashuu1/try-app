import SwiftUI

/// One shot: the moving preview, how to film it, and changing it in words.
struct ShotPage: View {
    let opened: Opened
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var calm
    /// Not observed here, because it changes sixty times a second. Only the picture and the play row follow it.
    @State private var projector = Projector()
    @StateObject private var dictation = Dictation()
    /// The shot on screen. “Next shot” and “play all” change it without leaving the page.
    @State private var current: UUID?
    @State private var playsAll = false
    @State private var facts = Facts()
    @State private var left = ""
    @State private var steps: [String] = []
    @State private var advice: Advice?
    @State private var words = ""
    @State private var changing = false
    /// A new plan that looks the same, so the preview goes on instead of starting again.
    @State private var quietPlan: String?
    @FocusState private var typing: Bool

    private var project: Project? { store.project }
    private var index: Int? { project?.shots.firstIndex { $0.id == (current ?? opened.shot) } }
    private var shot: Shot? { index.flatMap { project?.shots[$0] } }

    var body: some View {
        ScrollView {
            if let project, let shot, let index {
                VStack(alignment: .leading, spacing: 0) {
                    preview(project)
                    VStack(alignment: .leading, spacing: 0) {
                        PlayRow(projector: projector) { playsAll = false }
                        said(shot)
                        if store.choices.role == "film" {
                            guide
                            change(shot, project)
                            tips(shot, project)
                        } else {
                            tips(shot, project)
                            change(shot, project)
                            guide
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .foregroundStyle(Look.ink)
                .padding(.bottom, 36)
                .task(id: Asked(plan: shot.plan, tips: store.choices.tips)) { await explain(shot, project.shape) }
                .onChange(of: shot.plan) { _, plan in
                    if plan == quietPlan { projector.refresh(shot) } else { start(shot, project.shape) }
                }
                .onChange(of: index) { _, _ in words = "" }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Look.bg)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { bar }
        .onAppear(perform: begin)
        .onDisappear {
            projector.pause()
            projector.ended = {}
            dictation.finish()
        }
        .onChange(of: current) { _, _ in
            if let shot, let project { start(shot, project.shape) }
        }
        .onChange(of: dictation.text) { _, heard in if !heard.isEmpty { words = heard } }
        .onChange(of: dictation.problem) { _, problem in if let problem { store.say(problem) } }
    }

    private struct Asked: Equatable {
        var plan: String
        var tips: Bool
    }

    private var title: String {
        guard let index, let project else { return "" }
        return "Shot \(index + 1) of \(project.shots.count)"
    }

    @ToolbarContentBuilder private var bar: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text(title).allo(17, 650, round: 100).foregroundStyle(Look.ink)
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            if let index, let project {
                if index + 1 < project.shots.count {
                    BarButton(icon: "next", label: "Next shot") {
                        playsAll = false
                        current = project.shots[index + 1].id
                    }
                }
                BarButton(icon: "trash", label: "Delete this shot") {
                    projector.pause()
                    store.askToDelete(shot: project.shots[index].id, in: project)
                }
            }
        }
    }

    // MARK: Playing

    private func begin() {
        projector.ended = { goOn() }
        guard current == nil else { return }
        playsAll = opened.playsAll
        current = opened.shot
    }

    /// Opening a shot plays it, unless the iPhone is set to less motion.
    private func start(_ shot: Shot, _ shape: FrameShape) {
        projector.load(shot, shape: shape)
        if !calm || playsAll { projector.play() }
    }

    private func goOn() {
        guard playsAll, let project = store.project, let now = project.shots.firstIndex(where: { $0.id == current }), now + 1 < project.shots.count else {
            playsAll = false
            return
        }
        current = project.shots[now + 1].id
    }

    // MARK: What the rules say

    private func explain(_ shot: Shot, _ shape: FrameShape) async {
        let plan = shot.plan, ratio = shape.ratio
        let facts = await Brain.reader.ask(Facts.self, "facts", [plan, ratio]) ?? Facts()
        let steps = await Brain.reader.ask([String].self, "how", [plan, ratio]) ?? []
        guard !Task.isCancelled else { return }
        self.facts = facts
        self.steps = steps.map(ShotPage.together)
        let advice = store.choices.tips ? await Brain.reader.ask(Advice.self, "advice", [plan, ratio]) : nil
        guard !Task.isCancelled else { return }
        self.advice = advice
        let left = await Brain.reader.ask("left", [plan, ratio]) ?? ""
        guard !Task.isCancelled else { return }
        self.left = left
    }

    /// Keeps a number and its unit on one line.
    static func together(_ text: String) -> String {
        text.replacingOccurrences(of: "(\\d) (m|mm|seconds?)\\b", with: "$1\u{00A0}$2", options: .regularExpression)
    }

    // MARK: Parts of the page

    private func preview(_ project: Project) -> some View {
        let wide = project.shape == .horizontal
        return FilmView(film: projector.film)
            .aspectRatio(CGFloat(project.shape.ratio), contentMode: .fit)
            .frame(maxWidth: wide ? .infinity : 236)
            .frame(maxWidth: .infinity)
            .background(wide ? Color.white : Look.fill)
            .accessibilityElement()
            .accessibilityLabel("Moving preview. " + facts.label)
    }

    private func said(_ shot: Shot) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(shot.text.capital).slanted(20)
            if !facts.asked.isEmpty { Text("Changed: " + facts.asked.joined(separator: ", ")).allo(17) }
            if !facts.ai.isEmpty { Text("Apple Intelligence read: " + facts.ai.joined(separator: ", ") + ".").note() }
            if !left.isEmpty { Text(left).note() }
        }
        .padding(.top, 14)
    }

    private func part(_ title: String) -> some View {
        Text(title).heading().padding(.top, 30).padding(.bottom, 11)
    }

    private func change(_ shot: Shot, _ project: Project) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            part("Change this shot")
            HStack(spacing: 8) {
                TextField("Slower, from a lower angle", text: $words, prompt: Text("Slower, from a lower angle").foregroundColor(Look.mute))
                    .allo(17)
                    .submitLabel(.done)
                    .focused($typing)
                    .disabled(changing)
                    .onSubmit { use(shot, project) }
                    .frame(minHeight: 48)
                if changing {
                    ProgressView().frame(width: 48, height: 48)
                } else {
                    MicButton(dictation: dictation, label: "Speak the change")
                }
            }
            .padding(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 4))
            .card(28)
            .overlay { RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Look.ink, lineWidth: typing ? 2 : 0) }
        }
    }

    private func use(_ shot: Shot, _ project: Project) {
        let text = words.trimmed
        dictation.finish()
        guard !text.isEmpty, !changing else { return }
        changing = true
        Task {
            let changed = await ShotMaker.change(shot, with: text, shape: project.shape)
            changing = false
            guard let changed else { return store.say("Try “slower”, “closer” or “handheld”.") }
            words = ""
            replace(shot, with: changed)
        }
    }

    private func replace(_ shot: Shot, with new: Shot) {
        store.change(store.project?.id) { project in
            guard let index = project.shots.firstIndex(where: { $0.id == shot.id }) else { return }
            project.shots[index] = new
        }
    }

    @ViewBuilder private var guide: some View {
        part("How to film it")
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                if index > 0 { Look.line.frame(height: 1) }
                Text(step).allo(18, round: 0).padding(.vertical, 14).fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .card()
        if !facts.guess.isEmpty { Text(facts.guess).note().padding(.top, 10).padding(.horizontal, 18) }
        part("From above")
        FilmView(film: projector.map)
            .aspectRatio(400.0 / 220, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .accessibilityElement()
            .accessibilityLabel("Map of the camera path")
        Text("The camera is red. The person is black.").note().padding(.top, 10).padding(.horizontal, 18)
    }

    // MARK: Suggestions

    /// Shown only when “Shot suggestions” is on. It explains the shot, and each idea is drawn before it is used.
    @ViewBuilder private func tips(_ shot: Shot, _ project: Project) -> some View {
        if store.choices.tips, let advice {
            part("What this shot says")
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(advice.says.enumerated()), id: \.offset) { index, meaning in
                    if index > 0 { Look.line.frame(height: 1) }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meaning.name).allo(18, 750)
                        Text(meaning.say).quiet(16)
                    }
                    .padding(.vertical, 14)
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .card()
            part("What should we feel?")
            feelings(shot, advice)
            if advice.ideas.isEmpty, shot.undo == nil {
                if !advice.now.isEmpty { Text("This shot already says it.").quiet().padding(.top, 14).padding(.horizontal, 18) }
            } else {
                ideas(shot, project, advice).padding(.top, 14)
            }
        }
    }

    private func feelings(_ shot: Shot, _ advice: Advice) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(advice.feels, id: \.self) { name in
                    let on = name == advice.now
                    Button { feel(on ? "" : name, shot) } label: {
                        Text(name)
                            .allo(17, 600)
                            .foregroundStyle(on ? Look.bg : Look.ink)
                            .padding(.horizontal, 18)
                            .frame(minHeight: 44)
                            .background(on ? Look.ink : Look.card, in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(Pressed())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -20)
    }

    private func feel(_ name: String, _ shot: Shot) {
        Task {
            guard let plan = await Brain.reader.ask("feel", [shot.plan, name]), var new = shot.changed(to: plan) else { return }
            new.undo = shot.undo
            quietPlan = plan
            replace(shot, with: new)
        }
    }

    private func ideas(_ shot: Shot, _ project: Project, _ advice: Advice) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let undo = shot.undo {
                Button {
                    if let old = shot.changed(to: undo.plan) { replace(shot, with: old) }
                } label: {
                    HStack(spacing: 14) {
                        Icon("replay")
                        Text("Undo “\(undo.name)”").allo(18, 700)
                        Spacer(minLength: 0)
                    }
                    .padding(EdgeInsets(top: 16, leading: 18, bottom: 16, trailing: 16))
                    .contentShape(Rectangle())
                }
                .buttonStyle(Pressed())
            }
            ForEach(Array(advice.ideas.enumerated()), id: \.element.key) { index, idea in
                if index > 0 || shot.undo != nil { Look.line.frame(height: 1) }
                Button { take(idea, shot) } label: { row(idea, project) }
                    .buttonStyle(Pressed())
                    .accessibilityLabel(idea.name + ". " + idea.why)
            }
        }
        .multilineTextAlignment(.leading)
        .card(28)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func row(_ idea: Advice.Idea, _ project: Project) -> some View {
        let wide = project.shape == .horizontal
        return HStack(spacing: 14) {
            Panel(plan: idea.next, ratio: project.shape.ratio, height: 150, arrows: store.choices.arrows)
                .frame(width: wide ? 112 : 63, height: wide ? 63 : 112)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(idea.name).allo(18, 750)
                Text(idea.why).quiet()
                if !idea.by.isEmpty { Text(idea.by).allo(14, 650).padding(.top, 2) }
            }
            Spacer(minLength: 0)
            Icon("plus")
        }
        .padding(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 16))
        .contentShape(Rectangle())
    }

    private func take(_ idea: Advice.Idea, _ shot: Shot) {
        guard var new = shot.changed(to: idea.next) else { return }
        new.undo = Shot.Undo(name: idea.name, plan: shot.plan)
        replace(shot, with: new)
    }
}

/// Play, pause, and drag to any moment.
private struct PlayRow: View {
    @ObservedObject var projector: Projector
    /// Someone took over, so the other shots don’t follow by themselves.
    let touched: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            RoundButton(icon: projector.playing ? "pause" : "play", label: projector.playing ? "Pause" : "Play", kind: .record) {
                if projector.playing {
                    projector.pause()
                    touched()
                } else {
                    projector.play()
                }
            }
            Slider(value: Binding(get: { projector.moment }, set: { jump($0) }), in: 0...1)
                .tint(Look.red)
                .accessibilityLabel("Position in shot")
                .accessibilityValue(time + " seconds")
            Text(time + " s").allo(17).monospacedDigit().frame(minWidth: 50, alignment: .trailing)
        }
        .padding(.top, 16)
        .padding(.bottom, 6)
    }

    private var time: String { String(format: "%.1f", projector.moment * projector.seconds) }

    private func jump(_ moment: Double) {
        touched()
        projector.jump(to: moment)
    }
}
