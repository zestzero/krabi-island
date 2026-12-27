import Foundation

enum AppActivationPolicy: String, Equatable {
    case accessory
    case regular
}

enum AppActivation {
    static func policy(settingsVisible: Bool) -> AppActivationPolicy {
        .accessory
    }
}
