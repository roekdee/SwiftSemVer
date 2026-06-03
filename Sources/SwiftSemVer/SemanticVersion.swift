/// A value type representing a version number that conforms to the
/// [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) specification.
///
/// A semantic version is composed of three required numeric identifiers —
/// `major`, `minor`, and `patch` — plus two optional sections: a `prerelease`
/// label and `build` metadata.
///
/// ```swift
/// let version = SemanticVersion(major: 1, minor: 4, patch: 2)
/// let parsed = SemanticVersion("1.4.2-beta.1+exp.sha.5114f85")
/// ```
public struct SemanticVersion: Sendable {

    /// The major version. Incremented for incompatible API changes.
    public let major: Int

    /// The minor version. Incremented for backwards-compatible functionality.
    public let minor: Int

    /// The patch version. Incremented for backwards-compatible bug fixes.
    public let patch: Int

    /// The dot-separated prerelease identifiers (for example `["beta", "1"]`),
    /// or an empty array when the version is a normal release.
    public let prerelease: [String]

    /// The dot-separated build metadata identifiers. Build metadata is ignored
    /// when determining version precedence.
    public let build: [String]

    /// Creates a semantic version from its individual components.
    ///
    /// - Parameters:
    ///   - major: The major version. Must be non-negative.
    ///   - minor: The minor version. Must be non-negative.
    ///   - patch: The patch version. Must be non-negative.
    ///   - prerelease: The prerelease identifiers. Defaults to none.
    ///   - build: The build metadata identifiers. Defaults to none.
    public init(
        major: Int,
        minor: Int,
        patch: Int,
        prerelease: [String] = [],
        build: [String] = []
    ) {
        precondition(major >= 0, "major version must be non-negative")
        precondition(minor >= 0, "minor version must be non-negative")
        precondition(patch >= 0, "patch version must be non-negative")
        self.major = major
        self.minor = minor
        self.patch = patch
        self.prerelease = prerelease
        self.build = build
    }

    /// Whether this version carries prerelease identifiers.
    ///
    /// A prerelease version has lower precedence than the associated normal
    /// release (for example `1.0.0-alpha` < `1.0.0`).
    public var isPrerelease: Bool {
        !prerelease.isEmpty
    }
}
