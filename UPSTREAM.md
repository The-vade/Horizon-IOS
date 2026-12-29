# Horizon upstream integration

Primary upstream: https://github.com/horizon-rust/horizon

The upstream repository currently identifies itself as a Rust reimplementation of Minecraft Java Edition and declares LGPL-3.0. The project must track the exact upstream commit used, preserve copyright/license notices, publish corresponding source and modifications as required, and keep the engine replaceable/relinkable in accordance with LGPL-3.0.

## Porting audit checklist

- [ ] Pin the exact upstream commit and record it here.
- [ ] Inventory crates and native dependencies.
- [ ] Identify Android/Linux-only code, JNI, Vulkan, windowing, filesystem, and audio assumptions.
- [ ] Determine the renderer abstraction and whether a Metal backend is feasible.
- [ ] Define a stable C ABI for Swift; avoid exposing Rust-owned structs across the boundary.
- [ ] Build and test the unmodified upstream on macOS before changing platform code.
- [ ] Document all local patches and provide the corresponding source.
- [ ] Verify whether the project has any additional notices or bundled dependencies with separate terms.

Do not copy the Android launcher wholesale. This project targets iOS and should reuse only the engine components that are compatible with iOS and their applicable licenses.
