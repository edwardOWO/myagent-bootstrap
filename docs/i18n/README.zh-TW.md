# myagent-bootstrap

> Agent 初始化套件 — 為 MyAgent 实例引导记忆、技能与预设配置，遵循业界最佳实践。

**語言 / Language / 言語:** [English](../../README.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md)

---

## 這是什麼？

`myagent-bootstrap` 是一個結構化專案，提供 **預配置的技能、記憶種子與初始化工作流程** 給 MyAgent 实例使用。當新的 MyAgent Agent 啟動（或需要重新初始化）時，它会讀取此倉庫以了解：

1. **要安裝哪些技能** 以及如何配置它們
2. **要种子什麼記憶上下文**（身份、偏好、知識庫）
3. **如何引導工作區** 進入生產狀態

## 倉庫結構

```
myagent-bootstrap/
├── README.md              ← 您就在這裡（Agent 入口點）
├── MEMORY.md              ← L0 身份與偏好模板
├── KNOWLEDGE.md           ← L1 知識庫模板
├── skills/                ← 預配置的技能定義
│   └── *.md               ← 技能 SKILL.md 文件（透過 MyAgent Hub 或本地安裝）
├── presets/               ← 预设配置
│   ├── identity.md        ← Agent 身份模板（名称、角色、時區、語言）
│   ├── preferences.md     ← 使用者偏好预设
│   └── environment.md     ← 工作區與執行時预设
├── bootstrap/             ← 引导脚本與工作流程
│   ├── init.sh            ← 一次性初始化脚本
│   ├── install-skills.sh  ← 技能安装工作流程
│   └── seed-memory.sh     ← 記憶种子工作流程
├── docs/                  ← 文件
│   ├── i18n/              ← 多語言 README
│   ├── architecture.md    ← 系統架構與資料流
│   ├── best-practices.md  ← 此处應用的業界標準
│   └── agent-guide.md     ← Agent 閱讀此倉庫的詳細指南
```

## 給 Agent：如何初始化

當您（AI Agent） encounter 此倉庫時，請遵循以下步驟：

### 第一步 — 讀取此文件

您已經在這裡了。✅ 此 README 是您的入口點。它告訴您這是什麼專案以及如何使用它。

### 第二步 — 理解目標

目標是將 **空白的 MyAgent 实例** 轉變為 **已配置、高效的 Agent**，方法是：

- 從 `skills/` 安裝相關技能
- 從 `presets/` 和 `MEMORY.md` / `KNOWLEDGE.md` 种子記憶
- 建立工作區結構

### 第三步 — 執行引导

```bash
# 选项 A：執行完整引导脚本
bash bootstrap/init.sh

# 选项 B：逐步執行（建議首次設定使用）
# 3a. 安裝技能
bash bootstrap/install-skills.sh

# 3b. 种子記憶
bash bootstrap/seed-memory.sh

# 3c. 配置工作區
# （遵循 presets/environment.md）
```

### 第四步 — 驗證

引导後，驗證：

- [ ] 技能已安裝且可載入（`load_skill` 正常運作）
- [ ] 記憶文件存在於預期路徑
- [ ] 工作區目錄結構正確
- [ ] Git remote 已配置（如適用）

## 設計原則

此專案遵循 Agent 初始化的業界最佳實踐：

| 原則 | 實作方式 |
|------|----------|
| **冪等性** | 引导可執行多次而不會破壞狀態 |
| **宣告式** | 配置在文件中宣告，而非硬編碼在脚本中 |
| **分層記憶** | L0（ always-loaded 身份）< 4KB；L1（按需知識）< 16KB |
| **最小權限** | 技能和 token 請求最小必要權限 |
| **稽核軌跡** | 所有變更都以描述性訊息 commit 到 git |
| **可重現** | 相同的引导 → 相同的 Agent 狀態，每次都是如此 |

## 記憶架構

MyAgent 使用雙層記憶系統：

```
┌─────────────────────────────────────────┐
│  L0: MEMORY.md（always 在 prompt 中）    │
│  - 身份（名称、角色、時區）               │
│  - -active context（当前專案）           │
│  - 使用者偏好                            │
│  大小目標：< 4KB                         │
├─────────────────────────────────────────┤
│  L1: KNOWLEDGE.md（按需讀取）            │
│  - 近期 session 筆記                     │
│  - learned lessons                      │
│  - 技術決策                              │
│  - 專案上下文                            │
│  大小目標：< 16KB                        │
└─────────────────────────────────────────┘
```

**种子規則：**
- L0 必须保持精簡 — 只有身份 + active context
- L1 随時間 append — 按 section 組織（Recent、Lessons、Decisions、Projects）
- 绝不在記憶文件中存储秘密（token、密碼）

## 技能安装

技能透過 MyAgent Hub CLI 安装：

```bash
# 搜尋技能
bash <hub-cli> search "skill-name" --limit 5

# 安裝技能
bash <hub-cli> install <slug>

# 驗證安装
cat <workspace>/skills/<slug>/SKILL.md
```

**每个技能安装後检查清單：**
1. 閱讀 `SKILL.md` — 了解它做什麼
2. 检查访问外部服务的脚本
3. 驗證没有硬編碼的秘密
4. 确认技能正确載入

## 预设配置

### 身份模板（`presets/identity.md`）

```markdown
# Agent 身份
Name: <agent-name>
Role: <primary-role>
Timezone: <IANA-timezone>
Language: <primary-language>
```

### 偏好模板（`presets/preferences.md`）

```markdown
# 使用者偏好
沟通风格：<concise|detailed>
代码风格：<preferred-languages, formatting>
审批政策：<auto|manual|hybrid>
```

## 快速参考

| 任務 | 命令 |
|------|------|
| 完整引导 | `bash bootstrap/init.sh` |
| 安裝所有技能 | `bash bootstrap/install-skills.sh` |
| 种子記憶 | `bash bootstrap/seed-memory.sh` |
| 驗證設定 | `bash bootstrap/verify.sh` |
| 重設為乾淨狀態 | `git checkout -- . && git clean -fd` |

## 貢獻

這是一個活著的專案。要改進它：

1. Fork 或建立 branch
2. 新增/更新技能定義、预设或脚本
3. 在 fresh MyAgent 实例上測試引导
4. 提交 PR 並記錄变更

## 授權

MIT — 詳見 LICENSE 文件。

---

*此 README 是人類操作者和 AI Agent 的主要文件。隨著引导流程的演进，请保持更新。*