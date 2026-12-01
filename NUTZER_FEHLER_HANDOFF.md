# NUTZER_FEHLER_HANDOFF — Couch-Multiplayer

**Zweck:** Ehrliche, vollständige Liste aller vom Nutzer bemängelten Fehler +
belegter Status. Handoff für ein neues Modell. Kein Schönreden.
**Stand:** v1.95 (Code) / APK v1.95 auf Handy installiert.
**Arbeitsweise (verbindlich):** siehe `WORKFLOW.md`, `COUCH_GATE.md`, `project.yaml`, Skill `comic-shooter-workflow`.
**Grundregel:** EIN Fehler pro Runde → bauen → **Beleg** (Log-Zitat/Messwert/Screenshot) → nächster.
Ohne Beleg gilt NICHTS als behoben. „0 SCRIPT ERROR" ist KEIN Beweis, dass das Spiel spielbar ist.

## Status-Legende
- `[BELEGT]`  belegt behoben (Log/Messung/Screenshot vorhanden)
- `[UNBEST]`  Code geändert, aber nicht am echten Spiel/Handy bestätigt
- `[OFFEN]`   Ursache noch nicht gefunden/behoben
- `[KAPUTT]`  reproduzierbar defekt

> **Ehrlicher Gesamtbefund:** Viele Einzelfixes sind isoliert belegt (Proben/Logs),
> **aber die Couch-Runde ist im echten Spiel unbrauchbar** (Neustart-Schleife durch
> Tod-Loop, Eingabe kommt als 0). Genau DAS ist der Kern, den es zu lösen gilt —
> nicht weitere Einzelpatches.

---

## PRIORITÄT 1 — Showstopper (Spiel unbrauchbar)
### U1  Runde startet im Sekundentakt neu  `[UNBEST]` (lokal behoben, Handy offen)
- User: „ganz viele fehler", „das spiel so unbrauchbar".
- **Ursache v1.96 belegt** (`logs_b18812/host_v195b.log`): Solo-Couch = genau 1 Sitz
  (`players=[2]`, `near=false revive=0.0/5.0 partner=[2]`). `gm_downed._tick_downed`
  findet keinen stehenden Partner → `alle_liegen=true` bei JEDEM Tod →
  `[KERN][OVER]` (Z.1046/1514/2089) → `phase=over` → Overkarte
  (`MOUSE_FILTER_STOP`, Touch=0) → `NEUE RUNDE` → `[KERN][NEUSTART] ... runde=1`
  (6 Zeilen: 1058/1059/1360/1627/1628/1929). 3 Tode / 2 Neustarts, Runde bleibt 1.
  **Kein Button-Bug**, sondern die 2-Spieler-Revive-Mechanik bei 1 Spieler.
- **Fix** (`gm_downed.gd`): bei `mp_aktiv() && players.size() <= 1` automatischer
  Revive statt OVER. Beleg 2-Prozess-Lauf: `[KERN][SOLO][REVIVE] ... hp=3`,
  0x OVER, 0x NEUSTART, `phase=fight zustand=2`, 0 SCRIPT ERROR
  (`logs_b18812/solo196_srv.log` / `_cli.log`); A/B ohne Fix `PASS=false`.
  - **Geraete-Test 28.11. (belegt):** Handy `ZY22LJ67W7`, WLAN `192.168.10.181/24`,
    Host im sichtbaren Fenster (`bind=192.168.10.124`). Verbindung
    `[MP][SERVER] hello peer=1 slot=2`, `[LOBBY][START] countdown handys=1 bereit=1`,
    `[KERN][START] figur slot=2 angelegt`, `snaps/s=20 verlust=0`.
    `[KERN][NEUSTART]=0`, `[KERN][OVER]=0`, `[WAVE][RESET]=0`, `SCRIPT ERROR=0`.
    Der Neustart-Loop ist am echten Setup gestoppt.
  - **Stand 28.11. nach lokalen Fixes (ohne Handy):**
    - B196-3 (Positionsdrift) behoben: `drift7=176.83 -> 0.00 px / 60 Ticks`,
      2-Prozess-Lauf `korrekturen=2 drift=13 verlust=0` (vorher `1192/2446`).
    - B196-2 (Revive-Kaskade) behoben: genau **1** Solo-Revive pro Runde,
      danach normales Run-Ende. Beleg `logs_b18812/b196_2_diag.log`
      `GESAMT PASS=true`, `logs_b18812/gesamt_srv.log`: 1x
      `[KERN][SOLO][REVIVE]`, 0x OVER, 0x NEUSTART, 0 SCRIPT ERROR.
    - B196-4 war eine **Fehldiagnose**: Messung `[MP][SCHUSS] ... d=12.0` px
      (8x) — der Schuss startet an der Figur. Die roten Kugeln im Screenshot
      waren Monster-Projektile; „Sichtbarer schiesst nicht" war ein
      Folge-Symptom des Drifts. Kein Schein-Fix gesetzt.
    - B196-5 (verify.sh wertete Proben nicht als Gate) behoben.
    - `verify.sh`: `IMPORT_ERR=0 PROBE_FAIL=0 [VERIFY] OK`.
    - **Offen:** Re-Test am echten Handy + sichtbaren Fenster und S2
      Touch-Pfad. Handy ist ausgesteckt. Siehe `BUGLISTE.md`,
      `SPEC_B196_3_POSITION.md`, `game-studio/gates/HANDOVER_ALLE_196.md`.
- Beleg: `[KERN][NEUSTART] anfrage slot=2`, `[KERN][NEUSTART] grund=handy quelle=handy … runde=1`
  (6× in einem Lauf). Abwechselnd mit `[MP][SERVER] input slot=2 move=(0.00,0.00) tasten=0`.
- Verdacht-Kette: Spieler steht (Eingabe 0, s. U2) → Monster töten ihn → Handy zeigt
  „OVER" (handy_hud „NEUE RUNDE") → Neustart → wieder tot → Schleife.
- Auslöser im Code: `gm_mp_events._on_handy_neustart()` (Z.202) ← Signal
  `handy_hud.neustart_gewuenscht` (handy_hud Z.274, Button „NEUE RUNDE") ← Anzeige
  via `handy_hud.setze_phase("over")` (Z.492).
- Nächster Schritt: Ursache des Todes-Loops finden (warum stirbt der Handy-Spieler sofort?),
  DANN entscheiden ob Tod→Over→Restart der richtige Flow ist. NICHT den Button „fixen".

### U2  Handy sendet keine Bewegung/Feuer (Eingabe = 0)  `[OFFEN]` — Beweis im Log vorhanden
- **v1.96 belegt:** Im `fight`-Zustand liefert Touch sehr wohl `≠0`:
  `host_v195b.log` Z.1042 `[MP][SERVER] input slot=2 move=(0.79,0.62) tasten=1 n=3720`
  und Z.1451 `move=(-0.55,-0.84) tasten=1 n=5160` (nach Respawn). Die
  `move=(0.00,0.00) tasten=0`-Zeilen liegen in OVER/DEAD, wo die Overkarte
  (`MOUSE_FILTER_STOP`) jeden Touch schluckt. Übertragung ist also nicht kaputt.
  Rest: am echten Handy dauerhaft im Fight messen (eigene Runde nach S1).
- User: „der client kann sich nicht bewegen", „ich kann mich nicht bewegen".
- Beleg: `input slot=2 move=(0.00,0.00) tasten=0` über weite Strecken.
- Gegenteil-Beleg (früher, bei echtem Input): `input slot=2 move=(-0.87,0.50) tasten=1` kam an.
- Also: Übertragung FUNKTIONIERT, aber Touch liefert 0. Verdacht: Touch-Controls im
  „over"-Zustand inaktiv, ODER Eingabe-Override, ODER Handy steckt in Doppel-Verbindung (U6).
- Nächster Schritt: Am echten Handy mit Log prüfen, ob beim Stick/Ziel Tasten != 0 ankommen,
  und ob der Spieler im „fight"-Zustand (nicht „over") ist.

---

## PRIORITÄT 2 — Kernmechanik
### U3  Schüsse/Kugeln fehlen (Partikel da, Geschosse nicht)  `[UNBEST]`
- User: „ich sehe die schüsse nicht … die schuss partikel kommen aber die kugeln fehlen",
  „er schießt nicht".
- Fix: Server feuert aus Handy-Eingabe (`[MP][FEUER] slot=2 schuss=…`), Client sendet
  Feuer-Bit (`player_controller` `eingabe_setzen(..., 1 if shoot_held else 0)`).
- Beleg: `[TEST][MON_DMG] von=2` (Client-Schüsse treffen/töten Monster). Am Handy mit
  APK v1.95 noch NICHT bestätigt.

### U4  Bildschirm-Figur / „Standard-Spieler" / „Spieler 1 tot"  `[BELEGT]` (lokal)
- User: „es wird ein standard spieler gespawnt der … nicht teil der runde ist",
  „spieler 1 tot", „der bildschirm sendet einen spieler".
- Ursache: `_start_run` spawnte im Bildschirm-Modus fest Slot 1 + (duo) Slot 2.
- Fix: im Couch-Bildschirm keine festen Slots mehr (Handy-Slots kommen über den Join).
- Beleg: lokaler Run `spieler=[2]`, `figuren=[2]` (nur Slot 2, kein Slot 1) stabil.

### U5  Monster „kleben" im Spieler / Rig weg / durch Objekte+Wasser laufen  `[BELEGT]`
- User: „der rig ist weg", „kann durch objekte laufen und auch über wasser",
  „monster kleben teilweise im spieler", „body nicht ingame".
- Ursache 1: Kollisionsliste `waende` war LEER (`[MP][WAND] eintraege=0`) — `setze_waende`
  lief in der Lobby (Karte noch nicht gebaut).
- Fix 1: `waende` NACH Kartenaufbau neu setzen → `nachbau eintraege=352–712`.
- Wasser: `_build_river_walls` baut 111 Layer-16-Wände (Brücken offen) → in `waende`.
- Monster: `MpSim.monster_ausweichen` (Abstand 36) → Probe `AUSWEICHT=PASS`.
- Kollision Wand: Probe `mit_wand_x=66.67 ohne=1600 BLOCKIERT=PASS`.

### U6  Zwei Spieler / keine ist der echte Spieler  `[OFFEN]`
- User: „2 spieler … keine der 2 ist der echte spieler".
- Ursache: das Handy baut **zwei ENet-Verbindungen** auf (`hello peer=1 slot=2` +
  `peer=2 slot=3`) → 2 Slots. Ausgelöst durch Host-Neustart während das Handy verbunden
  war + erneutes BEITRETEN.
- Nächster Schritt: Server-Dedupe pro IP/Token (Reconnect auf denselben Slot) ODER
  sicherstellen, dass der Client nur EINE Verbindung hält.

### U7  Kamera verbuggt / Spieler am falschen Ort  `[BELEGT]`
- User: „kamera verbuggt … spieler am falschen ort", „auf dem gleichen bildschirmfeld".
- Fix: Bildschirm-Kamera auf `player_centroid()` (nicht Slot 1).
- Beleg: `[COUCH][KAM] cam=(620,790) spieler=(620,790) d=0.0 n=1`.

### U8  Charakter dreht nicht (links/rechts)  `[UNBEST]`
- User: „der character wechselt nicht die seite wenn ich nach links/rechts laufe".
- Fix: Server setzt `facing_direction` aus Bewegungs-x. Am Handy nicht bestätigt.

### U9  Monster „teleportieren"  `[UNBEST]`
- User: „die monster haben sich hin und her teleportiert".
- Fix: `monster_puppet` interpoliert (lerp) statt hart zu setzen. Nicht live bestätigt.

---

## PRIORITÄT 3 — Verbindung / UI / Komfort
### U10  Verbindung klappt oft nicht / Port/IP nie angezeigt  `[BELEGT]`
- User: „signale kommen nicht durch", „port wird nie angezeigt", „spiel startet nicht".
- Ursache: Host band an VPN (`10.5.0.2`), Port/IP-Wahl falsch; Header spawnte nicht.
- Fix: `get_local_ip()` bevorzugt WLAN (`100.x`/`192.168` vor `10.5.x`-VfN) →
  `[NET][IP] gewaehlt=192.168.0.27 → bind=192.168.0.27`.

### U11  Pause (Bildschirm + Handy)  `[UNBEST]`
- Gebaut: `ESC/P → toggle_pause()` + Pausen-Screen. Handy-Seite unklar/offen.

### U12  Vibration bei Treffer  `[UNBEST]`
- User: „vibrations nachricht bei einem hit wäre cool".
- Gebaut: `handy_hud.setze_hp` → `Input.vibrate_handheld(90)` bei LP-Verlust. Am Gerät unbestätigt.

### U13  Handy-Lobby zeigt Demo (MAX/TOM) statt Mitspieler  `[UNBEST]`
- Fix: `LobbyHandy.setze_mitspieler()` aus echten Slots; `couch_lobby_ui` ruft es im Handy-Zweig.
- Import 0; Sicht am Handy offen.

### U14  Startbildschirm-Format auf Handy (16:9 vs Gerät)  `[BELEGT]` (früher)
- Fix: Rollen-/Lobby-Screen responsive `_fit()`. Historisch erledigt.

---

## Was isoliert SOLIDE ist (reproduzierbar belegt)
- Kollision (Wand/Objekt): Probe PASS + `waende 352–712`.
- Wasser: `[WASSER][WAND] koerper=111 bruecken=3` in `waende`.
- Monster-Ausweichen: Probe PASS.
- Kamera auf Spieler: `d=0.0`.
- Schaden beidseitig: `[TEST][MON_DMG] von=2`, `[TEST][PLR_DMG] slot=2 hp=4→1`.
- Bind-IP: `bind=192.168.0.27`.
- 1 Spieler / kein Bildschirm-Spieler (lokaler Run): `figuren=[2]`.

## Was NICHT solide ist (der eigentliche Grund für „unbrauchbar")
- **Integration**: Die Einzelteile sind grün, aber im echten Spiel regiert der **Tod-/Neustart-Loop**
  (U1) und **Eingabe 0** (U2). DAS zuerst lösen.
- Doppel-Verbindung (U6) erzeugt Phantom-Slots.
- Alles „UNBEST" ist am Handy nicht bestätigt.

---

## Meta — was im letzten Durchgang schieflief (nicht wiederholen)
- Zu viele Änderungen gleichzeitig + live → Regressionen (Kamera/Bewegung). 
- „0 SCRIPT ERROR" als Erfolg verkauft, obwohl das Spiel unspielbar war. **Falscher Maßstab.**
- Isolierte Proben sind gut, ersetzen aber keinen End-to-End-Test am echten Spiel.
- **Neu:** EIN Fehler → Beleg → nächster. Abnahme am sichtbaren Spiel + Handy. Handover-Card
  (`templates/HANDOVER.md`) mit belegt/unbestätigt, endet mit „noch nicht von Person gespielt".

## Empfohlene Reihenfolge für das nächste Modell
1. **U1+U2** (Tod-/Neustart-Loop + Eingabe 0) — sonst ist alles andere sinnlos.
2. **U6** (Doppel-Verbindung → Phantom).
3. U3/U8/U9 am Handy bestätigen (APK v1.95).
4. U11/U12/U13 (Pause/Vibration/Lobby-Anzeige) am Gerät prüfen.
5. Danach Freigabe/Build.

## Referenzen
- `WORKFLOW.md`, `COUCH_GATE.md`, `project.yaml`, `templates/HANDOVER.md`
- Logs: `logs_b18812/host_v195b.log` (der unbrauchbare Lauf), `logs_b18812/dmg*_srv.log`,
  `logs_b18812/wat_srv.log`, `logs_b18812/ver_srv.log`
- Proben: `project/tools/probe_kollision.gd`, `probe_monster.gd`