import AppKit
import SwiftUI

@MainActor
final class SettingsController: NSObject, NSWindowDelegate {
    static let shared = SettingsController()
    private var window: NSWindow?

    func show() {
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