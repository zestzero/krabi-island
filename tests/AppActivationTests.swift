import Foundation

@main
enum AppActivationTests {
    static var failures = 0

    static func main() {
        testLaunchUsesAccessoryPolicy()
        testOpenSettingsKeepsAccessoryPolicy()
        testClosedSettingsKeepsAccessoryPolicy()
        if failures > 0 {
            fputs("\(failures) test(s) failed\n", stderr)
            exit(1)
        }
        print("All app activation tests passed")
    }

    static func expect(_ condition: Bool, _ message: String) {
        if !condition {
            failures += 1
            fputs("FAIL: \(message)\n", stderr)
        }
    }

    static func testLaunchUsesAccessoryPolicy() {
        expect(AppActivation.policy(settingsVisible: false) == .accessory, "launch stays accessory")
    }

    static func testOpenSettingsKeepsAccessoryPolicy() {
        expect(AppActivation.policy(settingsVisible: true) == .accessory, "open Settings stays accessory")
    }

    static func testClosedSettingsKeepsAccessoryPolicy() {
        expect(AppActivation.policy(settingsVisible: false) == .accessory, "closed Settings stays accessory")
    }
}
