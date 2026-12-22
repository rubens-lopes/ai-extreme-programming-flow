---
name: backlog
description: Registra um item do backlog como issue do GitHub, com milestone, labels e tarefas, mostrando o rascunho antes de criar. Use quando o usuário pedir para anotar, registrar ou abrir uma issue, e quando aparecer durante o trabalho algo que precisa ser feito mas está fora do escopo da tarefa atual.
---
<!-- .build v3.2.0 · templates/skills/backlog/SKILL.md -->

# Backlog

Toda issue passa por três etapas: inferir os campos, mostrar o rascunho, criar só depois do ok.

## 1. Inferir

Leia a seção **Backlog** do `AGENTS.md` (ou `CLAUDE.md`): ela lista os milestones, as labels e a ordem de prioridade do projeto. Se a seção não existir, pergunte.

- **Milestone**: toda issue tem um. Escolha entre os que existem; se nenhum servir, proponha um novo no rascunho. Na dúvida entre dois, pergunte.
- **Label de categoria**: uma, entre as do projeto (funcionalidade, defeito, dívida técnica, segurança, operação e assim por diante).
- **Label de tamanho**: uma sessão e um PR é pequena; duas ou três sessões é média; mais que isso, ou precisa de especificação, é grande. Na dúvida, média.
- **Corpo**: uma ou duas frases dizendo o problema e para quem, e uma lista de tarefas que alguém consegue marcar como feitas. Sem parágrafo de contexto que a issue não precisa.

## 2. Mostrar o rascunho

O rascunho vai num bloco de código **sem linguagem**: o terminal mostra em outra cor, com fonte de largura fixa, e não interpreta o Markdown de dentro. Com linguagem (`text`, `yaml`, `markdown`) o bloco ganha cores de sintaxe que atrapalham.

```
─────────────────────────────────
 RASCUNHO DE ISSUE
─────────────────────────────────
Título:     <título curto>
Milestone:  <milestone>
Labels:     <categoria>, <tamanho>

<uma ou duas frases, quebradas em
cerca de 65 colunas>

Tarefas:
  [ ] <tarefa 1>
  [ ] <tarefa 2,
      continuação alinhada ao texto>
─────────────────────────────────
Criar? (sim / editar <campo>: <valor>)
```

- Réguas com cerca de 33 `─`. Título do cartão em caixa alta, com um espaço antes.
- Os valores dos campos ficam alinhados numa coluna; valor longo quebra alinhado a ela.
- Tarefa leva `[ ]`. Item que não é tarefa leva `•`.
- Explicação e pergunta ficam fora do bloco.
- Várias issues de uma vez: um cartão por issue, todos antes de criar qualquer uma.

Confirmam: sim, cria, pode criar, manda, ok. Uma resposta `editar <campo>: <valor>`, ou um pedido de mudança em texto livre, é aplicada e o cartão aparece de novo. Só crie depois de uma confirmação.

## 3. Criar

```bash
gh issue create \
  --title "<título>" \
  --milestone "<milestone>" \
  --label "<categoria>,<tamanho>" \
  --body "$(cat <<'CORPO'
<descrição>

## Tarefas

- [ ] <tarefa 1>
- [ ] <tarefa 2>
CORPO
)"
```

Depois de criar:

1. Mostre o link.
2. Se o projeto ordena o backlog num GitHub Project, a issue nova entra no fim da lista. Reposicione conforme a prioridade descrita no `AGENTS.md` (ou `CLAUDE.md`) e diga onde ela ficou.

## Não faça

- Criar a issue sem ter mostrado o rascunho e recebido o ok, mesmo que o pedido pareça claro.
- Issue sem milestone.
- Tarefa vaga ("melhorar X"). Cada tarefa diz o que muda.
