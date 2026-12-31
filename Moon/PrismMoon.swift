import SwiftUI

@objc(PrismMoon) final class PrismMoon: NSObject, OrbitMoon {
    private let host: any OrbitHost
    private let model: PrismModel

    init(host: any OrbitHost) {
        self.host = host
        model = PrismModel(rules: AppRules(defaults: host.defaults), keyboardDidFail: {
            host.log("macOS didn’t let Prism change the keyboard.")
        })
    }

    func start() { model.start() }
    func stop() { model.stop() }
    func cleanUp() { model.stop() }

    func makeViewController() -> NSViewController {
        // Prism.app's own color, which macOS uses only while the Mac's accent color is Multicolor.
        let isMulticolor = UserDefaults.standard.object(forKey: "AppleAccentColor") == nil
        return NSHostingController(rootView: AppList(model: model)
            .tint(isMulticolor ? Color(.accent) : nil)
            .scrollContentBackground(.hidden)
            .defaultAppStorage(host.defaults))
    }
}
