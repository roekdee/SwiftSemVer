import XCTest
@testable import SwiftSemVer

final class ComparisonTests: XCTestCase {

    private func version(_ string: String) -> SemanticVersion {
        guard let version = SemanticVersion(string) else {
            fatalError("invalid test fixture: \(string)")
        }
        return version
    }

    func testCoreVersionOrdering() {
        XCTAssertLessThan(version("1.0.0"), version("2.0.0"))
        XCTAssertLessThan(version("2.0.0"), version("2.1.0"))
        XCTAssertLessThan(version("2.1.0"), version("2.1.1"))
    }

    /// The full precedence example from semver.org section 11.
    func testSpecPrecedenceExample() {
        let ordered = [
            "1.0.0-alpha",
            "1.0.0-alpha.1",
            "1.0.0-alpha.beta",
            "1.0.0-beta",
            "1.0.0-beta.2",
            "1.0.0-beta.11",
            "1.0.0-rc.1",
            "1.0.0",
        ].map(version)

        for index in 0..<(ordered.count - 1) {
            XCTAssertLessThan(
                ordered[index],
                ordered[index + 1],
                "\(ordered[index]) should be less than \(ordered[index + 1])"
            )
        }
    }

    func testPrereleaseHasLowerPrecedenceThanRelease() {
        XCTAssertLessThan(version("1.0.0-alpha"), version("1.0.0"))
        XCTAssertGreaterThan(version("1.0.0"), version("1.0.0-rc.1"))
    }

    func testNumericPrereleaseComparesNumerically() {
        // 2 < 11 numerically, not lexically.
        XCTAssertLessThan(version("1.0.0-beta.2"), version("1.0.0-beta.11"))
    }

    func testNumericIdentifierLowerThanAlphanumeric() {
        XCTAssertLessThan(version("1.0.0-alpha.1"), version("1.0.0-alpha.beta"))
    }

    func testLongerPrereleaseHasHigherPrecedenceWhenPrefixEqual() {
        XCTAssertLessThan(version("1.0.0-alpha"), version("1.0.0-alpha.1"))
    }

    func testBuildMetadataIgnoredInComparison() {
        XCTAssertEqual(version("1.0.0+build.1"), version("1.0.0+build.2"))
        XCTAssertEqual(version("1.0.0"), version("1.0.0+build.999"))
        XCTAssertFalse(version("1.0.0+a") < version("1.0.0+b"))
        XCTAssertFalse(version("1.0.0+a") > version("1.0.0+b"))
    }

    func testEquality() {
        XCTAssertEqual(version("1.2.3"), version("1.2.3"))
        XCTAssertEqual(version("1.2.3-rc.1"), version("1.2.3-rc.1"))
        XCTAssertNotEqual(version("1.2.3"), version("1.2.4"))
        XCTAssertNotEqual(version("1.2.3-rc.1"), version("1.2.3-rc.2"))
    }

    func testHashableConsistencyWithEquality() {
        // Build metadata is ignored for precedence, so equal versions that
        // differ only in build must hash identically.
        let a = version("1.2.3+build.1")
        let b = version("1.2.3+build.2")
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.hashValue, b.hashValue)

        let set: Set<SemanticVersion> = [a, b]
        XCTAssertEqual(set.count, 1)
    }

    func testSortingProducesSpecOrder() {
        let unsorted = ["2.0.0", "1.0.0-alpha", "1.0.0", "1.0.0-beta", "1.5.0"].map(version)
        let sorted = unsorted.sorted().map(\.description)
        XCTAssertEqual(sorted, ["1.0.0-alpha", "1.0.0-beta", "1.0.0", "1.5.0", "2.0.0"])
    }
}
