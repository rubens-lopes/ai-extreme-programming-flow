<!-- .build v3.0.0 · perfis/camadas/README.md -->
# Perfil `camadas`

Cada contexto do domínio tem três projetos: `Domain`, `Infrastructure` e `Api`. O compilador recusa a dependência que não está nas referências de projeto.

A parte comum aos dois perfis está em `docs/perfil/dotnet.md`, `ef-core.md`, `testes.md` e `wolverine.md`.

## Estrutura

```
raiz/
  .build/                              ← submódulo: só origem
  .claude/
    skills/<nome>/SKILL.md             ← núcleo, perfil e domínio
    hooks/
    settings.json
  .github/workflows/
  docs/
    adr/
    arquitetura/                       ← JSON dos diagramas, archify.lock
    perfil/                            ← este arquivo e os de dotnet-comum
    fluxo.md
  Src/
    Shared/                            ← Shared.csproj: objetos de valor, tipos base
      Contratos/                       ← interfaces que um contexto oferece aos outros
    {Contexto}/
      Domain/                          ← {Contexto}.Domain.csproj
        {Agregado}.cs
        I{Porta}.cs
      Infrastructure/                  ← {Contexto}.Infrastructure.csproj
        Persistence/
          {Contexto}DbContext.cs
          Configurations/
          Migrations/
        ExternalServices/
        Registration.cs                ← Add{Contexto}Infrastructure()
      Api/                             ← {Contexto}.Api.csproj
        Commands/
          {CasoDeUso}.cs               ← requisição, handler e resposta
        Queries/
          {CasoDeUso}.cs
        Registration.cs                ← Add{Contexto}Context() e as rotas
    Host/                              ← Host.csproj: raiz de composição, Program.cs
  Web/                                 ← frontend
  Tests/
    {Contexto}.Domain.Tests/           ← unidade, sem infraestrutura
    {Contexto}.Integration.Tests/      ← PostgreSQL real
    Host.Tests/                        ← integração entre contextos
    E2e/
  Scripts/
  docker-compose.yml
  docker-compose.e2e.yml
  Directory.Build.props
  {Projeto}.slnx
  CLAUDE.md
```

## Referências entre projetos

```
{Contexto}.Domain          → Shared
{Contexto}.Infrastructure  → {Contexto}.Domain
{Contexto}.Api             → {Contexto}.Domain + {Contexto}.Infrastructure
Host                       → todos os Api e todos os Infrastructure
```

**`Api` referencia `Infrastructure` do próprio contexto.** O handler usa o DbContext do contexto direto, sem repositório no meio. Esconder o EF Core atrás de uma interface por agregado acrescenta um arquivo por consulta e não protege regra nenhuma: a regra está no `Domain`, que continua sem enxergar infraestrutura.

O que o compilador garante com essas referências:

- `Domain` não conhece EF Core, HTTP nem serviço externo.
- Nenhum projeto de um contexto referencia projeto de outro contexto. `Shared` é a única dependência comum.

## Regras

- **A regra de negócio fica no `Domain`**: agregados, entidades, objetos de valor. O handler carrega, chama a regra e salva.
- **Porta só para o que sai do processo ou tem mais de uma implementação**: serviço externo, envio de mensagem, relógio. A interface fica no `Domain` (`I{Porta}.cs`) e a implementação em `Infrastructure/ExternalServices/`. Persistência não ganha porta.
- **Um DbContext por contexto**, no seu schema, com as migrations em `Infrastructure/Persistence/Migrations/`.
- **Registro de serviços**: `Add{Contexto}Context()` em `Api/Registration.cs` e `Add{Contexto}Infrastructure()` em `Infrastructure/Registration.cs`. O `Host` chama os dois.
- **Namespace igual ao caminho a partir de `Src/`**: `Src/Pedidos/Domain/` → `{Projeto}.Pedidos.Domain`. O `.csproj` define o `RootNamespace`.

## Conversa entre contextos

Um contexto nunca referencia o projeto de outro. Há dois caminhos:

1. **Interface em `Shared/Contratos/`.** O contexto dono implementa, o `Host` liga, e quem precisa recebe a interface por injeção. Serve para consulta e para comando síncrono.
2. **Eventos de domínio com Wolverine**, quando os critérios de `docs/perfil/wolverine.md` forem atendidos. O contrato do evento fica no `Domain` de quem publica.

O contrato em `Shared/Contratos/` usa só tipos de `Shared`. Se ele precisar de um tipo do `Domain` de um contexto, o desenho está errado: o outro contexto passaria a depender dele.

## Aposentar um contexto

Apague os projetos, os testes e as migrations do contexto, remova as implementações dos contratos e quem reage aos eventos dele, arquive a skill de domínio e registre a remoção num ADR.

## Testes

| Projeto | O que testa |
|---------|-------------|
| `Tests/{Contexto}.Domain.Tests` | Regras do domínio, sem banco |
| `Tests/{Contexto}.Integration.Tests` | Endpoints do contexto contra PostgreSQL real |
| `Tests/Host.Tests` | Fluxos que atravessam contextos |
| `Tests/E2e` | Fluxos de tela com Playwright |

Ordem do TDD numa feature: teste de domínio, regra, teste de integração, handler.

## Comandos para o portão

| Nível | Comandos |
|-------|----------|
| Rápido | `dotnet build`, `dotnet test Tests/{Contexto}.Domain.Tests`, `dotnet test Tests/{Contexto}.Integration.Tests` |
| Entre contextos | `dotnet test Tests/Host.Tests` |
| Frontend | `pnpm test`, em `Web/` |
| Completo | os anteriores e `Scripts/e2e.sh` |

## Skills do perfil

`nova-feature`, `novo-contexto`, `nova-migration` e `nova-integracao`, em `skills/`.
