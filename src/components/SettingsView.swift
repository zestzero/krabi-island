import AppKit
import SwiftUI

struct SettingsView: View {
    var body: some View {
        let settings = SettingsStore.shared
        let plugins = PluginStatusModel.shared
        VStack(alignment: .leading, spacing: 18) {
            Text("Priority")
                .font(.system(size: 13, weight: .semibold))
            Text("The island shows the highest source that is currently active.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            VStack(spacing: 6) {
                ForEach(Array(settings.sourceOrder.enumerated()), id: \.element) { index, id in
                    HStack(spacing: 10) {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 16)
                        Text(IslandSource.displayName(id))
                            .font(.system(size: 13, weight: .medium))
                        Spacer()
                        if id != IslandSource.music, let snapshot = plugins.snapshot(id: id) {
                            Text(snapshot.displayStatus)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Toggle("", isOn: Binding(
                                get: { PluginHost.shared.isEnabled(id) },
                                set: { PluginHost.shared.setEnabled(id, $0) }
                            ))
                            .labelsHidden()
                            .toggleStyle(.switch)
                        } else {
                            Text(MediaModel.shared.playing ? "Playing" : "Idle")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                        Button { settings.moveUp(id) } label: {
                            Image(systemName: "chevron.up")
                        }
                        .disabled(index == 0)
                        Button { settings.moveDown(id) } label: {
                            Image(systemName: "chevron.down")
                        }
                        .disabled(index == settings.sourceOrder.count - 1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.primary.opacity(0.05)))
                }
            }
            Spacer()
        }
        .padding(20)
        .frame(minWidth: 420, minHeight: 460)
    }
}