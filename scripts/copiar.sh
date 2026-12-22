#!/usr/bin/env bash
# Copia do .build para o projeto tudo o que o projeto passa a versionar.
#
# Uso, na raiz do projeto:
#   .build/scripts/copiar.sh <nucleo|fatias|camadas>            copia o que ainda não existe
#   .build/scripts/copiar.sh <nucleo|fatias|camadas> --forcar   sobrescreve o que já existe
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
  nucleo|fatias|camadas) ;;
  *) echo "Uso: .build/scripts/copiar.sh <nucleo|fatias|camadas> [--forcar]" >&2; exit 2 ;;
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

instalar_skill() {  # instalar_skill <caminho no .build> <nome da skill>
  local nome="$2"
  copiar_pasta "$1" ".agents/skills/$nome"
  mkdir -p "$destino/.claude/skills"
  local link="$destino/.claude/skills/$nome"
  if [ -L "$link" ] || [ -e "$link" ]; then
    if [ -n "$forcar" ]; then
      rm -rf "$link"
      ln -s "../../.agents/skills/$nome" "$link"
      echo "  linkado  .claude/skills/$nome -> ../../.agents/skills/$nome"
    else
      echo "  mantido  .claude/skills/$nome"
    fi
  else
    ln -s "../../.agents/skills/$nome" "$link"
    echo "  linkado  .claude/skills/$nome -> ../../.agents/skills/$nome"
  fi
}

echo "Fluxo e perfil ($perfil)"
copiar fluxo.md docs/fluxo.md
if [ "$perfil" != "nucleo" ]; then
  copiar "perfis/$perfil/README.md" docs/perfil/README.md
  copiar perfis/dotnet-comum/README.md docs/perfil/dotnet.md
  for doc in ef-core testes wolverine; do copiar "perfis/dotnet-comum/$doc.md" "docs/perfil/$doc.md"; done
  copiar perfis/dotnet-comum/Directory.Build.props Directory.Build.props
  copiar perfis/dotnet-comum/.editorconfig .editorconfig
fi

echo "Skills (.agents/skills + symlinks em .claude/skills)"
if [ "$perfil" = "nucleo" ]; then
  for skill in backlog entrega novo-adr; do
    instalar_skill "templates/skills/$skill" "$skill"
  done
else
  for dir in "$origem"/templates/skills/*; do
    [ -d "$dir" ] || continue
    skill="$(basename "$dir")"
    instalar_skill "templates/skills/$skill" "$skill"
  done
  for dir in "$origem/perfis/$perfil/skills"/*; do
    [ -d "$dir" ] || continue
    skill="$(basename "$dir")"
    instalar_skill "perfis/$perfil/skills/$skill" "$skill"
  done
  instalar_skill templates/dominio/glossario glossario
fi

echo "Hooks, workflows e scripts"
for hook in exigir-worktree limpar-worktrees aviso-inicio-sessao; do
  copiar "templates/hooks/$hook.sh" ".claude/hooks/$hook.sh"
done
if [ -e "$destino/.claude/settings.json" ]; then
  echo "  mantido  .claude/settings.json (junte à mão os blocos env e hooks de .build/templates/hooks/settings.exemplo.json)"
else
  copiar templates/hooks/settings.exemplo.json .claude/settings.json
fi
if [ -e "$destino/.agents/hooks.json" ]; then
  echo "  mantido  .agents/hooks.json (junte à mão os hooks de .build/templates/hooks/hooks.antigravity.exemplo.json)"
else
  copiar templates/hooks/hooks.antigravity.exemplo.json .agents/hooks.json
fi

if [ "$perfil" = "nucleo" ]; then
  copiar templates/workflows/portao-de-pr.yml .github/workflows/portao-de-pr.yml
  copiar templates/scripts/conferir-build.sh Scripts/conferir-build.sh
  copiar templates/scripts/portao.sh Scripts/portao.sh
else
  copiar_pasta templates/workflows .github/workflows
  copiar_pasta templates/scripts Scripts
fi

echo "ADR e arquivos da raiz"
copiar templates/adr/ADR-MODELO.md docs/adr/ADR-MODELO.md
if [ "$perfil" != "nucleo" ]; then
  copiar_pasta templates/arquitetura docs/arquitetura
  copiar templates/.env.example .env.example
fi
copiar templates/AGENTS.md AGENTS.md
copiar templates/CLAUDE.md CLAUDE.md
copiar templates/.gitignore .gitignore

if [ "$perfil" = "nucleo" ]; then
  cat <<'FIM'

Falta fazer à mão (perfil nucleo):
  1. Preencher AGENTS.md e ajustar os blocos ADAPTE de Scripts/portao.sh,
     .github/workflows/portao-de-pr.yml e da skill entrega.
  2. Adicionar o workflow de CI da sua stack (.github/workflows/ci.yml).
  3. No GitHub: só merge commit, auto-merge, apagar branch mesclada e ruleset
     "Branch permanente" (ou "Branches permanentes") com os jobs exigidos pelo
     nome.
FIM
else
  cat <<'FIM'

Falta fazer à mão:
  1. Preencher AGENTS.md e a skill glossario; ajustar os blocos ADAPTE de
     Scripts/portao.sh, Scripts/e2e.sh, .github/workflows/status-project.yml
     e da skill entrega.
  2. Criar uma skill de domínio por contexto, a partir de
     .build/templates/dominio/contexto/.
  3. Scripts/instalar-archify.sh, e depois Scripts/renderizar-diagramas.sh.
  4. No GitHub: só merge commit, auto-merge, apagar branch mesclada, Actions
     pode criar PR, ruleset "Branches permanentes" com os jobs exigidos pelo
     nome, e o segredo PROJECT_TOKEN.
FIM
fi
