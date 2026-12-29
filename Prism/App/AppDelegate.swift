import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = PrismModel()

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Two copies would overwrite each other's saved apps and keyboard mode.
        // Tests run inside Prism, so they must start even if another copy is open.
        let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        guard !isTesting, let openCopy = NSRunningApplication.otherPrism, let url = openCopy.bundleURL else { return }
        NSWorkspace.shared.open(url)
        // terminate() would reset the keyboard while the other copy is using it.
        exit(0)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let workspaceEvents = [
            NSWorkspace.didActivateApplicationNotification,
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
        ]
        for name in workspaceEvents {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(workspaceChanged), name: name, object: nil)
        }
        model.update()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationWillTerminate(_ notification: Notification) {
        Keyboard.apply(Keyboard.systemDefault)
    }

    @objc private func workspaceChanged() {
        model.update()
    }
}
