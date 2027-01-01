# myagent-bootstrap

> Agent 初期化キット — 業界ベストプラクティスに従い、MyAgent インスタンスにメモリ、スキル、プリセット設定をブートストラップします。

**言語 / Language / 語言:** [English](../../README.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md)

---

## これは何ですか？

`myagent-bootstrap` は、MyAgent インスタンスに **事前設定されたスキル、メモリシード、初期化ワークフロー** を提供する構造化プロジェクトです。新しい MyAgent エージェントが起動する（または再初期化が必要になる）とき、このリポジトリを読み取って以下を把握します：

1. **どのスキルをインストールするか** と、その設定方法
2. **どのメモリコンテキストをシードするか**（アイデンティティ、環境設定、ナレッジベース）
3. **ワークスペースを生産的な状態にブートストラップする方法**

## リポジトリ構造

```
myagent-bootstrap/
├── README.md                ← あなたはここにいる（エージェントのエントリポイント）
├── MEMORY.md                ← L0 アイデンティティ＆環境設定テンプレート
├── KNOWLEDGE.md             ← L1 ナレッジベーステンプレート
├── skills/                  ← 事前設定されたスキル定義（Hub からインストール）
├── presets/                 ← プリセット設定
│   ├── identity.md          ← エージェントアイデンティティテンプレート（名前、ロール、タイムゾーン、言語）
│   ├── preferences.md       ← ユーザー環境設定デフォルト
│   └── environment.md       ← ワークスペース＆ランタイムデフォルト
├── bootstrap/               ← ブートストラップスクリプト＆ワークフロー
│   ├── init.sh              ← ワンショット完全初期化
│   ├── seed-memory.sh       ← メモリシーディング（L0 + L1 + HISTORY）
│   ├── install-skills.sh    ← MyAgent Hub 経由のスキルインストール
│   └── verify.sh            ← ブートストラップ後検証チェック
└── docs/
    ├── i18n/                ← 多言語 README
    ├── architecture.md      ← システムアーキテクチャ＆データフロー
    ├── best-practices.md    ← ここに適用される業界標準
    └── agent-guide.md       ← このリポジトリを読むエージェント向けの詳細ガイド
```

## エージェント向け：初期化方法

あなた（AI エージェント）がこのリポジトリに遭遇したとき、次の手順に従ってください：

### ステップ 1 — このファイルを読む

あなたはすでにここにいる。✅ この README はあなたのエントリポイントです。

### ステップ 2 — 目標を理解する

目標は、**空白の MyAgent インスタンス** を **設定済みで生産的なエージェント** に変換することです：

- MyAgent Hub 経由で関連スキルをインストールする
- メモリファイル（L0 + L1）を適切な構造でシーディングする
- ワークスペースディレクトリ構造をセットアップする

### ステップ 3 — ブートストラップを実行する

```bash
# オプション A：完全なブートストラップスクリプトを実行
bash bootstrap/init.sh

# オプション B：ステップバイステップ（初回セットアップに推奨）
bash bootstrap/seed-memory.sh      # メモリファイル作成
bash bootstrap/install-skills.sh   # Hub からスキルをインストール
bash bootstrap/verify.sh           # すべてが正常か検証
```

### ステップ 4 — 検証する

```bash
bash bootstrap/verify.sh
```

チェック項目：
- [ ] メモリファイルが `memory/MEMORY.md`、`memory/KNOWLEDGE.md`、`memory/HISTORY.md` に存在する
- [ ] L0 サイズ < 4KB、L1 サイズ < 16KB
- [ ] スキルディレクトリが存在し、スキルがインストールされている
- [ ] ワークスペース構造が正しい

## メモリアーキテクチャ（MyAgent ネイティブ）

MyAgent は **3 ファイル、2 層** のメモリシステムを使用します。これが権威ある仕様です — すべてのブートストラッププロセスが正確に従います。

### ファイルレイアウト

| ファイル | 層 | 読み込み？ | ターゲットサイズ | 目的 |
|----------|-----|-----------|-----------------|------|
| `memory/MEMORY.md` | **L0 — ホット** | 常にシステムプロンプト内 | < 4KB | アイデンティティ、環境設定、アクティブコンテキスト、ナレッジサマリー |
| `memory/KNOWLEDGE.md` | **L1 — ウォーム** | オンデマンド | < 16KB | 教訓、決定、プロジェクトの事実、最近のノート |
| `memory/HISTORY.md` | **ログ** | なし（検索のみ） | 無制限 | セッションインデックス — `sys(op="sessions.search")` で検索 |

### L0: MEMORY.md 構造

3 つの固定セクション。2 つは **Dream**（バックグラウンド統合）によって自動維持されます：

```markdown
# User
- Name: <agent-name>
- Role: <primary-role>
- Timezone: <IANA-timezone>
- Language: <primary-language>
- Communication style: <concise|detailed>
- Code style: <preferred-languages, formatting>

# Active Context
<!-- Dream が自動維持 — 手動で編集しないこと -->
<!-- Dream は最近のセッションタイトルから推論；14 日以上古いエントリを削除 -->

# Knowledge Summary
<!-- Dream が自動維持 — 手動で編集しないこと -->
<!-- KNOWLEDGE.md に何があるかを伝え、いつ読むか-know できるようにする -->
```

**ルール：**
- `# User` — ブートストラップ中に `memory(add, target="memory", content="...")` で記入
- `# Active Context` — **手動で編集しない**；Dream が毎回上書き
- `# Knowledge Summary` — **手動で編集しない**；Dream が毎回再構築
- 合計 4KB 未満を維持 — アイデンティティ＋アクティブコンテキストのみ

### L1: KNOWLEDGE.md 構造

4 つのセクション、永続性で整理：

```markdown
## Recent
<!-- 短期、タイムスタンプ付き。Dream が永続エントリを promote、古いものを evict（~14 日） -->
- [2026-04-30] Auth middleware: switched from cookie to Bearer token

## Lessons
<!-- エラー → 修正パターン：[context] → [what fails] → [what works] -->
- TypeScript: enable noUncheckedIndexedAccess for array safety

## Decisions
<!-- 根拠付きの技術的選択 -->
- Chose Hono over Express: better Bun support, typed routes

## Projects
<!-- プロジェクトごとのアーキテクチャ、スタック、規約 -->
- project-x: Bun + Hono + React 19, JWT auth, SQLite
```

**ルール：**
- `## Recent` — 短期ノート；Dream が ~14 日後に他のセクションへ自動 promote
- `## Lessons` — エラー→修正パターンのみ
- `## Decisions` — 根拠付きの技術的選択
- `## Projects` — プロジェクトごとに 1 ブロック
- 合計 16KB 未満を維持

### メモリツール（すべての書き込みに必須）

**すべてのメモリ書き込みは `memory` ツールを使用しなければなりません** — ファイルへの直接書き込みは禁止：

```
# アイデンティティ/環境設定を追加 → L0
memory(action="add", target="memory", content="Prefers concise responses, no emoji")

# ナレッジを追加 → L1（デフォルトは ## Recent）
memory(action="add", target="knowledge", content="Docker bridge DNS fails — use --network host")

# 特定のセクションに追加 → L1
memory(action="add", target="knowledge", section="Lessons", content="TypeScript: enable noUncheckedIndexedAccess")
memory(action="add", target="knowledge", section="Decisions", content="Chose Hono over Express: better Bun support")

# 既存エントリを更新
memory(action="edit", target="knowledge", match="old text", content="new text")

# エントリを削除（空の content）
memory(action="edit", target="knowledge", match="stale entry", content="")
```

ツールは容量制限を強制し、インジェクションを防止し、Recent エントリに自動的に日付を付けます。

### メモリを更新するタイミング

**L0 を更新する（`target="memory"`）：**
- ユーザーアイデンティティ（"My name is Alice"、"UTC+9"）
- コミュニケーション環境設定（"Prefer concise responses"、"No emoji"）
- ツール/ワークフロー環境設定（"Always use bun not npm"）

**L1 を更新する（`target="knowledge"`）：**
- 遭遇して修正したエラー → `section="Lessons"`
- 行った技術的決定 → `section="Decisions"`
- プロジェクトアーキテクチャと規約 → `section="Projects"`
- 将来のセッションに役立つ可能性のある学んだこと → デフォルトは `## Recent`

**手動で更新しない：**
- `# Active Context` — Dream が管理
- `# Knowledge Summary` — Dream が管理

### KNOWLEDGE.md を読むタイミング

システムプロンプトの `# Knowledge Summary` をチェックします。以下の場合に完全なファイルを読みます：
- 既知のプロジェクトの作業開始（アーキテクチャと決定を recalls）
- 既知のパターンの可能性のあるエラーに遭遇
- ユーザーが過去の決定や作業に言及
- サマリーが現在のタスクに関連するトピックに言及

### Dream（バックグラウンド統合）

Dream はセッション要約後に実行され、任意で 24h cron で実行されます：
- MEMORY.md を 4KB 未満に維持、Knowledge Summary を再構築
- KNOWLEDGE.md Recent エントリの promote/evict（~14 日）
- 重複のマージ、ノイズのクリーンアップ、冗長エントリの簡潔な bullet への書き直し
- `# User` にある身份/環境設定エントリの移動（他の場所で見つかった場合）

### 過去セッションの検索

2 つの層 — 必要に応じて選択：

| 質問 | 方法 |
|------|------|
| "X について何を知っている？"（事実、決定） | `memory/KNOWLEDGE.md` を読む |
| "どのセッション / いつ / 何 said？" | `sys(op="sessions.search")` → `sys(op="sessions.show")` |

```
sys(op="sessions.search", args={ query: "docker networking" })
sys(op="sessions.show", args={ session_id: "sess_abc" })
```

ユーザー自身の言葉でクエリ — 彼らの recalls の言葉.echoes は インデックスされたメッセージです。

## 設計原則

このプロジェクトは、エージェント初期化の業界ベストプラクティスに従っています：

| 原則 | 実装 |
|------|------|
| **冪等性** | ブートストラップを何度実行しても状態が破壊されない |
| **宣言的** | 設定はファイルで宣言され、スクリプトにハードコードされない |
| **レイヤードメモリ** | L0（常に読み込まれるアイデンティティ）< 4KB；L1（オンデマンドナレッジ）< 16KB |
| **最小権限** | スキルとトークンは最小限の必要な権限のみ要求する |
| **監査証跡** | すべての変更は説明付きメッセージで git コミットされる |
| **再現性** | 同じブートストラップ → 同じエージェント状態、毎回同じ |
| **ツール優先書き込み** | すべてのメモリ書き込みは `memory` ツール経由、直接ファイル編集禁止 |

## スキルインストール

スキルは MyAgent Hub CLI を介してインストールされます：

```bash
# スキルを検索
bash /app/resources/skills/myagenthub/scripts/myagent-hub search "skill-name" --limit 5

# スキルをインストール
bash /app/resources/skills/myagenthub/scripts/myagent-hub install <slug>

# インストールを検証
cat /data/workspace/skills/<slug>/SKILL.md
```

**各スキルのインストール後チェックリスト：**
1. `SKILL.md` を読む — 何をするか理解する
2. 外部サービスにアクセスするスクリプトを確認
3. ハードコードされた秘密がないことを検証
4. スキルが正しく読み込まれることを確認

## クイックリファレンス

| タスク | コマンド |
|--------|----------|
| 完全なブートストラップ | `bash bootstrap/init.sh` |
| メモリのみシーディング | `bash bootstrap/seed-memory.sh` |
| スキルのみインストール | `bash bootstrap/install-skills.sh` |
| セットアップを検証 | `bash bootstrap/verify.sh` |
| クリーン状態にリセット | `git checkout -- . && git clean -fd` |

## コントリビューション

これは生きたプロジェクトです。改善するには：

1. フォークまたはブランチを作成
2. スキル定義、プリセット、スクリプトを追加/更新
3. 新しい MyAgent インスタンスでブートストラップをテスト
4. 変更を文書化して PR を提出

## ライセンス

MIT — 詳細は LICENSE ファイルを参照してください。

---

*この README は、人間オペレーターと AI エージェントの両方の主要ドキュメントです。ブートストラッププロセスが進化するにつれて、更新を継続してください。*