---
name: novo-adr
description: Cria um registro de decisão de arquitetura (ADR) numerado em docs/adr. Use quando uma escolha de tecnologia, de estrutura ou de processo não for óbvia, ou quando uma decisão antiga for substituída.
---
<!-- .build v3.2.0 · templates/skills/novo-adr/SKILL.md -->

# Novo ADR

## Passos

1. Ache o maior número em `docs/adr/` e some 1.
2. Copie `docs/adr/ADR-MODELO.md` para `docs/adr/ADR-{NNN}-{slug}.md`, com o número em três dígitos e o slug em minúsculas com hifens. Tire do arquivo novo a linha de cabeçalho do `.build`.
3. Preencha as seções. Em **Alternativas consideradas**, diga por que cada uma ficou de fora. Em **Consequências**, diga em que condição a decisão seria revista.
4. Status `Aceito`, se a decisão já foi tomada com o usuário; `Proposto`, se ainda depende de resposta.
5. Se o ADR substitui outro, mude só o Status do antigo para `Substituído por ADR-{NNN}`. O resto do ADR antigo não muda.
6. Atualize o que a decisão torna falso: `AGENTS.md` (ou `CLAUDE.md`), skills, `docs/perfil/`.
7. Commit: `docs(adr): ADR-{NNN} {descrição curta}`.

## Quando escrever

- Toda escolha de tecnologia da Fase 0, a começar pelo perfil de stack.
- Sair do padrão do perfil (um DbContext em vez de vários, por exemplo).
- Adotar uma biblioteca paga, um serviço externo ou o Wolverine.
- Passar por cima de um portão de forma permanente.

Decisão que cabe numa linha do `AGENTS.md` (ou `CLAUDE.md`) e não tem alternativa séria não precisa de ADR.
