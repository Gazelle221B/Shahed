# 要件定義: Bevy 0.18 Custom Material WASM + WebGPU ブロッカーチェック

## プロジェクト概要

Bevy 0.18 の Custom Material API が WASM + WebGPU 環境で正しく動作するかを検証する。

---

## 要件一覧

### REQ-001: Bevy エンジンの初期化

**分類**: Core Functionality
**重要度**: High
**複雑度**: 1

**説明**: Bevy アプリケーションを適切に初期化し、3D レンダリングと UI フャncションを有効化する必要がある

**検証方法**:
- `App::new()` で Bevy app を作成
- `DefaultPlugins` のうち、3D レンダリングに必要なプラグインをロード
- `PluginGroup` で不要なプラグインを除外

**制約**:
- WASM target で `bevy::prelude` が利用可能であること
- `3d` と `ui` feature のみ有効化

---

### REQ-002: カスタム Material の実装

**分類**: Core Functionality
**重要度**: Critical
**複雑度**: 3

**説明**: Bevy の `Material` trait を実装したカスタム Material を作成する

**検証方法**:
- `bevy::render::render_resource::Material` trait を実装
- `MaterialPipeline` と `MaterialPipelineKey` を适切に設定
- `AttemptColor`, `Varient` を実装

**期待される動作**:
- シェーダーにuniform パラメータを渡すことが可能
- Material インスタンスごとの設定が可能

---

### REQ-003: WGSL シェーダーの定義

**分類**: Rendering
**重要度**: Critical
**複雑度**: 3

**説明**: WebGPU 互換の WGSL シェーダーを定義し、Material にバインドする

**検証方法**:
- `#[shader("fragment")]` と `#[shader("vertex")]` attribute を使用
- `@group(2) @binding(0)` で resource binding を定義
- ` @location` で vertex attribute を定義

**期待される動作**:
- 頂点シェーダーで position を出力
- フラグメントシェーダーで color を出力
- ブラウザで WebGPU シェーダーコンパイルが成功

---

### REQ-004: WASM ビルドの成功

**分類**: Build
**重要度**: Critical
**複雑度**: 2

**説明**: `wasm32-unknown-unknown` ターゲットでビルドが成功し、WASM バイナリが生成される

**検証方法**:
```bash
RUSTFLAGS="-C target-feature=+simd128" cargo build --release --target wasm32-unknown-unknown
```

**期待される動作**:
- エラーなくビルドが完了
- `target/wasm32-unknown-unknown/release/shahed.wasm` が生成
- WASM バイナリのサイズが合理的（1MB 未満）

---

### REQ-005: wasm-bindgen を介した Web 出力

**分類**: Build
**重要度**: Critical
**複雑度**: 2

**説明**: `wasm-bindgen` を使用して JS と連携可能な出力を生成

**検証方法**:
```bash
wasm-bindgen target/wasm32-unknown-unknown/release/shahed.wasm --out-dir web --web
```

**期待される動作**:
- `web/shahed.js` と `web/shahed_bg.wasm` が生成
- `wgpu` ローダーが含まれている

---

### REQ-006: ブラウザでのレンダリング

**分類**: Functional
**重要度**: High
**複雑度**: 3

**説明**: 生成された Web 出力をブラウザで実行し、カスタム Material で描画されたオブジェクトが表示される

**検証方法**:
- HTTP サーバーで `web/` ディレクトリを提供
- ブラウザで HTML アプリケーションを開く
- 3D オブジェクトがカスタムシェーダーで描画される

**期待される動作**:
- WebGPU がサポートされているブラウザで実行可能
- シェーダーエラーがない
- オブジェクトが期待通りに表示される

---

### REQ-007: エラーハンドリング

**分類**: Quality
**重要度**: Medium
**複雑度**: 1

**説明**: WebGPU 互換性のない環境やシェーダーエラーに対して適切に処理する

**検証方法**:
- WebGPU 未対応ブラウザで実行
- シェーダーに構文エラーを含める

**期待される動作**:
- グレーアウトやデフォルト表示のフォールバック
- console にエラーメッセージが出力

---

## 要件マッピング

| 要件 | 重要度 | 複雑度 | 関連設計]| 関連タスク |
|------|--------|--------|----------|------------|
| REQ-001 | High | 1 | design.md:001 | TASK-001 |
| REQ-002 | Critical | 3 | design.md:002 | TASK-002,TASK-003 |
| REQ-003 | Critical | 3 | design.md:003 | TASK-004,TASK-005 |
| REQ-004 | Critical | 2 | design.md:004 | TASK-006 |
| REQ-005 | Critical | 2 | design.md:004 | TASK-007 |
| REQ-006 | High | 3 | design.md:005 | TASK-008 |
| REQ-007 | Medium | 1 | design.md:006 | TASK-009 |
