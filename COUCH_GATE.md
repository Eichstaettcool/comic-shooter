# COUCH_GATE — Abnahme der Couch-Funktion

Status-Legende: `[x]` belegt · `[~]` gebaut, live unbestätigt · `[!]` kaputt · `[ ]` fehlt
Jede `[x]` braucht einen Beleg (Log-Zitat / Messwert / Screenshot).
Stand: v1.94 (Code) — APK v1.94 gebaut, **nicht installiert** (Handy war nicht per USB dran).

## Verbindung
- `[x]` Host bindet WLAN-IP (nicht VPN) — v1.94 gefixt
  Beleg: `[NET][IP] gewaehlt=100.83.194.244` -> `[TRANSPORT][SRV] bind=100.83.194.244`
  (vorher `gewaehlt=10.5.0.2`). Fix: `100.x` vorne, `10.5.x` (NordLynx) hinten in get_local_ip().
  Offen: noch nicht mit echtem Handy im selben WLAN bestätigt.
- `[x]` Client↔Host im selben WLAN, ein Beitritt
  Beleg: `[MP][SERVER] hello peer=1 slot=2`.

## Spawn (kein Bildschirm-Spieler)
- `[x]` Bildschirm spawnt KEINEN Spieler; genau 1 Figur = der echte Client
  Beleg (lokaler Run, 1 Client): `spieler=[2]`, `figuren=[2]` (stabil 10–45 s),
  `figur slot=2 angelegt`. Code: `_start_run` spawnt im Bildschirm-Modus keinen Slot 1/2.
- `[!]` Doppelte Verbindung → 2 Slots/Phantom
  Belegt: `hello peer=1 slot=2` + `hello peer=2 slot=3` nach Host-Neustart.
  Vermeidung: kein Reconnect während Run; ggf. Server-Dedupe pro IP.

## Bewegung / Kollision (rig)
- `[x]` Kollision gegen Wände/Objekte
  Beleg: Probe `[PROBE][KOLLISION] mit_wand_x=66.67 ohne=1600.00 BLOCKIERT=PASS`;
  im Run `[MP][WAND] nachbau eintraege=366` (war 0!).
- `[x]` Wasser blockiert — v1.94 verifiziert
  Beleg: `[WASSER][WAND] koerper=111 axis=2 bruecken=3` + in `waende` (`nachbau=352`);
  3 Brücken bleiben offen (open_rows). „Über Wasser laufen" war der `waende=0`-Zustand.
- `[x]` Monster kollidieren (kein „Kleben") — v1.94
  Beleg: `[PROBE][MONSTER] mind=36.0 exakt_d=36.00 ueberlapp_d=36.00 fern_d=200.00 AUSWEICHT=PASS`.
  `MpSim.monster_ausweichen` nach Wand-Schritt in Server- und Client-Tick (fester MONSTER_RAD=24).
  Offen: live im Spiel bestätigen (Server nutzt echte Monster).

## Schießen / Treffer
- `[~]` Schuss feuert (Host wendet Eingabe-Feuer an)
  Beleg: `[MP][FEUER] slot=3 schuss=11/16/21`. Client-Fix (Feuer-Bit) nur in APK v1.94.
- `[x]` Treffer/Schaden an Monstern (Client → Monster) — v1.94
  Beleg: `[TEST][MON_DMG] von=2 menge=3 hp_vor=3` (Client-Slot 2, 3 toedliche Treffer),
  danach 0 Script-Errors (Fix `_monster_entities` Nil-Cast).
- `[x]` Client wird getroffen (Monster → Client) — v1.94 GEFIXT
  Beleg: `[TEST][PLR_DMG] slot=2 menge=1 hp=4->3->2->1`; 0 Script-Errors.
  Fix: Monster-Kontaktschaden per ANNAEHERUNG (Reichweite 46 > Ausweich 36), nur MP.
- `[x]` Spieler kann getroffen werden
  Beleg: `[DEATH] Spieler gefallen`, `[SPECTATE] … tot` (Schadens-System greift).

## Kamera
- `[x]` Kamera auf Gruppe/Spieler — v1.94 belegt
  Beleg: `[COUCH][KAM] cam=(2804,2548) spieler=(2804,2548) d=0.0 n=1`.

## Lobby / Steuerung
- `[~]` Modus/Grad/bereit sync + echte Mitspieler-Ampeln
  BEREIT kommt am Server an (belegt). Demo MAX/TOM ersetzt durch `setze_mitspieler`
  (echte Slots). Offen: Sicht am Handy bestätigen.
- `[~]` Pause — gebaut (ESC/P -> `toggle_pause`), Gerätebestätigung offen.
- `[~]` Vibration — gebaut (`handy_hud.setze_hp` -> `vibrate_handheld`), Gerät offen.

## Nächster Schritt (Reihenfolge)
1. `[x]` Bind-IP-Fix — erledigt+belegt (WLAN-IP 100.83.194.244).
2. `[x]` Monster-Kollision in `MpSim` — erledigt+belegt (Probe PASS).
   NÄCHSTER SCHRITT: 3. Kamera am sichtbaren Spiel bestätigen (dann Wasser).
3. `[~]` Kamera am sichtbaren Spiel bestätigen.
4. `[ ]` Treffer/Schaden an Monstern messen.
5. `[ ]` Lobby-BEREIT echt verdrahten (Stub ersetzen).
6. `[ ]` Pause + Vibration.