import XCTest
@testable import SwiftSemVer

final class BumpTests: XCTestCase {

    private func version(_ string: String) -> SemanticVersion {
        guard let version = SemanticVersion(string) else {
            fatalError("invalid test fixture: \(string)")
        }
        return version
    }

    func testBumpMajorResetsLowerComponents() {
        XCTAssertEqual(version("1.4.2").bumping(.major).description, "2.0.0")
        XCTAssertEqual(version("1.4.2").bumpingMajor().description, "2.0.0")
    }

    func testBumpMinorResetsPatch() {
        XCTAssertEqual(version("1.4.2").bumping(.minor).description, "1.5.0")
        XCTAssertEqual(version("1.4.2").bumpingMinor().description, "1.5.0")
    }

    func testBumpPatch() {
        XCTAssertEqual(version("1.4.2").bumping(.patch).description, "1.4.3")
        XCTAssertEqual(version("1.4.2").bumpingPatch().description, "1.4.3")
    }

    func testBumpClearsPrereleaseAndBuild() {
        let bumped = version("1.4.2-rc.1+build.9").bumping(.minor)
        XCTAssertEqual(bumped.description, "1.5.0")
        XCTAssertTrue(bumped.prerelease.isEmpty)
        XCTAssertTrue(bumped.build.isEmpty)
    }

    func testBumpDoesNotMutateOriginal() {
        let original = version("1.4.2")
        _ = original.bumping(.major)
        XCTAssertEqual(original.description, "1.4.2")
    }

    func testWithPrerelease() {
        let version = self.version("1.5.0").withPrerelease(["beta", "1"])
        XCTAssertEqual(version.description, "1.5.0-beta.1")
    }

    func testRelease() {
        XCTAssertEqual(version("1.5.0-beta.1+exp").release().description, "1.5.0")
    }

    func testBumpedPrereleaseIsLowerThanBumpedRelease() {
        let next = version("1.4.2").bumping(.minor)        // 1.5.0
        let preview = next.withPrerelease(["beta", "1"])   // 1.5.0-beta.1
        XCTAssertLessThan(preview, next)
    }
}
