import Foundation
import PVControllerFocus
import PVInterfaceStyles
import Testing

@Test func persistedStylesKeepTheirSpellingAndOrder() {
    let keys = ["classic", "afterglow", "workbench", "bubble2000", "walnut76", "studioRGB",
                "atomicViolet", "aquaGT", "woodgrain", "win31", "win98", "starship", "aqua", "nextstep", "platinum"]
    #expect(InterfaceStyle.allCases.map(\.rawValue) == keys)
    #expect(InterfaceStyle(storedValue: nil) == .classic)
    #expect(InterfaceStyle(storedValue: "unknown") == .classic)
    #expect(InterfaceStyle.classic.title(classic: "Klassisch") == "Klassisch")
    #expect(InterfaceStyle.classic.consoleID == nil)
    for key in keys.dropFirst() {
        #expect(InterfaceStyle(storedValue: key).consoleID == key.lowercased())
    }
}

@Test @MainActor func coveredViewsReleaseOnlyTheirOwnFocus() async {
    let focus = ControllerFocusCoordinator.shared
    let library = UUID()
    let sheet = UUID()
    let overlay = UUID()
    focus.push(library)
    focus.push(sheet)
    focus.push(overlay)
    focus.pop(sheet)
    #expect(focus.isActive(overlay))
    let visible = await Task.detached { ControllerFocusCoordinator.isActiveScope(overlay) }.value
    #expect(visible)
    focus.push(library)
    focus.pop(library)
    #expect(focus.activeScope == overlay)
    focus.pop(overlay)
    #expect(focus.activeScope == nil)
    #expect(!ControllerFocusCoordinator.isActiveScope(overlay))
}
