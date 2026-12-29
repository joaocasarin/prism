import SwiftUI

struct AppRow: View {
    let entry: AppEntry
    let sharesName: Bool
    @Binding var usesFunctionKeys: Bool

    var body: some View {
        Toggle(isOn: $usesFunctionKeys) {
            HStack {
                Image(nsImage: NSWorkspace.shared.icon(forFile: entry.path))
                    .resizable()
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)
                VStack(alignment: .leading) {
                    Text(entry.name)
                    Text(entry.id)
                        .font(sharesName ? .callout.bold() : .caption)
                        .foregroundStyle(sharesName ? .primary : .secondary)
                        .lineLimit(1)
                }
                Spacer()
            }
            .opacity(entry.isRunning ? 1 : 0.5)
        }
        .toggleStyle(.switch)
        .accessibilityLabel(sharesName ? "\(entry.name), \(entry.id)" : entry.name)
        .accessibilityHint(entry.isRunning ? "" : "Not open")
    }
}
