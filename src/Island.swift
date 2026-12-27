// The island window: a fixed transparent canvas. The island animates inside it.
// Pointer tracking is event-driven. Hit testing is limited to the island rect
// so the canvas does not steal clicks from the menu bar.

import AppKit
import SwiftUI

final class IslandPanel: NSPanel {
    var onEscape: (() -> Void)?
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func cancelOperation(_ sender: Any?) { onEscape?() }
}

final class IslandHostingView<Content: View>: NSHostingView<Content> {
    var hitRect: () -> CGRect = { .zero }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = convert(point, from: superview)
        guard hitRect().contains(local) else { return nil }
        return super.hitTest(point)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

@MainActor
final class IslandController {
    static var shared: IslandController?

    let panel: IslandPanel
    private let host: IslandHostingView<IslandRoot>
    private let model = IslandModel.shared
    private var screen: NSScreen
    private let canvas = CGSize(width: 760, height: 460)
    private var centerX: CGFloat = 0
    private var monitors: [Any] = []
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []
    private var pollTimer: Timer?
    private var expandWork: DispatchWorkItem?
    private var collapseWork: DispatchWorkItem?
    private var inside = false
    private var suppressHoverUntil = Date.distantPast

    init() {
        screen = NSScreen.main ?? NSScreen.screens[0]
        panel = IslandPanel(contentRect: NSRect(origin: .zero, size: canvas),
                            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isMovable = false
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.isReleasedWhenClosed = false
        host = IslandHostingView(rootView: IslandRoot())
        host.sizingOptions = []
        host.frame = NSRect(origin: .zero, size: canvas)
        panel.contentView = host
        IslandController.shared = self

        host.hitRect = { [weak self] in self?.localPillRect() ?? .zero }
        panel.onEscape = { [weak self] in self?.collapse() }

        layout()
        panel.orderFrontRegardless()
        installMonitors()
        installObservers()
    }

    private func chosenScreen() -> NSScreen {
        NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main ?? NSScreen.screens[0]
    }

    func layout() {
        screen = chosenScreen()
        var g = IslandGeometry()
        let notchHeight = screen.safeAreaInsets.top
        if notchHeight > 0, let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            g.hasNotch = true
            g.notchWidth = max(120, right.minX - left.maxX)
            g.barHeight = notchHeight
            centerX = (left.maxX + right.minX) / 2
        } else {
            let measured = screen.frame.maxY - screen.visibleFrame.maxY
            g.barHeight = (measured >= 20 && measured <= 44) ? measured : max(22, NSStatusBar.system.thickness)
            centerX = screen.frame.midX
        }
        if model.geometry != g { model.geometry = g }
        panel.setFrame(NSRect(x: (centerX - canvas.width / 2).rounded(),
                              y: screen.frame.maxY - canvas.height,
                              width: canvas.width, height: canvas.height), display: true)
    }

    private var pillRect: CGRect {
        let size = model.targetSize, top = model.topInset
        return CGRect(x: centerX - size.width / 2, y: screen.frame.maxY - top - size.height,
                      width: size.width, height: size.height)
    }

    private func localPillRect() -> CGRect {
        let size = model.targetSize, top = model.topInset
        let x = (canvas.width - size.width) / 2
        let y = host.isFlipped ? top : canvas.height - top - size.height
        return CGRect(x: x, y: host.isFlipped ? 0 : y, width: size.width, height: size.height + top)
            .insetBy(dx: -4, dy: -4)
    }

    nonisolated static func isInside(_ p: CGPoint, pill: CGRect, screenTop: CGFloat) -> Bool {
        p.x >= pill.minX - 4 && p.x <= pill.maxX + 4 && p.y >= pill.minY - 4 && p.y <= screenTop
    }

    private func installMonitors() {
        let moved: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged]
        if let m = NSEvent.addGlobalMonitorForEvents(matching: moved, handler: { _ in
            MainActor.assumeIsolated { IslandController.shared?.pointerMoved() }
        }) { monitors.append(m) }
        if let m = NSEvent.addLocalMonitorForEvents(matching: moved, handler: { e in
            MainActor.assumeIsolated { IslandController.shared?.pointerMoved() }
            return e
        }) { monitors.append(m) }
        if let m = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown], handler: { _ in
            MainActor.assumeIsolated { IslandController.shared?.clickedOutside() }
        }) { monitors.append(m) }
    }

    private func pointerMoved() {
        let p = NSEvent.mouseLocation
        let nowInside = Self.isInside(p, pill: pillRect, screenTop: screen.frame.maxY)
        guard nowInside != inside else { return }
        inside = nowInside
        pointerChanged()
    }

    private func pointerChanged() {
        panel.ignoresMouseEvents = !inside
        if model.hovering != inside { model.hovering = inside }
        if inside {
            collapseWork?.cancel()
            startPolling()
            if model.mode != .expanded && Date() > suppressHoverUntil {
                let work = DispatchWorkItem { [weak self] in
                    guard let self, self.inside else { return }
                    self.expand(pinned: false)
                }
                expandWork?.cancel()
                expandWork = work
                DispatchQueue.main.asyncAfter(deadline: .now() + (model.displayMode == .peek ? 0.05 : 0.1), execute: work)
            }
        } else {
            stopPolling()
            expandWork?.cancel()
            if model.mode == .expanded && !model.pinned {
                let work = DispatchWorkItem { [weak self] in self?.collapse() }
                collapseWork?.cancel()
                collapseWork = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.32, execute: work)
            }
        }
    }

    private func startPolling() {
        guard pollTimer == nil else { return }
        let t = Timer(timeInterval: 1.0 / 30, repeats: true) { _ in
            MainActor.assumeIsolated { IslandController.shared?.pointerMoved() }
        }
        RunLoop.main.add(t, forMode: .common)
        pollTimer = t
    }

    private func stopPolling() { pollTimer?.invalidate(); pollTimer = nil }

    private func clickedOutside() {
        guard model.mode == .expanded, !pillRect.contains(NSEvent.mouseLocation) else { return }
        collapse()
    }

    func expand(pinned: Bool) {
        expandWork?.cancel()
        collapseWork?.cancel()
        if model.mode != .expanded {
            model.clearPeek()
            withAnimation(Motion.pick(Motion.grow)) { model.mode = .expanded }
        }
        if pinned { model.pinned = true }
        panel.ignoresMouseEvents = false
    }

    func toggle() {
        if model.mode == .expanded { collapse() } else { expand(pinned: true) }
    }

    func collapse() {
        expandWork?.cancel()
        collapseWork?.cancel()
        guard model.mode == .expanded else { return }
        withAnimation(Motion.pick(Motion.shrink)) {
            model.mode = .compact
            model.pinned = false
        }
        suppressHoverUntil = Date().addingTimeInterval(0.5)
        if !inside { panel.ignoresMouseEvents = true }
    }

    private func installObservers() {
        let nc = NotificationCenter.default
        let ws = NSWorkspace.shared.notificationCenter
        func add(_ center: NotificationCenter, _ name: Notification.Name, _ block: @escaping @MainActor () -> Void) {
            observers.append((center, center.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { block() }
            }))
        }
        add(nc, NSApplication.didChangeScreenParametersNotification) { IslandController.shared?.layout() }
        add(ws, NSWorkspace.activeSpaceDidChangeNotification) { IslandController.shared?.collapse() }
        add(ws, NSWorkspace.willSleepNotification) { IslandController.shared?.collapse() }
        add(ws, NSWorkspace.didWakeNotification) {
            IslandController.shared?.layout()
            MediaEngine.shared.retry()
        }
    }

    func show() {
        panel.orderFrontRegardless()
        expand(pinned: true)
    }

    func hide() {
        collapse()
        panel.orderOut(nil)
    }

    func snapshot(to path: String) {
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return }
        host.cacheDisplay(in: host.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }
}
