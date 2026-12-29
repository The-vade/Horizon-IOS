# Horizon iOS

An experimental native iOS launcher and integration pipeline for the Horizon Minecraft Java Edition engine.

> **Status: first integration preview.** The repository contains a SwiftUI launcher shell and CI that builds the real upstream Horizon iOS engine for arm64 iPhone and iOS Simulator. The launcher and engine are still separate artifacts; pressing Play in the launcher does not yet start the game.

## What CI builds

The workflow **Horizon iOS Beta** produces:

- `HorizonIOS-launcher-simulator` — the SwiftUI launcher app for iOS Simulator.
- `Horizon-engine-ios-preview` — upstream's minimal iOS Simulator host app and the arm64 iPhone engine dynamic library.

The engine source is pinned to upstream commit `fbf1ec3bd1fa6b7749fb4e9c66f58f94a2e6c5b6`. The workflow also records the exact checked-out commit in the artifact.

Run the workflow from the repository's **Actions** tab using **Run workflow**, or push to `main`. Both jobs must pass for the integration preview to be considered built.

## Current features and gaps

- Native SwiftUI launcher UI with Play / Versions / Settings sections.
- Starling-inspired touch HUD preview.
- Real upstream iOS engine compilation in CI, using Horizon's iOS-specific Rust crate and iOS `winit` port.
- Upstream iOS touch-input implementation: virtual joystick, drag-to-look, tap-to-use, hold-to-attack, hotbar selection and in-game HUD actions.
- Separate minimal upstream simulator host for exercising the engine and its built-in touch handling.

Not implemented yet: loading the engine from the SwiftUI launcher, exposing a touch-layout editor in that launcher, Minecraft version installation, Microsoft or Ely.by authentication, Java ZIP resource-pack installation, signed device IPA distribution. Touch input itself already exists in the pinned upstream iOS engine.

## Build the launcher locally

Requires macOS with Xcode:

```sh
xcodebuild -project ios/HorizonIOS.xcodeproj -scheme HorizonIOS \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

The upstream engine build is performed by the GitHub Actions workflow on macOS. See [BETA.md](BETA.md) for the exact artifacts and limitations.

## Upstream and licensing

- Engine: https://github.com/horizon-rust/horizon
- Pinned source: https://github.com/horizon-rust/horizon/commit/fbf1ec3bd1fa6b7749fb4e9c66f58f94a2e6c5b6
- Upstream license: LGPL-3.0-or-later for the project's original work. Preserve license and third-party notices and meet the applicable source/relinking requirements when distributing.
- Upstream currently targets Minecraft Java Edition 26.4.1. No proprietary Minecraft game files are bundled; users must provide their own licensed Java Edition copy.

No signing certificates, provisioning profiles, private keys, or account tokens belong in git. Device IPA distribution requires a valid Apple signing identity and provisioning profile supplied securely through GitHub Actions secrets.
