// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RockchipDDRTestUtility",
    platforms: [
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "DDRCore",
            targets: ["DDRCore"]
        ),
        .library(
            name: "DDRUSB",
            targets: ["DDRUSB"]
        ),
        .executable(
            name: "RockchipDDRTestUtilityCLI",
            targets: ["RockchipDDRTestUtilityCLI"]
        ),
    ],
    targets: [
        .systemLibrary(
            name: "CLibusb",
            path: "Sources/CLibusb",
            pkgConfig: "libusb-1.0",
            providers: [
                .brew(["libusb"]),
                .apt(["libusb-1.0-0-dev"]),
            ]
        ),
        .target(
            name: "DDRCore"
        ),
        .target(
            name: "DDRUSB",
            dependencies: [
                "DDRCore",
                "CLibusb",
            ]
        ),
        .target(
            name: "CDDRBlob",
            cSettings: [.headerSearchPath(".")],
            linkerSettings: [.linkedLibrary("lzma", .when(platforms: [.linux]))]
        ),
        .executableTarget(
            name: "RockchipDDRTestUtilityCLI",
            dependencies: ["DDRCore", "DDRUSB", "CDDRBlob"]
        ),
        .testTarget(
            name: "DDRCoreTests",
            dependencies: ["DDRCore", "DDRUSB"],
            exclude: ["Fixtures"] // Read directly relative to #filePath.
        ),
        // The CLI's machine contract (exit codes, errorCode enum, argv parsing,
        // JSON shape) is what automation depends on, and it had no tests at all.
        // Depending on the executable target directly avoids splitting a library
        // out of it just to make it reachable.
        .testTarget(
            name: "CLIContractTests",
            dependencies: ["RockchipDDRTestUtilityCLI", "DDRCore", "DDRUSB"]
        ),
    ]
)

#if os(macOS)
package.products.append(.executable(name: "RockchipDDRTestUtility", targets: ["RockchipDDRTestUtility"]))
package.targets += [
    .executableTarget(
        name: "RockchipDDRTestUtility",
        dependencies: [
            "DDRCore",
            "DDRUSB",
        ],
        path: "Sources/RockchipDDRTestUtility"
    ),
    // The GUI's step pipeline: which card an engine log entry lands on, and
    // what happens when one goes missing. Reachable the same way the CLI's
    // contract tests are — by depending on the app target directly.
    .testTarget(
        name: "GUITests",
        dependencies: ["RockchipDDRTestUtility", "DDRCore", "DDRUSB"]
    ),
]
#endif
