import AppKit
import SwiftUI

struct ExpandedContent: View {
    var featuredSource: FeaturedSource
    var featuredPlugin: PluginSnapshot?
    var headerTitle: String
    var pinned: Bool
    var onPinToggle: () -> Void
    var onActivatePlugin: (String) -> Void
    var mediaActions: MediaCardActions

    var body: some View {
        let model = IslandModel.shared
        let g = model.geometry
        VStack(spacing: 0) {
            if model.headerInBar {
                IslandHeader(title: headerTitle, pinned: pinned, onPinToggle: onPinToggle)
                    .frame(height: max(g.barHeight, 36))
            } else {
                Color.clear.frame(height: g.barHeight)
                IslandHeader(title: headerTitle, pinned: pinned, onPinToggle: onPinToggle)
                    .frame(height: 36)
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
        switch featuredSource {
        case .plugin:
            FeaturedToolCard(snapshot: featuredPlugin, onActivate: onActivatePlugin)
        case .music, .none:
            MediaCard(actions: mediaActions)
        }
    }
}

struct IslandHeader: View {
    var title: String
    var pinned: Bool
    var onPinToggle: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
            Spacer(minLength: 4)
            Button(action: onPinToggle) {
                Image(systemName: pinned ? "pin.fill" : "pin")
                    .font(.system(size: 12, weight: .semibold))
                    .rotationEffect(.degrees(pinned ? 0 : 40))
                    .foregroundStyle(pinned ? Ink.primary : Ink.secondary)
            }
            .buttonStyle(IconButtonStyle(size: 26))
            .help(pinned ? "Unpin" : "Keep open")
        }
    }
}