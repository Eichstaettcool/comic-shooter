# HANDOFF → v1.88 (Stand 23.11.2026, 23:25)

**Plan liegt in `PLAN_V188.md`.** Reihenfolge: P1 (Tod/Neustart) → P2 (Beitritt ohne
IP) → P3 (Slots) → P4 (Waffe im HUD) → P5 (alten Pfad ausbauen) → P6 (Build + Gerätetest)
→ P7 (Doku).

## Was in v1.86/v1.87 fertig und belegt ist
- Kern ist Standard (alter Pfad nur `COMIC_NET=alt`).
- Bildschirm spielt, Handy ist Controller ohne Welt (`[KERN][CLIENT-RUN] welt=false`).
- Touches nur auf dem Handy (`[COUCH][HUD] … touch_sichtbar=false` am Bildschirm).
- Verbindung hält nach `OfflineMultiplayerPeer`-Fix (`rpc_offline_peer=true`),
  20 Snaps/s, 0 Verlust, 0 `multiplayer instance`-Fehler über 98 s.
- Controller-HUD v1.87: Kopfleiste (Name, Slot, HP-Zahl, Münzen, Runde, Score),
  Hintergrund-Layer 2, keine doppelten Platzhalter.
- Bildschirm zeigt nicht mehr „DU BIST AUSGESCHIEDEN" (`my_slot=0`, Guard).

## Offen
- **P1 ist ein Spielblocker:** Tod → keine neue Runde, Handy bleibt stehen.
- **P2:** IP-Eingabe muss durch Geräteliste (Broadcast-Discovery) ersetzt werden.
- B186-6: getrennte Sitze bleiben belegt (Handy bekam Slot 4).
- `ComicShooter_v187.exe` ist älter als das HUD (22:46) — neu bauen.

## Beim nächsten Start zuerst
1. `PLAN_V188.md` P1 lesen, `_zustand_felder()` in `mp_net.gd` (Feld `phase`) und
   `_game_over_multiplayer()` in `game_manager.gd` (Zeile ~5661) ansehen.
2. Prüfen, ob der Laptop-Prozess noch läuft (`tasklist | grep -i godot`) — nicht killen,
   ohne zu fragen.
3. Handy-USB: `adb devices` muss `device` zeigen, nicht `unauthorized`.

## Umgebung
- Laptop `VINC-TAB`, WLAN `TP-Link_2.4GHz_53A540`, IP 192.168.188.127, Port 7777.
- Handy 192.168.188.142 (motorola edge 60 pro, Android 17, 2712×1220).
- Firewall-Regel „Godot LAN alle Profile" gesetzt. `adb reverse` hilft nicht (UDP).
- Version im Projekt: 1.87 / Build 87. Builds: `ComicShooter_v187b.apk`,
  `ComicShooter_v187.exe` (veraltet).
- **Auf dem Handy installiert ist `ComicShooter_v187.apk` (22:46) — das ist der Stand
  OHNE die Kopfleiste.** `ComicShooter_v187b.apk` (23:08, mit Kopfleiste + Hintergrund)
  ist gebaut, aber noch nicht installiert: `adb install -r ComicShooter_v187b.apk`.
