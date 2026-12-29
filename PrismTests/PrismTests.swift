import Foundation
import Testing
@testable import Prism

@MainActor
struct PrismTests {
    private let tibia = AppEntry(id: "test.tibia", name: "Tibia", path: "/Applications/Tibia.app")

    @Test func rulesSurviveRelaunchAndCanBeRemoved() throws {
        let defaults = try emptyDefaults()
        var rules = AppRules(defaults: defaults)
        rules.set(true, for: tibia)
        #expect(AppRules(defaults: defaults).pathsByAppID == [tibia.id: tibia.path])

        rules.set(false, for: tibia)
        #expect(AppRules(defaults: defaults).pathsByAppID.isEmpty)
    }

    @Test func unreadableEntriesDoNotEraseTheOthers() throws {
        let defaults = try emptyDefaults()
        defaults.set(["test.valid": "/Valid.app", "test.unreadable": 5], forKey: "functionKeyApps")

        var rules = AppRules(defaults: defaults)
        #expect(rules.pathsByAppID == ["test.valid": "/Valid.app"])

        rules.set(true, for: tibia)
        let saved = try #require(defaults.dictionary(forKey: "functionKeyApps"))
        #expect(Set(saved.keys) == ["test.valid", "test.unreadable", tibia.id])
    }

    @Test(arguments: [true, false]) func addedAppsShowWhileClosed(enabled: Bool) throws {
        let defaults = try emptyDefaults()
        var rules = AppRules(defaults: defaults)
        rules.set(true, for: tibia)
        rules.set(enabled, for: tibia)

        let model = PrismModel(rules: AppRules(defaults: defaults))
        model.update()
        let entry = try #require(model.entries.first { $0.id == tibia.id })
        #expect(!entry.isRunning)
        #expect(model.rules.contains(tibia.id) == enabled)
    }

    @Test func appsWithTheSameNameKeepAFixedOrder() throws {
        var rules = AppRules(defaults: try emptyDefaults())
        let ids = (10..<40).map { "test.tibia\($0)" }
        for id in ids {
            rules.set(true, for: AppEntry(id: id, name: tibia.name, path: tibia.path))
        }

        let model = PrismModel(rules: rules)
        model.update()
        #expect(model.entries.map(\.id).filter(ids.contains) == ids)
    }

    @Test func onlyMarkedAppsUseFunctionKeys() throws {
        var rules = AppRules(defaults: try emptyDefaults())
        rules.set(true, for: tibia)

        #expect(rules.mode(for: tibia.id, systemDefault: .media) == .function)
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
