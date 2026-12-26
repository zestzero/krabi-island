import AppKit
import Foundation

final class OrcaPlugin: IslandPlugin {
    let id = "orca"
    let displayName = "Orca"
    let symbolName = "circle.hexagongrid"
    let bundleIDs = ["com.stablyai.orca"]

    func refresh() -> PluginPhase {
        guard ActivityProbe.isRunning(bundleIDs: bundleIDs) else { return .unavailable }
        guard let cli = cliPath() else { return .unknown }
        guard let statusData = ActivityProbe.run(cli, ["status", "--json"], timeout: ActivityProbe.cliTimeout),
              let status = ActivityProbe.jsonObject(statusData) else { return .unknown }
        let result = status["result"] as? [String: Any]
        let app = result?["app"] as? [String: Any]
        if (app?["running"] as? Bool) == false { return .unavailable }

        guard let listData = ActivityProbe.run(cli, ["agent", "list", "--json"], timeout: ActivityProbe.cliTimeout),
              let text = String(data: listData, encoding: .utf8) else { return .unknown }
        let states = Self.agentStates(in: text)
        if states.contains(where: Self.isBusy) { return .busy }
        if states.contains(where: Self.isWaiting) { return .waiting }
        return .idle
    }

    func activate() {
        ActivityProbe.activate(bundleIDs: bundleIDs)
    }

    private func cliPath() -> String? {
        var extras = [
            "/usr/local/bin/orca",
            "/opt/homebrew/bin/orca",
        ]
        if let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.stablyai.orca") {
            extras.append(app.appendingPathComponent("Contents/Resources/bin/orca").path)
        }
        return ActivityProbe.resolveExecutable(named: "orca", extraPaths: extras)
    }

    private static func isBusy(_ state: String) -> Bool {
        ["working", "running", "busy", "generating"].contains(state)
    }

    private static func isWaiting(_ state: String) -> Bool {
        ["waiting", "blocked", "needs_input", "awaiting_user", "question", "ask"].contains(state)
    }

    /// Reads only `state` / `mainAgentState` values from agent-list JSON.
    private static func agentStates(in json: String) -> [String] {
        let pattern = #""(?:state|mainAgentState)"\s*:\s*"([^"]+)""#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(json.startIndex..., in: json)
        return regex.matches(in: json, range: range).compactMap { match in
            guard match.numberOfRanges > 1, let swiftRange = Range(match.range(at: 1), in: json) else { return nil }
            return String(json[swiftRange]).lowercased()
        }
    }
}
