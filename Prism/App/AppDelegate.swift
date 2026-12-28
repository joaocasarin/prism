import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = PrismModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let workspaceEvents = [
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
        ]
        for name in workspaceEvents {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(workspaceChanged), name: name, object: nil)
        }
        model.update()
    }

    @objc private func workspaceChanged() {
        model.update()
    }
}
