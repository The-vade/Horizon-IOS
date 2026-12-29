# Horizon upstream integration

Primary upstream: https://github.com/horizon-rust/horizon

Pinned revision used by CI: `fbf1ec3bd1fa6b7749fb4e9c66f58f94a2e6c5b6`.

The pinned upstream already contains:
- `ios/rust/horizon-ios`: Rust game library with the `horizon_ios_run` C entry point.
- `ios/rust/winit`: an iOS-specific embedded winit port.
- `ios/sim`: a minimal UIKit host app and simulator build script.
- `crates/horizon-client/src/game/interface/touch_input.rs`: native iOS touch handling, including joystick, look, tap/use, hold/attack, hotbar and HUD actions.

The upstream repository declares LGPL-3.0-or-later for its original work. Its iOS layer also contains third-party code and notices. Preserve the complete upstream license and notices, publish corresponding source and modifications as required, and keep the engine replaceable/relinkable in accordance with the applicable license terms.

## Remaining integration work

- [x] Pin an upstream commit and record it in CI artifacts.
- [x] Identify the upstream iOS crate, iOS windowing port, simulator host and touch-input implementation.
- [x] Add CI jobs for the SwiftUI launcher and real upstream engine targets.
- [ ] Link the upstream engine library into the SwiftUI app and start it from Play.
- [ ] Replace the visual HUD preview with a real touch-layout editor that writes the JSON format consumed by upstream.
- [ ] Implement version metadata, legal game-file installation, account authentication and Java ZIP resource-pack management.
- [ ] Produce and test a signed iPhone IPA using private signing assets stored only in GitHub Actions secrets.
- [ ] Verify runtime behavior on a physical iPhone, not just the Simulator.

Do not copy the Android launcher wholesale. Use the existing upstream iOS implementation where possible and keep any local changes isolated and documented.
