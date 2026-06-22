// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "PalmierLite",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(
            name: "PalmierLite",
            path: "Sources/PalmierLite"
        )
    ]
)
