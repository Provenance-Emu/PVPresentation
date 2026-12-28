import PVProgressHUD
import SwiftUI
import Testing

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@Test func progressIsLimitedToTheBar() {
    #expect(ProgressHUDContent().fraction == nil)
    #expect(ProgressHUDContent(progress: 0.25).fraction == 0.25)
    #expect(ProgressHUDContent(progress: -1).fraction == 0)
    #expect(ProgressHUDContent(progress: 7).fraction == 1)
    #expect(ProgressHUDContent(progress: .nan).fraction == 0)
    #expect(ProgressHUDContent(progress: .infinity).fraction == 1)
    #expect(ProgressHUDContent(progress: -.infinity).fraction == 0)
}

@Test func trackDefaultsToAFadedTint() {
    let plain = ProgressHUDStyle(panel: .black, title: .white, detail: .gray, tint: .red)
    #expect(plain.track == Color.red.opacity(0.25))
    let custom = ProgressHUDStyle(panel: .black, title: .white, detail: .gray, tint: .red, track: .blue)
    #expect(custom.track == .blue)
}

@Test @MainActor func themeEngineSuppliesTheStyleAndAnnouncesChanges() {
    let theme = ProgressHUDTheme.shared
    let engine = FakeThemeEngine()
    var announcements = 0
    let observer = theme.objectWillChange.sink { announcements += 1 }
    defer {
        observer.cancel()
        theme.setProvider { .standard }
    }

    theme.setProvider { ProgressHUDStyle(panel: .black, title: .white, detail: .gray, tint: engine.accent) }
    #expect(theme.style.tint == .orange)
    #expect(announcements == 1)

    engine.accent = .purple
    theme.themeDidChange()
    #expect(theme.style.tint == .purple)
    #expect(announcements == 2)
}

@Test @MainActor func presenterCoversTheViewAndRemovesItself() async throws {
    let host = ProgressHUDHostView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    let hud = ProgressHUDPresenter.show(in: host, title: "Creating ZIP", detail: "Please wait", animated: false)
    #expect(hud.isShown)
    #expect(host.subviews.count == 1)
    #expect(host.subviews.first?.frame == host.bounds)

    hud.progress = 0.5
    hud.title = "Halfway"
    #expect(hud.progress == 0.5)
    #expect(hud.title == "Halfway")

    hud.hide(animated: false)
    #expect(!hud.isShown)
    #expect(host.subviews.isEmpty)
    hud.hide(animated: false)

    let delayed = ProgressHUDPresenter.show(in: host, animated: false)
    delayed.hide(animated: true, afterDelay: 0.05)
    delayed.hide()
    #expect(delayed.isShown)
    try await Task.sleep(for: .seconds(0.6))
    #expect(!delayed.isShown)
    #expect(host.subviews.isEmpty)
}

@Test @MainActor func hudStillLeavesAfterItsHandleIsReleased() async throws {
    let host = ProgressHUDHostView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    weak var released: ProgressHUDPresenter?
    do {
        let hud = ProgressHUDPresenter.show(in: host, animated: false)
        released = hud
        hud.hide(animated: true, afterDelay: 0.05)
    }
    #expect(host.subviews.count == 1)
    try await Task.sleep(for: .seconds(0.6))
    #expect(host.subviews.isEmpty)
    #expect(released == nil)
}

@MainActor private final class FakeThemeEngine {
    var accent = Color.orange
}
