#!/usr/bin/env bash
# install-skills.sh — Install pre-configured skills for MyAgent bootstrap
# Idempotent: skips already-installed skills.

set -euo pipefail

HUB_CLI="/app/resources/skills/myagenthub/scripts/myagent-hub"
WORKSPACE="${WORKSPACE:-/data/workspace}"
SKILLS_DIR="$WORKSPACE/skills"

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
    if bash "$HUB_CLI" install "$slug" 2>&1; then
        INSTALLED=$((INSTALLED + 1))
    else
        echo "  [FAIL] $slug — installation failed"
        FAILED=$((FAILED + 1))
    fi
done

echo ""
echo "=== Skill Installation Complete ==="
echo "  Installed: $INSTALLED"
echo "  Skipped:   $SKIPPED (already present)"
echo "  Failed:    $FAILED"

if [ "$FAILED" -gt 0 ]; then
    echo ""
    echo "Some skills failed to install. Check the output above."
    exit 1
fi

echo ""
echo "Installed skills:"
ls -1 "$SKILLS_DIR" 2>/dev/null || echo "  (none)"