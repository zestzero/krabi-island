import AppKit
import SwiftUI

private enum SettingsLinks {
    static let repository = URL(string: "https://github.com/zestzero/phi-phi-island")!
    static let feedback = URL(string: "https://github.com/zestzero/phi-phi-island/issues/new")!

    static func open(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
}

private enum SettingsSection: String, CaseIterable, Identifiable, Hashable {
    case general
    case agents
    case appearance
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return "General"
        case .agents: return "Agents"
        case .appearance: return "Appearance"
        case .about: return "About"
        }
    }

    var systemImage: String {
        switch self {
        case .general: return "gearshape"
        case .agents: return "cpu"
        case .appearance: return "paintbrush"
        case .about: return "info.circle"
        }
    }
}

struct SettingsView: View {
    @State private var selection: SettingsSection = .general

    var body: some View {
        HStack(spacing: 0) {
            List(selection: $selection) {
                ForEach(SettingsSection.allCases) { section in
                    Label(section.title, systemImage: section.systemImage)
                        .tag(section)
                }
            }
            .listStyle(.sidebar)
            .frame(minWidth: 160, idealWidth: 180, maxWidth: 200)

            Divider()

            settingsDetail(for: selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(minWidth: 640, minHeight: 480)
    }

    @ViewBuilder
    private func settingsDetail(for section: SettingsSection) -> some View {
        switch section {
        case .general:
            GeneralSettingsPane()
        case .agents:
            AgentsSettingsPane()
        case .appearance:
            AppearanceSettingsPane()
        case .about:
            AboutSettingsPane()
        }
    }
}

private struct GeneralSettingsPane: View {
    private let settings = SettingsStore.shared

    var body: some View {
        let order = settings.sourceOrder
        let _ = MediaModel.shared.playing

        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Priority")
                    .font(.system(size: 13, weight: .semibold))
                Text("Drag sources to set order. The island shows the highest source that is currently active.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            List {
                ForEach(Array(order.enumerated()), id: \.element) { index, id in
                    HStack(spacing: 10) {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 16, alignment: .trailing)
                        Text(IslandSource.displayName(id))
                            .font(.system(size: 13, weight: .medium))
                        Spacer()
                        if id == IslandSource.music {
                            Text(MediaModel.shared.playing ? "Playing" : "Idle")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onMove { settings.move(from: $0, to: $1) }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct AgentsSettingsPane: View {
    private let plugins = PluginStatusModel.shared

    var body: some View {
        let _ = plugins.snapshots

        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Agents")
                    .font(.system(size: 13, weight: .semibold))
                Text("Turn built-in status plugins on or off. Disabled agents do not compete for the island.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            List {
                ForEach(IslandSource.pluginIDs, id: \.self) { id in
                    HStack(spacing: 10) {
                        Text(IslandSource.displayName(id))
                            .font(.system(size: 13, weight: .medium))
                        Spacer()
                        if let snapshot = plugins.snapshot(id: id) {
                            Text(snapshot.displayStatus)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                        Toggle("", isOn: Binding(
                            get: { PluginHost.shared.isEnabled(id) },
                            set: { PluginHost.shared.setEnabled(id, $0) }
                        ))
                        .labelsHidden()
                        .toggleStyle(.switch)
                    }
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct AppearanceSettingsPane: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Appearance")
                .font(.system(size: 13, weight: .semibold))
            Text("Island theme and loading customization are not available yet. You will be able to pick a theme and customize the loading animation in a future update.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct AboutSettingsPane: View {
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("About")
                .font(.system(size: 13, weight: .semibold))
            Text("Phi Phi Island is a menu-bar notch overlay for macOS. It shows the highest-priority active source—Music, ChatGPT, Orca, or Cursor—and keeps AI tool status private and coarse-grained.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Version \(appVersion)")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.tertiary)
            HStack(spacing: 12) {
                Button("View repository on GitHub") {
                    SettingsLinks.open(SettingsLinks.repository)
                }
                Button("Send feedback") {
                    SettingsLinks.open(SettingsLinks.feedback)
                }
            }
            .controlSize(.regular)
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}