import Foundation
import Testing

@MainActor
struct PrismTests {
    private let game = AppEntry(id: "test.game", name: "Game", path: "/Applications/Game.app")

    @Test func rulesSurviveRelaunchAndCanBeRemoved() throws {
        let defaults = try emptyDefaults()
        var rules = AppRules(defaults: defaults)
        rules.set(true, for: game)
        #expect(AppRules(defaults: defaults).pathsByAppID == [game.id: game.path])

        rules.set(false, for: game)
        #expect(AppRules(defaults: defaults).pathsByAppID.isEmpty)
    }

    @Test func unreadableEntriesDoNotEraseTheOthers() throws {
        let defaults = try emptyDefaults()
        defaults.set(["test.valid": "/Valid.app", "test.unreadable": 5], forKey: "functionKeyApps")

        var rules = AppRules(defaults: defaults)
        #expect(rules.pathsByAppID == ["test.valid": "/Valid.app"])

        rules.set(true, for: game)
        let saved = try #require(defaults.dictionary(forKey: "functionKeyApps"))
        #expect(Set(saved.keys) == ["test.valid", "test.unreadable", game.id])
    }

    @Test(arguments: [true, false]) func addedAppsShowWhileClosed(enabled: Bool) throws {
        let defaults = try emptyDefaults()
        var rules = AppRules(defaults: defaults)
        rules.set(true, for: game)
        rules.set(enabled, for: game)

        let model = PrismModel(rules: AppRules(defaults: defaults))
        model.update()
        let entry = try #require(model.entries.first { $0.id == game.id })
        #expect(!entry.isRunning)
        #expect(model.rules.contains(game.id) == enabled)
    }

    @Test func appsWithTheSameNameKeepAFixedOrder() throws {
        var rules = AppRules(defaults: try emptyDefaults())
        let ids = (10..<40).map { "test.game\($0)" }
        for id in ids {
            rules.set(true, for: AppEntry(id: id, name: game.name, path: game.path))
        }

        let model = PrismModel(rules: rules)
        model.update()
        #expect(model.entries.map(\.id).filter(ids.contains) == ids)
    }

    @Test func onlyMarkedAppsUseFunctionKeys() throws {
        var rules = AppRules(defaults: try emptyDefaults())
        rules.set(true, for: game)

        #expect(rules.mode(for: game.id, systemDefault: .media) == .function)
        #expect(rules.mode(for: "test.other", systemDefault: .media) == .media)
        #expect(rules.mode(for: "test.other", systemDefault: .function) == .function)
        #expect(rules.mode(for: nil, systemDefault: .media) == .media)
    }

    private func emptyDefaults() throws -> UserDefaults {
        let suite = "PrismTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }
}
