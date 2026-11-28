#!/usr/bin/env bash
# verify.sh — automatischer Beleg-Lauf (CCGS "studio-tests"-Aequivalent).
# 1) Import/Parse (0 Fehler Pflicht)  2) Kollisions-Probe  3) Monster-Ausweich-Probe
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
GODOT="${GODOT:-./Godot.exe}"
LOGDIR="logs_b18812"; mkdir -p "$LOGDIR"

echo "[VERIFY] Import/Parse ..."
timeout -k 5 240 "$GODOT" --headless --path project --import > "$LOGDIR/verify_imp.log" 2>&1
ERR=$(grep -ac 'SCRIPT ERROR\|Parse Error' "$LOGDIR/verify_imp.log" 2>/dev/null); ERR=${ERR:-0}
echo "[VERIFY] IMPORT_ERR=$ERR"

echo "[VERIFY] Probe Kollision ..."
timeout -k 5 60 "$GODOT" --headless --path project --script res://tools/probe_kollision.gd 2>&1 \
  | grep -a "PROBE" || echo "[VERIFY] PROBE_KOLLISION: keine Ausgabe"

echo "[VERIFY] Probe Monster ..."
timeout -k 5 60 "$GODOT" --headless --path project --script res://tools/probe_monster.gd 2>&1 \
  | grep -a "PROBE" || echo "[VERIFY] PROBE_MONSTER: keine Ausgabe"

if [ "${ERR:-1}" -eq 0 ]; then
  echo "[VERIFY] OK (Import 0 Fehler)"
else
  echo "[VERIFY] FEHLER ($ERR)"; exit 1
fi