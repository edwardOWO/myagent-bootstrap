---
name: gog-setup
description: "Initialize gog Google Workspace auth via tmux. Generates consent URLs for selected services, handles OAuth flow with --manual mode, and verifies token status. One-step, no mistakes."
---

# gog-setup

Automate Google Workspace service initialization using the `gog` CLI with
tmux-based `--manual` auth to prevent disconnection during the OAuth flow.

## When to use

- User wants to set up gog auth for Google Workspace services
- User needs to re-authorize expired tokens
- User wants to add a new Google account
- User asks to initialize Gmail, Calendar, Drive, Chat, etc.

## Prerequisites

- `gog` CLI installed (check: `~/bin/gog --version`)
- tmux available for detached auth sessions
- `GOG_KEYRING_PASSWORD` set in `~/.bashrc` (required for every gog command)

### Check credential status

```bash
export GOG_KEYRING_PASSWORD="<from ~/.bashrc>"
gog auth credentials list
```

If empty ("No OAuth client credentials stored"), run **Step 0** first.
If credentials exist, skip to **Step 2**.

## Critical rules (lessons learned — do NOT skip)

1. **ALWAYS `export GOG_KEYRING_PASSWORD`** before any `gog auth` command.
   Without it: `no TTY available for keyring file backend password prompt`.
   This is set in `~/.bashrc` by `install-skills.sh`.

2. **ALWAYS use `--manual` flag** in the agent sandbox.
   Default mode opens a browser + starts HTTP listener on localhost, which
   fails silently (sandbox has no browser, callback URL unreachable).
   `--manual` prints the URL, then waits for the user to paste back the
   callback URL from their browser.

3. **ALWAYS use `-J` flag** with `tmux capture-pane`.
   Without `-J`, URLs are hard-wrapped and truncated → "Invalid OAuth Request".

4. **NEVER reuse a pasted callback URL** if you started a NEW auth session.
   Each `gog auth add` generates a new PKCE code_challenge + state. Old
   codes are invalid. Start fresh and generate a new URL.

5. **ALWAYS use dedicated tmux socket** (`-L "socket-name"`) to avoid
   conflicting with the user's tmux sessions.

## Workflow

### Step 0: First-time credential setup (Personal mode)

If `gog auth credentials list` shows no credentials, use Personal mode setup.
This creates a Google Cloud project and Desktop OAuth client in one page.

```bash
export GOG_KEYRING_PASSWORD="<from ~/.bashrc>"

# Run in tmux to prevent disconnection
TMUX_SOCKET="gog-setup-$$"
tmux -L "$TMUX_SOCKET" new-session -d -s setup -x 200 -y 50
tmux -L "$TMUX_SOCKET" send-keys -t setup \
  "gog auth setup EMAIL --personal --services SERVICES" Enter
sleep 5
tmux -L "$TMUX_SOCKET" capture-pane -t setup -p -J -S - 2>/dev/null | grep -v "^$"
```

The output contains a `personal_url` — give this to the user. They must:

1. **Open the URL** — browser must be signed in as the target Google account
   (or use a private window)
2. **Choose or create a project** — keep "Desktop app" and
   "Use this client for an AI-powered agent", click Continue
3. **Download JSON** — click "Download JSON" in the "OAuth client created"
   dialog before closing it (the secret can't be shown again)
4. **Provide the downloaded file** — tell the agent the path to the
   `client_secret_*.json` file

Then store credentials:

```bash
export GOG_KEYRING_PASSWORD="<from ~/.bashrc>"
gog auth credentials set /path/to/client_secret_*.json
```

**Important notes:**
- Only the account that created the client can authorize (client_user_mismatch otherwise)
- Personal mode uses whichever Google Account is active in the browser
- The user downloads the complete JSON with client_secret — never hand-create it

### Step 1: Ask which services + account

Present the available services to the user:

```
Available Google Workspace services:
  • gmail      — Gmail (mail search, read, send, reply)
  • calendar   — Google Calendar (events, calendars)
  • chat       — Google Chat (spaces, messages)
  • drive      — Google Drive (files, folders, upload)
  • docs       — Google Docs (read, write, update)
  • sheets     — Google Sheets (read, write, batch-update)
  • slides     — Google Slides
  • contacts   — Google Contacts (people directory)
  • tasks      — Google Tasks
  • meet       — Google Meet
  • forms      — Google Forms
  • sites      — Google Sites
  • photos     — Google Photos
  • youtube    — YouTube
  • classroom  — Google Classroom
  • people     — People API
  • appscript  — Apps Script
  • analytics  — Google Analytics
  • searchconsole — Search Console
  • driveactivity — Drive Activity
  • drivelabels — Drive Labels
  • keep       — Google Keep (Workspace only)
  • groups     — Google Groups (Workspace only)
  • admin      — Google Admin (Workspace only)

Or use "all-user" for all default services (excludes ads).
```

Ask the user to select:
1. Services (comma-separated) or "all-user"
2. Google account email

### Step 2: Start tmux auth session (with --manual)

**Always use tmux + --manual** to prevent disconnection and handle the
sandbox environment correctly:

```bash
export GOG_KEYRING_PASSWORD="<from ~/.bashrc>"

TMUX_SOCKET="gog-auth-$$"
tmux -L "$TMUX_SOCKET" new-session -d -s auth -x 200 -y 50
tmux -L "$TMUX_SOCKET" send-keys -t auth \
  "export GOG_KEYRING_PASSWORD=myagent-gog-2026 && gog auth add EMAIL --services SERVICES --force-consent --manual" Enter
```

**Why `--manual`:**
- Default mode tries to open a browser (fails in sandbox) and starts an
  HTTP listener on localhost (callback unreachable from user's browser).
- `--manual` mode prints the consent URL, then waits at a prompt for the
  user to paste back the full redirect URL.

### Step 3: Capture consent URL

Wait 3-5 seconds, then capture the pane output:

```bash
sleep 5
URL=$(tmux -L "$TMUX_SOCKET" capture-pane -t auth -p -J -S - 2>/dev/null | \
  grep -oE 'https://accounts\.google\.com[^ ]+' | tail -1)
```

**Critical**: `-J` flag is mandatory — without it, URLs are hard-wrapped
and truncated, causing "Invalid OAuth Request" errors.

Verify the URL contains `response_type`:

```bash
if [[ "$URL" != *"response_type"* ]]; then
  echo "ERROR: Captured URL is malformed (missing response_type)"
  # Re-capture or restart auth
fi
```

### Step 4: Present URL to user

Share the consent URL with the user. Tell them:

1. Open the URL in a browser signed into their Google account
2. May see "Google hasn't verified this app" — click **Continue**
   (NOT "Back to safety")
3. After authorization, the browser will redirect to a
   `http://127.0.0.1:<port>/oauth2/callback?code=...` URL
4. **The page will show "This site can't be reached" — THIS IS EXPECTED**
5. Copy the FULL URL from the browser's address bar and paste it back

### Step 5: Paste callback URL into tmux

When the user provides the callback URL, paste it into the tmux session:

```bash
tmux -L "$TMUX_SOCKET" send-keys -t auth \
  "FULL_CALLBACK_URL" Enter
```

Then wait and capture the result:

```bash
sleep 5
tmux -L "$TMUX_SOCKET" capture-pane -t auth -p -J -S - 2>/dev/null | tail -15
```

Expected success output:
```
email   user@example.com
services  calendar,drive,gmail
client  default
```

### Step 6: Verify auth

```bash
export GOG_KEYRING_PASSWORD="<from ~/.bashrc>"
gog auth doctor --check
```

Confirm:
- `status` = `ok`
- `refresh.default.EMAIL` = `refresh token exchange succeeded`
- No errors

Then test with a real API call:

```bash
gog gmail labels list --json --results-only 2>&1 | head -3
gog calendar calendars --json --results-only 2>&1 | head -3
gog drive search test --json --results-only 2>&1 | head -3
```

### Step 7: Cleanup

```bash
tmux -L "$TMUX_SOCKET" kill-server 2>/dev/null || true
```

## Complete one-shot example

```bash
# === Pre-check ===
export GOG_KEYRING_PASSWORD="myagent-gog-2026"

# === If no credentials, run first (one-time) ===
# gog auth credentials set /path/to/client_secret_*.json

# === Auth flow ===
TMUX_SOCKET="gog-auth-$$"
tmux -L "$TMUX_SOCKET" new-session -d -s auth -x 200 -y 50
tmux -L "$TMUX_SOCKET" send-keys -t auth \
  "export GOG_KEYRING_PASSWORD=myagent-gog-2026 && gog auth add user@example.com --services gmail,calendar,drive --force-consent --manual" Enter

# Capture URL
sleep 5
URL=$(tmux -L "$TMUX_SOCKET" capture-pane -t auth -p -J -S - 2>/dev/null | \
  grep -oE 'https://accounts\.google\.com[^ ]+' | tail -1)

# Give URL to user, wait for callback URL, then paste:
tmux -L "$TMUX_SOCKET" send-keys -t auth \
  "http://127.0.0.1:PORT/oauth2/callback?state=...&code=..." Enter

# Verify
sleep 5
tmux -L "$TMUX_SOCKET" capture-pane -t auth -p -J -S - 2>/dev/null | tail -10

# Cleanup
tmux -L "$TMUX_SOCKET" kill-server 2>/dev/null
gog auth doctor --check
```

## Troubleshooting

| Issue | Cause | Solution |
|-------|-------|----------|
| `no TTY available for keyring` | `GOG_KEYRING_PASSWORD` not set | `export GOG_KEYRING_PASSWORD=<value>` |
| URL not captured | Wait too short | Increase `sleep` to 5-8s, re-capture pane |
| URL truncated | Missing `-J` flag on capture-pane | Always use `tmux capture-pane -p -J` |
| "Invalid OAuth Request" | URL is truncated or expired | Restart auth flow, re-capture URL |
| Callback URL pasted but no response | Used default mode instead of `--manual` | Restart with `--manual` flag |
| Pasted callback URL doesn't work | URL from a PREVIOUS auth session | Start fresh `gog auth add`, get new URL |
| "This site can't be reached" after auth | **Expected behavior** | This is normal — paste the URL back to agent |
| Timeout expired | Auth took too long | Restart auth, complete browser flow faster |
| Wrong account selected | Browser logged into different account | Use private window, or add `login_hint` to URL |
| Scope narrowing on reauth | Default merge behavior | Use `--force-consent` flag |
| `credentials list` empty but auth works | Credentials in different `GOG_HOME` | Check `gog auth doctor --check` |

## Safety notes

- Never print OAuth tokens or secrets
- Use `--no-input` in automation to fail on prompts
- Preserve broad service access on reauth unless user explicitly requests
  narrower scope
- `all-user` excludes Google Ads (requires passkey enrollment)
- For read-only testing, use `--readonly` flag
- Kill all leftover tmux sessions after completion