import AppKit
import Testing
@testable import Prism

@MainActor
struct PrismModelTests {
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "PrismModelTests"))
        defaults.removePersistentDomain(forName: "PrismModelTests")
    }

    @Test func followsTheAppInFocusUntilItStops() {
        var modes: [FnKeyMode] = []
        let model = PrismModel(rules: AppRules(defaults: defaults), setKeyboard: { modes.append($0); return true })

        model.start()
        #expect(modes.count == 1)
        changeFocus()
        #expect(modes.count == 2)

        model.stop()
        #expect(modes.count == 3)
        #expect(modes.last == Keyboard.systemDefault)
        changeFocus()
        #expect(modes.count == 3)
    }

    @Test func reportsAKeyboardFailureOnceUntilItWorksAgain() {
        var works = false
        var reports = 0
        let model = PrismModel(
            rules: AppRules(defaults: defaults), setKeyboard: { _ in works }, keyboardDidFail: { reports += 1 })

        model.update()
        model.update()
        #expect(model.keyboardFailed)
        #expect(reports == 1)

        works = true
        model.update()
        #expect(!model.keyboardFailed)

        works = false
        model.stop()
        #expect(reports == 2)
    }

    private func changeFocus() {
        NSWorkspace.shared.notificationCenter.post(
            name: NSWorkspace.didActivateApplicationNotification, object: NSWorkspace.shared)
    }
}
