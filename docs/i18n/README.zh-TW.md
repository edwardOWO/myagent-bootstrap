# myagent-bootstrap

> Agent 初始化套件 — 為 MyAgent 實例引導記憶、技能與預設配置，遵循業界最佳實踐。

**語言 / Language / 言語:** [English](../../README.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md)

---

## 這是什麼？

`myagent-bootstrap` 是一個結構化專案，提供 **預配置的技能、記憶種子與初始化工作流程** 給 MyAgent 實例使用。當新的 MyAgent Agent 啟動（或需要重新初始化）時，它會讀取此倉庫以了解：

1. **要安裝哪些技能** 以及如何配置它們
2. **要種子什麼記憶上下文**（身份、偏好、知識庫）
3. **如何引導工作區** 進入生產狀態

## 倉庫結構

```
myagent-bootstrap/
├── README.md                ← 您就在這裡（Agent 入口點）
├── MEMORY.md                ← L0 身份與偏好模板
├── KNOWLEDGE.md             ← L1 知識庫模板
├── skills/                  ← 預配置的技能定義（透過 Hub 安裝）
├── presets/                 ← 預設配置
│   ├── identity.md          ← Agent 身份模板（名稱、角色、時區、語言）
│   ├── preferences.md       ← 使用者偏好預設
│   └── environment.md       ← 工作區與執行時預設
├── bootstrap/               ← 引導腳本與工作流程
│   ├── init.sh              ← 一次性完整初始化
│   ├── seed-memory.sh       ← 記憶種子（L0 + L1 + HISTORY）
│   ├── install-skills.sh    ← 透過 MyAgent Hub 安裝技能
│   └── verify.sh            ← 引導後驗證檢查
└── docs/
    ├── i18n/                ← 多語言 README
    ├── architecture.md      ← 系統架構與資料流
    ├── best-practices.md    ← 此處應用的業界標準
    └── agent-guide.md       ← Agent 閱讀此倉庫的詳細指南
```

## 給 Agent：如何初始化

當您（AI Agent） encounter 此倉庫時，請遵循以下步驟：

### 第一步 — 讀取此文件

您已經在這裡了。✅ 此 README 是您的入口點。

### 第二步 — 理解目標

目標是將 **空白的 MyAgent 實例** 轉變為 **已配置、高效的 Agent**，方法是：

- 透過 MyAgent Hub 安裝相關技能
-  Seeds 記憶檔案（L0 + L1）並建立正確結構
- 建立工作區目錄結構

### 第三步 — 執行引導

```bash
# 選項 A：執行完整引導腳本
bash bootstrap/init.sh

# 選項 B：逐步執行（建議首次設定使用）
bash bootstrap/seed-memory.sh      # 建立記憶檔案
bash bootstrap/install-skills.sh   # 從 Hub 安裝技能
bash bootstrap/verify.sh           # 驗證一切正常
```

### 第四步 — 驗證

```bash
bash bootstrap/verify.sh
```

檢查項目：
- [ ] 記憶檔案存在於 `memory/MEMORY.md`、`memory/KNOWLEDGE.md`、`memory/HISTORY.md`
- [ ] L0 大小 < 4KB，L1 大小 < 16KB
- [ ] 技能目錄存在且已安裝技能
- [ ] 工作區結構正確

## 記憶架構（MyAgent 原生）

MyAgent 使用 **三檔、雙層** 記憶系統。這是权威規格 — 所有引導流程都精確遵循它。

### 檔案佈局

| 檔案 | 層級 | 載入？ | 目標大小 | 用途 |
|------|------|--------|----------|------|
| `memory/MEMORY.md` | **L0 — 熱** | 永遠在 system prompt 中 | < 4KB | 身份、偏好、active context、知識摘要 |
| `memory/KNOWLEDGE.md` | **L1 — 溫** | 按需讀取 | < 16KB | 教訓、決策、專案事實、近期筆記 |
| `memory/HISTORY.md` | **日誌** | 永不（僅搜尋） | 無限制 | Session 索引 — 透過 `sys(op="sessions.search")` 搜尋 |

### L0: MEMORY.md 結構

三個固定 section。兩個由 **Dream**（背景整合）自動維護：

```markdown
# User
- Name: <agent-name>
- Role: <primary-role>
- Timezone: <IANA-timezone>
- Language: <primary-language>
- Communication style: <concise|detailed>
- Code style: <preferred-languages, formatting>

# Active Context
<!-- Dream 自動維護 — 切勿手動編輯 -->
<!-- Dream 從近期 session 標題推斷；移除 > 14 天的條目 -->

# Knowledge Summary
<!-- Dream 自動維護 — 切勿手動編輯 -->
<!-- 告訴您 KNOWLEDGE.md 中有什麼，讓您知道何時讀取 -->
```

**規則：**
- `# User` — 引導期間透過 `memory(add, target="memory", content="...")` 填寫
- `# Active Context` — **切勿手動編輯**；Dream 每次執行都會覆蓋
- `# Knowledge Summary` — **切勿手動編輯**；Dream 每次執行都會重建
- 總大小保持 < 4KB — 只有身份 + active context

### L1: KNOWLEDGE.md 結構

四個 section，按持久性組織：

```markdown
## Recent
<!-- 短期、帶時間戳。Dream 自動 promote 持久條目，evict 過期條目（~14 天） -->
- [2026-04-30] Auth middleware: switched from cookie to Bearer token

## Lessons
<!-- 錯誤 → 修復模式：[context] → [what fails] → [what works] -->
- TypeScript: enable noUncheckedIndexedAccess for array safety

## Decisions
<!-- 技術選擇附理由 -->
- Chose Hono over Express: better Bun support, typed routes

## Projects
<!-- 每個專案的架構、stack、慣例 -->
- project-x: Bun + Hono + React 19, JWT auth, SQLite
```

**規則：**
- `## Recent` — 短期筆記；Dream 在 ~14 天後自動 promote 到其他 section
- `## Lessons` — 僅錯誤→修復模式
- `## Decisions` — 技術選擇附理由
- `## Projects` — 每個專案一個區塊
- 總大小保持 < 16KB

### 記憶工具（所有寫入必須使用）

**所有記憶寫入必須使用 `memory` 工具** — 切勿直接寫入檔案：

```
# 添加身份/偏好 → L0
memory(action="add", target="memory", content="Prefers concise responses, no emoji")

# 添加知識 → L1（預設到 ## Recent）
memory(action="add", target="knowledge", content="Docker bridge DNS fails — use --network host")

# 添加到特定 section → L1
memory(action="add", target="knowledge", section="Lessons", content="TypeScript: enable noUncheckedIndexedAccess")
memory(action="add", target="knowledge", section="Decisions", content="Chose Hono over Express: better Bun support")

# 更新現有條目
memory(action="edit", target="knowledge", match="old text", content="new text")

# 刪除條目（空 content）
memory(action="edit", target="knowledge", match="stale entry", content="")
```

工具會強制執行容量限制、防止注入、並自動為 Recent 條目加上日期。

### 何時更新記憶

**更新 L0（`target="memory"`）：**
- 使用者身份（"My name is Alice"、"UTC+9"）
- 溝通偏好（"Prefer concise responses"、"No emoji"）
- 工具/工作流程偏好（"Always use bun not npm"）

**更新 L1（`target="knowledge"`）：**
- 遇到並修復的錯誤 → `section="Lessons"`
- 做出的技術決策 → `section="Decisions"`
- 專案架構與慣例 → `section="Projects"`
- 任何可能對未來 session 有幫助的學習 → 預設到 `## Recent`

**切勿手動更新：**
- `# Active Context` — Dream 管理
- `# Knowledge Summary` — Dream 管理

### 何時讀取 KNOWLEDGE.md

檢查 system prompt 中的 `# Knowledge Summary`。在以下情況讀取完整檔案：
- 開始處理已知專案（ recalls 架構與決策）
- 遇到可能是已知模式的錯誤
- 使用者提及過去決策或工作
- 摘要提及與當前任務相關的主題

### Dream（背景整合）

Dream 在 session 摘要後執行，並可選地在 24h cron 上執行。它：
- 保持 MEMORY.md < 4KB，重建 Knowledge Summary
- Promote/evict KNOWLEDGE.md Recent 條目（~14 天）
- 合併重複、清理噪音、將冗長條目改寫為緊湊 bullet
- 將身份/偏好條目移入 `# User`（如果在其他位置找到）

### 搜尋 past sessions

兩個層級 — 依需求選擇：

| 問題 | 方法 |
|------|------|
| "我们對 X 知道什麼？"（事實、決策） | 讀取 `memory/KNOWLEDGE.md` |
| "哪個 session / 何時 / 我們說了什麼？" | `sys(op="sessions.search")` → `sys(op="sessions.show")` |

```
sys(op="sessions.search", args={ query: "docker networking" })
sys(op="sessions.show", args={ session_id: "sess_abc" })
```

使用使用者自己的措辭查詢 — 他們的 recalls 措辭echoes 索引的訊息。

## 設計原則

此專案遵循 Agent 初始化的業界最佳實踐：

| 原則 | 實作方式 |
|------|----------|
| **冪等性** | 引導可執行多次而不會破壞狀態 |
| **宣告式** | 配置在檔案中宣告，而非硬編碼在腳本中 |
| **分層記憶** | L0（always-loaded 身份）< 4KB；L1（按需知識）< 16KB |
| **最小權限** | 技能和 token 請求最小必要權限 |
| **稽核軌跡** | 所有變更都以描述性訊息 commit 到 git |
| **可重現** | 相同的引導 → 相同的 Agent 狀態，每次都是如此 |
| **工具優先寫入** | 所有記憶寫入透過 `memory` 工具，切勿直接編輯檔案 |

## 技能安裝

技能透過 MyAgent Hub CLI 安裝：

```bash
# 搜尋技能
bash /app/resources/skills/myagenthub/scripts/myagent-hub search "skill-name" --limit 5

# 安裝技能
bash /app/resources/skills/myagenthub/scripts/myagent-hub install <slug>

# 驗證安裝
cat /data/workspace/skills/<slug>/SKILL.md
```

**每個技能安裝後檢查清單：**
1. 閱讀 `SKILL.md` — 了解它做什麼
2. 檢查訪問外部服務的腳本
3. 驗證沒有硬編碼的秘密
4. 確認技能正確載入

## 快速參考

| 任務 | 命令 |
|------|------|
| 完整引導 | `bash bootstrap/init.sh` |
| 僅種子記憶 | `bash bootstrap/seed-memory.sh` |
| 僅安裝技能 | `bash bootstrap/install-skills.sh` |
| 驗證設定 | `bash bootstrap/verify.sh` |
| 重設為乾淨狀態 | `git checkout -- . && git clean -fd` |

## 貢獻

這是一個活著的專案。要改進它：

1. Fork 或建立 branch
2. 新增/更新技能定義、預設或腳本
3. 在 fresh MyAgent 實例上測試引導
4. 提交 PR 並記錄变更

## 授權

MIT — 詳見 LICENSE 檔案。

---

*此 README 是人類操作者和 AI Agent 的主要文件。隨著引導流程的演进，請保持更新。*