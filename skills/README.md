# Google Workspace Skills

使用 `gwscli` CLI 整合 Google Workspace 服務（Gmail、Calendar、Drive、Docs、Sheets、Chat、Tasks 等 24 個服務）。

## Skills

| Skill | 用途 |
|-------|------|
| [`gwscli/`](gwscli/SKILL.md) | 完整 gwscli 指南：auth、headless 安全、常用指令、skills 管理 |

## 快速開始

### 1. 安裝 gwscli

```bash
# Linux/macOS（官方安裝腳本）
curl -fsSL https://dl.google.com/workspace/cli/release/gwscli_install.sh | CLI_INSTALL_DIR="$HOME/.local/bin" bash

# 驗證安裝
gwscli version
```

### 2. OAuth 設定

#### 方法 A：使用 Google 預設 OAuth client（推薦）

```bash
# 直接登入（使用內建 OAuth client）
gwscli auth login
```

#### 方法 B：使用自訂 GCP OAuth client

1. 前往 [Google Cloud Console](https://console.cloud.google.com/auth/overview/personal?apis=ws,wsmcp,tasksmcp&clientType=desktop&isAgent=true)
2. 建立 Desktop app OAuth client
3. **重要**：勾選 "Use this client for an AI-powered agent"
4. 下載 JSON 憑證檔

```bash
# 註冊自訂 OAuth client
gwscli auth setup --oauth_client_file=/path/to/client_secret.json

# 登入
gwscli auth login
```

### 3. Headless 環境授權（重要）

在 headless 或容器環境中，`gwscli auth login` 需要特殊處理：

```bash
# 1. 在 tmux session 中執行 login（保持 process 存活）
tmux new-session -d -s gwscli 'gwscli auth login'

# 2. 複製 authorization URL 到本地瀏覽器開啟
# 3. 授權後，瀏覽器會 redirect 到 http://127.0.0.1:<port>/...
# 4. 複製完整的 redirect URL（頁面會顯示「無法連線」，這是正常的）
# 5. 將 URL 貼回 tmux session 完成授權
tmux attach -t gwscli
# 貼上 URL 後按 Enter
```

### 4. 常用指令

```bash
# 搜尋未讀郵件
gwscli gmail search_threads --query="is:unread" --max 10

# 讀取郵件
gwscli gmail get_message --messageId <messageId>

# 搜尋有附件的郵件
gwscli gmail search_threads --query="has:attachment" --max 10

# 查看行事曆
gwscli calendar list_events --today

# 列出 Drive 檔案
gwscli drive list_recent_files

# 搜尋 Drive 檔案
gwscli drive search_files --query="title contains 'report'"

# 寄信
gwscli gmail send_message --to "user@example.com" --subject "測試" --body "內容"
```

## 安全原則

### Headless 環境注意事項

- **禁止在腳本中執行 `gwscli auth login`**：這是互動式指令，會導致無限阻塞
- **使用 tmux 保持 session**：確保 OAuth callback listener 不會被 kill
- **PKCE code 綁定 session**：每次 `auth login` 產生新的 code_challenge，舊的 auth code 無法使用
- **人工確認-destructive 操作**：CLI 會攔截寫入操作並提示確認

### 唯讀模式

```bash
# 只授權唯讀 scopes
gwscli auth login --bundle=readonly

# 特定服務唯讀
gwscli auth login gmail --bundle=readonly
```

## 進階使用

詳細指令和範例請參考 [`gwscli/SKILL.md`](gwscli/SKILL.md)。

### 查看命令幫助

```bash
# 查看所有命令
gwscli --help

# 查看特定服務命令
gwscli gmail --help

# 查看特定命令參數
gwscli gmail send_message --help

# 查看輸出 schema
gwscli gmail send_message --schema
```

### 管理 Agent Skills

```bash
# 列出可用 skills
gwscli skills list

# 安裝 skills 到指定目錄
gwscli skills install --dir ~/.agents/skills
```

## 疑難排解

### OAuth 授權失敗

```bash
# 檢查認證狀態
gwscli auth status

# 重新整理 token
gwscli auth refresh

# 登出並清除憑證
gwscli auth logout

# 重置 OAuth client 設定
gwscli auth reset
```

### No OAuth Client Configured

```bash
# 錯誤訊息：no OAuth client credentials configured
# 解決方法：
# 1. 使用預設 OAuth client：直接執行 gwscli auth login
# 2. 或註冊自訂 client：gwscli auth setup --oauth_client_file=<path>
```

### PKCE / Authorization Code Mismatch

```bash
# 錯誤：Authorization fails or token exchange fails after pasting URL
# 原因：每次 gwscli auth login 產生新的 code_challenge
# 解決：必須使用「當前」login session 的 authorization URL
```

### Headless 環境超時

```bash
# 問題：gwscli auth login 阻塞超時
# 原因：process 被 kill 或 stdin 非互動式
# 解決：使用 tmux 保持 session
tmux new-session -d -s gwscli 'gwscli auth login'
tmux attach -t gwscli
```

## 參考資源

- [Google Workspace CLI 官方文件](https://developers.google.com/workspace/guides/workspace-cli)
- [gwscli GitHub](https://github.com/googleworkspace/gwscli)
- [Google Cloud Console](https://console.cloud.google.com/)
- [OAuth 2.0 設定指南](https://developers.google.com/workspace/guides/configure-oauth-consent)

## 與 gog 的差異

| 特性 | gog | gwscli |
|------|-----|--------|
| 來源 | 第三方（steipete/gogcli） | Google 官方 |
| 安裝 | `bun install -g @autonia/gog` | 官方安裝腳本 |
| 支援服務 | 6 個（Gmail、Calendar、Drive、Docs、Sheets、Contacts） | 24 個（含 Chat、Tasks、Slides 等） |
| OAuth | 需要自訂 GCP client | 可使用預設 client |
| 狀態 | 2027/2/1 後逐漸淘汰 | 官方支援，持續更新 |
| Agent Skills | 5 個 | 24 個（每個服務一個） |

**遷移建議**：2027/2/1 前將所有 gog workflow 切換到 gwscli。