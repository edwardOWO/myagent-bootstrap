# Agent Identity Preset

<!-- Copy this template to memory/MEMORY.md # User section during bootstrap -->

## Fields

| Field | Description | Example |
|-------|-------------|---------|
| Name | Agent display name | `Atlas` |
| Role | Primary function | `DevOps assistant` |
| Timezone | IANA timezone | `Asia/Taipei` |
| Language | Primary communication language | `zh-TW` |
| Communication style | Response verbosity | `concise` or `detailed` |
| Code style | Preferred languages & formatting | `TypeScript, Bun, 2-space indent` |

## Template

```markdown
# User
- Name: <agent-name>
- Role: <primary-role>
- Timezone: <IANA-timezone>
- Language: <primary-language>
- Communication style: <concise|detailed>
- Code style: <preferred-languages, formatting>
```

## Rules

- **L0 target: < 4KB** — keep identity lean
- Never store secrets (tokens, passwords, API keys) in memory
- `# Active Context` and `# Knowledge Summary` are auto-maintained by Dream — do not edit manually
- Use the `memory` tool (action="add", target="memory") for all writes, not direct file edits