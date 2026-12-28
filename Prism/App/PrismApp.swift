import SwiftUI

@main
struct PrismApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        Window("Prism", id: "main") {
            ContentView(model: delegate.model)
        }
        .defaultSize(width: 420, height: 480)
    }
}
