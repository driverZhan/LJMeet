// swift-tools-version: 6.0
import PackageDescription

// Binary SPM distribution of LJMeet. This manifest is intentionally separate from the
// repository-root Package.swift (the source build): a git tag can only expose one
// Package.swift at the root, so publishing the binary package means tagging this `spm/`
// directory as its own repository/branch. `Scripts/build-spm-release.sh` refreshes the
// `checksum:` values below from the artifacts in `dist/` before each release.
//
// Consumers get three things from a single `.product(name: "LJMeet", package: "LJMeet")`:
//   * LJMeet.xcframework      - Swift + Objective-C façades (module `LJMeet`)
//   * WebRTC.xcframework      - Jitsi's official M155 build, fetched automatically
//   * LJMeet_LJMeet.bundle    - lib-jitsi-meet + shims, copied into the host app bundle
//
// System frameworks need no `linkerSettings`: the static library already carries
// LC_LINKER_OPTION entries for UIKit, SwiftUI, AVFoundation, JavaScriptCore, ReplayKit,
// CoreMedia, Combine, Network, WebRTC and the rest.

let webRTCVersion = "155.0.1"

let package = Package(
    name: "LJMeet",
    platforms: [.iOS("15.0")],
    products: [
        .library(name: "LJMeet", targets: ["LJMeet", "WebRTC", "LJMeetResources"])
    ],
    dependencies: [],
    targets: [
        .binaryTarget(
            name: "LJMeet",
            url: "https://github.com/driverZhan/Jitsi-meet-swift/releases/download/1.0.9/LJMeet.xcframework.zip",
            checksum: "61fc262b4e509288cc8b4f45f7d3b46d520da650ca4c823b80dbcb8af832013d"
        ),
        .binaryTarget(
            name: "WebRTC",
            url: "https://github.com/jitsi/webrtc/releases/download/v\(webRTCVersion)/WebRTC.xcframework.zip",
            checksum: "5189cc5864d917400174f5bcee3a62f27c55524a28bccec783575d5efbda2ae5"
        ),
        .target(
            name: "LJMeetResources",
            path: "Sources/LJMeetResources",
            resources: [.copy("LJMeet_LJMeet.bundle")],
            publicHeadersPath: "include"
        )
    ]
)
