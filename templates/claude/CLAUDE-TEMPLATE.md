# {Project Name}

{One-sentence description of the project.}

## Process

Follow `ai-extreme-programming-flow.md` (in `.build/`) for the full development workflow.

- Documentation is updated at every phase (CLAUDE.md, README, ADRs, skills)
- Each phase can trigger revisiting previous phases
- **Verification gate**: Before ending any session, run the phase-gate skill. Fix any issues before finishing.

## Domain

{Brief domain description.}

### Bounded Contexts

| Context | Status | Description |
|---------|--------|-------------|
| **{Context}** | Not started | {Description} |

## Tech Stack

| Concern | Choice |
|---------|--------|
| Language | C# / .NET 10+ |
| Architecture | DDD + CQRS (Vertical Slices within bounded contexts) |
| Messaging | Wolverine |
| Database | PostgreSQL via EF Core |
| Backend Testing | TUnit + Shouldly + Testcontainers |
| Frontend | {Chosen in Phase 0 ADR} |
| Frontend Testing | Vitest |
| Package Manager | pnpm |
| Dev Environment | Docker Compose |

## Folder Structure

See `ai-extreme-programming-flow.md` in `.build/` for the canonical structure.

## Conventions

- **Naming**: PascalCase for .NET folders. No redundant prefixes/suffixes.
- **Namespaces**: folder path from `Src/` joined with dots (e.g., `Src/Beings/Domain/` → `{Project}.Beings.Domain`)
- **Commits**: Conventional Commits — `<type>(<scope>): <description>`
- **Secrets**: `.env` only. Never in `appsettings.json`.
- **ADRs**: `docs/adr/ADR-{NNN}-{slug}.md`

## Skills

- **Process workflows**: `.claude/skills/process/` (new-feature, new-migration, new-adr, new-bounded-context, new-integration, phase-gate)
- **Domain knowledge**: `.claude/skills/domain/` (one per bounded context)
