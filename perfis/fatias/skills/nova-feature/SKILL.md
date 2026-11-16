---
name: nova-feature
description: Acrescenta um caso de uso a um contexto que já existe, no perfil fatias (requisição, handler, resposta, rota e testes num projeto só). Use ao criar ou mudar um endpoint ou uma regra de negócio.
---
<!-- .build v3.0.0 · perfis/fatias/skills/nova-feature/SKILL.md -->

# Nova feature (perfil `fatias`)

Antes de começar, leia a skill `dominio-<contexto>` do contexto e confira os nomes na skill `glossario`.

## Passos

1. **Nomeie o caso de uso** com os termos do glossário (`CriarPedido`, `ListarPedidos`). Termo novo entra no glossário neste PR.
2. **Regra de negócio nova?** Escreva o teste de unidade em `Tests/Api/Unit/{Contexto}/`, rode e veja falhar. Implemente a regra na entidade do contexto e veja passar. Sem regra nova, pule este passo.
3. **Teste de integração** em `Tests/Api/Integration/{Contexto}/{CasoDeUso}.cs`: caminho feliz, entrada inválida, sem autenticação e sem permissão. Rode e veja falhar. O padrão do fixture está em `docs/perfil/testes.md`.
4. **Fatia**: crie `Src/Api/Features/{Contexto}/{CasoDeUso}.cs` com o `record` da requisição, o handler (método estático que recebe a requisição e as dependências) e o `record` da resposta.
5. **Rota**: registre em `Src/Api/Features/{Contexto}/Endpoints.cs`, com a autorização que o caso pede.
6. **Consulta**: dentro do `Select()` só entra propriedade e construtor. A regra está em `docs/perfil/ef-core.md`.
7. **Mudou o modelo?** Siga a skill `nova-migration`.
8. **Outro contexto?** Se a fatia usa um tipo de outro contexto, a dependência precisa estar na lista `Permitidas` do teste de fronteiras. Acrescentar uma linha ali é decisão: explique no PR.
9. Rode os testes de unidade e de integração.
10. **Tela**: se a feature aparece para o usuário, implemente no frontend com teste de componente e teste E2E (skill `e2e`). Todo texto vai para os dicionários de i18n.
11. **Documentação, no mesmo PR**: skill `dominio-<contexto>` (invariante, endpoint, armadilha), a lista de endpoints do projeto e o diagrama, se entrou tabela, estado ou integração (skill `diagrama`).
12. `Scripts/portao.sh` e commit: `feat({contexto}): {descrição}`.

## Não faça

- Mediator, repositório ou camada de serviço entre a rota e o handler. O endpoint chama o handler.
- Regra de negócio no handler. Ele carrega, chama a regra na entidade e salva.
- Tipo de um contexto dentro de `Shared/`.
