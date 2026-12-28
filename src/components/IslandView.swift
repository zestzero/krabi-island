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
    private let pluginActivate: (String) -> Void = { PluginHost.shared.activate($0) }

    private var mediaActions: MediaCardActions {
        MediaCardActions(
            onToggle: { MediaEngine.shared.toggle() },
            onPrevious: { MediaEngine.shared.previous() },
            onNext: { MediaEngine.shared.next() },
            onReconnect: { MediaEngine.shared.retry() },
            onScrub: { MediaModel.shared.scrub(to: $0) },
            onOpenApp: { MediaModel.shared.openApp() }
        )
    }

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
        let featuredPlugin = model.featuredPlugin
        let featuredSource = model.featuredSource
        let onPinToggle = { withAnimation(Motion.snappy) { model.pinned.toggle() } }

        ZStack(alignment: .top) {
            CompactContent(featuredPlugin: featuredPlugin, compactKind: model.compactKind)
                .opacity(mode == .compact ? 1 : 0)
                .allowsHitTesting(mode == .compact)
            PeekContent()
                .opacity(mode == .peek ? 1 : 0)
                .allowsHitTesting(mode == .peek)
            ExpandedContent(
                featuredSource: featuredSource,
                featuredPlugin: featuredPlugin,
                headerTitle: featuredPlugin?.displayName ?? "Now Playing",
                pinned: model.pinned,
                onPinToggle: onPinToggle,
                onActivatePlugin: pluginActivate,
                mediaActions: mediaActions
            )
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