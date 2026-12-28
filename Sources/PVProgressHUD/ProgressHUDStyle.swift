// Part of PVPresentation. See LICENSE.md.

import SwiftUI

/// The look of a progress HUD. The host fills it from its own theme engine.
public struct ProgressHUDStyle: Sendable {
    /// Dims the content behind the panel.
    public var scrim: Color
    /// The panel's fill.
    public var panel: Color
    /// The panel's outline. Use `borderWidth` 0 for none.
    public var border: Color
    public var borderWidth: CGFloat
    public var cornerRadius: CGFloat
    /// A soft glow around the panel, or `nil` for a plain drop shadow.
    public var glow: Color?
    public var title: Color
    public var detail: Color
    /// The spinner and the filled part of the progress bar.
    public var tint: Color
    /// The unfilled part of the progress bar.
    public var track: Color
    public var titleFont: Font
    public var detailFont: Font

    public init(
        scrim: Color = Color.black.opacity(0.45),
        panel: Color,
        border: Color = .clear,
        borderWidth: CGFloat = 0,
        cornerRadius: CGFloat = 16,
        glow: Color? = nil,
        title: Color,
        detail: Color,
        tint: Color,
        track: Color? = nil,
        titleFont: Font = .headline,
        detailFont: Font = .subheadline
    ) {
        self.scrim = scrim
        self.panel = panel
        self.border = border
        self.borderWidth = borderWidth
        self.cornerRadius = cornerRadius
        self.glow = glow
        self.title = title
        self.detail = detail
        self.tint = tint
        self.track = track ?? tint.opacity(ProgressHUDMetrics.defaultTrackOpacity)
        self.titleFont = titleFont
        self.detailFont = detailFont
    }

    /// A neutral dark panel for hosts that have not supplied a theme.
    public static let standard = ProgressHUDStyle(
        panel: Color(white: 0.14),
        title: .white,
        detail: Color(white: 0.75),
        tint: .white
    )
}

/// Supplies the style for every HUD that was not given one. Each app registers its theme engine once.
@MainActor
public final class ProgressHUDTheme: ObservableObject {
    public static let shared = ProgressHUDTheme()

    private var provider: @MainActor () -> ProgressHUDStyle = { .standard }

    /// The style from the registered theme engine, read each time a HUD draws.
    public var style: ProgressHUDStyle { provider() }

    /// Registers the app's theme engine. The closure runs on the main actor whenever a HUD draws.
    public func setProvider(_ provider: @escaping @MainActor () -> ProgressHUDStyle) {
        self.provider = provider
        themeDidChange()
    }

    /// Redraws visible HUDs. Call it when the app's theme changes.
    public func themeDidChange() {
        objectWillChange.send()
    }
}

enum ProgressHUDMetrics {
    static let defaultTrackOpacity: Double = 0.25
    static let panelPadding: CGFloat = 24
    static let spacing: CGFloat = 14
    static let minPanelWidth: CGFloat = 160
    static let maxPanelWidth: CGFloat = 320
    static let barHeight: CGFloat = 6
    static let spinnerScale: CGFloat = 1.4
    static let glowRadius: CGFloat = 12
    static let glowOpacity: Double = 0.6
    static let shadowRadius: CGFloat = 16
    static let shadowOpacity: Double = 0.35
    static let fadeDuration: TimeInterval = 0.2
    #if os(tvOS)
    static let scale: CGFloat = 1.6
    #else
    static let scale: CGFloat = 1
    #endif
}
