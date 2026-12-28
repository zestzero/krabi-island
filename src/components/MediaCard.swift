import AppKit
import SwiftUI

struct MediaCardActions {
    var onToggle: () -> Void = {}
    var onPrevious: () -> Void = {}
    var onNext: () -> Void = {}
    var onReconnect: () -> Void = {}
    var onScrub: (Double) -> Void = { _ in }
    var onOpenApp: () -> Void = {}
}

struct MediaCard: View {
    var actions: MediaCardActions

    var body: some View {
        let media = MediaModel.shared
        if !media.active {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Image(systemName: "music.note")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Ink.tertiary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Ink.fill))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(media.error ?? "Nothing playing")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Play something in Music, Spotify, Podcasts, or your browser.")
                            .font(.system(size: 12))
                            .foregroundStyle(Ink.secondary)
                    }
                    Spacer()
                    if media.error != nil {
                        Button("Reconnect") { actions.onReconnect() }
                            .buttonStyle(.plain)
                            .font(.system(size: 12, weight: .semibold))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: 12) {
                HStack(alignment: .center, spacing: 14) {
                    Button { actions.onOpenApp() } label: {
                        ArtworkView(image: media.artwork, appIcon: media.appIcon, size: 60, radius: 13,
                                    badge: !media.artworkIsIcon, glow: !media.artworkIsIcon)
                    }
                    .buttonStyle(.plain)
                    .help("Open \(media.appName)")
                    VStack(alignment: .leading, spacing: 2) {
                        Text(media.displayTitle)
                            .font(.system(size: 15, weight: .semibold)).tracking(-0.2)
                            .lineLimit(1).truncationMode(.tail)
                        HStack(spacing: 5) {
                            Text(media.displayArtist).lineLimit(1).truncationMode(.tail)
                            if !media.album.isEmpty && media.album != media.title {
                                Text("·").foregroundStyle(Ink.quaternary)
                                Text(media.album).lineLimit(1).truncationMode(.tail)
                                    .foregroundStyle(Ink.tertiary).layoutPriority(-1)
                            }
                        }
                        .font(.system(size: 13)).foregroundStyle(Ink.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Waveform(playing: media.playing, color: media.accent)
                        .frame(width: 20, height: 16)
                        .opacity(media.playing ? 1 : 0.45)
                }
                ScrubberRow(onScrub: actions.onScrub)
                TransportRow(actions: actions)
            }
        }
    }
}

private struct TransportRow: View {
    var actions: MediaCardActions

    var body: some View {
        let media = MediaModel.shared
        HStack(spacing: 14) {
            Button { actions.onPrevious() } label: {
                Image(systemName: "backward.fill").font(.system(size: 16, weight: .semibold))
            }
            .buttonStyle(IconButtonStyle(size: 34)).disabled(!media.canSkip)
            .accessibilityLabel("Previous")
            Button { actions.onToggle() } label: {
                Image(systemName: media.playing ? "pause.fill" : "play.fill")
                    .font(.system(size: 23, weight: .semibold))
                    .contentTransition(.symbolEffect(.replace.offUp))
            }
            .buttonStyle(IconButtonStyle(size: 38))
            .keyboardShortcut(.space, modifiers: [])
            .accessibilityLabel(media.playing ? "Pause" : "Play")
            Button { actions.onNext() } label: {
                Image(systemName: "forward.fill").font(.system(size: 16, weight: .semibold))
            }
            .buttonStyle(IconButtonStyle(size: 34)).disabled(!media.canSkip)
            .accessibilityLabel("Next")
        }
        .frame(maxWidth: .infinity)
        .frame(height: 38)
    }
}

private struct ScrubberRow: View {
    var onScrub: (Double) -> Void
    @State private var scrubbing: Double?

    var body: some View {
        let media = MediaModel.shared
        if media.duration > 0 {
            let elapsed = scrubbing ?? media.elapsed(at: Ticker.shared.now)
            HStack(spacing: 10) {
                Text(MediaCardClock.format(elapsed)).frame(width: 38, alignment: .leading)
                CapsuleSlider(value: elapsed / max(1, media.duration), tint: .white, label: "Playback position",
                              onChange: { scrubbing = $0 * media.duration },
                              onCommit: { onScrub($0 * media.duration); scrubbing = nil })
                    .animation(scrubbing == nil ? .linear(duration: 0.5) : nil, value: elapsed)
                Text("−" + MediaCardClock.format(media.duration - elapsed)).frame(width: 42, alignment: .trailing)
            }
            .font(.system(size: 11, weight: .medium)).monospacedDigit().foregroundStyle(Ink.tertiary)
            .onAppear { Ticker.shared.acquire() }
            .onDisappear { Ticker.shared.release() }
        } else {
            HStack(spacing: 6) {
                Circle().fill(Color.red).frame(width: 6, height: 6)
                Text("LIVE").font(.system(size: 11, weight: .bold)).foregroundStyle(Ink.secondary)
                Spacer()
            }.frame(height: 14)
        }
    }
}

enum MediaCardClock {
    static func format(_ seconds: Double) -> String {
        let s = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}