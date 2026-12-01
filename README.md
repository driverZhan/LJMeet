# LJMeet — 二进制 SwiftPM 包

本目录是**独立的二进制 SPM 发布包**，与仓库根目录的源码 `Package.swift` 分开：一个 git tag 只能在仓库根暴露一个 `Package.swift`，源码构建和二进制分发不能共用。

## 消费者集成

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/<你的组织>/LJMeet-SPM.git", from: "1.0.9")
],
targets: [
    .appTarget(name: "YourApp", dependencies: [
        .product(name: "LJMeet", package: "LJMeet-SPM")
    ])
]
```

一个 `.product` 自动带来三样东西，不需要再单独声明 WebRTC 或系统 framework：

- `LJMeet.xcframework` — Swift + Objective-C 门面，module 名 `LJMeet`
- `WebRTC.xcframework` — Jitsi 官方 M155 构建（与 LJMeet 编译时同一版本）
- `LJMeet_LJMeet.bundle` — lib-jitsi-meet bundle + 7 个 shim，SwiftPM 拷进宿主 app

```swift
import LJMeet
```

```objc
#import <LJMeet/LJMeet-Swift.h>
```

系统 framework（UIKit、SwiftUI、AVFoundation、JavaScriptCore、ReplayKit、CoreMedia、Combine、Network 等）已由静态库里的 `LC_LINKER_OPTION` 自动链接；`binaryTarget` 不能写 `linkerSettings`，这里也不需要。

## 发布流程

1. 在**源码仓库**跑 `./Scripts/build-xcframework.sh`，产出 `dist/LJMeet.xcframework` 和 JS bundle。
2. 跑 `./Scripts/build-spm-release.sh`：把 xcframework 压成 zip、重算两个 checksum、同步 JS 资源到 `spm/Sources/LJMeetResources/`。
3. 把 zip 作为 attachment 上传到源码仓库的 release tag（默认 `1.0.9`，可用 `SPM_TAG` 覆盖）。
4. 把 `spm/` 目录推到独立的发布仓库（或专用分支），打同一个 tag。消费者从这个仓库解析 manifest。
5. 每次 SDK 代码或 WebRTC 版本变更后重跑 1–4；checksum 不匹配时 SwiftPM 会拒绝解析，避免悄悄用错二进制。

自定义发布地址：

```bash
SPM_TAG=1.1.0 \
SPM_RELEASE_REPO=https://github.com/your-org/Jitsi-meet-swift \
./Scripts/build-spm-release.sh
```

## 已知约束

- 二进制 swiftmodule 没有 `.swiftinterface`，宿主 Xcode/Swift 版本必须与打包时一致；否则用源码 SPM 或在目标工具链上重打包。
- WebRTC 用 Jitsi 官方 release 的完整 zip（约 240 MB，含 dSYM 和 macOS slice），首次解析需要下载；仓库内 `Frameworks/WebRTC.xcframework` 是裁剪后的 39 MB 验证副本，不作为发布 URL。
- JS 资源在预编译框架里的 `Bundle.module` 指向打包机路径，运行时由 `JSCEngineHost` 遍历宿主 `Bundle.main` 的 bundle 兜底查找；发布前必须确认 `dist/` 是用含该兜底的源码重新构建的。
