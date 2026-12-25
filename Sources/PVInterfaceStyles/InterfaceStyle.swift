// Derived from Provenance. See LICENSE.md.

/// Stable app preferences in picker order. The host owns localization and storage.
@frozen public enum InterfaceStyle: String, CaseIterable, Sendable {
    case classic, afterglow, workbench, bubble2000, walnut76, studioRGB, atomicViolet, aquaGT
    case woodgrain, win31, win98, starship, aqua, nextstep, platinum

    public init(storedValue: String?) {
        self = storedValue.flatMap(Self.init(rawValue:)) ?? .classic
    }

    /// SkinKit uses lowercase identifiers. Existing defaults use mixed case.
    public var consoleID: String? { self == .classic ? nil : rawValue.lowercased() }

    public func title(classic: @autoclosure () -> String) -> String {
        switch self {
        case .classic: classic()
        case .afterglow: "Afterglow"
        case .workbench: "Workbench"
        case .bubble2000: "Bubble 2000"
        case .walnut76: "Walnut 76"
        case .studioRGB: "Studio RGB"
        case .atomicViolet: "Atomic Violet"
        case .aquaGT: "Aqua GT"
        case .woodgrain: "Woodgrain"
        case .win31: "Program Manager 3.1"
        case .win98: "Desktop 95/98"
        case .starship: "Enterprise Console"
        case .aqua: "Aqua Desktop"
        case .nextstep: "NeXT Desktop"
        case .platinum: "Platinum 8/9"
        }
    }
}
