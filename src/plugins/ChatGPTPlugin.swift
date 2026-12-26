import Foundation

final class ChatGPTPlugin: IslandPlugin {
    let id = "chatgpt"
    let displayName = "ChatGPT"
    let symbolName = "bubble.left.and.bubble.right"
    let bundleIDs = ["com.openai.codex", "com.openai.chat"]

    func refresh() -> PluginPhase {
        guard ActivityProbe.isRunning(bundleIDs: bundleIDs) else { return .unavailable }
        let sessions = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex/sessions")
        guard ActivityProbe.directoryExists(sessions) else { return .unknown }
        let newest = ActivityProbe.newestModification(under: [sessions]) { url in
            let name = url.lastPathComponent.lowercased()
            return name.hasSuffix(".jsonl") || name.hasSuffix(".json")
        }
        if newest == nil { return .unknown }
        return ActivityProbe.isRecent(newest) ? .busy : .idle
    }

    func activate() {
        ActivityProbe.activate(bundleIDs: bundleIDs)
    }
}
