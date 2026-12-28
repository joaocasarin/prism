import SwiftUI

struct AppRow: View {
    let entry: AppEntry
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
                    Text(entry.id).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
            }
        }
        .toggleStyle(.switch)
        .accessibilityLabel(entry.name)
    }
}
