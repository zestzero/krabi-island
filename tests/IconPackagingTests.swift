import Foundation

@main
enum IconPackagingTests {
    static var failures = 0

    static func main() {
        let root = CommandLine.arguments.dropFirst().first ?? FileManager.default.currentDirectoryPath
        testPlistNamesAppIcon(root: root)
        testIconFileExists(root: root)
        testReadmeLogoIsCroppedIllustration(root: root)
        testReadmeKeepsFullIllustration(root: root)
        if failures > 0 {
            fputs("\(failures) test(s) failed\n", stderr)
            exit(1)
        }
        print("All icon packaging tests passed")
    }

    static func expect(_ condition: Bool, _ message: String) {
        if !condition {
            failures += 1
            fputs("FAIL: \(message)\n", stderr)
        }
    }

    static func testPlistNamesAppIcon(root: String) {
        let plistPath = (root as NSString).appendingPathComponent("assets/Info.plist")
        guard let plist = NSDictionary(contentsOfFile: plistPath) else {
            expect(false, "Info.plist loads")
            return
        }
        expect(plist["CFBundleIconFile"] as? String == "AppIcon", "Info.plist CFBundleIconFile is AppIcon")
        expect(plist["LSUIElement"] as? Bool == true, "app stays a menu-bar accessory")
    }

    static func testIconFileExists(root: String) {
        let icnsPath = (root as NSString).appendingPathComponent("assets/AppIcon.icns")
        expect(FileManager.default.fileExists(atPath: icnsPath), "assets/AppIcon.icns exists")
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: icnsPath)), data.count > 8 else {
            expect(false, "AppIcon.icns is readable")
            return
        }
        let magic = String(data: data.prefix(4), encoding: .ascii)
        expect(magic == "icns", "AppIcon.icns starts with the icns magic")
    }

    static func testReadmeLogoIsCroppedIllustration(root: String) {
        let logoPath = (root as NSString).appendingPathComponent("docs/brand/logo.png")
        guard let png = pngHeader(path: logoPath) else {
            expect(false, "docs/brand/logo.png loads")
            return
        }
        expect(png.width == 1024 && png.height == 1024, "README logo is 1024 square")
        expect(png.hasAlpha, "README logo has an alpha channel")
    }

    static func testReadmeKeepsFullIllustration(root: String) {
        let path = (root as NSString).appendingPathComponent("docs/brand/illustration.png")
        guard let png = pngHeader(path: path) else {
            expect(false, "docs/brand/illustration.png loads")
            return
        }
        expect(png.width == 1024 && png.height == 1024, "README illustration is 1024 square")
        expect(!png.hasAlpha, "README illustration keeps the original opaque canvas")
    }

    static func pngHeader(path: String) -> (width: Int, height: Int, hasAlpha: Bool)? {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)), data.count >= 26 else {
            return nil
        }
        let signature: [UInt8] = [137, 80, 78, 71, 13, 10, 26, 10]
        guard Array(data.prefix(8)) == signature else { return nil }
        guard String(data: data.subdata(in: 12..<16), encoding: .ascii) == "IHDR" else { return nil }
        let width = Int(data[16]) << 24 | Int(data[17]) << 16 | Int(data[18]) << 8 | Int(data[19])
        let height = Int(data[20]) << 24 | Int(data[21]) << 16 | Int(data[22]) << 8 | Int(data[23])
        let colorType = data[25]
        return (width, height, colorType == 4 || colorType == 6)
    }
}
