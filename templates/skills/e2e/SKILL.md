---
name: e2e
description: Como rodar, escrever e depurar os testes E2E do projeto (Playwright contra o compose de E2E), com as armadilhas já encontradas. Use ao escrever ou mudar um teste E2E, ao criar usuário de teste e quando um teste E2E falhar no CI ou localmente.
---
<!-- .build v3.0.0 · templates/skills/e2e/SKILL.md -->

# Testes E2E

## Rodar

```bash
Scripts/e2e.sh
```

O script usa um projeto do compose com o nome da pasta da worktree e faz `down -v` ao sair. **Não rode `docker compose -f docker-compose.e2e.yml` direto**: o nome fixo do arquivo é o do CI, e duas sessões com o mesmo nome recriam os contêineres uma da outra. Parâmetros extras vão para o `up` (`Scripts/e2e.sh --attach e2e`).

Quando rodar está em `docs/fluxo.md`, seção Portões: o E2E entra quando o diff toca frontend, contrato de API, autenticação, migration, contêineres ou fluxo de tela.

## Regras

- **Um usuário novo por teste**, criado pelo fixture. Nada é compartilhado entre testes, então todos rodam em paralelo, sem limpeza.
- **Login pela API**, não pela tela. Só os testes da própria tela de login passam por ela.
- **Identificador de teste que nunca é real.** Telefone ou e-mail de teste usa uma faixa que não existe no mundo, e a aplicação só aceita o código fixo de teste em desenvolvimento.
- **Banco vazio a cada rodada.** O PostgreSQL do E2E roda em `tmpfs`.
- **Serviço externo é falso** no compose de E2E. O teste não sai da rede do compose.
- **Remover um teste é uma decisão**: se o CI conta os testes, a contagem não pode cair sem explicação no PR.
- **Seletor**: `data-testid` ou papel com nome exato. Texto de tela muda com i18n.

## Fixture do projeto

<!-- ADAPTE: liste os métodos do fixture e quando usar cada um. -->

| Método | Uso |
|--------|-----|
| `{NovoUsuarioAsync()}` | {Usuário novo, já autenticado pela API} |
| `{NovaPaginaAsync()}` | {Página anônima} |

## Armadilhas

As de baixo valem para qualquer projeto com Playwright em contêiner. Acrescente as do projeto conforme aparecerem: cada item vem de um teste que falhou de verdade.

- **Nome curto casa por pedaço.** `GetByRole(..., new() { Name = "Back" })` também acha "Send feedback". Use `Exact = true` em nomes curtos.
- **Download por blob.** Download disparado por clique numa âncora criada em JavaScript não aciona o `RunAndWaitForDownloadAsync` no navegador headless do contêiner. Espere a resposta com `WaitForResponseAsync`.
- **Dono da pasta de resultados.** O contêiner de E2E roda como root e o Docker cria o bind mount como root. Sem `chmod 777` na pasta e `umask 0000` no `ENTRYPOINT`, o usuário do host não apaga os resultados e a worktree não pode ser removida.
- **Campo com máscara.** Campo que formata enquanto o usuário digita recebe os dígitos, não o valor formatado.
- **Dado de seed e dado de teste em faixas separadas**, para o seed não colidir com o fixture.
- **TUnit0018**, se o projeto usa TUnit: método `[Test]` não atribui campo de instância. Use um método auxiliar.
