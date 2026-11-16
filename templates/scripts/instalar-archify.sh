#!/usr/bin/env bash
# .build v3.0.0 · templates/scripts/instalar-archify.sh
#
# Instala o archify exatamente na versão fixada em docs/arquitetura/archify.lock.
# Baixa o zip do commit fixado, confere o sha256 e só então troca a instalação.
#
# Uso:
#   Scripts/instalar-archify.sh                    instala em ~/.claude/skills/archify
#   Scripts/instalar-archify.sh --destino <pasta>  instala em outra pasta (imagem Docker, CI)
#   Scripts/instalar-archify.sh --conferir         só compara a instalação com o lock
#
# Variáveis: ARCHIFY_LOCK (caminho do lock), ARCHIFY_DESTINO (pasta de instalação).
# Saída de --conferir: 0 = igual ao lock; 1 = diferente ou não instalado.
set -euo pipefail

destino="${ARCHIFY_DESTINO:-$HOME/.claude/skills/archify}"
conferir=""
while [ $# -gt 0 ]; do
  case "$1" in
    --conferir) conferir=1 ;;
    --destino) destino="$2"; shift ;;
    *) echo "Parâmetro desconhecido: $1" >&2; exit 2 ;;
  esac
  shift
done

lock="${ARCHIFY_LOCK:-}"
if [ -z "$lock" ]; then
  raiz="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
  lock="$raiz/docs/arquitetura/archify.lock"
fi
[ -f "$lock" ] || { echo "Lock não encontrado: $lock" >&2; exit 2; }

ler() { sed -n "s/^$1=//p" "$lock" | head -1; }
versao="$(ler ARCHIFY_VERSAO)"
commit="$(ler ARCHIFY_COMMIT)"
url="$(ler ARCHIFY_ZIP_URL)"
sha="$(ler ARCHIFY_ZIP_SHA256)"
for campo in versao commit url sha; do
  [ -n "${!campo}" ] || { echo "Campo ausente no lock: $campo" >&2; exit 2; }
done

marca="$destino/.archify-lock"
instalado=""
if [ -f "$marca" ]; then instalado="$(sed -n 's/^ARCHIFY_COMMIT=//p' "$marca" | head -1)"; fi

if [ -n "$conferir" ]; then
  if [ "$instalado" = "$commit" ]; then
    echo "archify $versao instalado em $destino, igual ao lock."
    exit 0
  fi
  if [ -d "$destino" ]; then
    echo "O archify em $destino não veio deste lock (esperado: $versao, commit ${commit:0:7}). Rode Scripts/instalar-archify.sh."
  else
    echo "O archify não está instalado em $destino. Rode Scripts/instalar-archify.sh."
  fi
  exit 1
fi

if [ "$instalado" = "$commit" ]; then
  echo "archify $versao já está instalado em $destino."
  exit 0
fi

for comando in curl unzip; do
  command -v "$comando" >/dev/null || { echo "Falta o comando: $comando" >&2; exit 2; }
done
if command -v sha256sum >/dev/null; then somar() { sha256sum "$1" | cut -d' ' -f1; }
else somar() { shasum -a 256 "$1" | cut -d' ' -f1; }
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Baixando o archify $versao (commit ${commit:0:7})..."
curl -fsSL --retry 3 -o "$tmp/archify.zip" "$url"

obtido="$(somar "$tmp/archify.zip")"
if [ "$obtido" != "$sha" ]; then
  echo "sha256 não confere. Nada foi instalado." >&2
  echo "  esperado: $sha" >&2
  echo "  obtido:   $obtido" >&2
  exit 1
fi

unzip -q "$tmp/archify.zip" -d "$tmp/extraido"
pacote="$tmp/extraido/archify"
[ -f "$pacote/bin/archify.mjs" ] || { echo "O zip não tem archify/bin/archify.mjs." >&2; exit 1; }
if ! grep -q "\"version\": *\"$versao\"" "$pacote/skill-release.json"; then
  echo "A versão dentro do zip não é $versao. Nada foi instalado." >&2
  exit 1
fi

{
  echo "ARCHIFY_VERSAO=$versao"
  echo "ARCHIFY_COMMIT=$commit"
  echo "ARCHIFY_ZIP_SHA256=$sha"
} > "$pacote/.archify-lock"

mkdir -p "$(dirname "$destino")"
if [ -e "$destino" ]; then
  rm -rf "$destino.anterior"
  mv "$destino" "$destino.anterior"
  echo "Instalação anterior guardada em $destino.anterior"
fi
mv "$pacote" "$destino"

echo "archify $versao instalado em $destino."
echo "Para ele não consultar a rede atrás de versão nova, defina ARCHIFY_UPDATE_CHECK_DISABLED=1"
echo "(no bloco env de .claude/settings.json; os scripts do projeto já definem)."
