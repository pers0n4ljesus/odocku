// swift-tools-version: 6.2
import PackageDescription

// Dependency direction (never import upward):
// OdockuFeatures → OdockuDesign, OdockuSystem → OdockuCore
let package = Package(
    name: "OdockuKit",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "OdockuFeatures", targets: ["OdockuFeatures"]),
        .library(name: "OdockuSystem", targets: ["OdockuSystem"]) // also used by the DockGuard helper
    ],
    targets: [
        .target(name: "OdockuCore"),
        .target(name: "OdockuSystem", dependencies: ["OdockuCore"]),
        .target(name: "OdockuDesign", dependencies: ["OdockuCore"]),
        .target(name: "OdockuFeatures", dependencies: ["OdockuCore", "OdockuSystem", "OdockuDesign"]),
        .testTarget(name: "OdockuCoreTests", dependencies: ["OdockuCore"]),
    ],
    swiftLanguageModes: [.v6]
)
