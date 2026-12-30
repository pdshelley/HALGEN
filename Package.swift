// swift-tools-version:5.9
//
//  Package.swift
//  HALGEN
//
//  Created by Paul Shelley on 12/30/2026.
//

import PackageDescription

let package = Package(
    name: "HALGEN",
    platforms: [.macOS("13.3")],
    products: [
        .library(name: "SwiftAVRGenerator", targets: ["SwiftAVRGenerator"]),
        .executable(name: "halgen", targets: ["halgen"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax", exact: "602.0.0"),
        .package(url: "https://github.com/CoreOffice/XMLCoder.git", exact: "0.18.0")
    ],
    targets: [
        .target(
            name: "SwiftAVRGenerator",
            dependencies: [
                .product(name: "XMLCoder", package: "XMLCoder"),
                .product(name: "SwiftBasicFormat", package: "swift-syntax"),
                .product(name: "SwiftOperators", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftParserDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax")
            ],
            path: "SwiftAVRGenerator",
            exclude: ["CLI"]
        ),
        .executableTarget(
            name: "halgen",
            dependencies: ["SwiftAVRGenerator"],
            path: "SwiftAVRGenerator/CLI"
        ),
        .testTarget(
            name: "SwiftAVRGeneratorTests",
            dependencies: [
                "SwiftAVRGenerator",
                .product(name: "XMLCoder", package: "XMLCoder")
            ],
            path: "SwiftAVRGeneratorTests"
        )
    ],
    swiftLanguageVersions: [.v5]
)
