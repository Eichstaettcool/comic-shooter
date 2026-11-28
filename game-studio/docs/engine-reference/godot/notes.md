# docs/engine-reference/godot/notes.md — Projekt-Fakten & Fallen

## Pfade & Tools
- Projekt: `./Godot.exe --path project`
- Import/Parse-Check: `./Godot.exe --headless --path project --import`
- Android-Tools: `C:/Users/vince/AppData/Local/Android/Sdk/build-tools/36.1.0/` + `platform-tools/adb.exe`
- Gerät: motorola edge 60 pro (ZY22LJ67W7), 2712×1220 quer, `com.vince.comicshooter`.

## Netz
- ENET Port 7777, Discovery UDP 7778, Lobby `P_LOBBY=7`, Test-Ports 7802–7822.
- Bind MUSS WLAN-IP sein (nicht VPN 10.5.x / WSL 172.x / VBox 192.168.56.x).
  Override: `COMIC_BIND_IP=<wlan>`.
- Diag-Env: `COMIC_LANTEST` (lobbyui/lobbylogic/lobbysync/couch186), `COMIC_MPROLLE`,
  `COMIC_ENET_PORT`, `COMIC_MPPORT`, `COMIC_ROLE`.

## Fallen (aus der Praxis)
- **Native git + MSYS-Pfade:** `git -C /c/...` schlägt fehl („not a git repository").
  In Skripten native Pfade via `pwd -W` (→ `C:/...`) an git geben. Siehe `worktree.sh`.
- **Worktrees:** jeder Worktree hat eigenen `.godot`-Cache → dort einmal importieren.
  Tests/Godot **seriell** (eine Instanz; Ports/Anzeige kollidieren).
- **adb:** fällt periodisch aus („no devices"/„unauthorized") → `adb kill-server`/`start-server`,
  `adb reconnect`; Handy muss USB-Debug-Freigabe bestätigen.
- **Bind-IP:** automatische Wahl band früher an VPN → falsche IP. Override nutzen.
- **`grep -c` + `|| echo 0`:** verdoppelt „0" bei 0 Treffern (Exit 1). Lieber ohne `|| echo`.
- **Headless ≠ sichtbar:** Nutzer-Abnahme nur am sichtbaren Spiel; kein Headless-Host.
- **EOL:** manche Dateien CRLF (BUGLISTE.md), config LF. Edits EOL-treu.

## Marker (Logs)
`[NET][IP]`, `[TRANSPORT][SRV] bind=`, `[MP][SERVER] hello|input|WAND nachbau`,
`[MP][FEUER]`, `[TEST][MON_DMG|PLR_DMG]`, `[KERN][NEUSTART]`, `[COUCH][KAM]`,
`[WASSER][WAND]`, `[LOBBY][SET|READY|LOS]`, `SCRIPT ERROR`, `Parse Error`.