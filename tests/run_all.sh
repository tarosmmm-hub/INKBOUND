#!/usr/bin/env bash
# Ejecuta todas las comprobaciones automáticas de INKBOUND.
# Uso: tests/run_all.sh   (requiere `godot` 4.8 en el PATH)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"

echo "== Importando recursos"
"$GODOT" --headless --path . --import > /tmp/inkbound_import.log 2>&1
if grep -E '^[[:space:]]*(SCRIPT ERROR:|ERROR:|Parse Error:)' /tmp/inkbound_import.log; then exit 1; fi

echo "== Compilando scripts"
"$GODOT" --headless --path . --script res://tests/check_scripts.gd 2>&1 | tee /tmp/inkbound_check.log | tail -1

echo "== Pruebas"
"$GODOT" --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd 2>&1 | tee /tmp/inkbound_tests.log | grep -E "ok |FALLO|Results"
grep -Eq '^Results: [1-9][0-9]* passed, 0 failed' /tmp/inkbound_tests.log
if grep -E 'SCRIPT ERROR' /tmp/inkbound_tests.log; then exit 1; fi

echo "== Partida de humo (bot, 90 s simulados)"
"$GODOT" --headless --path . --fixed-fps 60 -- --qa-bot --seed=1 --seconds=90 > /tmp/inkbound_smoke.log 2>&1
grep "QA bot" /tmp/inkbound_smoke.log
if grep -E 'SCRIPT ERROR' /tmp/inkbound_smoke.log; then exit 1; fi
echo "== Partida de humo con todos los objetos (bot, 60 s simulados)"
"$GODOT" --headless --path . --fixed-fps 60 -- --qa-bot --seed=3 --seconds=60 --all-items > /tmp/inkbound_smoke_items.log 2>&1
grep "QA bot: fin" /tmp/inkbound_smoke_items.log
if grep -E 'SCRIPT ERROR' /tmp/inkbound_smoke_items.log; then exit 1; fi
echo "Todo correcto."
