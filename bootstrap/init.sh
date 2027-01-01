#!/usr/bin/env bash
# init.sh — Full MyAgent bootstrap (memory + skills + workspace)
# Idempotent: safe to run multiple times.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="${WORKSPACE:-/data/workspace}"

echo "╔══════════════════════════════════════════╗"
echo "║   MyAgent Bootstrap — Full Initialization ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Step 1: Seed memory
echo "▶ Step 1/3: Seed memory (L0 + L1 + HISTORY)"
bash "$SCRIPT_DIR/seed-memory.sh"
echo ""

# Step 2: Install skills
echo "▶ Step 2/3: Install skills"
bash "$SCRIPT_DIR/install-skills.sh"
echo ""

# Step 3: Verify
echo "▶ Step 3/3: Verify setup"
echo ""

PASS=0
FAIL=0

check() {
    local desc="$1"
    local result="$2"
    if [ "$result" = "0" ]; then
        echo "  ✅ $desc"
        PASS=$((PASS + 1))
    else
        echo "  ❌ $desc"
        FAIL=$((FAIL + 1))
    fi
}

# Check memory files
[ -f "$WORKSPACE/memory/MEMORY.md" ]; check "MEMORY.md exists" $?
[ -f "$WORKSPACE/memory/KNOWLEDGE.md" ]; check "KNOWLEDGE.md exists" $?
[ -f "$WORKSPACE/memory/HISTORY.md" ]; check "HISTORY.md exists" $?

# Check L0 size
L0_SIZE=$(wc -c < "$WORKSPACE/memory/MEMORY.md" 2>/dev/null || echo 99999)
[ "$L0_SIZE" -lt 4096 ]; check "L0 size < 4KB (${L0_SIZE} bytes)" $?

# Check L1 size
L1_SIZE=$(wc -c < "$WORKSPACE/memory/KNOWLEDGE.md" 2>/dev/null || echo 99999)
[ "$L1_SIZE" -lt 16384 ]; check "L1 size < 16KB (${L1_SIZE} bytes)" $?

# Check skills directory
[ -d "$WORKSPACE/skills" ]; check "skills/ directory exists" $?

# Count installed skills
SKILL_COUNT=$(ls -1d "$WORKSPACE/skills"/*/ 2>/dev/null | wc -l || echo 0)
[ "$SKILL_COUNT" -gt 0 ]; check "Skills installed ($SKILL_COUNT found)" $?

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║           Bootstrap Complete             ║"
echo "╠══════════════════════════════════════════╣"
echo "║  Passed: $PASS    Failed: $FAIL           "
echo "╚══════════════════════════════════════════╝"

if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo "⚠ Some checks failed. Review the output above."
    exit 1
fi

echo ""
echo "Next steps:"
echo "  1. Fill in # User section in memory/MEMORY.md"
echo "  2. Start working — Dream will auto-maintain context"
echo "  3. Use memory tool for all future memory writes"