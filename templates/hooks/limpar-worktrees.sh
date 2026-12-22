#!/usr/bin/env bash
# .build v3.2.0 · templates/hooks/limpar-worktrees.sh
#
# SessionEnd, em três passos:
#   1. git fetch, com limite de tempo, para comparar com a origem atualizada.
#   2. Põe o checkout principal na ponta da origin/<base>, em HEAD destacado,
#      e atualiza o submódulo .build. Só quando ele está limpo, já está em
#      HEAD destacado e nenhuma outra sessão do Claude está aberta nele.
#   3. Remove as worktrees de .claude/worktrees/ e .worktrees/ que não guardam
#      mais nada: sem alteração pendente, branch contida na origin/<base> e
#      sem trava.
# Nunca usa --force: na dúvida, o git recusa e nada muda.
#
# BASE_WORKTREES escolhe a branch base (padrão: staging; sem ela, main).
# DRY_RUN=1 só lista o que faria, sem buscar nem mudar nada.
# O que o hook fez ou deixou de fazer fica em .git/limpeza-worktrees.log.
entrada=$(cat 2>/dev/null)
motivo=$(jq -r '.reason // empty' <<<"$entrada" 2>/dev/null)
sessao=$(jq -r '.session_id // empty' <<<"$entrada" 2>/dev/null)
atual=$(git rev-parse --path-format=absolute --show-toplevel 2>/dev/null)

# A raiz vem do lugar do script, não do diretório atual: quando a sessão
# começou dentro de uma worktree, ela pode já ter sido apagada a esta altura.
comum=$(git -C "$(dirname "$0")" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
raiz=$(dirname "$comum")
log="$comum/limpeza-worktrees.log"
registrar() { echo "$(date -Is) $*" >>"$log"; }

# Sem rede, sem chave carregada ou sem credencial, o fetch falha logo em vez
# de pedir senha; o resto segue com o que já estava na origem local.
if [ -z "$DRY_RUN" ]; then
  limite=""; command -v timeout >/dev/null && limite="timeout 8"
  GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND=${GIT_SSH_COMMAND:-ssh -o BatchMode=yes -o ConnectTimeout=5} \
    $limite git -C "$raiz" fetch -q origin 2>>"$log" || registrar "fetch falhou; usando a origem local"
fi

base=origin/${BASE_WORKTREES:-staging}
git -C "$raiz" rev-parse -q --verify "refs/remotes/$base" >/dev/null || base=origin/main
git -C "$raiz" rev-parse -q --verify "refs/remotes/$base" >/dev/null || exit 0

# A worktree da própria sessão só entra na limpeza quando a sessão acaba de
# fato. Num /clear a sessão continua viva dentro dela.
case "$motivo" in prompt_input_exit|logout) poupar="" ;; *) poupar="$atual" ;; esac

# Outra sessão do Claude com o diretório no checkout principal (fora de
# .claude/worktrees/ e .worktrees/). O Claude Code guarda o pid e o diretório
# de cada sessão aberta em <config>/sessions/<pid>.json. Sem essa pasta não dá
# para saber, e o hook trata como se houvesse.
outra_sessao_no_principal() {
  local pasta=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/sessions arquivo pid id dir
  [ -d "$pasta" ] || return 0
  for arquivo in "$pasta"/*.json; do
    [ -e "$arquivo" ] || continue
    IFS=$'\t' read -r pid id dir < <(jq -r '[.pid, .sessionId, .cwd] | @tsv' "$arquivo" 2>/dev/null)
    [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null || continue
    [ "$id" != "$sessao" ] || continue
    case "$dir/" in
      "$raiz/.claude/worktrees/"*|"$raiz/.worktrees/"*) ;;
      "$raiz/"*) return 0 ;;
    esac
  done
  return 1
}

atualizar_principal() {
  local alvo nome pendente
  alvo=$(git -C "$raiz" rev-parse "$base") || return
  [ "$(git -C "$raiz" rev-parse HEAD)" != "$alvo" ] || return
  if git -C "$raiz" symbolic-ref -q HEAD >/dev/null; then
    registrar "checkout principal não atualizado: está numa branch"; return
  fi
  if [ "$poupar" = "$raiz" ]; then return; fi
  if [ -n "$(git -C "$raiz" status --porcelain --ignore-submodules=all)" ]; then
    registrar "checkout principal não atualizado: há alteração pendente"; return
  fi
  if outra_sessao_no_principal; then
    registrar "checkout principal não atualizado: outra sessão aberta nele"; return
  fi
  # O git sobrescreve sem avisar o arquivo ignorado que passa a ser
  # versionado no commit de destino. Se algum já existe no disco, o hook para.
  while IFS= read -r nome; do
    if [ -e "$raiz/$nome" ]; then pendente=$nome; break; fi
  done < <(git -C "$raiz" diff --name-only --no-renames --diff-filter=A HEAD "$alvo")
  if [ -n "$pendente" ]; then
    registrar "checkout principal não atualizado: $pendente existe e passaria a ser versionado"; return
  fi
  if [ -n "$DRY_RUN" ]; then echo "atualizaria o checkout principal para $base"; return; fi
  if git -C "$raiz" switch -q --detach "$alvo" 2>>"$log"; then
    registrar "checkout principal em $base (${alvo:0:7})"
    if [ -f "$raiz/.gitmodules" ] && git -C "$raiz" config -f .gitmodules --get submodule..build.path >/dev/null; then
      git -C "$raiz" submodule update -q .build 2>>"$log" || registrar "submodule update do .build falhou"
    fi
  fi
}

avaliar() {
  local caminho=$1 branch=$2 travada=$3
  [[ "$caminho" == "$raiz/.claude/worktrees/"* || "$caminho" == "$raiz/.worktrees/"* ]] || return
  [ -n "$branch" ] && [ -z "$travada" ] || return
  [ "$caminho" != "$poupar" ] || return
  [ -z "$(git -C "$caminho" status --porcelain 2>/dev/null)" ] || return
  git -C "$raiz" merge-base --is-ancestor "$branch" "$base" 2>/dev/null || return
  if [ -n "$DRY_RUN" ]; then echo "removeria: $caminho [$branch]"; return; fi
  if git -C "$raiz" worktree remove "$caminho" 2>>"$log"; then
    # A branch já está contida na origem, mas o -d compara com o upstream
    # ou com o HEAD do checkout principal; se recusar, ela fica.
    git -C "$raiz" branch -d "$branch" >>"$log" 2>&1
    registrar "removida: $caminho [$branch]"
  fi
}

atualizar_principal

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
