import Foundation
import Testing
@testable import Prism

@MainActor
struct PrismTests {
    private let tibia = AppEntry(id: "test.tibia", name: "Tibia", path: "/Applications/Tibia.app", isRunning: true)

    @Test func rulesSurviveRelaunchAndCanBeRemoved() throws {
        let defaults = try emptyDefaults()
        var rules = AppRules(defaults: defaults)
        rules.set(true, for: tibia)
        #expect(AppRules(defaults: defaults).pathsByAppID == [tibia.id: tibia.path])

        rules.set(false, for: tibia)
        #expect(AppRules(defaults: defaults).pathsByAppID.isEmpty)
    }

    @Test func savedAppsShowWhileClosed() throws {
        var rules = AppRules(defaults: try emptyDefaults())
        rules.set(true, for: tibia)

        let model = PrismModel(rules: rules)
        model.update()
        #expect(model.entries.contains { $0.id == tibia.id && !$0.isRunning })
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
