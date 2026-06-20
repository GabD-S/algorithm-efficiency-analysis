#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v spim >/dev/null 2>&1; then
  echo "spim nao encontrado."
  echo "Instale com:"
  echo "  sudo apt-get update"
  echo "  sudo apt-get install -y spim"
  exit 1
fi

echo
echo "=== EXECUTANDO SWITCH DISPATCH ==="
spim -file "$ROOT_DIR/mips_spim/switch_dispatch_spim.asm"

echo
echo "=== EXECUTANDO DIRECT THREADED DISPATCH ==="
spim -file "$ROOT_DIR/mips_spim/threaded_dispatch_spim.asm"
