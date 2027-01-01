# Workspace & Runtime Environment Preset

## Directory Structure

```
/data/workspace/
├── memory/
│   ├── MEMORY.md          # L0 — always loaded (< 4KB)
│   ├── KNOWLEDGE.md       # L1 — on demand (< 16KB)
│   └── HISTORY.md         # Session log — search via sys tool
├── skills/                # Installed skills (via MyAgent Hub)
├── <project-dirs>/        # Task-specific subdirectories
└── myagent-bootstrap/     # This repo
```

## Runtime Defaults

| Setting | Value |
|---------|-------|
| Runtime | Bun (prefer over node) |
| Shell | bash |
| OS | Linux (non-root) |
| Workspace root | `/data/workspace` |
| Timezone | Set per user (IANA format) |

## Skill Installation

```bash
# Install from MyAgent Hub
bash /app/resources/skills/myagenthub/scripts/myagent-hub install <slug>

# Verify
cat /data/workspace/skills/<slug>/SKILL.md
```

## Memory Tool Usage

All memory writes MUST use the `memory` tool, not direct file edits:

```
# Add to L0 (identity/preferences)
memory(action="add", target="memory", content="Prefers concise responses")

# Add to L1 (knowledge)
memory(action="add", target="knowledge", section="Lessons", content="Bun test: mock.module() before import")

# Update existing entry
memory(action="edit", target="knowledge", match="old text", content="new text")
```

## Rules

- Never `write()` directly to `memory/MEMORY.md` or `memory/KNOWLEDGE.md`
- Never store secrets in memory files
- Always check `# Knowledge Summary` in system prompt before reading KNOWLEDGE.md
- Use `sys(op="sessions.search")` to search past sessions, not grep HISTORY.md