import AppKit

extension NSRunningApplication {
    var bundleIDOrPath: String? {
        bundleIdentifier ?? (bundleURL ?? executableURL)?.path
    }

    static var otherPrism: NSRunningApplication? {
        runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
            .first { $0 != .current && !$0.isTerminated }
    }
}

extension AppEntry {
    init?(_ app: NSRunningApplication) {
        guard let id = app.bundleIDOrPath, let path = (app.bundleURL ?? app.executableURL)?.path else { return nil }
        self.init(id: id, name: app.localizedName ?? id, path: path, isRunning: true)
    }

    static func running() -> [AppEntry] {
        NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && !$0.isTerminated && $0 != .current }
            .compactMap { AppEntry($0) }
    }
}
