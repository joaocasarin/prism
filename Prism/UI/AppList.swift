import SwiftUI

struct AppList: View {
    let model: PrismModel

    @AppStorage("showsEnabledApps") private var showsEnabledApps = true
    @AppStorage("showsDisabledApps") private var showsDisabledApps = true

    // Prism's own color, which macOS uses only while the Mac's accent color is Multicolor.
    private let isMulticolor = UserDefaults.standard.object(forKey: "AppleAccentColor") == nil

    var body: some View {
        VStack(spacing: 0) {
            if model.keyboardFailed {
                Label("macOS didn’t let Prism change the keyboard.", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
                    .padding()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Turn on the apps that should use F1–F12 without holding fn.")
                Text("If a game has a launcher, start the game and turn on the game itself.")
            }
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            List {
                section("Enabled", isExpanded: $showsEnabledApps, enabled: true)
                section("Disabled", isExpanded: $showsDisabledApps, enabled: false)
            }
            .scrollContentBackground(.hidden)
        }
        .tint(isMulticolor ? Color(.accent) : nil)
    }

    private func section(_ title: String, isExpanded: Binding<Bool>, enabled: Bool) -> some View {
        DisclosureGroup(title, isExpanded: isExpanded) {
            ForEach(model.entries.filter { model.rules.contains($0.id) == enabled }) { entry in
                let sharesName = model.entries.contains { $0.name == entry.name && $0.id != entry.id }
                AppRow(entry: entry, sharesName: sharesName, usesFunctionKeys: Binding(
                    get: { model.rules.contains(entry.id) },
                    set: { model.setUsesFunctionKeys($0, for: entry) }
                ))
            }
        }
    }
}

/// The screen at the size Orbit gives it, with its own settings and without touching the keyboard.
#Preview {
    let defaults = UserDefaults(suiteName: "PrismPreview")!
    let model = PrismModel(rules: AppRules(defaults: defaults), setKeyboard: { _ in true })
    AppList(model: model)
        .defaultAppStorage(defaults)
        .frame(width: 380, height: 396)
        .onAppear { model.update() }
}
