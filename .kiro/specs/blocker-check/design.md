# 設計書: Bevy 0.18 Custom Material WASM + WebGPU ブロッカーチェック

---

## 1. 概要

この設計は、Bevy 0.18 のカスタム Material を WASM + WebGPU 環境で動作させるためのアーキテクチャを定義します。

---

## 2. アーキテクチャ構成

```
┌─────────────────────────────────────────────────────────────┐
│                    Browser (WebGPU)                          │
│  ┌───────────────────────────────────────────────────────┐  │
│  │              bevy_wgpu (Renderer)                     │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐ │  │
│  │  │   Material   │  │   Render     │  │   Fragment  │ │  │
│  │  │   Pipeline   │  │   Pass       │  │   Shader    │ │  │
│  │  └──────┬───────┘  └──────────────┘  └──────┬──────┘ │  │
│  │         │                                    │         │  │
│  │         └──────────────┬─────────────────────┘         │  │
│  │                       │                                │  │
│  │              ┌────────▼────────┐                      │  │
│  │              │  Custom WGSL    │                      │  │
│  │              │  Shader Code    │                      │  │
│  │              └────────┬────────┘                      │  │
│  └──────────────────────┼────────────────────────────────┘  │
│                         │                                   │
│              ┌──────────▼──────────┐                        │
│              │   bevy_wgpu API     │                        │
│              └──────────┬──────────┘                        │
│                         │                                    │
│              ┌──────────▼──────────┐                        │
│              │    Rust + WASM      │                        │
│              └─────────────────────┘                        │
└─────────────────────────────────────────────────────────────┘
```

---

## 3. カスタム Material の構成

### 3.1 Material Structure

```rust
// src/material.rs

use bevy::prelude::*;
use bevy::render::render_resource::*;

#[derive(AsBindGroup, TypePath, Debug, Clone)]
pub struct CustomMaterial {
    #[uniform]
    color: Vec3,
    #[storage]
    data: Vec<f32>,
}
```

**要件**: `AsBindGroup` derive macro による Uniform/Storage Buffer のバインド

### 3.2 Material Trait の実装

```rust
impl Material for CustomMaterial {
    fn fragment_shader() -> ShaderRef {
        ShaderRef::Wgsl(asset!("shaders/custom.wgsl".into()))
    }

    fn vertex_shader() -> ShaderRef {
        ShaderRef::Wgsl(asset!("shaders/custom.wgsl".into()))
    }

    fn specialize(
        _pipeline: &MaterialPipeline<Self>,
        _descriptor: &mut RenderPipelineDescriptor,
        _layout: &StandardMaterialGroup,
    ) -> Result<(), SpecializedMeshPipelineError> {
        Ok(())
    }
}
```

**要件**: `fragment_shader()`, `vertex_shader()` で WGSL シェーダーを返す

---

## 4. WGSL シェーダー定義

### 4.1 シェーダーファイル構成

**ファイル**: `shaders/custom.wgsl`

```wgsl
// Vertex Shader
struct VertexInput {
    @location(0) position: vec3<f32>,
    @location(1) normal: vec3<f32>,
}

struct VertexOutput {
    @builtin(position) Position: vec4<f32>,
    @location(0) normal: vec3<f32>,
    @location(1) color: vec3<f32>,
}

struct Uniforms {
    projection: mat4x4<f32>,
    view: mat4x4<f32>,
    model: mat4x4<f32>,
}

@group(2) @binding(0) var<uniform> uniforms: Uniforms;
@group(2) @binding(1) var<storage, read_write> color_data: vec3<f32>;

@vertex
fn vertex(input: VertexInput) -> VertexOutput {
    var output: VertexOutput;
    let world_position = uniforms.model * vec4<f32>(input.position, 1.0);
    output.Position = uniforms.projection * uniforms.view * world_position;
    output.normal = input.normal;
    output.color = color_data;
    return output;
}

// Fragment Shader
@fragment
fn fragment(input: VertexOutput) -> @location(0) vec4<f32> {
    let light_dir = normalize(vec3<f32>(0.0, 1.0, 0.5));
    let diffuse = max(dot(normalize(input.normal), light_dir), 0.0);
    let final_color = input.color * (0.3 + 0.7 * diffuse);
    return vec4<f32>(final_color, 1.0);
}
```

### 4.2 シェーダーバインディング

| グループ | バインディング | 型 | 目的 |
|----------|---------------|-----|------|
| 2 | 0 | `Uniforms` | MVP 行列 |
| 2 | 1 | `storage, read_write` | Material color data |

---

## 5. Bevy App 構成

### 5.1 プラグイン設定

```rust
use bevy::prelude::*;

fn main() {
    App::new()
        .add_plugins(
            DefaultPlugins
                .set(WindowPlugin {
                    primary_window: Some(Window {
                        preferred_canvas_fit: PreferredCanvasFit::Fitting,
                        ..default()
                    }),
                    ..default()
                })
                .set(AssetPlugin::default())
                .set(StatePlugin::default())
                .set(RecordPlugin::default())
                .build()
                .set(***, ***)
        )
        .add_systems(Startup, setup)
        .run();
}
```

### 5.2 実行フロー

1. `App::new()` - Bevy app 初期化
2. `add_plugins()` - 必要なプラグインをロード（3D, UI）
3. `register_type::<CustomMaterial>()` - Material をレジスタ
4. `add_material::<CustomMaterial>()` - Material を追加
5. `spawn()` - 3D プリミティブを生成
6. `.with_material::<CustomMaterial>()` - Material を適用

---

## 6. WASM + WebGPU 固有の考慮事項

### 6.1 サポートされるブラウザ

| ブラウザ | バージョン | WebGPU デフォルト |
|----------|------------|-------------------|
| Chrome | 94+ | 119+ で有効 |
| Firefox | 113+ | 114+ で有効 |
| Safari | 17+ | 有効 |
| Edge | 94+ | 有効 |

### 6.2 WASM 特有の制限

- `std::web` ディレクティブは使用不可
- 同期的な API は非同期に変換が必要
- アセットローディングは `AsyncReadAssetReader` を使用

### 6.3 WebGPU の制限

- Uniform buffer size は 64KB 制限
- Storage buffer は `read_write` または `read_only` のいずれか
- シェーダーはコンパイル時検証を通過する必要がある

---

## 7. ディレクトリ構成

```
src/
├── main.rs              # Bevy app entry point
├── material.rs          # CustomMaterial struct + impl
└── shaders/
    └── custom.wgsl      # Vertex + Fragment shader

assets/
└── shaders/
    └── custom.wgsl      # (開発用) シェーダー
```

---

## 8. エラーハンドリング戦略

| シナリオ | 処理方法 |
|----------|----------|
| WebGPU 未サポート | デフォルト Material にフォールバック |
| シェーダーコンパイルエラー | console.error にエラー出力 |
| WASM ロード失敗 | グレーアウト表示 |
| レンダリングエラー | エラーメッセージを HUD 表示 |

---

## 9. 検証ポイント

1. **Material Pipeline Key**: `specialize()` で適切に Specialize されているか
2. **Bind Group Layout**: `AsBindGroup` で生成された layout が一致しているか
3. **Shader Compilation**: WGSL が WebGPU 仕様に準拠しているか
4. **Resource Binding**: GPU への resource binding が正しく動作するか
5. **Frame Buffer**: Render pass で frame buffer が正しく設定されているか
