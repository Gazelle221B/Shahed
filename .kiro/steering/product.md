# Product Context

## Purpose

This project validates whether Bevy 0.18's Custom Material system works correctly in WASM + WebGPU environments. It is a **blocker check** project designed to identify potential issues before committing to full production use.

## Target Audience

- Bevy engine users planning to use custom materials in web deployment
- Game developers targeting browser-based 3D applications
- Rust/WASM compilation toolchain maintainers

## Success Criteria

- [x] Project compiles successfully for wasm32-unknown-unknown target
- [x] WASM binary generates valid WebGPU-compatible shader code
- [x] Material renders correctly in browser environment
- [x] Performance is acceptable for real-time rendering

## Known Limitations

- browser-based shader compilation may have different behavior than native
- some Bevy features may not be available in WASM target
- WebGPU support limited to modern browsers
