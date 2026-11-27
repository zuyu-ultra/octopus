import Foundation
import ServiceManagement

@MainActor
@Observable
final class LaunchAtLoginManager {
    static let shared = LaunchAtLoginManager()

    var isEnabled: Bool = false
    var statusNote: String?

    init() {
        refresh()
    }

    func refresh() {
        switch SMAppService.mainApp.status {
        case .enabled:
            isEnabled = true
            statusNote = nil
        case .requiresApproval:
            isEnabled = false
            statusNote = "请在系统设置 → 通用 → 登录项中允许 Octopus"
        case .notRegistered, .notFound:
            isEnabled = false
            statusNote = nil
        @unknown default:
            isEnabled = false
            statusNote = nil
        }
    }

    func setEnabled(_ enable: Bool) {
        do {
            if enable {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            refresh()
        } catch {
            statusNote = "设置开机自启失败：\(error.localizedDescription)"
            refresh()
        }
    }
}
