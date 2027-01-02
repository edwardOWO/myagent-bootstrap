#!/usr/bin/env bash
# install-skills.sh — Install pre-configured skills for MyAgent bootstrap
# Idempotent: skips already-installed skills.
#
# Installation strategy (per skill):
#   1. Skip if already present in workspace skills/
#   2. Skip if built-in (available at /app/resources/skills/ via load_skill())
#   3. Try MyAgent Hub (myagent-hub install <slug>)
#   4. Fallback: copy from repo's local skills/ directory
#
# This ensures skills bundled in the repo (e.g. gog-*) install even
# when they are not published on the Hub, and built-in skills are
# recognized without unnecessary installation attempts.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
HUB_CLI="/app/resources/skills/myagenthub/scripts/myagent-hub"
BUILTIN_SKILLS_DIR="/app/resources/skills"
WORKSPACE="${WORKSPACE:-/data/workspace}"
SKILLS_DIR="$WORKSPACE/skills"
LOCAL_SKILLS_DIR="$REPO_ROOT/skills"

echo "=== MyAgent Skill Installer ==="

# Ensure hub CLI exists (warn but don't exit — local fallback may still work)
HUB_AVAILABLE=false
if [ -f "$HUB_CLI" ]; then
    HUB_AVAILABLE=true
else
    echo "  [WARN] MyAgent Hub CLI not found at $HUB_CLI — will use local skills only"
fi

mkdir -p "$SKILLS_DIR"

# Default skill set for bootstrap
# Add/remove slugs as needed for your agent profile
SKILLS=(
    # Core operational
    "myagent-sys"
    "memory"
    # Development
    "github-workflow"
    "xlsx"
    "pdf"
    "docx"
    "pptx"
    # UI/Design
    "canvas"
    "frontend-design"
    "excalidraw-diagram"
    # Automation
    "agent-browser"
    "computer-use"
    # Research
    "web-search"
    # Google Workspace (local-only, not on Hub)
    "gog"
    "gog-setup"
    "gog-gmail"
    "gog-inbox-triage"
    "gog-meeting-prep"
    "gog-save-attachments"
    # Utilities
    "tinyurl-cli"
    # Storage
    "s3"
    "goal-craft"
    "skill-creator"
    "agent-creator"
    "guider"
)

INSTALLED=0
SKIPPED=0
BUILTIN=0
LOCAL_COPIED=0
FAILED=0

for slug in "${SKILLS[@]}"; do
    # Already installed in workspace?
    if [ -d "$SKILLS_DIR/$slug" ]; then
        echo "  [SKIP] $slug — already installed"
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    # Built-in skill? (available via load_skill(), no install needed)
    if [ -d "$BUILTIN_SKILLS_DIR/$slug" ]; then
        echo "  [BUILTIN] $slug — available via load_skill('$slug')"
        BUILTIN=$((BUILTIN + 1))
        continue
    fi

    # Try Hub
    if [ "$HUB_AVAILABLE" = true ]; then
        echo "  [INSTALL] $slug (via Hub)..."
        if bash "$HUB_CLI" install "$slug" 2>&1; then
            INSTALLED=$((INSTALLED + 1))
            continue
        fi
    fi

    # Fallback: local repo skills/
    if [ -d "$LOCAL_SKILLS_DIR/$slug" ]; then
        echo "  [COPY] $slug (from repo $LOCAL_SKILLS_DIR/$slug)..."
        cp -r "$LOCAL_SKILLS_DIR/$slug" "$SKILLS_DIR/$slug"
        if [ -f "$SKILLS_DIR/$slug/SKILL.md" ]; then
            echo "  [OK] $slug — installed locally"
            LOCAL_COPIED=$((LOCAL_COPIED + 1))
        else
            echo "  [FAIL] $slug — copied but SKILL.md missing"
            FAILED=$((FAILED + 1))
        fi
    else
        echo "  [FAIL] $slug — not built-in, not on Hub, not in local skills/"
        FAILED=$((FAILED + 1))
    fi
done

# Install external dependencies
echo ""
echo "=== Installing External Dependencies ==="

# --- gog CLI (primary Google Workspace tool) ---
# Install from openclaw/gogcli releases (Go binary, not the npm stub)
GOG_VERSION="0.52.0"
if command -v gog &> /dev/null && gog --version 2>&1 | grep -q "v${GOG_VERSION}"; then
    echo "  [SKIP] gog — already installed ($(gog --version 2>&1 | head -1))"
elif command -v gog &> /dev/null; then
    # Old version or npm stub — replace with official binary
    echo "  [UPDATE] gog — replacing with official binary v${GOG_VERSION}"
    mkdir -p "$HOME/bin"
    if curl -fsSL -o /tmp/gogcli.tar.gz \
        "https://github.com/openclaw/gogcli/releases/download/v${GOG_VERSION}/gogcli_${GOG_VERSION}_linux_amd64.tar.gz" 2>&1; then
        tar xzf /tmp/gogcli.tar.gz -C "$HOME/bin" && echo "  [OK] gog v${GOG_VERSION} installed to ~/bin/gog"
    else
        echo "  [WARN] gog update failed"
    fi
else
    echo "  [INSTALL] gog v${GOG_VERSION}..."
    mkdir -p "$HOME/bin"
    if curl -fsSL -o /tmp/gogcli.tar.gz \
        "https://github.com/openclaw/gogcli/releases/download/v${GOG_VERSION}/gogcli_${GOG_VERSION}_linux_amd64.tar.gz" 2>&1; then
        tar xzf /tmp/gogcli.tar.gz -C "$HOME/bin" && echo "  [OK] gog v${GOG_VERSION} installed to ~/bin/gog"
    else
        echo "  [WARN] gog installation failed (non-critical)"
    fi
fi

# --- GOG_KEYRING_PASSWORD for keyring access ---
# gog requires GOG_KEYRING_PASSWORD for all auth commands in non-TTY (agent) environments.
# Persist to .bashrc if not already set.
GOG_KEYRING_PASS="myagent-gog-2026"
if grep -q "GOG_KEYRING_PASSWORD" "$HOME/.bashrc" 2>/dev/null; then
    echo "  [SKIP] GOG_KEYRING_PASSWORD — already in ~/.bashrc"
else
    echo "" >> "$HOME/.bashrc"
    echo "export GOG_KEYRING_PASSWORD=\"$GOG_KEYRING_PASS\"" >> "$HOME/.bashrc"
    export GOG_KEYRING_PASSWORD="$GOG_KEYRING_PASS"
    echo "  [OK] GOG_KEYRING_PASSWORD added to ~/.bashrc"
fi
# Also export for current session
export GOG_KEYRING_PASSWORD="$GOG_KEYRING_PASS"

echo ""
echo "=== Skill Installation Complete ==="
echo "  Installed (Hub):    $INSTALLED"
echo "  Built-in:           $BUILTIN (via load_skill())"
echo "  Copied  (local):    $LOCAL_COPIED"
echo "  Skipped:            $SKIPPED (already present)"
echo "  Failed:             $FAILED"

if [ "$FAILED" -gt 0 ]; then
    echo ""
    echo "Some skills failed to install. Check the output above."
    exit 1
fi

echo ""
echo "Installed skills:"
ls -1 "$SKILLS_DIR" 2>/dev/null || echo "  (none)"
# --- tinyurl-cli: ensure script is executable (no external deps — pure curl) ---
if [ -f "$SKILLS_DIR/tinyurl-cli/scripts/shorten.sh" ]; then
    chmod +x "$SKILLS_DIR/tinyurl-cli/scripts/shorten.sh"
    echo "  [OK] tinyurl-cli — shorten.sh made executable"
fi

# --- S3 Setup (optional interactive configuration) ---
if [ -d "$SKILLS_DIR/s3" ]; then
    echo ""
    echo "=== S3 Storage Configuration ==="
    echo "  [INFO] S3 skill installed."
    echo "  [INFO] Run 'bash $SKILLS_DIR/s3/scripts/s3.sh setup' to configure S3 credentials."
    echo "  [INFO] Or run 'bash $SKILLS_DIR/s3/scripts/s3.sh test' to verify existing setup."
fi
