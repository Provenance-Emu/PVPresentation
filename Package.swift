// swift-tools-version: 6.0
import Foundation
import PackageDescription

let building = ProcessInfo.processInfo.environment["PV_XCFRAMEWORK_BUILD"] != nil

let source = building || ProcessInfo.processInfo.environment["PV_BUILD_FROM_SOURCE"] != nil
let package = Package(
    name: "PVPresentation",
    platforms: [.iOS(.v17), .tvOS(.v17), .macOS(.v14), .macCatalyst(.v17), .visionOS(.v1)],
    products: [
        .library(name: "PVInterfaceStyles", type: building ? .dynamic : nil, targets: ["PVInterfaceStyles"]),
        .library(name: "PVControllerFocus", type: building ? .dynamic : nil, targets: ["PVControllerFocus"]),
        .library(name: "PVLoadingViews", type: building ? .dynamic : nil, targets: ["PVLoadingViews"]),
        .library(name: "PVProgressHUD", type: building ? .dynamic : nil, targets: ["PVProgressHUD"])
    ],
    targets: source ? [
        .target(name: "PVInterfaceStyles"),
        .target(name: "PVControllerFocus"),
        .target(name: "PVLoadingViews"),
        .target(name: "PVProgressHUD"),
        .testTarget(name: "PVPresentationTests", dependencies: ["PVInterfaceStyles", "PVControllerFocus", "PVProgressHUD"])
    ] : [
        // No XCFramework has been published for PVProgressHUD yet, so it builds from source.
        .target(name: "PVProgressHUD"),
        .binaryTarget(
            name: "PVControllerFocus",
            url: "https://github.com/Provenance-Emu/PVPresentation/releases/download/1.0.0/PVControllerFocus.xcframework.zip",
            checksum: "439273ee59b9769ffca72b2e327354551ac4ded429fdba15b3e05f02b9e4b15a"),
        .binaryTarget(
            name: "PVInterfaceStyles",
            url: "https://github.com/Provenance-Emu/PVPresentation/releases/download/1.0.0/PVInterfaceStyles.xcframework.zip",
            checksum: "53cecc1f238bda71e477c243b57b33e1b9cb6ed2da2954a510c9700a9bb52fcf"),
        .binaryTarget(
            name: "PVLoadingViews",
            url: "https://github.com/Provenance-Emu/PVPresentation/releases/download/1.0.0/PVLoadingViews.xcframework.zip",
            checksum: "a02abcac923c23a3a9d997b78a9caa3095a64668fd1bc211c2eee0acb05809fc")
    ]
)
