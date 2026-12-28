# PVPresentation

Four SwiftPM products for emulator app interfaces. They have no external dependencies.

- PVInterfaceStyles defines the picker order, display names and persisted style identifiers. The app supplies its localized Classic title, storage key and SkinKit palette.
- PVControllerFocus coordinates app navigation when sheets cover other surfaces. Game input stays in the host.
- PVLoadingViews animates images supplied by the host. Assets, colors and localized messages remain in the app.
- PVProgressHUD shows a spinner or progress bar with a title and detail line, in SwiftUI (`progressHUD(isPresented:)`) or over a UIKit or AppKit view (`ProgressHUDPresenter.show(in:)`). The app registers its theme engine once with `ProgressHUDTheme.shared.setProvider` and calls `themeDidChange()` when the theme changes.

PVInterfaceStyles comes from Provenance at 8a7617a893 and follows LICENSE.md. The controller and loading modules derive from the public iCube sources at 3e5b569e38 and follow GPL-2.0-or-later. See the accompanying license and file headers.

The 1.0.0 package uses the three checksummed XCFrameworks. PVProgressHUD builds from source until it has one. Set PV_BUILD_FROM_SOURCE=1 for development and tests. Set PV_XCFRAMEWORK_BUILD=1 for dynamic archive schemes.
