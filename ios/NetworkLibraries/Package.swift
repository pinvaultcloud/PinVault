// swift-tools-version: 6.0
//
// Alamofire and Kingfisher over PinVault's pin check. Copy the source files into your app (README.md says which): the
// PinVault library itself depends on neither of them. This package is here so that the files are known to compile.

import PackageDescription

let package = Package(
    name: "PinVaultNetworkLibraries",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "PinVaultAlamofire", targets: ["PinVaultAlamofire"]),
        .library(name: "PinVaultKingfisher", targets: ["PinVaultKingfisher"]),
    ],
    dependencies: [
        .package(url: "https://github.com/pinvaultcloud/PinVault", from: "3.2.0"),
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.10.0"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.0.0"),
    ],
    targets: [
        // Both files below use it: copy it together with either.
        .target(
            name: "PinVaultRecoveryGate",
            dependencies: [.product(name: "PinVault", package: "PinVault")]
        ),
        .target(
            name: "PinVaultAlamofire",
            dependencies: [.product(name: "PinVault", package: "PinVault"), "PinVaultRecoveryGate", "Alamofire"]
        ),
        .target(
            name: "PinVaultKingfisher",
            dependencies: [.product(name: "PinVault", package: "PinVault"), "PinVaultRecoveryGate", "Kingfisher"]
        ),
    ]
)
