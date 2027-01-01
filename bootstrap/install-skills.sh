#!/usr/bin/env bash
# install-skills.sh — Install pre-configured skills for MyAgent bootstrap
# Idempotent: skips already-installed skills.

set -euo pipefail

HUB_CLI="/app/resources/skills/myagenthub/scripts/myagent-hub"
WORKSPACE="${WORKSPACE:-/data/workspace}"
SKILLS_DIR="$WORKSPACE/skills"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILTIN_SKILLS_DIR="/app/resources/skills"

echo "=== MyAgent Skill Installer ==="

# Ensure hub CLI exists
if [ ! -f "$HUB_CLI" ]; then
    echo "ERROR: MyAgent Hub CLI not found at $HUB_CLI"
    echo "Install myagenthub skill first: load_skill('myagenthub')"
    exit 1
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
    # Google Workspace (gwscli)
    "gwscli"
    # Utilities
    "goal-craft"
    "skill-creator"
    "agent-creator"
    "guider"
)

INSTALLED=0
SKIPPED=0
FAILED=0

for slug in "${SKILLS[@]}"; do
    if [ -d "$SKILLS_DIR/$slug" ]; then
        echo "  [SKIP] $slug — already installed"
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    echo "  [INSTALL] $slug..."
    
    # Try to install from local repo first (for gog skills and bundled skills)
    if [ -d "$REPO_ROOT/skills/$slug" ]; then
        # Copy from local repository
        if cp -r "$REPO_ROOT/skills/$slug" "$SKILLS_DIR/$slug" 2>&1; then
            echo "    [OK] Installed from local repository"
            INSTALLED=$((INSTALLED + 1))
            continue
        else
            echo "    [WARN] Local copy failed, trying builtin skills..."
        fi
    fi
    
    # Try builtin skills (pre-installed in MyAgent platform)
    if [ -d "$BUILTIN_SKILLS_DIR/$slug" ]; then
        if cp -r "$BUILTIN_SKILLS_DIR/$slug" "$SKILLS_DIR/$slug" 2>&1; then
            echo "    [OK] Installed from builtin skills"
            INSTALLED=$((INSTALLED + 1))
            continue
        else
            echo "    [WARN] Builtin copy failed, trying Hub..."
        fi
    fi
    
    # Fall back to Hub installation
    if bash "$HUB_CLI" install "$slug" 2>&1; then
        INSTALLED=$((INSTALLED + 1))
    else
        echo "    [FAIL] $slug — installation failed"
        FAILED=$((FAILED + 1))
    fi
done

# Install gwscli from official Google source (external dependency)
echo ""
echo "=== Installing External Dependencies ==="

# Check if gwscli is already installed
if command -v gwscli &> /dev/null; then
    echo "  [SKIP] gwscli — already installed ($(gwscli version 2>/dev/null | head -1 || echo 'unknown version'))"
else
    echo "  [INSTALL] gwscli..."
    # Try curl first (official method)
    if curl -fsSL https://dl.google.com/workspace/cli/release/gwscli_install.sh | CLI_INSTALL_DIR="$HOME/.local/bin" bash 2>&1; then
        echo "  [OK] gwscli installed successfully"
        # Verify PATH
        export PATH="$HOME/.local/bin:$PATH"
        if command -v gwscli &> /dev/null; then
            echo "  [OK] gwscli available at: $(which gwscli)"
        else
            echo "  [WARN] gwscli installed but not in PATH. Add ~/.local/bin to PATH"
        fi
    else
        echo "  [FAIL] gwscli installation failed"
        FAILED=$((FAILED + 1))
    fi
fi

echo ""
echo "=== Skill Installation Complete ==="
echo "  Installed: $INSTALLED"
echo "  Skipped:   $SKIPPED (already present)"
echo "  Failed:    $FAILED"

if [ "$FAILED" -gt 0 ]; then
    echo ""
    echo "Some installations failed. Check the output above."
    exit 1
fi

echo ""
echo "Installed skills:"
ls -1 "$SKILLS_DIR" 2>/dev/null || echo "  (none)"