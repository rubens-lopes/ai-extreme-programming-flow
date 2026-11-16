#!/usr/bin/env bash
# .build v3.0.0 · templates/hooks/limpar-worktrees.sh
#
# SessionEnd: remove as worktrees de .claude/worktrees/ que não guardam mais
# nada. Uma worktree só sai quando está sem alteração pendente, a branch dela
# já está contida na branch base e nenhuma outra sessão a travou.
# Nunca usa --force: na dúvida, o git recusa e a worktree fica.
#
# BASE_WORKTREES escolhe a branch base (padrão: staging; sem ela, main).
# DRY_RUN=1 só lista o que seria removido.
entrada=$(cat 2>/dev/null)
motivo=$(jq -r '.reason // empty' <<<"$entrada" 2>/dev/null)
atual=$(git rev-parse --path-format=absolute --show-toplevel 2>/dev/null)

# A raiz vem do lugar do script, não do diretório atual: quando a sessão
# começou dentro de uma worktree, ela pode já ter sido apagada a esta altura.
comum=$(git -C "$(dirname "$0")" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
raiz=$(dirname "$comum")

base=${BASE_WORKTREES:-staging}
git -C "$raiz" rev-parse -q --verify "refs/heads/$base" >/dev/null || base=main
git -C "$raiz" rev-parse -q --verify "refs/heads/$base" >/dev/null || exit 0
log="$comum/limpeza-worktrees.log"

# A worktree da própria sessão só entra na limpeza quando a sessão acaba de
# fato. Num /clear a sessão continua viva dentro dela.
case "$motivo" in prompt_input_exit|logout) poupar="" ;; *) poupar="$atual" ;; esac

avaliar() {
  local caminho=$1 branch=$2 travada=$3
  [[ "$caminho" == "$raiz/.claude/worktrees/"* ]] || return
  [ -n "$branch" ] && [ -z "$travada" ] || return
  [ "$caminho" != "$poupar" ] || return
  [ -z "$(git -C "$caminho" status --porcelain 2>/dev/null)" ] || return
  git -C "$raiz" merge-base --is-ancestor "$branch" "$base" 2>/dev/null || return
  if [ -n "$DRY_RUN" ]; then echo "removeria: $caminho [$branch]"; return; fi
  if git -C "$raiz" worktree remove "$caminho" 2>>"$log"; then
    git -C "$raiz" branch -d "$branch" >>"$log" 2>&1
    echo "$(date -Is) removida: $caminho [$branch]" >>"$log"
  fi
}

caminho="" branch="" travada=""
while IFS= read -r linha; do
  case "$linha" in
    "worktree "*) caminho=${linha#worktree } ;;
    "branch refs/heads/"*) branch=${linha#branch refs/heads/} ;;
    locked*) travada=1 ;;
    "") avaliar "$caminho" "$branch" "$travada"; caminho="" branch="" travada="" ;;
  esac
done < <(git -C "$raiz" worktree list --porcelain; echo)
exit 0
