import AppKit
import Observation
import SwiftUI

enum SettingsSection: String, CaseIterable, Identifiable, Hashable {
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

@MainActor @Observable
final class SettingsNavigation {
    static let shared = SettingsNavigation()
    var selection: SettingsSection = .general
}

@MainActor
final class SettingsController: NSObject, NSWindowDelegate {
    static let shared = SettingsController()
    private var window: NSWindow?

    func show(section: SettingsSection? = nil) {
        if let section {
            SettingsNavigation.shared.selection = section
        }
        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 640, height: 480),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Phi Phi Island Settings"
            window.isReleasedWhenClosed = false
            window.delegate = self
            let hostingView = NSHostingView(rootView: SettingsView())
            hostingView.frame = window.contentView!.bounds
            hostingView.autoresizingMask = [.width, .height]
            window.contentView = hostingView
            window.center()
            self.window = window
        }
        applyActivationPolicy(settingsVisible: true)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func snapshot(to path: String) {
        guard let contentView = window?.contentView else { return }
        contentView.layoutSubtreeIfNeeded()
        guard let rep = contentView.bitmapImageRepForCachingDisplay(in: contentView.bounds) else { return }
        contentView.cacheDisplay(in: contentView.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }

    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async {
            if NSApp.windows.allSatisfy({ !$0.isVisible || $0 is IslandPanel }) {
                self.applyActivationPolicy(settingsVisible: false)
            }
        }
    }

    private func applyActivationPolicy(settingsVisible: Bool) {
        switch AppActivation.policy(settingsVisible: settingsVisible) {
        case .accessory:
            NSApp.setActivationPolicy(.accessory)
        case .regular:
            NSApp.setActivationPolicy(.regular)
        }
    }
}