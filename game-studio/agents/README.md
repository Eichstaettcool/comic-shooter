# agents/ — Unteragenten (je 1 Brief)

Jeder Agent = 1 Brief mit Route, Grenzen, prüfbarem Abgabe-Griff. Kein Kind schließt
einen Couch-/Netcode-Block selbst ab; Verdrahtung + Abnahme macht der Kopf.

| Agent | Route | Zweck |
|---|---|---|
| `decider.md` ("Jeff") | deep | **Entscheider/Arbiter**: eine Entscheidung mit Begründung bei Konflikt/unklarer Richtung |
| `architect.md` | deep | Architektur, Root-Cause, Trade-offs, Fix-Plan mit Datei/Zeile |
| `netcode.md` | code | MP/ENET/Kollision nach exakter Vorschrift |
| `ui.md` | ui | HUD/Overlays nach Pixel-Maß |
| `ux.md` | ux | Bildschirmaufbau/Labels/Flows nach Schema |
| `visual.md` | visual | Screenshots/Kontaktblätter gegen Prüfliste |
| `audio.md` | audio | SFX/Mixer, Pegel messen |
| `art.md` | visual/general | Sprite-/Asset-Erzeugung (qwen-image), Prüfung |
| `qa.md` | fast | Belege sammeln, belegt/unbestätigt trennen |
| `general.md` | general | unabhängiges Konzept/Recherche |

## Reihenfolge bei Uneinigkeit
Worker streiten → **decider (Jeff)** entscheidet EINE Richtung + Begründung → Kopf setzt um.
Kein „beide Optionen offen lassen". Kein Spawn als Alibi.

## Parallelität
Jeder nicht-triviale Auftrag → eigenes Worktree: `game-studio/scripts/worktree.sh new <name>`
(Branch `sub/<name>`). Nie zwei Agenten an derselben Datei. Merge nur durch Kopf nach `verify.sh`.