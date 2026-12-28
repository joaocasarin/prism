import SwiftUI

@main
struct PrismApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        Window("Prism", id: "main") {
            ContentView(model: delegate.model)
                .onAppear(perform: showInDock)
                .onDisappear(perform: hideFromDock)
        }
        .defaultSize(width: 420, height: 480)
        .restorationBehavior(.disabled)

        MenuBarExtra("Prism", systemImage: "keyboard") {
            Button("Open Prism") {
                openWindow(id: "main")
                NSApp.activate()
            }
            Divider()
            Button("Quit") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }

    private func showInDock() {
        NSApp.setActivationPolicy(.regular)
        // On first launch, macOS ignores plain activate() for apps that start without a Dock icon.
        NSApp.activate(ignoringOtherApps: true)
    }

    private func hideFromDock() {
        NSApp.setActivationPolicy(.accessory)
    }
}
