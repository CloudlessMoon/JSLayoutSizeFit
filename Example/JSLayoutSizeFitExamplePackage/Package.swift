// swift-tools-version:6.4
import PackageDescription

// 示例工程的壳包：把 Example 直接 import 的依赖收拢成一个静态产品，target 只链接它。
let package = Package(
    name: "JSLayoutSizeFitExamplePackage",
    platforms: [
        .iOS(.v17),
        .macCatalyst(.v17)
    ],
    products: [
        .library(name: "JSLayoutSizeFitExampleDeps", type: .static, targets: ["Default", "Debug"])
    ],
    dependencies: [
        .package(path: "../.."),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", .upToNextMinor(from: "0.65.1")),
        .package(url: "https://github.com/LookInsideApp/LookInside-Release.git", .upToNextMajor(from: "1.2.0"))
    ],
    targets: [
        .target(name: "Default", dependencies: [
            .product(name: "JSLayoutSizeFit", package: "JSLayoutSizeFit"),
            .product(name: "JSLayoutSizeFitTableView", package: "JSLayoutSizeFit"),
            .product(name: "JSLayoutSizeFitCollectionView", package: "JSLayoutSizeFit")
        ]),
        .target(
            name: "Debug",
            dependencies: [
                .product(name: "LookInsideServer", package: "LookInside-Release")
            ],
            plugins: [
                .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")
            ]
        )
    ]
)
