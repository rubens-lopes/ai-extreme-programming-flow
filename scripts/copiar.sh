#!/usr/bin/env bash
# Copia do .build para o projeto tudo o que o projeto passa a versionar.
#
# Uso, na raiz do projeto:
#   .build/scripts/copiar.sh <fatias|camadas>            copia o que ainda não existe
#   .build/scripts/copiar.sh <fatias|camadas> --forcar   sobrescreve o que já existe
#
# Arquivo que já existe no projeto é mantido: a cópia do projeto pode ter
# adaptações. Para atualizar uma cópia, use Scripts/conferir-build.sh, que diz
# quais ficaram para trás, e traga as mudanças à mão.
set -euo pipefail

origem="$(cd "$(dirname "$0")/.." && pwd)"
destino="$(pwd)"
perfil="${1:-}"
forcar=""
[ "${2:-}" = "--forcar" ] && forcar=1

case "$perfil" in
  fatias|camadas) ;;
  *) echo "Uso: .build/scripts/copiar.sh <fatias|camadas> [--forcar]" >&2; exit 2 ;;
esac
if [ "$destino" = "$origem" ] || [ ! -e "$destino/.git" ]; then
  echo "Rode na raiz do projeto que consome o .build." >&2
  exit 2
fi

copiar() {  # copiar <arquivo no .build> <arquivo no projeto>
  local de="$origem/$1" para="$destino/$2"
  if [ -e "$para" ] && [ -z "$forcar" ]; then
    echo "  mantido  $2"
    return
  fi
  mkdir -p "$(dirname "$para")"
  cp -p "$de" "$para"
  echo "  copiado  $2"
}

copiar_pasta() {  # copiar_pasta <pasta no .build> <pasta no projeto>
  local arquivo
  while IFS= read -r arquivo; do
    copiar "$1/$arquivo" "$2/$arquivo"
  done < <(cd "$origem/$1" && find . -type f | sed 's|^\./||' | sort)
}

echo "Fluxo e perfil ($perfil)"
copiar fluxo.md docs/fluxo.md
copiar "perfis/$perfil/README.md" docs/perfil/README.md
copiar perfis/dotnet-comum/README.md docs/perfil/dotnet.md
for doc in ef-core testes wolverine; do copiar "perfis/dotnet-comum/$doc.md" "docs/perfil/$doc.md"; done
copiar perfis/dotnet-comum/Directory.Build.props Directory.Build.props
copiar perfis/dotnet-comum/.editorconfig .editorconfig

echo "Skills"
copiar_pasta templates/skills .claude/skills
copiar_pasta "perfis/$perfil/skills" .claude/skills
copiar templates/dominio/glossario/SKILL.md .claude/skills/glossario/SKILL.md

echo "Hooks, workflows e scripts"
for hook in exigir-worktree limpar-worktrees aviso-inicio-sessao; do
  copiar "templates/hooks/$hook.sh" ".claude/hooks/$hook.sh"
done
if [ -e "$destino/.claude/settings.json" ]; then
  echo "  mantido  .claude/settings.json (junte à mão os blocos env e hooks de .build/templates/hooks/settings.exemplo.json)"
else
  copiar templates/hooks/settings.exemplo.json .claude/settings.json
fi
copiar_pasta templates/workflows .github/workflows
copiar_pasta templates/scripts Scripts

echo "ADR, diagramas e arquivos da raiz"
copiar templates/adr/ADR-MODELO.md docs/adr/ADR-MODELO.md
copiar_pasta templates/arquitetura docs/arquitetura
copiar templates/CLAUDE.md CLAUDE.md
copiar templates/.env.example .env.example
copiar templates/.gitignore .gitignore

cat <<'FIM'

Falta fazer à mão:
  1. Preencher CLAUDE.md e a skill glossario; ajustar os blocos ADAPTE de
     Scripts/portao.sh, Scripts/e2e.sh, .github/workflows/status-project.yml
     e da skill entrega.
  2. Criar uma skill de domínio por contexto, a partir de
     .build/templates/dominio/contexto/.
  3. Scripts/instalar-archify.sh, e depois Scripts/renderizar-diagramas.sh.
  4. No GitHub: só merge commit, auto-merge, apagar branch mesclada, Actions
     pode criar PR, ruleset "Branches permanentes" com os jobs exigidos pelo
     nome, e o segredo PROJECT_TOKEN.
FIM
