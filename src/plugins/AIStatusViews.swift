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
    var active: Bool
    var color: Color
    @State private var on = false

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Capsule()
                    .fill(color.opacity(active ? (on ? 1 : 0.35) : 0.35))
                    .frame(width: 3, height: on && active ? 11 : 6)
                    .animation(
                        Motion.reduceMotion || !active
                            ? nil
                            : .easeInOut(duration: 0.45).repeatForever().delay(Double(index) * 0.12),
                        value: on
                    )
            }
        }
        .onAppear { on = active }
        .onChange(of: active) { _, value in on = value }
        .accessibilityLabel(active ? "Busy" : "Idle")
    }
}

struct FeaturedToolCard: View {
    var snapshot: PluginSnapshot?

    var body: some View {
        let snapshot = snapshot
        VStack(alignment: .leading, spacing: 8) {
            Button {
                if let snapshot, snapshot.enabled && snapshot.phase != .unavailable {
                    PluginHost.shared.activate(snapshot.id)
                }
            } label: {
                HStack(spacing: 12) {
                    AICompactIcon(snapshot: snapshot)
                        .frame(width: 28, height: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(snapshot?.displayName ?? "AI Tool")
                            .font(.system(size: 15, weight: .semibold))
                        Text(detailLine(snapshot))
                            .font(.system(size: 12))
                            .foregroundStyle(Ink.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    Text(snapshot?.displayStatus ?? "Unknown")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(statusColor(snapshot))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if snapshot?.id == "orca" {
                if let sessions = snapshot?.sessions, !sessions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(sessions) { session in
                            Button {
                                PluginHost.shared.activate("orca")
                            } label: {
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

    private func detailLine(_ snapshot: PluginSnapshot?) -> String {
        guard let snapshot else { return "No status" }
        if snapshot.id == "orca", snapshot.runningCount > 0 {
            return snapshot.runningCount == 1 ? "1 running session" : "\(snapshot.runningCount) running sessions"
        }
        return snapshot.phase == .unavailable ? "Not running" : "Watching local activity"
    }

    private func statusColor(_ snapshot: PluginSnapshot?) -> Color {
        guard let snapshot, snapshot.enabled else { return Ink.quaternary }
        switch snapshot.phase {
        case .busy: return Color.white
        case .waiting: return Color(red: 1, green: 0.78, blue: 0.35)
        case .idle: return Ink.secondary
        case .unknown: return Ink.tertiary
        case .unavailable: return Ink.quaternary
        }
    }
}
