# game-brief.md — Comic-Shooter (Couch-Multiplayer)

## Was
Comic-Shooter: Top-Down-2D-Shooter für **einen großen Bildschirm + 1–4 Handys im
selben WLAN**. Der Bildschirm ist reine Anzeige (keine eigene Spielfigur); die Handys
sind die Controller/Spielfiguren.

## Kern-Erlebnis
- Bildschirm hostet, zeigt Welt + Kamera auf die **Spieler-Mitte** (`player_centroid`).
- Handys verbinden per LAN-IP, sind Figur + Touch-Steuerung (Stick + Feuer), sehen HUD/LP.
- Vor jeder Runde: **Couch-Lobby** (Modus/Grad/BEREIT je Gerät, Live-Sync, Mitspieler-Ampeln).
- Zusammen spielen, **nahe beieinander spawnen** im sichtbaren Kamerafeld.

## Nicht-Ziele (bewusst)
- Kein Online-Matchmaking, kein GitHub/Cloud-Zwang — alles **lokal im WLAN**.
- Bildschirm hat **keine** Spielfigur und zählt nicht als Spieler.

## Tech
- Godot 4.7.2, ENET (Port 7777), Discovery UDP 7778, Lobby `P_LOBBY=7`.
- Deterministische Kollision (`map_kollision` + `MpSim`), Wand/Wasser-Wände (Layer 16),
  Monster-Kontaktschaden im MP per Annäherung (<46 px).
- Bezug: `SPEC_V163.md`, `KONZEPT_MERGED.md`, `COUCH_GATE.md`.

## Definition of Done (Spiel)
Spielbar am echten Setup (Bildschirm + Handy): verbinden, bewegen, schießen, Treffer
beidseitig, keine Neustart-Schleife, Lobby sync. Erst wenn der **Nutzer es selbst
gespielt** hat → gilt als „gespielt".