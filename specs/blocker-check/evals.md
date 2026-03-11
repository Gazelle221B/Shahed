# 評価計画: Bevy 0.18 Custom Material WASM + WebGPU ブロッカーチェック

## 目的

この評価計画は、プロジェクトの完了を検証するための基準を定義します。

---

## 検証マトリクス

| 評価 ID | 検証項目 | 基準 | 方法 |
|---------|---------|------|------|
| E001 | アセットの完全性 | 9 つの必須ファイルすべてが存在 | ファイルシステムチェック |
| E002 | Cargo.toml の構造 | `edition = "2024"`, `bevy = "0.18"` | YAML 解析 |
| E003 | WASM ビルド成功 | `cargo build --target wasm32-unknown-unknown` がエラーなし | CLI コマンド実行 |
| E004 | WASM バイナリ生成 | `target/.../shahed.wasm` のサイズが 1MB 未満 | ファイルサイズチェック |
| E005 | wasm-bindgen 出力 | `web/shahed.js` と `web/shahed_bg.wasm` が存在 | ファイルシステムチェック |
| E006 | シェーダー構文 | WGSL が WebGPU 仕様に準拠 | wgpu シェーダーコンパイラ |
| E007 | ブラウザレンダリング | 3D オブジェクトがカスタムシェーダーで描画 | 実機テスト |
| E008 | コード品質 | Rust lints (clippy) に合格 | `cargo clippy` |
| E009 | タイプセーフティ | 余計な `.unwrap()` が使用されていない | コードレビュー |
| E010 | ドキュメント整合性 | 要件→設計→タスクのトレーサビリティが確保 | ファイル間リンクチェック |

---

## D-Level (Defect) 検証: ビルド成功と WASM 生成

### D-001: WASM ビルドコンパイル
```
RUSTFLAGS="-C target-feature=+simd128" cargo build --release --target wasm32-unknown-unknown
```
** Pass 条件**: エラー・警告なしで終了

### D-002: WASM バイナリ生成
**パス条件**:
- `target/wasm32-unknown-unknown/release/shahed.wasm` が存在
- バイナリが有効な WASM フォーマット (4 バイト magic number: `0x00 0x61 0x73 0x6D`)
- バイナリサイズが合理的 (1MB 未満)

### D-003: wasm-bindgen 互換性
```
wasm-bindgen target/.../shahed.wasm --out-dir web --web
```
** Pass 条件**: 生成された JS バインディングが有効

---

## S-Level (Success) 検証: コード品質

### S-001: Rust コード品質

| チェック項目 | ポイント | 評価方法 |
|-------------|---------|---------|
| `clippy` warnings | 0 件 | `cargo clippy --all-targets` |
| `rustfmt` 準拠 | 全ファイル | `cargo fmt --check` |
| Lints | 許容リスト内 | `Cargo.toml` の `[[lints]]` |

### S-002: ドキュメント品質

| 項目 | 必须 | チェック方法 |
|------|------|-------------|
| README.md にビルド手順 | あり | ファイル存在チェック |
| 要件定義の EARS 形式 | あり | REQ-xxx フォーマット |
| タスクの単一責務 | あり | 各タスクが独立 |

### S-003: トレーサビリティ

| リンク元 | リンク先 | 必須 |
|---------|---------|------|
| REQ-001 | TASK-001 | あり |
| REQ-002 | TASK-002,TASK-003 | あり |
| REQ-003 | TASK-004,TASK-005 | あり |
| REQ-004 | TASK-006 | あり |
| REQ-005 | TASK-007 | あり |
| REQ-006 | TASK-008 | あり |
| REQ-007 | TASK-009 | あり |

---

## ブロッカー判定基準

### Critical Blocker (_PRIORITY_0)
- WASM ビルドが失敗する
- シェーダーが WebGPU でコンパイルできない
- 3D レンダリングが動作しない

### High Blocker (PRIORITY_1)
- wasm-bindgen 出力が不完全
- シェーダーにランタイムエラーがある
- メモリリークがある

### Medium (PRIORITY_2)
- コード品質警告
- ドキュメント不足
- FX 不具合

---

## 最終評価フロー

```
1. D-001: WASM ビルド成功 → 2 へ / 失敗 → ブロッカー
2. D-002: WASM バイナリ生成 → 3 へ / 失敗 → ブロッカー
3. D-003: wasm-bindgen 出力 → 4 へ / 失敗 → ブロッカー
4. S-001: コード品質 → continue
5. S-002: ドキュメント品質 → continue
6. S-003: トレーサビリティ → continue
7. 実機テスト: ブラウザレンダリング → 成功 / 失敗
```

---

## 結果レポートテンプレート

```
[EVALUATION REPORT]
Date: [YYYY-MM-DD]
Spec: blocker-check
Total Tasks: 9
Completed: [N]

D-LEVEL RESULTS:
[D-001] WASM ビルド: [PASS/FAIL]
[D-002] WASM 生成: [PASS/FAIL]
[D-003] wasm-bindgen: [PASS/FAIL]

S-LEVEL RESULTS:
[S-001] コード品質: [PASS/FAIL]
[S-002] ドキュメント: [PASS/FAIL]
[S-003] トレーサビリティ: [PASS/FAIL]

FINAL STATUS: [READY/IN_PROGRESS/BLOCKED]

BLOCKERS:
- [List of blockers]
```
