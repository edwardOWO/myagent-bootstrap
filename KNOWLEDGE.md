# Knowledge Base

<!-- L1 Warm storage — read on demand when Knowledge Summary signals relevance -->
<!-- Target: < 16KB. Dream promotes/evicts entries from Recent (~14 days). -->

## Recent

<!-- Short-term timestamped notes. Dream auto-promotes durable entries to other sections. -->
<!-- Format: - [YYYY-MM-DD] content -->

## Lessons

<!-- Error → fix patterns: [context] → [what fails] → [what works] -->
<!-- Format: - [context] → [what fails] → [what works] -->
- gogcli auth: hand-created credentials.json from Cloud Console → "要求無效"/invalid client (partial file lacks client_secret) → always use `gog auth setup <email> --personal` Personal-mode flow; user downloads complete client_secret JSON
- npm @autonia/gog@0.1.0 stub → broken OAuth (no client_secret field) → install real binary from openclaw/gogcli releases (e.g. v0.52.0) to ~/bin/gog
- env vars for non-interactive agent shells → exports appended to ~/.bashrc bottom never run (file returns early at interactive check) → use wrapper script ~/bin/gog that exports password then calls ~/bin/gog.real
- capture-pane URL extraction → hard-wrapped URLs produce truncated consent URLs → always use `tmux capture-pane -p -J` (join) or `grep -oE 'https://...'`
- non-interactive bash tool → ~/.bashrc, ~/.profile, ~/.bash_profile all fail to export → wrapper script is the only reliable solution for env vars needed by CLI tools

## Decisions

<!-- Technical choices with rationale -->
<!-- Format: - Chose X over Y: reason -->
- Google/Gmail auth for any account: use gogcli (openclaw/gogcli Go binary), Personal mode setup + manual loopback OAuth. Never reuse stored credentials across accounts.
- Generic new-account playbook (applies to ANY user):
  1. ASK the user which email to register — never assume from memory/history
  2. `gog auth setup <their-email> --personal` → give the user the personal_url
  3. User signs in as THEIR Google account, keeps Desktop app + "AI-powered agent", downloads client_secret JSON
  4. Agent: `gog auth credentials set <json>` → manual loopback flow (tmux session, paste callback URL)
  5. Verify: `gog auth doctor --check` + `gog gmail search "newer_than:1d" --max 1`
- Keyring password (GOG_KEYRING_PASSWORD) is machine-level: persists in ~/.bashrc, shared across accounts, never printed or stored in memory
- Privacy rule: do not record account emails, client IDs, project IDs, or secrets in memory files — these apply to whoever the current user is

## Preferences

<!-- User working preferences -->
- 長網址處理：輸出或分享長網址時，一律先用 tinyurl-cli skill 縮短（`bash skills/tinyurl-cli/scripts/shorten.sh <url>`，預設 TinyURL，可選 isgd/vgd），再提供短網址
- 短網址服务備援順序：tinyurl → isgd → vgd（前者失敗時自動切換）

## Projects

<!-- Architecture, stack, conventions per project -->
<!-- Format: - project-name: stack, key decisions, conventions -->