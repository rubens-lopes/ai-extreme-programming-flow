<!-- .build v3.0.0 · perfis/dotnet-comum/README.md -->
# .NET: o que os dois perfis compartilham

## Stack

Cada linha vira um ADR na Fase 0. A coluna "Padrão" é o ponto de partida, não uma obrigação.

| Assunto | Padrão | Observação |
|---------|--------|------------|
| Linguagem | C# / .NET 10 ou mais novo | |
| API | Minimal API, sem controllers | |
| Banco | PostgreSQL com EF Core | Veja [ef-core.md](ef-core.md) |
| Mensageria e mediator | Nenhum: o endpoint chama o handler direto | Wolverine entra por critério; veja [wolverine.md](wolverine.md) |
| Testes de backend | xUnit ou TUnit, com Shouldly e Testcontainers | Veja [testes.md](testes.md) |
| Testes E2E | Playwright | |
| Frontend | Decidido em ADR | |
| Testes de frontend | Vitest | |
| Gerenciador de pacotes do frontend | pnpm | |
| Ambiente local | Docker Compose (aplicação, banco e o que mais houver) | |
| CI e deploy | GitHub Actions | |
| Observabilidade | OpenTelemetry | |
| Diagramas | archify, com versão fixa | |

Prefira bibliotecas abertas. Biblioteca paga só com ADR que compare o custo com a alternativa aberta e com escrever em casa.

## Convenções

- **Pastas de projeto em PascalCase.** Só a raiz do repositório, dotfiles e arquivos de configuração mantêm a grafia convencional.
- **Namespace igual ao caminho da pasta.** O `.csproj` define o `RootNamespace`.
- **Sem prefixo ou sufixo redundante**: o namespace já dá o contexto. Teste não leva sufixo `Tests` no arquivo nem na classe (`CriarPedido`, não `CriarPedidoTests`).
- **Aviso quebra o build**: `Directory.Build.props` liga `TreatWarningsAsErrors`.
- **Datas em UTC** no banco e no contrato; quem consome cuida de fuso e formato.
- **Id do usuário** sai de uma extensão única de `ClaimsPrincipal`; nenhum handler lê a claim direto.

## Configuração e segredos

Onde ficam os valores locais é decisão de ADR. As duas opções funcionam:

| Opção | Local | Vantagem | Custo |
|-------|-------|----------|-------|
| `.env` | Arquivo ignorado pelo git, lido pelo compose e por um carregador na aplicação | Um arquivo só serve ao compose e ao `dotnet run` | Precisa de um carregador de `.env` |
| `dotnet user-secrets` | Fora da pasta do projeto, por usuário | Nativo do .NET; nada para carregar | Não chega ao compose sozinho e não acompanha a máquina |

As regras valem nas duas:

- Nenhum segredo em `appsettings.json` nem em `appsettings.Development.json`. Esses arquivos guardam só o que é igual em todo ambiente.
- `.env.example` lista todas as variáveis, com um comentário que diz para que serve, o formato e onde conseguir o valor. Ele é a lista oficial mesmo quando o projeto usa `user-secrets`.
- Variável obrigatória em produção é conferida na inicialização: sem ela, a aplicação não sobe.
- Dado fixo de desenvolvimento (usuário de teste com código fixo, por exemplo) fica em `appsettings.Development.json`, protegido por `IsDevelopment()`, e é recusado em produção.
- Teste não depende de `.env` nem de segredo: os valores ficam no fixture.
- No CI, GitHub Secrets. Em produção, as variáveis da plataforma.

## Comandos de verificação

| Verificação | Comando |
|-------------|---------|
| Build | `dotnet build` |
| Testes de unidade e de integração | `dotnet test <projeto>` (os caminhos estão no README do perfil) |
| Testes de frontend | `pnpm test`, em `Web/` |
| E2E | `Scripts/e2e.sh` |
| Dependências vulneráveis | `dotnet list package --vulnerable --include-transitive` e `pnpm audit` |
| Segredos | `gitleaks detect` |

Esses comandos preenchem o bloco de configuração de `Scripts/portao.sh`.

## Arquivos

| Arquivo | Destino |
|---------|---------|
| `Directory.Build.props` | raiz do projeto |
| `.editorconfig` | raiz do projeto |
| `README.md`, `ef-core.md`, `testes.md`, `wolverine.md` | `docs/perfil/` (este arquivo como `dotnet.md`) |
