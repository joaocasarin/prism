import SwiftUI

@objc(Prism) final class Prism: NSObject, OrbitMoon {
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
        NSHostingController(rootView: AppList(model: model).defaultAppStorage(host.defaults))
    }
}
