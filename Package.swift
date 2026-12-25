// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PVPresentation",
    platforms: [.iOS(.v17), .tvOS(.v17), .macOS(.v14), .macCatalyst(.v17), .visionOS(.v1)],
    products: [
        .library(name: "PVInterfaceStyles", targets: ["PVInterfaceStyles"]),
        .library(name: "PVControllerFocus", targets: ["PVControllerFocus"]),
        .library(name: "PVLoadingViews", targets: ["PVLoadingViews"])
    ],
    targets: [
        .target(name: "PVInterfaceStyles"),
        .target(name: "PVControllerFocus"),
        .target(name: "PVLoadingViews"),
        .testTarget(name: "PVPresentationTests", dependencies: ["PVInterfaceStyles", "PVControllerFocus"])
    ]
)
