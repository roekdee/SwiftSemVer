import XCTest
@testable import SwiftSemVer

final class DescriptionTests: XCTestCase {

    func testCoreDescription() {
        XCTAssertEqual(SemanticVersion(major: 1, minor: 2, patch: 3).description, "1.2.3")
    }

    func testDescriptionWithPrerelease() {
        let version = SemanticVersion(major: 1, minor: 0, patch: 0, prerelease: ["alpha", "1"])
        XCTAssertEqual(version.description, "1.0.0-alpha.1")
    }

    func testDescriptionWithBuild() {
        let version = SemanticVersion(major: 1, minor: 0, patch: 0, build: ["exp", "sha"])
        XCTAssertEqual(version.description, "1.0.0+exp.sha")
    }

    func testDescriptionWithPrereleaseAndBuild() {
        let version = SemanticVersion(
            major: 1, minor: 0, patch: 0,
            prerelease: ["beta", "2"], build: ["build", "42"]
        )
        XCTAssertEqual(version.description, "1.0.0-beta.2+build.42")
    }

    func testRoundTripForVariousStrings() throws {
        let strings = [
            "0.0.0",
            "1.2.3",
            "10.20.300",
            "1.0.0-alpha",
            "1.0.0-alpha.1",
            "1.0.0-0.3.7",
            "1.0.0-x.7.z.92",
            "1.0.0+20130313144700",
            "1.0.0-beta+exp.sha.5114f85",
            "1.2.3-rc.1+build.5",
        ]
        for string in strings {
            let version = try XCTUnwrap(SemanticVersion(string), "failed to parse \(string)")
            XCTAssertEqual(version.description, string, "round-trip mismatch for \(string)")

            // Reparsing the description yields an equal, equally-described value.
            let reparsed = try XCTUnwrap(SemanticVersion(version.description))
            XCTAssertEqual(reparsed.description, string)
        }
    }

    func testLosslessStringConvertibleRoundTrip() {
        let original = "3.4.5-rc.2+meta"
        let value = SemanticVersion(original)
        XCTAssertEqual(value.map(String.init), original)
    }
}
