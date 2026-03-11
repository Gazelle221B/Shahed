# 実装タスク: Bevy 0.18 Custom Material WASM + WebGPU ブロッカーチェック

---

## TASK-001: Bevy アプリケーションの基盤作成

**нако**: Bevy アプリケーションの初期化と基本構成を設定する

**目的**: Bevy app を最小限の設定で作成し、3D レンダリングを有効化

**実装内容**:
- [ ] `src/main.rs` に Bevy `App` を作成
- [ ] `DefaultPlugins` に `3d` と `ui` feature を有効化
- [ ] `WindowPlugin` を設定し、Canvas にフィットするようにする
- [ ] 空の `main` 関数がコンパイル可能であることを確認

**完了条件**:
```bash
cargo build --target wasm32-unknown-unknown
```
がエラーなく完了すること。

**関連要件**: REQ-001

---

## TASK-002: CustomMaterial 構造体の定義

**note**: カスタム Material のデータ構造を定義する

**目的**: Material trait を実装するための構造体を作成

**実装内容**:
- [ ] `src/material.rs` を作成
- [ ] `CustomMaterial` struct を定義
- [ ] `AsBindGroup` derive macro を使用
- [ ] `TypePath` trait を実装
- [ ] `Debug` および `Clone` trait を Derive

**期待される構造**:
```rust
#[derive(AsBindGroup, TypePath, Debug, Clone)]
pub struct CustomMaterial {
    #[uniform]
    color: Vec3,
}
```

**関連要件**: REQ-002

---

## TASK-003: Material Trait の実装

**note**: CustomMaterial に Material trait を実装する

**目的**: Bevy にカスタム Material を認識させる

**実装内容**:
- [ ] `bevy::render::render_resource::Material` trait をインポート
- [ ] `fragment_shader()` メソッドを実装
- [ ] `vertex_shader()` メソッドを実装
- [ ] `specialize()` メソッドを実装

**完了条件**:
- `CustomMaterial` が `Material` trait を実装していること
- シェーダーリファレンスが WebGPU 互換であること

**関連要件**: REQ-002

---

## TASK-004: Vertex Shader の実装

**note**: 頂点シェーダーを WGSL で実装する

**目的**: 頂点データを処理し、 Georgian 座標系で出力

**実装内容**:
- [ ] `shaders/custom.wgsl` を作成
- [ ] `VertexInput` struct を定義（position, normal）
- [ ] `VertexOutput` struct を定義
- [ ] `Uniforms` struct を定義（MVP 行列）
- [ ] `@vertex` 関数を実装
- [ ] 頂点位置を Clip space に変換

**WGSL 要件**:
- `@group(2) @binding(0)` で Uniform buffer をバインド
- `@location(0)` で vertex attribute を定義
- `@builtin(position)` でクリップ座標を出力

**関連要件**: REQ-003

---

## TASK-005: Fragment Shader の実装

**note**: フラグメントシェーダーを WGSL で実装する

**目的**: フラグメントごとの色情報を計算

**実装内容**:
- [ ] `shaders/custom.wgsl` に fragment shader を追加
- [ ] `@fragment` 関数を実装
- [ ] 光線計算を実装（diffuse lighting）
- [ ] `@location(0)` で RGBA color を出力

**WGSL 要件**:
- 入力として `VertexOutput` を受け取る
- ライティング計算を含む
- 16777216 色（24-bit）を表現可能

**関連要件**: REQ-003

---

## TASK-006: WASM ビルド設定

**note**: Bevy アプリケーションを WASM ターゲットでビルド

**目的**: `wasm32-unknown-unknown` target へのビルドを成功させる

**実装内容**:
- [ ] `Cargo.toml` に `edition = "2024"` を設定
- [ ] `bevy` dependency を `default-features = false` で設定
- [ ] `features = ["3d", "ui"]` を指定
- [ ] ビルドコマンドで SIMD 指令を有効化

**ビルドコマンド**:
```bash
RUSTFLAGS="-C target-feature=+simd128" cargo build --release --target wasm32-unknown-unknown
```

**完了条件**:
- エラーなくビルドが完了すること
- `target/wasm32-unknown-unknown/release/shahed.wasm` が生成されること

**関連要件**: REQ-004

---

## TASK-007: wasm-bindgen 出力の生成

**note**: wasm-bindgen を使用して Web 出力を生成

**目的**: JavaScript と連携可能な WASM バインディングを生成

**実装内容**:
- [ ] `wasm-bindgen-cli` をインストール
- [ ] `wasm-bindgen` コマンドを実行
- [ ] `--web` flag を使用
- [ ] 出力ディレクトリを `web/` に指定

**コマンド**:
```bash
wasm-bindgen target/wasm32-unknown-unknown/release/shahed.wasm --out-dir web --web
```

**完了条件**:
- `web/shahed.js` が生成されること
- `web/shahed_bg.wasm` が生成されること

**関連要件**: REQ-005

---

## TASK-008: HTML アプリケーションの作成

**note**: 生成された WASM を読み込む HTML アプリケーションを作成

**目的**: ブラウザでカスタム Material をレンダリング

**実装内容**:
- [ ] `web/index.html` を作成
- [ ] `wgpu` ローダーをインポート
- [ ] `shahed.js` を読み込み
- [ ] WebGL 互換コンテキストを取得
- [ ] `setup` 関数を呼び出し

**期待される機能**:
- 3D プリミティブ（例: Uvsphere）を生成
- `CustomMaterial` を適用
- ユーザー操作でカメラを制御

**関連要件**: REQ-006

---

## TASK-009: エラーハンドリングの実装

**note**: 異常系のエラーハンドリングを実装

**目的**: WebGPU 未対応環境やエラーケースに備える

**実装内容**:
- [ ] WebGPU 対応判定を追加
- [ ] シェーダーエラー時のフォールバック
- [ ] console でのエラーロ깅
- [ ] ユーザーへのフィードバック（HUD または alert）

**エラーハンドリング対象**:
- `navigator.gpu` が undefined
- `requestAdapter()` が null を返す
- シェーダーコンパイルエラー

**関連要件**: REQ-007

---

## 集計タスク一覧

| タスク番号 | タイトル | 複雑度 | 完了 |
|-----------|---------|--------|------|
| TASK-001 | Bevy アプリケーションの基盤作成 | 1 | - |
| TASK-002 | CustomMaterial 構造体の定義 | 2 | - |
| TASK-003 | Material Trait の実装 | 2 | - |
| TASK-004 | Vertex Shader の実装 | 3 | - |
| TASK-005 | Fragment Shader の実装 | 3 | - |
| TASK-006 | WASM ビルド設定 | 2 | - |
| TASK-007 | wasm-bindgen 出力の生成 | 1 | - |
| TASK-008 | HTML アプリケーションの作成 | 3 | - |
| TASK-009 | エラーハンドリングの実装 | 2 | - |

**合計**: 9 タスク
**総合的な複雑度**: 19
