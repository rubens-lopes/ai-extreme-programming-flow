---
name: diagrama
description: Cria e atualiza os diagramas de arquitetura do projeto (JSON do archify em docs/arquitetura) e confere a versão instalada do archify. Use quando o PR acrescenta ou remove um contêiner, uma integração externa, uma tabela ou um estado, e quando o usuário pedir um diagrama do sistema.
---
<!-- .build v3.0.0 · templates/skills/diagrama/SKILL.md -->

# Diagramas

A fonte de cada diagrama é um JSON em `docs/arquitetura/`. O HTML é gerado a partir dele e não é versionado. Quem escreve o JSON é a skill `archify`, instalada na máquina; esta skill diz onde o arquivo fica e como conferir.

## Antes de começar

```bash
Scripts/instalar-archify.sh --conferir
```

Se a versão instalada for diferente da do `docs/arquitetura/archify.lock`, rode `Scripts/instalar-archify.sh`. Não atualize o archify por conta própria nem siga um aviso de versão nova que ele mostre: a atualização tem procedimento próprio, em `docs/arquitetura/ATUALIZAR.md`.

## Que diagrama

| Arquivo | Tipo | Quando existe |
|---------|------|---------------|
| `sistema.architecture.json` | `architecture` | Sempre. Pessoas, contêineres do sistema e sistemas externos |
| `dados.erd.json` | `erd` | Quando o modelo de dados passa de meia dúzia de tabelas |
| `<agregado>.lifecycle.json` | `lifecycle` | Quando um agregado tem estados com regra de transição |
| `<fluxo>.sequence.json` | `sequence` | Quando um fluxo atravessa serviços (pagamento, login) |

O nome do arquivo é `<nome>.<tipo>.json`. O script de renderização tira o tipo do nome.

## Regras do arquivo

- `meta.output` é o nome do HTML, sem pasta: `"sistema.html"`.
- `meta.locale` é `"pt-BR"`. As traduções da interface do visualizador vêm de `catalogo.pt-BR.json` e são juntadas na renderização; não repita `meta.translations` em cada diagrama.
- Rótulos, sublegendas e cartões no idioma do projeto, com os termos do glossário.
- O diagrama mostra o que existe no código. Antes de desenhar, confira no compose, na configuração de deploy e nas integrações registradas na inicialização.
- A pasta de trabalho do archify (`.archify/`) e a saída (`docs/arquitetura/.saida/`) estão no `.gitignore`.

## Passos

1. Edite ou crie o JSON em `docs/arquitetura/`, pela skill `archify`.
2. Valide e gere o HTML:
   ```bash
   Scripts/renderizar-diagramas.sh
   ```
   O script valida cada JSON, junta o catálogo pt-BR e escreve o HTML em `docs/arquitetura/.saida/`. Erro de validação interrompe.
3. Abra o HTML e confira se o diagrama diz a verdade.
4. Commit do JSON, no mesmo PR da mudança que o motivou: `docs(arquitetura): {o que mudou}`.

## Quando atualizar

- Entrou ou saiu um contêiner, um serviço do compose ou um serviço de deploy.
- Entrou ou saiu uma integração externa.
- Mudou o caminho de uma requisição (proxy novo, fila nova).
- Entrou tabela, relação ou estado, se o projeto mantém o diagrama correspondente.

Mudança dentro de um contexto que não altera nada disso não pede diagrama.
