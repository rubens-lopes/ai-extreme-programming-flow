---
name: new-integration
description: Add an external service integration — port in Domain, adapter in Infrastructure, env vars, ADR
---

## Steps

1. Define the port (interface) in `Src/{Context}/Domain/I{Service}.cs`
2. Create the adapter in `Src/{Context}/Infrastructure/ExternalServices/{Service}.cs`
3. Register in `Src/{Context}/Infrastructure/Registration.cs`
4. Add required environment variables to `.env.example` with documentation comments
5. Add environment variables to `.env`
6. If conditional (optional service): register conditionally based on config presence
7. Create a fake/test implementation for development/testing if the real service has side effects
8. Write integration test in `Tests/{Context}.Integration.Tests/` using the fake
9. Run tests — verify they pass
10. Update README: document how to obtain credentials and configure the integration
11. Create ADR: `docs(adr): ADR-{NNN} why {service} for {purpose}`
12. Update domain skill `.claude/skills/domain/{context}.md`
13. Commit: `feat({context}): integrate {service}`
