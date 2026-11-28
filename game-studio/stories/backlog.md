# stories/backlog.md — Story-Backlog (nach Priorität)

Quelle der Wahrheit für Details: `NUTZER_FEHLER_HANDOFF.md` (U1–U14). Hier als Storys.

## PRIORITÄT 1 — Showstopper
### S1  Tod-/Neustart-Loop stoppen   [OFFEN]
- Symptom: „das spiel ist so unbrauchbar", `[KERN][NEUSTART] grund=handy` ×6.
- Kernregel: In einer Runde darf `[KERN][NEUSTART]` NICHT wiederholt auftreten; der
  Handy-Spieler darf nicht sofort sterben.
- Nächster Schritt: Ursache finden, warum der Handy-Spieler im Sekundentakt stirbt
  (stationär + Monster?) → erst dann Flow-Entscheidung.

### S2  Handy-Eingabe != 0   [OFFEN]
- Symptom: „client kann sich nicht bewegen", `input slot=2 move=(0.00,0.00) tasten=0`.
- Kernregel: Bei Stick/Feuer am Handy: `[MP][SERVER] input slot=2 move=(≠0) tasten=1`.
- Nächster Schritt: am echten Handy prüfen, ob Touch im „fight"-Zustand sendet.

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