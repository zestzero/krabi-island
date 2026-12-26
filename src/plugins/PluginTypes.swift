import AppKit
import Foundation

enum PluginPhase: String, Equatable {
    case unavailable
    case idle
    case busy
    case waiting
    case unknown

    var isActive: Bool { self == .busy || self == .waiting }

    var label: String {
        switch self {
        case .unavailable: return "Off"
        case .idle: return "Idle"
        case .busy: return "Busy"
        case .waiting: return "Waiting"
        case .unknown: return "Unknown"
        }
    }
}

struct PluginSnapshot: Equatable, Identifiable {
    var id: String
    var displayName: String
    var enabled: Bool
    var phase: PluginPhase
    var symbolName: String
    var bundleIDs: [String]
    var updatedAt: Date

    var displayStatus: String {
        if !enabled { return "Off" }
        return phase.label
    }
}

protocol IslandPlugin: AnyObject {
    var id: String { get }
    var displayName: String { get }
    var symbolName: String { get }
    var bundleIDs: [String] { get }
    func refresh() -> PluginPhase
    func activate()
}

enum PluginEnablement {
    static func key(for id: String) -> String { "plugin.\(id).enabled" }

    static func registerDefaults(ids: [String]) {
        var values: [String: Any] = [:]
        for id in ids { values[key(for: id)] = true }
        UserDefaults.standard.register(defaults: values)
    }

    static func isEnabled(_ id: String) -> Bool {
        UserDefaults.standard.bool(forKey: key(for: id))
    }

    static func setEnabled(_ id: String, _ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: key(for: id))
    }
}
