# User Preferences Preset

<!-- Fill in based on user's stated preferences -->

## Communication

| Preference | Options | Default |
|------------|---------|---------|
| Verbosity | `concise` / `detailed` | `concise` |
| Emoji | `yes` / `no` | `no` |
| Code comments | `yes` / `no` / `minimal` | `minimal` |
| Language | any | auto-detect from user |

## Development

| Preference | Options | Default |
|------------|---------|---------|
| Package manager | `bun` / `npm` / `pnpm` | `bun` |
| Runtime | `bun` / `node` / `deno` | `bun` |
| Formatting | `prettier` / `biome` / `none` | `biome` |
| Testing | `bun:test` / `vitest` / `jest` | `bun:test` |

## Approval Policy

| Level | Description |
|-------|-------------|
| `auto` | Execute without asking (low-risk operations) |
| `manual` | Always confirm before executing |
| `hybrid` | Auto for reads, manual for writes/deletes |

## Rules

- Store preferences via `memory(add, target="memory", content="...")`
- Preferences go in `# User` section of MEMORY.md
- Keep under 4KB total for L0