// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to
// build this package.

import PackageDescription

let package = Package(
    name: "Io",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
        .tvOS(.v15),
        .watchOS(.v8),
        .visionOS(.v1),
        .macCatalyst(.v15),
    ],
    products: [
        // Products define the executables and libraries a package produces,
        // making them visible to other packages.
        .library(
            name: "Io",
            targets: ["Io"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module
        // or a test suite.
        // Targets can depend on other targets in this package and products from
        // dependencies.
        .target(
            name: "Io",
            dependencies: ["CIo"]
        ),
        .testTarget(
            name: "IoTests",
            dependencies: ["Io"],
            exclude: [
                "ethersjs-testcases/LICENSE.md",
            ],
            resources: [
                .process("ethersjs-testcases/hashes.json"),
            ]
        ),
        .target(
            name: "CIo",
            sources: [
                // FIPS202
                "./XKCP/lib/high/Keccak/FIPS202/SimpleFIPS202.c",
                "./XKCP/lib/high/Keccak/FIPS202/KeccakHash.c",

                // KeccakSponge
                "./XKCP/lib/high/Keccak/KeccakSponge.c",

                // K1600-compact
                "./XKCP/lib/low/KeccakP-1600/compact/KeccakP-1600-compact64.c",

                // Xoodoo-plain-ua
                "./XKCP/lib/low/Xoodoo/plain/Xoodoo-optimized.c",
                "./XKCP/lib/low/Xoodoo/plain/Xoodyak-full-blocks.c",
            ],
            // Needed headers:
            // KeccakHash.h
            // KeccakP-1600-SnP.h
            // KeccakSponge.h
            // SimpleFIPS202.h
            // SnP-Relaned.h
            // Xoodoo-SnP.h
            // Xoodoo.h
            // Xoodyak-parameters.h
            // align.h
            // brg_endian.h
            // config.h
            publicHeadersPath: "./extra",
            // optimized
            swiftSettings: [
                .unsafeFlags([
                    "-Xcc", "-fomit-frame-pointer",
                    "-Xcc", "-O2",
                    "-Xcc", "-g0",
                    "-Xcc", "-march=native",
                    "-Xcc", "-mtune=native",
                ]),
            ]
        ),
    ]
)
