<!-- .build v3.0.0 · perfis/dotnet-comum/testes.md -->
# Testes de backend

xUnit ou TUnit: a escolha é um ADR da Fase 0. Um projeto pode usar os dois, um por projeto de teste, mas nunca os dois no mesmo projeto.

| | xUnit | TUnit |
|---|---|---|
| Maturidade e exemplos | A maior parte dos exemplos da internet é em xUnit | Mais novo; exemplos são poucos |
| Paralelismo | Por coleção | Por teste, ligado por padrão |
| Serve bem para | Unidade e integração | Suítes longas que ganham com paralelismo, como o E2E |

O agente tende a escrever no padrão do xUnit mesmo num projeto de TUnit, e o resultado não compila. Antes de escrever um teste, confira o framework no `.csproj` e use a coluna certa:

| Conceito | xUnit 2 | TUnit |
|----------|---------|-------|
| Teste | `[Fact]` | `[Test]` |
| Teste com dados | `[Theory]` + `[InlineData]` | `[Test]` + `[Arguments]` |
| Fixture compartilhado | `ICollectionFixture<T>` + `[Collection("nome")]` | `[ClassDataSource<T>(Shared = SharedType.PerTestSession)]` |
| Ciclo de vida assíncrono | `IAsyncLifetime` (`Task InitializeAsync`, `Task DisposeAsync`) | `IAsyncInitializer` + `IAsyncDisposable` |
| Injeção do fixture | Parâmetro do construtor | Parâmetro do construtor |
| Limite de paralelismo | `xunit.runner.json` | `[ParallelLimiter<T>]` com uma classe `IParallelLimit` |

No xUnit 3, `IAsyncLifetime` passa a devolver `ValueTask`. Confira a versão do pacote antes de copiar um exemplo.

## Integração: `WebApplicationFactory` + Testcontainers

A API sobe em memória contra um PostgreSQL real num contêiner. Um contêiner serve à suíte inteira; os testes não dependem um do outro porque cada um cria os próprios dados.

### xUnit

```csharp
[CollectionDefinition("Integracao")]
public class ColecaoDeIntegracao : ICollectionFixture<FixtureDaApi>;

public class FixtureDaApi : IAsyncLifetime
{
    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:17").Build();
    private WebApplicationFactory<Program> _factory = null!;

    public HttpClient Cliente { get; private set; } = null!;

    public async Task InitializeAsync()
    {
        await _postgres.StartAsync();
        _factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseSetting("ConnectionStrings:DefaultConnection", _postgres.GetConnectionString());
            // Demais configurações de teste ficam aqui, com valores fixos.
        });
        Cliente = _factory.CreateClient();
    }

    public async Task DisposeAsync()
    {
        await _factory.DisposeAsync();
        await _postgres.DisposeAsync();
    }
}

[Collection("Integracao")]
public class CriarPedido(FixtureDaApi fixture)
{
    [Fact]
    public async Task Pedido_valido_devolve_201()
    {
        HttpResponseMessage resposta = await fixture.Cliente.PostAsJsonAsync("/pedidos", new { Item = "Ração" });

        resposta.StatusCode.ShouldBe(HttpStatusCode.Created);
    }
}
```

### TUnit

```csharp
public class FixtureDaApi : IAsyncInitializer, IAsyncDisposable
{
    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:17").Build();
    private WebApplicationFactory<Program> _factory = null!;

    public HttpClient Cliente { get; private set; } = null!;

    public async Task InitializeAsync()
    {
        await _postgres.StartAsync();
        _factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
            builder.UseSetting("ConnectionStrings:DefaultConnection", _postgres.GetConnectionString()));
        Cliente = _factory.CreateClient();
    }

    public async ValueTask DisposeAsync()
    {
        await _factory.DisposeAsync();
        await _postgres.DisposeAsync();
    }
}

[ClassDataSource<FixtureDaApi>(Shared = SharedType.PerTestSession)]
public class CriarPedido(FixtureDaApi fixture)
{
    [Test]
    public async Task Pedido_valido_devolve_201()
    {
        HttpResponseMessage resposta = await fixture.Cliente.PostAsJsonAsync("/pedidos", new { Item = "Ração" });

        resposta.StatusCode.ShouldBe(HttpStatusCode.Created);
    }
}
```

## Regras que valem nos dois

- **Cada teste cria os próprios dados.** Nada de usuário ou registro compartilhado entre testes, nada de limpeza no fim. É isso que permite rodar em paralelo.
- **Configuração de teste é fixa e fica no fixture.** Teste não lê `.env` nem segredo.
- **Serviço externo é trocado por um falso** registrado no fixture. Teste não sai da rede do contêiner.
- **Limite que atrapalha o teste é configurável.** Rate limit, por exemplo, sobe para um valor alto no fixture; o teste do limite usa um fixture próprio com o valor real.
- **Dado de seed não colide com dado de teste.** Se o seed de um ambiente roda dentro do Testcontainers, os identificadores fixos do seed e dos fixtures ficam em faixas separadas.

## Armadilhas do TUnit

- **TUnit0018**: método `[Test]` não pode atribuir campo de instância. Use um método auxiliar privado que faz a atribuição.
- `[ClassDataSource]` sem `Shared` cria um fixture por classe: um contêiner por classe de teste.

## E2E

Playwright contra o compose de E2E, sempre por `Scripts/e2e.sh`. As regras e as armadilhas do projeto ficam na skill `e2e`.
