# Histórico

O que mudou em cada versão e por quê.

## v3.2.0

- **Perfil `nucleo` sem stack (#16).** `scripts/copiar.sh` passa a aceitar `nucleo` além de `fatias` e `camadas`, instalando apenas o processo (`docs/fluxo.md`), skills de processo (`backlog`, `entrega`, `novo-adr`), hooks de worktree, `portao-de-pr.yml`, `conferir-build.sh`, `portao.sh`, `ADR-MODELO.md` e arquivos da raiz — sem arquivos de .NET, Archify, E2E ou `staging`. A skill `entrega` ganha a seção de PR direto para a `main` em projetos sem `staging`.
- **Suporte multi-agente (#16).** `templates/AGENTS.md` passa a ser o índice canônico (com `templates/CLAUDE.md` importando `@AGENTS.md`). `scripts/copiar.sh` instala as skills em `.agents/skills/` e cria symlinks relativos em `.claude/skills/`. Os hooks `exigir-worktree.sh` e `aviso-inicio-sessao.sh` detectam e respondem tanto ao protocolo do Claude Code quanto ao do Antigravity (`.agents/hooks.json`, com modelo em `templates/hooks/hooks.antigravity.exemplo.json`). `limpar-worktrees.sh` passa a reconhecer worktrees em `.worktrees/` além de `.claude/worktrees/`.
- **Falha barulhenta e diagnóstico de `REDACTED` no `Status no Project` (#15).** `templates/workflows/status-project.yml` passa a usar `shell: bash` com `set -euo pipefail`, trata erros GraphQL sem engolir, tenta localizar o item primeiro por `addProjectV2ItemById` com `node_id` da issue, registra contagens de itens por tipo sem vazar títulos, e falha explicitamente quando `QTD == 0` indicando o escopo `repo` necessário em repositórios privados.
- **Publicação open-source (MIT) (#16).** Adicionada `LICENSE` (MIT) e atualizada a URL do submódulo no `README.md` para HTTPS pública.

## v3.1.0

- **O hook de saída põe o checkout principal na `origin/staging`.** Como toda edição acontece em worktree, ninguém atualizava o checkout principal. No FofuKilos ele ficou num commit anterior aos hooks versionados; como `.claude/hooks/` estava no `.git/info/exclude`, um `git switch` posterior sobrescreveu os hooks locais sem aviso, e o `SessionEnd` passou a falhar com "No such file or directory". Agora o `limpar-worktrees.sh` faz `git fetch` (até 8 segundos, sem pedir senha) e põe o checkout principal na ponta da `origin/staging`, em HEAD destacado, seguido de `git submodule update .build`. Ele só faz isso quando o checkout já está em HEAD destacado, não tem alteração pendente, nenhum arquivo que o commit de destino passa a versionar existe no disco e nenhuma outra sessão do Claude está aberta nele. A sessão aberta é lida de `~/.claude/sessions/<pid>.json`; sem essa pasta, o hook não atualiza. Cada recusa vai para `.git/limpeza-worktrees.log`.
- **A limpeza de worktrees compara com a origem.** O hook procurava as branches `staging` e `main` locais, que não existem no fluxo com HEAD destacado, e saía sem remover nada. Agora ele compara com a `origin/staging` (ou a `origin/main`, quando não há `staging`), depois do fetch.

## v3.0.3

- **O hook de início de sessão inicializa o `.build` na worktree.** O `git worktree add` não inicializa submódulos, então o clone da worktree começava vazio e o `conferir-build.sh` dependia do clone do checkout principal, que fica defasado quando ninguém roda `git submodule update` lá. Quando a sessão está numa worktree e o clone dela não tem o commit fixado, o `aviso-inicio-sessao.sh` roda `git submodule update --init .build` (até 30 segundos). Sem rede, ele avisa e segue com o clone do checkout principal.

## v3.0.2

- **`conferir-build.sh` funciona dentro de worktree.** O git guarda o clone do submódulo de cada worktree em `.git/worktrees/<nome>/modules/`, mas o script só procurava no do checkout principal. Numa worktree, ele caía no aviso de commit indisponível e saía com 0; como as sessões trabalham em worktree, o hook de início de sessão nunca acusava cópia defasada. Agora o script procura primeiro o clone da worktree atual e depois o do checkout principal.

## v3.0.1

- **`Sync Staging` apaga os runs fantasmas do PR de sync.** O PR aberto pelo `GITHUB_TOKEN` não roda workflow, mas o GitHub cria os runs de `pull_request` mesmo assim: ficam parados, sem nenhum job, e viram `failure` quando o auto-merge entra. No FofuKilos foram 20 runs vermelhos em três dias, todos alarme falso, porque os checks do PR são os do push na `main`, no mesmo commit. O workflow passa a apagar, depois da espera pelo merge, os runs da branch de sync disparados pelo bot que não têm job, e para isso ganha `actions: write`. Run que rodou de verdade, como o que vem depois do "Update branch", fica.

## v2 → v3

| v2 | v3 | Por quê |
|----|----|---------|
| Processo e stack no mesmo documento | `fluxo.md` sem stack e perfis em `perfis/` | O primeiro projeto real não seguia a stack prescrita e continuava precisando do processo |
| Uma stack: DDD com vários projetos | Dois perfis com o mesmo peso, `fatias` e `camadas`, escolhidos por ADR | Fatias verticais num projeto só serviram bem a um produto em produção |
| Termina na Fase 3 | Fase 4, o fluxo contínuo | Todo o trabalho depois do lançamento acontecia fora do que o documento descrevia |
| Regras em texto | Regra descumprida vira hook ou job de CI | As regras em texto foram descumpridas; as mecanizadas, não |
| Skill `phase-gate` | Portão de PR, com jobs exigidos pelo ruleset | Um checklist que o agente roda por conta própria não barra nada |
| E2E antes de encerrar qualquer sessão | Portão local proporcional ao diff | Rodar a suíte inteira depois de mexer num `.md` custa tempo e não acha nada |
| Skills em `.claude/skills/process/*.md` | `.claude/skills/<nome>/SKILL.md` | O Claude Code só descobre a skill nesse formato |
| O projeto lê o `.build` | O `.build` é só origem; o projeto copia e versiona | O submódulo vem vazio numa worktree nova |
| Cópia sem rastro | Cabeçalho de versão em cada arquivo e `conferir-build.sh` | As seis skills de processo do projeto eram cópias intocadas que descreviam pastas inexistentes |
| C4 em Mermaid | archify com versão fixa, fonte em JSON | Os diagramas C4 ficaram defasados e ninguém notou; o JSON valida por comando e renderiza sem agente |
| Wolverine desde a Fase 0 | Opcional, com critérios de adoção (#1) | Num projeto de CRUD ele entrou como dependência e nunca foi usado |
| `Api` referencia só `Domain` | `Api` referencia `Domain` e `Infrastructure` (#2) | Todo handler precisa do DbContext; a regra antiga era violada no primeiro endpoint |
| TUnit sem exemplo | Padrões de integração em xUnit e em TUnit (#3) | O agente escrevia no padrão do xUnit num projeto de TUnit, e não compilava |
| — | Armadilha de projeção no EF Core (#4) e um schema por contexto (#5) | Cada projeto redescobria as duas coisas |
| — | Skill `validar-modelo` (#6) | Distinções falsas no modelo só apareciam depois de várias iterações |
| `.env` como única opção | `.env` ou `user-secrets`, por ADR | As duas funcionam; a regra que importa é segredo fora do repositório e lista única de variáveis |
| Documentação em inglês | pt-BR, com modelo de glossário | Os projetos que usam o fluxo são escritos em pt-BR |

### Lições do v2 (FofuKilos)

Uma semana de entrega contínua, com 55 PRs para a `staging` e 28 para a `main`:

- Dezoito dos 55 PRs para a `staging` usaram palavra de fechamento, apesar de a regra estar escrita. As regras conferidas por job ou por hook, como o nome da branch e a edição só em worktree, se sustentaram. Daí o princípio de mecanizar a regra descumprida.
- As seis skills de processo do projeto eram idênticas aos modelos e falavam de Wolverine e de pastas que o projeto não tinha. Skill que descreve outro projeto atrapalha mais do que ajuda.
- As skills ficavam em `process/*.md`, formato que o Claude Code não descobre. Só eram lidas quando o `CLAUDE.md` mandava.
- Numa worktree nova o submódulo vem vazio, e o serviço de deploy não enxerga um submódulo privado. Tudo o que o trabalho precisa tem de estar versionado no projeto.
- Duas sessões rodando o E2E com o mesmo nome de projeto do compose derrubavam uma à outra. O nome passou a levar a pasta da worktree.
- O PR de sync é aberto pelo `GITHUB_TOKEN` e não dispara workflow. Um job obrigatório que só roda em `pull_request` o deixaria bloqueado; por isso os jobs de forma do PR também têm gatilho no push da `main`, onde são pulados.
- O diagrama de contêineres mostrava o nginx, já trocado pelo Caddy, e não mostrava o Mercado Pago, o Grafana nem a landing. Diagrama que ninguém abre não é atualizado; por isso a fonte é um JSON validado por comando e, no projeto, vira uma seção viva do app.

### Issues cobertas

#1 Wolverine opcional · #2 fronteira entre `Api` e `Infrastructure` · #3 padrões de teste em TUnit · #4 projeção no EF Core · #5 schema por contexto · #6 validar distinções falsas no modelo · #7 peso do C4 · #8 v3

## v1 → v2

| v1 | v2 | Por quê |
|----|----|---------|
| 7 fases lineares | 4 fases com portões | CI e observabilidade deixaram de ser fases tardias |
| `CLAUDE.md` monolítico | Índice curto e skills | Escala melhor e o agente lê só o que precisa |
| Sem ADRs | ADRs desde a Fase 0 | Decisão registrada, não folclore |
| C4 tardio | C4 na Fase 0 | Arquitetura visível antes do código |
| xUnit | TUnit | Paralelo por padrão |
| `dotnet user-secrets` | Arquivos `.env` | Uma fonte só para configuração por ambiente |
| Sem convenção de commit | Conventional Commits | Histórico legível |
| Fatias verticais num projeto | DDD/CQRS com projetos por contexto | Fronteiras garantidas pelo compilador |
| Chamada direta ao handler | Wolverine | Despacho de comandos, eventos de domínio |
| Sem submódulo | Submódulo `.build/` | Processo compartilhado entre produtos |
| Sem skills de processo | `.claude/skills/process/` | Fluxos repetíveis escritos |

### Lições do v1 (Vigilantes do Peso)

- O `CLAUDE.md` passou de 300 linhas e ficou difícil de manter e de ler por partes.
- Os diagramas C4 entraram na Fase 5, quando deviam existir antes do código.
- O CI era a Fase 6: semanas de código sem verificação automática.
- O `dotnet user-secrets` não acompanhava a troca de máquina nem entrava fácil no Docker.
- Sem convenção de commit, o histórico era difícil de ler.
- As fatias verticais funcionaram, mas sem fronteira garantida entre contextos.
- O conhecimento de processo vivia na memória do agente, não em skills reaproveitáveis.
