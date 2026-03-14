---
name: new-migration
description: EF Core migration checklist — create, review SQL, test up/down
---

## Steps

1. Verify the model changes compile: `dotnet build`
2. Create migration: `dotnet ef migrations add {Name} --project Src/{Context}/Infrastructure --startup-project Src/Host`
3. Review the generated migration file in `Src/{Context}/Infrastructure/Persistence/Migrations/`
4. Check the `Up()` method — verify SQL is correct, no data loss
5. Check the `Down()` method — verify it cleanly reverses the migration
6. Apply to local DB: `dotnet ef database update --project Src/{Context}/Infrastructure --startup-project Src/Host`
7. Run integration tests: `dotnet test Tests/{Context}.Integration.Tests`
8. If tests fail, fix and re-run
9. Commit: `feat({context}): add {migration description} migration`

## Notes

If using a single shared DbContext, adjust `--project` to point to the project containing the DbContext.
