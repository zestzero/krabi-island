// Motion and ink tokens shared by island components.

import AppKit
import SwiftUI

enum Motion {
    static let grow = Animation.spring(response: 0.36, dampingFraction: 0.8)
    static let shrink = Animation.spring(response: 0.3, dampingFraction: 0.94)
    static let morph = Animation.spring(response: 0.32, dampingFraction: 0.86)
    static let snappy = Animation.spring(response: 0.22, dampingFraction: 0.86)

    static var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    static func pick(_ animation: Animation) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.18) : animation
    }
}

enum Ink {
    static let primary = Color.white
    static let secondary = Color.white.opacity(0.68)
    static let tertiary = Color.white.opacity(0.5)
    static let quaternary = Color.white.opacity(0.3)
    static let fill = Color.white.opacity(0.08)
    static let fillHover = Color.white.opacity(0.13)
    static let fillPressed = Color.white.opacity(0.2)
    static let well = Color.white.opacity(0.07)
}

enum Space {
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 20
    static let cardTop: CGFloat = 10
}