# HANDOVER — A4 Positions-Autoritaet / B196-3 (28.11.2026)

Lokal auf dem Laptop, **ohne Handy**, wie vom Nutzer vorgeschlagen
(zwei Godot-Prozesse + `--script`-Proben). Spec: `SPEC_B196_3_POSITION.md`.

## Gebaut (mit Beleg)

- `sim.gd`: `spawn_ausweichen()` neu = einmalige Spawn-/Respawn-Korrektur
  (Summe der fehlenden Abstaende relativ zur unveraenderten Startposition,
  auf `mind` begrenzt). `monster_ausweichen()` umgebaut = Tick-Kollision OHNE
  Schieben: frisches Eindringen wird blockiert (`x/y` auf `alt`, `vx/vy=0`),
  wer schon in der Traube steht darf sich frei herausbewegen. `alt` aus
  `pos - v*Proto.DT` rekonstruiert — kein neuer Parameter, zustandslos.
- `mp_net.gd:spieler_anlegen` ruft `spawn_ausweichen()`.
- `probe_monster.gd`: etablierte Faelle 1-3 auf `spawn_ausweichen` umgestellt,
  Faelle 4/5 fuer das neue Tick-Verhalten ergaenzt.
- `probe_monster_drift.gd`: bildet jetzt den echten Tick nach
  (`schritt_mit_waenden` + `monster_ausweichen`, `move=ZERO`).
- `verify.sh` (B196-5): alle drei Proben zaehlen als Gate, `PROBE_FAIL`,
  Exit 1 bei FAIL. Beleg A/B gegen `HEAD`-`sim.gd`:
  `verify_exit=1 PROBE_FAIL=2 [VERIFY] FEHLER` vs mit Fix `0/0 [VERIFY] OK`.

## Messwerte

- `drift7`: `176.83 px / 60 ticks -> DRIFT=OFFEN` (HEAD) →
  `0.00 px / 60 ticks -> OK` (Fix).
- `probe_monster.gd`: `mind=36.0 exakt_d=36.00 ueberlapp_d=36.00
  fern_d=200.00 blockiert=true bewegbar=true -> AUSWEICHT=PASS`
  (etablierte Messwerte unveraendert — keine Regression).
- `verify.sh`: `IMPORT_ERR=0 PROBE_FAIL=0 [VERIFY] OK (alle Proben PASS)`, Exit 0.
- **2-Prozess-Kernlauf** `COMIC_LANTEST=couch186 COMIC_MPROLLE=server|client
  COMIC_MPPORT=7813 COMIC_BIND_IP=127.0.0.1`
  (`logs_b18812/fix196_srv.log` / `fix196_cli.log`, beide `[ENDE]` erreicht):
    - `hello peer=1 slot=2`, `spieler=[2]`, `snaps/s=20 peers=1`.
    - 10x `[MP][SERVER] input slot=2 move=(≠0) tasten=1`
      (z.B. `move=(0.89,0.45) tasten=1 n=120`) = der S2-Kernbeleg, der am
      Handy mit `adb input` nicht zu erzeugen war.
    - `[COUCH][KAM] (637,707) → (941,1255)` bei AKTIVER Kreisbewegung statt
      `(640,700) → (3862,307)` an den Kartenrand.
    - Client `snaps/s=20 verlust=0 korrekturen=2 drift=13`
      (Geraete-Lauf vor dem Fix: `korrekturen=1192 drift=2446`).
    - `SCRIPT ERROR=0`, `Parse Error=0`, `NEUSTART=0`, `OVER=0`.

## Unbestaetigt / offen

- **Nicht am echten Handy / sichtbaren Fenster nachgemessen** (A5). Der Fix ist
  serverseitig im gemeinsamen `sim.gd`; der Host muss fuer den Re-Test mit
  neuem Code neu gestartet werden — wird angesagt, kein stiller Kill.
- B196-4: Schuesse kommen nicht von der sichtbaren Figur
  (`player_controller.gd:714/722`, global/lokal gemischt). Eigene Runde.
  Abnahme: Schuss-Ursprung innerhalb 40 px der Figur.
- B196-2: Revive-Kaskade (23x im Geraete-Lauf, Tod alle ~7,5 s).
- S2 Touch-Pfad am Geraet (der Kern-Pfad ist jetzt belegt).

## Naechster Schritt (genau EINER)

B196-4 (Schuss-Koordinaten) fixieren und mit einer Probe + 2-Prozess-Lauf
belegen. Danach B196-2 und der Re-Test am Geraet.

---
Spiel-Status: **Noch nicht von einer Person gespielt**  ← erst aendern, wenn der
Nutzer es selbst im sichtbaren Spiel bestaetigt hat.
