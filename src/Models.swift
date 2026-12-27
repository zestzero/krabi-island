import AppKit
import SwiftUI
import Observation

enum IslandMode: Equatable { case compact, peek, expanded }
enum PeekKind: Equatable { case track }
enum CompactKind: Equatable { case idle, media, ai }

struct IslandGeometry: Equatable {
    var hasNotch = false
    var notchWidth: CGFloat = 0
    var barHeight: CGFloat = 24
    /// Hardware notch width, or a virtual notch of the same proportions.
    var baseWidth: CGFloat { hasNotch ? notchWidth : 180 }
}

@MainActor @Observable
final class IslandModel {
    static let shared = IslandModel()

    var mode: IslandMode = .compact
    var pinned = false
    var hovering = false
    var geometry = IslandGeometry()
    var peek: PeekKind?

    @ObservationIgnored private var peekWork: DispatchWorkItem?

    var flare: CGFloat { 7 }
    var cardInset: CGFloat { 20 }

    var displayMode: IslandMode {
        if mode == .expanded { return .expanded }
        if peek != nil { return .peek }
        return .compact
    }

    var featuredSource: FeaturedSource {
        PluginStatusModel.shared.featured(
            order: SettingsStore.shared.sourceOrder,
            musicPlaying: MediaModel.shared.active && MediaModel.shared.playing
        )
    }

    var featuredPlugin: PluginSnapshot? {
        PluginStatusModel.shared.snapshot(for: featuredSource)
    }

    var compactKind: CompactKind {
        switch featuredSource {
        case .music: return .media
        case .plugin: return .ai
        case .none: return .idle
        }
    }

    func wing(for kind: CompactKind) -> CGFloat {
        switch kind {
        case .idle: return 0
        case .media, .ai: return 36
        }
    }

    var mediaCardHeight: CGFloat {
        MediaModel.shared.active ? 138 : 72
    }

    var featuredCardHeight: CGFloat {
        switch featuredSource {
        case .plugin(let id) where id == "orca":
            let snapshot = featuredPlugin
            let sessions = CGFloat(min(snapshot?.sessions.count ?? 0, OrcaDetails.maxSessions))
            let usage = CGFloat(min(snapshot?.usage.count ?? 0, 4))
            return 78 + sessions * 22 + usage * 20
        case .plugin:
            return 78
        case .music, .none:
            return mediaCardHeight
        }
    }

    var expandedContentHeight: CGFloat {
        featuredCardHeight
    }

    var topInset: CGFloat { 0 }

    var headerInBar: Bool { !geometry.hasNotch }

    var expandedTop: CGFloat {
        headerInBar ? max(geometry.barHeight, 36) : geometry.barHeight + 36
    }

    var targetSize: CGSize {
        let g = geometry, f = flare
        switch displayMode {
        case .compact:
            let w = g.baseWidth + wing(for: compactKind) * 2
            return CGSize(width: w + f * 2, height: g.barHeight)
        case .peek:
            return CGSize(width: max(g.baseWidth + 160, 372) + f * 2, height: g.barHeight + 60)
        case .expanded:
            return CGSize(width: 500 + f * 2, height: expandedTop + Space.cardTop + expandedContentHeight + Space.l + 2)
        }
    }

    var cornerRadius: CGFloat {
        switch displayMode {
        case .compact: return min(12, geometry.barHeight / 2)
        case .peek: return 24
        case .expanded: return 32
        }
    }

    func showPeek(_ kind: PeekKind, seconds: Double = 3.0) {
        guard mode != .expanded, !hovering else { return }
        withAnimation(Motion.pick(Motion.grow)) { peek = kind }
        peekWork?.cancel()
        let work = DispatchWorkItem {
            withAnimation(Motion.pick(Motion.shrink)) { IslandModel.shared.peek = nil }
        }
        peekWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    func clearPeek() {
        peekWork?.cancel()
        peek = nil
    }
}

@MainActor @Observable
final class MediaModel {
    static let shared = MediaModel()

    var active = false
    var playing = false
    var title = ""
    var artist = ""
    var album = ""
    var bundleID = ""
    var appName = "Media"
    var appIcon: NSImage?
    var artwork: NSImage?
    var artworkIsIcon = false
    var accent = Color.white
    var accentNS = NSColor.white
    var duration: Double = 0
    var elapsedBase: Double = 0
    var stamp = Date()
    var rate: Double = 0
    var canSkip = true
    var error: String?
    var trackKey = ""

    var displayTitle: String { title.isEmpty ? "Now Playing" : title }
    var displayArtist: String { artist.isEmpty ? appName : artist }

    func elapsed(at date: Date = Date()) -> Double {
        let delta = rate > 0 ? date.timeIntervalSince(stamp) * rate : 0
        let value = elapsedBase + delta
        return max(0, duration > 0 ? min(value, duration) : value)
    }

    func scrub(to seconds: Double) {
        elapsedBase = seconds
        stamp = Date()
        MediaEngine.shared.seek(to: seconds)
    }

    func openApp() {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
        }
    }
}

@MainActor @Observable
final class Ticker {
    static let shared = Ticker()
    var now = Date()
    private var timer: Timer?
    private var clients = 0

    func acquire() {
        clients += 1
        guard timer == nil else { return }
        let t = Timer(timeInterval: 0.25, repeats: true) { _ in
            MainActor.assumeIsolated { Ticker.shared.now = Date() }
        }
        t.tolerance = 0.05
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func release() {
        clients = max(0, clients - 1)
        if clients == 0 {
            timer?.invalidate()
            timer = nil
        }
    }
}
