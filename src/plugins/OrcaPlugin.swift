import AppKit
import Foundation

final class OrcaPlugin: IslandPlugin {
    let id = "orca"
    let displayName = "Orca"
    let symbolName = "circle.hexagongrid"
    let bundleIDs = ["com.stablyai.orca"]

    private let usageQueue = DispatchQueue(label: "railay.orca.usage", qos: .utility)
    private let usageLock = NSLock()
    private var cachedUsage: [UsageSample] = []
    private var lastUsageAt = Date.distantPast
    private var usageInFlight = false

    func refresh() -> PluginReading {
        guard ActivityProbe.isRunning(bundleIDs: bundleIDs) else { return PluginReading(phase: .unavailable) }
        guard let cli = cliPath() else { return PluginReading(phase: .unknown) }
        guard let statusData = ActivityProbe.run(cli, ["status", "--json"], timeout: ActivityProbe.cliTimeout),
              let status = ActivityProbe.jsonObject(statusData) else { return PluginReading(phase: .unknown) }
        let result = status["result"] as? [String: Any]
        let app = result?["app"] as? [String: Any]
        if (app?["running"] as? Bool) == false { return PluginReading(phase: .unavailable) }

        guard let listData = ActivityProbe.run(cli, ["agent", "list", "--json"], timeout: ActivityProbe.cliTimeout) else {
            return PluginReading(phase: .unknown, usage: currentUsage())
        }
        let sessions = OrcaDetails.sessions(from: listData)
        let running = sessions.filter(\.isRunning)
        let phase = OrcaDetails.phase(from: sessions, fallback: .idle)
        refreshUsageIfNeeded(cli: cli, agents: running.map(\.agent))
        return PluginReading(
            phase: phase,
            sessions: OrcaDetails.runningSessions(from: sessions),
            usage: currentUsage(),
            runningCount: running.count
        )
    }

    func activate() {
        ActivityProbe.activate(bundleIDs: bundleIDs)
    }

    private func refreshUsageIfNeeded(cli: String, agents: [String]) {
        usageQueue.async { [weak self] in
            guard let self else { return }
            self.usageLock.lock()
            let busy = self.usageInFlight || Date().timeIntervalSince(self.lastUsageAt) < OrcaDetails.usageInterval
            if !busy { self.usageInFlight = true }
            self.usageLock.unlock()
            if busy { return }
            let data = ActivityProbe.run(cli, ["account", "list", "--json"], timeout: OrcaDetails.usageTimeout)
            let parsed = data.map { OrcaDetails.usage(from: $0, preferredAgents: agents) }
            self.usageLock.lock()
            if let parsed { self.cachedUsage = parsed }
            self.lastUsageAt = Date()
            self.usageInFlight = false
            self.usageLock.unlock()
        }
    }

    private func currentUsage() -> [UsageSample] {
        usageLock.lock()
        defer { usageLock.unlock() }
        return cachedUsage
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
}
