---
name: new-feature
description: Add a command or query within an existing bounded context — handler, request, response, tests
---

## Steps

1. Decide: Command (write) or Query (read)?
2. Create request record in `Src/{Context}/Api/Commands/{Name}.cs` or `Src/{Context}/Api/Queries/{Name}.cs`
3. Create response record in the same file (or a shared responses file if reused)
4. If Command: define any new domain events in `Src/{Context}/Domain/Events/`
5. If new port needed: define interface in `Src/{Context}/Domain/I{Port}.cs`
6. Write failing domain test in `Tests/{Context}.Domain.Tests/` (if business logic involved)
7. Run test — verify it fails
8. Implement domain logic
9. Run test — verify it passes
10. If new port: implement adapter in `Src/{Context}/Infrastructure/`
11. Write Wolverine handler in the request file (convention: `public static async Task<Response> Handle(Request, ...)`)
12. Write failing integration test in `Tests/{Context}.Integration.Tests/`
13. Run test — verify it fails
14. Wire endpoint in `Src/{Context}/Api/Registration.cs` if needed
15. Run all tests — verify they pass
16. Update domain skill `.claude/skills/domain/{context}.md` with new API surface / invariants
17. Commit: `feat({context}): {short description}`
