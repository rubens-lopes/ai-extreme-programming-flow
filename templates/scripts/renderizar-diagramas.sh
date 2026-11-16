#!/usr/bin/env bash
# .build v3.0.0 · templates/scripts/renderizar-diagramas.sh
#
# Valida os diagramas de docs/arquitetura e gera o HTML de cada um, sem agente.
# Cada <nome>.<tipo>.json vira <nome>.html. O catálogo catalogo.pt-BR.json é
# juntado em meta.translations na hora, para não se repetir em cada diagrama.
#
# Uso:
#   Scripts/renderizar-diagramas.sh                  valida e gera em docs/arquitetura/.saida
#   Scripts/renderizar-diagramas.sh --so-validar     só valida
#   Scripts/renderizar-diagramas.sh --origem <pasta> --saida <pasta> --archify <pasta>
#
# Os três caminhos servem ao build da imagem e ao CI, onde não há ~/.claude.
set -euo pipefail

origem="" saida="" so_validar=""
archify="${ARCHIFY_DESTINO:-$HOME/.claude/skills/archify}"
while [ $# -gt 0 ]; do
  case "$1" in
    --so-validar) so_validar=1 ;;
    --origem) origem="$2"; shift ;;
    --saida) saida="$2"; shift ;;
    --archify) archify="$2"; shift ;;
    *) echo "Parâmetro desconhecido: $1" >&2; exit 2 ;;
  esac
  shift
done

if [ -z "$origem" ]; then
  raiz="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
  origem="$raiz/docs/arquitetura"
fi
origem="$(cd "$origem" && pwd)"
[ -n "$saida" ] || saida="$origem/.saida"
cli="$archify/bin/archify.mjs"
[ -f "$cli" ] || { echo "archify não encontrado em $archify. Rode Scripts/instalar-archify.sh." >&2; exit 2; }
command -v node >/dev/null || { echo "Falta o Node.js." >&2; exit 2; }

# O archify consulta a rede atrás de versão nova; a versão aqui é a do lock.
export ARCHIFY_UPDATE_CHECK_DISABLED=1

tipos="architecture workflow sequence dataflow lifecycle erd class tree timeline waterfall"
catalogo="$origem/catalogo.pt-BR.json"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

total=0
for arquivo in "$origem"/*.json; do
  [ -e "$arquivo" ] || continue
  base="$(basename "$arquivo" .json)"
  tipo="${base##*.}"
  nome="${base%.*}"
  case " $tipos " in *" $tipo "*) ;; *) continue ;; esac
  total=$((total + 1))

  # Junta o catálogo quando o diagrama está no idioma dele. O que o diagrama
  # traz em meta.translations tem prioridade.
  node -e '
    const fs = require("fs");
    const [entrada, catalogo, destino] = process.argv.slice(1);
    const doc = JSON.parse(fs.readFileSync(entrada, "utf8"));
    if (fs.existsSync(catalogo) && doc.meta && doc.meta.locale === "pt-BR") {
      const t = JSON.parse(fs.readFileSync(catalogo, "utf8"));
      for (const chave of Object.keys(t)) if (chave.startsWith("_")) delete t[chave];
      doc.meta.translations = { ...t, ...(doc.meta.translations || {}) };
    }
    fs.writeFileSync(destino, JSON.stringify(doc));
  ' "$arquivo" "$catalogo" "$tmp/$base.json"

  if [ -n "$so_validar" ]; then
    (cd "$tmp" && node "$cli" validate "$tipo" "$base.json") || { echo "Inválido: $arquivo" >&2; exit 1; }
  else
    (cd "$tmp" && node "$cli" deliver "$tipo" "$base.json" "$nome.html" >/dev/null) || { echo "Falhou: $arquivo" >&2; exit 1; }
    mkdir -p "$saida"
    cp "$tmp/$nome.html" "$saida/$nome.html"
    echo "$saida/$nome.html"
  fi
done

[ "$total" -gt 0 ] || { echo "Nenhum diagrama (<nome>.<tipo>.json) em $origem." >&2; exit 1; }
[ -z "$so_validar" ] || echo "$total diagrama(s) válido(s)."
