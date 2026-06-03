extension SemanticVersion {

    /// The component of a semantic version that can be incremented.
    public enum Component: Sendable {
        case major
        case minor
        case patch
    }

    /// Returns a new version with the given component incremented.
    ///
    /// Bumping resets the lower-order components to zero and clears any
    /// prerelease and build metadata, matching conventional release behavior:
    ///
    /// ```swift
    /// SemanticVersion("1.4.2")!.bumping(.major) // 2.0.0
    /// SemanticVersion("1.4.2")!.bumping(.minor) // 1.5.0
    /// SemanticVersion("1.4.2")!.bumping(.patch) // 1.4.3
    /// ```
    ///
    /// - Parameter component: The component to increment.
    /// - Returns: A new ``SemanticVersion``.
    public func bumping(_ component: Component) -> SemanticVersion {
        switch component {
        case .major:
            return SemanticVersion(major: major + 1, minor: 0, patch: 0)
        case .minor:
            return SemanticVersion(major: major, minor: minor + 1, patch: 0)
        case .patch:
            return SemanticVersion(major: major, minor: minor, patch: patch + 1)
        }
    }

    /// Returns a new version with the major component incremented.
    public func bumpingMajor() -> SemanticVersion { bumping(.major) }

    /// Returns a new version with the minor component incremented.
    public func bumpingMinor() -> SemanticVersion { bumping(.minor) }

    /// Returns a new version with the patch component incremented.
    public func bumpingPatch() -> SemanticVersion { bumping(.patch) }

    /// Returns a copy of this version with the given prerelease identifiers,
    /// leaving the core version untouched and clearing build metadata.
    ///
    /// ```swift
    /// SemanticVersion("1.5.0")!.withPrerelease(["beta", "1"]) // 1.5.0-beta.1
    /// ```
    ///
    /// - Parameter identifiers: The prerelease identifiers to apply.
    /// - Returns: A new ``SemanticVersion``.
    public func withPrerelease(_ identifiers: [String]) -> SemanticVersion {
        SemanticVersion(major: major, minor: minor, patch: patch, prerelease: identifiers)
    }

    /// Returns a copy of this version with prerelease and build metadata removed.
    ///
    /// ```swift
    /// SemanticVersion("1.5.0-beta.1+exp")!.release() // 1.5.0
    /// ```
    public func release() -> SemanticVersion {
        SemanticVersion(major: major, minor: minor, patch: patch)
    }
}
