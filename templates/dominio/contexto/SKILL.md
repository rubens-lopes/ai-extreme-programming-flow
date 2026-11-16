---
name: dominio-{contexto}
description: Regras do contexto {Contexto} — agregados, invariantes, endpoints e armadilhas. Leia antes de mexer em qualquer arquivo desse contexto.
paths:
  - "Src/**/{Contexto}/**"
  - "Tests/**/{Contexto}/**"
---

# {Contexto}

<!-- Ajuste os padrões de `paths` às pastas do contexto: com eles, o Claude Code
     carrega esta skill quando a sessão trabalha num arquivo do contexto. -->

{Uma ou duas frases: o que o contexto resolve para o usuário.}

## Agregados

- **{Agregado}** (raiz): {campos que importam}
- {Entidade ou objeto de valor}: {papel}

## Invariantes

- {Regra que o domínio garante, com o lugar no código onde ela é garantida}

## Endpoints

| Método e rota | O que faz | Quem pode |
|---------------|-----------|-----------|
| `POST /{recurso}` | {…} | {…} |

## Persistência

- Schema: `{contexto}`
- {Objetos de valor, conversões, índices, restrições de unicidade}

## Outros contextos

- **Usa**: {contexto e para quê}
- **É usado por**: {contexto e para quê}

## Armadilhas

- {O que já deu errado aqui e como evitar. Cada item vem de um defeito ou de uma revisão real.}
