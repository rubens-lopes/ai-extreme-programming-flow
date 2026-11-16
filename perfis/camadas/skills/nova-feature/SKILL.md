---
name: nova-feature
description: Acrescenta um comando ou uma consulta a um contexto que já existe, no perfil camadas (regra no Domain, handler no Api, testes de domínio e de integração). Use ao criar ou mudar um endpoint ou uma regra de negócio.
---
<!-- .build v3.0.0 · perfis/camadas/skills/nova-feature/SKILL.md -->

# Nova feature (perfil `camadas`)

Antes de começar, leia a skill `dominio-<contexto>` do contexto e confira os nomes na skill `glossario`.

## Passos

1. **Comando ou consulta?** Comando muda estado e vai em `Commands/`; consulta só lê e vai em `Queries/`.
2. **Nomeie o caso de uso** com os termos do glossário. Termo novo entra no glossário neste PR.
3. **Regra de negócio nova?** Escreva o teste em `Tests/{Contexto}.Domain.Tests/`, rode e veja falhar. Implemente no agregado, em `Src/{Contexto}/Domain/`, e veja passar. O `Domain` não referencia EF Core nem HTTP: se o teste pede banco, a regra está no lugar errado.
4. **Porta nova?** Só para o que sai do processo ou tem mais de uma implementação. Interface em `Src/{Contexto}/Domain/I{Porta}.cs`, implementação em `Src/{Contexto}/Infrastructure/`. Persistência não ganha porta: o handler usa o DbContext do contexto.
5. **Teste de integração** em `Tests/{Contexto}.Integration.Tests/`: caminho feliz, entrada inválida, sem autenticação e sem permissão. Rode e veja falhar. O padrão do fixture está em `docs/perfil/testes.md`.
6. **Handler**: `Src/{Contexto}/Api/Commands/{CasoDeUso}.cs` ou `Queries/{CasoDeUso}.cs`, com o `record` da requisição, o handler (método estático) e o `record` da resposta.
7. **Rota**: registre em `Src/{Contexto}/Api/Registration.cs`, com a autorização que o caso pede.
8. **Consulta**: dentro do `Select()` só entra propriedade e construtor. A regra está em `docs/perfil/ef-core.md`.
9. **Mudou o modelo?** Siga a skill `nova-migration`.
10. **Outro contexto?** Nunca referencie o projeto de outro contexto. Use uma interface de `Src/Shared/Contratos/` e, se o fluxo atravessa contextos, um teste em `Tests/Host.Tests/`.
11. Rode os testes de domínio e de integração do contexto.
12. **Tela**: se a feature aparece para o usuário, implemente no frontend com teste de componente e teste E2E (skill `e2e`). Todo texto vai para os dicionários de i18n.
13. **Documentação, no mesmo PR**: skill `dominio-<contexto>`, a lista de endpoints do projeto e o diagrama, se entrou tabela, estado ou integração (skill `diagrama`).
14. `Scripts/portao.sh` e commit: `feat({contexto}): {descrição}`.

## Não faça

- Repositório por agregado só para esconder o EF Core.
- Regra de negócio no handler. Ele carrega, chama a regra no agregado e salva.
- Referência de projeto entre contextos, nem "só para um tipo".
