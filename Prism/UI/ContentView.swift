import SwiftUI

struct ContentView: View {
    let model: PrismModel

    var body: some View {
        List(model.entries) { entry in
            AppRow(entry: entry)
        }
        .frame(minWidth: 340, minHeight: 320)
    }
}
