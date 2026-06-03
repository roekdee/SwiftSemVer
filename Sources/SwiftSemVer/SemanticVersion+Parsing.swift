extension SemanticVersion {

    /// Creates a semantic version by parsing a string, returning `nil` on failure.
    ///
    /// ```swift
    /// SemanticVersion("1.2.3")          // 1.2.3
    /// SemanticVersion("1.2.3-rc.1+001") // 1.2.3-rc.1+001
    /// SemanticVersion("1.2")            // nil
    /// ```
    ///
    /// - Parameter string: The version string to parse.
    public init?(_ string: String) {
        guard let version = try? SemanticVersion(throwing: string) else {
            return nil
        }
        self = version
    }

    /// Creates a semantic version by parsing a string, throwing a
    /// ``ParsingError`` that describes why parsing failed.
    ///
    /// - Parameter string: The version string to parse.
    /// - Throws: ``ParsingError`` if the string is not a valid SemVer 2.0.0 string.
    public init(throwing string: String) throws {
        let trimmed = String(string.drop(while: \.isWhitespace).reversed().drop(while: \.isWhitespace).reversed())
        guard !trimmed.isEmpty else {
            throw ParsingError.empty
        }

        // Split off build metadata (after the first '+').
        let buildSplit = trimmed.split(separator: "+", maxSplits: 1, omittingEmptySubsequences: false)
        let beforeBuild = String(buildSplit[0])
        let buildString = buildSplit.count > 1 ? String(buildSplit[1]) : nil

        // Split off prerelease (after the first '-').
        let prereleaseSplit = beforeBuild.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        let coreString = String(prereleaseSplit[0])
        let prereleaseString = prereleaseSplit.count > 1 ? String(prereleaseSplit[1]) : nil

        let (major, minor, patch) = try Self.parseCore(coreString)
        let prerelease = try Self.parsePrerelease(prereleaseString)
        let build = try Self.parseBuild(buildString)

        self.init(
            major: major,
            minor: minor,
            patch: patch,
            prerelease: prerelease,
            build: build
        )
    }

    // MARK: - Component parsing

    private static func parseCore(_ core: String) throws -> (Int, Int, Int) {
        let parts = core.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3 else {
            throw ParsingError.invalidCoreFormat(core)
        }
        let major = try parseNumericIdentifier(String(parts[0]))
        let minor = try parseNumericIdentifier(String(parts[1]))
        let patch = try parseNumericIdentifier(String(parts[2]))
        return (major, minor, patch)
    }

    private static func parseNumericIdentifier(_ value: String) throws -> Int {
        guard isValidNumeric(value), let number = Int(value) else {
            throw ParsingError.invalidNumericIdentifier(value)
        }
        return number
    }

    private static func parsePrerelease(_ string: String?) throws -> [String] {
        guard let string else { return [] }
        let identifiers = string.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        for identifier in identifiers {
            guard isValidPrereleaseIdentifier(identifier) else {
                throw ParsingError.invalidPrereleaseIdentifier(identifier)
            }
        }
        return identifiers
    }

    private static func parseBuild(_ string: String?) throws -> [String] {
        guard let string else { return [] }
        let identifiers = string.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        for identifier in identifiers {
            guard isValidBuildIdentifier(identifier) else {
                throw ParsingError.invalidBuildIdentifier(identifier)
            }
        }
        return identifiers
    }

    // MARK: - Validation helpers

    /// A non-negative integer with no leading zeros (a single `0` is allowed).
    private static func isValidNumeric(_ value: String) -> Bool {
        guard !value.isEmpty, value.allSatisfy(\.isASCIIDigit) else { return false }
        if value.count > 1 && value.first == "0" { return false }
        return true
    }

    /// A prerelease identifier is alphanumeric (with hyphens). Purely numeric
    /// identifiers must not have leading zeros.
    private static func isValidPrereleaseIdentifier(_ value: String) -> Bool {
        guard !value.isEmpty, value.allSatisfy(\.isAllowedIdentifierCharacter) else {
            return false
        }
        if value.allSatisfy(\.isASCIIDigit) {
            return isValidNumeric(value)
        }
        return true
    }

    /// A build identifier is alphanumeric (with hyphens). Leading zeros are
    /// permitted because build metadata never carries numeric semantics.
    private static func isValidBuildIdentifier(_ value: String) -> Bool {
        !value.isEmpty && value.allSatisfy(\.isAllowedIdentifierCharacter)
    }
}

private extension Character {
    var isASCIIDigit: Bool {
        isASCII && isNumber
    }

    var isAllowedIdentifierCharacter: Bool {
        guard isASCII else { return false }
        return isLetter || isNumber || self == "-"
    }
}
