import SwiftUI

/// The open project: every shot as a panel, like a storyboard on paper.
struct StoryboardPage: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        NavigationStack(path: $store.path) {
            Board()
                .navigationDestination(for: Opened.self) { opened in ShotPage(opened: opened) }
        }
    }
}

private struct Board: View {
    @EnvironmentObject private var store: Store
    @State private var sending = false
    @State private var tips: [Tip] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let project = store.project {
                    Text(project.name).title().padding(.bottom, 18)
                    if project.shots.isEmpty {
                        empty
                    } else {
                        totals(project)
                        panels(project)
                        suggestions(project)
                    }
                } else {
                    empty
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Look.bg)
        .navigationTitle(store.project?.name ?? "Storyboard")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { bar }
        .sheet(isPresented: $sending) {
            if let project = store.project { SendView(project: project, from: store.choices.name) }
        }
        .onAppear { if Demo.screen == "send" { sending = true } }
        .task(id: Review(on: store.choices.tips, shots: store.project?.shots ?? [], hush: store.project?.hush ?? [])) { await review() }
    }

    @ToolbarContentBuilder private var bar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            BarButton(icon: "back", label: "Back to projects") { store.page = .projects }
        }
        // The large name below already says it.
        ToolbarItem(placement: .principal) { Text("").accessibilityHidden(true) }
        ToolbarItemGroup(placement: .topBarTrailing) {
            if let project = store.project {
                if !project.shots.isEmpty {
                    BarButton(icon: "send", label: "Send to videographer") { sending = true }
                }
                BarButton(icon: "trash", label: "Delete this storyboard") { store.askToDelete(project) }
            }
        }
    }

    private var empty: some View {
        VStack(spacing: 0) {
            EmptyPage(icon: "storyboard", title: "No drawings yet", text: "Describe a shot and its panel appears here.")
            WideButton(text: "Describe a shot") { store.page = .describe }
        }
    }

    private func totals(_ project: Project) -> some View {
        HStack(spacing: 14) {
            RoundButton(icon: "play", label: "Play the whole storyboard", kind: .record) {
                store.path = [Opened(shot: project.shots[0].id, playsAll: true)]
            }
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                total("\(project.shots.count)", project.shots.count == 1 ? "shot" : "shots")
                total(project.seconds.short, project.seconds == 1 ? "second" : "seconds")
            }
            .foregroundStyle(Look.ink)
            .accessibilityElement(children: .combine)
        }
        .padding(.bottom, 22)
    }

    private func total(_ number: String, _ word: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(number).allo(30, 800, round: 100)
            Text(word).allo(30, 250, round: 0)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    private func panels(_ project: Project) -> some View {
        let column = GridItem(.flexible(), spacing: 14, alignment: .top)
        let ratio = project.shape.ratio
        return LazyVGrid(columns: Array(repeating: column, count: project.shape == .vertical ? 3 : 2), spacing: 18) {
            ForEach(Array(project.shots.enumerated()), id: \.element.id) { index, shot in
                Button { store.path = [Opened(shot: shot.id)] } label: {
                    PanelCell(shot: shot, number: index + 1, text: shot.text.capital, ratio: ratio, arrows: store.choices.arrows)
                }
                .buttonStyle(Pressed())
                .contextMenu {
                    Button(role: .destructive) { store.askToDelete(shot: shot.id, in: project) } label: { Text("Delete shot") }
                }
            }
            Button { store.page = .describe } label: {
                VStack(alignment: .leading, spacing: 9) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Look.fill)
                        .aspectRatio(CGFloat(ratio), contentMode: .fit)
                        .overlay { Icon("plus", size: 30) }
                    Text("Add a shot").allo(16, 600).multilineTextAlignment(.leading)
                }
                .foregroundStyle(Look.ink)
                .contentShape(Rectangle())
            }
            .buttonStyle(Pressed())
        }
    }

    // MARK: Suggestions

    private struct Review: Equatable {
        var on: Bool
        var shots: [Shot]
        var hush: [String]
    }

    private struct Solved: Decodable {
        /// Which of the old shots this is, or -1 for a new one.
        var from: Int
        var plan: String
    }

    @ViewBuilder private func suggestions(_ project: Project) -> some View {
        if store.choices.tips, !tips.isEmpty {
            Text("Suggestions").heading().padding(.top, 30).padding(.bottom, 11)
            VStack(spacing: 12) {
                ForEach(tips) { tip in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text(tip.name).allo(18, 750)
                            Spacer()
                            Button { store.change(project.id) { $0.hush.append(tip.id) } } label: {
                                Icon("close").frame(width: 44, height: 44).contentShape(Rectangle())
                            }
                            .buttonStyle(Pressed())
                            .accessibilityLabel("Hide this suggestion")
                        }
                        Text(tip.why).quiet(16)
                        Text(tip.by).allo(14, 650).padding(.top, 5)
                        WideButton(text: tip.doing) { solve(tip, in: project) }.padding(.top, 14)
                    }
                    .foregroundStyle(Look.ink)
                    .padding(EdgeInsets(top: 10, leading: 18, bottom: 18, trailing: 18))
                    .card(28)
                }
            }
        }
    }

    private func review() async {
        guard store.choices.tips, let project = store.project, !project.shots.isEmpty else {
            tips = []
            return
        }
        let shots = ShotMaker.json(project.shots.map(\.plan))
        let found = await Brain.reader.ask([Tip].self, "review", [shots, ShotMaker.json(project.hush), project.shape.ratio])
        if !Task.isCancelled { tips = found ?? [] }
    }

    private func solve(_ tip: Tip, in project: Project) {
        Task {
            let shots = ShotMaker.json(project.shots.map(\.plan))
            guard let list = await Brain.reader.ask([Solved].self, "solve", [shots, ShotMaker.json(project.hush), tip.id, project.shape.ratio]) else { return }
            var made: [Shot] = []
            for one in list {
                if project.shots.indices.contains(one.from) {
                    let old = project.shots[one.from]
                    guard old.plan != one.plan else {
                        made.append(old)
                        continue
                    }
                    if let new = old.changed(to: one.plan) { made.append(new) }
                } else if let new = Shot(plan: one.plan) {
                    made.append(new)
                }
            }
            guard made.count == list.count else { return }
            store.change(project.id) { $0.shots = made }
            store.say(Board.done(tip.doing))
        }
    }

    /// “Add a reaction” becomes “Added a reaction.”
    private static func done(_ doing: String) -> String {
        let words = ["Use": "Using", "Cut": "Cutting", "Show": "Showing", "Add": "Added", "Make": "Made", "Turn": "Turned", "Hold": "Held", "Push": "Pushing", "Shorten": "Shortened"]
        guard let first = doing.split(separator: " ").first, let word = words[String(first)] else { return doing + "." }
        return word + doing.dropFirst(first.count) + "."
    }
}

/// One panel with its number, length and words.
struct PanelCell: View {
    let shot: Shot
    let number: Int
    let text: String
    let ratio: Double
    let arrows: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Panel(shot, ratio: ratio, arrows: arrows)
                .aspectRatio(CGFloat(ratio), contentMode: .fit)
                .framed()
            HStack(alignment: .firstTextBaseline) {
                Text("\(number)").allo(22, 850, round: 100).foregroundStyle(Look.ink)
                Spacer(minLength: 6)
                Text(shot.seconds.short + " s").quiet()
            }
            .padding(.top, 7)
            Text(text)
                .quiet(14)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Shot \(number), \(shot.seconds.seconds). \(text)")
    }
}
