#!/usr/bin/env bash
# seed-memory.sh — Initialize MyAgent memory files (L0 + L1)
# Idempotent: safe to run multiple times. Existing content is preserved.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="${WORKSPACE:-/data/workspace}"
MEMORY_DIR="$WORKSPACE/memory"

echo "=== MyAgent Memory Seed ==="
echo "Workspace: $WORKSPACE"

# Create memory directory
mkdir -p "$MEMORY_DIR"

# --- L0: MEMORY.md ---
if [ ! -f "$MEMORY_DIR/MEMORY.md" ]; then
    echo "[L0] Creating MEMORY.md..."
    cat > "$MEMORY_DIR/MEMORY.md" << 'L0EOF'
# User

<!-- Fill in during bootstrap -->
- Name: 
- Role: 
- Timezone: 
- Language: 
- Communication style: 
- Code style: 

# Active Context

<!-- Auto-maintained by Dream — do not edit manually -->

# Knowledge Summary

<!-- Auto-maintained by Dream — do not edit manually -->
L0EOF
    echo "[L0] MEMORY.md created at $MEMORY_DIR/MEMORY.md"
else
    echo "[L0] MEMORY.md already exists — skipping (idempotent)"
fi

# --- L1: KNOWLEDGE.md ---
if [ ! -f "$MEMORY_DIR/KNOWLEDGE.md" ]; then
    echo "[L1] Creating KNOWLEDGE.md..."
    cat > "$MEMORY_DIR/KNOWLEDGE.md" << 'L1EOF'
# Knowledge Base

<!-- L1 Warm storage — read on demand when Knowledge Summary signals relevance -->
<!-- Target: < 16KB -->

## Recent

<!-- Short-term timestamped notes. Dream auto-promotes durable entries. -->

## Lessons

<!-- Error → fix patterns: [context] → [what fails] → [what works] -->

## Decisions

<!-- Technical choices with rationale -->

## Projects

<!-- Architecture, stack, conventions per project -->
L1EOF
    echo "[L1] KNOWLEDGE.md created at $MEMORY_DIR/KNOWLEDGE.md"
else
    echo "[L1] KNOWLEDGE.md already exists — skipping (idempotent)"
fi

# --- Log: HISTORY.md ---
if [ ! -f "$MEMORY_DIR/HISTORY.md" ]; then
    echo "[LOG] Creating HISTORY.md..."
    cat > "$MEMORY_DIR/HISTORY.md" << 'HISTEOF'
# History Log

<!-- Auto-maintained session index. Search with sys(op="sessions.search"). -->
<!-- Do not grep this file directly. -->
HISTEOF
    echo "[LOG] HISTORY.md created at $MEMORY_DIR/HISTORY.md"
else
    echo "[LOG] HISTORY.md already exists — skipping (idempotent)"
fi

# --- Import: merge repo-level memory files into workspace memory ---
# The repo root MEMORY.md / KNOWLEDGE.md are the durable working copies.
# Merge them into workspace memory so initialization actually seeds knowledge.
# Import is idempotent: lines already present are skipped.

REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

import_lines() {
    local src="$1" dst="$2" label="$3" imported=0 skipped=0
    if [ ! -f "$src" ]; then
        echo "[$label] $src not found — skipping"
        return 0
    fi
    # Import non-empty, non-comment, non-placeholder content lines.
    # Idempotent: skip lines whose content key (leading whitespace stripped,
    # first 40 chars) already exists in the destination file.
    while IFS= read -r line; do
        # Skip blank lines and HTML comments
        if [[ -z "${line// }" || "$line" == *"<!--"* ]]; then
            continue
        fi
        # Skip placeholder/template values (e.g. "- Name: (agent name)", "- Name: ")
        if printf '%s' "$line" | grep -qE '^[[:space:]]*-[[:space:]]*[A-Za-z]+:[[:space:]]*(\(|$)'; then
            skipped=$((skipped + 1)); continue
        fi
        local normalized
        normalized=$(printf '%s' "$line" | sed 's/^[[:space:]]*//')
        # Compare whole lines (leading whitespace stripped) — grep -F is
        # full-line fixed-string matching, so prefixes would never match.
        if sed 's/^[[:space:]]*//' "$dst" 2>/dev/null | grep -Fxq -- "$normalized"; then
            skipped=$((skipped + 1)); continue
        fi
        echo "$line" >> "$dst"
        imported=$((imported + 1))
    done < "$src"
    echo "[$label] Imported $imported new lines from $src (skipped $skipped duplicates/placeholders)"
}

# Note: seen set is rebuilt per call (per-file). Comment lines like
# "Auto-maintained by Dream" are template boilerplate shared by both files,
# so cross-file comment duplication is acceptable — import only content.

import_lines "$REPO_DIR/MEMORY.md" "$MEMORY_DIR/MEMORY.md" "L0-import"
import_lines "$REPO_DIR/KNOWLEDGE.md" "$MEMORY_DIR/KNOWLEDGE.md" "L1-import"

# --- Size check ---
L0_SIZE=$(wc -c < "$MEMORY_DIR/MEMORY.md" 2>/dev/null || echo 0)
L1_SIZE=$(wc -c < "$MEMORY_DIR/KNOWLEDGE.md" 2>/dev/null || echo 0)

echo ""
echo "=== Memory Seed Complete ==="
echo "  L0 MEMORY.md:    ${L0_SIZE} bytes (target < 4096)"
echo "  L1 KNOWLEDGE.md: ${L1_SIZE} bytes (target < 16384)"

if [ "$L0_SIZE" -gt 4096 ]; then
    echo "  ⚠ WARNING: L0 exceeds 4KB target — trim identity/active context"
fi
if [ "$L1_SIZE" -gt 16384 ]; then
    echo "  ⚠ WARNING: L1 exceeds 16KB target — prune stale entries"
fi

echo ""
echo "Next steps:"
echo "  1. ⚠ ASK the user for: language, communication style, timezone, code style"
echo "     — Do NOT assume defaults. Confirm explicitly even if obvious."
echo "     — Save via memory(add, target=\"memory\", content=\"...\")"
echo "  2. Use memory tool (action=add) for all future writes"
echo "  3. Dream will auto-maintain Active Context & Knowledge Summary"