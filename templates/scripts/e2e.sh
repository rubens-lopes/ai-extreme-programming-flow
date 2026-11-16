#!/usr/bin/env bash
# .build v3.0.0 · templates/scripts/e2e.sh
#
# Roda a suíte E2E num projeto do compose próprio desta worktree.
#
# O docker-compose.e2e.yml fixa um nome de projeto, que é o do CI. Localmente,
# duas sessões em worktrees diferentes com o mesmo nome recriam os contêineres
# uma da outra. Por isso o projeto leva o nome do repositório e o da pasta da
# worktree, e é derrubado com os volumes ao sair.
#
# Uso: Scripts/e2e.sh [parâmetros extras do `docker compose up`]
set -euo pipefail

limpar() { tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_\n-' '-'; }

raiz="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
comum="$(git -C "$raiz" rev-parse --path-format=absolute --git-common-dir)"
repositorio="$(basename "$(dirname "$comum")" | limpar)"
pasta="$(basename "$raiz" | limpar)"
projeto="${repositorio}-e2e-${pasta}"
compose=(docker compose -p "$projeto" -f "$raiz/docker-compose.e2e.yml")

encerrar() { "${compose[@]}" down -v --remove-orphans >/dev/null 2>&1 || true; }
trap encerrar EXIT

# ADAPTE: serviço do compose que roda os testes e pasta dos resultados.
servico="e2e"
mkdir -p "$raiz/e2e-results"

echo "Projeto do compose: $projeto"
"${compose[@]}" up --build --exit-code-from "$servico" "$@"
