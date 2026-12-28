import SwiftUI

enum FeaturedToolCardPresentation {
    static func detailLine(_ snapshot: PluginSnapshot?) -> String {
        guard let snapshot else { return "No status" }
        if snapshot.id == "orca", snapshot.runningCount > 0 {
            return snapshot.runningCount == 1 ? "1 running session" : "\(snapshot.runningCount) running sessions"
        }
        return snapshot.phase == .unavailable ? "Not running" : "Watching local activity"
    }

    static func statusColor(_ snapshot: PluginSnapshot?) -> Color {
        guard let snapshot, snapshot.enabled else { return Ink.quaternary }
        switch snapshot.phase {
        case .busy: return Color.white
        case .waiting: return Color(red: 1, green: 0.78, blue: 0.35)
        case .idle: return Ink.secondary
        case .unknown: return Ink.tertiary
        case .unavailable: return Ink.quaternary
        }
    }
}