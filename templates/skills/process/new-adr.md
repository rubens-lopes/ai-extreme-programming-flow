---
name: new-adr
description: Create a new Architecture Decision Record — assigns number, fills template, commits
---

## Steps

1. Find the highest-numbered ADR in `docs/adr/` and increment by 1
2. Copy `ADR-TEMPLATE.md` (from `.build/templates/adr/` or the project's `docs/adr/`) to `docs/adr/ADR-{NNN}-{slug}.md`
3. Replace `{NNN}` with the zero-padded number and `{Title}` with the decision title
4. Fill in all sections: Status (set to `Accepted`), Context, Decision, Alternatives Considered, Consequences
5. If this ADR supersedes an existing one, update the old ADR's Status to `Superseded by ADR-{NNN}`
6. Commit: `docs(adr): ADR-{NNN} {short description}`
