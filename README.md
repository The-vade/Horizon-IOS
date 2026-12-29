# Horizon iOS

An experimental iOS frontend and launcher for the Horizon Minecraft Java Edition engine.

> **Status: early scaffold.** This repository does not yet contain a working Minecraft client, renderer, authentication flow, or game downloader. The current SwiftUI app is a UI prototype and the Rust crate is an FFI boundary placeholder.

## Direction

- Native SwiftUI launcher and library UI.
- Horizon engine integration through a Rust/C ABI boundary.
- A configurable, Starling-inspired touch HUD (virtual stick, jump, crouch, interact).
- Minecraft version metadata and asset/library installation, without bundling Mojang game files.
- Resource-pack management for Java Edition ZIP packs.
- Microsoft account authentication; Ely.by support only after its current API and terms are reviewed.
- macOS GitHub Actions for Rust checks and iOS Simulator builds.

## Repository layout

- `ios/HorizonIOS/` — SwiftUI app prototype.
- `ios/HorizonIOS.xcodeproj/` — Xcode project.
- `engine-bridge/` — Rust library intended to become the native engine bridge.
- `.github/workflows/ios.yml` — CI for Rust tests and iOS Simulator compilation.

## Build locally

Requirements: macOS with Xcode, and Rust stable.

```sh
cargo test --manifest-path engine-bridge/Cargo.toml
xcodebuild -project ios/HorizonIOS.xcodeproj -scheme HorizonIOS \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

The CI workflow runs these checks on every push and pull request. It does not produce a signed, installable IPA. Device distribution requires signing assets and a valid provisioning profile configured as GitHub Actions secrets.

## Upstream and licensing

The engine target is [horizon-rust/horizon](https://github.com/horizon-rust/horizon). Its repository currently declares **GNU LGPL-3.0**. Before importing or modifying engine code, preserve its notices, include the applicable license text, document local changes, and meet the LGPL requirements for source distribution and relinking. Do not assume a separate Android fork's license overrides the upstream license.

No Minecraft assets, proprietary game binaries, or credentials belong in this repository. The launcher must obtain game files from authorized sources and require the user to authenticate with an account that owns Minecraft: Java Edition.

## Current milestone

Milestone 0: establish the native app shell, touch-HUD prototype, Rust bridge boundary, and repeatable CI. The next milestone is a source and platform audit of Horizon before selecting an iOS rendering backend. Vulkan-specific Android code cannot simply be compiled for iOS; the renderer needs a Metal-compatible path (likely through a supported cross-platform graphics abstraction).
