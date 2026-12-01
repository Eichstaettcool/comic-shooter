# HANDOVER — S1 Solo-Couch / v1.96 (28.11.2026)

Kurz, ehrlich, mit Belegen. Endet immer mit dem Spiel-Status.

## Gebaut (mit Beleg)
- **Ein Fix** (`project/scripts/core/gm/gm_downed.gd`): Solo-Couch (`mp_aktiv()` und
  genau 1 Sitz) wird beim Tod nicht mehr in `[KERN][OVER]`/Neustart geschickt, sondern
  automatisch wiederbelebt. Neuer Log-Pfad `[KERN][SOLO][REVIVE]`.
  Beleg: `logs_b18812/solo196_srv.log` — `[KERN][SOLO][REVIVE] slot=2 grund=kein_partner over_verhindert=true hp=3 runde=0`.
- **Ursache belegt VOR dem Fix** aus `logs_b18812/host_v195b.log`: 3 Tode
  (Z.1043/1511/2086) → 3x `[KERN][OVER]` (Z.1046/1514/2089) → 6 `[KERN][NEUSTART]`-
  Zeilen (Z.1058/1059/1360/1627/1628/1929), `runde=1` bleibt stehen. Solo hat keinen
  Revive-Partner (`near=false revive=0.0/5.0 partner=[2]`), deshalb `alle_liegen`
  sofort. Kein Button-Bug.
- **A/B-Messung** (gleicher Diag, nur Fix an/aus): ohne Fix
  `[SOLO196] PASS=false kein_over=false revive_hp=0`, `[KERN][OVER]`,
  `phase=over zustand=3` (`logs_b18812/solo196_diag_OHNE_FIX.log`); mit Fix
  `[SOLO196] PASS=true kein_over=true revive_hp=4 downed_leer=true`
  (`logs_b18812/solo196_diag.log`). Der Test ist nicht leer.
- **Echter 2-Prozess-Kernlauf** (Port 7812): `hello peer=1 slot=2`, `figuren=[2]`,
  `[LAN][62.87][SOLO/1][DEATH]`, danach `phase=fight zustand=2`, Client bleibt bis
  t=35 s im Run. **0** `[KERN][OVER]`, **0** `[KERN][NEUSTART]`, **0 SCRIPT ERROR**
  auf Server und Client (`logs_b18812/solo196_srv.log`, `solo196_cli.log`).
- **Gate**: `bash game-studio/scripts/verify.sh` → `IMPORT_ERR=0`,
  `[PROBE][KOLLISION] ... BLOCKIERT=PASS`, `[PROBE][MONSTER] ... AUSWEICHT=PASS`,
  `[VERIFY] OK`. Bestehende B11/B12 (2-Spieler-Revive) und B13 (beide downed →
  Game Over) laufen unveraendert.

## Unbestätigt (Code geändert, kein Live-Beleg)
- Abnahme am sichtbaren Fenster (`Godot.exe --path project`) und am echten Handy
  (motorola edge 60 pro, APK v1.95 installiert — **Code ist v1.96, APK nicht neu
  gebaut**). Ohne APK-Build und Person am Geraet ist die Spielbarkeit NICHT bestaetigt.
- Ob der Auto-Revive bei stehendem Spieler (Eingabe 0) zu einer Revive-Kaskade fuehrt,
  ist am Geraet nicht gemessen. Der 2s-Schutz aus `_revive_player` greift lokal.

## Kaputt / offen
- **S2** (Handy-Eingabe 0): Der Gegenbeweis ist bereits im Log — im Fight kommt
  `move=(0.79,0.62) tasten=1 n=3720` (Z.1042) und `move=(-0.55,-0.84) tasten=1 n=5160`
  (Z.1451) an. Die `0`-Zeilen liegen in OVER/DEAD (Overkarte `MOUSE_FILTER_STOP`
  schluckt Touch). Naechster Schritt: am Geraet im Fight-Zustand messen, ob Stick/Feuer
  dauerhaft senden; ggf. Touch-Reaktivierung nach Phasenwechsel pruefen.
- **U6** Doppel-Verbindung, U3/U8/U9 am Handy unbestätigt (siehe NUTZER_FEHLER_HANDOFF).

## Messwerte
- Vorher: 3 Tode / 2 Neustarts / `runde=1`; 105/145 Input-Zeilen `move=(0.00,0.00) tasten=0`.
- Nachher (2-Prozess): `[KERN][OVER]=0`, `[KERN][NEUSTART]=0`, `SCRIPT ERROR=0`
  (Server+Client), `hp=3` nach Revive, `phase=fight zustand=2`.
- A/B: `PASS=false` (ohne Fix) → `PASS=true` (mit Fix); `hp=0` → `hp=4`.

## Nächster Schritt (genau EINER)
- APK v1.96 bauen, auf dem Handy installieren und S1 am sichtbaren Fenster + Geraet
  nachmessen (Tod ausloesen, kein Neustart, Figur bewegt sich weiter). Erst danach S2.

---
Spiel-Status: **Noch nicht von einer Person gespielt**  ← erst ändern, wenn der
Nutzer es selbst im sichtbaren Spiel bestätigt hat.
