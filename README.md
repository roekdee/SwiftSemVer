# SwiftSemVer

A Swift package for parsing and comparing [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) strings. No dependencies, builds on macOS and Linux.

![CI](https://github.com/roekdee/SwiftSemVer/actions/workflows/ci.yml/badge.svg)

## Install

In your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/roekdee/SwiftSemVer.git", from: "1.0.0"),
],
```

Then add `SwiftSemVer` to the target that needs it.

## Usage

There are two ways to parse: the failable `init` returns `nil`, and `init(throwing:)` throws a `ParsingError` that tells you what was wrong.

```swift
import SwiftSemVer

let version = SemanticVersion("1.4.2-beta.1+exp.sha.5114f85")!
version.major       // 1
version.prerelease  // ["beta", "1"]
version.build       // ["exp", "sha", "5114f85"]

do {
    _ = try SemanticVersion(throwing: "1.2")
} catch {
    print(error) // Invalid core version '1.2': expected 'major.minor.patch'.
}

// Comparison follows the spec
SemanticVersion("1.0.0-beta.2")! < SemanticVersion("1.0.0-beta.11")!  // true (numeric)
SemanticVersion("1.0.0-rc.1")!   < SemanticVersion("1.0.0")!          // true
SemanticVersion("1.0.0+build.1")! == SemanticVersion("1.0.0+build.2")! // true (build ignored)

// Bumps return new values, they don't mutate
let current = SemanticVersion("1.4.2")!
current.bumping(.minor)                              // 1.5.0
current.bumping(.minor).withPrerelease(["rc", "1"])  // 1.5.0-rc.1
```

It conforms to `Comparable`, `Equatable`, `Hashable`, `CustomStringConvertible`, `LosslessStringConvertible`, and `Sendable`, so it slots into sorts, sets, and dictionaries without extra work.

## Test

```bash
swift test
```

## Notes

I leaned on Swift's value semantics here on purpose — the type is a struct and every bump returns a new value, which matches how versions actually behave (you don't "edit" 1.4.2 into 1.5.0, you derive it). The throwing initializer exists because a plain `nil` from the failable one wasn't enough when I was debugging malformed input.

Build metadata is parsed and kept but deliberately ignored for ordering, per the spec, which can surprise you the first time `==` returns true for two strings that look different. If I extend it, version ranges are the obvious next piece.

Built with Swift 5.9 and XCTest.

## License

[MIT](LICENSE) © 2026 Roekdee
