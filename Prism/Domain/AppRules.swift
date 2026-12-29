import Foundation

struct AppRules {
    private static let key = "functionKeyApps"

    private(set) var pathsByAppID: [String: String]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        pathsByAppID = Self.saved(in: defaults).compactMapValues { $0 as? String }
    }

    func contains(_ appID: String) -> Bool {
        pathsByAppID[appID] != nil
    }

    mutating func set(_ enabled: Bool, for entry: AppEntry) {
        pathsByAppID[entry.id] = enabled ? entry.path : nil
        // Changes only this app in the saved data, so entries Prism can't read are kept.
        var saved = Self.saved(in: defaults)
        saved[entry.id] = pathsByAppID[entry.id]
        defaults.set(saved, forKey: Self.key)
    }

    func mode(for appID: String?, systemDefault: FnKeyMode) -> FnKeyMode {
        guard let appID, contains(appID) else { return systemDefault }
        return .function
    }

    private static func saved(in defaults: UserDefaults) -> [String: Any] {
        defaults.dictionary(forKey: key) ?? [:]
    }
}
