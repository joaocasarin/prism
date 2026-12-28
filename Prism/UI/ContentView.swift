import SwiftUI

struct ContentView: View {
    let model: PrismModel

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
            List(model.entries) { entry in
                AppRow(entry: entry, usesFunctionKeys: Binding(
                    get: { model.rules.contains(entry.id) },
                    set: { model.setUsesFunctionKeys($0, for: entry) }
                ))
            }
        }
        .frame(minWidth: 340, minHeight: 320)
    }
}
