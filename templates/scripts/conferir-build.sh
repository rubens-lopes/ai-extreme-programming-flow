#!/usr/bin/env bash
# .build v3.0.2 · templates/scripts/conferir-build.sh
#
# Lista as cópias do .build que ficaram para trás.
#
# Todo arquivo copiado do .build traz, nas primeiras linhas, o cabeçalho
#   .build v<versão> · <caminho de origem>
# em que a versão é a do .build em que a origem mudou pela última vez. Este
# script lê o mesmo cabeçalho na origem, no commit em que o submódulo está
# fixado, e acusa as cópias cuja versão é diferente.
#
# A origem é lida dos objetos git do submódulo, não da pasta .build: numa
# worktree a pasta vem vazia. O git guarda o clone do submódulo por worktree
# (.git/worktrees/<nome>/modules/), então o script procura primeiro o da
# worktree atual e depois o do checkout principal, e usa o que tiver o commit
# fixado.
#
# Uso: Scripts/conferir-build.sh [--silencioso]
# Saída: 0 = em dia, ou não deu para conferir; 1 = há cópia defasada.
set -euo pipefail

silencioso=""
[ "${1:-}" = "--silencioso" ] && silencioso=1
dizer() { [ -n "$silencioso" ] || echo "$@"; }

raiz="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$raiz"

fixado="$(git ls-tree HEAD .build 2>/dev/null | awk '$2 == "commit" { print $3 }')"
if [ -z "$fixado" ]; then
  dizer "O .build não é submódulo deste projeto. Nada a conferir."
  exit 0
fi

nome="$(git config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null \
  | awk '$2 == ".build" { sub(/^submodule\./, "", $1); sub(/\.path$/, "", $1); print $1 }')"
origem=""
for dir in "$(git rev-parse --path-format=absolute --git-dir)" \
           "$(git rev-parse --path-format=absolute --git-common-dir)"; do
  if git --git-dir="$dir/modules/${nome:-.build}" cat-file -e "$fixado^{commit}" 2>/dev/null; then
    origem="$dir/modules/${nome:-.build}"
    break
  fi
done
if [ -z "$origem" ]; then
  dizer "O commit fixado do .build não está disponível. Rode git submodule update --init nesta worktree ou no checkout principal."
  exit 0
fi

cabecalho='\.build v[0-9]+\.[0-9]+\.[0-9]+ · [^ "]+'
defasadas=0
conferidas=0

while IFS=: read -r arquivo linha texto; do
  [ "$linha" -le 12 ] || continue
  [[ "$texto" =~ \.build\ v([0-9]+\.[0-9]+\.[0-9]+)\ ·\ ([^ \"]+) ]] || continue
  copia="${BASH_REMATCH[1]}"
  caminho="${BASH_REMATCH[2]}"
  conferidas=$((conferidas + 1))

  if ! git --git-dir="$origem" cat-file -e "$fixado:$caminho" 2>/dev/null; then
    echo "$arquivo: a origem $caminho não existe mais no .build fixado (removida ou renomeada)."
    defasadas=$((defasadas + 1))
    continue
  fi
  # sed lê a entrada inteira: com head, o git show de um arquivo grande morre
  # por SIGPIPE e o pipefail derruba o script.
  atual="$(git --git-dir="$origem" show "$fixado:$caminho" | sed -n '1,12p' \
    | { grep -oE "$cabecalho" || true; } | sed -n -E '1s/^\.build v([0-9.]+) .*/\1/p')"
  if [ -n "$atual" ] && [ "$atual" != "$copia" ]; then
    echo "$arquivo: copiado na v$copia; a origem $caminho está na v$atual."
    echo "    git --git-dir=\"$origem\" diff v$copia $fixado -- $caminho"
    defasadas=$((defasadas + 1))
  fi
done < <(git grep -n -I -E "$cabecalho" -- . ':!.build' || true)

if [ "$defasadas" -gt 0 ]; then
  echo "$defasadas cópia(s) defasada(s). Traga as mudanças preservando as adaptações do projeto e atualize o cabeçalho."
  exit 1
fi
dizer "$conferidas cópia(s) do .build em dia."
