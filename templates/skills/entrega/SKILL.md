---
name: entrega
description: Passo a passo da Fase 4 — começar uma issue (branch, worktree, status), abrir o PR para a staging com Refs ou direto para a main com Closes, fazer a release para a main, hotfix, entrega avulsa e sync. Use ao começar a trabalhar numa issue, ao abrir qualquer PR e quando o usuário disser para entregar em staging ou em produção.
---
<!-- .build v3.2.0 · templates/skills/entrega/SKILL.md -->

# Entrega

O fluxo e os motivos estão em `docs/fluxo.md`, Fase 4. Aqui ficam os comandos.

## Dados do projeto

<!-- ADAPTE: preencha uma vez. Se o projeto não usa GitHub Project, remova as linhas de Project. -->

| | |
|---|---|
| Repositório | `<dono>/<repo>` |
| Branch base | `staging` (ou `main` em projeto sem `staging`) |
| Project | nº `<n>`, id `<PVT_…>` |
| Campo Status | id `<PVTSSF_…>` |
| Opção `In Progress` | id `<…>` |

## Começar uma issue

1. A issue existe e tem milestone. Se não existe, skill `backlog`.
2. Entre numa worktree com a branch `tipo/<id>-descricao`, a partir da `origin/<base>` (`origin/staging` ou `origin/main`). No checkout principal a edição é negada pelo hook.
3. Se o projeto usa GitHub Project, mude a issue para `In Progress`:
   ```bash
   ITEM=$(gh api graphql -f query='{ repository(owner:"<dono>",name:"<repo>"){ issue(number:<id>){ projectItems(first:5){ nodes{ id } } } } }' \
     --jq '.data.repository.issue.projectItems.nodes[0].id')
   gh project item-edit --project-id <PVT_…> --id "$ITEM" \
     --field-id <PVTSSF_…> --single-select-option-id <opção In Progress>
   ```
   O workflow `Status no Project` faz o mesmo quando o PR é aberto (em repositório privado, o segredo `PROJECT_TOKEN` precisa dos escopos `project` e `repo`; sem `repo`, atualize o status à mão).

## PR para a `main` (projeto sem `staging`)

Use este bloco quando o projeto tem uma única branch permanente (`main`).

1. `Scripts/portao.sh` passou.
2. A branch contém a ponta da `origin/main`: `git fetch origin && git merge origin/main`.
3. Abra o PR:
   ```bash
   gh pr create --base main --title "<tipo(escopo): descrição>" --body "$(cat <<'CORPO'
   <o que muda e por quê, em poucas linhas>

   Closes #<id>
   CORPO
   )"
   ```
   Uma linha `Closes #N` por issue.
4. Espere todos os jobs verdes. Job vermelho se corrige na branch; não se pula.
5. Merge com merge commit: `gh pr merge --merge`. A branch some sozinha.
6. Confira o deploy de produção e avise o usuário.

## PR para a `staging`

1. `Scripts/portao.sh` passou.
2. A branch contém a ponta da `origin/staging`: `git fetch origin && git merge origin/staging`.
3. Abra o PR:
   ```bash
   gh pr create --base staging --title "<tipo(escopo): descrição>" --body "$(cat <<'CORPO'
   <o que muda e por quê, em poucas linhas>

   Refs #<id>
   CORPO
   )"
   ```
   Uma linha `Refs #N` por issue. `Closes`, `Fixes` e `Resolves` são recusados pelo job `Citação de Issue`.
4. Espere todos os jobs verdes. Job vermelho se corrige na branch; não se pula.
5. Merge com merge commit: `gh pr merge --merge`. A branch some sozinha.
6. Confira o deploy da `staging` e avise o usuário do que testar.

## Release: `staging` → `main`

Só com o pedido explícito do usuário para entregar em produção.

1. Veja o que vai junto:
   ```bash
   git fetch origin
   git log --no-merges --oneline origin/main..origin/staging
   ```
   Se houver commit de outra entrega que o usuário não aprovou, pare: é caso de **entrega avulsa**.
2. Junte as issues: os `Refs #N` dos PRs mesclados na `staging` desde a última release (`git log --merges origin/main..origin/staging`).
3. Abra o PR, com uma linha `Closes #N` por issue:
   ```bash
   gh pr create --base main --head staging --title "release: <resumo>" --body "$(cat <<'CORPO'
   <o que entra em produção>

   Closes #<id>
   Closes #<id>
   CORPO
   )"
   ```
4. Jobs verdes, merge commit.
5. O workflow `Sync Staging` abre `chore/sync-main` → `staging` e mescla sozinho. Confira que entrou.

## PR direto para a `main` (projeto com `staging`)

Hotfix ou entrega avulsa. Branch a partir da `origin/main`.

```bash
git fetch origin
# numa worktree, com base em origin/main:
git cherry-pick <commits da entrega>      # só na entrega avulsa, se já estavam na staging
gh pr create --base main --title "<tipo(escopo): descrição>" --body "$(cat <<'CORPO'
<o que muda>

Closes #<id>
CORPO
)"
```

Depois do merge, o PR de sync aparece como desatualizado: clique em "Update branch" (ou `gh pr update-branch chore/sync-main`) e ele entra sozinho.

## Não faça

- Push direto na `main` ou na `staging`. O ruleset recusa.
- Squash ou rebase no merge.
- Levar para a produção o trabalho de outra entrega sem o ok explícito do usuário.
- Mesclar com job vermelho ou pendente.
