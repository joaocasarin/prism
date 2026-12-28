import Foundation

struct AppRules {
    private static let key = "functionKeyApps"

    private(set) var pathsByAppID: [String: String]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        pathsByAppID = defaults.dictionary(forKey: Self.key) as? [String: String] ?? [:]
    }

    func contains(_ appID: String) -> Bool {
        pathsByAppID[appID] != nil
    }

    mutating func set(_ enabled: Bool, for entry: AppEntry) {
        pathsByAppID[entry.id] = enabled ? entry.path : nil
        defaults.set(pathsByAppID, forKey: Self.key)
    }

    func mode(for appID: String?, systemDefault: FnKeyMode) -> FnKeyMode {
        guard let appID, contains(appID) else { return systemDefault }
        return .function
    }
}
