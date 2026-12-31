import SwiftUI

struct ContentView: View {
    let model: PrismModel

    var body: some View {
        VStack(spacing: 0) {
            AppList(model: model)
            Divider()
            LoginToggle()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .frame(minWidth: 340, minHeight: 320)
    }
}
