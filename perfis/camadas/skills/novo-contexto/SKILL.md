---
name: novo-contexto
description: Cria um contexto de domínio novo no perfil camadas (projetos Domain, Infrastructure e Api, projetos de teste, registro no Host e skill de domínio). Use quando o domínio ganha uma área nova que não cabe num contexto existente.
---
<!-- .build v3.0.0 · perfis/camadas/skills/novo-contexto/SKILL.md -->

# Novo contexto (perfil `camadas`)

## Passos

1. **Valide o modelo** com a skill `validar-modelo`. Um contexto novo que repete entidades de outro costuma ser uma distinção falsa.
2. **Nome**: substantivo no singular ou o nome que o domínio usa, em PascalCase, registrado na skill `glossario`.
3. **Projetos**, cada um com o `RootNamespace` igual ao caminho a partir de `Src/`:

   | Projeto | Referencia |
   |---------|------------|
   | `Src/{Contexto}/Domain/{Contexto}.Domain.csproj` | `Shared` |
   | `Src/{Contexto}/Infrastructure/{Contexto}.Infrastructure.csproj` | `{Contexto}.Domain` |
   | `Src/{Contexto}/Api/{Contexto}.Api.csproj` | `{Contexto}.Domain` e `{Contexto}.Infrastructure` |
   | `Tests/{Contexto}.Domain.Tests/` | `{Contexto}.Domain` |
   | `Tests/{Contexto}.Integration.Tests/` | `{Contexto}.Api` e `{Contexto}.Infrastructure` |

4. **DbContext** em `Src/{Contexto}/Infrastructure/Persistence/{Contexto}DbContext.cs`, com `HasDefaultSchema` e o histórico de migrations no schema do contexto. Veja `docs/perfil/ef-core.md`.
5. **Registro**: `Add{Contexto}Infrastructure()` em `Infrastructure/Registration.cs` e `Add{Contexto}Context()` em `Api/Registration.cs`, que também registra as rotas.
6. **Host**: referencie os projetos `Api` e `Infrastructure` do contexto em `Src/Host/Host.csproj` e chame as duas extensões no `Program.cs`.
7. **Solução**: acrescente os cinco projetos ao `.slnx`.
8. **CI**: acrescente os dois projetos de teste aos jobs, se eles listam projetos pelo nome.
9. **Skill de domínio**: copie `templates/dominio/contexto/` do `.build` para `.claude/skills/dominio-{contexto}/` e preencha.
10. **`CLAUDE.md`**: linha na tabela de contextos, linha em **Onde está o resto** e o escopo de commit do contexto.
11. **Diagrama do sistema**, se o contexto traz um contêiner ou uma integração externa (skill `diagrama`).
12. `dotnet build` e commit: `feat({contexto}): cria o contexto`.

A primeira feature do contexto segue a skill `nova-feature`.
