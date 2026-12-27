import Foundation

@main
enum IslandPresentationTests {
    static var failures = 0

    static func main() {
        testCompactChromeHidesShadowAndHairline()
        testPeekKeepsHairlineAndShadow()
        testExpandedChromeKeepsHairlineAndShadow()
        if failures > 0 {
            fputs("\(failures) test(s) failed\n", stderr)
            exit(1)
        }
        print("All island presentation tests passed")
    }

    static func expect(_ condition: Bool, _ message: String) {
        if !condition {
            failures += 1
            fputs("FAIL: \(message)\n", stderr)
        }
    }

    static func testCompactChromeHidesShadowAndHairline() {
        let chrome = IslandPresentation.chrome(for: .compact)
        expect(chrome.shadowOpacity == 0, "compact shadow is hidden")
        expect(chrome.shadowRadius == 8, "compact shadow radius stays 8")
        expect(chrome.shadowY == 3, "compact shadow offset stays 3")
        expect(chrome.hairlineOpacity == 0, "compact has no hairline")
    }

    static func testPeekKeepsHairlineAndShadow() {
        let chrome = IslandPresentation.chrome(for: .peek)
        expect(chrome.shadowOpacity == 0.42, "peek keeps the open shadow")
        expect(chrome.shadowRadius == 26, "peek shadow radius stays 26")
        expect(chrome.shadowY == 12, "peek shadow offset stays 12")
        expect(chrome.hairlineOpacity == 0.07, "peek keeps the faint hairline")
    }

    static func testExpandedChromeKeepsHairlineAndShadow() {
        let chrome = IslandPresentation.chrome(for: .expanded)
        expect(chrome.shadowOpacity == 0.42, "expanded uses the open shadow")
        expect(chrome.shadowRadius == 26, "expanded shadow radius stays 26")
        expect(chrome.shadowY == 12, "expanded shadow offset stays 12")
        expect(chrome.hairlineOpacity == 0.07, "expanded keeps the faint hairline")
    }
}
