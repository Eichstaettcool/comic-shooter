# netcode.md — MP / ENET / Kollision

**Route:** code (exakte Vorschrift: Datei, eindeutiger Anker, Zieltext, Testbefehl).

## Wann
Änderungen an `mp_net.gd`, `mp_transport.gd`, `player_controller.gd`, `monster_ai.gd`,
`map_kollision.gd`, `monster_puppet.gd`, Spawn/Kollision/Eingabe.

## Was
- Nur nach exakter Anweisung ändern (Anker-Assert `count==1`).
- Import-Check + passende Probe laufen lassen.
- Im eigenen Worktree (`sub/<name>`).

## Darf nicht
- Eigene Umbauten außerhalb der Liste.
- Zwei Baustellen gleichzeitig.
- `game_manager.gd`/`ui_manager.gd`/`project.yaml` anfassen (bleibt Kopf).

## Abgabe
Geänderte Dateien (Pfad) + Log-Zitat mit Zahl (`[MP][SERVER] input …`, Probe `PASS`) +
Import 0 Fehler. Kein „fertig" ohne Beleg.