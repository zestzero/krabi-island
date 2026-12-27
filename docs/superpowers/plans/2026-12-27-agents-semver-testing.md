# AGENTS.md, Semver Commits, and Validation Tests Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add always-on `AGENTS.md` instructions, Conventional Commit messages that map to semver, a Swift commit validator with a git hook, and unit plus visual tests for validation.

**Architecture:** Keep the existing `swiftc` app build in `scripts/build.sh`. Add a Swift package used only for the commit linter, app unit tests, offscreen snapshots, and live golden diffs. Conventional Commits map `feat` to MINOR, `fix` to PATCH, and breaking changes to MAJOR. `assets/Info.plist` stays at `0.1.0` until `scripts/release.sh` runs.

**Tech Stack:** Swift 5, Swift Package Manager, XCTest, AppKit/SwiftUI, zsh hooks and scripts, macOS 14+.

## Global Constraints

- macOS 14 or later; keep the current `./scripts/build.sh` app build and do not convert the app into an Xcode project.
- Current app version is `CFBundleShortVersionString` `0.1.0` and `CFBundleVersion` `1` in `assets/Info.plist`.
- Commit subject format: `type(optional-scope)!: subject` with a required `: ` after the type. Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- Scope, when present, matches `[a-z0-9-]+`. Subject is non-empty and the header line is at most 72 characters.
- `feat` bumps MINOR, `fix` bumps PATCH, `!` or a `BREAKING CHANGE:` footer bumps MAJOR. `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, and `revert` do not bump unless breaking.
- Version bumps apply only in the explicit release step. Do not edit `assets/Info.plist` on ordinary commits.
- Status plugins must not read prompts, replies, tokens, Keychain items, or conversation stores.
- Do not vendor Veylit sources. Keep reverse-engineering artifacts under `work/`.
- Visual goldens freeze playback with `playing=0` so the waveform is static.
- Live visual tests run only on a local Mac with a GUI session. Headless runs skip them with exit code 0 after printing `skip: live visual tests require a GUI session`.
- Create a git commit only when the user asked for commits or explicitly approved plan execution that includes the commit steps. When committing, use Conventional Commits and a HEREDOC message.
- Do not update git config. Install hooks by copying into `.git/hooks`.

## File Structure

- Create: `AGENTS.md` — always-on agent instructions for commits, tests, and release.
- Create: `Package.swift` — SPM package for CommitLint, KrabiCore, VisualDiff, and test targets.
- Create: `Sources/CommitLint/CommitMessage.swift` — parsed commit value types and errors.
- Create: `Sources/CommitLint/CommitLint.swift` — parse, validate, and bump mapping.
- Create: `Sources/CommitLint/SemVer.swift` — parse `0.1.0`, apply a bump, compute the next version from commits.
- Create: `Sources/commit-lint/main.swift` — CLI that validates a message file or stdin and prints the bump.
- Create: `Sources/VisualDiff/VisualDiff.swift` — PNG pixel compare with a fixed threshold.
- Create: `Sources/visual-diff/main.swift` — CLI wrapper around VisualDiff.
- Create: `Tests/CommitLintTests/CommitLintTests.swift` — parser, validator, and bump tests.
- Create: `Tests/CommitLintTests/SemVerTests.swift` — version parse and release bump tests.
- Create: `Tests/KrabiCoreTests/IslandModelTests.swift` — geometry, compact kind, display mode, target size.
- Create: `Tests/KrabiCoreTests/MediaModelTests.swift` — elapsed time and display strings.
- Create: `Tests/KrabiCoreTests/PluginStatusTests.swift` — phase labels, activity, featured plugin.
- Create: `Tests/KrabiCoreTests/ActivityProbeTests.swift` — newest modification and recency window.
- Create: `Tests/KrabiCoreTests/Fixtures.swift` — reset shared island, media, and plugin state.
- Create: `Tests/VisualSnapshotTests/OffscreenSnapshotTests.swift` — ImageRenderer snapshots of compact, peek, and expanded.
- Create: `Tests/Visual/goldens/.gitkeep` — placeholder until goldens are recorded.
- Create: `.githooks/commit-msg` — reject invalid commit messages.
- Create: `scripts/install-hooks.sh` — copy `.githooks/commit-msg` to `.git/hooks/commit-msg`.
- Create: `scripts/check.sh` — unit tests, offscreen visual tests, live visual tests.
- Create: `scripts/test-visual-live.sh` — launch the app, drive `krabi://` debug URLs, diff live goldens.
- Create: `scripts/release.sh` — compute next semver from commits since the last `v*` tag and update Info.plist.
- Modify: `.gitignore` — ignore `.build/` and `.swiftpm/`.
- Modify: `README.md` — add test and commit-check commands under Build.
- Modify: `src/Island.swift` — keep `snapshot(to:)`; no behavior change unless live tests need a short settle delay, which stays in the script.

---

### Task 1: CommitLint parser

**Files:**
- Create: `Package.swift`
- Create: `Sources/CommitLint/CommitMessage.swift`
- Create: `Sources/CommitLint/CommitLint.swift`
- Test: `Tests/CommitLintTests/CommitLintTests.swift`

**Interfaces:**
- Consumes: none
- Produces:
  - `public struct ParsedCommit: Equatable` with `type: String`, `scope: String?`, `breaking: Bool`, `subject: String`, `body: String`, `footer: String`
  - `public enum CommitLintError: Error, Equatable` with `empty`, `invalidHeader`, `unknownType(String)`, `invalidScope(String)`, `emptySubject`, `headerTooLong(Int)`
  - `public enum CommitLint { public static let allowedTypes: [String]; public static func parse(_ raw: String) -> Result<ParsedCommit, CommitLintError> }`

- [ ] **Step 1: Write the failing parser tests**

Create `Package.swift`:

```swift
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KrabiIsland",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "CommitLint", targets: ["CommitLint"]),
    ],
    targets: [
        .target(name: "CommitLint"),
        .testTarget(name: "CommitLintTests", dependencies: ["CommitLint"]),
    ]
)
```

Create `Tests/CommitLintTests/CommitLintTests.swift`:

```swift
import XCTest
@testable import CommitLint

final class CommitLintTests: XCTestCase {
    func testParseFeatWithoutScope() throws {
        let parsed = try CommitLint.parse("feat: add track peek").get()
        XCTAssertEqual(parsed.type, "feat")
        XCTAssertNil(parsed.scope)
        XCTAssertFalse(parsed.breaking)
        XCTAssertEqual(parsed.subject, "add track peek")
        XCTAssertEqual(parsed.body, "")
    }

    func testParseFeatWithScopeAndBreakingBang() throws {
        let parsed = try CommitLint.parse("feat(now-playing)!: drop compact wings").get()
        XCTAssertEqual(parsed.type, "feat")
        XCTAssertEqual(parsed.scope, "now-playing")
        XCTAssertTrue(parsed.breaking)
        XCTAssertEqual(parsed.subject, "drop compact wings")
    }

    func testParseBodyAndBreakingFooter() throws {
        let raw = """
        fix: restore peek timer

        Keep the three second fold-back.

        BREAKING CHANGE: peek now requires a title
        """
        let parsed = try CommitLint.parse(raw).get()
        XCTAssertEqual(parsed.type, "fix")
        XCTAssertEqual(parsed.subject, "restore peek timer")
        XCTAssertTrue(parsed.body.contains("Keep the three second fold-back."))
        XCTAssertTrue(parsed.breaking)
        XCTAssertTrue(parsed.footer.contains("BREAKING CHANGE: peek now requires a title"))
    }

    func testRejectEmptyMessage() {
        XCTAssertEqual(CommitLint.parse("   \n"), .failure(.empty))
    }

    func testRejectSentenceStyleHeader() {
        XCTAssertEqual(
            CommitLint.parse("Add a plugin host for AI tool status."),
            .failure(.invalidHeader)
        )
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `swift test --filter CommitLintTests`
Expected: FAIL because `CommitLint` and `ParsedCommit` are undefined.

- [ ] **Step 3: Write the parser implementation**

Create `Sources/CommitLint/CommitMessage.swift`:

```swift
import Foundation

public struct ParsedCommit: Equatable {
    public var type: String
    public var scope: String?
    public var breaking: Bool
    public var subject: String
    public var body: String
    public var footer: String

    public init(
        type: String,
        scope: String?,
        breaking: Bool,
        subject: String,
        body: String,
        footer: String
    ) {
        self.type = type
        self.scope = scope
        self.breaking = breaking
        self.subject = subject
        self.body = body
        self.footer = footer
    }
}

public enum CommitLintError: Error, Equatable {
    case empty
    case invalidHeader
    case unknownType(String)
    case invalidScope(String)
    case emptySubject
    case headerTooLong(Int)
}
```

Create `Sources/CommitLint/CommitLint.swift`:

```swift
import Foundation

public enum CommitLint {
    public static let allowedTypes = [
        "feat", "fix", "docs", "style", "refactor", "perf", "test", "build", "ci", "chore", "revert",
    ]

    private static let headerPattern = try! NSRegularExpression(
        pattern: #"^([a-z]+)(?:\(([a-z0-9-]+)\))?(!)?: (.+)$"#
    )
    private static let scopePattern = try! NSRegularExpression(pattern: #"^[a-z0-9-]+$"#)

    public static func parse(_ raw: String) -> Result<ParsedCommit, CommitLintError> {
        let normalized = raw.replacingOccurrences(of: "\r\n", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return .failure(.empty) }

        let lines = normalized.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        let header = lines[0]
        if header.hasPrefix("Merge ") { 
            return .success(ParsedCommit(
                type: "chore",
                scope: nil,
                breaking: false,
                subject: header,
                body: lines.dropFirst().joined(separator: "\n"),
                footer: ""
            ))
        }

        let headerRange = NSRange(header.startIndex..<header.endIndex, in: header)
        guard let match = headerPattern.firstMatch(in: header, range: headerRange) else {
            return .failure(.invalidHeader)
        }

        let type = substring(header, match.range(at: 1))
        let scope = match.range(at: 2).location == NSNotFound ? nil : substring(header, match.range(at: 2))
        let bang = match.range(at: 3).location != NSNotFound
        let subject = substring(header, match.range(at: 4)).trimmingCharacters(in: .whitespaces)

        let remainder = Array(lines.dropFirst())
        let bodyAndFooter = remainder.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        let footer = breakingFooter(in: bodyAndFooter)
        return .success(ParsedCommit(
            type: type,
            scope: scope,
            breaking: bang || footer != nil,
            subject: subject,
            body: bodyAndFooter,
            footer: footer ?? ""
        ))
    }

    public static func validate(_ raw: String) -> [CommitLintError] {
        switch parse(raw) {
        case .failure(let error):
            return [error]
        case .success(let parsed):
            var errors: [CommitLintError] = []
            if parsed.subject.hasPrefix("Merge ") { return [] }
            if !allowedTypes.contains(parsed.type) { errors.append(.unknownType(parsed.type)) }
            if let scope = parsed.scope {
                let range = NSRange(scope.startIndex..<scope.endIndex, in: scope)
                if scopePattern.firstMatch(in: scope, range: range) == nil {
                    errors.append(.invalidScope(scope))
                }
            }
            if parsed.subject.isEmpty { errors.append(.emptySubject) }
            let header = raw.replacingOccurrences(of: "\r\n", with: "\n")
                .split(separator: "\n", omittingEmptySubsequences: false)
                .first
                .map(String.init) ?? ""
            if header.count > 72 { errors.append(.headerTooLong(header.count)) }
            return errors
        }
    }

    private static func breakingFooter(in text: String) -> String? {
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.hasPrefix("BREAKING CHANGE:") || line.hasPrefix("BREAKING-CHANGE:") {
                return String(line)
            }
        }
        return nil
    }

    private static func substring(_ text: String, _ range: NSRange) -> String {
        String(text[Range(range, in: text)!])
    }
}
```

Parser tests only call `parse`. `validate` is implemented here so Task 2 can test it without rewriting the file.

- [ ] **Step 4: Run parser tests to verify they pass**

Run: `swift test --filter CommitLintTests`
Expected: PASS for the five parser tests. If `validate` is unused, that is fine.

- [ ] **Step 5: Commit**

```bash
git add Package.swift Sources/CommitLint Tests/CommitLintTests
git commit -m "$(cat <<'EOF'
feat: parse conventional commit messages

EOF
)"
```

---

### Task 2: CommitLint validation rules

**Files:**
- Modify: `Sources/CommitLint/CommitLint.swift`
- Modify: `Tests/CommitLintTests/CommitLintTests.swift`

**Interfaces:**
- Consumes: `CommitLint.parse(_:)`, `ParsedCommit`, `CommitLintError`
- Produces: `public static func validate(_ raw: String) -> [CommitLintError]` returning `[]` when the message is allowed

- [ ] **Step 1: Write the failing validation tests**

Append to `Tests/CommitLintTests/CommitLintTests.swift`:

```swift
    func testValidateAcceptsDocsCommit() {
        XCTAssertEqual(CommitLint.validate("docs: add agents instructions"), [])
    }

    func testValidateRejectsUnknownType() {
        XCTAssertEqual(CommitLint.validate("feature: add track peek"), [.unknownType("feature")])
    }

    func testValidateRejectsEmptySubject() {
        XCTAssertEqual(CommitLint.validate("fix: "), [.emptySubject])
    }

    func testValidateRejectsLongHeader() {
        let header = "feat: " + String(repeating: "a", count: 70)
        XCTAssertEqual(CommitLint.validate(header), [.headerTooLong(header.count)])
    }

    func testValidateAcceptsMergeCommit() {
        XCTAssertEqual(CommitLint.validate("Merge branch 'main' into feature"), [])
    }
```

`testValidateRejectsEmptySubject` uses `"fix: "` which the header regex `(.+)$` still captures as a subject of empty or spaces after trim. If parse fails with `.invalidHeader` because the regex requires `.+`, change the test to expect the actual parse/validate contract and keep empty subjects rejected. The implementation in Task 1 trims the subject, so `"fix: "` parses and `validate` returns `[.emptySubject]`. `"fix:"` fails the regex and returns `[.invalidHeader]`.

- [ ] **Step 2: Run tests to verify the new cases fail or pass**

Run: `swift test --filter CommitLintTests`
Expected: If Task 1 already implemented `validate`, these tests PASS. If any fail, fix `validate` until they pass. The empty-subject case must fail closed.

- [ ] **Step 3: Tighten validate if a new test fails**

If `"fix: "` is accepted, update `validate` so a trimmed empty subject returns `.emptySubject`. Do not allow unknown types.

- [ ] **Step 4: Re-run validation tests**

Run: `swift test --filter CommitLintTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Sources/CommitLint/CommitLint.swift Tests/CommitLintTests/CommitLintTests.swift
git commit -m "$(cat <<'EOF'
test: cover conventional commit validation rules

EOF
)"
```

---

### Task 3: Semver bump mapping

**Files:**
- Create: `Sources/CommitLint/SemVer.swift`
- Create: `Tests/CommitLintTests/SemVerTests.swift`
- Modify: `Sources/CommitLint/CommitLint.swift`

**Interfaces:**
- Consumes: `ParsedCommit`, `CommitLint.parse(_:)`
- Produces:
  - `public enum VersionBump: String, Equatable { case none, patch, minor, major }`
  - `public struct SemVer: Equatable { public var major: Int; public var minor: Int; public var patch: Int; public static func parse(_ raw: String) -> SemVer?; public func applying(_ bump: VersionBump) -> SemVer; public var description: String }`
  - `public static func bump(for parsed: ParsedCommit) -> VersionBump`
  - `public static func nextVersion(current: SemVer, messages: [String]) -> SemVer`

- [ ] **Step 1: Write the failing semver tests**

Create `Tests/CommitLintTests/SemVerTests.swift`:

```swift
import XCTest
@testable import CommitLint

final class SemVerTests: XCTestCase {
    func testFeatBumpsMinorAndResetsPatch() throws {
        let parsed = try CommitLint.parse("feat: add plugin host").get()
        XCTAssertEqual(CommitLint.bump(for: parsed), .minor)
        XCTAssertEqual(SemVer.parse("0.1.0")?.applying(.minor), SemVer(major: 0, minor: 2, patch: 0))
    }

    func testFixBumpsPatch() throws {
        let parsed = try CommitLint.parse("fix: restore peek timer").get()
        XCTAssertEqual(CommitLint.bump(for: parsed), .patch)
        XCTAssertEqual(SemVer.parse("0.1.0")?.applying(.patch), SemVer(major: 0, minor: 1, patch: 1))
    }

    func testBreakingFixBumpsMajor() throws {
        let parsed = try CommitLint.parse("fix!: drop compact idle state").get()
        XCTAssertEqual(CommitLint.bump(for: parsed), .major)
        XCTAssertEqual(SemVer.parse("0.1.3")?.applying(.major), SemVer(major: 1, minor: 0, patch: 0))
    }

    func testDocsDoesNotBump() throws {
        let parsed = try CommitLint.parse("docs: add agents instructions").get()
        XCTAssertEqual(CommitLint.bump(for: parsed), VersionBump.none)
    }

    func testNextVersionUsesHighestBump() {
        let next = CommitLint.nextVersion(
            current: SemVer(major: 0, minor: 1, patch: 0),
            messages: [
                "docs: add screenshots",
                "fix: restore peek timer",
                "feat: add plugin host",
            ]
        )
        XCTAssertEqual(next, SemVer(major: 0, minor: 2, patch: 0))
    }

    func testNextVersionHonorsBreakingChange() {
        let next = CommitLint.nextVersion(
            current: SemVer(major: 0, minor: 2, patch: 4),
            messages: [
                "feat: add plugin host",
                "fix!: drop compact idle state",
            ]
        )
        XCTAssertEqual(next, SemVer(major: 1, minor: 0, patch: 0))
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `swift test --filter SemVerTests`
Expected: FAIL because `SemVer` and `CommitLint.bump` are undefined.

- [ ] **Step 3: Write semver and bump implementation**

Create `Sources/CommitLint/SemVer.swift`:

```swift
import Foundation

public enum VersionBump: String, Equatable {
    case none
    case patch
    case minor
    case major
}

public struct SemVer: Equatable, CustomStringConvertible {
    public var major: Int
    public var minor: Int
    public var patch: Int

    public init(major: Int, minor: Int, patch: Int) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    public var description: String { "\(major).\(minor).\(patch)" }

    public static func parse(_ raw: String) -> SemVer? {
        let parts = raw.split(separator: ".")
        guard parts.count == 3,
              let major = Int(parts[0]),
              let minor = Int(parts[1]),
              let patch = Int(parts[2]),
              major >= 0, minor >= 0, patch >= 0
        else { return nil }
        return SemVer(major: major, minor: minor, patch: patch)
    }

    public func applying(_ bump: VersionBump) -> SemVer {
        switch bump {
        case .none:
            return self
        case .patch:
            return SemVer(major: major, minor: minor, patch: patch + 1)
        case .minor:
            return SemVer(major: major, minor: minor + 1, patch: 0)
        case .major:
            return SemVer(major: major + 1, minor: 0, patch: 0)
        }
    }
}
```

Append to `CommitLint`:

```swift
    public static func bump(for parsed: ParsedCommit) -> VersionBump {
        if parsed.breaking { return .major }
        switch parsed.type {
        case "feat": return .minor
        case "fix": return .patch
        default: return .none
        }
    }

    public static func nextVersion(current: SemVer, messages: [String]) -> SemVer {
        var highest = VersionBump.none
        for message in messages {
            guard case .success(let parsed) = parse(message) else { continue }
            highest = higher(highest, bump(for: parsed))
        }
        return current.applying(highest)
    }

    private static func higher(_ lhs: VersionBump, _ rhs: VersionBump) -> VersionBump {
        let rank: [VersionBump: Int] = [.none: 0, .patch: 1, .minor: 2, .major: 3]
        return (rank[lhs] ?? 0) >= (rank[rhs] ?? 0) ? lhs : rhs
    }
```

- [ ] **Step 4: Run semver tests to verify they pass**

Run: `swift test --filter SemVerTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Sources/CommitLint/SemVer.swift Sources/CommitLint/CommitLint.swift Tests/CommitLintTests/SemVerTests.swift
git commit -m "$(cat <<'EOF'
feat: map conventional commits to semver bumps

EOF
)"
```

---

### Task 4: commit-lint CLI and git hook

**Files:**
- Modify: `Package.swift`
- Create: `Sources/commit-lint/main.swift`
- Create: `.githooks/commit-msg`
- Create: `scripts/install-hooks.sh`

**Interfaces:**
- Consumes: `CommitLint.validate(_:)`, `CommitLint.parse(_:)`, `CommitLint.bump(for:)`
- Produces: executable `commit-lint` with exit 0 on success and exit 1 on validation failure; hook installed at `.git/hooks/commit-msg`

- [ ] **Step 1: Write the failing CLI tests**

Add to `Package.swift` products and targets:

```swift
        .executable(name: "commit-lint", targets: ["commit-lint"]),
```

```swift
        .executableTarget(name: "commit-lint", dependencies: ["CommitLint"]),
```

Create `Tests/CommitLintTests/CommitLintCLITests.swift`:

```swift
import XCTest

final class CommitLintCLITests: XCTestCase {
    func testCLIRejectsSentenceStyleMessage() throws {
        let binary = try builtCLI()
        let message = FileManager.default.temporaryDirectory.appendingPathComponent("bad-commit-msg.txt")
        try "Add a plugin host for AI tool status.\n".write(to: message, atomically: true, encoding: .utf8)
        let process = Process()
        process.executableURL = binary
        process.arguments = [message.path]
        let err = Pipe()
        process.standardError = err
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 1)
        let text = String(data: err.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        XCTAssertTrue(text.contains("invalidHeader") || text.contains("Commit message must use Conventional Commits"))
    }

    func testCLIAcceptsFeatMessage() throws {
        let binary = try builtCLI()
        let message = FileManager.default.temporaryDirectory.appendingPathComponent("good-commit-msg.txt")
        try "feat: add track peek\n".write(to: message, atomically: true, encoding: .utf8)
        let process = Process()
        process.executableURL = binary
        process.arguments = [message.path]
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
    }

    private func builtCLI() throws -> URL {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let process = Process()
        process.currentDirectoryURL = root
        process.executableURL = URL(fileURLWithPath: "/usr/bin/swift")
        process.arguments = ["build", "--product", "commit-lint"]
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
        return root.appendingPathComponent(".build/debug/commit-lint")
    }
}
```

- [ ] **Step 2: Run the CLI tests to verify they fail**

Run: `swift test --filter CommitLintCLITests`
Expected: FAIL because `commit-lint` does not exist.

- [ ] **Step 3: Write the CLI, hook, and installer**

Create `Sources/commit-lint/main.swift`:

```swift
import CommitLint
import Foundation

let args = Array(CommandLine.arguments.dropFirst())
let raw: String
if let path = args.first {
    raw = try String(contentsOfFile: path, encoding: .utf8)
} else {
    raw = String(data: FileHandle.standardInput.readDataToEndOfFile(), encoding: .utf8) ?? ""
}

let errors = CommitLint.validate(raw)
if errors.isEmpty {
    if case .success(let parsed) = CommitLint.parse(raw) {
        print("ok bump=\(CommitLint.bump(for: parsed).rawValue)")
    } else {
        print("ok bump=none")
    }
    exit(0)
}

fputs("Commit message must use Conventional Commits.\n", stderr)
fputs("Example: feat: add track peek\n", stderr)
fputs("Example: fix(now-playing): restore peek timer\n", stderr)
for error in errors {
    fputs("error: \(error)\n", stderr)
}
exit(1)
```

Create `.githooks/commit-msg`:

```zsh
#!/bin/zsh
set -euo pipefail
ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"
swift build --product commit-lint >/dev/null
exec "$ROOT/.build/debug/commit-lint" "$1"
```

Create `scripts/install-hooks.sh`:

```zsh
#!/bin/zsh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/.git/hooks"
cp "$ROOT/.githooks/commit-msg" "$ROOT/.git/hooks/commit-msg"
chmod +x "$ROOT/.git/hooks/commit-msg" "$ROOT/.githooks/commit-msg"
echo "Installed commit-msg hook"
```

- [ ] **Step 4: Build, install, and re-run CLI tests**

Run:

```bash
chmod +x scripts/install-hooks.sh .githooks/commit-msg
./scripts/install-hooks.sh
swift test --filter CommitLintCLITests
```

Expected: `Installed commit-msg hook` and CLI tests PASS.

- [ ] **Step 5: Commit**

```bash
git add Package.swift Sources/commit-lint Tests/CommitLintTests/CommitLintCLITests.swift .githooks/commit-msg scripts/install-hooks.sh
git commit -m "$(cat <<'EOF'
feat: reject invalid commit messages with a hook

EOF
)"
```

---

### Task 5: AGENTS.md and check entry points

**Files:**
- Create: `AGENTS.md`
- Modify: `.gitignore`
- Modify: `README.md`

**Interfaces:**
- Consumes: Conventional Commit rules from Tasks 1-4
- Produces: always-on repo instructions that later tasks must keep true

- [ ] **Step 1: Write AGENTS.md**

Create `AGENTS.md`:

```markdown
# Krabi Island agent instructions

Krabi Island is a macOS 14+ menu-bar accessory built with `swiftc`. There is no Xcode project.

## Build

```bash
./scripts/build.sh
open "build/Krabi Island.app"
```

## Commit messages

Use Conventional Commits. The `commit-msg` hook runs `commit-lint` and rejects any other format.

```
type(optional-scope)!: subject
```

Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

Semver mapping:

- `feat` bumps MINOR
- `fix` bumps PATCH
- `!` or a `BREAKING CHANGE:` footer bumps MAJOR
- other types do not bump unless breaking

Examples:

- `feat: add track peek`
- `fix(now-playing): restore peek timer`
- `docs: add agents instructions`
- `feat!: drop compact idle state`

Keep the header at most 72 characters. Install the hook with `./scripts/install-hooks.sh`.

Do not bump `assets/Info.plist` on ordinary commits. Release with `./scripts/release.sh`.

## Validation

Every behavior change needs automated validation before it is done:

1. Unit tests for the logic that changed
2. Visual tests for island UI changes

```bash
./scripts/install-hooks.sh
./scripts/check.sh
```

`./scripts/check.sh` runs:

- `swift test` for CommitLint, island state, Now Playing, plugin status, and ActivityProbe
- offscreen compact, peek, and expanded snapshots against `Tests/Visual/goldens/`
- live overlay goldens on a local Mac GUI session

Update goldens only when the UI change is intentional:

```bash
KRABI_UPDATE_GOLDENS=1 ./scripts/check.sh
```

Live visual tests freeze playback with `playing=0`. Do not treat `work/` captures as goldens.

## Product constraints

- v1 plugins are built-in Swift modules compiled into the app.
- Status plugins must not read prompts, replies, tokens, Keychain items, or conversation stores.
- Do not vendor Veylit sources. Keep reverse-engineering artifacts under `work/`.
```

- [ ] **Step 2: Ignore SwiftPM build output**

Append to `.gitignore`:

```
.build/
.swiftpm/
Tests/Visual/actual/
```

- [ ] **Step 3: Document the commands in README.md**

In `README.md`, after the Build code block, add:

```markdown
## Test

```bash
./scripts/install-hooks.sh
./scripts/check.sh
```

Commit messages use Conventional Commits, for example `feat: add track peek`. See [`AGENTS.md`](AGENTS.md).
```

- [ ] **Step 4: Confirm the files exist**

Run: `test -f AGENTS.md && grep -n "Conventional Commits" AGENTS.md README.md`
Expected: both files mention Conventional Commits.

- [ ] **Step 5: Commit**

```bash
git add AGENTS.md .gitignore README.md
git commit -m "$(cat <<'EOF'
docs: add agents instructions for commits and tests

EOF
)"
```

---

### Task 6: KrabiCore unit tests for island state

**Files:**
- Modify: `Package.swift`
- Create: `Tests/KrabiCoreTests/Fixtures.swift`
- Create: `Tests/KrabiCoreTests/IslandModelTests.swift`

**Interfaces:**
- Consumes: `IslandGeometry`, `IslandModel`, `MediaModel`, `PluginStatusModel`, `PluginSnapshot`, `PluginPhase`
- Produces: `KrabiCore` library target compiled from `src/` excluding `main.swift`; `@MainActor` fixture helper `resetSharedModels()`

- [ ] **Step 1: Add the KrabiCore target and failing island tests**

Add to `Package.swift` products:

```swift
        .library(name: "KrabiCore", targets: ["KrabiCore"]),
```

Add targets:

```swift
        .target(
            name: "KrabiCore",
            path: "src",
            exclude: ["main.swift"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("Carbon"),
                .linkedFramework("ImageIO"),
            ]
        ),
        .testTarget(name: "KrabiCoreTests", dependencies: ["KrabiCore"]),
```

Create `Tests/KrabiCoreTests/Fixtures.swift`:

```swift
import AppKit
@testable import KrabiCore

@MainActor
func resetSharedModels() {
    let island = IslandModel.shared
    island.mode = .compact
    island.pinned = false
    island.hovering = false
    island.geometry = IslandGeometry(hasNotch: true, notchWidth: 180, barHeight: 32)
    island.clearPeek()

    let media = MediaModel.shared
    media.active = false
    media.playing = false
    media.title = ""
    media.artist = ""
    media.album = ""
    media.bundleID = ""
    media.appName = "Media"
    media.appIcon = nil
    media.artwork = nil
    media.artworkIsIcon = false
    media.duration = 0
    media.elapsedBase = 0
    media.stamp = Date()
    media.rate = 0
    media.canSkip = true
    media.error = nil
    media.trackKey = ""

    PluginStatusModel.shared.snapshots = []
    PluginStatusModel.shared.holdDemo = false
}
```

Create `Tests/KrabiCoreTests/IslandModelTests.swift`:

```swift
import XCTest
@testable import KrabiCore

@MainActor
final class IslandModelTests: XCTestCase {
    override func setUp() {
        super.setUp()
        resetSharedModels()
    }

    func testVirtualNotchWidthWhenHardwareNotchIsMissing() {
        let geometry = IslandGeometry(hasNotch: false, notchWidth: 0, barHeight: 24)
        XCTAssertEqual(geometry.baseWidth, 180)
    }

    func testIdleCompactHasNoWings() {
        let size = IslandModel.shared.targetSize
        XCTAssertEqual(IslandModel.shared.compactKind, .idle)
        XCTAssertEqual(size.width, 180 + 7 * 2)
        XCTAssertEqual(size.height, 32)
    }

    func testPlayingMediaGrowsWings() {
        MediaModel.shared.active = true
        MediaModel.shared.playing = true
        XCTAssertEqual(IslandModel.shared.compactKind, .media)
        XCTAssertEqual(IslandModel.shared.targetSize.width, 180 + 36 * 2 + 7 * 2)
    }

    func testBusyPluginWinsOnlyWhenMediaIsIdle() {
        PluginStatusModel.shared.snapshots = [
            PluginSnapshot(
                id: "chatgpt",
                displayName: "ChatGPT",
                enabled: true,
                phase: .busy,
                symbolName: "bubble.left.and.bubble.right",
                bundleIDs: [],
                updatedAt: Date()
            ),
        ]
        XCTAssertEqual(IslandModel.shared.compactKind, .ai)

        MediaModel.shared.active = true
        MediaModel.shared.playing = true
        XCTAssertEqual(IslandModel.shared.compactKind, .media)
    }

    func testExpandedBeatsPeek() {
        IslandModel.shared.peek = .track
        IslandModel.shared.mode = .expanded
        XCTAssertEqual(IslandModel.shared.displayMode, .expanded)
    }

    func testPeekSkippedWhileExpanded() {
        IslandModel.shared.mode = .expanded
        IslandModel.shared.showPeek(.track, seconds: 3)
        XCTAssertNil(IslandModel.shared.peek)
        XCTAssertEqual(IslandModel.shared.displayMode, .expanded)
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `swift test --filter IslandModelTests`
Expected: FAIL until `KrabiCore` compiles. If the library fails to compile because `AppDelegate` or Carbon symbols are missing, keep the linker settings above and fix compile errors without changing island behavior.

- [ ] **Step 3: Make KrabiCore compile with no production behavior change**

Do not rewrite island logic. If SPM cannot compile `src/plugins/*.swift` from `path: "src"`, set:

```swift
            path: "src",
            exclude: ["main.swift"]
```

and leave sources where they are. `scripts/build.sh` continues to compile `src/**/*.swift` with `swiftc`.

- [ ] **Step 4: Run island tests to verify they pass**

Run: `swift test --filter IslandModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Package.swift Tests/KrabiCoreTests
git commit -m "$(cat <<'EOF'
test: cover island compact, peek, and expanded state

EOF
)"
```

---

### Task 7: Now Playing unit tests

**Files:**
- Create: `Tests/KrabiCoreTests/MediaModelTests.swift`

**Interfaces:**
- Consumes: `MediaModel.elapsed(at:)`, `displayTitle`, `displayArtist`, `resetSharedModels()`
- Produces: none beyond the tests

- [ ] **Step 1: Write the failing Now Playing tests**

Create `Tests/KrabiCoreTests/MediaModelTests.swift`:

```swift
import XCTest
@testable import KrabiCore

@MainActor
final class MediaModelTests: XCTestCase {
    override func setUp() {
        super.setUp()
        resetSharedModels()
    }

    func testDisplayFallbacks() {
        XCTAssertEqual(MediaModel.shared.displayTitle, "Now Playing")
        XCTAssertEqual(MediaModel.shared.displayArtist, "Media")
        MediaModel.shared.title = "Railay"
        MediaModel.shared.artist = "Krabi"
        XCTAssertEqual(MediaModel.shared.displayTitle, "Railay")
        XCTAssertEqual(MediaModel.shared.displayArtist, "Krabi")
    }

    func testElapsedAdvancesWithRate() {
        let media = MediaModel.shared
        media.duration = 214
        media.elapsedBase = 42
        media.rate = 1
        media.stamp = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(media.elapsed(at: Date(timeIntervalSince1970: 1_010)), 52, accuracy: 0.001)
    }

    func testElapsedClampsToDuration() {
        let media = MediaModel.shared
        media.duration = 50
        media.elapsedBase = 42
        media.rate = 1
        media.stamp = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(media.elapsed(at: Date(timeIntervalSince1970: 1_020)), 50, accuracy: 0.001)
    }

    func testPausedElapsedIgnoresClock() {
        let media = MediaModel.shared
        media.duration = 214
        media.elapsedBase = 42
        media.rate = 0
        media.stamp = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(media.elapsed(at: Date(timeIntervalSince1970: 1_030)), 42, accuracy: 0.001)
    }
}
```

- [ ] **Step 2: Run tests**

Run: `swift test --filter MediaModelTests`
Expected: PASS if `MediaModel.elapsed(at:)` already matches this contract. If a test fails, fix `MediaModel` only when the current implementation disagrees with the existing source in `src/Models.swift`.

- [ ] **Step 3: Fix elapsed only if a test fails against current source**

The current implementation is:

```swift
    func elapsed(at date: Date = Date()) -> Double {
        let delta = rate > 0 ? date.timeIntervalSince(stamp) * rate : 0
        let value = elapsedBase + delta
        return max(0, duration > 0 ? min(value, duration) : value)
    }
```

Leave it unchanged when tests pass.

- [ ] **Step 4: Re-run Now Playing tests**

Run: `swift test --filter MediaModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Tests/KrabiCoreTests/MediaModelTests.swift src/Models.swift
git commit -m "$(cat <<'EOF'
test: cover now playing elapsed time and labels

EOF
)"
```

---

### Task 8: Plugin status and ActivityProbe unit tests

**Files:**
- Create: `Tests/KrabiCoreTests/PluginStatusTests.swift`
- Create: `Tests/KrabiCoreTests/ActivityProbeTests.swift`

**Interfaces:**
- Consumes: `PluginPhase`, `PluginSnapshot.displayStatus`, `PluginStatusModel.hasActivity`, `PluginStatusModel.featured`, `ActivityProbe.newestModification(under:allow:limit:)`, `ActivityProbe.isRecent(_:window:)`
- Produces: none beyond the tests

- [ ] **Step 1: Write the failing plugin and probe tests**

Create `Tests/KrabiCoreTests/PluginStatusTests.swift`:

```swift
import XCTest
@testable import KrabiCore

@MainActor
final class PluginStatusTests: XCTestCase {
    override func setUp() {
        super.setUp()
        resetSharedModels()
    }

    func testPhaseLabelsAndActivity() {
        XCTAssertEqual(PluginPhase.unavailable.label, "Off")
        XCTAssertEqual(PluginPhase.idle.label, "Idle")
        XCTAssertEqual(PluginPhase.busy.label, "Busy")
        XCTAssertEqual(PluginPhase.waiting.label, "Waiting")
        XCTAssertEqual(PluginPhase.unknown.label, "Unknown")
        XCTAssertTrue(PluginPhase.busy.isActive)
        XCTAssertTrue(PluginPhase.waiting.isActive)
        XCTAssertFalse(PluginPhase.idle.isActive)
    }

    func testDisabledSnapshotShowsOff() {
        let snapshot = PluginSnapshot(
            id: "cursor",
            displayName: "Cursor",
            enabled: false,
            phase: .busy,
            symbolName: "chevron.left.forwardslash.chevron.right",
            bundleIDs: [],
            updatedAt: Date()
        )
        XCTAssertEqual(snapshot.displayStatus, "Off")
    }

    func testFeaturedPluginIsMostRecentlyActive() {
        let older = Date(timeIntervalSince1970: 10)
        let newer = Date(timeIntervalSince1970: 20)
        PluginStatusModel.shared.snapshots = [
            PluginSnapshot(id: "chatgpt", displayName: "ChatGPT", enabled: true, phase: .busy, symbolName: "bubble.left.and.bubble.right", bundleIDs: [], updatedAt: older),
            PluginSnapshot(id: "cursor", displayName: "Cursor", enabled: true, phase: .waiting, symbolName: "chevron.left.forwardslash.chevron.right", bundleIDs: [], updatedAt: newer),
            PluginSnapshot(id: "orca", displayName: "Orca", enabled: false, phase: .busy, symbolName: "circle.hexagongrid", bundleIDs: [], updatedAt: Date(timeIntervalSince1970: 30)),
        ]
        XCTAssertTrue(PluginStatusModel.shared.hasActivity)
        XCTAssertEqual(PluginStatusModel.shared.featured?.id, "cursor")
    }
}
```

Create `Tests/KrabiCoreTests/ActivityProbeTests.swift`:

```swift
import XCTest
@testable import KrabiCore

final class ActivityProbeTests: XCTestCase {
    func testNewestModificationUsesAllowedFilesOnly() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("krabi-probe-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let older = root.appendingPathComponent("old.jsonl")
        let newer = root.appendingPathComponent("new.jsonl")
        let ignored = root.appendingPathComponent("notes.txt")
        try "old".write(to: older, atomically: true, encoding: .utf8)
        try "new".write(to: newer, atomically: true, encoding: .utf8)
        try "skip".write(to: ignored, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 100)], ofItemAtPath: older.path)
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 200)], ofItemAtPath: newer.path)
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 300)], ofItemAtPath: ignored.path)

        let newest = ActivityProbe.newestModification(under: [root]) { url in
            url.lastPathComponent.hasSuffix(".jsonl")
        }
        XCTAssertEqual(newest?.timeIntervalSince1970 ?? 0, 200, accuracy: 1.0)
    }

    func testRecentWindow() {
        XCTAssertTrue(ActivityProbe.isRecent(Date(), window: 8))
        XCTAssertFalse(ActivityProbe.isRecent(Date(timeIntervalSinceNow: -30), window: 8))
        XCTAssertFalse(ActivityProbe.isRecent(nil, window: 8))
    }
}
```

- [ ] **Step 2: Run tests**

Run: `swift test --filter PluginStatusTests && swift test --filter ActivityProbeTests`
Expected: PASS against current plugin and probe source. If `newestModification` returns a date with subsecond filesystem precision, compare with `timeIntervalSince1970` accuracy `1.0` instead of exact `Date` equality.

Use the accuracy assertion from the start:

```swift
        XCTAssertEqual(newest?.timeIntervalSince1970 ?? 0, 200, accuracy: 1.0)
```

- [ ] **Step 3: Keep ActivityProbe unchanged when the tests pass**

Do not change `ActivityProbe` unless the allowed-file filter is broken.

- [ ] **Step 4: Re-run plugin and probe tests**

Run: `swift test --filter PluginStatusTests --filter ActivityProbeTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Tests/KrabiCoreTests/PluginStatusTests.swift Tests/KrabiCoreTests/ActivityProbeTests.swift
git commit -m "$(cat <<'EOF'
test: cover plugin status and activity probe

EOF
)"
```

---

### Task 9: VisualDiff helper

**Files:**
- Modify: `Package.swift`
- Create: `Sources/VisualDiff/VisualDiff.swift`
- Create: `Sources/visual-diff/main.swift`
- Create: `Tests/VisualDiffTests/VisualDiffTests.swift`

**Interfaces:**
- Consumes: PNG files on disk
- Produces:
  - `public struct VisualDiffResult: Equatable { public var matched: Bool; public var differingRatio: Double; public var message: String }`
  - `public enum VisualDiff { public static let channelTolerance = 12; public static let maxDifferingRatio = 0.004; public static func compare(golden: URL, actual: URL) throws -> VisualDiffResult }`
  - executable `visual-diff` with args `<golden.png> <actual.png>`

- [ ] **Step 1: Write the failing VisualDiff tests**

Add these products to `Package.swift`:

```swift
        .library(name: "VisualDiff", targets: ["VisualDiff"]),
        .executable(name: "visual-diff", targets: ["visual-diff"]),
```

Add these targets:

```swift
        .target(name: "VisualDiff"),
        .executableTarget(name: "visual-diff", dependencies: ["VisualDiff"]),
        .testTarget(name: "VisualDiffTests", dependencies: ["VisualDiff"]),
```

Create `Tests/VisualDiffTests/VisualDiffTests.swift`:

```swift
import AppKit
import XCTest
@testable import VisualDiff

final class VisualDiffTests: XCTestCase {
    func testIdenticalImagesMatch() throws {
        let a = try writePNG(color: .black, name: "same-a")
        let b = try writePNG(color: .black, name: "same-b")
        let result = try VisualDiff.compare(golden: a, actual: b)
        XCTAssertTrue(result.matched)
        XCTAssertEqual(result.differingRatio, 0, accuracy: 0.0001)
    }

    func testDifferentImagesFail() throws {
        let a = try writePNG(color: .black, name: "diff-a")
        let b = try writePNG(color: .white, name: "diff-b")
        let result = try VisualDiff.compare(golden: a, actual: b)
        XCTAssertFalse(result.matched)
        XCTAssertGreaterThan(result.differingRatio, VisualDiff.maxDifferingRatio)
    }

    private func writePNG(color: NSColor, name: String) throws -> URL {
        let image = NSImage(size: NSSize(width: 8, height: 8))
        image.lockFocus()
        color.setFill()
        NSRect(x: 0, y: 0, width: 8, height: 8).fill()
        image.unlockFocus()
        guard let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:])
        else {
            throw NSError(domain: "VisualDiffTests", code: 1)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).png")
        try png.write(to: url)
        return url
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `swift test --filter VisualDiffTests`
Expected: FAIL because `VisualDiff` is undefined.

- [ ] **Step 3: Implement VisualDiff and the CLI**

Create `Sources/VisualDiff/VisualDiff.swift`:

```swift
import AppKit
import Foundation

public struct VisualDiffResult: Equatable {
    public var matched: Bool
    public var differingRatio: Double
    public var message: String
}

public enum VisualDiff {
    public static let channelTolerance = 12
    public static let maxDifferingRatio = 0.004

    public static func compare(golden: URL, actual: URL) throws -> VisualDiffResult {
        let goldenRep = try bitmap(at: golden)
        let actualRep = try bitmap(at: actual)
        guard goldenRep.pixelsWide == actualRep.pixelsWide, goldenRep.pixelsHigh == actualRep.pixelsHigh else {
            return VisualDiffResult(
                matched: false,
                differingRatio: 1,
                message: "size mismatch golden=\(goldenRep.pixelsWide)x\(goldenRep.pixelsHigh) actual=\(actualRep.pixelsWide)x\(actualRep.pixelsHigh)"
            )
        }

        var differing = 0
        let total = goldenRep.pixelsWide * goldenRep.pixelsHigh
        for y in 0..<goldenRep.pixelsHigh {
            for x in 0..<goldenRep.pixelsWide {
                let left = goldenRep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)
                let right = actualRep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)
                if channelDelta(left, right) > channelTolerance {
                    differing += 1
                }
            }
        }
        let ratio = total == 0 ? 1 : Double(differing) / Double(total)
        let matched = ratio <= maxDifferingRatio
        return VisualDiffResult(
            matched: matched,
            differingRatio: ratio,
            message: matched ? "match" : "differing ratio \(ratio)"
        )
    }

    private static func bitmap(at url: URL) throws -> NSBitmapImageRep {
        guard let image = NSImage(contentsOf: url),
              let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff)
        else {
            throw NSError(domain: "VisualDiff", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not read \(url.path)"])
        }
        return rep
    }

    private static func channelDelta(_ lhs: NSColor?, _ rhs: NSColor?) -> Int {
        guard let lhs, let rhs else { return 255 }
        let dr = abs(Int((lhs.redComponent * 255).rounded()) - Int((rhs.redComponent * 255).rounded()))
        let dg = abs(Int((lhs.greenComponent * 255).rounded()) - Int((rhs.greenComponent * 255).rounded()))
        let db = abs(Int((lhs.blueComponent * 255).rounded()) - Int((rhs.blueComponent * 255).rounded()))
        return max(dr, dg, db)
    }
}
```

Create `Sources/visual-diff/main.swift`:

```swift
import Foundation
import VisualDiff

let args = Array(CommandLine.arguments.dropFirst())
guard args.count == 2 else {
    fputs("usage: visual-diff <golden.png> <actual.png>\n", stderr)
    exit(2)
}

do {
    let result = try VisualDiff.compare(
        golden: URL(fileURLWithPath: args[0]),
        actual: URL(fileURLWithPath: args[1])
    )
    print(result.message)
    exit(result.matched ? 0 : 1)
} catch {
    fputs("\(error.localizedDescription)\n", stderr)
    exit(1)
}
```

- [ ] **Step 4: Run VisualDiff tests**

Run: `swift test --filter VisualDiffTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Package.swift Sources/VisualDiff Sources/visual-diff Tests/VisualDiffTests
git commit -m "$(cat <<'EOF'
feat: add png visual diff helper

EOF
)"
```

---

### Task 10: Offscreen visual snapshots

**Files:**
- Create: `Tests/VisualSnapshotTests/OffscreenSnapshotTests.swift`
- Create: `Tests/Visual/goldens/.gitkeep`
- Modify: `Package.swift`

**Interfaces:**
- Consumes: `IslandRoot`, shared models, `Debug.demoMedia(playing:)`, `VisualDiff.compare(golden:actual:)`
- Produces: goldens `Tests/Visual/goldens/offscreen-compact-idle.png`, `offscreen-compact-media.png`, `offscreen-peek.png`, `offscreen-expanded.png`

- [ ] **Step 1: Write offscreen snapshot tests that fail when goldens are missing**

Add this test target to `Package.swift`:

```swift
        .testTarget(name: "VisualSnapshotTests", dependencies: ["KrabiCore", "VisualDiff"]),
```

Create `Tests/VisualSnapshotTests/OffscreenSnapshotTests.swift`:

```swift
import AppKit
import SwiftUI
import XCTest
@testable import KrabiCore
import VisualDiff

@MainActor
final class OffscreenSnapshotTests: XCTestCase {
    override func setUp() {
        super.setUp()
        resetSharedModels()
        IslandModel.shared.geometry = IslandGeometry(hasNotch: true, notchWidth: 180, barHeight: 32)
    }

    func testCompactIdleSnapshot() throws {
        try assertSnapshot(named: "offscreen-compact-idle")
    }

    func testCompactMediaSnapshot() throws {
        Debug.demoMedia(playing: false)
        try assertSnapshot(named: "offscreen-compact-media")
    }

    func testPeekSnapshot() throws {
        Debug.demoMedia(playing: false)
        IslandModel.shared.peek = .track
        try assertSnapshot(named: "offscreen-peek")
    }

    func testExpandedSnapshot() throws {
        Debug.demoMedia(playing: false)
        IslandModel.shared.mode = .expanded
        IslandModel.shared.pinned = true
        PluginStatusModel.shared.snapshots = [
            PluginSnapshot(id: "chatgpt", displayName: "ChatGPT", enabled: true, phase: .idle, symbolName: "bubble.left.and.bubble.right", bundleIDs: [], updatedAt: Date()),
            PluginSnapshot(id: "orca", displayName: "Orca", enabled: true, phase: .idle, symbolName: "circle.hexagongrid", bundleIDs: [], updatedAt: Date()),
            PluginSnapshot(id: "cursor", displayName: "Cursor", enabled: true, phase: .idle, symbolName: "chevron.left.forwardslash.chevron.right", bundleIDs: [], updatedAt: Date()),
        ]
        try assertSnapshot(named: "offscreen-expanded")
    }

    private func assertSnapshot(named name: String) throws {
        let actual = try renderIsland()
        let golden = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Tests/Visual/goldens/\(name).png")
        if ProcessInfo.processInfo.environment["KRABI_UPDATE_GOLDENS"] == "1" {
            try FileManager.default.createDirectory(at: golden.deletingLastPathComponent(), withIntermediateDirectories: true)
            try pngData(actual).write(to: golden)
            return
        }
        XCTAssertTrue(FileManager.default.fileExists(atPath: golden.path), "Missing golden \(golden.path)")
        let actualURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(name)-actual.png")
        try pngData(actual).write(to: actualURL)
        let result = try VisualDiff.compare(golden: golden, actual: actualURL)
        XCTAssertTrue(result.matched, result.message)
    }

    private func renderIsland() throws -> NSImage {
        let view = IslandRoot()
            .frame(width: 760, height: 380, alignment: .top)
            .environment(\.colorScheme, .dark)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        guard let image = renderer.nsImage else {
            throw NSError(domain: "OffscreenSnapshotTests", code: 1)
        }
        return image
    }

    private func pngData(_ image: NSImage) throws -> Data {
        guard let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:])
        else {
            throw NSError(domain: "OffscreenSnapshotTests", code: 2)
        }
        return png
    }
}
```

`Debug.demoMedia` is currently `enum Debug` in `src/App.swift` and is internal, so `@testable import KrabiCore` can call it.

Create `Tests/KrabiCoreTests/Fixtures.swift` `resetSharedModels()` if Task 6 did not already; snapshot tests can duplicate a local reset if the other test target cannot see `Fixtures.swift`. Prefer moving `resetSharedModels()` into `Tests/VisualSnapshotTests/Fixtures.swift` as a copy, because XCTest targets do not share sources.

Create `Tests/VisualSnapshotTests/Fixtures.swift` with the same `resetSharedModels()` body as Task 6.

- [ ] **Step 2: Run snapshot tests to verify they fail on missing goldens**

Run: `swift test --filter OffscreenSnapshotTests`
Expected: FAIL with `Missing golden`.

- [ ] **Step 3: Record goldens**

Run: `KRABI_UPDATE_GOLDENS=1 swift test --filter OffscreenSnapshotTests`
Expected: PASS and four PNG files under `Tests/Visual/goldens/`.

If `ImageRenderer` produces an empty image, render through `NSHostingView` instead:

```swift
        let host = NSHostingView(rootView: IslandRoot().frame(width: 760, height: 380, alignment: .top))
        host.frame = NSRect(x: 0, y: 0, width: 760, height: 380)
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else {
            throw NSError(domain: "OffscreenSnapshotTests", code: 3)
        }
        host.cacheDisplay(in: host.bounds, to: rep)
        let image = NSImage(size: host.bounds.size)
        image.addRepresentation(rep)
        return image
```

- [ ] **Step 4: Re-run snapshot tests against goldens**

Run: `swift test --filter OffscreenSnapshotTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add Package.swift Tests/VisualSnapshotTests Tests/Visual/goldens
git commit -m "$(cat <<'EOF'
test: add offscreen island snapshot goldens

EOF
)"
```

---

### Task 11: Live overlay golden tests

**Files:**
- Create: `scripts/test-visual-live.sh`
- Create: `Tests/Visual/goldens/live-compact-idle.png` and sibling live goldens, recorded by the script
- Modify: `src/Island.swift` only if snapshot needs the existing `snapshot(to:)` path, which already exists

**Interfaces:**
- Consumes: `./scripts/build.sh`, URL scheme `krabi`, debug paths `/demo`, `/plugins`, `/clear`, `/snapshot`, query `mode`, `playing`, `path`
- Produces: live goldens `live-compact-idle.png`, `live-compact-media.png`, `live-compact-ai.png`, `live-peek.png`, `live-expanded.png`

- [ ] **Step 1: Write the live visual script with golden comparison**

Create `scripts/test-visual-live.sh`:

```zsh
#!/bin/zsh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ -z "${DISPLAY:-}" ] && [ "$(uname)" != "Darwin" ]; then
  echo "skip: live visual tests require a GUI session"
  exit 0
fi
if ! python3 - <<'PY'
import Quartz
print("ok")
PY
then
  echo "skip: live visual tests require a GUI session"
  exit 0
fi

./scripts/build.sh
swift build --product visual-diff >/dev/null

APP="$ROOT/build/Krabi Island.app"
GOLDENS="$ROOT/Tests/Visual/goldens"
ACTUAL="$ROOT/Tests/Visual/actual"
mkdir -p "$GOLDENS" "$ACTUAL"

open "$APP"
sleep 1

drive() {
  local name="$1"
  local url="$2"
  local out="$ACTUAL/${name}.png"
  open "$url"
  sleep 0.7
  open "krabi://debug/snapshot?path=${out}"
  sleep 0.6
  if [ "${KRABI_UPDATE_GOLDENS:-}" = "1" ]; then
    cp "$out" "$GOLDENS/${name}.png"
    echo "updated $name"
    return
  fi
  "$ROOT/.build/debug/visual-diff" "$GOLDENS/${name}.png" "$out"
}

drive "live-compact-idle" "krabi://debug/clear?mode=compact"
drive "live-compact-media" "krabi://debug/demo?playing=0&mode=compact"
open "krabi://debug/clear?mode=compact"
sleep 0.4
drive "live-compact-ai" "krabi://debug/plugins?chatgpt=busy&mode=compact"
drive "live-peek" "krabi://debug/demo?playing=0&mode=peek"
drive "live-expanded" "krabi://debug/demo?playing=0&mode=expanded"
open "krabi://debug/plugins?chatgpt=idle&orca=idle&cursor=idle"
open "krabi://debug/clear"
echo "live visual tests passed"
```

- [ ] **Step 2: Run the script before goldens exist**

Run: `chmod +x scripts/test-visual-live.sh && ./scripts/test-visual-live.sh`
Expected: FAIL because live goldens are missing, unless the GUI skip path triggers.

- [ ] **Step 3: Record live goldens and confirm the debug snapshot path writes a PNG**

The existing snapshot API is:

```swift
        case "/snapshot":
            if let path = q("path") { IslandController.shared?.snapshot(to: path) }
```

Run: `KRABI_UPDATE_GOLDENS=1 ./scripts/test-visual-live.sh`
Expected: goldens written under `Tests/Visual/goldens/live-*.png`.

If `open "krabi://..."` does not deliver the URL because the app is already running, keep using `open` and increase sleep to 1.0 second. Do not add a new debug transport.

- [ ] **Step 4: Re-run live visual tests**

Run: `./scripts/test-visual-live.sh`
Expected: `live visual tests passed`

- [ ] **Step 5: Commit**

```bash
git add scripts/test-visual-live.sh Tests/Visual/goldens
git commit -m "$(cat <<'EOF'
test: add live overlay screenshot goldens

EOF
)"
```

---

### Task 12: check.sh, release.sh, and final validation

**Files:**
- Create: `scripts/check.sh`
- Create: `scripts/release.sh`
- Modify: `AGENTS.md` if a command path changed during earlier tasks

**Interfaces:**
- Consumes: `swift test`, `scripts/test-visual-live.sh`, `CommitLint.nextVersion(current:messages:)`, `assets/Info.plist` version `0.1.0`
- Produces: `./scripts/check.sh` as the single validation command; `./scripts/release.sh` prints and writes the next version without creating a git tag unless `KRABI_RELEASE_TAG=1`

- [ ] **Step 1: Write check.sh and release.sh**

Create `scripts/check.sh`:

```zsh
#!/bin/zsh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
./scripts/install-hooks.sh
swift test
./scripts/test-visual-live.sh
echo "check passed"
```

Replace `Sources/commit-lint/main.swift` so `--next-version <current>` reads commit messages from stdin separated by `\n\n--COMMIT--\n\n` and prints the next version:

```swift
import CommitLint
import Foundation

let args = Array(CommandLine.arguments.dropFirst())
if args.first == "--next-version" {
    guard args.count == 2, let current = SemVer.parse(args[1]) else {
        fputs("usage: commit-lint --next-version <major.minor.patch>\n", stderr)
        exit(2)
    }
    let raw = String(data: FileHandle.standardInput.readDataToEndOfFile(), encoding: .utf8) ?? ""
    let messages = raw.components(separatedBy: "\n\n--COMMIT--\n\n").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    print(CommitLint.nextVersion(current: current, messages: messages).description)
    exit(0)
}

let raw: String
if let path = args.first {
    raw = try String(contentsOfFile: path, encoding: .utf8)
} else {
    raw = String(data: FileHandle.standardInput.readDataToEndOfFile(), encoding: .utf8) ?? ""
}

let errors = CommitLint.validate(raw)
if errors.isEmpty {
    if case .success(let parsed) = CommitLint.parse(raw) {
        print("ok bump=\(CommitLint.bump(for: parsed).rawValue)")
    } else {
        print("ok bump=none")
    }
    exit(0)
}

fputs("Commit message must use Conventional Commits.\n", stderr)
fputs("Example: feat: add track peek\n", stderr)
fputs("Example: fix(now-playing): restore peek timer\n", stderr)
for error in errors {
    fputs("error: \(error)\n", stderr)
}
exit(1)
```

Create `scripts/release.sh`:

```zsh
#!/bin/zsh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
swift build --product commit-lint >/dev/null

CURRENT="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/assets/Info.plist")"
LAST_TAG="$(git describe --tags --match 'v*' --abbrev=0 2>/dev/null || true)"
if [ -n "$LAST_TAG" ]; then
  RANGE="${LAST_TAG}..HEAD"
else
  RANGE="HEAD"
fi

MESSAGES="$(git log --format='%B%x00' "$RANGE" | python3 -c 'import sys; data=sys.stdin.buffer.read().split(b"\0"); print("\n\n--COMMIT--\n\n".join(chunk.decode().strip() for chunk in data if chunk.strip()))')"

NEXT="$(printf '%s' "$MESSAGES" | "$ROOT/.build/debug/commit-lint" --next-version "$CURRENT")"
echo "current=$CURRENT next=$NEXT"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $NEXT" "$ROOT/assets/Info.plist"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$ROOT/assets/Info.plist")"
NEXT_BUILD="$((BUILD + 1))"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $NEXT_BUILD" "$ROOT/assets/Info.plist"
if [ "${KRABI_RELEASE_TAG:-}" = "1" ]; then
  git add "$ROOT/assets/Info.plist"
  git commit -m "$(cat <<EOF
chore: release v${NEXT}

EOF
)"
  git tag "v${NEXT}"
fi
```

Add a unit test for `--next-version` in `Tests/CommitLintTests/CommitLintCLITests.swift`:

```swift
    func testCLIComputesNextVersion() throws {
        let binary = try builtCLI()
        let process = Process()
        process.executableURL = binary
        process.arguments = ["--next-version", "0.1.0"]
        let input = Pipe()
        let output = Pipe()
        process.standardInput = input
        process.standardOutput = output
        try process.run()
        input.fileHandleForWriting.write(Data("docs: add screenshots\n\n--COMMIT--\n\nfeat: add plugin host\n".utf8))
        input.fileHandleForWriting.closeFile()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
        let text = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertEqual(text, "0.2.0")
    }
```

- [ ] **Step 2: Run the new CLI version test**

Run: `swift test --filter CommitLintCLITests`
Expected: FAIL until `--next-version` is implemented, then PASS.

- [ ] **Step 3: Make check.sh and release.sh executable and run full validation**

Run:

```bash
chmod +x scripts/check.sh scripts/release.sh scripts/test-visual-live.sh scripts/install-hooks.sh
./scripts/check.sh
```

Expected: `check passed`

Then dry-run the version math without tagging:

Run: `printf '%s' $'docs: add agents instructions\n\n--COMMIT--\n\nfeat: add track peek\n' | .build/debug/commit-lint --next-version 0.1.0`
Expected: `0.2.0`

Do not run `./scripts/release.sh` against the real Info.plist unless the user asked to cut a release.

- [ ] **Step 4: Confirm AGENTS.md commands still match the scripts**

Run: `grep -n "scripts/check.sh\|scripts/release.sh\|install-hooks" AGENTS.md`
Expected: the three commands are documented.

- [ ] **Step 5: Commit**

```bash
git add scripts/check.sh scripts/release.sh Sources/commit-lint/main.swift Tests/CommitLintTests/CommitLintCLITests.swift AGENTS.md
git commit -m "$(cat <<'EOF'
feat: add check and release scripts for semver validation

EOF
)"
```

---

## Self-review notes

- Conventional Commit parse, validate, hook, and AGENTS.md: Tasks 1, 2, 4, 5.
- Semver mapping and release-only Info.plist bump: Tasks 3 and 12.
- Unit tests for validator, island state, Now Playing, plugin status, and ActivityProbe: Tasks 1-4 and 6-8.
- Visual tests with offscreen snapshots and live goldens: Tasks 9-11.
- `scripts/check.sh` is the validation gate named in AGENTS.md: Task 12.
- Existing sentence-style commits stay in history; the hook applies to new commits only.
- `git log --format='%B%x00'` needs `required_permissions` that can read git metadata when release is executed.

Plan complete.
