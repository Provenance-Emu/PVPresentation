# PVPresentation

Three SwiftPM products for emulator app interfaces. They have no external dependencies.

- PVInterfaceStyles defines the picker order, display names and persisted style identifiers. The app supplies its localized Classic title, storage key and SkinKit palette.
- PVControllerFocus coordinates app navigation when sheets cover other surfaces. Game input stays in the host.
- PVLoadingViews animates images supplied by the host. Assets, colors and localized messages remain in the app.

PVInterfaceStyles comes from Provenance at 8a7617a893 and follows LICENSE.md. The controller and loading modules derive from the public iCube sources at 3e5b569e38 and follow GPL-2.0-or-later. See the accompanying license and file headers.

The 1.0.0 package uses the three checksummed XCFrameworks. Set PV_BUILD_FROM_SOURCE=1 for development and tests. Set PV_XCFRAMEWORK_BUILD=1 for dynamic archive schemes.
