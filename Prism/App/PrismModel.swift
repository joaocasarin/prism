import AppKit
import Observation

@Observable
final class PrismModel {
    private(set) var rules: AppRules
    private(set) var entries: [AppEntry] = []

    init(rules: AppRules = AppRules()) {
        self.rules = rules
    }

    func setUsesFunctionKeys(_ enabled: Bool, for entry: AppEntry) {
        rules.set(enabled, for: entry)
        update()
    }

    func update() {
        let focusedApp = NSWorkspace.shared.frontmostApplication
        Keyboard.apply(rules.mode(for: focusedApp?.bundleIDOrPath, systemDefault: Keyboard.systemDefault))

        var found: [String: AppEntry] = [:]
        for app in AppEntry.running() {
            found[app.id] = app
        }
        entries = found.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
