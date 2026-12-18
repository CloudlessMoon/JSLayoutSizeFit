// swift-tools-version:6.4

import PackageDescription

let package = Package(
    name: "JSLayoutSizeFit",
    platforms: [
        .iOS(.v17),
        .macCatalyst(.v17),
    ],
    products: [
        .library(
            name: "JSLayoutSizeFit",
            targets: ["JSLayoutSizeFit"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/CloudlessMoon/JSCoreKit", .upToNextMinor(from: "3.0.0")),
    ],
    targets: [
        .target(
            name: "JSLayoutSizeFitObjC",
            dependencies: [
                .product(name: "JSCoreKit", package: "JSCoreKit"),
            ],
            path: "Sources/Core",
            cSettings: [
                // 公开头都在 include/JSLayoutSizeFit/ 下，消费方按 <JSLayoutSizeFit/名> 引用；自己的 .m 仍按平铺名引头，靠这条搜索路径找到
                .headerSearchPath("include/JSLayoutSizeFit"),
                // TableView/、CollectionView/ 下的 .m 用引号引 _Private/ 里的私有头，靠这条搜索路径找到
                .headerSearchPath("_Private")
            ]
        ),
        .target(
            name: "JSLayoutSizeFit",
            dependencies: [
                .target(name: "JSLayoutSizeFitObjC")
            ],
            path: "Sources/Swift"
        ),
    ],
    swiftLanguageModes: [.v5]
)
