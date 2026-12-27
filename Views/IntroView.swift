import SwiftUI

/// The first minute: the opening, a welcome page and three short questions.
struct IntroView: View {
    let step: Int
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var goesBack = false
    /// What was tapped this time. An answer from an earlier day isn't marked for someone who is new.
    @State private var role: String?
    @State private var shape: FrameShape?

    var body: some View {
        Group {
            if step < 0 {
                OpeningView { go(to: 0) }
            } else if step == 0 {
                WelcomeView { go(to: 1) }
            } else {
                VStack(spacing: 0) {
                    top
                    ZStack { question.id(step).transition(slide) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
                .clipped()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Look.bg)
        .onAppear {
            guard store.choices.done else { return }
            role = store.choices.role.isEmpty ? nil : store.choices.role
            shape = store.choices.shape
        }
    }

    private var slide: AnyTransition {
        if calm { return .opacity }
        return .asymmetric(insertion: .opacity.combined(with: .offset(x: goesBack ? -28 : 28)), removal: .identity)
    }

    private func go(to next: Int?, back: Bool = false) {
        goesBack = back
        if next == nil { store.choices.done = true; store.page = .projects }
        withAnimation(step < 0 ? nil : .easeOut(duration: 0.28)) { store.step = next }
    }

    private func onward() { go(to: step < 3 ? step + 1 : nil) }

    private var top: some View {
        HStack {
            RoundButton(icon: "back", label: "Back") { go(to: step - 1, back: true) }
            Spacer()
            HStack(spacing: 6) {
                ForEach(1..<4) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(i < step ? Look.ink : i == step ? Look.red : Look.card)
                        .overlay { if i > step { RoundedRectangle(cornerRadius: 4).strokeBorder(Look.line, lineWidth: 2) } }
                        .frame(width: 25, height: 15)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Step \(step) of 3")
            Spacer()
            Button(action: onward) {
                Text("Skip").allo(17, 600).frame(minWidth: 48, minHeight: 48, alignment: .trailing).contentShape(Rectangle())
            }
            .buttonStyle(Pressed())
        }
        .foregroundStyle(Look.ink)
        .padding(.top, 6)
        .padding(.bottom, 14)
    }

    @ViewBuilder private var question: some View {
        switch step {
        case 1: NameQuestion(next: onward)
        case 2: roles
        default: shapes
        }
    }

    // MARK: What do you do?

    private var roles: some View {
        FittingPage {
            Text(store.choices.name.isEmpty ? "What do you do?" : "Hi \(store.choices.name), what do you do?").title()
            Text("This sets what you see first on each shot.").quiet(17).padding(.top, 10).padding(.bottom, 22)
            VStack(spacing: 12) {
                roleRow("edit", "cut", "I edit", "I describe shots for others to film.")
                roleRow("film", "camera", "I film", "I want to see how to film each shot.")
                roleRow("both", "projects", "I do both", "I plan the shots and film them.")
            }
            .frame(maxHeight: 450)
            .layoutPriority(1)
            Spacer(minLength: 0)
        }
    }

    private func roleRow(_ value: String, _ icon: String, _ title: String, _ text: String) -> some View {
        ChoiceRow(title: title, text: text, chosen: role == value, fills: true) {
            role = value
            store.choices.role = value
            soon(from: 2)
        } art: {
            Icon(icon, size: 38)
                .foregroundStyle(Look.onKey)
                .frame(width: 72, height: 72)
                .background(Look.ink, in: Circle())
        }
    }

    // MARK: Horizontal or vertical?

    private var shapes: some View {
        FittingPage {
            Text("Horizontal or vertical?").title()
            Text("The shape of your new storyboards. You can change it in Settings.").quiet(17).padding(.top, 10).padding(.bottom, 22)
            VStack(spacing: 12) {
                shapeRow(.horizontal, "Horizontal", "YouTube, films, TV", width: 168, height: 338)
                shapeRow(.vertical, "Vertical", "TikTok, Reels, Shorts", width: 95, height: 600)
            }
            Spacer(minLength: 0)
        }
    }

    private func shapeRow(_ value: FrameShape, _ title: String, _ text: String, width: CGFloat, height: Int) -> some View {
        ChoiceRow(title: title, text: text, chosen: shape == value, fills: false) {
            shape = value
            store.choices.shape = value
            soon(from: 3)
        } art: {
            WordsPanel(words: "Full body shot, static, he waves", ratio: value.ratio, height: height)
                .frame(width: width, height: width / CGFloat(value.ratio))
                .framed()
                .frame(width: 172)
        }
    }

    /// One tap answers the question and moves on, after a moment to see what was chosen.
    private func soon(from old: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            if store.step == old { onward() }
        }
    }
}

/// Fills the screen, and scrolls only if the letters are set so large that they don't fit.
struct FittingPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { room in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { content }
                    .frame(maxWidth: .infinity, minHeight: room.size.height, alignment: .topLeading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }
}

/// One large answer.
private struct ChoiceRow<Picture: View>: View {
    let title: String
    let text: String
    let chosen: Bool
    let fills: Bool
    let action: () -> Void
    @ViewBuilder let art: Picture

    var body: some View {
        Button(action: action) {
            HStack(spacing: 18) {
                art
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).allo(24, 750, round: 100).tracking(-0.2)
                    Text(text).quiet()
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Look.ink)
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 92, maxHeight: fills ? .infinity : nil)
            .card(28)
            .overlay { RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Look.ink, lineWidth: chosen ? 3 : 0) }
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(Pressed())
        .padding(1)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

/// A drawing made straight from words.
private struct WordsPanel: View {
    let words: String
    let ratio: Double
    let height: Int
    @State private var plan: String?

    var body: some View {
        ZStack {
            Color.white
            if let plan { Panel(plan: plan, ratio: ratio, height: height, arrows: true) }
        }
        .task { plan = await ShotMaker.shots(from: words, shape: ratio > 1 ? .horizontal : .vertical).first?.plan }
        .accessibilityHidden(true)
    }
}

// MARK: Welcome

private struct WelcomeView: View {
    let next: () -> Void
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var reel = Reel()
    @State private var shown = false
    private static let hero = ["Start wide, push in to her face", "Follow him from behind as he runs", "Orbit around the couple"]

    var body: some View {
        FittingPage {
            ReelView(reel: reel)
                .frame(maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
                .framed()
                .accessibilityElement()
                .accessibilityLabel("A stick figure storyboard that moves as each shot is described")
                .modifier(Arrives(shown: shown, delay: 0, calm: calm))
            HStack(spacing: 8) {
                ReelWords(reel: reel)
                Icon("mic").foregroundStyle(.white).frame(width: 48, height: 48).background(Look.red, in: Circle())
            }
            .padding(EdgeInsets(top: 4, leading: 22, bottom: 4, trailing: 4))
            .frame(minHeight: 56)
            .card(28)
            .accessibilityHidden(true)
            .padding(.top, 18)
            .padding(.bottom, 26)
            .modifier(Arrives(shown: shown, delay: 0.09, calm: calm))
            NameLogo().padding(.bottom, 10).modifier(Arrives(shown: shown, delay: 0.18, calm: calm))
            Text("Rough draft.\nSmooth sailing.").title().modifier(Arrives(shown: shown, delay: 0.25, calm: calm))
            Text("Turn a few words into a moving storyboard, and film day goes your way.")
                .quiet(17)
                .padding(.top, 10)
                .padding(.bottom, 24)
                .modifier(Arrives(shown: shown, delay: 0.32, calm: calm))
            WideButton(text: "Get started", action: next).modifier(Arrives(shown: shown, delay: 0.39, calm: calm))
            Text("No account needed")
                .note()
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .modifier(Arrives(shown: shown, delay: 0.46, calm: calm))
        }
        .foregroundStyle(Look.ink)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .onAppear { shown = true }
        .onDisappear { reel.stop() }
        .task {
            reel.calm = calm
            var shots: [Shot] = []
            for words in WelcomeView.hero {
                let made = await ShotMaker.shots(from: words, shape: .horizontal)
                shots.append(contentsOf: made)
            }
            reel.play(shots)
        }
    }
}

/// Comes into focus as it rises, from top to bottom, in the same order as the opening.
private struct Arrives: ViewModifier {
    let shown: Bool
    let delay: Double
    let calm: Bool

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .blur(radius: shown || calm ? 0 : 9)
            .offset(y: shown || calm ? 0 : 14)
            .animation(calm ? .easeOut(duration: 0.3) : .timingCurve(0.22, 0.8, 0.36, 1, duration: 0.7).delay(delay), value: shown)
    }
}

private struct ReelWords: View {
    @ObservedObject var reel: Reel

    var body: some View {
        Text(reel.words).slanted(19).frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ReelView: View {
    @ObservedObject var reel: Reel

    var body: some View {
        FilmView(film: reel.film)
            .background {
                GeometryReader { room in
                    Color.clear
                        .onAppear { reel.fit(room.size) }
                        .onChange(of: room.size) { _, size in reel.fit(size) }
                }
            }
    }
}

// MARK: What’s your name?

private struct NameQuestion: View {
    let next: () -> Void
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var reel = Reel()
    @State private var name = ""
    @FocusState private var typing: Bool

    var body: some View {
        GeometryReader { room in
            VStack(alignment: .leading, spacing: 0) {
                // The keyboard of a small iPhone needs the room of the figure.
                if room.size.height > 370 { figure }
                question
            }
        }
        .onAppear {
            name = store.choices.name
            typing = true
        }
        .onChange(of: name) { _, new in
            if new.count > 40 { name = String(new.prefix(40)) }
            store.choices.name = String(new.prefix(40)).trimmed
        }
        .onDisappear { reel.stop() }
        .task {
            reel.calm = calm
            reel.play(await ShotMaker.shots(from: "Medium shot, static, she smiles and waves", shape: .horizontal), greeting: true)
        }
    }

    private var figure: some View {
        ReelView(reel: reel)
            .overlay { GeometryReader { room in bubble(in: room.size) } }
            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: .infinity)
            .framed()
            .padding(.bottom, 24)
            .accessibilityElement()
            .accessibilityLabel("A stick figure waving at you")
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("What’s your name?").title()
            TextField("Your name", text: $name, prompt: Text("Your name").foregroundColor(Look.mute))
                .allo(24, 750, round: 100)
                .foregroundStyle(Look.ink)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.next)
                .focused($typing)
                .onSubmit { if !name.trimmed.isEmpty { next() } }
                .padding(.horizontal, 22)
                .frame(minHeight: 66)
                .card(34)
                .overlay { RoundedRectangle(cornerRadius: 34, style: .continuous).strokeBorder(Look.ink, lineWidth: typing ? 2 : 0) }
                .padding(.top, 16)
            Text("It goes on the storyboards you send, so people know who they’re from.")
                .note()
                .padding(.top, 10)
                .padding(.horizontal, 18)
                .fixedSize(horizontal: false, vertical: true)
            WideButton(text: "Continue", action: next)
                .disabled(name.trimmed.isEmpty)
                .padding(.top, 16)
        }
    }

    /// Above the figure when there is room, beside it while the keyboard is open.
    private func bubble(in room: CGSize) -> some View {
        let tall = room.height >= 400
        let words = name.trimmed.isEmpty ? "Hi!" : "Hi, \(name.trimmed)!"
        return Text(words)
            .allo(tall ? 24 : 21, 750, round: 100)
            .foregroundStyle(.white)
            .padding(.horizontal, tall ? 18 : 15)
            .padding(.vertical, tall ? 9 : 8)
            .background(Color(white: 0.086), in: RoundedRectangle(cornerRadius: tall ? 24 : 20, style: .continuous))
            .overlay(alignment: tall ? .bottomTrailing : .topTrailing) {
                Tail(down: tall)
                    .fill(Color(white: 0.086))
                    .frame(width: tall ? 16 : 12, height: tall ? 13 : 14)
                    .offset(x: tall ? -24 : 10, y: tall ? 11 : 14)
            }
            .frame(maxWidth: tall ? 270 : max(80, room.width / 2 - 60), alignment: tall ? .leading : .trailing)
            .frame(width: tall ? room.width - 20 : max(80, room.width / 2 - 46), height: room.height, alignment: tall ? .topLeading : .topTrailing)
            .offset(x: tall ? 20 : 0, y: tall ? 16 : room.height * 0.12)
    }
}

/// The little point of a speech bubble.
private struct Tail: Shape {
    let down: Bool

    func path(in box: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: box.minX, y: box.minY))
        if down {
            path.addLine(to: CGPoint(x: box.maxX, y: box.minY))
            path.addLine(to: CGPoint(x: box.midX, y: box.maxY))
        } else {
            path.addLine(to: CGPoint(x: box.maxX, y: box.midY))
            path.addLine(to: CGPoint(x: box.minX, y: box.maxY))
        }
        path.closeSubpath()
        return path
    }
}
