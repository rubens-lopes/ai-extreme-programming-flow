# AI Xtreme Programming Flow

Version: 2.0

A phase-gated development workflow for AI-assisted .NET projects using DDD/CQRS. Domain-agnostic — the flow applies to any project, with domain-specific knowledge living in SKILL.md files.

## Principles

1. **Documentation is continuous** — CLAUDE.md, ADRs, C4 diagrams, and SKILL.md files are updated at every phase.
2. **Each phase has a definition of done** — A SKILL.md-powered checklist that must be satisfied before moving to the next phase.
3. **Phases can trigger revisiting** — Going back is allowed but conscious. Document why in an ADR if the change is architectural.
4. **Compiler-enforced boundaries** — Dependency rules are structural (project references), not conventional.
5. **Conventional Commits** — All commits follow the [Conventional Commits](https://www.conventionalcommits.org/) spec. Scopes map to bounded contexts.
6. **Decisions are recorded** — Any non-obvious architectural choice gets an ADR.
7. **`.env` as single source of truth** — Everything that varies per environment lives in `.env`. `appsettings.json` is for structural defaults only.

## Tech Stack

| Concern | Default | Alternative |
|---------|---------|-------------|
| Language | C# / .NET 10+ | — |
| Architecture | DDD + CQRS (Vertical Slices within bounded contexts) | — |
| Messaging/Mediator | Wolverine | — |
| Database | PostgreSQL via EF Core | — |
| Backend Testing | TUnit + Shouldly + Testcontainers | — |
| Frontend Framework | Decision deferred to Phase 0 (ADR) | — |
| Frontend Testing | Vitest | — |
| Frontend Package Manager | pnpm | bun |
| Styling | Decision deferred to Phase 0 (ADR) | — |
| i18n | Decision deferred to Phase 0 (ADR) | — |
| Dev Environment | Docker Compose (app + DB + any infra) | — |
| CI/CD | GitHub Actions | — |
| Observability | OpenTelemetry .NET SDK | — |
| Diagrams | C4 (Mermaid `.mmd` files) | — |
| Commit Convention | Conventional Commits | — |
| Architecture Records | ADR (Markdown, numbered) | — |

### Stack Decisions

- **Every choice gets an ADR in Phase 0** — even "obvious" ones like C# or PostgreSQL. The ADR captures *why* it's the right fit for *this* project, alternatives considered, and conditions under which you'd revisit.
- **Prefer OSS libraries** — paid libraries are allowed when they provide clear, justified value. Document the trade-off (cost vs. build-it-yourself vs. OSS alternative) in an ADR.
- **Monorepo vs. separate repos** (backend + frontend) — deferred to Phase 0 (ADR). Default recommendation: monorepo (atomic changes, shared E2E, path-filtered CI). See "Backend + frontend live in the same repo" in Key Rules.

## Folder Structure

```
project-root/
  .build/                              ← git submodule (process + tooling templates)
    ai-extreme-programming-flow.md
    templates/
      skills/
        process/                       ← new-feature.md, new-migration.md, new-adr.md, ...
        domain/                        ← context-template.md (skeleton for domain skills)
      adr/                             ← ADR template (numbered markdown)
      c4/                              ← C4 context + container starters
      env/                             ← .env.example template
  .claude/
    skills/                            ← active skills (Claude discovers these)
      process/                         ← copied/adapted from .build/templates/skills/
        new-feature.md
        new-migration.md
        new-adr.md
        new-bounded-context.md
        phase-gate.md
      domain/                          ← project-specific, written in Phase 1
        {context}.md
  docs/
    adr/                               ← ADR-001-why-postgresql.md, ...
    c4/                                ← c4-context.mmd, c4-container.mmd
  Src/
    Shared/                            ← Shared.csproj (value objects, domain events, base classes)
    {Context}/
      Domain/                          ← {Context}.Domain.csproj (refs only Shared)
        {Aggregate}.cs
        I{Port}.cs
        Events/
      Infrastructure/                  ← {Context}.Infrastructure.csproj → refs Domain
        Persistence/
          Configuration.cs
          Repository.cs
          Migrations/
        ExternalServices/
      Api/                             ← {Context}.Api.csproj → refs Domain only
        Commands/
          Create.cs                    ← Wolverine handler + request + response
        Queries/
          Get.cs
          List.cs
        Registration.cs                ← IServiceCollection extension: AddBeingsContext()
    Host/                              ← Host.csproj (composition root, Program.cs, refs all Api + Infrastructure projects)
  Web/                                 ← frontend (framework chosen per project)
    package.json
    vitest.config.ts
    src/
  Tests/
    {Context}.Domain.Tests/            ← pure unit tests, no infra
    {Context}.Integration.Tests/       ← Testcontainers, real DB
    Host.Tests/                        ← cross-context integration
    E2e/                               ← black-box, Playwright
  .env.example                         ← committed, placeholder values
  .env                                 ← gitignored
  .editorconfig
  .gitignore
  .gitmodules
  Directory.Build.props
  global.json
  {Project}.slnx
  CLAUDE.md                            ← lean index, points to .claude/skills/
  README.md
```

### Key Rules

- **Naming**: PascalCase for .NET folders. No redundant prefixes/suffixes — namespace provides context.
- **Namespace = folder path from `Src/`**: The folder path maps directly to the namespace by joining segments with dots. The `.csproj` file sets `RootNamespace` accordingly.
  - `Src/Shared/Shared.csproj` → namespace `{Project}.Shared`
  - `Src/Beings/Domain/Beings.Domain.csproj` → namespace `{Project}.Beings.Domain`
  - `Src/Beings/Infrastructure/Beings.Infrastructure.csproj` → namespace `{Project}.Beings.Infrastructure`
  - `Src/Beings/Api/Beings.Api.csproj` → namespace `{Project}.Beings.Api`
  - `Src/Host/Host.csproj` → namespace `{Project}.Host`
  - `Tests/Beings.Domain.Tests/Beings.Domain.Tests.csproj` → namespace `{Project}.Beings.Domain.Tests`
- **Project references enforce layers (ports-and-adapters)**:
  - `Domain.csproj` → refs only Shared (pure domain, zero infrastructure)
  - `Infrastructure.csproj` → refs Domain (implements ports/interfaces)
  - `Api.csproj` → refs Domain only (handlers depend on domain ports; Infrastructure implementations are injected at runtime by Host)
  - `Host.csproj` → refs all Api + Infrastructure projects (composition root wires implementations to interfaces)
- **Service registration**: each Api project exposes an `IServiceCollection` extension (e.g., `AddBeingsContext()`) that registers domain services. Each Infrastructure project exposes a similar extension (e.g., `AddBeingsInfrastructure()`) that registers repository implementations and EF Core config. Host calls both.
- **Shared** is the only cross-context dependency.
- **Inter-context communication** uses domain events via Wolverine:
  - Event contracts (records) live in the publishing context's `Domain/Events/` folder
  - Handlers for context B reacting to context A's events live in `B.Api/EventHandlers/`
  - Events are in-process by default (Wolverine's local queue). Move to durable (outbox) via ADR when reliability requirements demand it.
  - Event versioning: add new event types rather than modifying existing ones. Document in ADR if a breaking event change is needed.
- **Migrations** live inside each context's Infrastructure.
- **DbContext strategy** (single shared vs. per-context) — decided via ADR in Phase 0. Trade-offs to consider:
  - **Single DbContext**: simpler migrations, shared transactions, but weakens bounded context isolation
  - **Per-context DbContext**: strong isolation, independent migrations, but cross-context queries need coordination and shared tables (e.g., ASP.NET Identity) require a dedicated shared DbContext
- **Skills**: `.build/` provides templates; `.claude/skills/` holds active project skills. Domain skills are project-specific, process skills are adapted from templates.
- **Backend + frontend live in the same repo** — atomic changes, shared E2E tests, path-filtered CI. Document as an ADR in Phase 0.
- **Bounded context retirement**: to remove a context, delete its projects + tests + migrations, remove its event handlers from other contexts, archive its domain skill, and document the removal in an ADR.

## Phase Definitions

### Phase 0 — Architecture

**Goal**: Establish the foundation so that Phase 1 starts with a buildable, testable, CI-protected codebase.

**Deliverables**:
- C4 Context + Container diagrams (`docs/c4/`)
- ADRs for every tech stack choice (`docs/adr/`)
- Folder scaffold with all `.csproj` files, `Directory.Build.props`, `.slnx`
- `.env.example` + `.env` + `appsettings.json` (structural defaults only)
- Docker Compose (app + DB)
- CI pipeline (build, test, dependency scan, secret detection)
- CLAUDE.md (lean index: domain overview, conventions, pointers to skills)
- Process skills copied/adapted from `.build/templates/` into `.claude/skills/process/`
- Bounded contexts identified and documented (names only — no domain modeling yet)
- `README.md` (project overview, how to run, how to contribute, how to set up integrations and non-trivial environment variables)

**Exit criteria**:
- [ ] `dotnet build` succeeds for all projects
- [ ] `docker compose up` starts app + DB
- [ ] CI pipeline runs green (even if no tests yet)
- [ ] At least one ADR exists per tech stack choice
- [ ] C4 Context + Container diagrams exist
- [ ] `.env.example` documents all required environment variables
- [ ] CLAUDE.md + process skills are in place
- [ ] All deliverables committed with Conventional Commits

### Phase 1 — Feature Cycles (per bounded context)

**Goal**: Build each bounded context through a disciplined cycle. This phase repeats for each context.

**Cycle per context**:
1. **Domain Model** — Aggregates, entities, value objects, domain events, repository ports in `{Context}.Domain/`
2. **Domain skill** — Write `.claude/skills/domain/{context}.md` capturing invariants, rules, entity relationships
3. **TDD** — Write failing tests first (TUnit). Domain tests in `{Context}.Domain.Tests/`, integration tests in `{Context}.Integration.Tests/`
4. **Implementation** — Infrastructure (EF Core, external services) + API handlers (Wolverine commands/queries)
5. **Integration** — Cross-context verification in `Host.Tests/` if the context interacts with others
6. **C4 update** — Refresh Container diagram if new components emerged
7. **ADR** — Record any non-obvious decisions made during the cycle

**Exit criteria (per context)**:
- [ ] Domain model has no infrastructure dependencies
- [ ] All acceptance criteria have corresponding tests
- [ ] All tests pass
- [ ] Domain skill document is complete and accurate
- [ ] C4 diagrams reflect current state
- [ ] All commits follow Conventional Commits
- [ ] README is up to date (new endpoints, integrations, env vars documented)

### Phase 2 — UI

**Goal**: Build the user-facing frontend, one bounded context at a time.

**Deliverables**:
- Frontend scaffold (framework, routing, styling — per Phase 0 ADRs)
- Pages/components per bounded context
- Component tests (Vitest)
- E2E tests (Playwright)
- E2E test infrastructure (`docker-compose.e2e.yml` with app + DB + test runner, test data seeding strategy documented in ADR)
- i18n setup (if applicable)

**Exit criteria**:
- [ ] Every user-facing route has at least one E2E test
- [ ] Component tests pass (every interactive component has Vitest coverage)
- [ ] E2E tests pass (`docker compose -f docker-compose.e2e.yml up --build --exit-code-from e2e`)
- [ ] Responsive down to 375px viewport (mobile-first)
- [ ] Accessibility: semantic HTML, focus management, ARIA on dynamic content
- [ ] No console errors in browser during E2E runs

### Phase 3 — Hardening

**Goal**: Production readiness — performance, observability, security, operational resilience.

**Deliverables**:
- Observability (OpenTelemetry traces, metrics, health checks)
- CD pipeline (deployment to target environment)
- Performance review (N+1 queries, missing indexes, caching)
- Security review (OWASP top 10, rate limiting, input validation)
- Operational runbook
- Load/stress testing (if applicable — ADR to decide)

**Exit criteria**:
- [ ] Health check endpoint returns 200
- [ ] Traces visible in observability backend
- [ ] CD pipeline deploys successfully
- [ ] No known OWASP vulnerabilities
- [ ] Runbook covers: deploy, rollback, incident response
- [ ] E2E tests pass against deployed environment

## Configuration Strategy

### `.env` as single source of truth

Everything that varies per environment lives in `.env`. No `dotnet user-secrets`, no `appsettings.{Environment}.json` overrides for env-specific values.

**`.env.example`** (committed):
```env
# Database
CONNECTIONSTRINGS__DEFAULTCONNECTION=Host=localhost;Port=5432;Database=myapp;Username=postgres;Password=

# JWT
JWT__SECRET=
JWT__ACCESSTOKENMINUTES=15
JWT__REFRESHTOKENDAYS=7

# Encryption
ENCRYPTION__AESKEY=
ENCRYPTION__HMACKEY=

# External Services
WHATSAPP__PHONENUMBERID=
WHATSAPP__ACCESSTOKEN=

# Observability
OPENTELEMETRY__OTLPENDPOINT=
OPENTELEMETRY__OTLPHEADERS=
```

**`.env`** (gitignored): same keys, real values.

**`appsettings.json`**: structural defaults only — things that are the same across all environments and describe *shape*, not *values*:
```json
{
  "Logging": {
    "LogLevel": { "Default": "Information" }
  },
  "RateLimit": {
    "WindowInMinutes": 15
  }
}
```

### How it flows

| Context | Source | Mechanism |
|---------|--------|-----------|
| Docker Compose | `.env` | `env_file: .env` on services |
| Local `dotnet run` | `.env` | Load via a `.env` loader library (e.g., DotNetEnv — ADR in Phase 0) or shell `export $(cat .env)` |
| CI | GitHub Secrets | `env:` block in workflow |
| Production | Platform env vars | Railway / Azure / AWS config |

### Rules

- **Never put secrets in `appsettings.json`** — not even in `appsettings.Development.json`
- **Dev-only seed data** (e.g., test users with fixed OTP codes) lives in `appsettings.Development.json` as structural config — these are not secrets, they're development fixtures. Guard with `if (env.IsDevelopment())` at startup.
- **`.env.example` is documentation** — every variable has a comment explaining what it's for, what format it expects, and where to get the value
- **Test configuration** uses inline values in test fixtures — no `.env` dependency in tests
- **ADR required** if a new external service integration adds env vars

## Conventional Commits

Format: `<type>(<scope>): <description>`

**Types**:

| Type | When |
|------|------|
| `feat` | New feature or capability |
| `fix` | Bug fix |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `test` | Adding or updating tests |
| `docs` | Documentation only |
| `ci` | CI/CD pipeline changes |
| `chore` | Build process, dependencies, tooling |
| `perf` | Performance improvement |

**Scopes** map to bounded contexts or cross-cutting areas:
- Bounded contexts: `feat(beings):`, `fix(identity):`, `test(weighing):`
- Frontend: use the bounded context scope — `feat(beings): add beings list page`. Use `feat(web):` only for cross-cutting frontend work (scaffold, routing setup, shared components).
- Cross-cutting: `ci(pipeline):`, `docs(adr):`, `chore(deps):`, `refactor(shared):`
- No scope for project-wide changes: `chore: initial scaffold`

**Breaking changes**: append `!` before colon — `feat(identity)!: replace JWT with PASETO`

## Architecture Decision Records (ADRs)

**Location**: `docs/adr/`

**Naming**: `ADR-{NNN}-{slug}.md` — e.g., `ADR-001-why-postgresql.md`

**Template**:

```markdown
# ADR-{NNN}: {Title}

## Status
Proposed | Accepted | Deprecated | Superseded by ADR-{NNN}

## Context
What is the issue or decision we're facing?

## Decision
What did we decide and why?

## Alternatives Considered
What other options were evaluated? Why were they rejected?

## Consequences
What are the trade-offs? What becomes easier or harder?
```

**Rules**:
- **ADRs are immutable once accepted** — if a decision changes, write a new ADR that supersedes the old one.
- **Phase 0 produces ADRs for every tech stack choice**.
- **Phase 1+ produces ADRs for non-obvious decisions**.
- **A process skill automates creation** — reads the template, assigns the next number, scaffolds the file.

## SKILL.md Strategy

### Process skills

Reusable checklists for recurring operations. Adapted from `.build/templates/skills/process/` during Phase 0.

| Skill | Purpose |
|-------|---------|
| `new-bounded-context.md` | Scaffold a new context (Domain + Infrastructure + Api projects, test projects, wiring in Host) |
| `new-feature.md` | Add a command or query within an existing context (handler, request, response, tests) |
| `new-migration.md` | EF Core migration checklist (create, review SQL, test up/down) |
| `new-adr.md` | Create an ADR (assign number, fill template, commit) |
| `new-integration.md` | Add an external service integration (port in Domain, adapter in Infrastructure, env vars, ADR) |
| `phase-gate.md` | Run the exit criteria checklist for the current phase |

### Domain skills

Project-specific knowledge per bounded context. Written during Phase 1 as each context is modeled.

Example `.claude/skills/domain/beings.md`:
```markdown
---
name: beings
description: Beings bounded context — aggregates, invariants, and API contracts
---

## Aggregates
- Being (root): name, species, birth date, target weight
- Member: user association (many-to-many)

## Invariants
- A being must always have at least one member
- Species is immutable after creation
- Target weight is optional, must be positive if set

## Domain Events
- BeingCreated, MemberAdded, MemberRemoved

## API Surface
- POST /beings — create
- GET /beings — list (filtered by membership)
- ...
```

### CLAUDE.md becomes a lean index

Contains: project identity, tech stack table, folder structure, cross-cutting conventions, and pointers to `.claude/skills/`.

### Lifecycle

```
Phase 0: Copy process skills from .build/templates/ → .claude/skills/process/
Phase 1: Write domain skills as each context is modeled
Phase 2: Update domain skills if UI work surfaces new API contracts
Phase 3: Update process skills if hardening reveals new checklists
```

## Git Submodule Strategy

### The `.build/` submodule

A separate git repo containing the process framework, shared across all products.

**Repo name**: `ai-extreme-programming-flow` (mounts at `.build/` in consuming projects via `.gitmodules`)

**Repo contents**:
```
ai-extreme-programming-flow/                           ← repo root (mounted as .build/ in projects)
  ai-extreme-programming-flow.md
  templates/
    skills/
      process/
        new-bounded-context.md
        new-feature.md
        new-migration.md
        new-adr.md
        new-integration.md
        phase-gate.md
      domain/
        context-template.md
    adr/
      ADR-TEMPLATE.md
    c4/
      c4-context.mmd
      c4-container.mmd
    env/
      .env.example
    gitignore/
      .gitignore.template
    claude/
      CLAUDE-TEMPLATE.md
  Directory.Build.props
  .editorconfig
```

### How a new project uses it

```bash
git init my-project && cd my-project
git submodule add <repo-url> .build
cp .build/templates/claude/CLAUDE-TEMPLATE.md CLAUDE.md
cp .build/templates/env/.env.example .env.example
cp -r .build/templates/skills/process/ .claude/skills/process/
cp .build/templates/adr/ADR-TEMPLATE.md docs/adr/
cp .build/templates/c4/*.mmd docs/c4/
cp .build/templates/gitignore/.gitignore.template .gitignore
```

### Rules

- **The submodule is read-only from the consuming project** — changes go through the submodule's own repo.
- **Templates are copied, not symlinked** — including `Directory.Build.props` and `.editorconfig` (symlinks are platform-dependent; copy and note in README when to sync).
- **Domain skills never go in the submodule** — they're project-specific.
- **Version pinning** — each project pins to a specific submodule commit. Update deliberately.

## Verification & Phase Gates

### Verification commands

| Check | Command | Phases |
|-------|---------|--------|
| Build | `dotnet build` | All |
| Domain tests | `dotnet test Tests/{Context}.Domain.Tests` | 1+ |
| Integration tests | `dotnet test Tests/{Context}.Integration.Tests` | 1+ |
| Frontend tests | `pnpm test` (in `Web/`) | 2+ |
| E2E tests | `docker compose -f docker-compose.e2e.yml up --build --exit-code-from e2e` | 2+ |
| Lint / SAST | `dotnet build` (TreatWarningsAsErrors) | All |
| Dependency scan | `dotnet list package --vulnerable` + `pnpm audit` | All |
| Secret detection | `gitleaks detect` | All |

### Phase gate skill

When invoked, the `phase-gate.md` skill:
1. Identifies the current phase from context
2. Runs the applicable verification commands
3. Checks each exit criterion from the phase definition
4. Reports pass/fail with actionable details
5. Blocks phase transition on any failure
6. Suggests new skills if repeatable patterns emerged during the phase

### Session-end rule

Before ending any session, run the highest-level verification available for the current phase. Fix any issues before finishing.

### Gate override

If a gate check fails and you consciously proceed, document it in a commit comment or ADR. Never silently skip a gate.

## History

See [HISTORY.md](HISTORY.md)
