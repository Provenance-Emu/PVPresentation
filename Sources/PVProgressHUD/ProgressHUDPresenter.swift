// Part of PVPresentation. See LICENSE.md.

import SwiftUI

#if canImport(UIKit)
import UIKit
/// The view type a HUD is shown in: `UIView` with UIKit, `NSView` with AppKit.
public typealias ProgressHUDHostView = UIView
#elseif canImport(AppKit)
import AppKit
/// The view type a HUD is shown in: `UIView` with UIKit, `NSView` with AppKit.
public typealias ProgressHUDHostView = NSView
#endif

#if canImport(UIKit) || canImport(AppKit)

@MainActor
private final class ProgressHUDModel: ObservableObject {
    @Published var content: ProgressHUDContent
    @Published var style: ProgressHUDStyle?
    @Published var isVisible = false
    let blocksInteraction: Bool

    init(content: ProgressHUDContent, style: ProgressHUDStyle?, blocksInteraction: Bool) {
        self.content = content
        self.style = style
        self.blocksInteraction = blocksInteraction
    }
}

private struct ProgressHUDHostedView: View {
    @ObservedObject var model: ProgressHUDModel

    var body: some View {
        ProgressHUDOverlay(content: model.content, blocksInteraction: model.blocksInteraction)
            .progressHUDStyle(model.style)
            .opacity(model.isVisible ? 1 : 0)
    }
}

/// Shows a progress HUD over a UIKit or AppKit view, for code that is not SwiftUI.
///
///     let hud = ProgressHUDPresenter.show(in: view, title: "Creating ZIP")
///     hud.progress = 0.5
///     hud.hide()
@MainActor
public final class ProgressHUDPresenter {
    private let model: ProgressHUDModel
    private var overlay: ProgressHUDHostView?
    private var hideTask: Task<Void, Never>?

    #if canImport(UIKit)
    private var hosting: UIHostingController<ProgressHUDHostedView>?
    #endif

    public var title: String? {
        get { model.content.title }
        set { model.content.title = newValue }
    }

    public var detail: String? {
        get { model.content.detail }
        set { model.content.detail = newValue }
    }

    /// `nil` shows a spinner; 0...1 shows a bar.
    public var progress: Double? {
        get { model.content.progress }
        set { model.content.progress = newValue }
    }

    /// A style for this HUD alone, or `nil` to follow `ProgressHUDTheme`.
    public var style: ProgressHUDStyle? {
        get { model.style }
        set { model.style = newValue }
    }

    /// True from `show` until `hide` has removed the HUD.
    public var isShown: Bool { overlay?.superview != nil }

    private init(model: ProgressHUDModel) {
        self.model = model
    }

    /// Covers `view` with a HUD and returns the handle that updates and hides it.
    /// - Parameters:
    ///   - style: A style for this HUD alone. Leave `nil` to follow `ProgressHUDTheme`.
    ///   - blocksInteraction: `false` lets touches reach the views underneath.
    @discardableResult
    public static func show(
        in view: ProgressHUDHostView,
        title: String? = nil,
        detail: String? = nil,
        progress: Double? = nil,
        style: ProgressHUDStyle? = nil,
        blocksInteraction: Bool = true,
        animated: Bool = true
    ) -> ProgressHUDPresenter {
        let model = ProgressHUDModel(
            content: ProgressHUDContent(title: title, detail: detail, progress: progress),
            style: style,
            blocksInteraction: blocksInteraction
        )
        let presenter = ProgressHUDPresenter(model: model)
        presenter.attach(to: view)
        if animated {
            withAnimation(.easeInOut(duration: ProgressHUDMetrics.fadeDuration)) { model.isVisible = true }
        } else {
            model.isVisible = true
        }
        return presenter
    }

    /// Fades the HUD out and removes it. Safe to call more than once, and the handle may be released straight after.
    public func hide(animated: Bool = true, afterDelay delay: TimeInterval = 0) {
        guard hideTask == nil, overlay != nil else { return }
        if !animated, delay <= 0 {
            detach()
            return
        }
        // The task keeps the presenter alive until the overlay is gone, so a caller may drop its handle after `hide`.
        hideTask = Task {
            if delay > 0 {
                try? await Task.sleep(for: .seconds(delay))
            }
            if animated {
                withAnimation(.easeInOut(duration: ProgressHUDMetrics.fadeDuration)) { self.model.isVisible = false }
                try? await Task.sleep(for: .seconds(ProgressHUDMetrics.fadeDuration))
            }
            self.detach()
        }
    }

    private func attach(to view: ProgressHUDHostView) {
        let root = ProgressHUDHostedView(model: model)
        #if canImport(UIKit)
        let hosting = UIHostingController(rootView: root)
        hosting.view.backgroundColor = .clear
        hosting.view.isUserInteractionEnabled = model.blocksInteraction
        hosting.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.hosting = hosting
        let overlay: UIView = hosting.view
        #else
        let overlay = ProgressHUDPassthroughHostingView(rootView: root)
        overlay.blocksInteraction = model.blocksInteraction
        overlay.autoresizingMask = [.width, .height]
        #endif
        overlay.frame = view.bounds
        view.addSubview(overlay)
        self.overlay = overlay
    }

    private func detach() {
        hideTask = nil
        overlay?.removeFromSuperview()
        overlay = nil
        #if canImport(UIKit)
        hosting = nil
        #endif
    }
}

#if !canImport(UIKit)
private final class ProgressHUDPassthroughHostingView<Content: View>: NSHostingView<Content> {
    var blocksInteraction = true

    override func hitTest(_ point: NSPoint) -> NSView? {
        blocksInteraction ? super.hitTest(point) : nil
    }
}
#endif

#endif
