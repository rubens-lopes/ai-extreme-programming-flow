<!-- .build v3.0.0 · perfis/dotnet-comum/ef-core.md -->
# EF Core

## Projeção: nada de método próprio dentro do `Select()`

O EF Core traduz para SQL acesso a propriedade, construtor e inicializador de objeto. Método estático ou de instância escrito no projeto não é traduzido, e a consulta falha em tempo de execução com um erro de tradução do LINQ.

```csharp
// Errado: o EF Core não sabe traduzir ParaResposta()
List<RespostaDeProduto> produtos = await db.Produtos
    .OrderBy(p => p.Nome)
    .Select(p => CriarProduto.ParaResposta(p))
    .ToListAsync(ct);
```

Há duas saídas corretas. Escolha pela quantidade de colunas que a resposta usa.

```csharp
// 1. Projeção direta: o banco devolve só as colunas da resposta
List<RespostaDeProduto> produtos = await db.Produtos
    .OrderBy(p => p.Nome)
    .Select(p => new RespostaDeProduto(p.Id, p.Nome, p.Preco))
    .ToListAsync(ct);

// 2. Materializa e projeta em memória: quando a resposta precisa de lógica
List<Produto> entidades = await db.Produtos
    .OrderBy(p => p.Nome)
    .ToListAsync(ct);
List<RespostaDeProduto> produtos = entidades.Select(CriarProduto.ParaResposta).ToList();
```

A segunda forma carrega a entidade inteira. Em lista grande, prefira a primeira e deixe a lógica para depois do `ToListAsync()`.

O teste de integração pega esse erro; o de unidade com banco em memória não pega. Toda consulta nova tem ao menos um teste de integração contra o PostgreSQL real.

## Um schema por contexto

Com vários contextos no mesmo banco, cada um fica no seu schema. As tabelas mostram a quem pertencem (`pedidos.itens`, `estoque.produtos`), nomes iguais em contextos diferentes não colidem e dá para conceder permissão por schema.

Com um DbContext por contexto (perfil `camadas`):

```csharp
public class PedidosDbContext(DbContextOptions<PedidosDbContext> options) : DbContext(options)
{
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasDefaultSchema("pedidos");
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(PedidosDbContext).Assembly);
    }
}
```

Cada DbContext guarda o seu histórico de migrations no próprio schema:

```csharp
options.UseNpgsql(connectionString, npgsql =>
    npgsql.MigrationsHistoryTable("__EFMigrationsHistory", "pedidos"));
```

Com um DbContext só (perfil `fatias`), o schema vai na configuração de cada entidade:

```csharp
public class ItemConfiguration : IEntityTypeConfiguration<Item>
{
    public void Configure(EntityTypeBuilder<Item> builder) => builder.ToTable("itens", "pedidos");
}
```

Projeto que já nasceu sem schema e tem dados em produção adota a convenção nas tabelas novas e move as antigas por migration, um contexto por vez, se o ganho justificar. Registre a decisão num ADR.

## Um DbContext ou um por contexto

| | Um DbContext | Um por contexto |
|---|---|---|
| Migrations | Um histórico só | Um histórico por contexto |
| Transação entre contextos | Direta | Precisa de coordenação |
| Isolamento | Depende de disciplina e do teste de arquitetura | O contexto não enxerga as tabelas dos outros |
| Tabelas compartilhadas | Sem problema | Pedem um DbContext próprio |

O perfil `fatias` parte de um DbContext; o `camadas`, de um por contexto. Sair do padrão do perfil pede ADR.

## Migrations

- Toda migration é revisada antes do commit: o `Up()` não perde dado e o `Down()` desfaz o `Up()`.
- Coluna obrigatória nova em tabela com dados entra em duas etapas: primeiro com valor padrão ou anulável, depois a restrição.
- Renomear coluna ou tabela gera `DropColumn` e `AddColumn` se o EF Core não reconhecer a troca. Confira se saiu `RenameColumn`.
- O passo a passo está na skill `nova-migration`.
