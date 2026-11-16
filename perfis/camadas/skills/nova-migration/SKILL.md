---
name: nova-migration
description: Cria e revisa uma migration do EF Core no perfil camadas (um DbContext por contexto, em Infrastructure, com o Host como projeto de inicialização). Use sempre que uma entidade ou a configuração dela mudar.
---
<!-- .build v3.0.0 · perfis/camadas/skills/nova-migration/SKILL.md -->

# Nova migration (perfil `camadas`)

## Passos

1. O modelo compila: `dotnet build`.
2. Crie a migration no contexto dono da entidade, com nome que diz o que muda:
   ```bash
   dotnet ef migrations add {Nome} \
     --project Src/{Contexto}/Infrastructure \
     --startup-project Src/Host \
     --context {Contexto}DbContext \
     --output-dir Persistence/Migrations
   ```
3. **Leia o arquivo gerado.** Confira no `Up()`:
   - nenhuma coluna ou tabela apagada por engano. Renomear precisa sair como `RenameColumn` ou `RenameTable`, não como apagar e criar;
   - coluna obrigatória nova em tabela com dados tem valor padrão, ou entra anulável e a restrição vem numa segunda migration;
   - tudo está no schema do contexto. Se apareceu tabela de outro schema, o DbContext está enxergando entidade que não é dele.
4. Confira que o `Down()` desfaz o `Up()`.
5. Aplique no banco local:
   ```bash
   dotnet ef database update \
     --project Src/{Contexto}/Infrastructure \
     --startup-project Src/Host \
     --context {Contexto}DbContext
   ```
6. Rode os testes de integração: `dotnet test Tests/{Contexto}.Integration.Tests`.
7. Se o projeto tem seed de desenvolvimento ou de `staging`, atualize o seed para o modelo novo.
8. Atualize o diagrama de dados, se o projeto tiver um (skill `diagrama`).
9. Commit junto com a mudança do modelo: `feat({contexto}): {descrição}`.

## Não faça

- Editar uma migration que já chegou à `staging` ou à `main`. Corrija com uma migration nova.
- Chave estrangeira para tabela de outro contexto. Guarde o id e resolva pela interface em `Shared/Contratos/`.
