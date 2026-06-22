// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "PalmierLite",
    platforms: [.macOS(.v10_15)],
    targets: [
        .executableTarget(
            name: "PalmierLite",
            path: "Sources/PalmierLite"
        )
    ]
)
