import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = PrismModel()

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
