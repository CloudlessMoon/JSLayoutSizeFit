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
        .library(
            name: "JSLayoutSizeFitCore",
            targets: ["JSLayoutSizeFitCore"]
        ),
        .library(
            name: "JSLayoutSizeFitTableView",
            targets: ["JSLayoutSizeFitTableView"]
        ),
        .library(
            name: "JSLayoutSizeFitCollectionView",
            targets: ["JSLayoutSizeFitCollectionView"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/CloudlessMoon/JSCoreKit", .upToNextMajor(from: "3.1.00000")),
    ],
    targets: [
        .target(
            name: "JSLayoutSizeFit",
            dependencies: [
                .target(name: "JSLayoutSizeFitCore")
            ],
            path: "Sources/Umbrella"
        ),
        .target(
            name: "JSLayoutSizeFitCoreObjC",
            dependencies: [
                .product(name: "JSCoreKit", package: "JSCoreKit"),
            ],
            path: "Sources/Core",
            cSettings: [
                // 公开头都在 include/JSLayoutSizeFit/ 下，消费方按 <JSLayoutSizeFit/名> 引用；自己的 .m 仍按平铺名引头，靠这条搜索路径找到
                .headerSearchPath("include/JSLayoutSizeFit"),
                .headerSearchPath("_Private")
            ]
        ),
        .target(
            name: "JSLayoutSizeFitCore",
            dependencies: [
                .target(name: "JSLayoutSizeFitCoreObjC")
            ],
            path: "Sources/Swift/Core"
        ),
        .target(
            name: "JSLayoutSizeFitTableViewObjC",
            dependencies: [
                .target(name: "JSLayoutSizeFitCoreObjC"),
                .product(name: "JSCoreKit", package: "JSCoreKit"),
            ],
            path: "Sources/TableView",
            cSettings: [
                .headerSearchPath("../Core/include/JSLayoutSizeFit"),
                .headerSearchPath("../Core/_Private")
            ]
        ),
        .target(
            name: "JSLayoutSizeFitTableView",
            dependencies: [
                .target(name: "JSLayoutSizeFitCore"),
                .target(name: "JSLayoutSizeFitCoreObjC"),
                .target(name: "JSLayoutSizeFitTableViewObjC"),
            ],
            path: "Sources/Swift/TableView"
        ),
        .target(
            name: "JSLayoutSizeFitCollectionViewObjC",
            dependencies: [
                .target(name: "JSLayoutSizeFitCoreObjC"),
                .product(name: "JSCoreKit", package: "JSCoreKit"),
            ],
            path: "Sources/CollectionView",
            cSettings: [
                .headerSearchPath("../Core/include/JSLayoutSizeFit"),
                .headerSearchPath("../Core/_Private")
            ]
        ),
        .target(
            name: "JSLayoutSizeFitCollectionView",
            dependencies: [
                .target(name: "JSLayoutSizeFitCore"),
                .target(name: "JSLayoutSizeFitCoreObjC"),
                .target(name: "JSLayoutSizeFitCollectionViewObjC"),
            ],
            path: "Sources/Swift/CollectionView"
        ),
    ],
    swiftLanguageModes: [.v5]
)
