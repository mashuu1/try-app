import SwiftUI
import UIKit

/// The introduction or the app itself, and the question before something is deleted.
struct RootView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        ZStack {
            if let step = store.step {
                IntroView(step: step)
            } else {
                Tabs()
            }
        }
        .background(Look.bg)
        .overlay(alignment: .bottom) { toast }
        .tint(Look.ink)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .preferredColorScheme(store.choices.look == "light" ? .light : store.choices.look == "dark" ? .dark : nil)
        .alert(store.question?.title ?? "", isPresented: asking, presenting: store.question) { question in
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) { question.yes() }
        } message: { question in
            Text(question.note)
        }
        .task { await store.addExamples() }
    }

    private var asking: Binding<Bool> {
        Binding(get: { store.question != nil }, set: { if !$0 { store.question = nil } })
    }

    @ViewBuilder private var toast: some View {
        if let message = store.message {
            Text(message)
                .allo(15, 500)
                .foregroundStyle(Look.bg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(Look.ink, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.horizontal, 24)
                .padding(.bottom, 84)
                .transition(.opacity)
                .allowsHitTesting(false)
                .onAppear { UIAccessibility.post(notification: .announcement, argument: message) }
        }
    }
}

/// The four pages. The bar has icons only; VoiceOver still says their names.
private struct Tabs: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        TabView(selection: $store.page) {
            ProjectsPage().tabItem { icon("projects", "Projects") }.tag(Page.projects)
            StoryboardPage().tabItem { icon("storyboard", "Storyboard") }.tag(Page.storyboard)
            DescribePage().tabItem { icon("describe", "Describe a shot") }.tag(Page.describe)
            SettingsPage().tabItem { icon("settings", "Settings") }.tag(Page.settings)
        }
        .modifier(NewProjectBar())
    }

    private func icon(_ name: String, _ label: String) -> some View {
        Image(uiImage: Icon.picture(name, label: label)).accessibilityLabel(label)
    }
}

/// “Name your new project” sits on the tab bar, like the mini player in Apple Music. Only the Projects page shows it.
private struct NewProjectBar: ViewModifier {
    @EnvironmentObject private var store: Store

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: store.page == .projects && !store.naming) {
                Button { store.naming = true } label: {
                    HStack {
                        if store.newName.isEmpty {
                            Text("Name your new project").slanted(17).foregroundStyle(Look.mute)
                        } else {
                            Text(store.newName).allo(17, 650, round: 100).foregroundStyle(Look.ink).lineLimit(1)
                        }
                        Spacer()
                        Icon("plus", size: 22).foregroundStyle(Look.ink)
                    }
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        } else {
            content
        }
    }

    /// Older iPhones have no place on the bar, so the field always stays above it.
    static var fits: Bool {
        if #available(iOS 26.1, *) { return true }
        return false
    }
}

// MARK: Projects

struct ProjectsPage: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                Text(store.choices.name.isEmpty ? "Projects" : store.choices.name + "’s projects")
                    .title()
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                if store.projects.isEmpty {
                    EmptyPage(icon: "projects", title: "No projects yet", text: "Name your first one below.")
                }
                ForEach(store.projects) { project in ProjectCard(project: project) }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .quietTop()
        .background(Look.bg)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if store.naming || !NewProjectBar.fits { NameField() }
        }
    }
}

private struct ProjectCard: View {
    let project: Project
    @EnvironmentObject private var store: Store

    var body: some View {
        Button { store.show(project) } label: {
            VStack(alignment: .leading, spacing: 0) {
                film.frame(height: 176)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 9) {
                        Text(project.name).allo(21, 750, round: 100).tracking(-0.2).multilineTextAlignment(.leading)
                        if project.example {
                            Text("Example")
                                .allo(14, 600)
                                .foregroundStyle(Look.mute)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 3)
                                .background(Look.fill, in: Capsule())
                        }
                    }
                    Text(project.shots.isEmpty ? "No shots yet" : project.shots.count.shots + ", " + project.seconds.seconds).quiet()
                }
                .padding(EdgeInsets(top: 14, leading: 18, bottom: 16, trailing: 18))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Look.ink)
            .card()
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(Pressed())
        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 22, style: .continuous))
        .contextMenu {
            Button(role: .destructive) { store.askToDelete(project) } label: { Text("Delete project") }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    /// Up to three drawings: a large one and two small ones.
    private var film: some View {
        GeometryReader { room in
            let shots = Array(project.shots.prefix(3))
            let side = (room.size.width - 2) / 3
            HStack(spacing: 2) {
                if shots.isEmpty {
                    Look.fill
                } else {
                    Panel(shots[0], ratio: shots.count == 1 ? 2.27 : shots.count == 2 ? 1.5 : 1.6, height: 400, arrows: store.choices.arrows)
                }
                if shots.count == 2 {
                    Panel(shots[1], ratio: 0.755, height: 400, arrows: store.choices.arrows).frame(width: side)
                }
                if shots.count == 3 {
                    VStack(spacing: 2) {
                        Panel(shots[1], ratio: 1.6, height: 200, arrows: store.choices.arrows)
                        Panel(shots[2], ratio: 1.6, height: 200, arrows: store.choices.arrows)
                    }
                    .frame(width: side)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// The name of a new project. Creating it opens the page that describes its first shot.
private struct NameField: View {
    @EnvironmentObject private var store: Store
    @FocusState private var typing: Bool

    var body: some View {
        HStack(spacing: 8) {
            TextField("Name your new project", text: $store.newName, prompt: Text("Name your new project").foregroundColor(Look.mute))
                .allo(18, 650, round: 100)
                .foregroundStyle(Look.ink)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .focused($typing)
                .onSubmit(create)
            Button { if store.newName.trimmed.isEmpty { typing = true } else { create() } } label: {
                Icon("plus")
                    .foregroundStyle(Look.onKey)
                    .frame(width: 44, height: 44)
                    .background(Look.ink, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(Pressed())
            .accessibilityLabel("Create project")
        }
        .padding(EdgeInsets(top: 4, leading: 22, bottom: 4, trailing: 4))
        .background(Look.card, in: Capsule())
        .overlay { Capsule().strokeBorder(typing ? Look.ink : Look.line, lineWidth: typing ? 2 : 1) }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .onAppear {
            guard store.naming else { return }
            DispatchQueue.main.async { typing = true }
        }
        .onChange(of: typing) { _, on in store.naming = on }
        .onChange(of: store.newName) { _, new in if new.count > 60 { store.newName = String(new.prefix(60)) } }
    }

    /// Done with nothing typed just puts the keyboard away.
    private func create() {
        let new = store.newName.trimmed
        typing = false
        if !new.isEmpty { store.create(new) }
    }
}
