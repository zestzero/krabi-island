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
    var pulsing: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !pulsing)) { context in
            let elapsed = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { index in
                    let cycle = (elapsed - Double(index) * 0.12) / 0.9
                    let emphasis = pulsing ? (1 - cos(cycle * 2 * .pi)) / 2 : (phase == .busy ? 1.0 : 0.0)
                    Capsule()
                        .fill(.white.opacity(0.35 + 0.65 * emphasis))
                        .frame(width: 3, height: 6 + 5 * emphasis)
                }
            }
            .frame(height: 12)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(phase.label)
        .transition(.identity)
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
