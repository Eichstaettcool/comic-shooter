#!/usr/bin/env bash
# verify.sh — automatischer Beleg-Lauf (CCGS "studio-tests"-Aequivalent).
# 1) Import/Parse  2) Kollisions-Probe  3) Monster-Ausweich-Probe
# 4) Monster-Drift-Probe (B196-3)
# v1.96 (B196-5): Alle Proben zaehlen JETZT als Gate. Vorher wurden sie nur
# gedruckt und am Ende ausschliesslich IMPORT_ERR geprueft — dadurch erschien
# "[VERIFY] OK" trotz "AUSWEICHT=FAIL" im selben Lauf.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
GODOT="${GODOT:-./Godot.exe}"
LOGDIR="logs_b18812"; mkdir -p "$LOGDIR"
PROBE_FAIL=0

echo "[VERIFY] Import/Parse ..."
timeout -k 5 240 "$GODOT" --headless --path project --import > "$LOGDIR/verify_imp.log" 2>&1
ERR=$(grep -ac 'SCRIPT ERROR\|Parse Error' "$LOGDIR/verify_imp.log" 2>/dev/null); ERR=${ERR:-0}
echo "[VERIFY] IMPORT_ERR=$ERR"

echo "[VERIFY] Probe Kollision ..."
PK=$(timeout -k 5 60 "$GODOT" --headless --path project --script res://tools/probe_kollision.gd 2>&1 | grep -a "PROBE")
[ -z "$PK" ] && PK="[VERIFY] PROBE_KOLLISION: keine Ausgabe"
echo "$PK"
echo "$PK" | grep -aq "BLOCKIERT=PASS" || PROBE_FAIL=$((PROBE_FAIL + 1))

echo "[VERIFY] Probe Monster ..."
PM=$(timeout -k 5 60 "$GODOT" --headless --path project --script res://tools/probe_monster.gd 2>&1 | grep -a "PROBE")
[ -z "$PM" ] && PM="[VERIFY] PROBE_MONSTER: keine Ausgabe"
echo "$PM"
echo "$PM" | grep -aq "AUSWEICHT=PASS" || PROBE_FAIL=$((PROBE_FAIL + 1))

echo "[VERIFY] Probe Monster-Drift (B196-3) ..."
PD=$(timeout -k 5 60 "$GODOT" --headless --path project --script res://tools/probe_monster_drift.gd 2>&1 | grep -a "PROBE")
[ -z "$PD" ] && PD="[VERIFY] PROBE_DRIFT: keine Ausgabe"
echo "$PD"
echo "$PD" | grep -aq -- "-> OK" || PROBE_FAIL=$((PROBE_FAIL + 1))

echo "[VERIFY] PROBE_FAIL=$PROBE_FAIL"
if [ "${ERR:-1}" -eq 0 ] && [ "$PROBE_FAIL" -eq 0 ]; then
  echo "[VERIFY] OK (Import 0 Fehler, alle Proben PASS)"
else
  echo "[VERIFY] FEHLER (IMPORT_ERR=${ERR:-1} PROBE_FAIL=$PROBE_FAIL)"; exit 1
fi