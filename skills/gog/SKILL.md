---
name: gog
description: "Use the gog CLI when Google connectors lack an operation, shell automation needs stable JSON, or local Google auth needs inspection. Shared account, auth, output, and safety guidance for all gog service skills."
---

# gog

Use `gog` when built-in Google connectors are missing a feature, when shell
automation needs stable JSON, or when you need to inspect local Google auth
state before acting.

## Fast Path

```bash
gog --version
gog auth list --check --json --no-input
gog auth doctor --check --json --no-input
GOG_HELP=agent gog --help
gog schema --json
```

`GOG_HELP=agent` makes root help emit a compact automation contract and common
read-only recipes; commands and behavior stay unchanged. Machine output,
non-interactive behavior, stable exit codes, command guards, and
untrusted-content wrapping apply across the CLI. `schema` exposes command
syntax, stable exit codes, and effective safety state for automation.

For JSON output projection, `--fields` is accepted as an alias for `--select` on
commands that do not define their own API field-mask `--fields`; commands with a
local field-mask flag keep that command-specific meaning.

`--results-only` unwraps the primary result before `--select` projects it. For
lists, select item-relative fields: `--results-only --select id`. Dot paths do
not broadcast through nested arrays (`--select items.id` selects nothing).
Unmatched object fields are omitted.

Pick the account explicitly for API work:

```bash
gog --readonly --account user@example.com gmail search 'newer_than:7d' --json --wrap-untrusted
```

Prefer `--json --wrap-untrusted` for agent parsing when reading Google content.
Human hints and progress should stay on stderr; stdout is for data.

## Safety Rules

- Do not print access tokens, refresh tokens, OAuth client secrets, or keyring
  passwords.
- If `GOG_KEYRING_PASSWORD` is provided by a shell startup file or service
  environment, use the matching shell/entrypoint so `gog` can unlock the file
  keyring non-interactively. Do not print the value.
- In headless/service agents, verify the service environment, not just the login
  shell. `GOG_KEYRING_BACKEND=file`, `GOG_KEYRING_PASSWORD`, and `HOME` must be
  present in the process that launches `gog`.
- Use `--no-input` in automation so auth/keyring prompts fail clearly.
- Use `--dry-run` first where commands support it.
- Use `--readonly` for tasks that must not mutate Google data; remove it only
  for the exact write the user approved.
- Destructive commands require `--force`; do not add it unless the user asked
  for that exact mutation.
- Use `--gmail-no-send` or `GOG_GMAIL_NO_SEND=1` unless sending mail is the
  requested task.
- For shared agent environments, prefer a baked readonly or agent-safe binary
  from `docs/safety-profiles.md`.

Runtime command guards:

```bash
gog --readonly --enable-commands gmail.search,gmail.get --gmail-no-send \
  --account user@example.com gmail search 'from:example@example.com' --json

gog --enable-commands drive.ls,docs.cat --disable-commands drive.delete \
  --account user@example.com drive ls --max 10 --json
```

## Auth

OAuth setup is partly interactive. An agent can inspect and diagnose it, but a
human normally completes browser consent.

**Before any auth flow, verify the toolchain is the real gogcli.** The npm stub
`@autonia/gog` (v0.1.x) is broken: its `credentials.json` contains only a
`client_id` without `client_secret`, so every OAuth attempt dies with
`invalid: client` / "要求無效". The real CLI is `openclaw/gogcli` (Go binary):

```bash
# Check: real gogcli reports a semver version like v0.52.0; the stub reports 0.1.0
gog --version
# If it's the stub or missing, install the real binary:
curl -sL -o /tmp/gogcli.tar.gz \
  "https://github.com/openclaw/gogcli/releases/download/v0.52.0/gogcli_0.52.0_linux_amd64.tar.gz"
mkdir -p ~/bin && tar xzf /tmp/gogcli.tar.gz -C ~/bin   # yields ~/bin/gog
# Then ensure ~/bin is on PATH
```

**The file keyring needs `GOG_KEYRING_PASSWORD` in every non-interactive
shell.** Agent workspaces run non-interactive bash where `~/.bashrc` returns
early at the interactive check — exports appended to the bottom of `.bashrc`
never run. Put them at the **top** of `~/.bashrc` (before the `case $- in`
guard):

```bash
# Top of ~/.bashrc, line 1-2:
export GOG_KEYRING_PASSWORD="<persistent value>"
export PATH="$HOME/bin:$HOME/.bun/bin:$PATH"
```

### First-Time Auth: Personal Mode (Recommended)

For a brand-new setup with no OAuth client yet, use Google's Personal mode
setup, which creates a valid Desktop-app client with the correct secret
in one pass (never hand-roll a credentials.json from the Cloud Console —
partial files lack `client_secret`):

```bash
# 1. Print the setup guide incl. Personal mode URL:
gog auth setup user@example.com --personal
#    → personal_url: https://console.cloud.google.com/auth/overview/personal?...&clientType=desktop&isAgent=true
```

Then the human:

1. Signs in to the browser as the target Google account (or uses a private
   window — Personal mode binds to the active account).
2. Opens the `personal_url`, keeps **Desktop app** + "Use this client for an
   AI-powered agent", clicks Continue.
3. Clicks **Download JSON** in the "OAuth client created" dialog (the secret
   cannot be shown again). The file lands in `~/Downloads/` as
   `client_secret_<number>-<hash>.apps.googleusercontent.com.json`.

The agent then completes store-and-authorize in one step. If the file was
uploaded to the workspace (e.g. `upload/<id>/client_secret_*.json`), pass it
directly:

```bash
gog auth setup user@example.com --personal --services gmail \
  --credentials upload/<id>/client_secret_<...>.json --login
```

`--login` is interactive (opens a browser); in a headless sandbox skip it and
run the manual loopback flow below instead, after storing the credentials:

```bash
gog auth credentials set /path/to/client_secret_*.json
```

### Headless / Remote Environment (Manual Loopback OAuth)

**Use this flow when running in a sandbox, container, or remote server without
a local browser.** Run the auth command inside a detached tmux session so the
paste prompt survives command boundaries, capture the URL with `-J` (mandatory —
plain capture-pane hard-wraps the URL and a truncated consent URL fails as
"Invalid OAuth Request"), have the human authorize, then feed back the
callback URL they copied from the browser address bar:

```bash
export GOG_KEYRING_PASSWORD="<value>"   # same as the persistent one
tmux -L gog new-session -d -s auth -x 200 -y 50
tmux -L gog send-keys -t auth \
  "gog auth add user@example.com --services gmail --manual --timeout 15m" Enter
sleep 6
tmux -L gog capture-pane -t auth -p -J -S - \
  | grep -oE 'https://accounts\.google\.com[^ ]+' | tail -1
```

Give the user the URL. After they authorize, the browser redirects to
`http://127.0.0.1:PORT/oauth2/callback?code=...` and shows
`ERR_CONNECTION_REFUSED` — **this is expected**; the `code=...` in the URL is
all that matters. The user copies the full address-bar URL and pastes it back.
Send it into the same tmux session:

```bash
tmux -L gog send-keys -t auth "<full callback URL from user>" Enter
sleep 5
tmux -L gog capture-pane -t auth -p -J -S -15   # confirm: email/services/client
tmux -L gog kill-server
```

Alternative non-interactive variants (no tmux): `--remote --step 1` prints the
URL, `--remote --step 2 --auth-url "<callback URL>"` exchanges the code.

**Verify**

```bash
gog auth doctor --check --json --no-input
gog gmail search "newer_than:1d" --max 1 --plain
```

**Why 127.0.0.1 fails (and why that's OK):**

- The OAuth callback server runs on the **sandbox's** `localhost:PORT`
- Your browser tries to connect to **your machine's** `localhost:PORT`
- These are different machines → connection refused
- **But the `code=...` parameter in the URL is all you need!**

### Standard OAuth (Local Browser Available)

When running on a machine with a browser:

```bash
gog auth credentials list
gog auth add user@example.com --services all-user --force-consent
gog auth remove user@example.com
```

### Scope Management

Default for existing human/user OAuth reauth: preserve broad service access.
Before reauth, run `gog auth list --check --json --no-input` and inspect the
account's existing `services`. When replacing an expired or revoked token, do
not silently reduce scope; prefer `--services all-user --force-consent` unless
the user explicitly asks for narrower scopes.

**If you get `insufficientPermissions` errors after initial auth:**

```bash
# Remove and re-authorize with --force-consent to include missing scopes
gog auth remove user@example.com
gog auth add user@example.com --services all-user --force-consent
```

Google may cache previous authorization decisions. The `--force-consent` flag
forces a fresh consent screen where you can grant additional scopes.

`all-user` excludes Google Ads (`ads`). Google can require passkey enrollment
before granting the Ads scope, which blocks the whole consent flow, so do not
add `ads` to a routine reauth even when the old token had it. Request it only
when the user needs Google Ads access, with `--services all-user,ads`.

Use narrow services only for throwaway/test accounts, service-specific bot
accounts, explicit user requests, or scoped security experiments. Safety should
normally be enforced at command time with `--enable-commands`,
`--disable-commands`, `--gmail-no-send`, dry-runs, and account selection, not by
under-scoping durable user auth.

Service accounts are Workspace-only and mainly fit Admin, Groups, Keep, and
domain-wide delegation flows; they do not solve consumer `@gmail.com` OAuth.

For OpenClaw/systemd setups, run the diagnostic through the actual agent
entrypoint after restarting the service:

```bash
openclaw agent --agent main --message \
  'Run: gog auth doctor --check --no-input && gog gmail search "newer_than:1d" --max 1 --json'
```

If this fails with `keyring.password` while the same `gog auth doctor` works in
the shell, fix the service or agent environment before reauthenticating.

### Browser-Driven Reauth

An agent can complete this flow end to end when it can drive a signed-in
browser. Consent still happens in a real browser; nothing here bypasses it.

Run the CLI leg in a detached tmux session so it survives command boundaries:

```bash
tmux -L gog-auth new-session -d -s auth -x 200 -y 50
tmux -L gog-auth send-keys -t auth \
  "gog auth add user@example.com --services all-user --force-consent --timeout 15m" Enter
```

Capture the consent URL with `-J`:

```bash
tmux -L gog-auth capture-pane -t auth -p -J -S - \
  | grep -oE 'https://accounts\.google\.com[^ ]+' | tail -1 > "$url_file"
```

**`-J` is mandatory.** `capture-pane` otherwise returns the URL hard-wrapped at
the pane width. A truncated consent URL does not fail loudly: Google renders
`Invalid OAuth Request` / `Invalid response_type: missing`, which reads like a
client misconfiguration and sends you debugging the wrong thing. Verify the
captured URL contains `response_type` before using it.

Write the URL to a mode-0600 file and use a browser automation tool that can
read that file and open the consent URL without displaying it in logs; never
echo it. Appending `&login_hint=user@example.com`
skips the account chooser and removes a whole class of wrong-account risk.

Expect up to two interstitials when the OAuth client is unverified or in
testing:

1. **"Google hasn't verified this app."** `Continue` is a low-emphasis link on
   one side; `Back to safety` is the prominent button. Activating the visually
   obvious control aborts the flow. A developer-info control sits in the tab
   order between them, so count focus stops deliberately instead of guessing.
2. **"You're signing back in to \<app\>"** — confirm the displayed account is
   the intended one, then `Continue`.

The listener enforces `--timeout`. When it expires the tmux pane simply returns
to a shell prompt, so a flow that "did nothing" is often an expired listener
rather than a browser problem. Read the pane before re-driving the browser, and
restart the CLI leg rather than reusing a stale URL. Complete the browser leg
promptly; batch the navigate-and-activate steps instead of round-tripping.

The browser does not have to run on the CLI's host. The callback targets
`http://localhost:<port>`, so when they are separate machines, forward that port
from the browser host to the host running the listener before opening the URL,
and confirm the forward is live first. Keep the browser on the host whose
profile holds the intended Google session.

If tmux asks for the file-keyring passphrase, source it from that host's login
environment via the login shell and paste it in without printing it.

Verify, and require both the account and its scope breadth:

```bash
gog auth list --check --json --no-input
```

Confirm the target account reports valid and retains the expected service list;
a successful login that silently narrowed scopes is a failed reauth.

## Common Reads

```bash
gog --readonly --account user@example.com gmail search 'newer_than:3d' --max 10 --json --wrap-untrusted
gog --readonly --account user@example.com gmail get <messageId> --sanitize-content --json --wrap-untrusted
gog --readonly --account user@example.com gmail thread get <threadId> --sanitize-content --json --wrap-untrusted

gog --readonly --account user@example.com calendar events --today --json --wrap-untrusted
gog --readonly --account user@example.com drive ls --max 20 --json --wrap-untrusted
gog --readonly --account user@example.com docs cat <documentId> --json --wrap-untrusted
gog --readonly --account user@example.com sheets get <spreadsheetId> Sheet1!A1:D20 --json --wrap-untrusted
gog --readonly --account user@example.com contacts list --max 20 --json --wrap-untrusted
```

For Gmail body inspection, prefer `--sanitize-content` unless the user
explicitly needs raw payloads.

## Writes

Before writes, identify the account, object id, and exact mutation. Prefer
commands that support `--dry-run`, and clean up disposable live-test objects.

```bash
gog --account user@example.com docs write <documentId> --append --text '...'
gog --account user@example.com docs write <documentId> --tab "Data" --markdown --replace --file data.md
gog --account user@example.com docs update <documentId> --tab "Data" --markdown --file block.md
gog --account user@example.com docs update <documentId> --tab "Data" --replace-range START:END --text 'replacement'
gog --account user@example.com docs update <documentId> --tab "Data" --markdown --replace-range START:END --file block.md
gog --account user@example.com sheets update <spreadsheetId> Sheet1!A1 --values-json '[["hello"]]'
gog --account user@example.com sheets batch-update <spreadsheetId> --data-json @updates.json
gog --account user@example.com drive upload ./file.txt --parent <folderId> --json
```

For Google Docs tab work:

- Use `docs list-tabs <documentId> --json` to discover tab titles/IDs before targeting a tab.
- Use `docs write --markdown --replace --tab <tab>` for whole-tab formatted replacement.
- Use `docs update --markdown --tab <tab>` for formatted insertion/append without replacing the whole tab.
- Use `docs update --replace-range START:END` for precise plain-text replacement; add `--markdown` to replace that exact range with formatted markdown.
- `START:END` is a Google Docs UTF-16 API range. Resolve it from `docs cat --raw`, `docs raw`, or another `documents.get` readback; do not guess indexes.
- `--replace-range` and `--index` are mutually exclusive.

When testing creation commands, name artifacts with a clear temporary prefix and
delete or trash them after verification.

`gmail batch delete` permanently deletes messages and requires the broader
`https://mail.google.com/` OAuth scope. Prefer `gmail trash`; when permanent
deletion is required, follow the exact reauthorization command printed by `gog`.

For larger Sheets writes, prefer `sheets batch-update` over loops of
`sheets update`; it sends multiple value ranges in one Sheets API request and
accepts inline JSON or `@file` input.

For normal Gmail replies, use the first-class commands instead of rebuilding
reply MIME through `gmail send`:

```bash
gog --account user@example.com gmail reply <messageId> --body-file reply.txt
gog --account user@example.com gmail reply-all <messageId> --body-file reply.txt \
  --bcc introducer@example.com --remove former-participant@example.com
```

They inherit the subject, quote by default, preserve display names and inline
images, and treat `--to`/`--cc`/`--bcc` as additive placement or moves. Use
`--no-quote` to omit the original.

## Discovery

Use generated command docs and schema instead of guessing flags:

```bash
gog <service> --help
gog <service> <command> --help
gog schema <service> <command> --json
```

Docs:

- `docs/index.md`
- `docs/commands/README.md`
- `docs/agent-skills.md`
- `docs/safety-profiles.md`

Repo paths:

- CLI entrypoint: `cmd/gog/`
- Command implementations: `internal/cmd/`
- OAuth/keyring: `internal/googleauth/`, `internal/authclient/`, `internal/secrets/`
- Generated command docs: `docs/commands/`
