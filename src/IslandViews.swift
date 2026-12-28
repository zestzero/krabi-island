import AppKit
import SwiftUI

struct IslandRoot: View {
    var body: some View {
        IslandView()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .environment(\.colorScheme, .dark)
    }
}

struct IslandView: View {
    var body: some View {
        let model = IslandModel.shared
        let _ = PluginStatusModel.shared.snapshots
        let _ = SettingsStore.shared.sourceOrder
        let mode = model.displayMode
        let chromeMode: IslandChromeMode = {
            switch mode {
            case .compact: return .compact
            case .peek: return .peek
            case .expanded: return .expanded
            }
        }()
        let chrome = IslandPresentation.chrome(for: chromeMode)
        let size = model.targetSize
        let shape = IslandShape(flare: model.flare, radius: model.cornerRadius)
        let anim = Motion.pick(mode == .compact ? Motion.shrink : Motion.grow)

        ZStack(alignment: .top) {
            CompactContent()
                .opacity(mode == .compact ? 1 : 0)
                .allowsHitTesting(mode == .compact)
            PeekContent()
                .opacity(mode == .peek ? 1 : 0)
                .allowsHitTesting(mode == .peek)
            ExpandedContent()
                .opacity(mode == .expanded ? 1 : 0)
                .allowsHitTesting(mode == .expanded)
        }
        .frame(width: size.width, height: size.height, alignment: .top)
        .background { shape.fill(Color.black) }
        .clipShape(shape)
        .overlay { shape.stroke(Color.white.opacity(chrome.hairlineOpacity), lineWidth: 0.5) }
        .compositingGroup()
        .shadow(color: .black.opacity(chrome.shadowOpacity), radius: chrome.shadowRadius, y: chrome.shadowY)
        .scaleEffect(model.hovering && mode == .compact && !Motion.reduceMotion ? 1.06 : 1, anchor: .top)
        .padding(.top, model.topInset)
        .contentShape(shape)
        .onTapGesture { if mode != .expanded { IslandController.shared?.expand(pinned: true) } }
        .animation(anim, value: size)
        .animation(anim, value: mode)
        .animation(anim, value: model.cornerRadius)
        .animation(Motion.pick(Motion.snappy), value: model.hovering)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Phi Phi Island")
    }
}

struct CompactContent: View {
    var body: some View {
        let model = IslandModel.shared
        let kind = model.compactKind
        let wing = model.wing(for: kind)
        HStack(spacing: 0) {
            HStack(spacing: 0) { leading(kind); Spacer(minLength: 0) }
                .padding(.leading, 10).frame(width: wing)
            center().frame(width: model.geometry.baseWidth)
            HStack(spacing: 0) { Spacer(minLength: 0); trailing(kind) }
                .padding(.trailing, 10).frame(width: wing)
        }
        .padding(.horizontal, model.flare)
        .frame(height: model.targetSize.height)
        .foregroundStyle(Ink.primary)
        .clipped()
        .animation(Motion.pick(Motion.morph), value: kind)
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
            AICompactIcon(snapshot: IslandModel.shared.featuredPlugin).transition(pop)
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
            ActivityPulse(active: true, color: .white).frame(width: 16, height: 12).transition(pop)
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

struct PeekContent: View {
    var body: some View {
        let model = IslandModel.shared
        VStack(spacing: 0) {
            Color.clear.frame(height: model.geometry.barHeight)
            TrackPeekRow()
                .padding(.horizontal, Space.xl + model.flare)
                .frame(height: 60)
        }
        .foregroundStyle(Ink.primary)
    }
}

private struct TrackPeekRow: View {
    var body: some View {
        let media = MediaModel.shared
        HStack(spacing: Space.m) {
            ArtworkView(image: media.artwork, appIcon: media.appIcon, size: 38, radius: 9, badge: false, glow: true)
            VStack(alignment: .leading, spacing: 1) {
                Text(media.displayTitle).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                Text(media.displayArtist).font(.system(size: 12)).foregroundStyle(Ink.secondary).lineLimit(1)
            }
            Spacer(minLength: 8)
            Waveform(playing: media.playing, color: media.accent).frame(width: 20, height: 16)
        }
    }
}

struct ExpandedContent: View {
    var body: some View {
        let model = IslandModel.shared
        let g = model.geometry
        VStack(spacing: 0) {
            if model.headerInBar {
                IslandHeader().frame(height: max(g.barHeight, 36))
            } else {
                Color.clear.frame(height: g.barHeight)
                IslandHeader().frame(height: 36)
            }
            featuredCard()
                .frame(height: model.featuredCardHeight)
                .padding(.top, Space.cardTop)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, model.cardInset + model.flare)
        .foregroundStyle(Ink.primary)
    }

    @ViewBuilder private func featuredCard() -> some View {
        switch IslandModel.shared.featuredSource {
        case .plugin:
            FeaturedToolCard(snapshot: IslandModel.shared.featuredPlugin)
        case .music, .none:
            MediaCard()
        }
    }
}

struct IslandHeader: View {
    var body: some View {
        let model = IslandModel.shared
        HStack(spacing: 8) {
            Text(IslandModel.shared.featuredPlugin?.displayName ?? "Now Playing")
                .font(.system(size: 13, weight: .semibold))
            Spacer(minLength: 4)
            Button { withAnimation(Motion.snappy) { model.pinned.toggle() } } label: {
                Image(systemName: model.pinned ? "pin.fill" : "pin")
                    .font(.system(size: 12, weight: .semibold))
                    .rotationEffect(.degrees(model.pinned ? 0 : 40))
                    .foregroundStyle(model.pinned ? Ink.primary : Ink.secondary)
            }
            .buttonStyle(IconButtonStyle(size: 26))
            .help(model.pinned ? "Unpin" : "Keep open")
        }
    }
}
