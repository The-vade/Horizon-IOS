<!-- Horizon iOS — repository landing page -->
<div align="center">
  <img src="assets/horizon-banner.svg" alt="Horizon iOS — Java Edition for iOS" width="100%" />

  <p>
    <a href="https://github.com/The-vade/Horizon-IOS/actions/workflows/ios.yml"><img src="https://github.com/The-vade/Horizon-IOS/actions/workflows/ios.yml/badge.svg?branch=main" alt="iOS CI" /></a>
    <img src="https://img.shields.io/badge/platform-iOS-111827?logo=apple&logoColor=white" alt="Platform: iOS" />
    <img src="https://img.shields.io/badge/UI-SwiftUI-0A84FF?logo=swift&logoColor=white" alt="UI: SwiftUI" />
    <img src="https://img.shields.io/badge/engine-Rust-DE6B36?logo=rust&logoColor=white" alt="Engine: Rust" />
    <img src="https://img.shields.io/badge/status-experimental-8B7CF6" alt="Status: experimental" />
  </p>

  <h3>A touch-first iOS front end for Minecraft Java Edition.</h3>
  <p>Native SwiftUI launcher work, an iOS engine build pipeline, and a long road toward a playable experience.</p>

  <p>
    <a href="#-current-state">Current state</a> ·
    <a href="#-ci-builds">CI artifacts</a> ·
    <a href="#-roadmap">Roadmap</a> ·
    <a href="#-build-locally">Build locally</a>
  </p>
</div>

---

## What is Horizon iOS?

Horizon iOS is an experimental project bringing the [Horizon](https://github.com/horizon-rust/horizon) Minecraft **Java Edition** client toward iPhone and iPad. The project combines a native SwiftUI launcher with an iOS build of Horizon's Rust engine.

The goal is not to wrap the Bedrock mobile app. This project targets the Java Edition client and is being developed as its own iOS experience.

> **Reality check:** this is an early integration preview, not a finished Minecraft app. The SwiftUI launcher and the compiled engine are currently separate outputs. The launch button does not start a game yet, and no Minecraft game files are bundled here.

## ✦ Current state

| Area | Status |
| --- | --- |
| SwiftUI launcher shell | In progress |
| Play / Versions / Settings screens | Prototype |
| Touch HUD preview in the launcher | Interactive UI prototype |
| Upstream Horizon iOS engine build | Built by CI |
| Upstream iOS simulator host | Built by CI |
| Launcher ↔ engine integration | Not implemented |
| Minecraft version installation | Not implemented |
| Account authentication | Not implemented |
| Signed installable iPhone IPA | Not available yet |

### Touch controls

The launcher contains a Starling-inspired touch-layout preview with a floating joystick, look area, action buttons, hotbar, layout presets, and size/opacity controls. At this stage, that preview is UI work: its local gestures are not yet wired to the game engine.

Separately, the pinned upstream Horizon iOS engine includes its own touch-input implementation. The CI pipeline builds the upstream simulator host so that engine-side work can be exercised independently of the SwiftUI launcher.

## ⚙️ CI builds

Every push to `main` triggers **Horizon iOS Beta**. The workflow currently has two independent jobs:

| Artifact | What it contains |
| --- | --- |
| `HorizonIOS-launcher-simulator` | SwiftUI launcher build for the iOS Simulator |
| `Horizon-engine-ios-preview` | Upstream iOS Simulator host and the arm64 iPhone engine dynamic library |

**Get the latest build:** open [Actions](https://github.com/The-vade/Horizon-IOS/actions/workflows/ios.yml), select a successful run, then download its artifacts.

The engine source is pinned to [this upstream commit](https://github.com/horizon-rust/horizon/commit/fbf1ec3bd1fa6b7749fb4e9c66f58f94a2e6c5b6). Both jobs need to pass for the integration preview to be considered built. A successful simulator build does not mean an installable, signed iPhone IPA is ready.

## 🧭 Roadmap

- [x] Establish a native SwiftUI launcher project
- [x] Add an iOS engine build to GitHub Actions
- [x] Produce separate launcher and engine preview artifacts
- [x] Prototype a configurable, touch-first HUD in the launcher
- [ ] Connect the launcher to the engine through a native bridge
- [ ] Add Minecraft version discovery and installation
- [ ] Implement account/session flow
- [ ] Connect touch controls to live gameplay
- [ ] Add device signing and a reproducible IPA pipeline
- [ ] Test performance and compatibility on real iPhone/iPad hardware

Roadmap items can change as upstream APIs and iOS constraints become clearer.

## 🛠 Build locally

You need **macOS and Xcode** to build the SwiftUI launcher.

```sh
xcodebuild \
  -project ios/HorizonIOS.xcodeproj \
  -scheme HorizonIOS \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

The upstream engine build is handled by GitHub Actions on macOS. For the current artifact details and known limitations, see [BETA.md](BETA.md) and [BUILD-TEST.md](BUILD-TEST.md).

## 🧱 Project layout

```text
.
├── .github/workflows/ios.yml    # iOS CI pipeline
├── assets/                      # Repository artwork
├── engine-bridge/               # Native bridge prototype
└── ios/HorizonIOS/              # SwiftUI launcher
```

## 🔗 Upstream

- [Horizon engine](https://github.com/horizon-rust/horizon)
- [Pinned engine revision](https://github.com/horizon-rust/horizon/commit/fbf1ec3bd1fa6b7749fb4e9c66f58f94a2e6c5b6)
- [Horizon iOS CI runs](https://github.com/The-vade/Horizon-IOS/actions)

## 📜 Licensing & game files

This repository integrates upstream Horizon. Its original project work is licensed under **LGPL-3.0-or-later**; preserve the relevant license texts, notices, and source/relinking obligations when redistributing. Third-party components may have their own terms.

No proprietary Minecraft game files are bundled. You must use your own legitimately obtained Minecraft Java Edition files and comply with the applicable Minecraft terms. This repository is an independent community project and is not an official Mojang or Microsoft product.

Never commit signing certificates, provisioning profiles, private keys, or account tokens. Device distribution will require an Apple signing identity and provisioning profile provided securely to CI.
