# First beta track

This repository is the iOS launcher shell and integration pipeline for the upstream Horizon game engine.

## What the current CI produces

- `HorizonIOS-launcher-simulator`: the SwiftUI launcher prototype, built for the iOS Simulator.
- `Horizon-engine-ios-preview`: the upstream Horizon simulator host app plus the arm64 iPhone engine dynamic library, built from the same upstream checkout.

The engine build is real upstream code, not the former placeholder bridge. It is pinned to upstream commit `fbf1ec3bd1fa6b7749fb4e9c66f58f94a2e6c5b6`; the checked-out commit is also saved as a workflow artifact. The pinned source already contains iOS touch handling (virtual joystick, view drag, tap/use, hold/attack, hotbar and HUD actions), so the engine host exercises the upstream controls rather than our decorative SwiftUI preview.

## Important limits of this preview

The launcher and engine are built as separate deliverables at this stage. The launcher does not yet load the engine framework, and its Play button is not wired to gameplay. The simulator host app is a separate minimal host supplied by upstream Horizon. The iPhone dynamic library is not yet embedded in a signed, installable IPA.

A device IPA requires an Apple signing identity and provisioning profile. Those must be supplied through GitHub Actions secrets; never commit certificates, private keys, profiles or account tokens.

## Current upstream facts

- Upstream: https://github.com/horizon-rust/horizon
- Upstream contains an iOS-specific `horizon-ios` Rust crate and an iOS `winit` port.
- The upstream simulator build uses iOS 17.0 as its deployment target.
- Upstream currently describes itself as Minecraft Java Edition 26.4.1. The game files are not included; users must provide their own licensed Minecraft: Java Edition installation.
- Horizon upstream is LGPL-3.0-or-later for its original work. Preserve its license and third-party notices when distributing builds.

## Run CI

Open the repository's Actions tab and run **Horizon iOS Beta** with **Run workflow**, or push a commit to `main`.

Artifacts appear on the completed workflow run. A green launcher job alone does not mean the game engine built successfully; both jobs must pass.
