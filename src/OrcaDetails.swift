import Foundation

struct OrcaSessionInfo: Equatable, Identifiable {
    var id: String
    var kind: String
    var agent: String
    var state: String
    var workspace: String
    var repo: String

    var isRunning: Bool {
        OrcaDetails.isBusy(state) || OrcaDetails.isWaiting(state)
    }

    var summary: String {
        let place = [workspace, repo].filter { !$0.isEmpty }.joined(separator: " · ")
        let who = [agent, kind].filter { !$0.isEmpty }.joined(separator: " ")
        return [place, who, state].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

struct UsageSample: Equatable, Identifiable {
    var id: String { "\(provider).\(window)" }
    var provider: String
    var window: String
    var usedPercent: Double
    var resetDescription: String
}

enum OrcaDetails {
    static let usageTimeout: TimeInterval = 12
    static let usageInterval: TimeInterval = 20
    static let maxSessions = 3

    static func isBusy(_ state: String) -> Bool {
        ["working", "running", "busy", "generating"].contains(state.lowercased())
    }

    static func isWaiting(_ state: String) -> Bool {
        ["waiting", "blocked", "needs_input", "awaiting_user", "question", "ask"].contains(state.lowercased())
    }

    static func phase(from sessions: [OrcaSessionInfo], fallback: PluginPhase) -> PluginPhase {
        if sessions.contains(where: { isBusy($0.state) }) { return .busy }
        if sessions.contains(where: { isWaiting($0.state) }) { return .waiting }
        return fallback
    }

    static func sessions(from data: Data) -> [OrcaSessionInfo] {
        guard let root = ActivityProbe.jsonObject(data) else { return [] }
        let result = root["result"] as? [String: Any]
        let agents = (result?["agents"] as? [[String: Any]]) ?? (root["agents"] as? [[String: Any]]) ?? []
        return agents.enumerated().compactMap { index, agent in
            let state = string(agent["state"])
            let main = string(agent["mainAgentState"])
            let resolved = !state.isEmpty ? state : main
            guard !resolved.isEmpty || !string(agent["kind"]).isEmpty else { return nil }
            let runningState = isBusy(state) || isWaiting(state) ? state
                : (isBusy(main) || isWaiting(main) ? main : resolved)
            return OrcaSessionInfo(
                id: "session-\(index)",
                kind: string(agent["kind"]),
                agent: string(agent["agent"]),
                state: runningState.lowercased(),
                workspace: string(agent["workspace"]),
                repo: string(agent["repo"])
            )
        }
    }

    static func runningSessions(from sessions: [OrcaSessionInfo]) -> [OrcaSessionInfo] {
        Array(sessions.filter(\.isRunning).prefix(maxSessions))
    }

    static func usage(from data: Data, preferredAgents: [String] = []) -> [UsageSample] {
        guard let root = ActivityProbe.jsonObject(data) else { return [] }
        let result = root["result"] as? [String: Any]
        let limits = (result?["rateLimits"] as? [String: Any]) ?? (root["rateLimits"] as? [String: Any]) ?? [:]
        var samples: [UsageSample] = []
        for (provider, value) in limits {
            guard let block = value as? [String: Any] else { continue }
            samples.append(contentsOf: windows(provider: provider, block: block))
        }
        let preferred = Set(preferredAgents.map { $0.lowercased() }.filter { !$0.isEmpty })
        if !preferred.isEmpty {
            let matched = samples.filter { sample in
                preferred.contains(sample.provider.lowercased())
                    || preferred.contains(where: { sample.provider.lowercased().contains($0) || $0.contains(sample.provider.lowercased()) })
            }
            if !matched.isEmpty { samples = matched }
        }
        return samples.sorted { lhs, rhs in
            if lhs.provider != rhs.provider { return lhs.provider < rhs.provider }
            return lhs.window < rhs.window
        }
    }

    private static func windows(provider: String, block: [String: Any]) -> [UsageSample] {
        var samples: [UsageSample] = []
        for window in ["session", "weekly", "monthly"] {
            if let sample = windowSample(provider: provider, window: window, value: block[window]) {
                samples.append(sample)
            }
        }
        if let buckets = block["buckets"] as? [[String: Any]] {
            for bucket in buckets {
                let name = string(bucket["name"])
                let window = name.isEmpty ? "bucket" : name
                if let sample = windowSample(provider: provider, window: window, value: bucket) {
                    samples.append(sample)
                }
            }
        }
        return samples
    }

    private static func windowSample(provider: String, window: String, value: Any?) -> UsageSample? {
        guard let block = value as? [String: Any] else { return nil }
        guard let percent = double(block["usedPercent"] ?? block["used_percent"]) else { return nil }
        return UsageSample(
            provider: provider,
            window: window,
            usedPercent: percent,
            resetDescription: string(block["resetDescription"] ?? block["reset_description"])
        )
    }

    private static func string(_ value: Any?) -> String {
        (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private static func double(_ value: Any?) -> Double? {
        if let number = value as? Double { return number }
        if let number = value as? Int { return Double(number) }
        if let number = value as? NSNumber { return number.doubleValue }
        return nil
    }
}
