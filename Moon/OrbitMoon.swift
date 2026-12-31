import AppKit

@MainActor @objc(OrbitHost) public protocol OrbitHost: NSObjectProtocol {
    var defaults: UserDefaults { get }
    var folder: URL { get }
    func log(_ message: String)
}

@MainActor @objc(OrbitMoon) public protocol OrbitMoon: NSObjectProtocol {
    init(host: any OrbitHost)
    func start()
    func stop()
    func cleanUp()
    func makeViewController() -> NSViewController
}
