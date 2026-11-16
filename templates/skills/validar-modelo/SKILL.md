---
name: validar-modelo
description: Procura distinções falsas num modelo de domínio (entidades separadas que são a mesma coisa) antes de escrever código. Use na Fase 0, ao criar um contexto novo e sempre que uma entidade nova parecer com outra que já existe.
---
<!-- .build v3.0.0 · templates/skills/validar-modelo/SKILL.md -->

# Validar o modelo de domínio

Uma distinção falsa é modelar como duas entidades o que no domínio é uma só. O sintoma aparece tarde: uma pergunta simples do usuário que o modelo não consegue responder.

Exemplo real: `Produto` (ração, areia) e `Medicamento` como entidades separadas. A pergunta "quando preciso comprar outra caixa do remédio?" ficou sem resposta, porque só `Produto` tinha embalagem com ciclo de vida. O modelo certo tinha um `Produto` com categoria e uma `Embalagem` que vale para todos; a dose do remédio é um consumo registrado sobre a embalagem.

## Perguntas

Liste as entidades do modelo e passe cada par parecido por estas quatro perguntas.

1. **Ciclo de vida.** As duas passam pelos mesmos estados (criada, em uso, esgotada ou concluída)? Se sim, é provável que sejam uma entidade com um tipo ou uma categoria.
2. **A pergunta de reposição.** Para tudo o que é consumido ou vence: dá para responder "como sei que preciso de outro?". Se uma das entidades não responde, falta nela o ciclo de vida que a outra tem.
3. **Lista única.** O usuário vai querer ver as duas na mesma lista ("tudo o que eu tenho", "tudo o que vence este mês")? Se sim, um modelo unificado costuma ser o certo.
4. **Especialização.** B tem todos os campos de A e mais alguns? Então B é um tipo de A (categoria e campos opcionais), não outra entidade.

## O contrário também acontece

Uma entidade só para duas coisas diferentes: campos que só valem para metade dos registros, regras com `if (tipo == ...)` espalhadas, estados que não se aplicam a um dos tipos. Se os ciclos de vida são diferentes e ninguém quer ver as duas na mesma lista, separe.

## Resultado

Mostre ao usuário, antes de escrever código:

- os pares que você avaliou e a resposta de cada pergunta;
- o que você propõe unir ou separar, e qual pergunta do usuário o modelo passa a responder;
- os termos que mudam no glossário.

Decisão tomada, atualize o glossário e a skill de domínio do contexto. Se a mudança atinge um modelo que já está em produção, abra um ADR.
