# AI Xtreme Programming Flow — History

Evolution log for the AI XP Flow. Each version section documents what changed and why.

## v1 → v2

| v1 | v2 | Why |
|----|-----|-----|
| 7 linear phases | 4 phases with gates | CI/observability are no longer late phases |
| CLAUDE.md monolith | Lean index + skills | Scalable, discoverable by AI |
| No ADRs | ADRs from Phase 0 | Decisions are recorded, not folklore |
| C4 added late | C4 in Phase 0 | Architecture visible before code |
| xUnit | TUnit | Parallel-first, modern .NET testing |
| `dotnet user-secrets` | `.env` files | Single source of truth for env config |
| No commit convention | Conventional Commits | Readable history, changelog-ready |
| Flat vertical slices | DDD/CQRS with bounded context projects | Compiler-enforced boundaries |
| Direct handler calls | Wolverine | Command/query dispatch, domain events, growth path |
| No submodule | `.build/` submodule | Process framework shared across products |
| No process skills | `.claude/skills/process/` | Repeatable workflows codified |

### Lessons from v1 (Vigilantes do Peso)

- CLAUDE.md grew to 300+ lines — became hard to maintain and for AI to parse selectively
- C4 diagrams were added in Phase 5 (UI) when they should have existed before any code
- CI pipeline was Phase 6 — weeks of coding without automated checks
- `dotnet user-secrets` didn't transfer between machines or into Docker easily
- No commit convention made git history hard to scan
- Vertical slices worked but lacked compiler-enforced boundaries between contexts
- Process knowledge lived in memory (CLAUDE.md memories) instead of reusable skills
