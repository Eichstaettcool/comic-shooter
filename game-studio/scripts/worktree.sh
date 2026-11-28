#!/usr/bin/env bash
# worktree.sh — parallele Subagenten ohne Kollision.
# Jedes Kind arbeitet in einem eigenen git-WORKTREE + Branch (sub/<name>).
# Der KOPF prueft (diff + verify.sh) und merged. Kinder committen NICHT auf main.
#
# Aufruf:
#   bash game-studio/scripts/worktree.sh new  <name>   -> Worktree + branch sub/<name>
#   bash game-studio/scripts/worktree.sh list
#   bash game-studio/scripts/worktree.sh rm   <name>
#   bash game-studio/scripts/worktree.sh merge <name>  (NUR nach Kopf-Pruefung)
set -euo pipefail
CMD="${1:-}"; NAME="${2:-}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -W)"
BASE="${WT_BASE:-$(cd "$ROOT/.." && pwd -W)/comic-shooter-wt}"
mkdir -p "$BASE"

case "$CMD" in
  new)
    [ -n "$NAME" ] || { echo "[WT] Name fehlt"; exit 2; }
    git -C "$ROOT" worktree add "$BASE/$NAME" -b "sub/$NAME"
    echo "[WT] neu: $BASE/$NAME  branch=sub/$NAME"
    echo "[WT] WICHTIG Godot: eigener .godot-Cache. Einmal importieren:"
    echo "     (cd \"$BASE/$NAME/project\" && \"$ROOT/Godot.exe\" --headless --import)"
    echo "[WT] Kind arbeitet NUR hier. Kein main-Commit, keine fremden Dateien."
    ;;
  list)
    git -C "$ROOT" worktree list
    ;;
  rm)
    [ -n "$NAME" ] || { echo "[WT] Name fehlt"; exit 2; }
    git -C "$ROOT" worktree remove "$BASE/$NAME" --force
    git -C "$ROOT" branch -D "sub/$NAME" >/dev/null 2>&1 || true
    echo "[WT] entfernt: $NAME"
    ;;
  merge)
    [ -n "$NAME" ] || { echo "[WT] Name fehlt"; exit 2; }
    echo "[WT] PRUEFUNG vor Merge (Kopf):"
    git -C "$BASE/$NAME" diff main --stat || true
    echo "[WT] verify.sh im Worktree laufen lassen, dann committed mergen."
    git -C "$ROOT" merge --no-ff "sub/$NAME" -m "merge sub/$NAME (geprueft)"
    git -C "$ROOT" worktree remove "$BASE/$NAME" --force
    echo "[WT] gemerged + Worktree entfernt: $NAME"
    ;;
  *)
    echo "Usage: $0 {new|list|rm|merge} <name>"; exit 1;;
esac