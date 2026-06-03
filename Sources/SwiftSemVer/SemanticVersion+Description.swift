extension SemanticVersion: CustomStringConvertible {

    /// The canonical SemVer string for this version, including prerelease and
    /// build sections when present.
    ///
    /// ```swift
    /// SemanticVersion(major: 1, minor: 2, patch: 3).description
    /// // "1.2.3"
    /// SemanticVersion("1.2.3-rc.1+build.5")?.description
    /// // "1.2.3-rc.1+build.5"
    /// ```
    public var description: String {
        var result = "\(major).\(minor).\(patch)"
        if !prerelease.isEmpty {
            result += "-" + prerelease.joined(separator: ".")
        }
        if !build.isEmpty {
            result += "+" + build.joined(separator: ".")
        }
        return result
    }
}

extension SemanticVersion: LosslessStringConvertible {
    // `init?(_ string:)` in SemanticVersion+Parsing.swift satisfies the
    // LosslessStringConvertible requirement, enabling round-trips through
    // `description`.
}
