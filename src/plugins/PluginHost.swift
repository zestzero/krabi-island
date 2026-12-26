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

    var featured: PluginSnapshot? {
        snapshots
            .filter { $0.enabled && $0.phase.isActive }
            .max { lhs, rhs in lhs.updatedAt < rhs.updatedAt }
    }

    func snapshot(id: String) -> PluginSnapshot? {
        snapshots.first { $0.id == id }
    }
}

final class PluginHost: @unchecked Sendable {
    static let shared = PluginHost()

    private let plugins: [IslandPlugin]
    private let queue = DispatchQueue(label: "krabi.plugins", qos: .utility)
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
            let phase: PluginPhase
            if let demo = demoPhases[plugin.id] {
                phase = demo
            } else if !enabled {
                phase = .unavailable
            } else {
                phase = plugin.refresh()
            }
            if enabled && phase.isActive { lastActiveAt[plugin.id] = now }
            next.append(PluginSnapshot(
                id: plugin.id,
                displayName: plugin.displayName,
                enabled: enabled,
                phase: enabled ? phase : .unavailable,
                symbolName: plugin.symbolName,
                bundleIDs: plugin.bundleIDs,
                updatedAt: lastActiveAt[plugin.id] ?? now
            ))
        }
        let published = next
        Task { @MainActor in
            PluginStatusModel.shared.snapshots = published
        }
    }
}
