import AppKit
import Carbon
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    static weak var shared: AppDelegate?
    private var island: IslandController?
    private var statusItem: NSStatusItem?
    private let hotKeys = HotKeys()

    func applicationDidFinishLaunching(_ notification: Notification) {
        AppDelegate.shared = self
        NSApp.setActivationPolicy(.accessory)
        island = IslandController()
        MediaEngine.shared.start()
        PluginHost.shared.start()
        setupStatusItem()
        hotKeys.install()
    }

    func applicationWillTerminate(_ notification: Notification) {
        MediaEngine.shared.stop()
        PluginHost.shared.stop()
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls { Debug.handle(url) }
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
                NSColor.black.set()
                let pill = NSBezierPath(roundedRect: NSRect(x: 1.5, y: 5.5, width: 15, height: 7), xRadius: 3.5, yRadius: 3.5)
                pill.lineWidth = 1.4
                pill.stroke()
                NSBezierPath(ovalIn: NSRect(x: 10.6, y: 7.6, width: 2.8, height: 2.8)).fill()
                return true
            }
            image.isTemplate = true
            button.image = image
            button.setAccessibilityLabel("Krabi Island")
        }
        let menu = NSMenu()
        func add(_ title: String, _ action: Selector, _ key: String = "") {
            let m = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
            m.target = self
        }
        add("Show Island", #selector(showIsland))
        menu.addItem(.separator())
        for snapshot in PluginStatusModel.shared.snapshots.isEmpty
            ? fallbackPluginMenu()
            : PluginStatusModel.shared.snapshots {
            let item = menu.addItem(withTitle: snapshot.displayName, action: #selector(togglePlugin(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = snapshot.id
            item.state = PluginHost.shared.isEnabled(snapshot.id) ? .on : .off
        }
        menu.addItem(.separator())
        add("Quit Krabi Island", #selector(quit), "q")
        menu.delegate = self
        item.menu = menu
        statusItem = item
    }

    private func fallbackPluginMenu() -> [PluginSnapshot] {
        [
            PluginSnapshot(id: "chatgpt", displayName: "ChatGPT", enabled: true, phase: .unknown, symbolName: "bubble.left.and.bubble.right", bundleIDs: [], updatedAt: Date()),
            PluginSnapshot(id: "orca", displayName: "Orca", enabled: true, phase: .unknown, symbolName: "circle.hexagongrid", bundleIDs: [], updatedAt: Date()),
            PluginSnapshot(id: "cursor", displayName: "Cursor", enabled: true, phase: .unknown, symbolName: "chevron.left.forwardslash.chevron.right", bundleIDs: [], updatedAt: Date()),
        ]
    }

    @objc func showIsland() { island?.show() }
    @objc func quit() { NSApp.terminate(nil) }
    func toggleIsland() { island?.toggle() }

    @objc func togglePlugin(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        let enabled = !PluginHost.shared.isEnabled(id)
        PluginHost.shared.setEnabled(id, enabled)
        sender.state = enabled ? .on : .off
    }
}

extension AppDelegate: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        for item in menu.items {
            guard let id = item.representedObject as? String else { continue }
            item.state = PluginHost.shared.isEnabled(id) ? .on : .off
        }
    }
}

final class HotKeys {
    private var keys: [EventHotKeyRef] = []
    private var handler: EventHandlerRef?
    private static let modifiers: UInt32 = UInt32(controlKey | optionKey)

    func install() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            if id.id == 1 {
                DispatchQueue.main.async { AppDelegate.shared?.toggleIsland() }
            }
            return noErr
        }, 1, &spec, nil, &handler)
        var ref: EventHotKeyRef?
        if RegisterEventHotKey(UInt32(kVK_Space), Self.modifiers, EventHotKeyID(signature: 0x4B524249, id: 1),
                               GetApplicationEventTarget(), 0, &ref) == noErr, let ref {
            keys.append(ref)
        }
    }

    deinit {
        for key in keys { UnregisterEventHotKey(key) }
        if let handler { RemoveEventHandler(handler) }
    }
}

@MainActor
enum Debug {
    static func handle(_ url: URL) {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func q(_ name: String) -> String? { items.first { $0.name == name }?.value }
        let model = IslandModel.shared
        switch q("mode") {
        case "expanded":
            model.clearPeek()
            model.mode = .expanded
            model.pinned = true
        case "peek":
            model.mode = .compact
            model.hovering = false
            model.peek = .track
        case "compact":
            model.mode = .compact
            model.clearPeek()
        default:
            break
        }
        switch url.path {
        case "/plugins":
            var phases: [String: PluginPhase] = [:]
            for id in PluginHost.shared.registeredIDs {
                if let raw = q(id), let phase = PluginPhase(rawValue: raw) { phases[id] = phase }
            }
            if q("clear") == "1" { PluginHost.shared.clearDemo() }
            else { PluginHost.shared.applyDemo(phases) }
        case "/demo":
            MediaEngine.shared.holdDemo = true
            demoMedia(playing: q("playing") != "0")
        case "/clear":
            MediaEngine.shared.holdDemo = false
            MediaModel.shared.active = false
            MediaModel.shared.playing = false
            IslandController.shared?.collapse()
            MediaEngine.shared.retry()
        case "/snapshot":
            if let path = q("path") { IslandController.shared?.snapshot(to: path) }
        case "/expand":
            IslandController.shared?.expand(pinned: true)
        case "/collapse":
            IslandController.shared?.collapse()
        case "/state":
            if let path = q("path") { writeState(to: path) }
        case "/pointer":
            if let path = q("path") { writePointer(to: path) }
        case "/toggle":
            MediaEngine.shared.toggle()
        case "/next":
            MediaEngine.shared.next()
        case "/prev":
            MediaEngine.shared.previous()
        case "/seek":
            if let t = q("t").flatMap(Double.init) { MediaEngine.shared.seek(to: t) }
        default:
            break
        }
        if let path = q("snapshot") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                IslandController.shared?.snapshot(to: path)
                if let state = q("state") { writeState(to: state) }
            }
        } else if let path = q("state") {
            writeState(to: path)
        }
    }

    static func writeState(to path: String) {
        let model = IslandModel.shared
        let media = MediaModel.shared
        let plugins = PluginStatusModel.shared.snapshots.map {
            "plugin id=\($0.id) enabled=\($0.enabled) phase=\($0.phase.rawValue) status=\($0.displayStatus)"
        }.joined(separator: "\n")
        let text = """
        mode=\(model.mode) display=\(model.displayMode) peek=\(String(describing: model.peek)) pinned=\(model.pinned) hovering=\(model.hovering)
        size=\(Int(model.targetSize.width))x\(Int(model.targetSize.height)) notch=\(model.geometry.hasNotch) bar=\(Int(model.geometry.barHeight)) base=\(Int(model.geometry.baseWidth))
        media active=\(media.active) playing=\(media.playing) title=\(media.title) artist=\(media.artist) duration=\(media.duration)
        compact=\(model.compactKind)
        \(plugins)
        """
        try? text.write(to: URL(fileURLWithPath: path), atomically: true, encoding: .utf8)
    }

    static func writePointer(to path: String) {
        let p = NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main
        let text = "mouse=\(p.x),\(p.y) screenTop=\(screen?.frame.maxY ?? 0) midX=\(screen?.frame.midX ?? 0)\n"
        try? text.write(to: URL(fileURLWithPath: path), atomically: true, encoding: .utf8)
    }

    static func demoMedia(playing: Bool) {
        let m = MediaModel.shared
        m.active = true
        m.playing = playing
        m.title = "Railay"
        m.artist = "Krabi"
        m.album = "Island"
        m.appName = "Music"
        m.duration = 214
        m.elapsedBase = 42
        m.stamp = Date()
        m.rate = playing ? 1 : 0
        m.trackKey = "demo|Railay|Krabi"
        m.accent = Color(red: 0.36, green: 0.78, blue: 0.72)
    }
}
