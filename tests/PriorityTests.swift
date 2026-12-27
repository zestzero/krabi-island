import Foundation

@main
enum PriorityTests {
    static var failures = 0

    static func main() {
        testSanitizeDefaultsAndUnknownIDs()
        testWinnerMusicBeatsBusyPlugin()
        testWinnerOrcaBeatsMusic()
        testWinnerSkipsIdleAndDisabled()
        testOrcaSessionsDropConversationFields()
        testOrcaUsageDropsAccountIdentity()
        if failures > 0 {
            fputs("\(failures) test(s) failed\n", stderr)
            exit(1)
        }
        print("All priority tests passed")
    }

    static func expect(_ condition: Bool, _ message: String) {
        if !condition {
            failures += 1
            fputs("FAIL: \(message)\n", stderr)
        }
    }

    static func testSanitizeDefaultsAndUnknownIDs() {
        expect(SourcePriority.sanitized(nil) == IslandSource.defaultOrder, "nil order uses default")
        expect(SourcePriority.sanitized([]) == IslandSource.defaultOrder, "empty order uses default")
        expect(
            SourcePriority.sanitized(["orca", "unknown", "orca", "music"]) == ["orca", "music", "chatgpt", "cursor"],
            "unknown and duplicate IDs are dropped, missing IDs appended"
        )
    }

    static func testWinnerMusicBeatsBusyPlugin() {
        let winner = WinnerSelection.featured(
            order: IslandSource.defaultOrder,
            musicPlaying: true,
            plugins: [
                (id: "chatgpt", enabled: true, active: true),
                (id: "orca", enabled: true, active: true),
                (id: "cursor", enabled: true, active: false),
            ]
        )
        expect(winner == .music, "default order keeps Music ahead of busy plugins")
    }

    static func testWinnerOrcaBeatsMusic() {
        let winner = WinnerSelection.featured(
            order: ["orca", "music", "chatgpt", "cursor"],
            musicPlaying: true,
            plugins: [
                (id: "chatgpt", enabled: true, active: false),
                (id: "orca", enabled: true, active: true),
                (id: "cursor", enabled: true, active: false),
            ]
        )
        expect(winner == .plugin("orca"), "Orca ranked above Music wins while playing")
    }

    static func testWinnerSkipsIdleAndDisabled() {
        let idle = WinnerSelection.featured(
            order: ["orca", "music", "chatgpt", "cursor"],
            musicPlaying: true,
            plugins: [
                (id: "orca", enabled: true, active: false),
                (id: "chatgpt", enabled: true, active: false),
                (id: "cursor", enabled: true, active: false),
            ]
        )
        expect(idle == .music, "idle Orca yields to playing Music")

        let disabled = WinnerSelection.featured(
            order: ["orca", "chatgpt", "music", "cursor"],
            musicPlaying: false,
            plugins: [
                (id: "orca", enabled: false, active: true),
                (id: "chatgpt", enabled: true, active: true),
                (id: "cursor", enabled: true, active: false),
            ]
        )
        expect(disabled == .plugin("chatgpt"), "disabled Orca is skipped")
    }

    static func testOrcaSessionsDropConversationFields() {
        let json = """
        {"result":{"agents":[
          {"kind":"chat","agent":"codex","state":"working","workspace":"feat/qa","repo":"OpenMontage","title":"secret title","lastAssistantMessage":"secret reply","orcaSessionId":"abc"},
          {"kind":"terminal","agent":"omp","state":"done","workspace":"main","repo":"app","title":"another"}
        ]}}
        """.data(using: .utf8)!
        let sessions = OrcaDetails.sessions(from: json)
        expect(sessions.count == 2, "parses both sessions")
        expect(sessions[0].workspace == "feat/qa" && sessions[0].repo == "OpenMontage", "keeps workspace and repo")
        expect(sessions[0].agent == "codex" && sessions[0].kind == "chat" && sessions[0].state == "working", "keeps agent metadata")
        let encoded = sessions.map(\.summary).joined()
        expect(!encoded.contains("secret"), "summaries omit titles and replies")
        expect(OrcaDetails.runningSessions(from: sessions).count == 1, "only working or waiting sessions count as running")
    }

    static func testOrcaUsageDropsAccountIdentity() {
        let json = """
        {"result":{"codex":{"accounts":[{"email":"person@example.com","id":"acct_secret"}]},"rateLimits":{"codex":{"session":{"usedPercent":12.5,"resetDescription":"in 2h"},"weekly":{"usedPercent":40},"usageMetadata":{"attemptedAccount":{"accountId":"acct_secret","email":"person@example.com"}}},"cursor":{"monthly":{"usedPercent":9}}}}}
        """.data(using: .utf8)!
        let usage = OrcaDetails.usage(from: json)
        expect(usage.contains(where: { $0.provider == "codex" && $0.window == "session" && $0.usedPercent == 12.5 }), "reads session percent")
        expect(usage.contains(where: { $0.provider == "cursor" && $0.window == "monthly" }), "reads monthly percent")
        let blob = usage.map { "\($0.provider) \($0.window) \($0.resetDescription)" }.joined()
        expect(!blob.contains("person@") && !blob.contains("acct_secret"), "usage rows omit emails and account IDs")
        let preferred = OrcaDetails.usage(from: json, preferredAgents: ["codex"])
        expect(preferred.allSatisfy { $0.provider == "codex" }, "preferred agent filters usage providers")
    }
}
