# COUCH_GATE — Abnahme der Couch-Funktion

Status-Legende: `[x]` belegt · `[~]` gebaut, live unbestätigt · `[!]` kaputt · `[ ]` fehlt
Jede `[x]` braucht einen Beleg (Log-Zitat / Messwert / Screenshot).
Stand: v1.94 (Code) — APK v1.94 gebaut, **nicht installiert** (Handy war nicht per USB dran).

## S1 — Solo-Couch: Tod-/Neustart-Loop (v1.96, 28.11.) — GERAET GETESTET
- `[!]` **S1 am echten Geraet: Neustart-Loop gestoppt, aber NICHT abgenommen.**
  Handy `ZY22LJ67W7` im WLAN `192.168.10.181/24`, Host im sichtbaren Fenster
  (`bind=192.168.10.124`, `hello peer=1 slot=2`, `snaps/s=20 verlust=0`).
  Beleg `logs_b18812/geraet_host_v196.log`: `[KERN][NEUSTART]=0`,
  `[KERN][OVER]=0`, `[WAVE][RESET]=0`, `SCRIPT ERROR=0`, `runde=0` bleibt,
  23x `[KERN][SOLO][REVIVE] ... hp=3`. Screenshot
  `logs_b18812/geraet_sichtbar_v196.png`.
  **ABER**: Revive-Kaskade (Tod alle ~7,5 s, 482.38→490.83→498.30→505.83→513.31)
  und der vom Nutzer benannte Hauptbug B196-3 (Figur von 7 Monstern an den
  Kartenrand geschoben, nicht mehr bewegbar: `[COUCH][KAM] (640,700)→(3862,307)`
  trotz `move=(1.00,0.09)`). Siehe `BUGLISTE.md` B196-2/3/4 und
  `SPEC_B196_3_POSITION.md`. **Kein `[x]`, solange das nicht behoben ist.**
- `[ ]` **S2 (Eingabe 0)** — Gegenbeweis bereits im selben Log: im Fight kommt
  `move=(0.79,0.62) tasten=1 n=3720` (Z.1042) und `move=(-0.55,-0.84) tasten=1 n=5160`
  (Z.1451) an. Am Geraet einzeln bestaetigt (`move=(-0.50,0.77)` Z.1669,
  `tasten=1` Z.1704/2284); kombiniert mit `adb input` nicht erzeugbar
  (Single-Touch) — braucht die Person am Handy.
- `[x]` **B196-3 (Positionsdrift) lokal behoben** — `SPEC_B196_3_POSITION.md` A4.
  `sim.gd`: `spawn_ausweichen()` (einmalig) / `monster_ausweichen()` (Tick:
  blockieren statt schieben, zustandslos, Server+Client);
  `mp_net.gd:spieler_anlegen` ruft die Spawn-Korrektur.
  Belege: `drift7=176.83 -> 0.00 px / 60 ticks -> OK`,
  `exakt_d=36.00 ueberlapp_d=36.00 fern_d=200.00 blockiert=true bewegbar=true
  AUSWEICHT=PASS`, `verify.sh` `IMPORT_ERR=0 PROBE_FAIL=0 [VERIFY] OK`,
  A/B gegen HEAD `verify_exit=1 PROBE_FAIL=2`.
  2-Prozess-Kernlauf ohne Handy (`logs_b18812/fix196_srv.log`/`_cli.log`):
  10x `input slot=2 move=(≠0) tasten=1`, `[COUCH][KAM] (637,707)→(941,1255)`
  bei aktiver Bewegung (kein Rand-Marsch), `snaps/s=20 verlust=0`,
  Client `korrekturen=2 drift=13` (vorher `1192/2446`), 0 SCRIPT ERROR.
  **Am echten Handy noch nicht nachgemessen** (A5).
- `[x]` **B196-2 (Revive-Kaskade) lokal behoben** — max. 1 Solo-Revive pro
  Runde (`solo_revive_genutzt`, Reset in `start_game()`). Beleg
  `logs_b18812/b196_2_diag.log` `GESAMT PASS=true` (B15: 2. Tod →
  `phase=over zustand=3`) und `logs_b18812/gesamt_srv.log`: genau 1x
  `[KERN][SOLO][REVIVE] verbleibend=0`, 0x OVER, 0x NEUSTART, 0 SCRIPT ERROR.
- `[x]` **B196-4 als Fehldiagnose widerlegt** — kein Code-Fehler. Neue
  Mess-Logzeile `[MP][SCHUSS]` in `mp_net.gd`: 8x `d=12.0` px zwischen
  Schuss-Ursprung und Figur (`logs_b18812/b196_4_srv.log`, Kriterium `d<=40`).
  `weapon_holder` ist Child der Figur, `ysort` ohne Transform; die roten
  Kugeln im Screenshot waren Monster-Projektile. Kein Schein-Fix gesetzt.
- `[ ]` **Offen:** Re-Test am echten Handy + sichtbaren Fenster (Handy ist
  ausgesteckt) und der Touch-Pfad von S2. Host dafuer mit neuem Code neu
  starten — wird angesagt.
- `[x]` **S2-Kernbeleg lokal erbracht:** `move=(0.89,0.45) tasten=1 n=120`
  (10x im 2-Prozess-Lauf). Der Touch-Pfad selbst bleibt Geraete-Abnahme.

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