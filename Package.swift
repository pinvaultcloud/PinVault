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
            url: "https://github.com/pinvaultcloud/PinVault/releases/download/v3.1.0/PinVault.xcframework.zip",
            checksum: "795e48ada0465349a3fd4e5c54093037ca5c3e3556b0b0c9c123648de6412361"
        )
    ]
)
