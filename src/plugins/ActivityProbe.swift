import AppKit
import Foundation

enum ActivityProbe {
    static let busyWindow: TimeInterval = 8
    static let cliTimeout: TimeInterval = 1.2

    static func runningApp(bundleIDs: [String]) -> NSRunningApplication? {
        let wanted = Set(bundleIDs)
        return NSWorkspace.shared.runningApplications.first { app in
            guard let id = app.bundleIdentifier else { return false }
            return wanted.contains(id) && !app.isTerminated
        }
    }

    static func isRunning(bundleIDs: [String]) -> Bool {
        runningApp(bundleIDs: bundleIDs) != nil
    }

    static func activate(bundleIDs: [String]) {
        guard let app = runningApp(bundleIDs: bundleIDs) else { return }
        app.activate()
    }

    static func icon(bundleIDs: [String]) -> NSImage? {
        if let app = runningApp(bundleIDs: bundleIDs), let icon = app.icon {
            icon.size = NSSize(width: 64, height: 64)
            return icon
        }
        for id in bundleIDs {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) {
                let icon = NSWorkspace.shared.icon(forFile: url.path)
                icon.size = NSSize(width: 64, height: 64)
                return icon
            }
        }
        return nil
    }

    static func newestModification(under roots: [URL], allow: (URL) -> Bool, limit: Int = 4000) -> Date? {
        var newest: Date?
        var seen = 0
        let keys: [URLResourceKey] = [.isRegularFileKey, .contentModificationDateKey, .isDirectoryKey]
        for root in roots {
            guard FileManager.default.fileExists(atPath: root.path) else { continue }
            guard let enumerator = FileManager.default.enumerator(
                at: root,
                includingPropertiesForKeys: keys,
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else { continue }
            for case let url as URL in enumerator {
                if url.lastPathComponent == "state.vscdb" || url.lastPathComponent.hasPrefix("state.vscdb") {
                    enumerator.skipDescendants()
                    continue
                }
                guard allow(url) else { continue }
                seen += 1
                if seen > limit { return newest }
                let values = try? url.resourceValues(forKeys: Set(keys))
                guard values?.isRegularFile == true, let date = values?.contentModificationDate else { continue }
                if newest == nil || date > newest! { newest = date }
            }
        }
        return newest
    }

    static func isRecent(_ date: Date?, window: TimeInterval = busyWindow) -> Bool {
        guard let date else { return false }
        return Date().timeIntervalSince(date) <= window
    }

    static func directoryExists(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) && isDir.boolValue
    }

    static func processList() -> String {
        run("/bin/ps", ["-axo", "comm="], timeout: cliTimeout).flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }

    static func processListContains(_ needles: [String]) -> Bool {
        let list = processList().lowercased()
        return needles.contains { list.contains($0.lowercased()) }
    }

    static func resolveExecutable(named name: String, extraPaths: [String]) -> String? {
        for path in extraPaths where FileManager.default.isExecutableFile(atPath: path) {
            return path
        }
        let pathEnv = ProcessInfo.processInfo.environment["PATH"] ?? "/usr/local/bin:/usr/bin:/bin"
        for dir in pathEnv.split(separator: ":") {
            let candidate = "\(dir)/\(name)"
            if FileManager.default.isExecutableFile(atPath: candidate) { return candidate }
        }
        return nil
    }

    static func run(_ executable: String, _ arguments: [String], timeout: TimeInterval) -> Data? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let out = Pipe()
        process.standardOutput = out
        process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return nil }
        let group = DispatchGroup()
        group.enter()
        DispatchQueue.global(qos: .utility).async {
            process.waitUntilExit()
            group.leave()
        }
        if group.wait(timeout: .now() + timeout) == .timedOut {
            process.terminate()
            _ = group.wait(timeout: .now() + 0.2)
            return nil
        }
        guard process.terminationStatus == 0 else { return nil }
        return out.fileHandleForReading.readDataToEndOfFile()
    }

    static func jsonObject(_ data: Data) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}
