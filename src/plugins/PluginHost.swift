import AppKit
import Foundation
import Observation

@MainActor @Observable
final class PluginStatusModel {
    static let shared = PluginStatusModel()

    var snapshots: [PluginSnapshot] = []
    var holdDemo = false

    var hasActivity: Bool {
        snapshots.contains { $0.enabled && $0.phase.isActive }
    }

    func featured(order: [String], musicPlaying: Bool) -> FeaturedSource {
        WinnerSelection.featured(
            order: order,
            musicPlaying: musicPlaying,
            plugins: snapshots.map { (id: $0.id, enabled: $0.enabled, active: $0.phase.isActive) }
        )
    }

    func snapshot(for featured: FeaturedSource) -> PluginSnapshot? {
        guard case .plugin(let id) = featured else { return nil }
        return snapshot(id: id)
    }

    func snapshot(id: String) -> PluginSnapshot? {
        snapshots.first { $0.id == id }
    }
}

final class PluginHost: @unchecked Sendable {
    static let shared = PluginHost()

    private let plugins: [IslandPlugin]
    private let queue = DispatchQueue(label: "railay.plugins", qos: .utility)
    private var timer: DispatchSourceTimer?
    private var lastActiveAt: [String: Date] = [:]
    private var demoPhases: [String: PluginPhase] = [:]

    private init() {
        plugins = [ChatGPTPlugin(), OrcaPlugin(), CursorPlugin()]
        PluginEnablement.registerDefaults(ids: plugins.map(\.id))
    }

    var registeredIDs: [String] { plugins.map(\.id) }

    func start() {
        queue.async { [weak self] in
            guard let self, self.timer == nil else { return }
            self.refreshLocked()
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.schedule(deadline: .now() + 1.5, repeating: 1.5)
            timer.setEventHandler { [weak self] in self?.refreshLocked() }
            timer.resume()
            self.timer = timer
        }
    }

    func stop() {
        queue.sync {
            timer?.cancel()
            timer = nil
        }
    }

    func isEnabled(_ id: String) -> Bool {
        PluginEnablement.isEnabled(id)
    }

    func setEnabled(_ id: String, _ enabled: Bool) {
        PluginEnablement.setEnabled(id, enabled)
        queue.async { self.refreshLocked() }
    }

    func activate(_ id: String) {
        plugins.first { $0.id == id }?.activate()
    }

    func applyDemo(_ phases: [String: PluginPhase]) {
        queue.async {
            self.demoPhases = phases
            Task { @MainActor in PluginStatusModel.shared.holdDemo = !phases.isEmpty }
            self.refreshLocked()
        }
    }

    func clearDemo() {
        applyDemo([:])
    }

    private func refreshLocked() {
        var next: [PluginSnapshot] = []
        let now = Date()
        for plugin in plugins {
            let enabled = PluginEnablement.isEnabled(plugin.id)
            var reading: PluginReading
            if !enabled {
                reading = PluginReading(phase: .unavailable)
            } else if let demo = demoPhases[plugin.id] {
                reading = plugin.refresh()
                reading.phase = demo
                if plugin.id == "orca", demo.isActive, reading.sessions.isEmpty {
                    reading.sessions = [
                        OrcaSessionInfo(id: "demo-session", kind: "chat", agent: "codex", state: "working", workspace: "priority", repo: "railay-island")
                    ]
                    reading.runningCount = 1
                }
                if plugin.id == "orca", demo.isActive, reading.usage.isEmpty {
                    reading.usage = [
                        UsageSample(provider: "codex", window: "weekly", usedPercent: 42, resetDescription: "in 3d")
                    ]
                }
            } else {
                reading = plugin.refresh()
            }
            let phase = enabled ? reading.phase : .unavailable
            if enabled && phase.isActive { lastActiveAt[plugin.id] = now }
            next.append(PluginSnapshot(
                id: plugin.id,
                displayName: plugin.displayName,
                enabled: enabled,
                phase: phase,
                symbolName: plugin.symbolName,
                bundleIDs: plugin.bundleIDs,
                updatedAt: lastActiveAt[plugin.id] ?? now,
                sessions: enabled ? reading.sessions : [],
                usage: enabled ? reading.usage : [],
                runningCount: enabled ? reading.runningCount : 0
            ))
        }
        let published = next
        Task { @MainActor in
            PluginStatusModel.shared.snapshots = published
        }
    }
}
