# Skills

MyAgent 預配置 skill 集合：Google Workspace 整合、S3 儲存服務等。

## 工具選擇

| CLI | 角色 | 來源 | 安裝方式 |
|-----|------|------|---------|
| **gog** | ✅ 主要工具 | [openclaw/gogcli](https://github.com/openclaw/gogcli) | GitHub release（Go 靜態二進位） |
| **gwscli** | ⚠️ 備用 | [Google 官方](https://developers.google.com/workspace/guides/workspace-cli) | 官方安裝腳本 |
| **aws cli** | ✅ S3 操作 | [AWS CLI](https://aws.amazon.com/cli/) | `pip install awscli` |

## Skills

| Skill | 用途 |
|-------|------|
| [`gog/`](gog/SKILL.md) | gog 核心指南：auth、安全規則、常用指令 |
| [`gog-gmail/`](gog-gmail/SKILL.md) | Gmail 操作（搜尋、讀取、寄送、標籤、篩選） |
| [`gog-inbox-triage/`](gog-inbox-triage/SKILL.md) | 收件匣分類工作流程 |
| [`gog-meeting-prep/`](gog-meeting-prep/SKILL.md) | 會議準備（行事曆事件、與會者、相關檔案） |
| [`gog-save-attachments/`](gog-save-attachments/SKILL.md) | 附件存檔（從 Gmail 下載，上傳到 Drive） |
| [`gwscli/`](gwscli/SKILL.md) | gwscli 完整指南：auth、headless 安全、常用指令 |
| [`s3/`](s3/SKILL.md) | S3 物件儲存操作（TWCC COS、AWS S3、MinIO、R2） |
| [`tinyurl-cli/`](tinyurl-cli/SKILL.md) | 網址縮短（TinyURL、is.gd、v.gd，免費 API 无需帳號） |

## 快速開始

### gog（主要）

```bash
# 安裝（Go 二進位檔）
mkdir -p ~/bin
curl -fsSL -o /tmp/gogcli.tar.gz \
  "https://github.com/openclaw/gogcli/releases/download/v0.52.0/gogcli_0.52.0_linux_amd64.tar.gz"
tar xzf /tmp/gogcli.tar.gz -C ~/bin
export PATH="$HOME/bin:$PATH"

# 驗證
gog --version

# OAuth 設定（headless 環境）
gog auth add user@example.com --services gmail,drive --remote --step 1 --no-input
# → 複製 URL 到瀏覽器授權
# → 授權後複製 redirect URL（即使顯示 ERR_CONNECTION_REFUSED 也正常）
gog auth add user@example.com --services gmail,drive --remote --step 2 \
  --auth-url "http://127.0.0.1:PORT/oauth2/callback?code=..." --no-input

# 設定 keyring 密碼（headless 環境必須）
export GOG_KEYRING_PASSWORD="your-secure-password"

# 常用指令
gog gmail search "is:unread" --max 10
gog gmail get <messageId>
gog gmail send --to user@example.com --subject "測試" --body "內容"
gog drive ls --all --max 50
gog calendar events --today
```

### gwscli（備用）

```bash
# 安裝
curl -fsSL https://dl.google.com/workspace/cli/release/gwscli_install.sh | CLI_INSTALL_DIR="$HOME/.local/bin" bash
export PATH="$HOME/.local/bin:$PATH"

# 驗證
gwscli version

# OAuth 設定（headless 環境 — 需要 tmux）
tmux new-session -d -s gwscli 'gwscli auth login'
# → 複製 authorization URL 到瀏覽器
# → 授權後複製 redirect URL 貼回 tmux

# 常用指令
gwscli gmail search_threads --query="is:unread" --max 10
gwscli drive list_recent_files
gwscli calendar list_events --today
```

### s3

```bash
# 安裝 AWS CLI
pip install awscli

# 設定憑證 (~/.aws/credentials)
mkdir -p ~/.aws
cat > ~/.aws/credentials <<EOF
[default]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
EOF

# 設定 endpoint（TWCC COS 預設）
cat > ~/.aws/config <<EOF
[default]
region = us-east-1
output = json
s3 =
    addressing_style = path
    endpoint_url = https://cos.twcc.ai
EOF

# 常用指令
bash skills/s3/scripts/s3.sh ls-buckets
bash skills/s3/scripts/s3.sh ls my-bucket/prefix/
bash skills/s3/scripts/s3.sh upload ./file.txt s3://bucket/path/file.txt
bash skills/s3/scripts/s3.sh download s3://bucket/file.txt ./file.txt
bash skills/s3/scripts/s3.sh url s3://bucket/file.txt --expire 3600
```

### tinyurl-cli

```bash
# 無需安裝 — 純 curl API 呼叫，無依賴
# 直接使用
bash skills/tinyurl-cli/scripts/shorten.sh <url>           # 預設 tinyurl
bash skills/tinyurl-cli/scripts/shorten.sh <url> isgd      # is.gd
bash skills/tinyurl-cli/scripts/shorten.sh <url> vgd       # v.gd
```

## 安全原則

### 通用原則

- **禁止在腳本中執行互動式 auth 指令**：會導致阻塞
- **使用 tmux 或 `--remote` 模式**：保持 session 存活
- **人工確認 destructive 操作**：刪除、寄信等操作需要確認

### gog 注意事項

- 設定 `GOG_KEYRING_PASSWORD` 環境變數（不要用系統 keyring）
- `--remote --step 1/2` 是 headless OAuth 的正確方式
- `ERR_CONNECTION_REFUSED` 是正常的 — 複製 URL 中的 `code=` 參數即可

### gwscli 注意事項

- **必須在 tmux 中執行**：PKCE code_challenge 綁定 process session
- **每次 login 產生新的 code_challenge**：舊的 auth code 無法使用
- **process 不能中斷**：中斷後 code_verifier 遺失，需重新開始

## 疑難排解

### gog OAuth 失敗

```bash
# 檢查認證狀態
gog auth status

# 清除並重新登入
gog auth remove user@example.com
gog auth add user@example.com --services gmail --remote --step 1 --no-input
```

### gwscli OAuth 失敗

```bash
# 檢查認證狀態
gwscli auth status

# 清除憑證
gwscli auth logout

# 重新開始（確保在 tmux 中）
tmux new-session -d -s gwscli 'gwscli auth login'
```

### 找不到 gog / gwscli

```bash
# 確認 PATH
echo $PATH
which gog
which gwscli

# 如果不在 PATH 中
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
```

## 參考資源

- [gog (openclaw/gogcli) GitHub](https://github.com/openclaw/gogcli)
- [Google Workspace CLI 官方文件](https://developers.google.com/workspace/guides/workspace-cli)
- [Google Cloud Console](https://console.cloud.google.com/)
- [OAuth 2.0 設定指南](https://developers.google.com/workspace/guides/configure-oauth-consent)
- [AWS CLI](https://aws.amazon.com/cli/)
- [TWCC COS](https://cos.twcc.ai)
