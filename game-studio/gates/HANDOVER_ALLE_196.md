# HANDOVER — alle aufgetretenen Bugs (28.11.2026, lokal)

Alles ohne Handy auf dem Laptop belegt (2-Prozess-Kernlauf + `--script`-Proben).
Quelle der Wahrheit: `BUGLISTE.md`, `SPEC_B196_3_POSITION.md`, `COUCH_GATE.md`.

## Belegt (mit Griff)

| Bug | Status | Beleg |
|---|---|---|
| B196-1 Solo-Neustart-Loop | behoben | `logs_b18812/gesamt_srv.log`: `[KERN][NEUSTART]=0`, `[KERN][OVER]=0`, `runde=0` bleibt |
| B196-2 Revive-Kaskade (23x) | behoben | `logs_b18812/b196_2_diag.log` `GESAMT PASS=true`; `gesamt_srv.log` genau 1x `[KERN][SOLO][REVIVE] verbleibend=0` |
| B196-3 Monster-Push-Drift | behoben | `drift7=176.83 -> 0.00 px / 60 Ticks -> OK`; 2-Prozess-Lauf `korrekturen=2 drift=13 verlust=0` (vorher `1192/2446`) |
| B196-5 verify.sh Gate | behoben | A/B gegen HEAD: `verify_exit=1 PROBE_FAIL=2` vs `0/0 [VERIFY] OK` |
| B196-4 „Unsichtbarer feuert" | **Fehldiagnose, kein Code-Fehler** | `logs_b18812/b196_4_srv.log`: 8x `[MP][SCHUSS] ... d=12.0` px (Kriterium `d<=40`) |

- `verify.sh` final: `IMPORT_ERR=0`, `BLOCKIERT=PASS`,
  `exakt_d=36.00 ueberlapp_d=36.00 fern_d=200.00 blockiert=true bewegbar=true
  AUSWEICHT=PASS`, `drift7=0.00 -> OK`, `PROBE_FAIL=0`, Exit 0.
- `downed`-Diag: B11/B12 (2-Spieler-Revive) und B13 (beide downed → Game Over)
  laufen unveraendert; B14 (1. Solo-Tod → Revive) und B15 (2. Solo-Tod →
  `phase=over zustand=3`) gruen.
- `solo196` Gesamt-Lauf (`logs_b18812/gesamt_srv.log` / `_cli.log`, Port 7815):
  `hello peer=1 slot=2`, `figuren=[2]`, 1 Tod → 1 Revive →
  `phase=fight zustand=2` bei t=6/8 s, `SCRIPT ERROR=0`, `Parse Error=0`.
- `couch186` (Port 7813/7814, ohne Handy): 10x
  `input slot=2 move=(≠0) tasten=1`, `[MP][FEUER] slot=2 schuss=1..36`,
  `[COUCH][KAM] (637,707)→(941,1255)` bei aktiver Bewegung statt
  `(640,700)→(3862,307)` an den Kartenrand, `snaps/s=20 verlust=0`.

## Code-Aenderungen

- `sim.gd`: `spawn_ausweichen()` (einmalig) / `monster_ausweichen()` (Tick:
  blockieren statt schieben, zustandslos, Server+Client).
- `mp_net.gd`: `spieler_anlegen` ruft Spawn-Korrektur; neue Mess-Logzeile
  `[MP][SCHUSS] d=` nach `fig._shoot()`.
- `gm_downed.gd` / `gm_state.gd` / `game_manager.gd`: `solo_revive_genutzt`,
  max. 1 Solo-Revive pro Runde, Reset in `start_game()`.
- `verify.sh`: alle drei Proben als Gate, `PROBE_FAIL`, ehrlicher Exit.
- `probe_monster.gd` (Faelle 4/5), `probe_monster_drift.gd`,
  `diag_rest.gd` (B14/B15), `diag_checks18.gd` (`solo196`).

## Unbestaetigt / offen

- **Re-Test am echten Handy + sichtbaren Fenster.** Handy ist ausgesteckt.
  Abnahme: `[COUCH][KAM]` bei `move=(1.00,0.09)` ueber 120 s innerhalb
  ±100 px; eigene Projektile starten sichtbar an der Figur; kein Tod im
  ~7,5-s-Takt; `[MP][SERVER] input slot=2 move≠0 tasten=1` bei echtem Touch.
  Dafuer muss der Host mit neuem Code neu gestartet werden — wird angesagt,
  kein stiller Kill. APK v1.95 installiert, Code v1.96, kein Binary gebaut.
- S2 Touch-Pfad am Geraet (Kern-Pfad lokal belegt).
- B196-4 Sicht-Abnahme: ob der Nutzer nach dem Drift-Fix seine eigenen
  Projektile an der Figur sieht. Messbar vorbereitet (`d=12.0`).

## Naechster Schritt (genau EINER)

Handy wieder anschliessen, Host im sichtbaren Fenster mit v1.96-Code starten
(angesagt) und die vier Abnahme-Kriterien oben am echten Setup messen.

---
Spiel-Status: **Noch nicht von einer Person gespielt**  ← erst aendern, wenn der
Nutzer es selbst im sichtbaren Spiel bestaetigt hat.
