# Shahed - CLAUDE.md

## Project Overview
Bevy 0.18 / Rust 2024 / WebGPU 3D geopolitical visualizer.

## Tech Stack
- Rust 2024 edition, Bevy 0.18, WGSL, wasm-bindgen
- Build: `RUSTFLAGS="-C target-feature=+simd128" cargo build --release --target wasm32-unknown-unknown`
- Glue: `wasm-bindgen --out-dir pkg --target web target/wasm32-unknown-unknown/release/shahed.wasm`

## Blocker Check Results (2026-03-11) — PASS
Custom WGSL Material on Mesh3d cube rendered in Chrome via WebGPU.

### Key Findings (MUST follow)
1. **Shader bind group**: Use `@group(#{MATERIAL_BIND_GROUP})`, NOT `@group(2)`.
2. **Uniform binding**: `#[uniform(0)]` maps to `var<uniform> name: vec4<f32>` directly — do NOT wrap in a struct in WGSL.
3. **ShaderRef import**: `use bevy::shader::ShaderRef;` (not in prelude, not in render::render_resource).
4. **Asset path**: Shader files go in `assets/shaders/`, NOT `src/shaders/`.
5. **Vertex shader**: Bevy handles vertex transform automatically. Only implement `fn fragment_shader()` unless custom vertex logic is needed.
6. **VertexOutput**: Import via `#import bevy_pbr::forward_io::VertexOutput`. Fields include `world_normal`, `uv`, `world_position`.
7. **Material derive**: `#[derive(Asset, TypePath, AsBindGroup, Debug, Clone)]` — needs `AsBindGroup` from `bevy::render::render_resource`.
8. **LinearRgba**: Use `LinearRgba` (not `Color` or `Vec3`) for material color fields with `#[uniform(0)]`.
9. **.meta 404**: `custom.wgsl.meta` 404 is harmless, ignore.
10. **AudioContext warning**: Browser autoplay restriction, harmless, ignore.

## Build Commands
```
# Native check
cargo check

# WASM build
RUSTFLAGS="-C target-feature=+simd128" cargo build --release --target wasm32-unknown-unknown

# Generate JS glue
wasm-bindgen --out-dir pkg --target web target/wasm32-unknown-unknown/release/shahed.wasm

# Local server (port 3100, 3000/4000 reserved)
python3 -m http.server 3100
```

## Project Phases
- Phase 1A: Terrain (SRTM), Ocean shader, Orbital camera, Borders, H3 overlay, HUD
- Phase 1B: ACLED CSV import, Timeline UI
- Phase 1C: Entity model, Detail panel
