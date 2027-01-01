# Google Workspace Skills

使用 `gog` CLI 整合 Google Workspace 服務（Gmail、Calendar、Drive、Docs、Sheets、Contacts）。

## Skills

| Skill | 用途 |
|-------|------|
| [`gog/`](gog/SKILL.md) | 核心 CLI 指南：auth、safety rules、常用指令 |
| [`gog-gmail/`](gog-gmail/SKILL.md) | Gmail 操作：搜尋、讀取、發送、標籤、filters |
| [`gog-inbox-triage/`](gog-inbox-triage/SKILL.md) | 收件匣整理：優先順序、分類、草擬回覆 |
| [`gog-meeting-prep/`](gog-meeting-prep/SKILL.md) | 會議準備：行事曆事件、與會者、相關檔案 |
| [`gog-save-attachments/`](gog-save-attachments/SKILL.md) | 附件存檔：下載 Gmail 附件、上傳到 Drive |

## 快速開始

### 1. 安裝 gog CLI

```bash
# Linux/macOS
curl -fsSL https://github.com/steipete/gogcli/releases/latest/download/gog_linux_amd64.tar.gz | tar xz
sudo mv gog /usr/local/bin/

# 驗證安裝
gog --version
```

### 2. OAuth 設定

```bash
# 檢查憑證
gog auth credentials list

# 新增帳號（會開啟瀏覽器授權）
gog auth add user@example.com --services all-user --force-consent

# 驗證
gog auth list --check --json
```

### 3. 常用指令

```bash
# 搜尋未讀郵件
gog --readonly --gmail-no-send --account user@example.com gmail search 'is:unread' --max 10 --json

# 讀取郵件
gog --readonly --gmail-no-send --account user@example.com gmail get <messageId> --json

# 搜尋有附件的郵件
gog --readonly --gmail-no-send --account user@example.com gmail search 'has:attachment' --max 10 --json

# 查看行事曆
gog --readonly --account user@example.com calendar events --today --json

# 列出 Drive 檔案
gog --readonly --account user@example.com drive ls --max 20 --json
```

## 安全原則

- **`--readonly`**: 唯讀模式，不會修改 Google 資料
- **`--gmail-no-send`**: 禁止發送郵件（除非明確需要）
- **`--no-input`**: 自動化模式，避免交互式提示
- **`--dry-run`**: 測試寫入操作（支援的指令）
- **`--json --wrap-untrusted`**: Agent 可解析的輸出格式

## 進階使用

詳細指令和範例請參考各 skill 的 `SKILL.md`：

- [gog/SKILL.md](gog/SKILL.md) — 完整 CLI 指南
- [gog-gmail/SKILL.md](gog-gmail/SKILL.md) — Gmail 指令列表
- [gog-inbox-triage/SKILL.md](gog-inbox-triage/SKILL.md) — 收件匣整理流程
- [gog-meeting-prep/SKILL.md](gog-meeting-prep/SKILL.md) — 會議準備流程
- [gog-save-attachments/SKILL.md](gog-save-attachments/SKILL.md) — 附件存檔流程

## 疑難排解

### OAuth 授權失敗

```bash
# 檢查憑證設定
gog auth doctor --check --json --no-input

# 重新授權
gog auth remove user@example.com
gog auth add user@example.com --services all-user --force-consent
```

### Keyring 問題

```bash
# 使用 file backend
export GOG_KEYRING_BACKEND=file
export GOG_KEYRING_PASSWORD=your-password

# 或檢查現有 keyring
gog auth list --check --json
```

### Token 過期

```bash
# 檢查狀態
gog auth list --check --json

# 重新授權（保留服務範圍）
gog auth add user@example.com --services all-user --force-consent
```

## 參考資源

- [gog GitHub](https://github.com/steipete/gogcli)
- [gog 文件](https://github.com/steipete/gogcli/tree/main/docs)
- [Google Cloud Console](https://console.cloud.google.com/apis/dashboard)
