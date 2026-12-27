import Foundation

final class CursorPlugin: IslandPlugin {
    let id = "cursor"
    let displayName = "Cursor"
    let symbolName = "chevron.left.forwardslash.chevron.right"
    let bundleIDs = ["com.todesktop.230313mzl4w4u92", "co.anysphere.cursor.nightly"]

    func refresh() -> PluginReading {
        guard ActivityProbe.isRunning(bundleIDs: bundleIDs) else { return PluginReading(phase: .unavailable) }
        let home = FileManager.default.homeDirectoryForCurrentUser
        let roots = [
            home.appendingPathComponent(".cursor/projects"),
            home.appendingPathComponent("Library/Application Support/Cursor/User/globalStorage/anysphere.cursor-agent-worker"),
        ]
        let newest = ActivityProbe.newestModification(under: roots) { url in
            let name = url.lastPathComponent.lowercased()
            if name == "state.vscdb" || name.hasPrefix("state.vscdb") { return false }
            if name.hasSuffix(".jsonl") { return url.path.contains("/agent-transcripts/") }
            return ["worker.lock", "restart.json", "owner.json", "log"].contains(name) || name.hasSuffix(".pid")
        }
        if ActivityProbe.isRecent(newest) { return PluginReading(phase: .busy) }
        return PluginReading(phase: .idle)
    }

    func activate() {
        ActivityProbe.activate(bundleIDs: bundleIDs)
    }
}
