import Foundation
import IOKit.hidsystem

/// macOS keeps two values for the top-row keys: the preference saved by System Settings (`fnState`)
/// and the mode the keyboard is using right now (`HIDFKeyMode`). Prism changes only the live mode,
/// so the saved preference is always the right value to go back to, even after a crash.
enum Keyboard {
    static var systemDefault: FnKeyMode {
        UserDefaults.standard.bool(forKey: "com.apple.keyboard.fnState") ? .function : .media
    }

    private static var connection: io_connect_t?

    @discardableResult
    static func apply(_ mode: FnKeyMode) -> Bool {
        // A saved connection can stop working, so a failure gets one retry with a new one.
        for _ in 1...2 {
            guard let current = connection ?? openConnection() else { return false }
            if IOHIDSetCFTypeParameter(current, kIOHIDFKeyModeKey as CFString, mode.rawValue as CFNumber) == KERN_SUCCESS {
                connection = current
                return true
            }
            IOServiceClose(current)
            connection = nil
        }
        return false
    }

    private static func openConnection() -> io_connect_t? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(kIOHIDSystemClass))
        defer { IOObjectRelease(service) }
        var connection: io_connect_t = 0
        let result = IOServiceOpen(service, mach_task_self_, UInt32(kIOHIDParamConnectType), &connection)
        return result == KERN_SUCCESS ? connection : nil
    }
}
