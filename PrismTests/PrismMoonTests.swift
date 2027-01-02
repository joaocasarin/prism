import AppKit
import IOKit.hidsystem
import Testing

/// Loads the built PrismMoon.moon the way Orbit does.
@MainActor
struct PrismMoonTests {
    private let host = FakeHost()
    private let bundle: Bundle

    init() throws {
        let url = Bundle(for: FakeHost.self).bundleURL.deletingLastPathComponent().appending(path: "PrismMoon.moon")
        bundle = try #require(Bundle(url: url))
    }

    @Test func bundleHasWhatOrbitNeeds() throws {
        let info = try #require(bundle.infoDictionary)
        #expect(bundle.bundleIdentifier == "com.joaocasarin.orbit.prism")
        #expect(info["CFBundleDisplayName"] as? String == "Prism")
        #expect((info["CFBundleShortVersionString"] as? String)?.wholeMatch(of: /[0-9]+(\.[0-9]+)*/) != nil)
        #expect(info["NSPrincipalClass"] as? String == "PrismMoon")
        #expect(info["OrbitContract"] as? Int == 1)
        #expect(info["OrbitMinimumVersion"] as? String == "0.0.1")
        #expect((info["OrbitPermissions"] as? [String])?.isEmpty == true)
        #expect(info["OrbitScreenWidth"] as? Int == 380)
        #expect(info["OrbitScreenHeight"] as? Int == 396)
        #expect((info["OrbitSummary"] as? String)?.isEmpty == false)
        #expect(bundle.executableArchitectures == [NSNumber(value: NSBundleExecutableArchitectureARM64)])
    }

    @Test func iconFillsItsImage() throws {
        let url = try #require(bundle.url(forResource: "Icon", withExtension: "png"))
        let icon = try #require(NSBitmapImageRep(data: Data(contentsOf: url)))
        let (width, height) = (icon.pixelsWide, icon.pixelsHigh)
        #expect(min(width, height) >= 144)
        for (x, y) in [(0, height / 2), (width - 1, height / 2), (width / 2, 0), (width / 2, height - 1)] {
            #expect(try #require(icon.colorAt(x: x, y: y)).alphaComponent > 0.5)
        }
    }

    @Test(.enabled { await canChangeKeyboard }) func usesTheAppsSavedInOrbitAndRestoresTheKeyboard() throws {
        let app = try #require(NSWorkspace.shared.frontmostApplication?.bundleIDOrPath)
        host.defaults.set([app: "/Test.app"], forKey: "functionKeyApps")
        let moon = try makeMoon()

        moon.start()
        #expect(liveMode == .function)
        moon.stop()
        #expect(liveMode == Keyboard.systemDefault)
        #expect(host.messages.isEmpty)
        #expect(host.defaults.dictionary(forKey: "functionKeyApps")?.count == 1)
    }

    @Test(.enabled { await canChangeKeyboard }) func cleanUpRestoresTheKeyboardWithoutStarting() throws {
        Keyboard.apply(Keyboard.systemDefault == .media ? .function : .media)
        try makeMoon().cleanUp()
        #expect(liveMode == Keyboard.systemDefault)
    }

    @Test func screenKeepsItsStateInOrbitsSettings() throws {
        let screen = try makeMoon().makeViewController()
        screen.view.layoutSubtreeIfNeeded()
        #expect(host.settings.keysRead.isSuperset(of: ["showsEnabledApps", "showsDisabledApps"]))
    }

    @Test func listShowsOrbitsWindowBehindIt() throws {
        let view = try makeMoon().makeViewController().view
        view.frame = CGRect(x: 0, y: 0, width: 380, height: 396)
        view.layoutSubtreeIfNeeded()
        let image = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: image)
        let bottom = try #require(image.colorAt(x: image.pixelsWide / 2, y: image.pixelsHigh - 10))
        #expect(bottom.alphaComponent == 0)
    }

    private func makeMoon() throws -> any OrbitMoon {
        try bundle.loadAndReturnError()
        let type = try #require(bundle.principalClass as? any OrbitMoon.Type)
        return type.init(host: host)
    }
}

private nonisolated final class SpyDefaults: UserDefaults {
    private(set) var keysRead: Set<String> = []

    override func object(forKey key: String) -> Any? {
        keysRead.insert(key)
        return super.object(forKey: key)
    }
}

private final class FakeHost: NSObject, OrbitHost {
    let settings: SpyDefaults
    var defaults: UserDefaults { settings }
    let folder = FileManager.default.temporaryDirectory
    private(set) var messages: [String] = []

    override init() {
        let suite = "PrismMoonTests"
        settings = SpyDefaults(suiteName: suite)!
        settings.removePersistentDomain(forName: suite)
    }

    func log(_ message: String) {
        messages.append(message)
    }
}

/// Machines without a keyboard service or an app in focus, such as some virtual ones, skip the tests that need them.
@MainActor private var canChangeKeyboard: Bool {
    Keyboard.apply(Keyboard.systemDefault) && liveMode != nil && NSWorkspace.shared.frontmostApplication != nil
}

@MainActor private var liveMode: FnKeyMode? {
    let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(kIOHIDSystemClass))
    defer { IOObjectRelease(service) }
    var connection: io_connect_t = 0
    guard IOServiceOpen(service, mach_task_self_, UInt32(kIOHIDParamConnectType), &connection) == KERN_SUCCESS else { return nil }
    defer { IOServiceClose(connection) }
    var value: Unmanaged<CFTypeRef>?
    guard IOHIDCopyCFTypeParameter(connection, kIOHIDFKeyModeKey as CFString, &value) == KERN_SUCCESS else { return nil }
    return (value?.takeRetainedValue() as? Int).flatMap(FnKeyMode.init)
}
