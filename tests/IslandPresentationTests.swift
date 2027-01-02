import Foundation
import SwiftUI

@main
enum IslandPresentationTests {
    static var failures = 0

    @MainActor static func main() {
        testCompactChromeHidesShadowAndHairline()
        testPeekKeepsHairlineAndShadow()
        testExpandedChromeKeepsHairlineAndShadow()
        testLoadingEffectPreference()
        testLoadingCueMatrix()
        testScreenEdgeSweepPath()
        if failures > 0 {
            fputs("\(failures) test(s) failed\n", stderr)
            exit(1)
        }
        print("All island presentation tests passed")
    }

    static func expect(_ condition: Bool, _ message: String) {
        if !condition {
            failures += 1
            fputs("FAIL: \(message)\n", stderr)
        }
    }

    static func testCompactChromeHidesShadowAndHairline() {
        let chrome = IslandPresentation.chrome(for: .compact)
        expect(chrome.shadowOpacity == 0, "compact shadow is hidden")
        expect(chrome.shadowRadius == 8, "compact shadow radius stays 8")
        expect(chrome.shadowY == 3, "compact shadow offset stays 3")
        expect(chrome.hairlineOpacity == 0, "compact has no hairline")
    }

    static func testPeekKeepsHairlineAndShadow() {
        let chrome = IslandPresentation.chrome(for: .peek)
        expect(chrome.shadowOpacity == 0.42, "peek keeps the open shadow")
        expect(chrome.shadowRadius == 26, "peek shadow radius stays 26")
        expect(chrome.shadowY == 12, "peek shadow offset stays 12")
        expect(chrome.hairlineOpacity == 0.07, "peek keeps the faint hairline")
    }

    static func testExpandedChromeKeepsHairlineAndShadow() {
        let chrome = IslandPresentation.chrome(for: .expanded)
        expect(chrome.shadowOpacity == 0.42, "expanded uses the open shadow")
        expect(chrome.shadowRadius == 26, "expanded shadow radius stays 26")
        expect(chrome.shadowY == 12, "expanded shadow offset stays 12")
        expect(chrome.hairlineOpacity == 0.07, "expanded keeps the faint hairline")
    }

    @MainActor static func testLoadingEffectPreference() {
        let suite = "IslandPresentationTests.\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let key = "island.loadingEffect"
        expect(SettingsStore(defaults: defaults).loadingEffects == [.icon], "missing preference uses icon only")
        defaults.set("futureStyle", forKey: key)
        expect(SettingsStore(defaults: defaults).loadingEffects == [.icon], "unrecognized preference uses icon only")
        defaults.set(["expandedBorder", "futureStyle"], forKey: key)
        expect(SettingsStore(defaults: defaults).loadingEffects == [.icon], "invalid preference uses icon only")
        defaults.set("expandedBorder", forKey: key)
        expect(SettingsStore(defaults: defaults).loadingEffects == [.expandedBorder], "old single selection stays enabled")
        defaults.removeObject(forKey: key)

        let store = SettingsStore(defaults: defaults)
        let order = ["chatgpt", "orca", "music", "cursor"]
        store.setOrder(order)
        let pluginKey = PluginEnablement.key(for: "chatgpt")
        defaults.set(false, forKey: pluginKey)
        store.setLoadingEffect(.expandedBorder, enabled: true)
        expect(defaults.stringArray(forKey: key) == ["icon", "expandedBorder"], "both effects use stable values")
        let reloaded = SettingsStore(defaults: UserDefaults(suiteName: suite)!)
        expect(reloaded.loadingEffects == [.icon, .expandedBorder], "both effects survive a new store")
        expect(reloaded.sourceOrder == order, "loading effect preserves source order")
        expect(defaults.object(forKey: pluginKey) as? Bool == false, "loading effect preserves plugin enablement")
        reloaded.setLoadingEffect(.icon, enabled: false)
        expect(SettingsStore(defaults: defaults).loadingEffects == [.expandedBorder], "icon can be turned off independently")
        reloaded.setLoadingEffect(.expandedBorder, enabled: false)
        expect(SettingsStore(defaults: defaults).loadingEffects.isEmpty, "both effects can stay off")
        reloaded.setLoadingEffect(.icon, enabled: true)
        expect(SettingsStore(defaults: defaults).loadingEffects == [.icon], "border can stay off while icon is enabled")
    }

    static func testLoadingCueMatrix() {
        let phases: [PluginPhase] = [.busy, .waiting, .idle, .unknown, .unavailable]
        let combinations: [Set<LoadingEffect>] = [[], [.icon], [.expandedBorder], [.icon, .expandedBorder]]
        for phase in phases {
            let plugin = PluginSnapshot(
                id: "chatgpt", displayName: "ChatGPT", enabled: true, phase: phase,
                symbolName: "sparkle", bundleIDs: [], updatedAt: .distantPast
            )
            for mode in IslandChromeMode.allCases {
                for effects in combinations {
                    for reduceMotion in [false, true] {
                        let expected: LoadingCue
                        switch (mode, phase, reduceMotion) {
                        case (.compact, .busy, false) where effects.contains(.icon): expected = .compactPulse
                        case (.compact, .busy, _), (.compact, .waiting, _): expected = .compactStatic
                        case (.expanded, .busy, false) where effects.contains(.expandedBorder): expected = .expandedTraveling
                        case (.expanded, .busy, true) where effects.contains(.expandedBorder): expected = .expandedSteady
                        default: expected = .none
                        }
                        let context = "\(mode), \(effects), \(phase), reduce motion: \(reduceMotion)"
                        let cue = IslandPresentation.loadingCue(
                            mode: mode, effects: effects, featuredPlugin: plugin, reduceMotion: reduceMotion
                        )
                        expect(cue == expected, "unexpected cue for \(context): \(cue)")

                        var disabled = plugin
                        disabled.enabled = false
                        expect(IslandPresentation.loadingCue(
                            mode: mode, effects: effects, featuredPlugin: disabled, reduceMotion: reduceMotion
                        ) == .none, "disabled plugin has no cue for \(context)")
                        expect(IslandPresentation.loadingCue(
                            mode: mode, effects: effects, featuredPlugin: nil, reduceMotion: reduceMotion
                        ) == .none, "Music and empty states have no AI cue for \(context)")
                    }
                }
            }
        }
    }

    static func testScreenEdgeSweepPath() {
        let shape = IslandShape(flare: 7, radius: 32)
        let island = CGRect(x: 620, y: 0, width: 514, height: 180)
        var points: [CGPoint] = []
        var closed = false
        shape.outline(in: island, screenTop: 0...1800).forEach { element in
            switch element {
            case .move(to: let point), .line(to: let point),
                 .quadCurve(to: let point, control: _), .curve(to: let point, control1: _, control2: _):
                points.append(point)
            case .closeSubpath:
                closed = true
            }
        }
        expect(points.first == .zero, "sweep enters from the screen's upper left")
        expect(points.dropFirst().first == CGPoint(x: island.minX, y: 0), "sweep meets the left flare")
        expect(points.contains { $0.y == island.maxY }, "sweep reaches the island's bottom")
        expect(points.dropLast().last == CGPoint(x: island.maxX, y: 0), "sweep leaves from the right flare")
        expect(points.last == CGPoint(x: 1800, y: 0), "sweep exits at the screen's upper right")
        expect(!closed, "sweep path doesn't close across the island's top")
    }
}
