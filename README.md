# Shahed - Bevy 0.18 WASM + WebGPU Custom Material ブロッカーチェック

## 目的

このプロジェクトは、Bevy エンジン 0.18 の**カスタム Material** 功能が、**WASM + WebGPU 環境**で正しく動作するかを検証するためのプロトタイピングプロジェクトです。

## 背景

Bevy 0.18 では、カスタム Material を介したシェーダーのカスタマイズが容易になりました。しかし、WASM ビルドおよび WebGPU レンダリングバックエンドにおけるカスタム Material の実際の動作については、十分な実証データがありません。

特に以下の点がブロッカーとなる可能性があります：

- WASM target における Bevy の Material API の制限
- WebGPU における WGSL シェーダーの互換性
- カスタム Material の初期化とシェーダー定義の整合性
- ブラウザ環境での動的シェーダーコンパイル

## 検証方法

1. Bevy 0.18 の Minimal Material API を使用したカスタム Material を実装
2. WGSL で記述したシェーダーを Material にバインド
3. WASM 目標環境为 `wasm32-unknown-unknown`
4. `wasm-bindgen` と `wasmgpu` を介して Web ブラウザで実行
5. ビルド成功と実行時のレンダリング結果を確認

## 技術スタック

| コンポーネント | バージョン/環境 |
|---------------|----------------|
| Rust | 2024 edition |
| Bevy | 0.18 |
| WebGPU | 最新版 |
| WGSL | shader language |
| WASM target | wasm32-unknown-unknown |
| Bindings | wasm-bindgen |

## ビルド手順

```bash
# WASM ビルド用ツールのインストール
rustup target add wasm32-unknown-unknown
cargo install wasm-bindgen-cli

# 依存関係のビルド
RUSTFLAGS="-C target-feature=+simd128" cargo build --release --target wasm32-unknown-unknown

# WASM 出力の生成
wasm-bindgen target/wasm32-unknown-unknown/release/shahed.wasm --out-dir web --web

# 開発サーバーの起動 (任意)
npx serve web
```

## プロジェクト構成

```
Shahed/
├── Cargo.toml
├── src/
│   ├── main.rs                  # Bevy アプリケーションエントリポイント
│   └── material.rs              # カスタム Material 定義
├── shaders/
│   └── custom.wgsl              # カスタムシェーダー
├── web/                         # WASM 出力（ビルド後）
├── .kiro/
│   └── specs/
│       └── blocker-check/
│           ├── requirements.md  # 要件定義
│           ├── design.md        # 設計文档
│           └── tasks.md         # 実装タスク
└── README.md
```

## 関連ドキュメント

- [Bevy Material API ドキュメント](https://docs.bevyengine.org/)
- [WebGPU Specification](https://www.w3.org/TR/webgpu/)
- [WGSL Reference](https://www.w3.org/TR/wgsl/)
- [bevy_wgpu](https://github.com/bevyengine/bevy/tree/latest/crates/bevy_wgpu)

## ライセンス

MIT License
