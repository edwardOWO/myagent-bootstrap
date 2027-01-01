# Memory & Knowledge Initialization Guide

This guide helps you set up your MyAgent memory and knowledge base for the first time.

## Overview

MyAgent uses two memory layers:

1. **MEMORY.md (L0)** — Always loaded, ~4KB max
   - User identity and preferences
   - Active context and current projects
   - Communication style

2. **KNOWLEDGE.md (L1)** — Loaded on demand, ~16KB max
   - Lessons learned from errors
   - Important decisions and rationale
   - Project notes and technical details

## Quick Start

### Step 1: Copy Templates

```bash
# Copy template files to your workspace
cp MEMORY.template.md MEMORY.md
cp KNOWLEDGE.template.md KNOWLEDGE.md
```

### Step 2: Fill in Personal Information

Edit `MEMORY.md` and replace the `[bracketed]` placeholders:

```markdown
# User

## Personal Information
- **Name**: Your Name
- **Preferred pronouns**: he/him
- **Timezone**: Asia/Taipei
- **Location**: Taipei, Taiwan

## Technical Background
- **Primary language**: Python
- **Experience level**: Intermediate
- **GitHub**: your-username

## Communication Preferences
- **Language**: Traditional Chinese
- **Style**: Direct and concise
- **Format**: Bullet points
```

### Step 3: Set Up Active Context

Update the "Active Context" section with your current work:

```markdown
# Active Context

## Current Projects
- **Website redesign**: Building a new portfolio site with React
- **API integration**: Connecting to Stripe payment API

## Recent Focus
- Completing user authentication flow
- Setting up CI/CD pipeline

## Environment Setup
- **OS**: macOS
- **Shell**: zsh
- **Editor**: VS Code
- **Preferred tools**: git, docker, kubectl
```

### Step 4: Define Preferences

Set your code style and workflow preferences:

```markdown
# Preferences

## Code Style
- **Indentation**: 2 spaces
- **Quote style**: single
- **Line length**: 100
- **Naming convention**: camelCase

## Git Workflow
- **Branch naming**: feature/xxx, fix/xxx
- **Commit style**: Conventional commits
- **PR requirements**: Reviews required
```

### Step 5: Initialize Knowledge Base

Edit `KNOWLEDGE.md` to add your first entries:

```markdown
# Knowledge Base

## Recent

### 2024-01-15: Project Setup
- **Context**: Starting new React project
- **Outcome**: Initialized with Vite, configured ESLint and Prettier
- **Next steps**: Set up routing and state management

## Lessons

### Path Resolution in Scripts
**Context**: Running Node.js scripts from different directories  
**Problem**: Relative paths break when script is called from subdirectory  
**Solution**: Use `process.cwd()` or resolve paths relative to script location

## Decisions

### Use Vite over Create React App
**Date**: 2024-01-15  
**Context**: Need faster build times for development  
**Decision**: Use Vite as build tool  
**Rationale**: 10x faster HMR, smaller bundle size, better DX  
**Alternatives**: Webpack (slower), Parcel (less mature)
```

## Best Practices

### What to Store in MEMORY.md (L0)

✅ **Do store**:
- User identity (name, timezone, language)
- Communication preferences
- Current active projects
- Code style preferences
- Git workflow preferences

❌ **Don't store**:
- Sensitive data (passwords, API keys, tokens)
- Verbose project documentation
- Historical decision logs
- Temporary debugging notes

### What to Store in KNOWLEDGE.md (L1)

✅ **Do store**:
- Lessons from errors and how to avoid them
- Important architectural decisions
- Project-specific notes and context
- Common commands and troubleshooting
- Technical patterns and best practices

❌ **Don't store**:
- User identity (goes in MEMORY.md)
- Sensitive credentials
- Ephemeral session notes
- Verbose code examples

## Memory Management

### Updating Memory

The agent can update memory automatically:

```bash
# Add to L0 (always loaded)
memory(action="add", target="memory", content="...")

# Add to L1 (on-demand)
memory(action="add", target="knowledge", section="Lessons", content="...")

# Edit existing entry
memory(action="edit", target="memory", match="...", content="...")
```

### Manual Editing

You can also edit the files directly:

```bash
# Edit MEMORY.md
vim MEMORY.md

# Edit KNOWLEDGE.md
vim KNOWLEDGE.md
```

### Memory Size Limits

- **MEMORY.md (L0)**: Keep under 4KB
  - If too large, move details to KNOWLEDGE.md
  - Focus on identity and preferences only

- **KNOWLEDGE.md (L1)**: Keep under 16KB
  - Archive old entries periodically
  - Summarize lessons instead of logging every detail

## Example Initialization

Here's a complete example for a new user:

### MEMORY.md

```markdown
# User

## Personal Information
- **Name**: Alice Chen
- **Preferred pronouns**: she/her
- **Timezone**: Asia/Taipei
- **Location**: Taipei, Taiwan

## Technical Background
- **Primary language**: TypeScript
- **Experience level**: Advanced
- **GitHub**: alicechen

## Communication Preferences
- **Language**: Bilingual (English/Chinese)
- **Style**: Direct and concise
- **Format**: Code examples with brief explanations

## Working Style
- **Decision making**: Prefers options presented before action
- **Feedback**: Likes detailed explanations for complex topics
- **Code review**: Wants detailed comments on PRs

# Active Context

## Current Projects
- **E-commerce platform**: Building with Next.js and Stripe
- **CLI tool**: Creating a GitHub automation tool in Go

## Recent Focus
- Implementing payment webhook handling
- Setting up automated testing

## Environment Setup
- **OS**: macOS
- **Shell**: zsh
- **Editor**: VS Code
- **Preferred tools**: git, docker, pnpm, turbo

# Preferences

## Code Style
- **Indentation**: 2 spaces
- **Quote style**: single
- **Line length**: 100
- **Naming convention**: camelCase for variables, PascalCase for components

## Documentation
- **Comment style**: JSDoc for functions
- **README format**: Detailed with examples
- **API docs**: Yes, auto-generated

## Git Workflow
- **Branch naming**: feature/xxx, fix/xxx, chore/xxx
- **Commit style**: Conventional commits
- **PR requirements**: Reviews required, CI must pass
```

### KNOWLEDGE.md

```markdown
# Knowledge Base

## Recent

### 2024-01-15: Stripe Integration
- **Context**: Adding payment processing to e-commerce platform
- **Outcome**: Implemented checkout flow with Stripe Elements
- **Next steps**: Add webhook handling and subscription management

## Lessons

### Stripe Webhook Signature Verification
**Context**: Testing webhook endpoints locally  
**Problem**: Webhooks fail signature verification in development  
**Solution**: Use Stripe CLI to forward webhooks: `stripe listen --forward-to localhost:3000/api/webhooks`

### Next.js Dynamic Imports
**Context**: Building components that use browser-only APIs  
**Problem**: Server-side rendering fails with "window is not defined"  
**Solution**: Use `dynamic(() => import(...), { ssr: false })` for client-only components

## Decisions

### Use Turborepo for Monorepo Management
**Date**: 2024-01-10  
**Context**: Managing multiple packages (web, api, cli, shared)  
**Decision**: Use Turborepo with pnpm workspaces  
**Rationale**: Faster builds with caching, simple configuration, good DX  
**Alternatives**: Nx (more complex), Lerna (less active)

### Choose Drizzle ORM over Prisma
**Date**: 2024-01-12  
**Context**: Need type-safe database access with PostgreSQL  
**Decision**: Use Drizzle ORM  
**Rationale**: Better TypeScript integration, SQL-like syntax, lighter weight  
**Alternatives**: Prisma (heavier, less flexible)

## Projects

### E-commerce Platform
**Status**: Active  
**Repository**: github.com/alicechen/ecommerce  
**Description**: Full-stack e-commerce with Next.js, Stripe, and PostgreSQL  
**Key files**: 
- `apps/web/` - Next.js frontend
- `apps/api/` - tRPC backend
- `packages/db/` - Drizzle schema and migrations

**Notes**: Using Stripe Connect for marketplace features

### GitHub CLI Tool
**Status**: Active  
**Repository**: github.com/alicechen/gh-auto  
**Description**: Automate GitHub workflows (PR creation, issue triage, release notes)  
**Key files**:
- `cmd/gh-auto/` - CLI entrypoint
- `internal/github/` - GitHub API client
- `internal/config/` - Configuration management

**Notes**: Using Cobra for CLI framework, go-github for API client

## Technical Notes

### Environment Setup
- **Package manager**: pnpm
- **Build tool**: Turborepo
- **Testing framework**: Vitest (frontend), go test (backend)
- **CI/CD**: GitHub Actions

### Common Commands
```bash
# Install dependencies
pnpm install

# Run development server
pnpm dev

# Run tests
pnpm test

# Build for production
pnpm build

# Run database migrations
pnpm db:migrate
```

### Troubleshooting
- **Issue**: Turborepo cache not working
  - **Diagnosis**: Check if `.turbo` directory exists and has correct permissions
  - **Fix**: Run `rm -rf .turbo && pnpm build` to reset cache

- **Issue**: Stripe webhook not receiving events
  - **Diagnosis**: Check if webhook endpoint is publicly accessible
  - **Fix**: Use `stripe listen --forward-to` for local development

## References

### Documentation
- [Next.js Docs](https://nextjs.org/docs)
- [Stripe API Reference](https://stripe.com/docs/api)
- [Drizzle ORM Guide](https://orm.drizzle.team/docs/overview)
- [Turborepo Documentation](https://turbo.build/repo/docs)

### Tools
- **Stripe CLI**: Test webhooks and manage payments locally
- **Vitest**: Fast unit testing for TypeScript
- **Drizzle Kit**: Database migrations and schema management

### Resources
- [Next.js Learn](https://nextjs.org/learn) - Official tutorial
- [Stripe Examples](https://github.com/stripe-samples) - Sample integrations
- [Turborepo Examples](https://github.com/vercel/turborepo/tree/main/examples) - Monorepo patterns
```

## Next Steps

After initializing your memory:

1. **Start working** — The agent will learn from your interactions
2. **Review periodically** — Update memory as preferences change
3. **Archive old entries** — Move completed projects to archive
4. **Share templates** — Help others get started with MyAgent

## Questions?

- Check the [MyAgent documentation](https://github.com/your-org/myagent)
- Ask the agent: "How do I update my memory?"
- Review examples in the templates

Happy coding! 🚀
