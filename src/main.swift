// Phi Phi Island — notch overlay and Now Playing for macOS.
// Built with swiftc (see scripts/build.sh). No Xcode project.

import AppKit

let application = NSApplication.shared
let delegate = MainActor.assumeIsolated { AppDelegate() }
application.delegate = delegate
application.run()
