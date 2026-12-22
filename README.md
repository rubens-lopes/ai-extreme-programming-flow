# AI Xtreme Programming Flow

Processo de desenvolvimento para projetos feitos em par com um agente de IA, com as peças que fazem o processo ser cumprido: skills, hooks, workflows e scripts.

O projeto consome este repositório como submódulo em `.build/`. O `.build` é **só a origem**: o projeto copia o que usa e versiona a cópia. Nada é lido do submódulo durante o trabalho, porque numa worktree nova ele vem vazio.

Versão atual: veja [`VERSION`](VERSION). O que mudou e por quê: [`HISTORY.md`](HISTORY.md).

## O que tem aqui

| Caminho | O que é |
|---------|---------|
| `fluxo.md` | O processo, sem stack: princípios, fases 0 a 3, Fase 4 (fluxo contínuo), portões |
| `perfis/` | Perfis de stack para .NET: `fatias` e `camadas`, com o que os dois compartilham em `dotnet-comum/` |
| `templates/skills/` | Skills do núcleo: `novo-adr`, `validar-modelo`, `backlog`, `entrega`, `e2e`, `diagrama` |
| `templates/dominio/` | Modelos da skill de domínio e do glossário |
| `templates/workflows/` | Portão de PR (nome da branch, citação de issue), sync da `staging`, status no Project |
| `templates/hooks/` | Exigir worktree, limpar worktrees, aviso de início de sessão (Claude Code e Antigravity) |
| `templates/scripts/` | E2E por worktree, portão local, conferência de cópias, instalação e renderização do archify |
| `templates/arquitetura/` | `archify.lock`, catálogo pt-BR, diagrama inicial, procedimento de atualização |
| `templates/AGENTS.md` e `templates/CLAUDE.md` | Índice canônico multi-agente (`AGENTS.md`) e entrypoint fino (`CLAUDE.md` com `@AGENTS.md`) |
| `scripts/copiar.sh` | Cópia inicial para o projeto (`nucleo`, `fatias` ou `camadas`) |

## Adotar num projeto

```bash
git submodule add https://github.com/rubens-lopes/ai-extreme-programming-flow.git .build
.build/scripts/copiar.sh nucleo      # sem stack (Astro, Node, Go, Python etc.)
# ou, para projetos .NET:
.build/scripts/copiar.sh fatias      # ou camadas
```

O script copia o que ainda não existe e mantém o que já existe. No fim ele lista o que falta fazer à mão: preencher o `AGENTS.md`, ajustar os blocos `ADAPTE` e configurar o repositório no GitHub (e, nos perfis .NET, glossário e archify).

### Para onde vai cada arquivo

| Origem | Destino no projeto | Perfis |
|--------|--------------------|--------|
| `fluxo.md` | `docs/fluxo.md` | todos |
| `perfis/<perfil>/README.md` | `docs/perfil/README.md` | `fatias`, `camadas` |
| `perfis/dotnet-comum/README.md` | `docs/perfil/dotnet.md` | `fatias`, `camadas` |
| `perfis/dotnet-comum/{ef-core,testes,wolverine}.md` | `docs/perfil/` | `fatias`, `camadas` |
| `perfis/dotnet-comum/{Directory.Build.props,.editorconfig}` | raiz | `fatias`, `camadas` |
| `templates/skills/{backlog,entrega,novo-adr}/` | `.agents/skills/<nome>/` + symlink em `.claude/skills/<nome>` | todos |
| `templates/skills/{validar-modelo,e2e,diagrama}/` e `perfis/<perfil>/skills/` | `.agents/skills/<nome>/` + symlink em `.claude/skills/<nome>` | `fatias`, `camadas` |
| `templates/dominio/glossario/` | `.agents/skills/glossario/` + symlink em `.claude/skills/glossario` | `fatias`, `camadas` |
| `templates/dominio/contexto/` | `.agents/skills/dominio-<contexto>/` + symlink em `.claude/skills/`, à mão | `fatias`, `camadas` |
| `templates/hooks/*.sh` | `.claude/hooks/` | todos |
| `templates/hooks/settings.exemplo.json` | `.claude/settings.json` (Claude Code; se já existir, junte os blocos `env` e `hooks`) | todos |
| `templates/hooks/hooks.antigravity.exemplo.json` | `.agents/hooks.json` (Antigravity; se já existir, junte os hooks) | todos |
| `templates/workflows/portao-de-pr.yml` | `.github/workflows/portao-de-pr.yml` | todos |
| `templates/workflows/{sync-staging,status-project}.yml` | `.github/workflows/` | `fatias`, `camadas` |
| `templates/scripts/{conferir-build,portao}.sh` | `Scripts/` | todos |
| `templates/scripts/{e2e,instalar-archify,renderizar-diagramas}.sh` | `Scripts/` | `fatias`, `camadas` |
| `templates/adr/ADR-MODELO.md` | `docs/adr/` | todos |
| `templates/arquitetura/*` e `templates/.env.example` | `docs/arquitetura/` e raiz | `fatias`, `camadas` |
| `templates/AGENTS.md`, `templates/CLAUDE.md`, `templates/.gitignore` | raiz | todos |

### Configuração do repositório no GitHub

- Só merge commit; "Allow auto-merge", "Always suggest updating pull request branches" e "Automatically delete head branches" ligados.
- "Allow GitHub Actions to create and approve pull requests" ligado (quando usar `Sync Staging`).
- Ruleset "Branch permanente" (em `main`) ou "Branches permanentes" (em `main` e `staging`): sem exclusão, sem push direto, branch atualizada com a base e todos os jobs do CI exigidos pelo nome, incluindo `Nome da Branch` e `Citação de Issue`.
- Segredo `PROJECT_TOKEN` (quando usar `Status no Project`): PAT classic com o escopo `project` (e `repo` em repositório privado).

## Cópias e versão

Todo arquivo copiado começa com um cabeçalho:

```
.build v3.0.0 · templates/scripts/e2e.sh
```

A versão é a do `.build` em que aquele arquivo mudou pela última vez. No projeto, `Scripts/conferir-build.sh` compara o cabeçalho de cada cópia com o da origem no commit fixado do submódulo e lista as que ficaram para trás, com o comando de `git diff` de cada uma. O hook de início de sessão roda essa conferência.

Não levam cabeçalho os arquivos que viram conteúdo do projeto assim que são copiados: `templates/AGENTS.md`, `templates/CLAUDE.md`, `.env.example`, `.gitignore`, `templates/dominio/`, `templates/hooks/settings.exemplo.json`, `templates/hooks/hooks.antigravity.exemplo.json` e `templates/arquitetura/sistema.architecture.json`.

### Atualizar o `.build` num projeto

```bash
git -C .build fetch --tags && git -C .build checkout v<versão>
git add .build
Scripts/conferir-build.sh
```

Para cada arquivo listado, traga a mudança preservando as adaptações do projeto e atualize o cabeçalho da cópia. Tudo num PR só.

## Mudar o `.build`

- Mudança vai por este repositório, nunca pelo projeto consumidor.
- Ao alterar um arquivo com cabeçalho, suba a versão em `VERSION` e troque a versão no cabeçalho **daquele arquivo**. Os outros arquivos ficam como estão. O job `Versão no Cabeçalho` recusa o PR que esquecer.
- Registre a mudança no `HISTORY.md` e, depois do merge, crie a tag `v<versão>`.
- Regra nova que os projetos descumpriram entra como hook ou job, com a linha correspondente em "Quem garante cada regra" do `fluxo.md`.

## Archify

Os diagramas dos projetos são feitos com o [archify](https://github.com/tt-a1i/archify), numa versão fixa: `templates/arquitetura/archify.lock` guarda tag, commit e sha256 do zip. A fonte do lock é este repositório. O workflow `Versão do archify` roda toda semana e mantém uma única issue aberta quando sai release nova. Atualizar é decisão manual, pelo procedimento de `templates/arquitetura/ATUALIZAR.md`.

## Licença

MIT — veja [`LICENSE`](LICENSE).
