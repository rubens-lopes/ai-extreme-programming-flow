# AI Xtreme Programming Flow

A reusable process framework for AI-assisted .NET development using DDD/CQRS. Consumed as a git submodule (`.build/`) to provide flow documentation, skill templates, ADR/C4 templates, and shared build configuration.

## Quick Start

```bash
git submodule add git@github.com:rubens-lopes/ai-extreme-programming-flow.git .build
```

## Bootstrap a new project

```bash
cp .build/templates/claude/CLAUDE-TEMPLATE.md CLAUDE.md
cp .build/templates/env/.env.example .env.example
mkdir -p .claude/skills/process docs/adr docs/c4
cp -r .build/templates/skills/process/* .claude/skills/process/
cp .build/templates/adr/ADR-TEMPLATE.md docs/adr/
cp .build/templates/c4/*.mmd docs/c4/
cp .build/templates/gitignore/.gitignore.template .gitignore
cp .build/Directory.Build.props .
cp .build/.editorconfig .
```

## Updating

Pull the latest changes from the submodule and pin the new commit:

```bash
cd .build
git pull origin main
cd ..
git add .build
git commit -m "chore: update .build submodule to latest"
```

## Rules

- **Read-only from consuming projects** — all changes to the submodule go through this repo directly.
- **Templates are copied, not symlinked** — symlinks are platform-dependent. Copy files into your project and adapt as needed.
- **Pin to a specific commit** — each consuming project pins to a specific submodule commit. Update deliberately by pulling and re-pinning.

## Contents

| Path | Description |
|------|-------------|
| `ai-extreme-programming-flow.md` | The full flow document — phases, principles, conventions, and architecture guidance |
| `HISTORY.md` | Evolution log from v1 to v2, including lessons learned |
| `templates/skills/process/` | Reusable process skill templates (new-feature, new-migration, new-adr, etc.) |
| `templates/skills/domain/` | Skeleton template for project-specific domain skills |
| `templates/adr/` | ADR template (numbered markdown format) |
| `templates/c4/` | C4 Context and Container diagram starters (Mermaid `.mmd`) |
| `templates/env/` | `.env.example` template with documented placeholder variables |
| `templates/gitignore/` | `.gitignore.template` — starter `.gitignore` for consuming projects |
| `templates/claude/` | `CLAUDE-TEMPLATE.md` — starter for the project's `CLAUDE.md` |
| `Directory.Build.props` | Shared MSBuild properties (TreatWarningsAsErrors, etc.) |
| `.editorconfig` | Code style conventions for .NET projects |
