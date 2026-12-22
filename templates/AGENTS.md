# {Nome do projeto}

{Uma frase: o que o projeto faz e para quem.}

Este arquivo é a fonte de verdade para todos os agentes de IA (Antigravity, Claude Code, Codex). `CLAUDE.md` importa este arquivo via `@AGENTS.md`.

## Idioma

- **Código, documentação, commits, issues e PRs em {pt-BR}.** Termos técnicos e de framework continuam em inglês.
- **Glossário obrigatório** (quando usado): a skill `glossario` define o nome de cada conceito no código, no banco, no contrato JSON e na interface. Consulte antes de nomear qualquer coisa; termo novo entra no glossário no mesmo PR.

## Processo

Siga `docs/fluxo.md`. O projeto está na **Fase {n}** e usa o perfil **`{nucleo|fatias|camadas}`** (decisão no ADR-001).

- A documentação muda no mesmo PR que o código: este arquivo, os da tabela **Onde está o resto**, skills, ADRs e diagramas.
- **Portão local**: antes de abrir ou atualizar um PR, rode `Scripts/portao.sh`. Ele roda só o que o diff pede. Sessão que não mexeu em código não roda nada.
- **Edição só em worktree**: no checkout principal a edição de arquivo versionado é negada por hook (`.claude/settings.json` e `.agents/hooks.json`).
- Regra de forma que for descumprida vira hook ou job de CI no mesmo PR que corrige o erro, com uma linha na tabela "Quem garante cada regra" de `docs/fluxo.md`.

## Onde está o resto

Leia o arquivo indicado **antes** de mexer na área correspondente.

| Assunto | Arquivo |
|---------|---------|
| Fluxo de trabalho, fases, portões | `docs/fluxo.md` |
| Estrutura de pastas, fronteiras e comandos do perfil (se aplicável) | `docs/perfil/README.md` |
| Começar uma issue, abrir PR, release, hotfix | skill `entrega` |
| Registrar um item no backlog | skill `backlog` |
| Criar um ADR | skill `novo-adr` |
| Decisões de arquitetura | `docs/adr/` |
| {CI, deploy, variáveis de ambiente} | `{docs/pipeline.md}` |

Linha nova entra aqui quando um assunto ganha arquivo próprio. Detalhe que só importa numa área não fica neste arquivo.

## Commits e branches

[Conventional Commits](https://www.conventionalcommits.org/): `tipo(escopo): descrição`, com tipo e escopo em inglês e a descrição no idioma do projeto.

- **Escopos**: {`web`, `api`, `db`, `e2e`, `infra`}.
- **Nome da branch**: `tipo/<id-da-issue>-descricao`. Sem issue, abra uma antes.
- **Fluxo**: branch → PR para a `staging` com `Refs #N` → release `staging` → `main` com `Closes #N` (ou, sem `staging`, PR direto para a `main` com `Closes #N`). Os comandos estão na skill `entrega`.
- **Só merge commit.** Sem push direto na `main` (nem na `staging`).

## Arquitetura

{As convenções transversais que valem em todo o código e não cabem numa skill: formato dos contratos, convenção de URL, datas, autenticação, i18n, segredos. Uma linha por convenção.}

## Ambientes

| Ambiente | Endereço | Observação |
|----------|----------|------------|
| Staging | {…} | {…} |
| Produção | {…} | {…} |

## Backlog

Os itens são issues do GitHub com milestone. {A ordem de prioridade fica no GitHub Project nº N: a ordem dos itens é a ordem de execução.}

- **Milestones**, em ordem: {…}.
- **Labels**: {categoria} + {tema} + {tamanho}.
