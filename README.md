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
├── README.md              ← You are here (agent entry point)
├── MEMORY.md              ← L0 identity & preference template
├── KNOWLEDGE.md           ← L1 knowledge base template
├── skills/                ← Pre-configured skill definitions
│   └── *.md               ← Skill SKILL.md files (install via MyAgent Hub or local)
├── presets/               ← Preset configurations
│   ├── identity.md        ← Agent identity template (name, role, timezone, language)
│   ├── preferences.md     ← User preference defaults
│   └── environment.md     ← Workspace & runtime defaults
├── bootstrap/             ← Bootstrap scripts & workflows
│   ├── init.sh            ← One-shot initialization script
│   ├── install-skills.sh  ← Skill installation workflow
│   └── seed-memory.sh     ← Memory seeding workflow
├── docs/                  ← Documentation
│   ├── i18n/              ← Multi-language READMEs
│   ├── architecture.md    ← System architecture & data flow
│   ├── best-practices.md  ← Industry standards applied here
│   └── agent-guide.md     ← Detailed guide for agents reading this repo
```

## For Agents: How to Initialize

When you (an AI agent) encounter this repository, follow this procedure:

### Step 1 — Read This File

You're already here. ✅ This README is your entry point. It tells you what this project is and how to use it.

### Step 2 — Understand the Goal

The goal is to transform a **blank MyAgent instance** into a **configured, productive agent** by:

- Installing relevant skills from `skills/`
- Seeding memory from `presets/` and `MEMORY.md` / `KNOWLEDGE.md`
- Setting up the workspace structure

### Step 3 — Execute Bootstrap

```bash
# Option A: Run the full bootstrap script
bash bootstrap/init.sh

# Option B: Step-by-step (recommended for first-time setup)
# 3a. Install skills
bash bootstrap/install-skills.sh

# 3b. Seed memory
bash bootstrap/seed-memory.sh

# 3c. Configure workspace
# (follow presets/environment.md)
```

### Step 4 — Verify

After bootstrap, verify:

- [ ] Skills are installed and loadable (`load_skill` works)
- [ ] Memory files exist at expected paths
- [ ] Workspace directory structure is correct
- [ ] Git remote is configured (if applicable)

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

## Memory Architecture

MyAgent uses a two-tier memory system:

```
┌─────────────────────────────────────────┐
│  L0: MEMORY.md (always in prompt)       │
│  - Identity (name, role, timezone)      │
│  - Active context (current projects)    │
│  - User preferences                     │
│  Size target: < 4KB                     │
├─────────────────────────────────────────┤
│  L1: KNOWLEDGE.md (read on demand)      │
│  - Recent session notes                 │
│  - Lessons learned                      │
│  - Technical decisions                  │
│  - Project context                      │
│  Size target: < 16KB                    │
└─────────────────────────────────────────┘
```

**Seeding rules:**
- L0 must be kept lean — only identity + active context
- L1 is appended to over time — organize by section (Recent, Lessons, Decisions, Projects)
- Never store secrets (tokens, passwords) in memory files

## Skill Installation

Skills are installed via the MyAgent Hub CLI:

```bash
# Search for a skill
bash <hub-cli> search "skill-name" --limit 5

# Install a skill
bash <hub-cli> install <slug>

# Verify installation
cat <workspace>/skills/<slug>/SKILL.md
```

**Post-install checklist for each skill:**
1. Read `SKILL.md` — understand what it does
2. Check for scripts that access external services
3. Verify no hardcoded secrets
4. Confirm the skill loads correctly

## Preset Configuration

### Identity Template (`presets/identity.md`)

```markdown
# Agent Identity
Name: <agent-name>
Role: <primary-role>
Timezone: <IANA-timezone>
Language: <primary-language>
```

### Preferences Template (`presets/preferences.md`)

```markdown
# User Preferences
Communication style: <concise|detailed>
Code style: <preferred-languages, formatting>
Approval policy: <auto|manual|hybrid>
```

## Quick Reference

| Task | Command |
|------|---------|
| Full bootstrap | `bash bootstrap/init.sh` |
| Install all skills | `bash bootstrap/install-skills.sh` |
| Seed memory | `bash bootstrap/seed-memory.sh` |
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