<!-- .build v3.0.0 · perfis/fatias/README.md -->
# Perfil `fatias`

Um projeto de API. Cada contexto do domínio é uma pasta em `Features/`, e cada caso de uso é um arquivo com requisição, handler e resposta.

A parte comum aos dois perfis está em `docs/perfil/dotnet.md`, `ef-core.md`, `testes.md` e `wolverine.md`.

## Estrutura

```
raiz/
  .build/                       ← submódulo: só origem
  .claude/
    skills/<nome>/SKILL.md      ← núcleo, perfil e domínio
    hooks/
    settings.json
  .github/workflows/
  docs/
    adr/
    arquitetura/                ← JSON dos diagramas, archify.lock
    perfil/                     ← este arquivo e os de dotnet-comum
    fluxo.md
  Src/
    Api/                        ← Api.csproj, o único projeto da API
      Features/
        {Contexto}/
          {CasoDeUso}.cs        ← requisição, handler e resposta
          Endpoints.cs          ← rotas do contexto
          {Agregado}.cs         ← entidades e regras do contexto
      Database/
        AppDbContext.cs
        Configurations/
        Migrations/
      Shared/                   ← transversal: extensões, middleware, tipos comuns
      Program.cs
  Web/                          ← frontend
  Tests/
    Api/Unit/
    Api/Integration/
    E2e/
  Scripts/
  docker-compose.yml
  docker-compose.e2e.yml
  Directory.Build.props
  CLAUDE.md
```

## Regras

- **Uma fatia, um arquivo.** `Features/{Contexto}/{CasoDeUso}.cs` traz o `record` da requisição, o handler e o `record` da resposta. O handler é um método estático que recebe a requisição e as dependências.
- **O endpoint chama o handler direto.** As rotas do contexto são registradas em `Features/{Contexto}/Endpoints.cs`, por uma extensão chamada no `Program.cs`.
- **A regra de negócio fica na entidade** ou num tipo do contexto. O handler orquestra: carrega, chama a regra, salva.
- **Um DbContext, um schema por contexto.** A configuração de cada entidade fica em `Database/Configurations/` e diz o schema.
- **`Shared/` não tem regra de negócio.** Se um tipo de `Shared/` conhece um contexto, ele pertence ao contexto.
- **Namespace**: `{Projeto}.Api.Features.{Contexto}`.

## Fronteira entre contextos

No perfil `fatias` o compilador não separa os contextos: estão todos no mesmo projeto. A fronteira é uma lista explícita de quem pode depender de quem, conferida por um teste de unidade.

```csharp
public class Fronteiras
{
    private const string Raiz = "MeuProjeto.Api.Features";

    // Quem pode depender de quem. Tudo o que não está aqui é proibido.
    private static readonly (string De, string Para)[] Permitidas =
    [
        ("Pedidos", "Estoque"),
    ];

    private static readonly string[] Contextos = ["Pedidos", "Estoque", "Identidade"];

    [Fact]
    public void Contexto_so_depende_do_que_esta_na_lista()
    {
        foreach (string de in Contextos)
        {
            string[] proibidos = Contextos
                .Where(para => para != de && !Permitidas.Contains((de, para)))
                .Select(para => $"{Raiz}.{para}")
                .ToArray();

            TestResult resultado = Types.InAssembly(typeof(Program).Assembly)
                .That().ResideInNamespace($"{Raiz}.{de}")
                .ShouldNot().HaveDependencyOnAny(proibidos)
                .GetResult();

            resultado.IsSuccessful.ShouldBeTrue(
                $"{de} depende de contexto fora da lista: {string.Join(", ", resultado.FailingTypeNames ?? [])}");
        }
    }
}
```

O exemplo usa a biblioteca NetArchTest.Rules. Acrescentar uma linha em `Permitidas` é uma decisão: o PR explica por quê, e uma dependência nos dois sentidos entre dois contextos pede ADR.

## Testes

| Projeto | O que testa |
|---------|-------------|
| `Tests/Api/Unit` | Regras das entidades, validações, o teste de fronteiras |
| `Tests/Api/Integration` | Cada endpoint contra PostgreSQL real, com `WebApplicationFactory` |
| `Tests/E2e` | Fluxos de tela com Playwright |

Ordem do TDD numa feature: teste de unidade da regra, se houver regra; teste de integração do endpoint; implementação.

## Comandos para o portão

| Nível | Comandos |
|-------|----------|
| Rápido | `dotnet build`, `dotnet test Tests/Api/Unit`, `dotnet test Tests/Api/Integration` |
| Frontend | `pnpm test`, em `Web/` |
| Completo | os anteriores e `Scripts/e2e.sh` |

## Skills do perfil

`nova-feature`, `novo-contexto`, `nova-migration` e `nova-integracao`, em `skills/`.
