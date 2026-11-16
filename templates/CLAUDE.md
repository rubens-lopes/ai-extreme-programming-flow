# {Nome do projeto}

{Uma frase: o que o projeto faz e para quem.}

## Idioma

- **Código, documentação, commits, issues e PRs em {pt-BR}.** Termos técnicos e de framework continuam em inglês.
- **Glossário obrigatório**: a skill `glossario` define o nome de cada conceito no código, no banco, no contrato JSON e na interface. Consulte antes de nomear qualquer coisa; termo novo entra no glossário no mesmo PR.

## Processo

Siga `docs/fluxo.md`. O projeto está na **Fase {n}** e usa o perfil **`{fatias|camadas}`** (`docs/perfil/`, decisão no ADR-001).

- A documentação muda no mesmo PR que o código: este arquivo, os da tabela **Onde está o resto**, skills, ADRs e diagramas.
- **Portão local**: antes de abrir ou atualizar um PR, rode `Scripts/portao.sh`. Ele roda só o que o diff pede. Sessão que não mexeu em código não roda nada.
- **Edição só em worktree**: no checkout principal a edição de arquivo versionado é negada por hook.
- Regra de forma que for descumprida vira hook ou job de CI no mesmo PR que corrige o erro, com uma linha na tabela "Quem garante cada regra" de `docs/fluxo.md`.

## Onde está o resto

Leia o arquivo indicado **antes** de mexer na área correspondente.

| Assunto | Arquivo |
|---------|---------|
| Fluxo de trabalho, fases, portões | `docs/fluxo.md` |
| Estrutura de pastas, fronteiras e comandos do perfil | `docs/perfil/README.md` |
| EF Core: projeção, schema por contexto, migrations | `docs/perfil/ef-core.md` |
| Padrões de teste de backend | `docs/perfil/testes.md` |
| Agregados, invariantes e armadilhas de {Contexto} | skill `dominio-{contexto}` |
| Nomes de conceitos | skill `glossario` |
| Começar uma issue, abrir PR, release, hotfix | skill `entrega` |
| Registrar um item no backlog | skill `backlog` |
| Feature, contexto, migration, integração | skills `nova-feature`, `novo-contexto`, `nova-migration`, `nova-integracao` |
| Escrever ou depurar testes E2E | skill `e2e` |
| Diagramas e versão do archify | skill `diagrama`, `docs/arquitetura/ATUALIZAR.md` |
| Decisões de arquitetura | `docs/adr/` |
| {Lista de endpoints} | `{docs/endpoints.md}` |
| {CI, deploy, variáveis de ambiente} | `{docs/pipeline.md}` |
| {Operação: logs, métricas, incidentes} | `{docs/runbook.md}` |

Linha nova entra aqui quando um assunto ganha arquivo próprio. Detalhe que só importa numa área não fica neste arquivo.

## Commits e branches

[Conventional Commits](https://www.conventionalcommits.org/): `tipo(escopo): descrição`, com tipo e escopo em inglês e a descrição no idioma do projeto.

- **Escopos**: {`contexto-a`, `contexto-b`, `web`, `api`, `db`, `e2e`, `infra`}.
- **Nome da branch**: `tipo/<id-da-issue>-descricao`. Sem issue, abra uma antes.
- **Fluxo**: branch → PR para a `staging` com `Refs #N` → release `staging` → `main` com `Closes #N`. Os comandos estão na skill `entrega`.
- **Só merge commit.** Sem push direto na `main` nem na `staging`.

## Domínio

| Contexto | Status | Descrição |
|----------|--------|-----------|
| **{Contexto}** | {Não iniciado} | {O que resolve} |

## Arquitetura

{As convenções transversais que valem em todo o código e não cabem numa skill: formato dos contratos, convenção de URL, datas, autenticação, i18n, segredos. Uma linha por convenção.}

## Estrutura

{Árvore de pastas resumida, uma linha por pasta. A versão completa está em `docs/perfil/README.md`.}

## Ambientes

| Ambiente | Endereço | Observação |
|----------|----------|------------|
| Staging | {…} | {…} |
| Produção | {…} | {…} |

## Backlog

Os itens são issues do GitHub com milestone. {A ordem de prioridade fica no GitHub Project nº N: a ordem dos itens é a ordem de execução.}

- **Milestones**, em ordem: {…}.
- **Labels**: {categoria} + {tema} + {tamanho}.
- **Status**: `Todo` → `In Progress` → `Em staging` → `Done`, movido pela skill `entrega` e pelo workflow `Status no Project`.
