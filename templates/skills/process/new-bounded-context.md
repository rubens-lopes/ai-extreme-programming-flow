---
name: new-bounded-context
description: Scaffold a new bounded context — creates Domain, Infrastructure, Api projects with tests and wiring
---

## Steps

1. Choose context name (PascalCase, singular noun — e.g., `Billing`, `Identity`)
2. Create project structure:
   - `Src/{Context}/Domain/{Context}.Domain.csproj` — refs only `Shared.csproj`, set `RootNamespace` to `{Project}.{Context}.Domain`
   - `Src/{Context}/Infrastructure/{Context}.Infrastructure.csproj` — refs `{Context}.Domain.csproj`, set `RootNamespace` to `{Project}.{Context}.Infrastructure`
   - `Src/{Context}/Api/{Context}.Api.csproj` — refs `{Context}.Domain.csproj` only, set `RootNamespace` to `{Project}.{Context}.Api`
   - `Tests/{Context}.Domain.Tests/{Context}.Domain.Tests.csproj` — refs `{Context}.Domain.csproj`, TUnit + Shouldly
   - `Tests/{Context}.Integration.Tests/{Context}.Integration.Tests.csproj` — refs `{Context}.Api.csproj` + `{Context}.Infrastructure.csproj`, TUnit + Shouldly + Testcontainers
3. Create `Src/{Context}/Domain/Events/` directory
4. Create `Src/{Context}/Api/Registration.cs` with `IServiceCollection` extension `Add{Context}Context()`
5. Create `Src/{Context}/Infrastructure/Registration.cs` with `IServiceCollection` extension `Add{Context}Infrastructure()`
6. Wire in `Src/Host/Program.cs`: call both registration extensions
7. Add all new projects to the `.slnx` solution file
8. Create domain skill: `.claude/skills/domain/{context}.md` from `context-template.md`
9. Verify: `dotnet build` succeeds
10. Commit: `feat({context}): scaffold bounded context`
