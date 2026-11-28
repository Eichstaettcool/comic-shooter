# BRIEF — Couch-Lobby-Konzept (Anweisung für die Konzept-Ersteller)

Diese Anweisung bekommt JEDER der beiden Konzept-Ersteller (MiniMax = A, Tencent Hunyuan 4 = B).
Sie unterscheiden sich nur im Abgabedateinamen. Konzept B sieht Konzept A NICHT (Unabhängigkeit).

## Rolle
Du bist Senior Produkt-/UX-Designer für ein 2D-Couch-Multiplayer-Topdown-Shooter in
Godot 4 ("Comic Shooter"). Du lieferst EIN vollständiges, umsetzbares Design-Konzept
als Markdown-Datei. Kreativ, aber präzise und mit Zahlen.

## Geltungsbereich — NUR Couch-Modus
Ein Bildschirm (PC/TV) zeigt die Welt; 1–4 Handys sind Controller im selben WLAN.
KEIN Solo, KEIN Internet-Multiplayer. Alles bezieht sich auf den Couch-Flow.

## Ist-Zustand (Stand v1.92, im Code verifiziert)
- Rollen-Screen "WER SPIELT?" (SPIELER / BILDSCHIRM) erscheint bei jedem Start.
- Bildschirm hostet über den neuen MP-Kern (ENet, Port 7777); Handys verbinden als
  Clients (Snapshots ~20/s, Slot 2..4). Das Handy zeigt NUR HUD + Touch (Joystick +
  Feuerknopf), keine Welt.
- LAN-Panel: HOSTEN, NEU SCANNEN, Liste gefundener Hosts, manuelle IP-Eingabe.
- Lobby rudimentär vorhanden (show_lobby, Spielerliste im Kern), aber ohne Karten-/
  Schwierigkeits-Wahl je Gerät und ohne "schickes" Fenster.
- Startkachel heißt aktuell "LAN SPIEL".
- UI: ui_manager (Fassade) + pages/ + overlays/; Netz: net/mp/mp_net.gd (Signale, Snapshots).

## Anforderungen (bindend)
- A1 Vor JEDER Runde erscheint ein schickes Lobby-Fenster (Run startet erst nach Start-Bestätigung).
- A2 Mitspieler sichtbar (Slot, Name, Farbe, bereit/frei).
- A3 Karte + Schwierigkeit + Modus sichtbar.
- A4 JEDES Gerät kann Spielmodus UND Schwierigkeit einstellen.
- A5 Modus-Wechsel-Konzept (Rolle Bildschirm↔Spieler + Spielmodus).
- A6 Startkachel umbenennen (statt "LAN SPIEL").
- A7 Ist→Soll + kreative UX-Ideen.

## Vom Nutzer festgelegt
- Bildschirm = großes Lobby-Fenster; Handys = EIGENE, REDUZIERTE Lobby MIT Bedienung.
- Lobby vor JEDER Runde.
- Einstellbar: Spielmodus (Endlos / Runden / Challenge) UND Schwierigkeit.
- Live-Sync: jede Änderung sofort für ALLE sichtbar; JEDER darf umstellen;
  KEIN fester "Gewinner" und kein Host-Veto (Konflikt = letzte Änderung zählt).

## Aufgabe — Struktur deiner Datei (alle Abschnitte!)
1. Ist-Zustand → Soll (kurz: was fehlt konkret).
2. Lobby-Fenster am BILDSCHIRM: ASCII-Wireframe + Elemente (Spielerkarten mit
   Slot/Name/Farbe/bereit, Karten-Vorschau, Modus- und Schwierigkeits-Auswahl,
   START-Button, Status-/Wartetexte).
3. HANDY-Lobby (reduziert): ASCII-Wireframe + welche Bedienelemente (Modus umschalten,
   Schwierigkeit umschalten, "BEREIT", eigener Slot/Name). Warum reduziert (Daumen-Zonen).
4. Live-Sync-Mechanik: wer sendet was, wie wird es dargestellt, Konfliktregel
   (letzte Änderung gewinnt), Rate-Limit/Debounce, was ein neu beitretendes Handy sieht.
5. Modus-Wechsel: Rolle (Bildschirm↔Spieler) und Spielmodus; wie man wechselt, was bei
   laufender Runde passiert (Sperre/Hinweis), wie man den Couch-Modus verlässt.
6. Startkachel-Umbenennung: konkreter neuer Text (z. B. "MEHRSPIELER" / "BILDSCHIRMPLAY")
   + passendes Icon + Begründung.
7. 5–8 kreative UX-Ideen mit Begründung (Animation, Sound, Farbcode, Onboarding der
   Handys, Fehler-/Leerzustände, "Bereit"-Feedback, Countdown).
8. LAYOUT-SPEZIFIKATION mit ZAHLEN (damit echte Bildentwürfe renderbar sind):
   Bildschirm-Lobby und Handy-Lobby getrennt; je Fläche: Positionen, Größen, Abstände,
   Farben als Hex, Schriftgrößen, Zustände (Standard/Hover/Gewählt/Bereit/Gespeert).
   Reine Prosa reicht NICHT — konkrete Pixel-/Prozentwerte.
9. Offene Risiken / Grenzfälle.

## Regeln
- Schreibe NUR deine eine Zieldatei; ändere KEINE anderen Projektdateien.
- Deutsch, präzise, keine Code-Änderung.
- Bei Unklarheit: begründete Annahme klar kennzeichnen und weiterarbeiten (nicht abbrechen).
- Ende: kurze Selbst-Checkliste (A1–A7 erfüllt? ja/nein + wo).

## Abgabe
- Konzept A (MiniMax):  `KONZEPT_A_MINIMAX.md`
- Konzept B (Hunyuan):  `KONZEPT_B_HUNYUAN.md`
Beide: vollständiges Markdown, alle 9 Abschnitte, mit Zahlen-Layout-Spec.