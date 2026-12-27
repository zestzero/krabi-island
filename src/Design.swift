// Phi Phi Island design: motion, ink, the notch shape, and the small controls
// the island shares. Independent reimplementation of recovered interaction
// rules: grow with a little bounce, shrink without overshoot, Reduce Motion
// becomes a short fade.

import AppKit
import ImageIO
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

/// Flush top, concave flares, squircle bottom corners. The body sits between
/// the flares so the island reads as part of the notch rather than a window.
struct IslandShape: Shape {
    var flare: CGFloat
    var radius: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(flare, radius) }
        set { flare = newValue.first; radius = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let f = max(0, min(flare, rect.width / 4))
        let bodyWidth = rect.width - f * 2
        let r = max(0, min(radius, bodyWidth / 2, (rect.height - f) / 1.05))
        let reach = min(r * 1.18, bodyWidth / 2, rect.height - f)
        let c = r * 0.34
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.minX + f, y: rect.minY + f),
                       control: CGPoint(x: rect.minX + f, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + f, y: rect.maxY - reach))
        p.addCurve(to: CGPoint(x: rect.minX + f + reach, y: rect.maxY),
                   control1: CGPoint(x: rect.minX + f, y: rect.maxY - c),
                   control2: CGPoint(x: rect.minX + f + c, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX - f - reach, y: rect.maxY))
        p.addCurve(to: CGPoint(x: rect.maxX - f, y: rect.maxY - reach),
                   control1: CGPoint(x: rect.maxX - f - c, y: rect.maxY),
                   control2: CGPoint(x: rect.maxX - f, y: rect.maxY - c))
        p.addLine(to: CGPoint(x: rect.maxX - f, y: rect.minY + f))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                       control: CGPoint(x: rect.maxX - f, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

struct IconButtonStyle: ButtonStyle {
    var size: CGFloat = 28
    func makeBody(configuration: Configuration) -> some View {
        IconButtonBody(configuration: configuration, size: size)
    }
}

private struct IconButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let size: CGFloat
    @State private var hover = false
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        configuration.label
            .foregroundStyle(Ink.primary)
            .frame(width: size, height: size)
            .background(Circle().fill(configuration.isPressed ? Ink.fillPressed : (hover ? Ink.fillHover : .clear)))
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .opacity(enabled ? 1 : 0.3)
            .animation(Motion.snappy, value: configuration.isPressed)
            .animation(.easeOut(duration: 0.14), value: hover)
            .onHover { hover = $0 && enabled }
    }
}

struct CapsuleSlider: View {
    var value: Double
    var tint: Color = .white
    var label: String
    var onChange: (Double) -> Void
    var onCommit: ((Double) -> Void)? = nil
    @State private var dragValue: Double?
    @State private var hover = false

    var body: some View {
        GeometryReader { geo in
            let shown = max(0, min(1, dragValue ?? value))
            let active = hover || dragValue != nil
            let height: CGFloat = active ? 7 : 4
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.18))
                Capsule().fill(tint).frame(width: max(height, geo.size.width * shown))
            }
            .frame(height: height)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { g in
                    let v = max(0, min(1, g.location.x / max(1, geo.size.width)))
                    dragValue = v
                    onChange(v)
                }
                .onEnded { g in
                    let v = max(0, min(1, g.location.x / max(1, geo.size.width)))
                    onCommit?(v)
                    dragValue = nil
                })
            .onHover { hover = $0 }
            .animation(Motion.snappy, value: active)
        }
        .frame(height: 14)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue("\(Int((dragValue ?? value) * 100)) percent")
    }
}

/// Core Animation bars so playback does not keep the main thread busy.
struct Waveform: NSViewRepresentable {
    var playing: Bool
    var color: Color
    var bars = 4

    func makeNSView(context: Context) -> WaveformLayerView { WaveformLayerView(bars: bars) }

    func updateNSView(_ view: WaveformLayerView, context: Context) {
        view.update(playing: playing && !context.environment.accessibilityReduceMotion, color: NSColor(color))
        view.setAccessibilityLabel(playing ? "Playing" : "Paused")
    }
}

final class WaveformLayerView: NSView {
    private var barLayers: [CALayer] = []
    private var animating = false
    private var color = NSColor.white

    init(bars: Int) {
        super.init(frame: .zero)
        wantsLayer = true
        for _ in 0..<bars {
            let bar = CALayer()
            bar.backgroundColor = color.cgColor
            bar.transform = CATransform3DMakeScale(1, 0.3, 1)
            layer?.addSublayer(bar)
            barLayers.append(bar)
        }
        setAccessibilityElement(true)
        setAccessibilityRole(.image)
    }

    required init?(coder: NSCoder) { fatalError() }

    override var isFlipped: Bool { true }

    override func layout() {
        super.layout()
        let n = CGFloat(barLayers.count)
        let w = max(2, min(3, bounds.width / (n * 2)))
        let gap = (bounds.width - w * n) / max(1, n - 1)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (i, bar) in barLayers.enumerated() {
            bar.bounds = CGRect(x: 0, y: 0, width: w, height: bounds.height)
            bar.position = CGPoint(x: CGFloat(i) * (w + gap) + w / 2, y: bounds.midY)
            bar.cornerRadius = w / 2
        }
        CATransaction.commit()
    }

    func update(playing: Bool, color newColor: NSColor) {
        if newColor != color {
            color = newColor
            CATransaction.begin()
            CATransaction.setAnimationDuration(0.4)
            barLayers.forEach { $0.backgroundColor = newColor.cgColor }
            CATransaction.commit()
        }
        guard playing != animating else { return }
        animating = playing
        let patterns: [[CGFloat]] = [
            [0.35, 1.0, 0.5, 0.85, 0.35],
            [0.6, 0.3, 0.95, 0.45, 0.6],
            [0.3, 0.75, 0.4, 1.0, 0.3],
            [0.8, 0.45, 0.7, 0.3, 0.8],
        ]
        for (i, bar) in barLayers.enumerated() {
            if playing {
                let a = CAKeyframeAnimation(keyPath: "transform.scale.y")
                a.values = patterns[i % patterns.count]
                a.keyTimes = [0, 0.25, 0.5, 0.75, 1]
                a.calculationMode = .cubic
                a.duration = 0.95 + Double(i) * 0.18
                a.repeatCount = .infinity
                a.beginTime = CACurrentMediaTime() - Double(i) * 0.21
                bar.add(a, forKey: "wave")
            } else {
                let current = (bar.presentation()?.value(forKeyPath: "transform.scale.y") as? CGFloat) ?? 0.3
                bar.removeAnimation(forKey: "wave")
                let settle = CABasicAnimation(keyPath: "transform.scale.y")
                settle.fromValue = current
                settle.toValue = 0.3
                settle.duration = 0.3
                settle.timingFunction = CAMediaTimingFunction(name: .easeOut)
                bar.transform = CATransform3DMakeScale(1, 0.3, 1)
                bar.add(settle, forKey: "settle")
            }
        }
    }
}

struct ArtworkView: View {
    var image: NSImage?
    var appIcon: NSImage?
    var size: CGFloat
    var radius: CGFloat = 12
    var badge = true
    var glow = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            art
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5))
                .background {
                    if glow, let image {
                        Image(nsImage: image).resizable().scaledToFill()
                            .frame(width: size, height: size)
                            .blur(radius: size * 0.32).opacity(0.55).offset(y: size * 0.08)
                    }
                }
            if badge, image != nil, let appIcon {
                Image(nsImage: appIcon).resizable().interpolation(.high)
                    .frame(width: size * 0.36, height: size * 0.36)
                    .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                    .offset(x: size * 0.1, y: size * 0.1)
            }
        }
    }

    @ViewBuilder private var art: some View {
        if let image {
            Image(nsImage: image).resizable().interpolation(.high).scaledToFill()
        } else {
            ZStack {
                LinearGradient(colors: [Color.white.opacity(0.16), Color.white.opacity(0.06)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                if let appIcon {
                    Image(nsImage: appIcon).resizable().frame(width: size * 0.55, height: size * 0.55)
                } else {
                    Image(systemName: "music.note")
                        .font(.system(size: size * 0.36, weight: .semibold))
                        .foregroundStyle(Ink.tertiary)
                }
            }
        }
    }
}

extension NSImage {
    static func shrunk(_ data: Data, to pixels: Int = 640) -> NSImage? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: pixels,
            kCGImageSourceCreateThumbnailWithTransform: true,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else { return nil }
        return NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
    }

    func islandAccent() -> NSColor? {
        guard let tiff = tiffRepresentation, let rep = NSBitmapImageRep(data: tiff) else { return nil }
        var r = 0.0, g = 0.0, b = 0.0, n = 0.0
        let stepX = max(1, rep.pixelsWide / 12)
        let stepY = max(1, rep.pixelsHigh / 12)
        for x in stride(from: 0, to: rep.pixelsWide, by: stepX) {
            for y in stride(from: 0, to: rep.pixelsHigh, by: stepY) {
                guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                r += c.redComponent; g += c.greenComponent; b += c.blueComponent; n += 1
            }
        }
        guard n > 0 else { return nil }
        return NSColor(srgbRed: r / n, green: g / n, blue: b / n, alpha: 1)
    }

    func looksLike(_ other: NSImage) -> Bool {
        guard let a = tiffRepresentation, let b = other.tiffRepresentation else { return false }
        return a.hashValue == b.hashValue || abs(size.width - other.size.width) < 1 && a.count < 80_000 && b.count < 80_000
    }
}
