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
            url: "https://github.com/pinvaultcloud/PinVault/releases/download/v3.3.0/PinVault.xcframework.zip",
            checksum: "a6402a3b005cd6eed4c7f088daae4b3c8b097026d4249db837bb72e1c527e535"
        )
    ]
)
