// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WallpaperApp",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "WallpaperApp", targets: ["WallpaperApp"])
    ],
    targets: [
        .target(
            name: "WallpaperApp",
            path: "WallpaperApp",
            resources: [.process("Resources")]
        )
    ]
)
EOF
echo done