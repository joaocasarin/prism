import AppKit
import Observation

@Observable
final class PrismModel {
    private(set) var rules: AppRules
    private(set) var entries: [AppEntry] = []
    private(set) var functionKeysOn = false
    private(set) var keyboardFailed = false

    init(rules: AppRules = AppRules()) {
        self.rules = rules
    }

    func setUsesFunctionKeys(_ enabled: Bool, for entry: AppEntry) {
        rules.set(enabled, for: entry)
        update()
    }

    func update() {
        let focusedApp = NSWorkspace.shared.frontmostApplication
        let mode = rules.mode(for: focusedApp?.bundleIDOrPath, systemDefault: Keyboard.systemDefault)
        keyboardFailed = !Keyboard.apply(mode)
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
}
