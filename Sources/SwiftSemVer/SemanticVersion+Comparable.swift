extension SemanticVersion: Comparable, Hashable {

    /// Hashes the precedence-relevant components. Build metadata is excluded so
    /// that the hash stays consistent with ``==``.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(major)
        hasher.combine(minor)
        hasher.combine(patch)
        hasher.combine(prerelease)
    }


    /// Compares two versions for precedence according to the SemVer 2.0.0 spec.
    ///
    /// Precedence is determined by comparing `major`, `minor`, and `patch`
    /// numerically. When those are equal, a version with a prerelease has lower
    /// precedence than one without. Prerelease identifiers are compared field by
    /// field: numeric identifiers compare numerically, alphanumeric identifiers
    /// compare lexically in ASCII order, numeric always sorts below alphanumeric,
    /// and a larger set of fields wins when all preceding fields are equal.
    /// Build metadata is ignored.
    public static func < (lhs: SemanticVersion, rhs: SemanticVersion) -> Bool {
        if lhs.major != rhs.major { return lhs.major < rhs.major }
        if lhs.minor != rhs.minor { return lhs.minor < rhs.minor }
        if lhs.patch != rhs.patch { return lhs.patch < rhs.patch }
        return comparePrerelease(lhs.prerelease, rhs.prerelease) == .orderedAscending
    }

    /// Two versions are equal in precedence when their core and prerelease
    /// components match. Build metadata does not affect precedence.
    public static func == (lhs: SemanticVersion, rhs: SemanticVersion) -> Bool {
        lhs.major == rhs.major
            && lhs.minor == rhs.minor
            && lhs.patch == rhs.patch
            && lhs.prerelease == rhs.prerelease
    }

    private enum Order {
        case orderedAscending
        case orderedSame
        case orderedDescending
    }

    private static func comparePrerelease(_ lhs: [String], _ rhs: [String]) -> Order {
        // A release (no prerelease) has higher precedence than a prerelease.
        switch (lhs.isEmpty, rhs.isEmpty) {
        case (true, true): return .orderedSame
        case (true, false): return .orderedDescending
        case (false, true): return .orderedAscending
        case (false, false): break
        }

        for (left, right) in zip(lhs, rhs) {
            let result = compareIdentifier(left, right)
            if result != .orderedSame { return result }
        }

        // All shared identifiers equal — the longer list has higher precedence.
        if lhs.count == rhs.count { return .orderedSame }
        return lhs.count < rhs.count ? .orderedAscending : .orderedDescending
    }

    private static func compareIdentifier(_ lhs: String, _ rhs: String) -> Order {
        let lhsNumber = Int(lhs)
        let rhsNumber = Int(rhs)

        switch (lhsNumber, rhsNumber) {
        case let (l?, r?):
            if l == r { return .orderedSame }
            return l < r ? .orderedAscending : .orderedDescending
        case (.some, .none):
            // Numeric identifiers always have lower precedence than alphanumeric.
            return .orderedAscending
        case (.none, .some):
            return .orderedDescending
        case (.none, .none):
            if lhs == rhs { return .orderedSame }
            return lhs < rhs ? .orderedAscending : .orderedDescending
        }
    }
}
