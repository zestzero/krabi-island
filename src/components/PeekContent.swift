import AppKit
import SwiftUI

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