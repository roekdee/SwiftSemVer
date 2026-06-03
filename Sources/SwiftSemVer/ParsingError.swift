/// Errors thrown when a string cannot be parsed into a ``SemanticVersion``.
public enum ParsingError: Error, Equatable, CustomStringConvertible {

    /// The input string was empty or contained only whitespace.
    case empty

    /// The core version did not contain exactly three dot-separated parts
    /// (`major.minor.patch`).
    case invalidCoreFormat(String)

    /// A numeric identifier was missing, non-numeric, or had a leading zero.
    case invalidNumericIdentifier(String)

    /// A prerelease identifier was empty, contained illegal characters, or a
    /// numeric prerelease identifier had a leading zero.
    case invalidPrereleaseIdentifier(String)

    /// A build metadata identifier was empty or contained illegal characters.
    case invalidBuildIdentifier(String)

    public var description: String {
        switch self {
        case .empty:
            return "Version string is empty."
        case .invalidCoreFormat(let value):
            return "Invalid core version '\(value)': expected 'major.minor.patch'."
        case .invalidNumericIdentifier(let value):
            return "Invalid numeric identifier '\(value)': must be a non-negative integer without leading zeros."
        case .invalidPrereleaseIdentifier(let value):
            return "Invalid prerelease identifier '\(value)'."
        case .invalidBuildIdentifier(let value):
            return "Invalid build identifier '\(value)'."
        }
    }
}
