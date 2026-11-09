# Changelog

## v1.60
- Fix: im Endlos-Modus erschien **nur der Mini-Boss**, der Biom-Boss nie —
  bei gleichzeitig fälligem Takt gewann immer der Mini (`if`/`elif`)
- Biom-Bosse kommen jetzt früher und regelmäßiger, ihre HP skalieren mit der Härte
- Endlos noch einmal härter (Härte 2,30 statt 1,90): 21 % mehr Soll-Druck
- Bosse: Mini ab 150 s / alle 110 s, Biom ab 300 s / alle 210 s (NORMAL)

## v1.59
- Endlos und Runden rund dreimal so hart (gemessen 3,2× gegen v1.58 mit demselben Bot)
- Kein Gegnersuche mehr: Mindestbesatz `min_aktiv` je Stufe, Nachschub fällt nie
  unter diese Grenze — auch im Erholungsfenster, dort laufen die Nachzügler langsam
- Anlauf ist gedeckelt (kein Zerg in den ersten Sekunden), Gegner kommen
  gestaffelt statt als Wand
- Mehr Typen je Karte: Mars `[11,15,12,16,32]`, Dschungel `[13,17,18,14,31]`,
  Elektro `[25,26,27,29,33]`; BURROWER ist jetzt Läufer (Wiese hatte nur einen)
- Fix: Elitewelle, Monstersturm und Splitterkinder schickten Wiesen-Monster auf
  Mars/Dschungel/Elektro — alle Events ziehen ihre Typen jetzt aus dem Kartenpool
- Fix: Runden bilden ihre Plantypen auf den Kartenpool ab, Rolle, HP und Schaden
  bleiben erhalten (vorher lief in Runden überall die Wiese)
- Messwerkzeug: Bot kreist im Zielkegel statt frontal zu laufen, Events und
  Dichtewerte sind für Messläufe per Umgebungsvariable erzwingbar

## v1.58
- Balance über alle drei Modi: eine Zahlenquelle (`scripts/core/balance.gd`),
  Schwierigkeit als Gegner-HP pro Sekunde gegen den Spieler-DPS
- Wellen laufen als Sägezahn: Anlauf, Peak, Erholung statt gleichmäßigem Anstieg
- Bosse ersetzen eine Welle, 2 s Telegraph, zwei Phasen, kurze Unverwundbarkeit
  beim Phasenwechsel, keine Adds
- Fix: Monster passen in jeder Welt zur Karte (Mars, Dschungel, Elektro hatten
  fremde Typen)
- Fix: In den ersten Sekunden war das Feld leer — Schonfrist verkürzt, erster
  Schub sofort
- Fix: Kisten ließen sich per Touch nicht öffnen (Overlay schluckte die Eingaben)
- Fix: Wellen+Shop blieb stehen, wenn alle Gegner besiegt waren, Shop öffnete nicht
- Spieler: 0,6 s Unverwundbarkeit nach Treffer
- Neue Galerie-Bilder, README überarbeitet

## v1.28
- Glückswalze im Shop: Walzenbänder mit gezeichneten Symbolen, 4 eigene Sounds,
  RTP 90,1 % über 200.000 Spins
- Neue Kosmetik: Engelsschein, Antenne, Krönchen (Hüte) + Astronaut,
  Gold-Roboter, Schatten (Skins)
- Kisten-Reveal zeigt nur noch das gewonnene Item; Gold/Gems als 1–3 Symbole
- Shop: Item-Symbole auf den Kistenkarten, Glückswalze als eigener Abschnitt
- LAN: Lobby-Guard (kein Run ohne Mitspieler), hp=0-Schutz, Host-Knoten bleibt,
  Peer-Trennung räumt den Slot auf
- Specs: SPEC_SLOT.md, SPEC_LAN.md

## v1.10
- Fix: Zwei Spieler-Figuren nach Run-Neustart — `_clear_run()` räumt Spieler,
  Monster und Boss-Referenzen beim Verlassen und vor jedem Start
- Fix: Mini-Bosse hatten 2 HP (`set_mini`) und starben beim ersten Treffer
- Fix: Boss-Spawn mit Sicherheitsnetz (zweiter Versuch, Log-Warnung)
- Shop: volle Breite (1680 px), Währungen als Icons, schräge Aufkleber-Header
- Lootbox: Gewinner-Kachel leuchtet und pulsiert, gestaffelt nach Seltenheit
- Loot: Gem-Stufen bis 40, Gold- und Gem-Felder im Laufband
- Debug: Monster-Dropdown (31 Typen), Boss/Mini-Boss je Karte, God-Mode

## v1.9
- Scrollen im Shop repariert (falscher Guard auf alte Shop-Seite)
- Shop auf volle Breite, größere Karten

## v1.7
- Gemalte Kisten (Standard/Silber/Premium), Blitz-Übergang beim Öffnen
- Kosmetik-Kisten mit Edelsteinen, Loot-Tabelle, Duplikat-Rückerstattung

## v1.3
- Schatten, dichtere Wiese, LAN-Fenster im Comic-Stil
