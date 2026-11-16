<!-- .build v3.0.0 · perfis/dotnet-comum/wolverine.md -->
# Wolverine: quando adotar

O ponto de partida é não ter mediator nem barramento: o endpoint da Minimal API chama o handler direto. Num projeto em que quase tudo é entrada, validação e persistência, o Wolverine acrescenta cerimônia e não entrega nada.

## Critérios de adoção

Adote quando ao menos um destes for verdade, e registre num ADR qual deles:

- Um contexto precisa reagir a algo que aconteceu em outro, e quem publica não deve conhecer quem reage. Exemplo: notificações que reagem a um pedido pago.
- A reação precisa sobreviver a uma queda da aplicação: envio garantido com outbox, nova tentativa, fila durável.
- Há um processo de várias etapas com estado e compensação (saga).
- Um trabalho pesado precisa sair da requisição e rodar em segundo plano com nova tentativa.

Enquanto nenhum deles aparecer, não adote. "Pode ser que precise" não é critério.

## Antes do Wolverine

- **Dentro do contexto**: o endpoint chama o handler, um método estático que recebe a requisição e as dependências.
- **Entre contextos, perfil `fatias`**: chamada direta, dentro da lista de dependências permitidas do teste de arquitetura.
- **Entre contextos, perfil `camadas`**: interface em `Shared/Contratos/`, implementada pelo contexto dono e ligada no `Host`.
- **Trabalho em segundo plano simples**: `BackgroundService`.

## Como introduzir

1. ADR com o critério atendido e o primeiro caso de uso.
2. Comece por um fluxo só. Os handlers que já existem continuam sendo chamados direto; não migre tudo de uma vez.
3. O contrato do evento (um `record`) fica no contexto que publica. Quem reage fica no contexto que reage.
4. O evento começa em processo, na fila local. Passe para durável, com outbox, quando o requisito de confiabilidade pedir, em outro ADR.
5. Evento publicado não muda de forma: mudança incompatível é um tipo novo de evento.
6. Atualize as skills `nova-feature` e `novo-contexto` do projeto com a convenção de handler adotada.
