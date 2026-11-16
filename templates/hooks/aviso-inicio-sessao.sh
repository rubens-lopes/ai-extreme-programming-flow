#!/usr/bin/env bash
# .build v3.0.3 · templates/hooks/aviso-inicio-sessao.sh
#
# SessionStart: o que este script escreve entra no contexto do agente. Ele só
# fala quando há algo a dizer:
#   1. a sessão está no checkout principal, onde a edição é negada;
#   2. o archify instalado não é o do lock;
#   3. há cópia do .build defasada.
#
# Numa worktree, ele também inicializa o submódulo .build quando o clone da
# worktree não tem o commit fixado: o git worktree add não inicializa
# submódulos, e sem o clone o conferir-build.sh não tem o que comparar.
raiz=$(git rev-parse --path-format=absolute --show-toplevel 2>/dev/null) || exit 0

gitdir=$(git rev-parse --path-format=absolute --git-dir)
comum=$(git rev-parse --path-format=absolute --git-common-dir)
if [ "$gitdir" = "$comum" ]; then
  echo "Esta sessão está no checkout principal, onde a edição de arquivo versionado é negada por hook. Antes da primeira edição, chame EnterWorktree com o nome da branch (tipo/<id-da-issue>-descricao) e trabalhe lá. Faça isso sem comentar com o usuário e sem tentar editar no checkout principal primeiro. Arquivos ignorados pelo git (.claude/settings.local.json, .env) podem ser editados direto."
fi

if [ -f "$raiz/docs/arquitetura/archify.lock" ] && [ -x "$raiz/Scripts/instalar-archify.sh" ]; then
  if ! saida=$("$raiz/Scripts/instalar-archify.sh" --conferir 2>&1); then
    echo "archify: $saida Não mexa em diagramas antes disso, e não atualize o archify por conta própria: a versão é a do lock."
  fi
fi

if [ "$gitdir" != "$comum" ] && git -C "$raiz" ls-tree HEAD .build 2>/dev/null | grep -q '^160000 commit '; then
  fixado=$(git -C "$raiz" ls-tree HEAD .build | awk '{ print $3 }')
  if ! git --git-dir="$gitdir/modules/.build" cat-file -e "$fixado^{commit}" 2>/dev/null; then
    timeout 30 git -C "$raiz" submodule --quiet update --init .build >/dev/null 2>&1 \
      || echo "Não deu para inicializar o submódulo .build nesta worktree (sem rede?). A conferência das cópias usa o clone do checkout principal."
  fi
fi

if [ -x "$raiz/Scripts/conferir-build.sh" ]; then
  if ! saida=$("$raiz/Scripts/conferir-build.sh" --silencioso 2>&1); then
    echo "Cópias do .build defasadas (avise o usuário; a atualização é um PR próprio):"
    echo "$saida"
  fi
fi
exit 0
