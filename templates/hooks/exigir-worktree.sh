#!/usr/bin/env bash
# .build v3.2.0 · templates/hooks/exigir-worktree.sh
#
# PreToolUse (Claude Code: Edit|Write|NotebookEdit; Antigravity: write_file|edit_file):
# nega a edição de arquivo versionado no checkout principal deste repositório.
# O trabalho acontece numa git worktree, e o checkout principal fica limpo para
# as outras sessões.
#
# Passam sem bloqueio:
#   - arquivos dentro de uma worktree;
#   - arquivos ignorados pelo git (settings.local.json, .env): só existem no
#     checkout principal, não há worktree onde editá-los;
#   - arquivos de fora deste repositório.
entrada=""
[ ! -t 0 ] && entrada=$(cat 2>/dev/null || true)
[ -z "$entrada" ] && exit 0

antigravity=0
if jq -e 'has("toolCall")' <<<"$entrada" >/dev/null 2>&1; then
  antigravity=1
  f=$(jq -r '.toolCall.args.Path // empty' <<<"$entrada" 2>/dev/null)
else
  f=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$entrada" 2>/dev/null)
fi
[ -z "$f" ] && exit 0

d=$(dirname "$f")
while [ ! -d "$d" ]; do d=$(dirname "$d"); done

gitdir=$(git -C "$d" rev-parse --path-format=absolute --git-dir 2>/dev/null) || exit 0
comum=$(git -C "$d" rev-parse --path-format=absolute --git-common-dir)
[ "$gitdir" = "$comum" ] || exit 0

# Só este repositório: o arquivo precisa estar no mesmo repositório do hook.
meu=$(git -C "$(dirname "$0")" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
[ "$comum" = "$meu" ] || exit 0

git -C "$d" check-ignore -q "$f" && exit 0

if [ "$antigravity" -eq 1 ]; then
  jq -n --arg f "$f" '{decision: "deny",
    reason: ("Edição bloqueada: " + $f + " está no checkout principal. Crie ou entre numa git worktree em .worktrees/ (branch tipo/<id-da-issue>-descricao) e refaça a edição dentro da worktree.")}'
else
  jq -n --arg f "$f" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny",
    permissionDecisionReason: ("Edição bloqueada: " + $f + " está no checkout principal. Chame a ferramenta EnterWorktree com o nome da branch (tipo/<id-da-issue>-descricao) e refaça a edição dentro da worktree.")}}'
fi
