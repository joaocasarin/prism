import SwiftUI

struct AppRow: View {
    let entry: AppEntry

    var body: some View {
        HStack {
            Image(nsImage: NSWorkspace.shared.icon(forFile: entry.path))
                .resizable()
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
            Text(entry.name)
            Spacer()
        }
    }
}
