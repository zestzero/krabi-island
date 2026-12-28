import AppKit
import ImageIO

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