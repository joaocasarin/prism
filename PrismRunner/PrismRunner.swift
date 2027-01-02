import SwiftUI

/// Runs Prism from Xcode the way Orbit does, in a plain window. Only for development: releases don't include it.
@main
struct PrismRunner: App {
    @NSApplicationDelegateAdaptor private var delegate: RunnerDelegate

    var body: some Scene {
        Window("Prism", id: "main") {
            MoonScreen(moon: delegate.moon)
                .frame(width: 380, height: 396)
        }
        .windowResizability(.contentSize)
    }
}

final class RunnerDelegate: NSObject, NSApplicationDelegate {
    let moon: any OrbitMoon = Prism(host: RunnerHost())

    func applicationDidFinishLaunching(_ notification: Notification) {
        moon.start()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        moon.stop()
    }
}

private struct MoonScreen: NSViewControllerRepresentable {
    let moon: any OrbitMoon

    func makeNSViewController(context: Context) -> NSViewController {
        moon.makeViewController()
    }

    func updateNSViewController(_ controller: NSViewController, context: Context) {}
}

private final class RunnerHost: NSObject, OrbitHost {
    let defaults = UserDefaults.standard
    let folder = FileManager.default.temporaryDirectory

    func log(_ message: String) {
        print(message)
    }
}
