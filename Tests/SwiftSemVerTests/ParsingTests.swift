import XCTest
@testable import SwiftSemVer

final class ParsingTests: XCTestCase {

    func testParsesSimpleCoreVersion() {
        let version = SemanticVersion("1.2.3")
        XCTAssertEqual(version?.major, 1)
        XCTAssertEqual(version?.minor, 2)
        XCTAssertEqual(version?.patch, 3)
        XCTAssertEqual(version?.prerelease, [])
        XCTAssertEqual(version?.build, [])
    }

    func testParsesZeroVersion() {
        let version = SemanticVersion("0.0.0")
        XCTAssertEqual(version?.major, 0)
        XCTAssertEqual(version?.minor, 0)
        XCTAssertEqual(version?.patch, 0)
    }

    func testParsesLargeNumericComponents() {
        let version = SemanticVersion("10.20.300")
        XCTAssertEqual(version?.major, 10)
        XCTAssertEqual(version?.minor, 20)
        XCTAssertEqual(version?.patch, 300)
    }

    func testParsesPrereleaseIdentifiers() {
        let version = SemanticVersion("1.0.0-alpha.1")
        XCTAssertEqual(version?.prerelease, ["alpha", "1"])
        XCTAssertTrue(version?.isPrerelease == true)
    }

    func testParsesBuildMetadata() {
        let version = SemanticVersion("1.0.0+exp.sha.5114f85")
        XCTAssertEqual(version?.build, ["exp", "sha", "5114f85"])
        XCTAssertFalse(version?.isPrerelease == true)
    }

    func testParsesPrereleaseAndBuildTogether() {
        let version = SemanticVersion("1.0.0-beta.2+build.42")
        XCTAssertEqual(version?.prerelease, ["beta", "2"])
        XCTAssertEqual(version?.build, ["build", "42"])
    }

    func testParsesHyphenInPrerelease() {
        let version = SemanticVersion("1.0.0-x-y-z.--")
        XCTAssertEqual(version?.prerelease, ["x-y-z", "--"])
    }

    func testTrimsSurroundingWhitespace() {
        let version = SemanticVersion("  1.2.3  ")
        XCTAssertEqual(version?.description, "1.2.3")
    }

    // MARK: - Invalid input

    func testRejectsEmptyString() {
        XCTAssertNil(SemanticVersion(""))
        XCTAssertNil(SemanticVersion("   "))
    }

    func testRejectsMissingComponents() {
        XCTAssertNil(SemanticVersion("1"))
        XCTAssertNil(SemanticVersion("1.2"))
        XCTAssertNil(SemanticVersion("1.2.3.4"))
    }

    func testRejectsNonNumericCore() {
        XCTAssertNil(SemanticVersion("a.b.c"))
        XCTAssertNil(SemanticVersion("1.x.3"))
    }

    func testRejectsLeadingZerosInCore() {
        XCTAssertNil(SemanticVersion("01.2.3"))
        XCTAssertNil(SemanticVersion("1.02.3"))
        XCTAssertNil(SemanticVersion("1.2.03"))
    }

    func testRejectsLeadingZerosInNumericPrerelease() {
        XCTAssertNil(SemanticVersion("1.0.0-01"))
        XCTAssertNil(SemanticVersion("1.0.0-alpha.01"))
    }

    func testAllowsLeadingZerosInAlphanumericPrerelease() {
        // "0a" is alphanumeric, not purely numeric, so leading zero is fine.
        XCTAssertEqual(SemanticVersion("1.0.0-0a")?.prerelease, ["0a"])
    }

    func testRejectsEmptyPrereleaseIdentifier() {
        XCTAssertNil(SemanticVersion("1.0.0-"))
        XCTAssertNil(SemanticVersion("1.0.0-alpha..1"))
    }

    func testRejectsIllegalPrereleaseCharacters() {
        XCTAssertNil(SemanticVersion("1.0.0-beta_1"))
    }

    func testRejectsEmptyBuildIdentifier() {
        XCTAssertNil(SemanticVersion("1.0.0+"))
        XCTAssertNil(SemanticVersion("1.0.0+a..b"))
    }

    func testRejectsNegativeComponents() {
        XCTAssertNil(SemanticVersion("-1.0.0"))
    }

    // MARK: - Throwing initializer

    func testThrowingInitProducesParsedVersion() throws {
        let version = try SemanticVersion(throwing: "2.3.4-rc.1")
        XCTAssertEqual(version.major, 2)
        XCTAssertEqual(version.prerelease, ["rc", "1"])
    }

    func testThrowingInitThrowsEmpty() {
        XCTAssertThrowsError(try SemanticVersion(throwing: "")) { error in
            XCTAssertEqual(error as? ParsingError, .empty)
        }
    }

    func testThrowingInitThrowsInvalidCore() {
        XCTAssertThrowsError(try SemanticVersion(throwing: "1.2")) { error in
            XCTAssertEqual(error as? ParsingError, .invalidCoreFormat("1.2"))
        }
    }

    func testThrowingInitThrowsInvalidNumeric() {
        XCTAssertThrowsError(try SemanticVersion(throwing: "1.x.3")) { error in
            XCTAssertEqual(error as? ParsingError, .invalidNumericIdentifier("x"))
        }
    }

    func testThrowingInitThrowsInvalidPrerelease() {
        XCTAssertThrowsError(try SemanticVersion(throwing: "1.0.0-beta_1")) { error in
            XCTAssertEqual(error as? ParsingError, .invalidPrereleaseIdentifier("beta_1"))
        }
    }

    func testParsingErrorHasDescription() {
        XCTAssertFalse(ParsingError.empty.description.isEmpty)
        XCTAssertTrue(ParsingError.invalidCoreFormat("1.2").description.contains("1.2"))
    }
}
