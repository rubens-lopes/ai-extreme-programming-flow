---
name: phase-gate
description: Run the exit criteria checklist for the current phase — blocks transition on failure, suggests new skills
---

## Steps

1. **Identify current phase** from CLAUDE.md or conversation context

2. **Run verification commands** based on phase:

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

3. **Check exit criteria** for the current phase:

### Phase 0 — Architecture
- [ ] `dotnet build` succeeds for all projects
- [ ] `docker compose up` starts app + DB
- [ ] CI pipeline runs green (even if no tests yet)
- [ ] At least one ADR exists per tech stack choice
- [ ] C4 Context + Container diagrams exist
- [ ] `.env.example` documents all required environment variables
- [ ] CLAUDE.md + process skills are in place
- [ ] All deliverables committed with Conventional Commits

### Phase 1 — Feature Cycles (per bounded context)
- [ ] Domain model has no infrastructure dependencies
- [ ] All acceptance criteria have corresponding tests
- [ ] All tests pass
- [ ] Domain skill document is complete and accurate
- [ ] C4 diagrams reflect current state
- [ ] All commits follow Conventional Commits
- [ ] README is up to date (new endpoints, integrations, env vars documented)

### Phase 2 — UI
- [ ] Every user-facing route has at least one E2E test
- [ ] Component tests pass (every interactive component has Vitest coverage)
- [ ] E2E tests pass (`docker compose -f docker-compose.e2e.yml up --build --exit-code-from e2e`)
- [ ] Responsive down to 375px viewport (mobile-first)
- [ ] Accessibility: semantic HTML, focus management, ARIA on dynamic content
- [ ] No console errors in browser during E2E runs

### Phase 3 — Hardening
- [ ] Health check endpoint returns 200
- [ ] Traces visible in observability backend
- [ ] CD pipeline deploys successfully
- [ ] No known OWASP vulnerabilities
- [ ] Runbook covers: deploy, rollback, incident response
- [ ] E2E tests pass against deployed environment

4. **Report results** — pass/fail per criterion with actionable details

5. **Block on failure** — do not proceed to next phase until all criteria pass

6. **Suggest new skills** — if repeatable patterns emerged during the phase, propose codifying them as a new process skill
