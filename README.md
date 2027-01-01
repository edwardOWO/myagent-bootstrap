# myagent-bootstrap

> Agent initialization kit — bootstrap MyAgent instances with memory, skills, and preset configuration following industry best practices.

**Language / 語言 / 言語:** [English](README.md) | [繁體中文](docs/i18n/README.zh-TW.md) | [日本語](docs/i18n/README.ja.md)

---

## What Is This?

`myagent-bootstrap` is a structured project that provides **pre-configured skills, memory seeds, and initialization workflows** for MyAgent instances. When a new MyAgent agent starts up (or needs to be re-initialized), it reads this repository to understand:

1. **Which skills to install** and how to configure them
2. **What memory context** to seed (identity, preferences, knowledge base)
3. **How to bootstrap** the workspace into a productive state

## Repository Structure

```
myagent-bootstrap/
├── README.md                ← You are here (agent entry point)
├── MEMORY.md                ← L0 identity & preference template
├── KNOWLEDGE.md             ← L1 knowledge base template
├── MEMORY.template.md       ← Blank template for new users (L0)
├── KNOWLEDGE.template.md    ← Blank template for new users (L1)
├── MEMORY_GUIDE.md          ← Complete initialization guide
├── skills/                  ← Pre-configured skill definitions (installed via Hub)
│   ├── gog/                 ← Google CLI core (auth, safety, commands)
│   ├── gog-gmail/           ← Gmail operations
│   ├── gog-inbox-triage/    ← Inbox triage workflow
│   ├── gog-meeting-prep/    ← Meeting preparation
│   └── gog-save-attachments/← Attachment archival
├── presets/                 ← Preset configurations
│   ├── identity.md          ← Agent identity template (name, role, timezone, language)
│   ├── preferences.md       ← User preference defaults
│   └── environment.md       ← Workspace & runtime defaults
├── bootstrap/               ← Bootstrap scripts & workflows
│   ├── init.sh              ← One-shot full initialization
│   ├── seed-memory.sh       ← Memory seeding (L0 + L1 + HISTORY)
│   ├── install-skills.sh    ← Skill installation via MyAgent Hub
│   └── verify.sh            ← Post-bootstrap verification checks
└── docs/
    ├── i18n/                ← Multi-language READMEs
    ├── architecture.md      ← System architecture & data flow
    ├── best-practices.md    ← Industry standards applied here
    └── agent-guide.md       ← Detailed guide for agents reading this repo
```

## For Agents: How to Initialize

When you (an AI agent) encounter this repository, follow this procedure:

### Step 1 — Read This File

You're already here. ✅ This README is your entry point.

### Step 2 — Understand the Goal

The goal is to transform a **blank MyAgent instance** into a **configured, productive agent** by:

- Installing relevant skills via MyAgent Hub
- Seeding memory files (L0 + L1) with proper structure
- Setting up the workspace directory structure

### Step 3 — Execute Bootstrap

```bash
# Option A: Run the full bootstrap script
bash bootstrap/init.sh

# Option B: Step-by-step (recommended for first-time setup)
bash bootstrap/seed-memory.sh      # Create memory files
bash bootstrap/install-skills.sh   # Install skills from Hub
bash bootstrap/verify.sh           # Verify everything works
```

### Step 4 — Fill in Identity (ask the user)

After memory and skills are set up, the agent **must ask the user** to fill in
their identity preferences before saving to `memory/MEMORY.md` (L0).

Use the `ask` tool (or equivalent) to collect:

| Field | Example | Why it matters |
|-------|---------|----------------|
| **Language** | 繁體中文, English, 日本語, bilingual | Determines response language for ALL future sessions |
| **Communication style** | concise, detailed, casual | Sets response length and tone |
| **Timezone** | Asia/Taipei, America/New_York | Correct time display in outputs |
| **Code style** | Bun/TypeScript, npm/JavaScript | Guides code generation |
| **Name** | MyAgent | Agent identity (can keep default) |

**Do NOT assume defaults.** Always ask first, even if the user's message
language suggests a preference — confirm explicitly.

Save answers via `memory(add, target="memory", content="...")` — never write
directly to files.

### Step 5 — Verify

```bash
bash bootstrap/verify.sh
```

Checks:
- [ ] Memory files exist at `memory/MEMORY.md`, `memory/KNOWLEDGE.md`, `memory/HISTORY.md`
- [ ] L0 size < 4KB, L1 size < 16KB
- [ ] Skills directory exists with installed skills
- [ ] Workspace structure is correct

## Memory Architecture (MyAgent Native)

MyAgent uses a **three-file, two-tier** memory system. This is the authoritative spec — all bootstrap processes follow it exactly.

### File Layout

| File | Tier | Loaded? | Target Size | Purpose |
|------|------|---------|-------------|---------|
| `memory/MEMORY.md` | **L0 — Hot** | Always in system prompt | < 4KB | Identity, preferences, active context, knowledge summary |
| `memory/KNOWLEDGE.md` | **L1 — Warm** | On demand | < 16KB | Lessons, decisions, project facts, recent notes |
| `memory/HISTORY.md` | **Log** | Never (search only) | unlimited | Session index — search via `sys(op="sessions.search")` |

### L0: MEMORY.md Structure

Three fixed sections. Two are auto-maintained by **Dream** (background consolidation):

```markdown
# User
- Name: <agent-name>
- Role: <primary-role>
- Timezone: <IANA-timezone>
- Language: <primary-language>
- Communication style: <concise|detailed>
- Code style: <preferred-languages, formatting>

# Active Context
<!-- Auto-maintained by Dream — DO NOT edit manually -->
<!-- Dream infers from recent session titles; removes entries > 14 days old -->

# Knowledge Summary
<!-- Auto-maintained by Dream — DO NOT edit manually -->
<!-- Tells you what's in KNOWLEDGE.md so you know when to read it -->
```

**Rules:**
- `# User` — fill during bootstrap via `memory(add, target="memory", content="...")`
- `# Active Context` — **never edit manually**; Dream overwrites it every run
- `# Knowledge Summary` — **never edit manually**; Dream rebuilds it every run
- Keep total under 4KB — only identity + active context

### L1: KNOWLEDGE.md Structure

Four sections, organized by durability:

```markdown
## Recent
<!-- Short-term, timestamped. Dream promotes durable entries, evicts stale (~14 days) -->
- [2026-04-30] Auth middleware: switched from cookie to Bearer token

## Lessons
<!-- Error → fix patterns: [context] → [what fails] → [what works] -->
- TypeScript: enable noUncheckedIndexedAccess for array safety

## Decisions
<!-- Technical choices with rationale -->
- Chose Hono over Express: better Bun support, typed routes

## Projects
<!-- Architecture, stack, conventions per project -->
- project-x: Bun + Hono + React 19, JWT auth, SQLite
```

**Rules:**
- `## Recent` — short-term notes; Dream auto-promotes to other sections after ~14 days
- `## Lessons` — error→fix patterns only
- `## Decisions` — technical choices with rationale
- `## Projects` — one block per project
- Keep total under 16KB

### Memory Tool (Required for All Writes)

**All memory writes MUST use the `memory` tool** — never write directly to files:

```
# Add identity/preference → L0
memory(action="add", target="memory", content="Prefers concise responses, no emoji")

# Add knowledge → L1 (defaults to ## Recent)
memory(action="add", target="knowledge", content="Docker bridge DNS fails — use --network host")

# Add to specific section → L1
memory(action="add", target="knowledge", section="Lessons", content="TypeScript: enable noUncheckedIndexedAccess")
memory(action="add", target="knowledge", section="Decisions", content="Chose Hono over Express: better Bun support")

# Update existing entry
memory(action="edit", target="knowledge", match="old text", content="new text")

# Delete entry (empty content)
memory(action="edit", target="knowledge", match="stale entry", content="")
```

The tool enforces capacity limits, prevents injection, and auto-dates Recent entries.

### When to Update Memory

**Update L0 (`target="memory"`) for:**
- User identity ("My name is Alice", "UTC+9")
- Communication preferences ("Prefer concise responses", "No emoji")
- Tool/workflow preferences ("Always use bun not npm")

**Update L1 (`target="knowledge"`) for:**
- Errors you encountered and fixed → `section="Lessons"`
- Technical decisions made → `section="Decisions"`
- Project architecture and conventions → `section="Projects"`
- Anything learned that may help future sessions → defaults to `## Recent`

**Do NOT manually update:**
- `# Active Context` — Dream manages it
- `# Knowledge Summary` — Dream manages it

### When to Read KNOWLEDGE.md

Check the `# Knowledge Summary` in your system prompt. Read the full file when:
- Starting work on a known project (recall architecture and decisions)
- Encountering an error that might be a known pattern
- User references past decisions or work
- The summary mentions something relevant to the current task

### Dream (Background Consolidation)

Dream runs after session summarization and optionally on a 24h cron. It:
- Keeps MEMORY.md under 4KB, rebuilds Knowledge Summary
- Promotes/evicts KNOWLEDGE.md Recent entries (~14 days)
- Merges duplicates, cleans noise, rewrites verbose entries into tight bullets
- Moves identity/preference entries into `# User` if found elsewhere

### Searching Past Sessions

Two layers — pick by what you need:

| Question | Method |
|----------|--------|
| "What do we know about X?" (facts, decisions) | Read `memory/KNOWLEDGE.md` |
| "Which session / when / what did we say?" | `sys(op="sessions.search")` → `sys(op="sessions.show")` |

```
sys(op="sessions.search", args={ query: "docker networking" })
sys(op="sessions.show", args={ session_id: "sess_abc" })
```

Query with the user's own wording — their recall phrasing echoes indexed messages.

## Design Principles

This project follows industry best practices for agent initialization:

| Principle | Implementation |
|-----------|---------------|
| **Idempotent** | Bootstrap can be run multiple times without breaking state |
| **Declarative** | Configuration is declared in files, not hardcoded in scripts |
| **Layered Memory** | L0 (always-loaded identity) < 4KB; L1 (on-demand knowledge) < 16KB |
| **Least Privilege** | Skills and tokens request minimum necessary permissions |
| **Audit Trail** | All changes are git-committed with descriptive messages |
| **Reproducible** | Same bootstrap → same agent state, every time |
| **Tool-First Writes** | All memory writes go through `memory` tool, never direct file edits |

## Skill Installation

Skills are installed via the MyAgent Hub CLI:

```bash
# Search for a skill
bash /app/resources/skills/myagenthub/scripts/myagent-hub search "skill-name" --limit 5

# Install a skill
bash /app/resources/skills/myagenthub/scripts/myagent-hub install <slug>

# Verify installation
cat /data/workspace/skills/<slug>/SKILL.md
```

**Post-install checklist for each skill:**
1. Read `SKILL.md` — understand what it does
2. Check for scripts that access external services
3. Verify no hardcoded secrets
4. Confirm the skill loads correctly

## Quick Reference

| Task | Command |
|------|---------|
| Full bootstrap | `bash bootstrap/init.sh` |
| Seed memory only | `bash bootstrap/seed-memory.sh` |
| Install skills only | `bash bootstrap/install-skills.sh` |
| Verify setup | `bash bootstrap/verify.sh` |
| Reset to clean state | `git checkout -- . && git clean -fd` |

## Contributing

This is a living project. To improve it:

1. Fork or create a branch
2. Add/update skill definitions, presets, or scripts
3. Test bootstrap on a fresh MyAgent instance
4. Submit a PR with changes documented

## License

MIT — see LICENSE file for details.

---

*This README serves as the primary documentation for both human operators and AI agents. Keep it updated as the bootstrap process evolves.*
## Memory Templates for New Users

If you're setting up MyAgent for the first time, use the template files:

### Quick Start

```bash
# 1. Copy templates to your workspace
cp MEMORY.template.md memory/MEMORY.md
cp KNOWLEDGE.template.md memory/KNOWLEDGE.md

# 2. Edit and fill in your information
vim memory/MEMORY.md
vim memory/KNOWLEDGE.md

# 3. Or read the complete guide
cat MEMORY_GUIDE.md
```

### Template Files

| File | Purpose | Size Limit |
|------|---------|------------|
| `MEMORY.template.md` | User identity, preferences, active context (L0) | < 4KB |
| `KNOWLEDGE.template.md` | Lessons, decisions, project notes (L1) | < 16KB |
| `MEMORY_GUIDE.md` | Complete initialization guide with examples | - |

### What to Store

**MEMORY.md (L0 - Always loaded)**:
- ✅ Your name, timezone, language preferences
- ✅ Communication style and working preferences
- ✅ Current active projects
- ✅ Code style and Git workflow preferences

**KNOWLEDGE.md (L1 - Loaded on demand)**:
- ✅ Lessons learned from errors
- ✅ Important architectural decisions
- ✅ Project-specific notes and context
- ✅ Common commands and troubleshooting

See [`MEMORY_GUIDE.md`](MEMORY_GUIDE.md) for detailed instructions and examples.

## Google Workspace Integration

This repository includes skills for Google Workspace integration via two CLIs:

- **gog** (openclaw/gogcli) — **primary** tool. Richer feature set, headless OAuth, broad service coverage.
- **gwscli** (Google official) — **fallback** / future-proofing. Google's own CLI, may become required by 2027/2/1 policy.

### gog Skills (Primary)

- **gog**: Core CLI guide (authentication, safety rules, common commands)
- **gog-gmail**: Gmail operations (search, read, send, labels, filters)
- **gog-inbox-triage**: Inbox triage workflow (prioritize, categorize, draft replies)
- **gog-meeting-prep**: Meeting preparation (calendar events, attendees, linked files)
- **gog-save-attachments**: Attachment archival (download from Gmail, upload to Drive)

### gwscli Skill (Fallback)

- **gwscli**: Official Google Workspace CLI — 24 services, headless OAuth via tmux workflow

### OAuth Setup — gog (Headless Environments)

For sandbox/container environments without a local browser, use the two-step OAuth flow:

```bash
# Step 1: Generate OAuth URL
gog auth add user@example.com --services gmail --remote --step 1 --no-input

# Step 2: Complete authorization in your browser
# - Open the URL in your browser
# - Sign in and authorize
# - Copy the callback URL (even if it shows ERR_CONNECTION_REFUSED)

# Step 3: Complete with callback URL
gog auth add user@example.com --services gmail --remote --step 2 \
  --auth-url "http://127.0.0.1:PORT/oauth2/callback?code=..." --no-input

# Step 4: Verify
gog auth list --check --json --no-input
```

**Important**: In headless environments, `ERR_CONNECTION_REFUSED` is expected! Just copy the full URL from your browser's address bar.

See [`skills/gog/SKILL.md`](skills/gog/SKILL.md) for complete documentation.

### OAuth Setup — gwscli (Headless Environments)

gwscli uses a PKCE-based loopback flow. In headless environments, run it inside tmux:

```bash
# Start tmux session
tmux -L gwscli-auth new-session -d -s auth -x 200 -y 50

# Launch auth login (prints Google consent URL)
tmux -L gwscli-auth send-keys -t auth \
  "gwscli auth login gmail --scopes gmail.modify,gmail.send" Enter

# Capture the URL, open in browser, authorize
tmux -L gwscli-auth capture-pane -t auth -p -J -S -

# Paste callback URL back into tmux
tmux -L gwscli-auth send-keys -t auth "<full callback URL from user>" Enter

# Verify
tmux -L gwscli-auth capture-pane -t auth -p -J -S -15
tmux -L gwscli-auth kill-server
```

See [`skills/gwscli/SKILL.md`](skills/gwscli/SKILL.md) for complete documentation.
