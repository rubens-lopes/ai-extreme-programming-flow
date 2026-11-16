---
name: novo-contexto
description: Cria um contexto de domínio novo no perfil fatias (pasta em Features, rotas, schema, fronteira, testes e skill de domínio). Use quando o domínio ganha uma área nova que não cabe num contexto existente.
---
<!-- .build v3.0.0 · perfis/fatias/skills/novo-contexto/SKILL.md -->

# Novo contexto (perfil `fatias`)

## Passos

1. **Valide o modelo** com a skill `validar-modelo`. Um contexto novo que repete entidades de outro costuma ser uma distinção falsa.
2. **Nome**: substantivo no singular ou o nome que o domínio usa, em PascalCase, registrado na skill `glossario`.
3. **Pasta** `Src/Api/Features/{Contexto}/` com `Endpoints.cs`: uma extensão `Map{Contexto}()` que registra as rotas do contexto. Chame-a no `Program.cs`.
4. **Schema**: as configurações das entidades do contexto, em `Src/Api/Database/Configurations/`, usam o schema do contexto (`ToTable("tabela", "contexto")`). Veja `docs/perfil/ef-core.md`.
5. **Fronteira**: acrescente o contexto à lista `Contextos` do teste de fronteiras e, em `Permitidas`, só as dependências que ele precisa ter.
6. **Testes**: pastas `Tests/Api/Unit/{Contexto}/` e `Tests/Api/Integration/{Contexto}/`.
7. **Skill de domínio**: copie `templates/dominio/contexto/` do `.build` para `.claude/skills/dominio-{contexto}/` e preencha.
8. **`CLAUDE.md`**: linha na tabela de contextos, linha em **Onde está o resto** e o escopo de commit do contexto.
9. **Diagrama do sistema**, se o contexto traz um contêiner ou uma integração externa (skill `diagrama`).
10. `dotnet build` e commit: `feat({contexto}): cria o contexto`.

A primeira feature do contexto segue a skill `nova-feature`.
