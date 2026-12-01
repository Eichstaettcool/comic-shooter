# HANDOVER — Geraete-Test v1.96 (28.11.2026)

Handy motorola edge 60 pro (ZY22LJ67W7), WLAN `192.168.10.181/24`,
Laptop `192.168.10.124/24`, Port 7777. Host im **sichtbaren Fenster**.

## Belegt (mit Griff)

- Verbindung beidseitig: Host `[MP][SERVER] hello peer=1 slot=2 token=ja`
  (Z.932), `peers=1 snaps/s=20`; Handy-Logcat `[MP][CLIENT] t=19 snaps/s=20
  alter_ms=66.7 verlust=0`, `[DISCO][LISTE] eintraege=1 erster=192.168.10.124`.
- Rollenwahl / BEREIT / START am echten Geraet: `[LOBBY][READY] server
  slot=2 an=true seq=2`, `[LOBBY][START] countdown handys=1 bereit=1 seq=3`,
  `[KERN][START] figur slot=2 angelegt`.
- **S1-Neustart-Loop gestoppt** (am Geraet, nicht nur lokal):
  `[KERN][NEUSTART]=0`, `[KERN][OVER]=0`, `[WAVE][RESET]=0`,
  `SCRIPT ERROR=0`, `runde=0` bleibt, Client `verlust=0`.
  `[KERN][SOLO][REVIVE] slot=2 ... hp=3` (23x).
- Screenshot am sichtbaren Spiel: `logs_b18812/geraet_sichtbar_v196.png`
  (Welt, P2, Monster, Kisten, Projektile — kein OVER-Overlay).
- S2-Teilbelege am Geraet: `move=(-0.50,0.77) ...` (Z.1669),
  `move=(1.00,0.09) ...` (Z.2406-2420), `tasten=1` (Z.1704/2284).
- **Neuer Hauptbug reproduzierbar**: `probe_monster_drift.gd`
  → `[PROBE][B196-3] drift7=176.83 px / 60 ticks grenze=30.00 -> DRIFT=OFFEN`.
  Am Geraet `[COUCH][KAM] (640,700) -> (3862,307)` trotz `move=(1.00,0.09)`.

## Unbestaetigt / offen

- **S1 ist NICHT abgenommen.** Der Neustart-Loop ist weg, aber der Spieler
  stirbt alle ~7,5 s (`[LAN][SOLO/1][DEATH]` 482.38 → 490.83 → 498.30 →
  505.83 → 513.31) und wird 23x automatisch wiederbelebt (Revive-Kaskade,
  B196-2). „Der Handy-Spieler darf nicht sofort sterben" ist nicht erfuellt.
- **B196-3 (vom Nutzer als DER Bug benannt)**: Figur wird von 7 Monstern an
  den Kartenrand geschoben und laesst sich nicht mehr wegbewegen. Ursache
  `sim.gd:79-92` + `mp_net.gd:475-476`, siehe `SPEC_B196_3_POSITION.md`.
- **B196-4**: Schuesse kommen nicht von der sichtbaren Figur
  (`player_controller.gd:714/722`, global/lokal gemischt).
- **B196-2**: Revive-Kaskade (23x in einem Lauf).
- **B196-5**: `verify.sh` druckt Proben, wertet aber nur `IMPORT_ERR`;
  `[VERIFY] OK` erschien trotz `AUSWEICHT=FAIL`.
- `move≠0 tasten=1` im selben Sample ist mit `adb input` nicht erzeugbar
  (Android `input` = Single-Touch). Steht aber im echten v195b-Log
  (Z.1042 `move=(0.79,0.62) tasten=1 n=3720`) und braucht die Person am Handy.
- APK v1.95 installiert; Code v1.96. Kein Binary gebaut (Fix ist serverseitig,
  der Host laeuft direkt aus dem Projektordner).

## Messwerte

- Geraet: 0 NEUSTART / 0 OVER / 0 WAVE-RESET / 0 SCRIPT ERROR / 23 SOLO-REVIVE.
- Drift-Probe: 176.83 px / 60 Ticks (Grenze 30.00).
- `verify.sh`: `IMPORT_ERR=0`, `BLOCKIERT=PASS`, `AUSWEICHT=PASS`, `[VERIFY] OK`.

## Naechster Schritt (genau EINER)

A4 aus `SPEC_B196_3_POSITION.md`: Positions-Autoritaet umbauen (Push nur bei
NEUEM Eindringen, sonst Bewegung blockieren; Server UND Client mit `alt`
versorgen), dann `probe_monster_drift.gd` auf `OK` und `probe_monster.gd` auf
PASS bringen. Danach Re-Test am Geraet — dafuer muss der Host mit neuem Code
neu gestartet werden (wird angesagt, kein stiller Kill).

---
Spiel-Status: **Noch nicht von einer Person gespielt**  ← erst aendern, wenn der
Nutzer es selbst im sichtbaren Spiel bestaetigt hat.
