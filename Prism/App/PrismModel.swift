import AppKit
import Observation

@Observable
final class PrismModel {
    private(set) var rules: AppRules
    private(set) var entries: [AppEntry] = []
    private(set) var functionKeysOn = false
    private(set) var keyboardFailed = false

    private let setKeyboard: @MainActor (FnKeyMode) -> Bool
    private let keyboardDidFail: @MainActor () -> Void

    init(
        rules: AppRules = AppRules(),
        setKeyboard: @escaping @MainActor (FnKeyMode) -> Bool = Keyboard.apply,
        keyboardDidFail: @escaping @MainActor () -> Void = {}
    ) {
        self.rules = rules
        self.setKeyboard = setKeyboard
        self.keyboardDidFail = keyboardDidFail
    }

    func start() {
        let workspaceEvents = [
            NSWorkspace.didActivateApplicationNotification,
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
        ]
        for name in workspaceEvents {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(workspaceChanged), name: name, object: nil)
        }
        update()
    }

    func stop() {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        apply(Keyboard.systemDefault)
    }

    func setUsesFunctionKeys(_ enabled: Bool, for entry: AppEntry) {
        rules.set(enabled, for: entry)
        update()
    }

    func update() {
        let focusedApp = NSWorkspace.shared.frontmostApplication
        let mode = rules.mode(for: focusedApp?.bundleIDOrPath, systemDefault: Keyboard.systemDefault)
        apply(mode)
        functionKeysOn = mode == .function && !keyboardFailed

        var found: [String: AppEntry] = [:]
        for (id, path) in rules.pathsByAppID.merging(rules.disabledPathsByAppID, uniquingKeysWith: { enabled, _ in enabled }) {
            let name = URL(filePath: path).deletingPathExtension().lastPathComponent
            found[id] = AppEntry(id: id, name: name, path: path)
        }
        for app in AppEntry.running() {
            found[app.id] = app
        }
        entries = found.values.sorted {
            let order = $0.name.localizedStandardCompare($1.name)
            return order == .orderedSame ? $0.id < $1.id : order == .orderedAscending
        }
    }

    private func apply(_ mode: FnKeyMode) {
        let failed = !setKeyboard(mode)
        if failed && !keyboardFailed { keyboardDidFail() }
        keyboardFailed = failed
    }

    @objc private func workspaceChanged() {
        update()
    }
}
