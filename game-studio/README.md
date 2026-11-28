# game-studio/ — Adaptierte "Game Studio"-Architektur (Hermes + Godot)

Vorbild: Donchitos/Claude-Code-Game-Studios (Rigor, System-Overrides, Gate-Check,
Handover, Verification-Driven). **Aber Claude-Code-frei**, auf unsere Architektur
(Hermes + Godot, comic-shooter) gemappt. Kein zweites Agent-System.

## Was bleibt die "eine Quelle der Wahrheit" (root)
- `project.yaml` — Rigor, system_overrides (netcode/couch = full), testing.strict, DoD.
- `WORKFLOW.md` — der Loop (ein Fehler → belegen → nächster).
- `COUCH_GATE.md` — messbare Couch-Abnahme (Status je Punkt).
- `NUTZER_FEHLER_HANDOFF.md` — alle vom Nutzer bemängelten Fehler + Status.
- `templates/HANDOVER.md` — Handover-Card-Format.

`game-studio/` **dupliziert das nicht**, sondern organisiert die Rollen/Gates/Stories drumherum.

## Mapping CCGS → unser Setup
| CCGS | Hier |
|---|---|
| 49 Agents / 75 Skills (Claude Code) | `agents/manifest.yaml` → Hermes-Delegations-Routen (fast/code/ui/ux/visual/deep/general) + `comic-shooter-workflow`-Skill |
| Hooks / Permissions | Keine Claude-Hooks. Ersatz: `arbeitsweise-vince`-Regeln + `gates/` + `scripts/verify.sh` |
| project.yaml | root `project.yaml` |
| /prototype → brief | `brief/game-brief.md` |
| /create-stories, /dev-story | `stories/backlog.md` + `stories/story-template.md` |
| /gate-check | `gates/gate-check.md` |
| Handover-Card | `gates/handover.md` (= templates/HANDOVER.md) |
| studio-tests | `scripts/verify.sh` (Import + Proben, PASS/FAIL) |
| docs/engine-reference | `docs/engine-reference/godot/` |

## Ordner
- `agents/` — Rollen manifest + Kurz-Briefs (was darf, was nicht, Route).
- `gates/` — Gate-Check, Handover, Definition of Done/Status.
- `brief/` — 1-Seiten-Brief des Spiels.
- `stories/` — Backlog (u.a. aus NUTZER_FEHLER_HANDOFF) + Template.
- `docs/engine-reference/godot/` — Projekt-Fakten (Pfade, Diag-Modi, Ports, Fallen).
- `scripts/` — `verify.sh` (automatischer Beleg-Lauf).

## Arbeitsweise in Kurzform
1. Story aus `stories/backlog.md` nehmen (eine!).
2. Bauen (Debug-Logzeile `[MODUL][AKTION]`).
3. `scripts/verify.sh` + Abnahme am sichtbaren Spiel/Handy → Beleg.
4. Status in `COUCH_GATE.md`/Backlog, Handover-Card schreiben, **erst dann** nächste.

## Parallele Arbeit (Worktrees) — ohne Kollision
Jedes Unter-Agent bekommt **eigenen git-Worktree + Branch**, arbeitet isoliert, der Kopf
prüft (`diff` + `verify.sh`) und merged. Kein Kind fasst main an, keine zwei Kinder an
derselben Datei.

```
bash game-studio/scripts/worktree.sh new   <name>   # ../comic-shooter-wt/<name>, branch sub/<name>
bash game-studio/scripts/worktree.sh list
bash game-studio/scripts/worktree.sh rm    <name>
bash game-studio/scripts/worktree.sh merge <name>   # NUR nach Kopf-Prüfung
```
- **Godot:** jeder Worktree hat eigenen `.godot`-Cache → `Godot.exe --headless --path project --import` dort. Tests **seriell** (eine Godot-Instanz, sonst Ports/Anzeige-Konflikt).
- **Ein Kind = ein Artefakt.** Nie zwei Kinder an `game_manager.gd`/`ui_manager.gd`/`project.yaml`.
- **Kopf mergt** nach `git diff main --stat` + `verify.sh` grün.