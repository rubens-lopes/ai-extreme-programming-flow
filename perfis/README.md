<!-- .build v3.0.0 · perfis/README.md -->
# Perfis de stack

O perfil decide o que o `fluxo.md` deixa em aberto: estrutura de pastas, verificação das fronteiras, skills de construção e comandos do portão. Os dois perfis são para .NET e compartilham o que está em `dotnet-comum/`.

| | `fatias` | `camadas` |
|---|---|---|
| Projetos | Um projeto de API; cada contexto é uma pasta em `Features/` | `Domain`, `Infrastructure` e `Api` por contexto, mais `Shared` e `Host` |
| Fronteira entre contextos | Teste de arquitetura com a lista de dependências permitidas | Referência de projeto: o compilador recusa o que não está referenciado |
| Conversa entre contextos | Chamada direta | Interface em `Shared/Contratos/`, ou eventos quando o Wolverine for adotado |
| DbContext | Um, com um schema por contexto | Um por contexto, cada um no seu schema |
| Custo de uma feature | Um arquivo na pasta do contexto | Arquivos em dois ou três projetos |
| Testes | `Tests/Api/Unit` e `Tests/Api/Integration` | Um projeto de domínio e um de integração por contexto |

## Como escolher

Escolha `fatias` quando o projeto tem um par ou um time pequeno, os contextos são pequenos e a maior parte do trabalho é entrada, validação e persistência. A feature inteira cabe num arquivo e a leitura é direta.

Escolha `camadas` quando há regra de domínio densa que merece teste sem banco, contextos que mudam em ritmos diferentes, mais de um time, ou a intenção de extrair um contexto para um serviço próprio.

A escolha é o primeiro ADR da Fase 0. O ADR diz em que condição o projeto trocaria de perfil.

## Trocar de perfil

De `fatias` para `camadas` é uma migração por contexto: um contexto por PR, começando pelo que tem mais regra de domínio. Sinais de que chegou a hora:

- o teste de arquitetura quebra com frequência, ou a lista de dependências permitidas só cresce;
- um contexto tem regra que hoje só é testada com banco;
- dois times mexem no mesmo projeto e se atrapalham.

A troca pede um ADR que substitui o do perfil e uma issue com o plano por contexto. As skills de perfil em `.claude/skills/` são trocadas no primeiro PR da migração.

## O que cada pasta traz

| Pasta | Conteúdo | Destino no projeto |
|-------|----------|--------------------|
| `dotnet-comum/` | Stack compartilhada, EF Core, testes, Wolverine, `Directory.Build.props`, `.editorconfig` | `docs/perfil/` e raiz |
| `fatias/` | Estrutura e regras do perfil, quatro skills | `docs/perfil/README.md` e `.claude/skills/` |
| `camadas/` | Estrutura e regras do perfil, quatro skills | `docs/perfil/README.md` e `.claude/skills/` |
