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

struct AIToolsList: View {
    var body: some View {
        let plugins = PluginStatusModel.shared
        VStack(alignment: .leading, spacing: 6) {
            Text("AI Tools")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Ink.tertiary)
            ForEach(plugins.snapshots) { snapshot in
                Button {
                    if snapshot.enabled && snapshot.phase != .unavailable {
                        PluginHost.shared.activate(snapshot.id)
                    }
                } label: {
                    HStack(spacing: 8) {
                        AICompactIcon(snapshot: snapshot)
                            .frame(width: 16, height: 16)
                        Text(snapshot.displayName)
                            .font(.system(size: 12, weight: .medium))
                        Spacer(minLength: 8)
                        Text(snapshot.displayStatus)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(statusColor(snapshot))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!snapshot.enabled || snapshot.phase == .unavailable)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func statusColor(_ snapshot: PluginSnapshot) -> Color {
        guard snapshot.enabled else { return Ink.quaternary }
        switch snapshot.phase {
        case .busy: return Color.white
        case .waiting: return Color(red: 1, green: 0.78, blue: 0.35)
        case .idle: return Ink.secondary
        case .unknown: return Ink.tertiary
        case .unavailable: return Ink.quaternary
        }
    }
}
