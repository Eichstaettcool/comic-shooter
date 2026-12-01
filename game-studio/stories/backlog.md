# stories/backlog.md — Story-Backlog (nach Priorität)

Quelle der Wahrheit für Details: `NUTZER_FEHLER_HANDOFF.md` (U1–U14). Hier als Storys.

## PRIORITÄT 1 — Showstopper
### S1  Tod-/Neustart-Loop stoppen   [!] Geraet: Loop weg, Run unspielbar
- Geraete-Test 28.11. (`logs_b18812/geraet_host_v196.log`, Handy ZY22LJ67W7,
  sichtbares Fenster): `[KERN][NEUSTART]=0`, `[KERN][OVER]=0`,
  `[WAVE][RESET]=0`, `SCRIPT ERROR=0`, `runde=0` bleibt, `snaps/s=20 verlust=0`.
  Der Neustart-Loop ist am echten Setup gestoppt — **aber S1 ist nicht abgenommen**.
- Offen: Revive-Kaskade (23x `[KERN][SOLO][REVIVE]`, Tod alle ~7,5 s) = B196-2.
  Und der vom Nutzer als Hauptbug benannte B196-3: Figur von 7 Monstern an den
  Kartenrand geschoben, nicht mehr bewegbar (`[COUCH][KAM] (640,700)→(3862,307)`
  trotz `move=(1.00,0.09)`). Diagnose-Probe `probe_monster_drift.gd`
  `drift7=176.83 px / 60 ticks -> DRIFT=OFFEN`.
- Alle lokal belegbaren Bugs behoben: B196-1 (Neustart-Loop), B196-2
  (Revive-Kaskade: genau 1 Revive/Runde), B196-3 (Positionsdrift),
  B196-5 (verify.sh Gate). B196-4 war eine Fehldiagnose (Schuss-Ursprung
  `d=12.0` px, kein Code-Fehler). Belege: `logs_b18812/gesamt_srv.log`,
  `b196_2_diag.log`, `b196_4_srv.log`, `fix196_srv.log`, `verify.sh`.
- **Offen:** Re-Test am echten Handy + sichtbaren Fenster (Handy ausgesteckt)
  und S2 Touch-Pfad. Handover: `game-studio/gates/HANDOVER_ALLE_196.md`.
- S2-Kernbeleg lokal: 10x `input slot=2 move=(≠0) tasten=1` im 2-Prozess-Lauf;
  Touch-Pfad am Geraet weiterhin offen.

### S2  Handy-Eingabe != 0   [~] Kern belegt, Touch-Pfad offen
- Im Fight-Zustand BELEGT: `move=(0.79,0.62) tasten=1 n=3720` (Z.1042),
  `move=(-0.55,-0.84) tasten=1 n=5160` (Z.1451). Die `0`-Zeilen liegen in OVER/DEAD.
- Nächster Schritt: am echten Handy dauerhaft im Fight messen (eigene Runde).

## PRIORITÄT 2 — Kernmechanik
### S3  Schüsse/Kugeln sichtbar + treffen   [UNBEST]
- Beleg vorhanden: `[TEST][MON_DMG] von=2`; am Handy mit APK v1.95 unbestätigt.
### S4  Doppel-Verbindung verhindern   [OFFEN]
- Symptom: 2 Slots / „keine ist der echte Spieler". Nächster Schritt: Server-Dedupe pro IP.
### S5  Facing links/rechts   [UNBEST]
### S6  Monster-Interpolation (kein Teleport)   [UNBEST]

## PRIORITÄT 3 — Komfort/UI
### S7  Pause (Bildschirm + Handy)   [UNBEST]
### S8  Vibration bei Treffer   [UNBEST]
### S9  Handy-Lobby echte Mitspieler (kein Demo)   [UNBEST]

## Erledigt (belegt)
- [x] Kollision Wand/Objekt (Probe PASS + waende 352–712)
- [x] Wasser blockiert (`koerper=111 bruecken=3`)
- [x] Kamera auf Spieler (`d=0.0`)
- [x] Schaden beidseitig (`MON_DMG`, `PLR_DMG hp=4→1`)
- [x] Bind-IP WLAN (`bind=192.168.0.27`)
- [x] Kein Bildschirm-Spieler (lokal `figuren=[2]`)