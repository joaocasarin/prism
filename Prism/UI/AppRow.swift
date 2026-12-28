import SwiftUI

struct AppRow: View {
    let entry: AppEntry

    var body: some View {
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
}
