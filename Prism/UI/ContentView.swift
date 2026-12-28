import SwiftUI

struct ContentView: View {
    let model: PrismModel

    @AppStorage("showsAppsTurnedOn") private var showsAppsTurnedOn = true
    @AppStorage("showsAppsTurnedOff") private var showsAppsTurnedOff = true

    var body: some View {
        VStack(spacing: 0) {
            if model.keyboardFailed {
                Label("macOS didn’t let Prism change the keyboard.", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
                    .padding()
            }
            Text("Turn on the apps that should use F1–F12 without holding fn.")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            List {
                section("F1–F12 on", isExpanded: $showsAppsTurnedOn, turnedOn: true)
                section("F1–F12 off", isExpanded: $showsAppsTurnedOff, turnedOn: false)
            }
            Divider()
            LoginToggle()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .frame(minWidth: 340, minHeight: 320)
    }

    private func section(_ title: String, isExpanded: Binding<Bool>, turnedOn: Bool) -> some View {
        DisclosureGroup(title, isExpanded: isExpanded) {
            ForEach(model.entries.filter { model.rules.contains($0.id) == turnedOn }) { entry in
                AppRow(entry: entry, usesFunctionKeys: Binding(
                    get: { model.rules.contains(entry.id) },
                    set: { model.setUsesFunctionKeys($0, for: entry) }
                ))
            }
        }
    }
}
