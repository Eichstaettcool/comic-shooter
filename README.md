# Comic Shooter

Top-down-Comic-Shooter für Desktop (Windows) und Android. Vier Welten, zwei
Spielmodi, Bosse, Couch-Koop im WLAN und ein Shop mit Kisten und Glücksautomaten.
Godot 4.7, GDScript, Mobile-first mit Touch-Steuerung und virtuellen Sticks.

**Aktuelle Version: 1.99** (Build 99)

![Startseite](screenshots/01-startseite.png)

## Spielmodi

| Modus | Ablauf |
| --- | --- |
| **Endlos** | Sägezahn-Wellen: Anlauf, Peak, Erholung. Kein Ende, Ziel ist die Bestzeit. |
| **Runden** | Feste Runden, die in Gruppen einlaufen. Nach jeder Runde gibt es den Shop, regelmäßig einen Boss. |

Vier Schwierigkeitsstufen: Leicht, Normal, Schwer, Hart. Die Balance läuft über
**Druck** (Gegner-HP pro Sekunde gegen den Spieler-DPS), nicht über starre
HP-Multiplikatoren. Dazu ein Mindestbesatz: es sind immer Gegner im Feld, ohne
dass man die Karte absuchen muss.

| Endlos | Runden |
| --- | --- |
| ![Endlos](screenshots/02-modus-endlos.png) | ![Runden](screenshots/03-modus-runden.png) |

## Die vier Welten

Jede Welt hat eine eigene prozedural erzeugte Karte, eigene Gegner und einen
eigenen Boss. Erde ist die Reise mit vier Abschnitten (Wiese, Wüste, Eisfeld,
Lavahöhle); Mars, Dschungel und Elektro werden im Kartenmenü für Gold
freigeschaltet (25.000 / 50.000 / 75.000).

| Erde | Mars |
| --- | --- |
| ![Erde](screenshots/04-welt-erde.png) | ![Mars](screenshots/05-welt-mars.png) |
| **Dschungel** | **Elektro** |
| ![Dschungel](screenshots/06-welt-dschungel.png) | ![Elektro](screenshots/07-welt-elektro.png) |

## Bosse

Jede Welt hat einen eigenen Boss mit zwei Phasen und Telegraph vor dem Angriff.
Auf der Karte gibt es zusätzlich Mini-Bosse. Die Boss-HP hängt an der in diesem
Run gemessenen Spieler-DPS, nicht an einer festen Zahl.

![Boss](screenshots/08-boss.png)

## Couch-Koop im WLAN

Ein PC ist der Bildschirm, bis zu vier Handys sind die Controller. Der Host
simuliert die Welt, die Handys schicken nur Eingaben und zeigen ihr eigenes HUD
(Herzen, Punkte, Waffe). Bildschirm und Handy laufen über denselben Snapshot,
damit nichts auseinanderdriftet.

- Port: ENet 7777 (Discovery-Beacon 7778), im Menü über „LAN SPIEL“.
- Auf einem Desktop-Client zählt die Maus als Touch (Touch-Emulation), damit
  derselbe Code auf Handy und PC-Fenster läuft.
- Getrennte Sitze bleiben 20 s warm und gehen danach an den nächsten Gast.

## Shop und Kisten

Kisten kosten 12, 18 oder 28 Edelsteine. Edelsteine gibt es im Umtausch für
Gold (1.000 Gold = 1 💎, 10.000 Gold = 12 💎).

![Shop](screenshots/12-shop-kisten.png)

| Kiste | Preis | Inhalt |
| --- | --- | --- |
| Standard | 12 💎 | Farben, Hüte |
| Silber | 18 💎 | bessere Chancen, keine Skins |
| Premium | 28 💎 | zusätzlich Skins, nie gewöhnlich |

Sind alle Kosmetik-Artikel einer Seltenheitsstufe bereits freigeschaltet, zahlt
die Kiste stattdessen Gold oder Edelsteine aus (kein Leerlauf).

## Glücksautomaten

Einarmiger Bandit im Shop — **nur Gold**, keine Edelsteine, keine Items.
Drei Walzenbänder, eine Gewinnlinie, Einsatz frei von 1 bis 5.000 Gold. Die
Walzen stoppen versetzt, bei zwei gleichen Symbolen läuft die dritte länger
(Anticipation).

![Glücksautomaten](screenshots/13-gluecksautomaten.png)

Gemessen über 200.000 Spins à 100 Gold (Beleg: `COMIC_LANTEST=slotrtp`):
**RTP 90,17 %**, Gewinn in 21,11 % der Spins (zwei gleiche zählen mit),
1 Jackpot.

## Sammlung und Karten

Skins, Hüte und Farben sind rein kosmetisch — die Balance bleibt unberührt.

| Sammlung | Kartenauswahl |
| --- | --- |
| ![Sammlung](screenshots/10-sammlung.png) | ![Karten](screenshots/09-karten.png) |

## Einstellungen

Musik und Soundeffekte getrennt schaltbar, Grafikqualität, Aim-Assist,
Bildschirm-Effekte, Schwierigkeit.

![Einstellungen](screenshots/11-einstellungen.png)

## Steuerung

| Taste | Aktion |
| --- | --- |
| WASD / Pfeile | Bewegen (gezielt wird automatisch in Laufrichtung, Zielhilfe rastet im Kegel ein) |
| Leertaste | Schießen (halten = Dauerfeuer); Spieler 2: Enter |
| Q / E | Trank / Bombe |
| 1–5 | Waffe wechseln |
| ESC | Pause |
| F9 | Debug-Fenster (Desktop) |

Auf Android: virtueller Stick links, Feuerknopf rechts, Utility-Knöpfe unten.
Im Couch-Betrieb hat das Handy ein eigenes HUD und keine Weltkamera.

**Debug-Modus:** 7× auf die Versionszeile auf dem Startbildschirm tippen.
Darin: Weltwechsel, Monster-Auswahl, Boss und Mini-Boss je Karte,
Unverwundbarkeit, alles freischalten.

## Selbst bauen

Voraussetzung: **Godot 4.7** (Standard-Build, kein Mono).

```
# Windows-EXE
godot --headless --path project --export-release "Windows Desktop" build/ComicShooter.exe

# Android-APK (Debug-Keystore)
godot --headless --path project --export-debug "Android" build/ComicShooter.apk
```

Oder die mitgelieferten Skripte `export_exe.bat` und `export_apk.bat`.
Für Android braucht es SDK Platform 36 und einen Debug-Keystore unter
`%USERPROFILE%\.android\debug.keystore`.

## Screenshots neu aufnehmen

Die Bilder in `screenshots/` sind echte Fensterrenderings aus dem laufenden
Spiel (1920×1080), kein Mockup:

```
COMIC_LANTEST=shots196 Godot.exe --path project      # alle 13 Bilder
COMIC_SHOTS196_NUR=boss COMIC_LANTEST=shots196 ...   # nur den Boss
```

Belegzeilen im Log: `[SHOTS196] bild=... modus=... score=... gegner=...`,
am Ende `[SHOTS196][ENDE] bilder=13`.

## Projektstruktur

```
project/
  scenes/     Szenen (Spieler, Monster, Kisten, UI)
  scripts/    Gameplay, Balance, Netzwerk, UI, Karten-Generierung, Loot
  assets/     Grafiken, Schrift, Sounds
screenshots/  Bilder für diese README
```

## Lizenz

Code und Grafiken: MIT, siehe [LICENSE](LICENSE).
Schrift „Pixelify Sans" von Stefie Justprince, SIL Open Font License 1.1.
