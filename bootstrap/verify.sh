#!/usr/bin/env bash
# verify.sh — Verify MyAgent bootstrap state
# Checks memory files, sizes, skills, and workspace structure.

set -euo pipefail

WORKSPACE="${WORKSPACE:-/data/workspace}"

echo "=== MyAgent Bootstrap Verification ==="
echo "Workspace: $WORKSPACE"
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

echo "--- Memory Files ---"
[ -f "$WORKSPACE/memory/MEMORY.md" ]; check "MEMORY.md exists" $?
[ -f "$WORKSPACE/memory/KNOWLEDGE.md" ]; check "KNOWLEDGE.md exists" $?
[ -f "$WORKSPACE/memory/HISTORY.md" ]; check "HISTORY.md exists" $?

echo ""
echo "--- Size Limits ---"
L0_SIZE=$(wc -c < "$WORKSPACE/memory/MEMORY.md" 2>/dev/null || echo 99999)
[ "$L0_SIZE" -lt 4096 ]; check "L0 < 4KB (${L0_SIZE} bytes)" $?

L1_SIZE=$(wc -c < "$WORKSPACE/memory/KNOWLEDGE.md" 2>/dev/null || echo 99999)
[ "$L1_SIZE" -lt 16384 ]; check "L1 < 16KB (${L1_SIZE} bytes)" $?

echo ""
echo "--- Skills ---"
[ -d "$WORKSPACE/skills" ]; check "skills/ directory exists" $?
SKILL_COUNT=$(ls -1d "$WORKSPACE/skills"/*/ 2>/dev/null | wc -l || echo 0)
[ "$SKILL_COUNT" -gt 0 ]; check "Skills installed ($SKILL_COUNT)" $?

echo ""
echo "--- Workspace ---"
[ -d "$WORKSPACE" ]; check "Workspace directory exists" $?
[ -d "$WORKSPACE/memory" ]; check "memory/ directory exists" $?

echo ""
echo "=== Result: $PASS passed, $FAIL failed ==="

if [ "$FAIL" -gt 0 ]; then
    exit 1
fi