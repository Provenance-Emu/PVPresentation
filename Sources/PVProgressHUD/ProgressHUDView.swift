// Part of PVPresentation. See LICENSE.md.

import SwiftUI

/// What a HUD says. `progress` of `nil` shows a spinner; a value shows a bar.
public struct ProgressHUDContent: Sendable, Equatable {
    public var title: String?
    public var detail: String?
    public var progress: Double?

    public init(title: String? = nil, detail: String? = nil, progress: Double? = nil) {
        self.title = title
        self.detail = detail
        self.progress = progress
    }

    /// `progress` limited to 0...1, or `nil` for a spinner. A value that is not a number counts as 0.
    public var fraction: Double? {
        guard let progress else { return nil }
        guard progress.isFinite else { return progress == .infinity ? 1 : 0 }
        return min(max(progress, 0), 1)
    }
}

/// The HUD panel on its own, without a scrim. Styled by `progressHUDStyle(_:)`, else by `ProgressHUDTheme`.
public struct ProgressHUDView: View {
    private let content: ProgressHUDContent

    @Environment(\.progressHUDStyle) private var explicitStyle
    @ObservedObject private var theme = ProgressHUDTheme.shared

    public init(_ content: ProgressHUDContent) {
        self.content = content
    }

    public init(title: String? = nil, detail: String? = nil, progress: Double? = nil) {
        self.init(ProgressHUDContent(title: title, detail: detail, progress: progress))
    }

    private var style: ProgressHUDStyle { explicitStyle ?? theme.style }

    public var body: some View {
        let style = style
        let scale = ProgressHUDMetrics.scale
        let shape = RoundedRectangle(cornerRadius: style.cornerRadius * scale, style: .continuous)
        VStack(spacing: ProgressHUDMetrics.spacing * scale) {
            if let fraction = content.fraction {
                ProgressHUDBar(fraction: fraction, tint: style.tint, track: style.track)
                    .frame(height: ProgressHUDMetrics.barHeight * scale)
            } else {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(style.tint)
                    .scaleEffect(ProgressHUDMetrics.spinnerScale)
                    .padding(.vertical, 4 * scale)
            }
            if let title = content.title, !title.isEmpty {
                Text(verbatim: title)
                    .font(style.titleFont)
                    .foregroundStyle(style.title)
            }
            if let detail = content.detail, !detail.isEmpty {
                Text(verbatim: detail)
                    .font(style.detailFont)
                    .foregroundStyle(style.detail)
            }
        }
        .multilineTextAlignment(.center)
        .padding(ProgressHUDMetrics.panelPadding * scale)
        .frame(minWidth: ProgressHUDMetrics.minPanelWidth * scale, maxWidth: ProgressHUDMetrics.maxPanelWidth * scale)
        .fixedSize(horizontal: false, vertical: true)
        .background(style.panel, in: shape)
        .overlay(shape.strokeBorder(style.border, lineWidth: style.borderWidth))
        .shadow(
            color: style.glow?.opacity(ProgressHUDMetrics.glowOpacity) ?? Color.black.opacity(ProgressHUDMetrics.shadowOpacity),
            radius: style.glow == nil ? ProgressHUDMetrics.shadowRadius : ProgressHUDMetrics.glowRadius
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: [content.title, content.detail].compactMap { $0 }.joined(separator: ", ")))
        .accessibilityValue(content.fraction.map { Text($0, format: .percent.precision(.fractionLength(0))) } ?? Text(verbatim: ""))
        .accessibilityAddTraits(.updatesFrequently)
    }
}

private struct ProgressHUDBar: View {
    let fraction: Double
    let tint: Color
    let track: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(tint)
                    .frame(width: max(proxy.size.height, proxy.size.width * fraction))
            }
        }
        .animation(.easeOut(duration: ProgressHUDMetrics.fadeDuration), value: fraction)
    }
}

/// The panel centred over a scrim that fills the space it is given.
struct ProgressHUDOverlay: View {
    let content: ProgressHUDContent
    let blocksInteraction: Bool

    @Environment(\.progressHUDStyle) private var explicitStyle
    @ObservedObject private var theme = ProgressHUDTheme.shared

    var body: some View {
        ZStack {
            (explicitStyle ?? theme.style).scrim
                .ignoresSafeArea()
            ProgressHUDView(content)
                .padding()
        }
        .allowsHitTesting(blocksInteraction)
    }
}

private struct ProgressHUDStyleKey: EnvironmentKey {
    static let defaultValue: ProgressHUDStyle? = nil
}

extension EnvironmentValues {
    /// A style set for this part of the view tree, or `nil` to use `ProgressHUDTheme`.
    public var progressHUDStyle: ProgressHUDStyle? {
        get { self[ProgressHUDStyleKey.self] }
        set { self[ProgressHUDStyleKey.self] = newValue }
    }
}

extension View {
    /// Styles the progress HUDs inside this view, in place of the app-wide `ProgressHUDTheme`.
    public func progressHUDStyle(_ style: ProgressHUDStyle?) -> some View {
        environment(\.progressHUDStyle, style)
    }

    /// Covers this view with a progress HUD while `isPresented` is true.
    /// - Parameter blocksInteraction: `false` lets touches reach the view underneath.
    public func progressHUD(
        isPresented: Bool,
        title: String? = nil,
        detail: String? = nil,
        progress: Double? = nil,
        blocksInteraction: Bool = true
    ) -> some View {
        overlay {
            if isPresented {
                ProgressHUDOverlay(
                    content: ProgressHUDContent(title: title, detail: detail, progress: progress),
                    blocksInteraction: blocksInteraction
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: ProgressHUDMetrics.fadeDuration), value: isPresented)
    }
}
