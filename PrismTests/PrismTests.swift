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

    private func emptyDefaults() throws -> UserDefaults {
        let suite = "PrismTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }
}
