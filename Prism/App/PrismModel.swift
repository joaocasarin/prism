import AppKit
import Observation

@Observable
final class PrismModel {
    private(set) var entries: [AppEntry] = []

    func update() {
        var found: [String: AppEntry] = [:]
        for app in AppEntry.running() {
            found[app.id] = app
        }
        entries = found.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
