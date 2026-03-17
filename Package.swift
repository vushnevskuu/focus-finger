// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FingerFocus",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "FingerFocus",
            path: "Sources/FingerFocus",
            exclude: ["Resources"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
