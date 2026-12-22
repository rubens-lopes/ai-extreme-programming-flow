<!-- .build v3.2.0 · fluxo.md -->
# AI Xtreme Programming Flow

Versão 3.2

Fluxo de desenvolvimento para projetos feitos em par com agentes de IA. Este documento descreve o processo e não prescreve stack: projetos em .NET escolhem um **perfil de stack** na Fase 0 (`docs/perfil/`); projetos de outras stacks (frontend, Astro, Node, Go, Python etc.) usam o perfil **`nucleo`**, que traz só o processo, os hooks, os scripts e o portão de PR. O conhecimento do domínio fica nas skills de domínio do projeto.

## Princípios

1. **Regra descumprida vira hook ou job de CI.** Texto serve para o que exige julgamento. Regra de forma (nome de branch, palavra no corpo do PR, onde editar) que foi descumprida uma vez sai do texto e vai para um hook ou job que recusa o erro. A lista do que já está mecanizado fica em [Quem garante cada regra](#quem-garante-cada-regra).
2. **O projeto versiona o que usa.** O `.build` é a origem das skills, workflows, hooks e scripts; o projeto copia, adapta e versiona a sua cópia. Nada é lido do submódulo durante o trabalho: numa worktree nova ele vem vazio.
3. **Uma issue, uma branch, uma worktree.** Toda mudança nasce de uma issue, vive numa branch `tipo/<id>-descricao` e é editada numa worktree própria. O checkout principal fica limpo para outras sessões.
4. **Documentação no mesmo PR.** `AGENTS.md` (e `CLAUDE.md`), skills, ADRs, diagramas e runbook mudam junto com o código que os torna verdade.
5. **Decisão registrada.** Escolha de arquitetura que não é óbvia ganha um ADR. O ADR aceito não é editado: uma decisão nova substitui a antiga.
6. **Portão proporcional.** A verificação local é do tamanho do diff. O CI roda tudo em todo PR e é quem decide se o PR entra.
7. **Fronteira verificada por máquina.** O que separa um contexto do outro é conferido pelo compilador ou por um teste, conforme o perfil. Convenção sozinha não conta como fronteira.
8. **Segredo fora do repositório.** Variável nova entra no `.env.example` e na documentação de deploy no mesmo PR; o valor real nunca é versionado.
9. **Um idioma e um glossário.** O projeto escolhe o idioma de código, documentação, commits e issues, e mantém um glossário com o nome de cada conceito. Termo novo entra no glossário no mesmo PR.
10. **Conventional Commits.** Tipo e escopo padronizados; os escopos seguem os contextos do domínio.

## Perfil de stack

O perfil decide o que este documento deixa em aberto:

- estrutura de pastas e de projetos;
- como as fronteiras entre contextos são verificadas;
- skills de construção: nova feature, novo contexto, nova migration, nova integração;
- comandos de build e de teste que o portão usa.

O `.build` traz o perfil **`nucleo`** (sem stack: só processo, hooks, portão de PR e skills `backlog`, `entrega`, `novo-adr`) e dois perfis para .NET, com o mesmo peso: `fatias` (um projeto de API, uma pasta por contexto) e `camadas` (um conjunto de projetos por contexto). A comparação dos perfis .NET está em `perfis/README.md`. A escolha é o primeiro ADR da Fase 0. Trocar de perfil depois é uma migração planejada, com ADR e issue próprios.

## Fases

As fases 0 a 3 levam o projeto do zero à produção. Cada uma termina num PR cujo corpo traz os critérios de saída marcados. A partir da primeira entrega em produção, o projeto vive na Fase 4.

Voltar a uma fase anterior é permitido. Se a volta muda a arquitetura, registre o motivo num ADR.

### Fase 0 — Arquitetura

**Objetivo**: a Fase 1 começa com um código que compila, tem teste e é protegido pelo CI.

**Entregas**:

- ADR do perfil de stack e um ADR por escolha de tecnologia, inclusive as que parecem óbvias. O ADR diz por que a escolha serve a este projeto e em que condição seria revista.
- Contextos do domínio identificados (só os nomes) e modelo validado com a skill `validar-modelo`.
- Glossário inicial.
- Esqueleto de pastas do perfil, compilando.
- Ambiente local em contêineres (aplicação e banco).
- CI com build, testes, varredura de dependências e detecção de segredos.
- Hooks, workflows e scripts do `.build` copiados e ligados ([Quem garante cada regra](#quem-garante-cada-regra)).
- Diagrama do sistema em `docs/arquitetura/`.
- `CLAUDE.md` como índice, `.env.example` e `README.md`.

**Critérios de saída**:

- [ ] O build passa em todos os projetos
- [ ] O ambiente local sobe aplicação e banco
- [ ] O CI roda verde, mesmo sem testes ainda
- [ ] Existe um ADR para o perfil e um por escolha de tecnologia
- [ ] O diagrama do sistema existe e passa no `Scripts/renderizar-diagramas.sh --so-validar`
- [ ] `.env.example` documenta todas as variáveis
- [ ] `CLAUDE.md`, skills, hooks e workflows estão no lugar, e `Scripts/conferir-build.sh` não acusa cópia defasada
- [ ] O ruleset das branches permanentes exige os jobs do CI

### Fase 1 — Ciclos de feature (um por contexto)

**Objetivo**: construir cada contexto num ciclo disciplinado. A fase se repete por contexto.

**Ciclo**:

1. **Modelo de domínio**: agregados, entidades, objetos de valor e regras.
2. **Skill de domínio**: `.claude/skills/dominio-<contexto>/SKILL.md` com invariantes, regras e armadilhas.
3. **TDD**: teste que falha primeiro, na ordem que o perfil indica.
4. **Implementação**: persistência, integrações e endpoints, pelas skills do perfil.
5. **Integração entre contextos**, quando o contexto conversa com outro.
6. **Diagramas**: atualize o que mudou em `docs/arquitetura/`.
7. **ADR** para o que foi decidido no caminho.

**Critérios de saída (por contexto)**:

- [ ] O domínio não depende de infraestrutura, do jeito que o perfil verifica
- [ ] Todo critério de aceite tem teste
- [ ] Todos os testes passam
- [ ] A skill de domínio está completa e confere com o código
- [ ] Os diagramas refletem o estado atual
- [ ] README e documentação de endpoints, integrações e variáveis estão atualizados

### Fase 2 — Interface

**Objetivo**: construir o frontend, um contexto por vez.

**Entregas**:

- Esqueleto do frontend (framework, rotas e estilo conforme os ADRs da Fase 0)
- Páginas e componentes por contexto
- Testes de componente
- Testes E2E e a infraestrutura deles (compose próprio, estratégia de dados de teste em ADR)
- i18n, se o projeto tiver mais de um idioma

**Critérios de saída**:

- [ ] Toda rota visível ao usuário tem ao menos um teste E2E
- [ ] Todo componente interativo tem teste de componente
- [ ] Os testes E2E passam com `Scripts/e2e.sh`
- [ ] Funciona em 375px de largura
- [ ] Acessibilidade: HTML semântico, foco gerenciado, ARIA no conteúdo dinâmico
- [ ] Nenhum erro no console do navegador durante o E2E

### Fase 3 — Endurecimento

**Objetivo**: deixar o projeto pronto para produção.

**Entregas**:

- Observabilidade: traces, métricas e health check
- Deploy contínuo com dois ambientes: `staging` e produção
- Revisão de desempenho (consultas N+1, índices, cache)
- Revisão de segurança (OWASP Top 10, rate limiting, validação de entrada)
- Runbook de operação
- Teste de carga, se um ADR decidir que precisa

**Critérios de saída**:

- [ ] O health check responde 200
- [ ] Os traces aparecem no backend de observabilidade
- [ ] O deploy acontece sozinho a partir do merge, nos dois ambientes
- [ ] Nenhuma vulnerabilidade conhecida do OWASP Top 10
- [ ] O runbook cobre deploy, rollback e resposta a incidente
- [ ] Os testes E2E passam contra o ambiente publicado

### Fase 4 — Fluxo contínuo

**Objetivo**: entregar uma issue por vez, sem que uma entrega arraste outra para a produção.

O repositório tem duas branches permanentes: `staging` (pré-produção) e `main` (produção). Todo o resto é branch de issue, que some depois do merge.

#### O caminho de uma issue

1. **Issue.** Toda mudança tem uma issue com milestone. Use a skill `backlog`: ela mostra o rascunho e só cria depois do ok.
2. **Branch e worktree.** Branch `tipo/<id-da-issue>-descricao` a partir da `origin/staging`, numa worktree. A issue vai para `In Progress` no Project.
3. **Desenvolvimento.** TDD pelas skills do perfil. Documentação no mesmo PR.
4. **Portão local**, proporcional ao diff: `Scripts/portao.sh`.
5. **PR para a `staging`.** O corpo cita cada issue numa linha `Refs #N`. Com o CI verde, merge commit. A `staging` é publicada e a issue vai para `Em staging`.
6. **Release.** PR `staging` → `main`, com uma linha `Closes #N` por issue entregue. O merge publica em produção e fecha as issues, que vão para `Done`.
7. **Sync.** O workflow `Sync Staging` abre o PR `chore/sync-main` → `staging` e liga o auto-merge. Na release ele entra sozinho.

O passo a passo com os comandos está na skill `entrega`.

#### Como citar a issue

- PR para a `staging`: `Refs #N`. Nunca `Closes`, `Fixes`, `Resolves` nem variações. O GitHub só fecha issue por palavra-chave quando o PR entra na branch padrão; na `staging` a palavra não fecha nada e engana quem lê.
- PR para a `main`: `Closes #N`, uma linha por issue.

#### PR direto para a `main`

Branch a partir da `origin/main`, PR para a `main`, sem passar pela `staging`. Só em dois casos:

- **Hotfix**: correção urgente que não pode levar junto o que está na `staging`.
- **Entrega avulsa**: a entrega foi aprovada para produção, mas a `staging` tem commits de outras entregas. Antes de abrir a release, rode `git log --no-merges origin/main..origin/staging`. Se aparecer commit que não é desta entrega, ela sai avulsa: branch nova a partir da `origin/main`, com os commits trazidos por `git cherry-pick`. Trabalho de outra entrega só vai para a produção com ok explícito.

Depois de um PR direto, o PR de sync aparece como desatualizado e pede um clique em "Update branch".

#### Configuração do repositório

- Só merge commit. Squash e rebase recriam os commits e deixam a base desatualizada.
- "Allow auto-merge", "Always suggest updating pull request branches" e "Automatically delete head branches" ligados.
- O Actions pode criar PRs ("Allow GitHub Actions to create and approve pull requests").
- Ruleset "Branches permanentes" em `main` e `staging`: sem exclusão, sem push direto, branch do PR atualizada com a base e todos os jobs do CI exigidos pelo nome, sem bypass. Job pulado conta como aprovado, por isso a exigência é por nome e job novo precisa entrar no ruleset.

Projeto sem ambiente de `staging` usa o mesmo caminho com uma branch só: o PR vai para a `main` com `Closes #N`, e o workflow de sync e o job de citação ficam de fora.

#### Quem garante cada regra

| Regra | Mecanismo | Origem no `.build` |
|-------|-----------|--------------------|
| Arquivo versionado só é editado numa worktree | Hook `PreToolUse` (Claude Code e Antigravity) que nega a edição no checkout principal | `templates/hooks/exigir-worktree.sh` |
| Worktree que já foi mesclada não fica para trás (`.claude/worktrees/` e `.worktrees/`), e o checkout principal acompanha a `origin/<base>` | Hook `SessionEnd` | `templates/hooks/limpar-worktrees.sh` |
| A sessão começa sabendo onde editar, se o archify bate com o lock e se há cópia defasada | Hook `SessionStart` (Claude Code e Antigravity) | `templates/hooks/aviso-inicio-sessao.sh` |
| Branch no padrão `tipo/<id>-descricao` | Job `Nome da Branch` | `templates/workflows/portao-de-pr.yml` |
| `Refs #N` na `staging`, sem palavra de fechamento | Job `Citação de Issue` | `templates/workflows/portao-de-pr.yml` |
| Nada entra em `main` ou `staging` sem PR e CI verde | Ruleset "Branches permanentes" | configuração do repositório |
| A `staging` recebe o que entrou na `main` | Workflow `Sync Staging` | `templates/workflows/sync-staging.yml` |
| O Status da issue acompanha o PR | Workflow `Status no Project` | `templates/workflows/status-project.yml` |
| Duas sessões não derrubam o E2E uma da outra | Projeto do compose por worktree | `templates/scripts/e2e.sh` |
| A verificação local é do tamanho do diff | Script de portão | `templates/scripts/portao.sh` |
| Cópia do `.build` não fica defasada sem aviso | Script de conferência | `templates/scripts/conferir-build.sh` |

Quando uma regra nova for descumprida, acrescente o mecanismo e a linha nesta tabela no mesmo PR.

## Portões

### Portão local

Roda antes de abrir ou atualizar o PR. Sessão que não mexeu em código não roda nada.

São três verificações: **backend** (build, testes de unidade e de integração), **frontend** (testes de componente) e **E2E**.

| O que o diff toca | O que rodar |
|-------------------|-------------|
| Só documentação, skills, ADRs, workflows ou diagramas | Nada. Diagrama alterado passa pelo `Scripts/renderizar-diagramas.sh --so-validar` |
| Código de um contexto, sem mudar rota nem tela | Backend |
| Frontend | Frontend e E2E |
| Rotas, inicialização da API, migration ou contêineres | Backend e E2E |
| Testes E2E | E2E |
| Qualquer outro arquivo | As três |

`Scripts/portao.sh` lê o diff contra a base, aplica essa tabela e roda os comandos. As regras de caminho e os comandos ficam no topo do script, ajustados ao perfil. `--mostrar` só diz o que rodaria.

O E2E roda sempre por `Scripts/e2e.sh`, que usa um projeto do compose com o nome da worktree.

### Portão de PR

O CI roda tudo em todo PR para `main` e `staging`: build, testes de unidade, de integração, de frontend e E2E, varredura de dependências, detecção de segredos, `Nome da Branch` e `Citação de Issue`. O ruleset exige todos pelo nome. O PR que fecha uma das fases 0 a 3 traz no corpo os critérios de saída marcados.

### Passar por cima de um portão

Se um portão falha e a decisão é seguir assim mesmo, o motivo fica escrito na mensagem de commit ou num ADR. Portão nunca é pulado em silêncio.

## Commits e branches

Formato: `tipo(escopo): descrição`.

| Tipo | Quando |
|------|--------|
| `feat` | Funcionalidade visível ao usuário |
| `fix` | Correção de defeito |
| `refactor` | Mudança de código que não corrige defeito nem acrescenta funcionalidade |
| `test` | Testes |
| `docs` | Só documentação |
| `ci` | Pipeline de CI e deploy |
| `chore` | Dependências, configuração, ferramentas |
| `style` | Formatação |
| `perf` | Desempenho |

- **Escopo**: o contexto do domínio (`feat(pedidos): ...`) ou uma área transversal (`web`, `api`, `db`, `e2e`, `infra`). A lista de escopos do projeto fica no `CLAUDE.md`. Mudança no projeto inteiro dispensa escopo.
- **Quebra de compatibilidade**: `!` antes dos dois-pontos (`feat(identidade)!: ...`).
- **Nome da branch**: `tipo/<id-da-issue>-descricao`, com o tipo do commit principal (`feat/100-canal-feedback`, `fix/42-login`). Sem issue, abra uma antes.

## ADRs

- **Onde**: `docs/adr/ADR-NNN-slug.md`, a partir de `docs/adr/ADR-MODELO.md`.
- **Fase 0**: um ADR para o perfil e um por escolha de tecnologia.
- **Depois**: um ADR para cada decisão que não é óbvia.
- **Imutável depois de aceito**: decisão nova é ADR novo, e o antigo passa a `Substituído por ADR-NNN`.
- A skill `novo-adr` numera e cria o arquivo.

## Skills

Cada skill é uma pasta em `.agents/skills/<nome>/` com um `SKILL.md` (formato canônico multi-agente), exposta ao Claude Code via symlink relativo em `.claude/skills/<nome> -> ../../.agents/skills/<nome>`. A `description` diz o que a skill faz e quando usar, porque é por ela que o agente decide carregar.

| Grupo | Skills | Origem |
|-------|--------|--------|
| Núcleo (todos os perfis) | `novo-adr`, `backlog`, `entrega` | `templates/skills/` |
| Núcleo (perfis com arquitetura/E2E) | `validar-modelo`, `e2e`, `diagrama` | `templates/skills/` |
| Perfil (.NET) | `nova-feature`, `novo-contexto`, `nova-migration`, `nova-integracao` | `perfis/<perfil>/skills/` |
| Domínio | `glossario` e uma `dominio-<contexto>` por contexto | escritas no projeto, a partir de `templates/dominio/` |

Skill copiada é adaptada: se ela cita uma pasta ou um comando que o projeto não tem, corrija a skill no mesmo PR. Skill que descreve um projeto que não existe é pior do que não ter skill.

O `AGENTS.md` (importado pelo `CLAUDE.md` via `@AGENTS.md`) é um índice curto: identidade do projeto, convenções transversais e a tabela **Onde está o resto**, que diz qual arquivo ler antes de mexer em cada área.

## Diagramas

Os diagramas são feitos com o [archify](https://github.com/tt-a1i/archify): a fonte é um JSON versionado em `docs/arquitetura/`, e o HTML é gerado a partir dele. HTML gerado não é versionado.

- **Obrigatório**: o diagrama do sistema (`sistema.architecture.json`), com pessoas, contêineres e sistemas externos.
- **Conforme a necessidade**: modelo de dados (`erd`), ciclo de vida de um agregado (`lifecycle`), fluxo entre serviços (`sequence`).
- **Quando atualizar**: no PR que acrescenta ou remove um contêiner, uma integração externa, uma tabela ou um estado. A skill `diagrama` tem o passo a passo.
- **Versão fixa**: `docs/arquitetura/archify.lock` guarda tag, commit e sha256. `Scripts/instalar-archify.sh` instala exatamente essa versão. A atualização nunca é automática; o procedimento está em `docs/arquitetura/ATUALIZAR.md`.

## O `.build` como origem

O `.build` entra no projeto como submódulo, fixado num commit. Ele é só a origem: tudo o que o projeto usa é copiado para dentro do repositório e versionado ali.

- **Cópia inicial**: `.build/scripts/copiar.sh <perfil>` leva cada arquivo para o destino da tabela no `README.md` do `.build`.
- **Cabeçalho**: todo arquivo copiado começa com `.build v<versão> · <caminho de origem>`. A versão é a do `.build` em que aquele arquivo mudou pela última vez. Não apague essa linha ao adaptar o arquivo.
- **Cópia defasada**: `Scripts/conferir-build.sh` compara o cabeçalho de cada cópia com o da origem no commit fixado do submódulo e lista o que ficou para trás. O hook de início de sessão roda essa conferência.
- **Atualização**: avance o submódulo, rode `Scripts/conferir-build.sh`, traga as mudanças de cada arquivo listado preservando as adaptações do projeto e atualize o cabeçalho. Tudo num PR só.
- **Somente leitura**: mudança no `.build` vai pelo repositório dele, nunca pelo projeto consumidor.
- **Skill de domínio não vai para o `.build`**: é do projeto.

## Histórico

Veja [HISTORY.md](HISTORY.md).
