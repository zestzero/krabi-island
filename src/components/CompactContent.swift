import AppKit
import SwiftUI

struct CompactContent: View {
    var featuredPlugin: PluginSnapshot?
    var compactKind: CompactKind
    var pulsing: Bool

    var body: some View {
        let model = IslandModel.shared
        let wing = model.wing(for: compactKind)
        HStack(spacing: 0) {
            HStack(spacing: 0) { leading(compactKind); Spacer(minLength: 0) }
                .padding(.leading, 10).frame(width: wing)
            center().frame(width: model.geometry.baseWidth)
            HStack(spacing: 0) { Spacer(minLength: 0); trailing(compactKind) }
                .padding(.trailing, 10).frame(width: wing)
        }
        .padding(.horizontal, model.flare)
        .frame(height: model.targetSize.height)
        .foregroundStyle(Ink.primary)
        .clipped()
        .animation(Motion.pick(Motion.morph), value: compactKind)
    }

    private var pop: AnyTransition { .scale(scale: 0.4).combined(with: .opacity) }

    @ViewBuilder private func leading(_ kind: CompactKind) -> some View {
        let media = MediaModel.shared
        switch kind {
        case .media:
            if let art = media.artwork, !media.artworkIsIcon {
                ArtworkView(image: art, size: 18, radius: 4.5, badge: false).transition(pop)
            } else if let icon = media.appIcon {
                Image(nsImage: icon).resizable().frame(width: 17, height: 17).transition(pop)
            } else {
                Image(systemName: "music.note").font(.system(size: 11, weight: .semibold)).transition(pop)
            }
        case .ai:
            AICompactIcon(snapshot: featuredPlugin).transition(pop)
        case .idle:
            EmptyView()
        }
    }

    @ViewBuilder private func trailing(_ kind: CompactKind) -> some View {
        switch kind {
        case .media:
            Waveform(playing: MediaModel.shared.playing, color: MediaModel.shared.accent)
                .frame(width: 16, height: 12).transition(pop)
        case .ai:
            ActivityPulse(phase: featuredPlugin?.phase ?? .unknown, pulsing: pulsing)
                .frame(width: 16, height: 12)
        case .idle:
            EmptyView()
        }
    }

    @ViewBuilder private func center() -> some View {
        if IslandModel.shared.geometry.hasNotch {
            Color.clear
        } else if MediaModel.shared.active && !MediaModel.shared.playing {
            Text(MediaModel.shared.displayTitle)
                .font(.system(size: 12, weight: .medium))
                .lineLimit(1)
                .foregroundStyle(Ink.secondary)
                .padding(.horizontal, 4)
        } else {
            Color.clear
        }
    }
}
