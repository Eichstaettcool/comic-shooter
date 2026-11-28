# WORKFLOW — comic-shooter

Professionelle Arbeitsweise, Hermes-nativ. Adaptiert von "Claude Code Game Studios"
(Rigor, System-Overrides, Gate-Check, Handover-Card, Verification-Driven) — ohne
Claude-Code. Gilt zusätzlich zu `SOUL.md` / Skill `arbeitsweise-vince`.

## 1. Der Loop (immer nur EIN Schritt)
1. **Next-Step benennen** — genau ein Punkt, messbar formuliert. Kein Bündel.
2. **Bauen** — minimal-invasiv, mit Debug-Logzeile (`[MODUL][AKTION] …`).
3. **Gate-Check** — Abnahme per Beleg (Abschnitt 3). Ohne Beleg = nicht fertig.
4. **Handover-Card** — Status je Punkt: GEBAUT / FEHLT / KAPUTT / NICHT-GEPRÜFT.
5. **Erst dann** der nächste Punkt.

Regel gegen Thrashen: **nie zwei Baustellen gleichzeitig**. Erst wenn ein Punkt mit
Beleg grün ist, den nächsten aufmachen. (Lehre aus der Couch-Schleife.)

## 2. Prozess-Tiefe (`project.yaml`)
- `modes.rigor`: minimal | standard | full (Standard hier: `standard`).
- `system_overrides`: `netcode` und `couch` = **full** → dort immer volle Nachweise.
- `testing.strict.network = block`: Netcode-Punkt ohne Log/Messung bleibt offen.

## 3. Gate-Check — was zählt als Beleg
Ein Punkt ist **fertig**, wenn EIN prüfbarer Griff existiert:
- **Log-Zitat** mit Zahlen (z. B. `[MP][WAND] nachbau eintraege=366`), oder
- **Messwert** (Simulation/Probe, z. B. Kollisions-Probe `BLOCKIERT=PASS`), oder
- **Screenshot** am **sichtbaren** Spiel (nicht headless) + Sichtprüfung.
Zusätzlich: Punkt in der Gate-Liste (`COUCH_GATE.md` bzw. `BUGLISTE.md`) auf `[x]`
mit Beleg-Verweis.

## 4. Handover-Card (Pflicht am Ende jedes Blocks)
Siehe `templates/HANDOVER.md`. Trennregel:
- **belegt** = Log/Messung/Screenshot vorhanden,
- **unbestätigt** = Code-Änderung ohne Live-Beleg,
- endet mit: **„Noch nicht von einer Person gespielt"**, solange der Nutzer es
  nicht selbst im Spiel bestätigt hat.

## 5. Abnahme am echten Spiel
- Immer **sichtbares Fenster** (`./Godot.exe --path project --resolution 1600x900`),
  kein Headless-Host für Nutzer-Tests.
- Lokal beweisbar (headless/Probe) **vor** dem Handy-Test: Spawn, Kollision, Logik.
- Handy-Test nur mit passender Client-Version (APK == Code-Stand).

## 6. Bekannte Infrastruktur-Fallen (sparen Zeit)
- **Bind-IP**: Host darf nicht an VPN (`10.5.0.2`) binden — WLAN-IP erzwingen
  (`COMIC_BIND_IP=<wlan-ip>`); echte WLAN-IP via `ipconfig`.
- **Doppel-Verbindung**: Handy nie mehrfach beitreten lassen (kein Host-Neustart
  während es verbunden ist) — sonst 2 Slots/Phantom-Spieler.
- **adb**: fällt sporadisch aus → `adb reconnect`; USB-Debug-Freigabe am Handy.
- **Test-Client bootet ~19 s** (Textur-Prewarm) — Wartezeiten entsprechend setzen.

## 7. Verweis auf bestehende Strukturen
- Roadmap/Plan: `SPEC_V188.md`, `PLAN_V188.md`, `PLAN_COUCH_LOBBY_TEAM.md`
- Fehler: `BUGLISTE.md`
- Couch-Abnahme: `COUCH_GATE.md`