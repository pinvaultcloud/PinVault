// swift-tools-version: 5.9

import PackageDescription

// PinVault for iOS, compiled. License: SDK-LICENSE.md
let package = Package(
    name: "PinVault",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "PinVault", targets: ["PinVault"])
    ],
    targets: [
        .binaryTarget(
            name: "PinVault",
            url: "https://github.com/pinvaultcloud/PinVault/releases/download/v3.2.0/PinVault.xcframework.zip",
            checksum: "6024fcfe4233fe23bfa40f41f42ab7f916782bfa1dc3bbadd11d71489312d3eb"
        )
    ]
)
