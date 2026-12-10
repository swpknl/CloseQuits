// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CloseQuits",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "CloseQuitsCore"),
        .executableTarget(name: "CloseQuits", dependencies: ["CloseQuitsCore"]),
        .testTarget(name: "CloseQuitsCoreTests", dependencies: ["CloseQuitsCore"]),
    ]
)
