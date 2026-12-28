import AppKit
import SwiftUI

struct AICompactIcon: View {
    var snapshot: PluginSnapshot?

    var body: some View {
        if let snapshot, let icon = ActivityProbe.icon(bundleIDs: snapshot.bundleIDs) {
            Image(nsImage: icon).resizable().frame(width: 17, height: 17)
        } else {
            Image(systemName: snapshot?.symbolName ?? "sparkle")
                .font(.system(size: 11, weight: .semibold))
        }
    }
}

struct ActivityPulse: View {
    var phase: PluginPhase
    var color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let active = phase == .busy
        let pulsing = active && !reduceMotion
        Capsules(color: color, active: active, pulsing: pulsing)
            .id(pulsing)
            .accessibilityLabel(phase.label)
    }

    private struct Capsules: View {
        var color: Color
        var active: Bool
        var pulsing: Bool
        @State private var on = false

        var body: some View {
            let emphasized = active && (!pulsing || on)
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { index in
                    Capsule()
                        .fill(color.opacity(emphasized ? 1 : 0.35))
                        .frame(width: 3, height: emphasized ? 11 : 6)
                        .animation(
                            pulsing
                                ? .easeInOut(duration: 0.45).repeatForever().delay(Double(index) * 0.12)
                                : nil,
                            value: on
                        )
                }
            }
            .onAppear { on = pulsing }
        }
    }
}

struct FeaturedToolCard: View {
    var snapshot: PluginSnapshot?
    var onActivate: (String) -> Void

    var body: some View {
        let snapshot = snapshot
        VStack(alignment: .leading, spacing: 8) {
            Button {
                if let snapshot, snapshot.enabled && snapshot.phase != .unavailable {
                    onActivate(snapshot.id)
                }
            } label: {
                HStack(spacing: 12) {
                    AICompactIcon(snapshot: snapshot)
                        .frame(width: 28, height: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(snapshot?.displayName ?? "AI Tool")
                            .font(.system(size: 15, weight: .semibold))
                        Text(FeaturedToolCardPresentation.detailLine(snapshot))
                            .font(.system(size: 12))
                            .foregroundStyle(Ink.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    Text(snapshot?.displayStatus ?? "Unknown")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(FeaturedToolCardPresentation.statusColor(snapshot))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if snapshot?.id == "orca" {
                if let sessions = snapshot?.sessions, !sessions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(sessions) { session in
                            Button { onActivate("orca") } label: {
                                Text(session.summary)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Ink.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if let usage = snapshot?.usage, !usage.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(usage.prefix(4))) { sample in
                            HStack(spacing: 8) {
                                Text("\(sample.provider) \(sample.window)")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Ink.tertiary)
                                    .lineLimit(1)
                                    .frame(width: 132, alignment: .leading)
                                GeometryReader { geo in
                                    Capsule()
                                        .fill(Color.white.opacity(0.16))
                                        .overlay(alignment: .leading) {
                                            Capsule()
                                                .fill(Color.white.opacity(0.85))
                                                .frame(width: max(4, geo.size.width * CGFloat(min(max(sample.usedPercent, 0), 100) / 100)))
                                        }
                                }
                                .frame(height: 5)
                                Text("\(Int(sample.usedPercent.rounded()))%")
                                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(Ink.secondary)
                                    .frame(width: 36, alignment: .trailing)
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}