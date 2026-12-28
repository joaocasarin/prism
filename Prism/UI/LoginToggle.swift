import ServiceManagement
import SwiftUI

struct LoginToggle: View {
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    @State private var message: String?

    var body: some View {
        VStack(alignment: .leading) {
            Toggle("Open at login", isOn: Binding(get: { opensAtLogin }, set: setOpensAtLogin))
            if let message {
                Text(message).font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private func setOpensAtLogin(_ enabled: Bool) {
        let service = SMAppService.mainApp
        do {
            try enabled ? service.register() : service.unregister()
            message = nil
        } catch {
            message = error.localizedDescription
        }
        if service.status == .requiresApproval {
            message = "Allow Prism in System Settings > General > Login Items."
        }
        opensAtLogin = service.status == .enabled
    }
}
