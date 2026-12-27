import SwiftUI

/// One row for each setting, with the choice in use on the right.
struct SettingsPage: View {
    @EnvironmentObject private var store: Store
    @State private var name = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Settings").title().padding(.top, 10).padding(.bottom, 20)
                you
                Text("Storyboards")
                    .allo(15, 500)
                    .foregroundStyle(Look.mute)
                    .padding(.top, 30)
                    .padding(.bottom, 9)
                    .padding(.leading, 20)
                    .accessibilityAddTraits(.isHeader)
                storyboards
                group {
                    Button { store.step = -1 } label: { SettingRow(icon: "replay", title: "Show the intro again") { Icon("next", size: 18).foregroundStyle(Look.mute) } }
                        .buttonStyle(Pressed())
                }
                .padding(.top, 30)
                VStack(spacing: 8) {
                    NameLogo(width: 77)
                    Text("Version " + SettingsPage.version).quiet()
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 28)
                group {
                    Button { store.askToStartOver() } label: { SettingRow(icon: "trash", title: "Delete all data", color: Look.red) { EmptyView() } }
                        .buttonStyle(Pressed())
                }
                .padding(.top, 30)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .quietTop()
        .background(Look.bg)
        .onAppear { name = store.choices.name }
        .onChange(of: name) { _, new in
            if new.count > 40 { name = String(new.prefix(40)) }
            store.choices.name = String(new.prefix(40)).trimmed
        }
    }

    static var version: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "" }

    private var you: some View {
        group {
            HStack(spacing: 16) {
                Icon("person")
                TextField("Your name", text: $name, prompt: Text("Your name").foregroundColor(Look.mute))
                    .allo(18, 560)
                    .textContentType(.givenName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .frame(minHeight: 60)
            }
            .foregroundStyle(Look.ink)
            .padding(.horizontal, 20)
            line
            pick("What you do", role, [Option("edit", "Edit", "cut"), Option("film", "Film", "camera"), Option("both", "Both", "projects")])
            line
            pick("Appearance", $store.choices.look, [Option("auto", "System", "half"), Option("light", "Light", "sun"), Option("dark", "Dark", "moon")])
        }
    }

    private var storyboards: some View {
        group {
            pick("Video shape", shape, [Option("horizontal", "Horizontal", "wide"), Option("vertical", "Vertical", "tall")])
            line
            flip("Camera arrows", "arrow", $store.choices.arrows, color: Look.red)
            line
            flip("Shot suggestions", "bulb", $store.choices.tips)
        }
    }

    private var role: Binding<String> {
        Binding(get: { store.choices.role.isEmpty ? "both" : store.choices.role }, set: { store.choices.role = $0 })
    }

    private var shape: Binding<String> {
        Binding(get: { store.choices.shape.rawValue }, set: { new in
            guard let shape = FrameShape(rawValue: new), shape != store.choices.shape else { return }
            store.choices.shape = shape
            if !store.projects.isEmpty { store.say("Your next projects will be \(shape.rawValue).") }
        })
    }

    // MARK: Rows

    private struct Option: Identifiable {
        let id: String
        let name: String
        let icon: String

        init(_ id: String, _ name: String, _ icon: String) {
            self.id = id
            self.name = name
            self.icon = icon
        }
    }

    private func group<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: 0) { content() }
            .card(28)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var line: some View { Look.line.frame(height: 1).padding(.leading, 60).padding(.trailing, 20) }

    /// Shows the choice in use. A tap opens the iPhone’s own menu.
    private func pick(_ title: String, _ value: Binding<String>, _ options: [Option]) -> some View {
        let now = options.first { $0.id == value.wrappedValue } ?? options[0]
        return Menu {
            Picker(title, selection: value) {
                ForEach(options) { option in
                    Label { Text(option.name) } icon: { Image(uiImage: Icon.picture(option.icon, label: option.name, size: 22)) }
                        .tag(option.id)
                }
            }
            .pickerStyle(.inline)
        } label: {
            SettingRow(icon: now.icon, title: title) {
                HStack(spacing: 6) {
                    Text(now.name).allo(18).foregroundStyle(Look.mute)
                    Icon("updown", size: 18).foregroundStyle(Look.mute)
                }
            }
        }
        .accessibilityLabel(title)
        .accessibilityValue(now.name)
    }

    private func flip(_ title: String, _ icon: String, _ value: Binding<Bool>, color: Color = Look.ink) -> some View {
        SettingRow(icon: icon, title: title, color: color) {
            Toggle(title, isOn: value).labelsHidden().tint(Look.red)
        }
    }
}

private struct SettingRow<End: View>: View {
    let icon: String
    let title: String
    /// Only for the icon.
    var color = Look.ink
    @ViewBuilder let end: End

    var body: some View {
        HStack(spacing: 16) {
            Icon(icon).foregroundStyle(color)
            Text(title).allo(18, 560).foregroundStyle(Look.ink).multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            end
        }
        .padding(.horizontal, 20)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
    }
}
