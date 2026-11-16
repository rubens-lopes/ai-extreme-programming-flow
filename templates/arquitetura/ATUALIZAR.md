<!-- .build v3.0.0 · templates/arquitetura/ATUALIZAR.md -->
# Atualizar o archify

O archify é instalado numa versão fixa, a do `archify.lock` desta pasta. A atualização nunca é automática e nunca é feita no meio de outra tarefa.

## Quando atualizar

Só por motivo: correção de um defeito que atinge o projeto, correção de segurança ou um recurso de que um diagrama precisa. Versão nova sem um desses motivos fica para depois.

O repositório do `.build` tem um workflow semanal que compara o lock com a última release do archify e mantém uma única issue aberta com a versão nova e o link das notas. O aviso de versão nova que o próprio archify mostra fica desligado por `ARCHIFY_UPDATE_CHECK_DISABLED=1`.

## Onde atualizar

A fonte do lock é o `.build`. A versão muda lá primeiro e chega ao projeto pela atualização do submódulo.

## No `.build`

1. Leia as notas de todas as releases entre a versão do lock e a nova. Procure mudança no formato do JSON, nas chaves do catálogo e na linha de comando.
2. Pegue os três valores da versão nova:
   ```bash
   TAG=v<versão>
   COMMIT=$(gh api repos/tt-a1i/archify/commits/$TAG --jq .sha)
   URL=https://raw.githubusercontent.com/tt-a1i/archify/$COMMIT/archify.zip
   curl -fsSL -o /tmp/archify.zip "$URL" && sha256sum /tmp/archify.zip
   ```
3. Atualize `templates/arquitetura/archify.lock` com versão, tag, commit, URL e sha256.
4. Instale numa pasta à parte e confira o catálogo pt-BR contra o inglês da versão nova:
   ```bash
   ARCHIFY_LOCK=templates/arquitetura/archify.lock \
     templates/scripts/instalar-archify.sh --destino /tmp/archify-novo
   jq -n --slurpfile en /tmp/archify-novo/locales/en.json \
         --slurpfile pt templates/arquitetura/catalogo.pt-BR.json \
     '{faltam: [$en[0] | keys[] | select(. as $k | $pt[0] | has($k) | not)],
       sobram: [$pt[0] | keys[] | select(startswith("_") | not) | select(. as $k | $en[0] | has($k) | not)]}'
   ```
   Traduza as chaves que faltam, mantendo os `{marcadores}` iguais aos do inglês, e apague as que sobram.
5. Renderize o diagrama de exemplo com a versão nova:
   ```bash
   templates/scripts/renderizar-diagramas.sh --origem templates/arquitetura \
     --archify /tmp/archify-novo --saida /tmp/saida
   ```
6. Atualize a versão no cabeçalho dos arquivos alterados e no `VERSION`, registre no `HISTORY.md` e feche a issue de versão nova no PR.

## No projeto

Um PR só, com tudo:

1. Avance o submódulo `.build` e rode `Scripts/conferir-build.sh`. Ele lista `archify.lock`, o catálogo e os scripts que mudaram.
2. Traga as cópias listadas para `docs/arquitetura/` e `Scripts/`.
3. `Scripts/instalar-archify.sh` na sua máquina. A instalação anterior fica em `~/.claude/skills/archify.anterior`.
4. `Scripts/renderizar-diagramas.sh`: todos os diagramas validam e renderizam. Abra cada HTML e compare com o anterior.
5. Se o projeto renderiza os diagramas no build de uma imagem, o CI e o deploy de `staging` mostram a seção com a versão nova antes da release.

Quem mais trabalha no projeto roda `Scripts/instalar-archify.sh` depois do merge. Até lá, o hook de início de sessão avisa que a versão instalada não bate com o lock.

## Voltar atrás

Reverta o PR e rode `Scripts/instalar-archify.sh` de novo: ele instala o que o lock disser.

## Sobre o catálogo pt-BR

`catalogo.pt-BR.json` traduz a interface do visualizador (botões, legenda, mensagens). Ele partiu do exemplo `pt` distribuído com o archify e foi completado no `.build`; não passou por revisão linha a linha. Erro de tradução se corrige no `.build`.
