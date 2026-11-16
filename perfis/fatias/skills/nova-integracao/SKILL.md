---
name: nova-integracao
description: Integra um serviço externo no perfil fatias (interface, implementação real, implementação falsa, variáveis de ambiente, ADR e diagrama). Use ao conectar a API a um serviço de terceiros, como pagamento, mensagem ou e-mail.
---
<!-- .build v3.0.0 · perfis/fatias/skills/nova-integracao/SKILL.md -->

# Nova integração (perfil `fatias`)

## Passos

1. **ADR** (skill `novo-adr`): por que este serviço, o que foi comparado e o que acontece quando ele está fora do ar.
2. **Interface** no contexto que usa o serviço: `Src/Api/Features/{Contexto}/I{Servico}.cs`, com os métodos que o contexto precisa, nos termos do domínio.
3. **Implementação real** no mesmo contexto. `HttpClient` com timeout definido; erro do serviço vira um resultado que o handler sabe tratar; nenhum dado pessoal no log.
4. **Implementação falsa** para desenvolvimento e teste, sem efeito fora do processo.
5. **Registro**: a real quando a configuração está presente, a falsa quando não está. **Em produção, a variável é obrigatória**: sem ela a aplicação não sobe. Nunca caia na falsa em produção em silêncio.
6. **Variáveis**: acrescente ao `.env.example`, com comentário, e à documentação de deploy. Guarde o valor local do jeito que o ADR de configuração decidiu.
7. **Webhook**, se o serviço chama de volta: valide a assinatura, trate a mesma notificação recebida duas vezes e responda rápido.
8. **Testes de integração**: o fluxo com a implementação falsa e a inicialização em produção sem a variável, que deve falhar.
9. **Documentação**: como conseguir as credenciais (README ou runbook) e a skill `dominio-<contexto>`.
10. **Diagrama do sistema**: o serviço entra como sistema externo (skill `diagrama`).
11. `Scripts/portao.sh` e commit: `feat({contexto}): integra {serviço}`.
