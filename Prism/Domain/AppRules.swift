import Foundation

struct AppRules {
    private static let enabledKey = "functionKeyApps"
    private static let disabledKey = "disabledApps"

    private(set) var pathsByAppID: [String: String]
    private(set) var disabledPathsByAppID: [String: String]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        pathsByAppID = Self.saved(Self.enabledKey, in: defaults).compactMapValues { $0 as? String }
        disabledPathsByAppID = Self.saved(Self.disabledKey, in: defaults).compactMapValues { $0 as? String }
    }

    func contains(_ appID: String) -> Bool {
        pathsByAppID[appID] != nil
    }

    mutating func set(_ enabled: Bool, for entry: AppEntry) {
        pathsByAppID[entry.id] = enabled ? entry.path : nil
        disabledPathsByAppID[entry.id] = enabled ? nil : entry.path
        save(pathsByAppID[entry.id], for: entry.id, in: Self.enabledKey)
        save(disabledPathsByAppID[entry.id], for: entry.id, in: Self.disabledKey)
    }

    func mode(for appID: String?, systemDefault: FnKeyMode) -> FnKeyMode {
        guard let appID, contains(appID) else { return systemDefault }
        return .function
    }

    /// Changes only this app in the saved data, so entries Prism can't read are kept.
    private func save(_ path: String?, for appID: String, in key: String) {
        var saved = Self.saved(key, in: defaults)
        saved[appID] = path
        defaults.set(saved, forKey: key)
    }

    private static func saved(_ key: String, in defaults: UserDefaults) -> [String: Any] {
        defaults.dictionary(forKey: key) ?? [:]
    }
}
