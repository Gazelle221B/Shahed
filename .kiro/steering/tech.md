# Technology Stack

## Core Engine

| Component | Version | Notes |
|-----------|---------|-------|
| bevy | 0.18.x | Minimal features: 3d, ui |

## Language & Compilation

| Component | Version/Setting | Notes |
|-----------|-----------------|-------|
| Rust Edition | 2024 | Latest edition for 2026 |
| Target | wasm32-unknown-unknown | WASM without std |
| SIMD | +simd128 | Required for Bevy 0.18 |

## Shading Language

| Component | Version |
|-----------|---------|
| WGSL | Latest (WebGPU) |

## Build Tools

| Tool | Purpose |
|------|---------|
| wasm-bindgen | Rust↔WASM bindings |
| wgpu | WebGPU runtime |

## Development Environment

| Component | Setting |
|-----------|---------|
| OS | macOS / Linux / Windows |
| Browser | Chrome 94+, Firefox 113+, Safari 17+ (WebGPU support) |
