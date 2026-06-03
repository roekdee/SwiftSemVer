# SwiftSemVer

A spec-correct [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) parser and comparator, packaged as a dependency-free Swift library.

![CI](https://github.com/roekdee/SwiftSemVer/actions/workflows/ci.yml/badge.svg)

## Features

- **Failable and throwing parsing** — `SemanticVersion("1.2.3")` returns `nil`, while `SemanticVersion(throwing:)` reports exactly why a string is invalid via `ParsingError`.
- **Spec-correct precedence** — numeric prerelease identifiers compare numerically, alphanumeric ones lexically, numeric always sorts below alphanumeric, prerelease versions sort below their release, and build metadata is ignored for comparison.
- **Full SemVer surface** — `major` / `minor` / `patch`, dot-separated `prerelease` identifiers, and `build` metadata.
- **Conforms to** `Comparable`, `Equatable`, `Hashable`, `CustomStringConvertible`, `LosslessStringConvertible`, and `Sendable`.
- **Convenience bump helpers** — `bumping(.major/.minor/.patch)`, `withPrerelease(_:)`, and `release()`.
- **Zero dependencies**, builds on Linux and macOS.

## Installation

Add the package to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/roekdee/SwiftSemVer.git", from: "1.0.0"),
],
```

Then add `SwiftSemVer` to your target's dependencies:

```swift
.target(
    name: "YourTarget",
    dependencies: ["SwiftSemVer"]
),
```

## Usage

```swift
import SwiftSemVer

// Parse (failable)
let version = SemanticVersion("1.4.2-beta.1+exp.sha.5114f85")!
print(version.major)       // 1
print(version.prerelease)  // ["beta", "1"]
print(version.build)       // ["exp", "sha", "5114f85"]

// Parse (throwing) with a descriptive error
do {
    _ = try SemanticVersion(throwing: "1.2")
} catch {
    print(error) // Invalid core version '1.2': expected 'major.minor.patch'.
}

// Compare — precedence follows the SemVer spec
SemanticVersion("1.0.0-alpha")! < SemanticVersion("1.0.0-alpha.1")!  // true
SemanticVersion("1.0.0-beta.2")! < SemanticVersion("1.0.0-beta.11")! // true (numeric)
SemanticVersion("1.0.0-rc.1")! < SemanticVersion("1.0.0")!           // true
SemanticVersion("1.0.0+build.1")! == SemanticVersion("1.0.0+build.2")! // true (build ignored)

// Sort
["2.0.0", "1.0.0-alpha", "1.0.0"]
    .compactMap(SemanticVersion.init)
    .sorted()
    .map(\.description) // ["1.0.0-alpha", "1.0.0", "2.0.0"]

// Bump (returns new values — never mutates)
let current = SemanticVersion("1.4.2")!
current.bumping(.major) // 2.0.0
current.bumping(.minor) // 1.5.0
current.bumping(.patch) // 1.4.3

// Build a prerelease of the next minor
current.bumping(.minor).withPrerelease(["rc", "1"]) // 1.5.0-rc.1
```

## Run tests

```bash
swift test
```

## Tech

- Swift 5.9+ (`swift-tools-version:5.9`)
- Swift Package Manager
- XCTest
- No third-party dependencies

## License

[MIT](LICENSE) © 2026 Roekdee
