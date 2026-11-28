# KONZEPT A (MiniMax) — Couch-Lobby-UI für „Comic Shooter"

> **Konzept A · Produkt-/UX-Design · Stand: v1.92 · Sprache: Deutsch**
> Geltungsbereich: **ausschließlich Couch-Modus** (1 Bildschirm/PC/TV + 1–4 Handys als Controller im selben WLAN).
> Kein Solo-Spiel, kein Internet-Multiplayer. Alle Angaben beziehen sich auf den Couch-Flow.
> Dieses Dokument ändert **keinen Code** — es ist die Umsetzungsvorlage für die Lobby.

---

## 0. Kurzfassung (Management Summary)

Der Ist-Zustand hat bereits alle Bausteine (Rollen-Screen, MP-Kern, LAN-Panel, rudimentäre Lobby, Handy-HUD), aber der **Lobby-Moment ist nicht inszeniert**: Es gibt keine Karte, keinen Modus, keine Schwierigkeit, keine Bereit-Kommunikation im neuen Kern und die Startkachel heißt „LAN SPIEL" — ein Begriff, der nach Technik und nicht nach Couch-Gefühl klingt.

**Die Leitidee:** *Die Lobby ist das „Vor dem Einsatz"-Poster im Comic-Look — ein geteilter Vertrag, den jederzeit jeder umschreiben darf.*

Fünf tragende Entscheidungen:

| # | Entscheidung | Wirkung |
|---|---|---|
| 1 | **Lobby ist eine Karte, kein Bildschirm.** Ein einziges Panel im 1920×1080-Designraum, skaliert wie `rolescreen.gd` (uniform, zentriert). | Einheitlich auf 16:9 bis 20:9, TV-tauglich. |
| 2 | **Bildschirm = großes Poster, Handy = persönlicher Pass.** Zwei getrennte Layouts mit eigener Hierarchie, nicht ein Panel skaliert runter. | Handy bleibt in Daumen-Zonen bedienbar. |
| 3 | **Live-Sync = „letzte Änderung gewinnt" ohne Host-Veto.** Server hält den Wahrheitsstand, jede Änderung ist ein Ereignis mit Sequenznummer. | A4 erfüllt, kein „wer hat das Recht"-Konflikt. |
| 4 | **Modus = Endlos / Runden / Challenge**, **Schwierigkeit = leicht / normal / schwer / hardcore.** | Deckt sich mit `Balance.STUFEN` bzw. `Rounds.DIFFICULTY_STUFEN`. |
| 5 | **Startkachel wird „MEHRSPIELER"** (Untertitel „Couch-Multiplayer"), Icon: TV + Handy. | A6 erfüllt, Sprache trifft Couch statt LAN-Technik. |

---

## 1. Ist-Zustand → Soll

### 1.1 Ist-Zustand (im Code verifiziert, Stand v1.92)

| Bereich | Ist (Datei:Zeile) | Bewertung |
|---|---|---|
| Rollen-Screen | `ui/rolescreen.gd` — zwei Karten „SPIELER" / „BILDSCHIRM", 1920×1080-Designfläche, uniform skaliert. Erscheint laut `game_manager.gd:503` bei **jedem** echten Start. Rolle in `user://role.cfg`. | ✔ gut, aber **kein Rückweg** aus der Lobby heraus. |
| Startkachel | `ui/pages/start_screen.gd:393` — `{ "id": "lan", "text": "LAN SPIEL", "col": Color(0.18,0.66,0.40) }` | ✘ Wortwahl: Technik-Begriff, kein Couch-Begriff. |
| Verbinden | `ui/panels/lan_panel.gd` — HOSTEN, NEU SCANNEN, gefundene Hosts (UDP-Broadcast v1.88), manuelle IP-Eingabe, Spielerzahl 2–4. | ✔ funktionsfähig, aber **kein Beamer-tauglicher Join-Code**. |
| Lobby (Bildschirm) | `ui/overlays/lobby.gd` — Vollbild-Overlay, Titel „LOBBY — HOST", Zeilen mit Avatar, `P%d Name`, „Bereit"/„Noch nicht bereit", Knöpfe BEREIT (nur Client) / SPIEL STARTEN (nur Host) / VERLASSEN. | △ rudimentär: **kein Panel-Look**, **keine Karte**, **kein Modus**, **keine Schwierigkeit**, Statuszeile nur Text. |
| Lobby (Handy) | Es existiert **keine** eigene Handy-Lobby. Das Handy zeigt `handy_hud.gd` (Kopfzeile, Chips, Joystick, Feuerknopf) bzw. `handy_shop.gd` — beides **Spiel-**Overlays. | ✘ fehlt komplett (A1/A4 auf Gerät). |
| Bereit-Flag | `net/net_manager.gd:342` `c_send_lobby_ready()` — gehört zum **alten** Net-Manager (`COMIC_NET=alt`). Der neue Kern `net/mp/mp_net.gd` kennt **kein Ready-Bit**. | ✘ im aktiven Kern nicht vorhanden. |
| Settings-Sync | `core/gm/gm_mp_sync.gd:313` — der Host schickt bei Runde-Start `h_send_init(..., game_mode, difficulty, round_difficulty, season)` an die Clients. **Host ist also alleiniger Setter.** | ✘ widerspricht A4 („jedes Gerät darf umstellen"). |
| Modi | `core/gm/gm_handy_shop.gd:461` — `game_mode` 0 = ENDLOS, 2 = RUNDEN; Modus 1 (Wellen) ist **entfernt**. Challenges laufen separat über `chal_start(id, stufe)` (`ui/pages/challenge_page.gd:337`). | △ drei Modi existieren, aber Challenge ist **nicht** multiplayer-fähig verdrahtet. |
| Schwierigkeit | `core/balance.gd:28` `STUFEN = [leicht, normal, schwer, hardcore]`; `core/rounds.gd:18` `DIFFICULTY_STUFEN = [leicht, normal, schwer, hart]`. `gm_difficulty.gd:13` `set_difficulty(0..3)`. | ✔ Datenbasis vorhanden, **keine Lobby-Anbindung**. |
| Karten | `core/gm/gm_state.gd:546` `MAPS_ALLE` = ERDE, MARS, JUNGLE-PLANET, ELEKTRO-WELT (JUNGE standardmäßig stillgelegt). `ui/pages/maps_page.gd` hat Karten-UI mit Saisons. | ✔ Daten vorhanden, **keine Vorschau in der Lobby**. |
| Netz-Kern | `net/mp/mp_net.gd` — ENet, Client/Server-Rollen, Snapshots 20/s, `MAX_SPIELER 6`, `SLOT_WARM_SEK 20` (Reconnect-Fenster), Ereignis-Kanal `CH_EVENT` reliable. `gm_state.gd:234ff` Ereignis-Arten 10–15 belegt (Schuss/Kiste/Kauf/Weiter/Neustart). | ✔ Transport trägt die Live-Sync-Last (10 Hz reicht locker). |
| Handy-Maße | `ui/overlays/handy_hud.gd` — Querformat zwingend, Skalierung `k = clamp(min(vp.y/900, vp.x/1600), 0.45, 1.60)`, Joystick 340 px, Feuer 220 px, `UiStyle.TOUCH_MIN = 96`. | ✔ Maßstab für die Handy-Lobby. |

### 1.2 Was konkret fehlt (Soll-Delta)

| # | Fehlend | Soll |
|---|---|---|
| L1 | **Kein inszeniertes Lobby-Fenster** — der Client sieht ein Fullscreen-Overlay mit Textzeilen. | Comic-Panel im 1920×1080-Designraum: Titel, Statusspalte, Spieler-Spalte, Spielaufbau-Spalte, Karten-Spalte, Aktionsleiste. |
| L2 | **Keine Karte in der Lobby.** Karte wird erst nach dem Start sichtbar (`active_map`/`_net_map`). | Karten-Piktogramm + Kartenname + Saison + Biom-Chip in der Lobby; vor Runde sichtbar und änderbar. |
| L3 | **Kein Modus / keine Schwierigkeit in der Lobby.** Beides wird host-seitig beim Run-Start in `h_send_init` durchgedrückt. | Modus- und Schwierigkeits-Auswahl in **beiden** Lobby-Varianten; Wert ist Teil des geteilten Lobby-Zustands. |
| L4 | **Kein Bereit-Bit im neuen Kern.** | Ready-Bit je Slot im Kern-Roster; Host-Darstellung „3/4 bereit". |
| L5 | **Keine Live-Sync für Lobby-Einstellungen.** | Ereignis-Kanal: Änderungs-Anforderung (Client→Server) + Zustands-Echo (Server→alle). |
| L6 | **Keine Handy-Lobby.** | Eigenes reduziertes Overlay `handy_lobby` (Landscape), Daumen-tauglich. |
| L7 | **Kein sichtbarer Rollenwechsel.** | „ROLLE WECHSELN" im Pausen-/Lobby-Menü; nur zwischen Runden, im Run gesperrt mit Begründung. |
| L8 | **Startkachel „LAN SPIEL".** | „MEHRSPIELER" + Icon TV/Handy + Untertitel. |
| L9 | **Kein Leer-/Fehlerzustand** in der Lobby (kein Handy da, WLAN weg, Host weg). | Definierte Texte, Farben und Symbole für: 0 Handys, Handy getrennt, Host getrennt, WLAN-Fehler, Challenge gesperrt. |

### 1.3 Nicht-Ziele (bewusst ausgeschlossen)

- Kein Internet-Multiplayer, kein Online-Matching, keine Freundeslisten.
- Keine Freischalt-/Fortschrittslogik in der Lobby (Profileinträge wie Gold/Sammlung bleiben in Menü/Sammlung).
- Kein Ausbau des Rollen-Screens zu einem dauerhaften Rollen-Menü — er bleibt Einstiegspunkt.

---

## 2. Das Lobby-Fenster am BILDSCHIRM

### 2.1 Rolle und Prinzip

Der Bildschirm ist das **Plakat**: groß, statisch, lesbar aus 3 Metern Couch-Abstand. Er ist die einzige Stelle, an der der gesamte gemeinsame Zustand in einer Ansicht steht — Spieler, Karte, Modus, Schwierigkeit, Bereitschaft. Alles, was ein Handy tun kann, ist hier **spiegelbar** sichtbar; alles, was hier verändert wird, ist überall gültig.

Prinzipien:

1. **Ein Panel, nicht fünf Bildschirme.** Der Nutzer darf nie denken „wo bin ich jetzt".
2. **Drei Spalten, eine Kopfzeile, eine Fußleiste.** Kopf = Identität + Status. Mitte = Wer + Was. Fuß = Handeln.
3. **Alles klickbar, was ein Handy auch ändern darf.** Der Bildschirm ist Client wie alle anderen — kein Host-Veto, kein ausgegrautes „nur der Host darf".
4. **Zustandsänderungen sind sichtbar, nicht nur zahl.** Wer etwas ändert, wird kurz markiert (Farbblitz + Name).

### 2.2 ASCII-Wireframe (Designfläche 1920×1080)

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│  Dim-Scrim #080A12 @ 0.92                                                                 │
│  ┌──────────────────────────────────────────────────────────────────────────────────────┐  │
│  │ ▓▓ L O B B Y ▓▓                                    [ IP 192.168.178.42 · Port 7777 ] │  │  y=90
│  │ ───────────────────────────────────────────────────────────────────────────────────── │  │
│  │  SP I E L E R                                  S P I E L A U F B A U                 │  │
│  │                                                                                      │  │
│  │  ┌──┐ ┌──┐ ┌──┐ ┌──┐                             ┌──────────────────┐                  │  │
│  │  │P1│ │P2│ │P3│ │P4│                             │  KARTE            │                  │  │
│  │  │██│ │██│ │  │ │  │                             │  ┌────────────┐  │                  │  │
│  │  └──┘ └──┘ └──┘ └──┘                             │  │  Mini-Map  │  │                  │  │
│  │  ● BEREIT   ● BEREIT   ○ wartet   ○ frei         │  │  16:9      │  │                  │  │
│  │  LINA        MAX         (Frei)    (Frei)       │  └────────────┘  │                  │  │
│  │                                                │  ERDE · FRÜHLING │                  │  │
│  │  ┌──────────────────────────────────────┐      │  Biometre-Erde   │                  │  │
│  │  │ Karte: ERDE · FRÜHLING  [◀] [▶]      │      └──────────────────┘                  │  │
│  │  │ Modus:  [ENDLOS] [RUNDEN] [CHALLENGE]│      ┌──────────────────┐                  │  │
│  │  │ Grad:   [LEICHT][NORMAL][SCHWER][HC] │      │ SCHWIERIGKEIT    │                  │  │
│  │  └──────────────────────────────────────┘      │  ▓▓▓▓▓░░░░░░░░░░  │                  │  │
│  │                                                │  NORMAL          │                  │  │
│  │  ┌──────────────────────────────────────┐      │  Gegner 1.0×     │                  │  │
│  │  │ ⚡ Letzte Änderung: MAX → SCHWER     │      │  Herzen 5        │                  │  │
│  │  │   vor 3 s                           │      │  Tempo 1.0×      │                  │  │
│  │  └──────────────────────────────────────┘      └──────────────────┘                  │  │
│  │ ───────────────────────────────────────────────────────────────────────────────────── │  │
│  │  3/4 bereit  ·  Mindestens 1 bereit zum Start                                     │  │
│  │        [ ROLLE WECHSELN ]  [ LOBBY VERLASSEN ]        [ ▶ SPIEL STARTEN ]            │  │
│  └──────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

### 2.3 Elementbeschreibung

| # | Element | Inhalt | Datenquelle (Ist-Code) | Interaktion |
|---|---|---|---|---|
| E1 | **Scrim** | Vollflächiges `ColorRect`, `#080A12` @ 0.92 | neu (bisher `#04060A`/Opazität in `lobby.gd:12` = 0.98) | keiner |
| E2 | **Lobby-Panel** | Comic-Panel: Füllung `#171F36` @ 0.98, Kontur `#0F0D1A` 7 px, Radius 4 px, Schlagschatten `(5,6)`/10 px | `_comic_panel_sb()` | keiner |
| E3 | **Titel „LOBBY"** | `FS_XXL` 46 px? → **76 px**, `#FCCC38`, Outline 12 px, Outline-Farbe `#0F0D1A`, Position x=180, y=104 | `rolescreen.gd:78` nutzt 72 px/Outline 12 → hier 76 px für mehr Gewicht | keiner |
| E4 | **Netz-Kopfzeile** | „IP 192.168.178.42 · Port 7777" + aktualisierte `RTT`/`Ping` | `NetManager.get_local_ip()`, `ENET_PORT = 7777` | keine (nur Anzeige) |
| E5 | **Spieler-Spalte** | 4 Slot-Karten (P1..P4) | `mp_net.gd` → `spieler`/`profile`, Slots 2..4 für Handys, Slot 1 = Bildschirm | Tippen auf freien Slot = färben (Screen) |
| E6 | **Karten-Vorschau** | Mini-Map 16:9 (480×270), Kartenname, Saison, Biom | `MAPS_ALLE` (`gm_state.gd:546`), `seasons.gd` | `[◀] [▶]` wechselt Karte/Saison — global |
| E7 | **Modus-Wahl** | 3 Segmente: ENDLOS / RUNDEN / CHALLENGE | `game_mode` 0 / 2 / Challenge (`chal_start`) | Klick = global |
| E8 | **Schwierigkeits-Wahl** | 4 Segmente: LEICHT / NORMAL / SCHWER / HARDCORE + Messwerte | `Balance.STUFEN` | Klick = global |
| E9 | **Änderungs-Feed** | „⚡ Letzte Änderung: MAX → SCHWER · vor 3 s" | aus Sync-Log (siehe §4) | keiner (nur Anzeige) |
| E10 | **Statuszeile** | „3/4 bereit · Mindestens 1 bereit zum Start" | Ready-Bits (siehe §4) | keiner |
| E11 | **ROLLE WECHSELN** | Öffnet den Rollen-Screen erneut (`rolescreen.gd`) | `rolescreen.gd` | Klick |
| E12 | **LOBBY VERLASSEN** | `leave_lobby()` → `NetManager.leave()`, zurück zum Startbildschirm | `gm_mp_sync.gd:140` | Klick |
| E13 | **SPIEL STARTEN** | Host-only; disabled solange 0 Handys oder 0 bereite Spieler | `start_lan_run_as_host()` (`gm_mp_sync.gd:212`) | Klick |

### 2.4 Ablauf

1. Bildschirm wählt Rolle BILDSCHIRM → Startbildschirm → Kachel **MEHRSPIELER** → LAN-Panel → HOSTEN.
2. `start_lan_host()` setzt `current_state = LOBBY`, `my_slot = 0` (Bildschirm ist **kein** Spieler), Kern startet ENet-Server auf 7777.
3. **Lobby-Panel erscheint sofort** (A1). Der Bildschirm zeigt sich selbst als *„BILDSCHIRM — schaut zu"* in der Kopfzeile, **nicht** als Slot 1.
4. Handys finden den Host per UDP-Broadcast (v1.88) oder manuell per IP; sie belegen Slots 2..4.
5. Jedes Gerät kann Modus, Schwierigkeit und Karte ändern → Live-Sync (§4).
6. Jedes Gerät drückt **BEREIT**. Der Start-Button wird aktiv, sobald **≥1 Handy bereit** ist und mindestens 1 Handy verbunden ist.
7. Start → Countdown 3-2-1 (§7, Idee 5) → Runde.

### 2.5 Detail: Slot-Karten

Jede Karte 400×150 px, im Raster 2×2, Abstand 24 px, Panel `#171F36` mit 4 px Kontur.

| Feld | Inhalt | Standard | Hover | Auswahl/Bereit | Gesperrt |
|---|---|---|---|---|---|
| Slot-Badge | „P2" | `#FCCC38` 34 px, Outline 6 | — | — | `#94A3B8` |
| Avatar | `player_c{color}_h{hat}`, 96×96 | links, x=+18, y=+18 | — | — | Graustufe `modulate #6B7280` |
| Name | Spielername (max. 12 Zeichen, ellipsiert) | `#FFFFFF` 30 px | — | — | `#94A3B8` 30 px |
| Status-Chip | „BEREIT" / „wartet" / „Frei" / „verbunden" | „wartet" `#FAD12E` 22 px | — | „BEREIT" `#3DC76B` 22 px, Chip `#47C752` @0.25 | „Frei" transparent, Kontur `#3A4361` 2 px gestrichelt |
| Ring | 6 px Rand in Spielerfarbe | — | — | Rand `#3DC76B` 4 px bei bereit | — |
| „DU"-Marker | kleiner Gold-Punkt oben rechts | nur bei eigenem Slot | — | — | — |

**Leere Slots** (P3/P4 unbelegt) werden **nicht** ausgeblendet, sondern als gestrichelte „Frei"-Einladung gezeigt — das ist die Einladung an das nächste Handy.

---

## 3. Die LOBBY am HANDY (reduziert)

### 3.1 Warum reduziert — Begründung

Das Handy ist **kein kleiner Bildschirm**, es ist ein **Controller**. Für die Lobby gilt eine andere Metrik als am Fernseher:

| Kriterium | Bildschirm | Handy |
|---|---|---|
| Betrachtungsdistanz | 2–4 m | 30–40 cm |
| Eingabegerät | Maus / Gamepad / Fernbedienung | **Daumen**, einhändig, im Querformat |
| Augen gleichzeitig bedienbar | Bild + Hand (2 Ziele) | Daumen links + Daumen rechts (2 Ziele) |
| Fläche | 1920×1080 (fest) | 1600×900–2712×1220 (variabel) |
| Dauer der Nutzung | 20–60 s Lesen | 5–15 s Tippen |

Daraus folgen die Reduktionsregeln:

1. **Kein Text, der gelesen werden muss.** Alles was der Bildschirm zeigt, wird am Handy **maximal als eine Zeile** repräsentiert. Wer lange liest, greift zum TV.
2. **Nur Daumen-reachable Bedienelemente.** Alles Interaktive liegt im unteren Drittel oder am rechten Rand; nichts Interaktives in der oberen Bildschirmhälfte (außer Not-Aus).
3. **Alles was änderbar ist, ist ein Button.** Kein Dropdown, kein Long-Press, kein Slider. 3 Modus-Buttons, 4 Grad-Buttons, 1 BEREIT-Button = 8 Touchziele, alle ≥ 96 px (`UiStyle.TOUCH_MIN`).
4. **Ein Haupt-Call-to-Action.** „BEREIT" ist der größte Button der Seite (Bottom-Right, Daumen). „VERLASSEN" ist klein und unauffällig (Bottom-Left) — Fehlklicks sollen nicht den Couch verlassen.
5. **Read-only statt Duplicate.** Karte, Karte-Details, vollständige Spielerliste, Messwerte → **nicht** am Handy. Das Handy zeigt: Modus, Grad, wer bereit ist, und seine eigene Identität.
6. **Alles ist eine Ein-Finger-Aktion.** Joystick und Feuerknopf sind im Run aktiv; in der Lobby sind sie **aus** und der Daumen hat frei. Kein Doppelbedarf (Joystick + Menü) während der Lobby.

### 3.2 ASCII-Wireframe (Querformat, Basis 1600×900, skaliert mit `k`)

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│  ▓▓ L O B B Y            ● MAX   (P2)              [ ⚡ MAX → SCHWER ]                   │  Kopf 0..96
│  ────────────────────────────────────────────────────────────────────────────────────── │
│                                                                                            │
│                        ERDE · FRÜHLING                                                  │  Info 96..300
│                        GRAD: NORMAL                                                     │
│                                                                                            │
│                                                                                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                                     │  Modus 300..430
│  │    ENDLOS    │  │    RUNDEN    │  │  CHALLENGE   │                                     │
│  │   ▓▓▓▓▓▓▓▓▓  │  │              │  │              │                                     │
│  └──────────────┘  └──────────────┘  └──────────────┘                                     │
│                                                                                            │
│  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐                                             │  Grad 450..570
│  │ LEICHT │ │ NORMAL │ │ SCHWER │ │HARDCORE│                                             │
│  └────────┘ └────────┘ └────────┘ └────────┘                                             │
│                                                                                            │
│  ● LINA bereit   ● MAX bereit   ○ P3 wartet                                             │  590..680
│                                                                                            │
│  ┌────────┐                                                    ┌──────────────────────┐  │  Aktionen 700..900
│  │ VERLAS-│                                                    │      B E R E I T      │  │
│  │  SEN   │                                                    │        ✓             │  │
│  └────────┘                                                    └──────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

### 3.3 Bedienelemente am Handy

| # | Element | Position (Basis 1600×900) | Größe | Funktion |
|---|---|---|---|---|
| H1 | **Kopfzeile** | x=24, y=8, h=80 | — | Links: Mini-Avatar 64×64 + eigener Name + „(P2)". Rechts: Änderungs-Blitz (letzte fremde Änderung, 2 s sichtbar). |
| H2 | **Info-Block** (read-only) | x=40, y=110, h=170 | — | Karte + Saison (1 Zeile, 34 px), Grad (1 Zeile, 34 px). Beides **nur Anzeige**, am Handy nicht änderbar → reduziert. |
| H3 | **Modus-Gruppe** | y=300, h=130 | 3 Buttons je 300×130, Gap 20, x=40/360/680 | Global umschalten: ENDLOS / RUNDEN / CHALLENGE. |
| H4 | **Grad-Gruppe** | y=450, h=120 | 4 Buttons je 220×120, Gap 16, x=40/276/512/748 | Global umschalten: LEICHT / NORMAL / SCHWER / HARDCORE. |
| H5 | **Mitspieler-Zeile** | y=590, h=80 | — | Nur **Ampel**, keine Namen-Details: pro Slot ein 28 px Punkt (grün = bereit, gelb = wartet, grau = frei). |
| H6 | **VERLASSEN** | x=24, y=790, 160×90 | klein, `#9E1A24`-Fläche | `leave_lobby()`; nur Client. |
| H7 | **BEREIT** | x=1290, y=700, 290×180 | größter Button | Toggle „BEREIT" / „BEREIT ✓". Nach Drücken: eigener Name wird im Feed und auf dem TV grün markiert. |
| H8 | **Countdown-Anzeige** | zentriert, y=380 | 160 px | erscheint nur während des Start-Countdowns (siehe §7/§9). |

### 3.4 Zustände des BEREIT-Buttons

| Zustand | Füllung | Kontur | Text | Textfarbe | Feedback |
|---|---|---|---|---|---|
| Standard (nicht bereit) | `#3DC76B` @ 0.25 | `#3DC76B` 4 px | „BEREIT" | `#FFFFFF` 40 px | kein Ton |
| Hover (Maus/TV) | `#3DC76B` @ 0.35 | `#3DC76B` 4 px | „BEREIT" | `#FFFFFF` | — |
| Gedrückt | `#3DC76B` @ 0.15 | `#FFFFFF` 4 px | „BEREIT" | `#FFFFFF` | Haptik `vibration 40 ms` |
| Bereit | `#3DC76B` @ 1.0 | `#0F0D1A` 4 px | „BEREIT ✓" | `#0F0D1A` 40 px | Ton „ok" + 1× pulsierender Ring 600 ms |
| Gesperrt (Host ist allein / Runde läuft) | `#3A4361` | `#3A4361` 4 px | „BEREIT" | `#8A93AD` 40 px | kein Ton; darunter 22 px „Der Host startet gerade" |

### 3.5 Was das Handy NICHT zeigt (bewusste Auslassung)

| Weggelassen | Grund | Wo es stattfindet |
|---|---|---|
| Mini-Map / Kartenvorschau | Bildschirmfläche, auf dem Handy nur Deko | Bildschirm-Lobby E6 |
| Ausführliche Spielerliste mit Namen | 4 Namen sind auf 1600×900 unlesbar klein | Bildschirm-Lobby E5 |
| Messwerte der Schwierigkeit (HP, Tempo) | Interessiert den Entscheider, nicht den Spieler | Bildschirm-Lobby E8 |
| Karte wählen / Saison wählen | zu viele Kacheln für Daumen | Bildschirm-Lobby E6 |
| Start-Button | **Nur der Host startet.** Auf dem Handy wäre das eine Einladung zu Fehlklicks. | Bildschirm-Lobby E13 |
| Join-/Hosten-Logik | Das Handy ist **immer** Client | LAN-Panel (Bildschirm) |

> **Annahme A-1 (begründet):** Karte und Saison bleiben **Bildschirm-only** (die Auswahl von 4 Karten × 4 Saisons per Daumen wäre unbedienbar). Der Brief verlangt von jedem Gerät ausdrücklich nur *Spielmodus* und *Schwierigkeit* (A4) — das ist die Vorgabe, keine Einschränkung. Falls der Nutzer später Karte/Saison auch am Handy will, ist die Architektur dafür vorbereitet (alle drei Felder sind symmetrische Lobby-Felder, §4.2).

---

## 4. Live-Sync-Mechanik

### 4.1 Grundsatz: „Letzte Änderung gewinnt" ohne Host-Veto

Der Nutzer hat festgelegt: **jede Änderung ist sofort für alle sichtbar, jeder darf umstellen, es gibt keinen festen Gewinner und kein Host-Veto.** Daraus folgt die technische Leitlinie:

> Der Bildschirm (Server) ist **kein Entscheider**, sondern **Schiedsrichter mit Uhr**. Er nimmt Änderungsanträge entgegen, versieht sie mit einer monotonen Sequenznummer und verteilt den resultierenden Zustand an alle. Wer zuletzt **im Server** angefragt hat, gewinnt.

Warum nicht „letzte Änderung nach Uhrzeit des Geräts"? Weil Handys unterschiedliche Systemuhren haben — ein 30-Sekunden-Versatz entscheidet die Lobby. Deshalb ist die **Serveruhr** die einzige Wahrheit (Lamport-artig über Sequenznummern).

### 4.2 Der geteilte Lobby-Zustand

Ein einziges Zustandsobjekt, das der Server hält und alle kennen:

```
lobby_zustand = {
  "seq":        int,            # monotone Server-Sequenz, +1 je angenommener Änderung
  "modus":      String,         # "endlos" | "runden" | "challenge"
  "grad":       String,         # "leicht" | "normal" | "schwer" | "hardcore"
  "karte":      String,         # "earth" | "mars" | "jungle" | "volt"
  "saison":     String,         # Saisons-ID der gewählten Karte
  "bereit":     { 2: true, 3: false, 4: true },   # Slot -> ready
  "slots":      { 2: {name,color,hat,ready,ping_ms}, 3: {...}, 4: {...} },
  "von":        int,            # Slot, der zuletzt geändert hat (für den Änderungs-Feed)
  "geaendert_ms": int           # Server-Zeitpunkt der letzten Änderung
}
```

**Feld-Symmetrie:** `modus`, `grad`, `karte`, `saison` sind **symmetrische Felder** — jedes Gerät darf jedes Feld ändern. `bereit`/`slots` sind **eigene Felder** — sie ändert nur der Besitzer des Slots. Diese Trennung ist die Grundlage von A4 ohne Veto-Konflikte.

### 4.3 Nachrichtenfluss

Drei Nachrichtentypen, alle über den vorhandenen Event-Kanal (`CH_EVENT`, reliable, `mp_net.gd:226` / `:244`):

| Typ | Richtung | Transport | Inhalt | Frequenz |
|---|---|---|---|---|
| **T1 `LOBBY_REQUEST`** | Gerät → Server | `ereignis_senden(art=20, {feld, wert})` | `{"feld":"grad","wert":"schwer","slot":3}` | nur bei Nutzeraktion |
| **T2 `LOBBY_STATE`** | Server → alle | `sende_ereignis(art=21, lobby_zustand)` | vollständiger Zustand inkl. `seq` | bei jeder angenommenen Änderung + 1×/s Heartbeat |
| **T3 `LOBBY_READY`** | Gerät → Server | `ereignis_senden(art=22, {bereit:true})` | `{"bereit":true,"slot":3}` | nur bei Toggle |

**Verarbeitung im Server** (Schiedsrichter, nicht Entscheider):

```
on LOBBY_REQUEST(feld, wert):
    if feld in [modus, grad, karte, saison]:
        zustand[feld] = wert
        zustand.seq += 1
        zustand.von = absender_slot
        zustand.geaendert_ms = jetzt_ms()
        sende_alle(LOBBY_STATE, zustand)     # reliable, sofort
    else:
        ignoriere + log
```

**Verarbeitung beim Client:**

```
on LOBBY_STATE(z):
    if z.seq <= lokale_seq:
        return                              # veraltetes Paket -> ignorieren (echo suppression)
    lokale_seq = z.seq
    aktualisiere_ui(z)
    if z.von != mein_slot:
        zeige_aenderungs_blitz(z)           # kurzer Farbstoß auf dem betroffenen Feld
```

**Konfliktregel im Klartext:** Zwei Geräte drücken gleichzeitig „SCHWER" und „HARDCORE". Beide Anfragen gehen an den Server. Der Server verarbeitet sie in der Reihenfolge des Eintreffens (ENet reliable = Reihenfolge-erhaltend pro Verbindung, aber nicht global — deshalb die `seq`). Die zuletzt eingetroffene Anfrage bekommt die höhere `seq` und der Zustand, den alle anzeigen, ist der zuletzt eingetroffene. **Ergebnis: letzte Änderung gewinnt.** Es gibt keine Ablehnung, kein „erst-Melder-gewinnt", kein Host-Veto.

*Wichtig:* Weil `seq` monoton ist, kann ein Client ein verspätetes Paket (Netzwerk-Reordering) eindeutig erkennen und verwerfen. Das verhindert das klassische „Geister-Um springen" (Bildschirm zeigt SCHWER, Handy zeigt NORMAL).

### 4.4 Rate-Limit / Debounce

| Regel | Wert | Begründung |
|---|---|---|
| **Debounce Modus-Klick** | 250 ms | Verhindert, dass ein Doppeltipp 2 Änderungen erzeugt. |
| **Debounce Grad-Klick** | 250 ms | dito |
| **Rate-Limit Requests** | max. 8 Requests / Gerät / Sekunde | Harte Bremse gegen Fehlspuren / Skript-Bugs |
| **Rate-Limit Server-Echo** | 1×/s Heartbeat + sofort bei Änderung | Steady-State 1 Hz statt Event-Sturm |
| **Cooldown gleicher Wert** | 400 ms | Erneutes Senden desselben Werts wird verworfen (kein Echo-Schleife) |
| **Ready-Toggle-Debounce** | 300 ms | Schnelles Doppelkippen des BEREIT-Buttons wird zu einem Toggle |
| **Timeout ohne Heartbeat** | 5 s | Kein Heartbeat vom Client → Slot gilt als „verbunden, aber abwesend", UI zeigt „verbunden (schwach)". |

**Ein Detail, das oft vergessen wird:** Der Server muss **Rate-Limit-Fehler** nicht anzeigen — die UI zeigt den Serverzustand, und der Serverzustand ist immer korrekt. Ein Client, dessen Request gedrosselt wurde, sieht beim nächsten Heartbeat (≤1 s) den echten Stand und korrigiert sich selbst. Deshalb ist der Heartbeat Pflicht, nicht Kür.

### 4.5 Was sieht ein neu beitretendes Handy?

Beitritt (Slot belegt) läuft in drei Schritten:

| Schritt | Was passiert | Daten |
|---|---|---|
| 1 | Handy sendet `HELLO` mit Profil (Name, Farbe, Hut) — existiert bereits (`mp_net.gd:619`) | `{name,color,hat,rig}` |
| 2 | Server antwortet mit **einem** `LOBBY_STATE` + Roster | vollständiges `lobby_zustand` inkl. `slots` |
| 3 | Handy zeichnet die Lobby: Modus, Grad, Karte, Ampeln, eigene Karte | — |

**Wichtig:** Das beitretende Handy sieht **niemals** „leere Felder" und **nie** einen Zwischenzustand. Es bekommt in **einem** Paket den vollständigen Stand. Das ist der Grund, warum `LOBBY_STATE` den **kompletten** Zustand enthält und kein Delta — bei ≤4 Spielern ist der Zustand ≤ 250 Byte JSON, das passt in das 64-Byte-Paketformat des Event-Kanals allerdings **nicht**; siehe §4.6.

### 4.6 Paketformat-Anpassung (technische Notiz, Umsetzungshinweis)

Der bestehende Event-Kanal schreibt JSON in max. **60 Byte** (`mp_net.gd:236-239`: `n = mini(txt.size(), 60)`). Ein vollständiger Lobby-Zustand passt dort **nicht**. Zwei Lösungen:

| Variante | Aufwand | Robustheit |
|---|---|---|
| **(a) Lobby als eigener Pakettyp** `P_LOBBY = 7` im `protocol.gd`, binär kodiert (u8 feld + u8 wert + u32 seq + Roster-Block) | mittel | **empfohlen** — der Zustand wächst nicht in das bestehende 64-Byte-Fenster hinein und der Kanal bleibt unangetastet |
| (b) Ereignis-Kanal nutzen, `LOBBY_STATE` in mehreren kleinen Paketen senden (Delta je Feld) | gering | mehr Zustandsmaschinerie, Reihenfolge-Fehler möglich → **nicht empfohlen** |

**Annahme A-2 (begründet):** Ich schlage Variante **(a)** vor, weil (i) der Ereignis-Kanal heute 60 Byte Payload hat und die Zustandsmenge wächst, (ii) `P_EVENT` semantisch „Spielereignis" ist (Schuss, Kauf, Kiste) und Lobby-Setting kein Spielereignis ist, (iii) die Trennung die spätere Erweiterung (z. B. Chat in der Lobby) erlaubt, ohne bestehende Arttypen zu verschieben. **Umgesetzt wird aber exakt die Semantik oben** — die Wahl des Transportwegs ist Umsetzungsdetail, die *Verhaltens*zusage (sofort, letzte Änderung gewinnt, vollständiger Zustand beim Beitritt) bleibt.

### 4.7 Sichtbarkeit der Herkunft einer Änderung

Weil „jeder darf umstellen" gilt, muss sichtbar sein **wer** umgestellt hat — sonst versteht die Gruppe nicht, warum sich etwas ändert:

| Ort | Anzeige | Dauer |
|---|---|---|
| Bildschirm-Spalte Modus/Grad | Farbstoß in der Spielerfarbe des Verursachers + Text „⚡ MAX → SCHWER · vor 3 s" | 6 s, dann neutral |
| Bildschirm-Slot-Karte | 600-ms-Puls in derselben Farbe | 600 ms |
| Handy-Kopfzeile | „⚡ MAX → SCHWER" | 2 s |

---

## 5. Modus-Wechsel: Rolle (Bildschirm ↔ Spieler) und Spielmodus

Der Begriff „Modus" ist im Projekt doppelt belegt. Deshalb wird hier sauber getrennt:

| Begriff | Bedeutung | Wo |
|---|---|---|
| **Rolle** | Ist dieses Gerät Bildschirm (zeigt die Welt) oder Spieler (steuert eine Figur)? | `rolescreen.gd`, `role_bildschirm` |
| **Spielmodus** | Endlos / Runden / Challenge — die Spielregel der Runde | `game_mode` / `chal_active` |
| **Schwierigkeit** | leicht / normal / schwer / hardcore — die Stufe der Runde | `difficulty` / `round_difficulty` |

### 5.1 Rollenwechsel Bildschirm ↔ Spieler

**Problem im Ist-Zustand:** Die Rolle wird beim Start gewählt (`rolescreen.gd`, gespeichert in `user://role.cfg`) und danach nur beim nächsten Programmstart geändert. Ein Mittelspieler, der auf dem Bildschirm stand und später mitspielen will, kommt **nicht** zurück, ohne das Spiel zu beenden und neu zu starten.

**Konzept: Rolle ist eine Lobby-Eigenschaft, kein Start-Ereignis.**

| Situation | Was passiert | UI |
|---|---|---|
| **In der Lobby, Bildschirm will mitspielen** | Der Bildschirm wechselt in die Spieler-Rolle. Er belegt **Slot 1**, ein Client-Slot wird **nach dem nächsten Rundenende** frei (ein Slot wird nie mitten in einer Lobby gerissen — das wäre unübersichtlich). | Knopf „ICH SPIELE MIT" → Slot 1 erscheint in der Spielerliste; Kopfzeile wechselt zu „DU SPIELST MIT (P1)". |
| **In der Lobby, Spieler will auf den Bildschirm** | Ein Client kann sich zum **Beobachter** umschalten: er gibt seinen Slot frei und sieht ab jetzt nur die Welt (kein Joystick, keine Feuer). | Im Handy-Lobby: Menü → „NUR ZUSCHAUEN". Am TV-Overlay: „DU SCHAUST ZU". |
| **Während einer laufenden Runde** | **Gesperrt.** Rolle und Slot sind in der Runde fest. | Hinweis-Toast: „Rollenwechsel ist erst zwischen den Runden möglich." (2 s, `#FAD12E`) |
| **Beim Verlassen der Couch** | `leave_lobby()` → alle Rollen zurück auf Ausgangslage. | — |

**Warum „Ich spiele mit" erst nach dem Rundenende wirkt:** Ein Rollenwechsel mitten in der Lobby würde die Slot-Zuordnung verschieben und damit die Ready-Liste entwerten (wer ist jetzt P1?). Die Verschiebung „ein Slot bleibt bis zum Rundenende belegt" ist eindeutig und für alle sichtbar.

> **Annahme A-3 (begründet):** Der Nutzer hat „Bildschirm = großes Lobby-Fenster" festgelegt, aber nicht, ob der Bildschirm auch **mitspielen** kann. Der Ist-Code kennt `role_bildschirm` als binäre Entscheidung (`my_slot = 0 if role_bildschirm else 1`, `gm_mp_sync.gd:80`). Ich lege deshalb die **beide Rollen in einer Lobby** als Zielbild fest, weil die Spielerzahl (max. 4) ohnehin Slots 1..4 kennt und der Bildschirm sonst strukturell ausgeschlossen wäre. Falls der Nutzer lieber „Bildschirm = reine Anzeige" will, ist das eine Einzeiler-Bedingung (Rolle nur zwischen Runden änderbar), die Architektur trägt beides.

### 5.2 Wechsel des Spielmodus (Endlos / Runden / Challenge)

| Aspekt | Endlos | Runden | Challenge |
|---|---|---|---|
| Regel | Wellen kommen ohne Ende, nach jeder Welle 3 Karten zur Wahl | 30 feste Runden, Boss am Ende, kein Level-Up | festes Ziel, eigener Fortschritt |
| Ist-Code | `game_mode = 0` | `game_mode = 2` | `chal_active = true`, `chal_id` (`challenge_run.gd`) |
| Runden-Difficulty | `difficulty` 0..3 (`Balance.STUFEN`) | `round_difficulty` (`Rounds.DIFFICULTY_STUFEN`: leicht/normal/schwer/hart) | `chal_stufe` (leicht/normal/hart) |
| Multiplayer-Fähigkeit | voll (Host setzt `h_send_init`) | voll (Host setzt `h_send_init`) | **Ist-Zustand: Challenge startet nicht über den MP-Kern** — `chal_start(id, stufe)` läuft lokal (`challenge_page.gd:337`) |

**Konzept für die Lobby:**

- Modus wird wie Grad behandelt: **symmetrisches Feld**, jeder darf umstellen, letzte Änderung gewinnt, sofort für alle sichtbar.
- **Herausforderung (Challenge) braucht eine Challenge-Instanz.** Ein Modus-Wechsel auf „CHALLENGE" ohne ausgewählte Challenge ist nicht sinnvoll. Deshalb:
  - Die Lobby zeigt unter dem Modus-Toggle eine **Challenge-Auswahlzeile**: 3–6 Challenge-Karten (Name + Ziel + Stufensterne), horizontal scrollbar, 200×120 px pro Karte.
  - Ist keine Challenge ausgewählt, ist der Modus-Toggle „CHALLENGE" **gesperrt** (ausgegraut, Tooltip „Erst eine Challenge wählen").
  - Wird eine Challenge gewählt, aktiviert sich der Toggle „CHALLENGE" und die **Stufen-Auswahl** wechselt von 4 (LEICHT/NORMAL/SCHWER/HARDCORE) auf 3 (LEICHT/NORMAL/HART) — das entspricht exakt `Rounds.DIFFICULTY_STUFEN` und `chal_stufe`.
  - **Umgesetzt wird in v1 die Auswahl einer Einzel-Challenge per Karte; eine Challenge-Auswahl am Handy ist bewusst nicht Teil v1** (Annahme A-4: die Lobby-Challenge-Auswahl ist Bildschirm-only, weil 6 Challenge-Karten am Daumen unbedienbar sind; die *Schwierigkeitsstufe* der Challenge ist am Handy veränderbar).

**Was passiert bei Modus-Wechsel während einer laufenden Runde?**

| Regel | Wert | Begründung |
|---|---|---|
| Modus/Grad/Karte im Run | **gesperrt** | Die Welt ist bereits aufgebaut (Seed, Biom, Kisten-Zonen). Ein Moduswechsel im laufenden Spiel würde die Simulation zerreißen. |
| Sichtbarkeit der Sperre | Modus-/Grad-Toggle sind im Run **ausgeblendet**, im Pause-Menü **ausgegraut** mit Text „Geändert wird nur in der Lobby" | keine toten Knöpfe ohne Erklärung |
| Erlaubte Ausnahme | **Keine.** Auch nicht der Host. | Konsistent mit „kein Host-Veto" — es gilt für alle gleich |
| Nächster Änderungszeitpunkt | Beim Rundenende (Runden-Modus) bzw. beim Rückkehr in die Lobby (Endlos) | Die Lobby ist der einzige Ort, an dem Settings gelten |

### 5.3 Wie man den Couch-Modus verlässt

| Ausstieg | Weg | Folge | Bestätigung? |
|---|---|---|---|
| **Lobby verlassen** | Bildschirm: „LOBBY VERLASSEN"; Handy: „VERLASSEN" | `leave_lobby()` → `NetManager.leave()` → `current_state = MENU` → Startbildschirm. Der Host beendet damit **alle** verbundenen Handys (ENet-Server stoppt). | **Ja**, wenn Host: „Alle Handys trennen? [JA] [ABBRECHEN]" — Modal 2 Sekunden. Beim Client: keine (nur dieses Gerät). |
| **Runde verlassen** | Pause-Menü → „LOBBY VERLASSEN" (nach dem Tod: „RUNDE VERLASSEN") | Der Client trennt sich; der Host **beendet die Runde für alle** und kehrt in die Lobby zurück. | Ja, Modal. |
| **App beenden / WLAN weg** | — | Slot bleibt **20 s warm** (`SLOT_WARM_SEK = 20`, `mp_net.gd:25`) — bei Reconnect innerhalb von 20 s wird der Slot mit Namen und Bereitschaft wiederhergestellt. | — |
| **Couch-Modus ganz verlassen** | Startbildschirm → andere Kachel (SPIELEN, SHOP …) | Die Rolle bleibt gespeichert (`role.cfg`), der MP-Kern wird sauber beendet. | nein |

**Wichtig für das Verlassen:** Beim Verlassen muss der Bildschirm **explizit** sagen, was passiert — „Alle Handys trennen". Ein unbeschrifteter „VERLASSEN"-Knopf am Handy (dort klein und unauffällig platziert) wird sonst versehentlich gedrückt und die Gruppe verliert die Verbindung. Deshalb: Handy-Knopf klein, Screen-Modal mit klarer Folge.

---

## 6. Startkachel-Umbenennung (A6)

### 6.1 Ist

```gdscript
# project/scripts/ui/pages/start_screen.gd:393
{ "id": "lan", "text": "LAN SPIEL", "col": Color(0.18, 0.66, 0.40), "cb": host._open_lan_panel },
```

### 6.2 Soll

| Feld | Wert |
|---|---|
| **Neuer Text** | **„MEHRSPIELER"** |
| **Untertitel (2. Zeile der Kachel)** | „Couch-Multiplayer" |
| **Icon** | **TV + Handy** (neue Pixel-Piktogramm-Textur `icon_multiplayer`, 96×96 px) |
| **Kachel-Farbe** | `#3DC76B` (Grün) — bleibt, passt zum Start-Button in der Lobby (visuelle Klammer) |
| **Tooltip / Hilfetext** | „Ein Bildschirm + bis zu 4 Handys im selben WLAN. Alle spielen zusammen." |
| **Englische Fassung (`loc.gd`)** | „MULTIPLAYER" (die bestehende Übersetzung „LAN GAME" wird durch „MULTIPLAYER" ersetzt) |

**Alternativ, verworfen:** „BILDSCHIRMPLAY" — zu lang für die Kachel, klingt nach einem Modus, nicht nach einer Option, und benennt den Bildschirm statt des Erlebnisses.

### 6.3 Begründung

| Kriterium | „LAN SPIEL" | „MEHRSPIELER" |
|---|---|---|
| Sprache | Technik (Local Area Network) | Erlebnis (mehrere Spieler) |
| Für Nicht-Techniker verständlich | nein — „LAN?" | ja |
| Deckt Bildschirm + Handys ab | nur implizit | ja — „Mehrspieler" gilt für die ganze Gruppe |
| Skalierbar (falls später Internet-MP kommt) | **nein** — „LAN" wäre dann falsch | ja — bleibt gültig |
| Passt zur Lobby-Sprache („LOBBY", „BEREIT") | nein | ja |

**Das Icon:** TV-Monitor links mit Welt-Bild darin (Punkt-Raster + kleine Figur), Handy rechts mit Joystick-Kreis und rotem Feuerknopf, dazwischen 3 „Signal"-Bögen. Als `_draw`-Piktogramm im Stil von `rolescreen.gd` (Pikto-Klasse, `Rect2`-Konturen, Kontur `#FCCC38` 5–6 px) — konsistent mit dem Rollen-Screen, ohne neue Textur-Assets.

**Der Untertitel macht die Abgrenzung klar:** „Couch-Multiplayer" sagt explizit: *dieses WLAN, dieser Raum, zusammen*. Das grenzt gegen spätere Online-Modi ab und macht den Kachel-Klick für den Nutzer vorhersehbar.

**Begleitende Umbenennungen** (damit die Sprache konsistent bleibt):

| Alte Beschriftung | Neue Beschriftung | Wo |
|---|---|---|
| „LAN · WLAN-MULTIPLAYER" | „MEHRSPIELER · WLAN" | `lan_panel.gd:48` (Panel-Titel) |
| „HOSTEN" | „SPIEL HOSTEN" | `lan_panel.gd:85` |
| „BEITRETEN" | „MITMACHEN" | `lan_panel.gd:127` |
| „LAN SPIEL" | „MEHRSPIELER" | `start_screen.gd:393` |
| „SPIEL STARTEN" | „LOS GEHT'S" | Lobby-Startknopf (siehe §8, START-Button) |

---

## 7. Kreative UX-Ideen (8 Stück, je mit Begründung)

### Idee 1 — „Comic-Pop": Die Karte klopft an

**Was:** Wenn ein Spieler seine Bereitschaft bestätigt, **klopft seine Slot-Karte auf dem Bildschirm an** — ein 120-ms-Translate-Punch (Skalierung 1.0 → 1.06 → 1.0) plus ein 2-px-Versatz in Comic-Manier und ein kurzer „WACK"-Ton. Auf dem Handy vibriert das Gerät 40 ms.

**Warum:** „Bereit" ist im Couch-Spiel ein **soziales** Ereignis. Wer als Erster bereit ist, will das der Gruppe mitteilen, ohne zu fragen. Ein Knopfdruck, der nirgends ankommt, erzeugt die typische Couch-Situation „Wer ist noch nicht bereit?". Der Punch macht aus einem Status-Flag ein Ereignis mit Emotion.

**Umsetzung:** `Tween` auf `scale` + `position` der Karte, 120 ms, `EASE_OUT`; Sound über `SoundManager.play("pickup")` (existiert bereits).

---

### Idee 2 — „Der Änderungs-Blick": Wer hat was gedrückt?

**Was:** Jede Lobby-Einstellungsänderung wird **dem Verursacher zugeordnet und sichtbar gemacht**: der betroffene Wert blitzt 400 ms in der Spielerfarbe des Verursachers, der Slot-Avatar pulst, und ein Einzeiler nennt Täter und Änderung („⚡ MAX → SCHWER · vor 3 s"). Am Handy erscheint derselbe Einzeiler 2 s in der Kopfzeile.

**Warum:** Ohne Herkunftsnachweis fühlt sich die gemeinsame Einstellung anonym an — und anonym heißt „irgendjemand hat das kaputtgemacht". Mit Herkunft wird die Änderung zum **Gruppenereignis**: „Max hat auf Schwer gestellt" ist eine Diskussion, „Schwer ist aktiv" ist ein Diffusum. Das setzt die vom Nutzer geforderte Regel „kein Host-Veto" nicht im Konflikt, sondern **sozial** um: der letzte Entscheider ist sichtbar, es entsteht aber kein Unrechtigkeitsgefühl, weil beim nächsten Mal ein anderer drückt.

**Umsetzung:** Feld `von` im Zustand (§4.2), Farb-Puls auf der Ziel-UI, Zeitstempel im Text.

---

### Idee 3 — „Stempelkarte": Einladung statt leerer Slots

**Was:** Leere Slots P3/P4 werden nicht als graue Kästen gezeigt, sondern als **gestempelte Einladungskarten** („HIER FREI — Handy hier halten") mit schrägem Stempel-Blick, abgeschnittenen Ecken und einem pulsierenden Goldrand. Sobald ein Handy beitritt, **reißt** die Karte mit einem Papier-Sound auf und wird zur Spielerkarte.

**Warum:** Leere Slots sind in Couch-Spielen eine Einladung — das nächste Familienmitglied nimmt das freie Handy. Ein leerer Rahmen liest sich als „hier ist nichts". Der Stempel macht aus dem Leerraum eine **Einladung mit Erwartung** und erklärt nebenbei, was passiert, wenn jemand beitritt. Der „Ausriss" beim Beitritt ist die Belohnung: die Karte wird zum lebenden Beweis, dass jemand dazugekommen ist.

**Umsetzung:** `_draw`-Panel mit 4 abgeschnittenen Ecken, Outline `#FAD12E` 3 px, Puls 1.6 s Schleife; Wechsel auf „gerissen" per `_draw`-Variante + `SoundManager.play("chest_open")`.

---

### Idee 4 — „Der Blick in die Karte": Live-Mini-Map statt statischem Bild

**Was:** Die Karten-Vorschau im Bildschirm-Lobby ist **kein Bild**, sondern eine echte, im Hintergrund gerenderte Mini-Map der gewählten Karte (Top-down, 480×270, 20 % Deckkraft), auf der die Spieler-Slots als farbige Punkte einblenden. Beim Wechsel der Karte wechselt das Bild **animiert** (Cross-Fade 300 ms).

**Warum:** „ERDE" sagt einem Nicht-Spieler nichts. Eine Mini-Map sagt „hier ist eine Wiese, hier sind Häuser, hier spawnen Monster". Der Spieler weiß vor dem Start, was ihn erwartet — das ist bei Couch-Spielen der Moment, in dem die Gruppe „das nehmen wir" oder „lass uns was anderes". Der Cross-Fade beim Wechsel macht den Kartenwechsel zu einem Ereignis statt zu einem Umschalten.

**Umsetzung:** Sub-Viewport (256×144) auf die Karte, `TextureManager`-Vorschau; Cross-Fade über zwei gestapelte `TextureRect` mit `modulate.a` 0↔1.

---

### Idee 5 — „Lampen-Countdown": 3-2-1-CHARGE statt harter Start

**Was:** Beim Drücken von „LOS GEHT'S" läuft auf dem Bildschirm ein **Countdown 3 · 2 · 1 · CHARGE** (jede Zahl 700 ms, Scale-Punch 0.6 → 1.15 → 1.0, eigener „Tick"-Ton pro Ziffer, auf „CHARGE" ein lauter Fanfarre + Bildschirm-Blitz). **Alle Handys zeigen denselben Countdown groß in der Mitte** und vibrieren bei „CHARGE".

**Warum:** Der Start ist der einzige Moment, in dem alle Geräte synchron sein müssen — und der Moment, in dem ein zu schneller Start das Chaos beginnt. Der Countdown gibt **3 Sekunden Vorlauf**, in dem das letzte Handy noch „BEREIT" drücken kann, ohne die Runde zu sabotieren. Er synchronisiert die Gruppe ohne Text, und der „CHARGE"-Moment mit Blitz und Ton ist der komische Höhepunkt, den Couch-Spiele brauchen.

**Umsetzung:** `Timer`/`Tween`-Kette, `show_banner()`-Variante, `SoundManager.play("start")`; Handys empfangen den Countdown über die Lobby-State-Nachricht (`countdown_phase`).

---

### Idee 6 — „Farbcode als Identität": Slot-Farbe zieht durch die ganze Oberfläche

**Was:** Die Spielerfarbe (aus `PLAYER_COLORS`, 10 Stück) ist **die** Identität eines Slots und zieht sich durch **alle** Ebenen: Spieler-Chip in der Lobby, Ready-Punkt, Änderungs-Blitz, Countdown-Halo, Namensschild im Runde-HUD, Farbring um den eigenen Avatar auf dem Handy.

**Warum:** In einem Spiel mit 4 Bildschirmen, einem TV und 4 Handys ist die Frage „wer bin ich?" permanent. Name und Slot-Nummer allein reichen nicht, wenn „Lina" auf dem Handy und „LINA" auf dem TV in zwei Schriften und Farben stehen. Ein einziger, durchgehender Farbcode macht die Zuordnung **instinktiv** — in 0,2 s statt 2 s. Zusätzlich ist er die Grundlage für Idee 2 (Herkunftsnachweis) und Idee 5 (Halo).

**Umsetzung:** Eine Funktion `slot_farbe(slot) -> Color` als einzige Quelle (statt `PLAYER_COLORS[(slot-1) % 6]` an 5 Stellen zu verstreuen).

---

### Idee 7 — „Onboarding-Tafel": Das Handy erklärt sich selbst

**Was:** Beim **ersten** Beitritt eines Handys (erkennbar am `SLOT_TOKEN`, der noch nicht in `user://mp_token.cfg` stand) zeigt das Handy für **5 Sekunden** eine schwebende Tafel über der Lobby: „1️⃣ Du bist Spieler X · 2️⃣ Tippe BEREIT, wenn du soweit bist · 3️⃣ Alle spielen in derselben Welt." Danach blendet sie aus; ein kleiner „?"-Knopf oben rechts bringt sie jederzeit zurück. Beim **zweiten** Beitritt entfällt die Tafel.

**Warum:** Der Couch-Flow hat genau eine schwierige Stelle: **das Handy muss wissen, dass es ein Controller ist und keine zweite Welt**. Wer zum ersten Mal beitritt, erwartet ein Spiel-Bild und sieht stattdessen eine Lobby — das ist der Moment, in dem Couch-Spiele scheitern. Eine 5-Sekunden-Tafel, die die drei einzigen relevanten Dinge sagt, erspart die elfte Erklärung beim ersten Spiel. Der „?"-Knopf ist die Versicherung, falls jemand später fragt.

**Umsetzung:** `handy_lobby`-Overlay, `first_join`-Flag aus `mp_net.gd` (`_slot_token` neu), `Tween` für Ein-/Ausblendung.

---

### Idee 8 — „Leere- und Fehlerzustände": Die Lobby ist auch bei 0 Handys gut

**Was:** Die Lobby hat **fünf** definierte Sonderzustände, jeder mit eigenem Text, Farbe und Vorschlag:

| Zustand | Anzeige | Farbe | Vorschlag |
|---|---|---|---|
| **0 Handys verbunden** | Großes „Scannen…" mit WLAN-Icon + IP + Port + Join-Code (4 Ziffern) | `#8CF2FF` | „Auf dem Handy: MEHRSPIELER → MITMACHEN" |
| **WLAN-Blockade** | „Kein Host gefunden" + Hinweis „Falsches WLAN? Broadcast blockiert?" + manueller IP-Pfad | `#EB3B4D` | „IP von Handynummer eingeben" |
| **Handy getrennt** (Slot kalt) | Slot-Karte grau, „getrennt · 12 s" | `#94A3B8` | Slot wird nach 20 s freigegeben |
| **Host getrennt** | Fullscreen-Overlay „Der Bildschirm ist weg" + Retry-Button | `#EB3B4D` | „Erneut suchen" |
| **Challenge ohne Auswahl** | Modus-Toggle „CHALLENGE" gesperrt + Tooltip | `#3A4361` | „Erst eine Challenge wählen" |

**Warum:** Der häufigste real-world Failure im Couch-Modus ist **nicht** das Spiel, sondern die Verbindung. Ein leeres „LOBBY"-Fenster ohne Erklärung erzeugt genau das falsche Verhalten: der Nutzer startet das Spiel auf dem Handy **neu**, weil er denkt, es sei nichts passiert. Ein eigener, gestalteter Leerzustand mit konkreter nächsten Aktion spart 90 % der Support-Fragen. Er ist der Unterschied zwischen „technisch funktioniert" und „funktioniert für Menschen".

**Umsetzung:** Zustands-Enum `LobbyZustand { WARTE, SUCHE, FEHLER, VERBUNDEN, START }`; jeder Zustand steuert ein eigenes Panel im selben Layout-Raster (kein Neuaufbau).

---

## 8. Layout-Spezifikation mit Zahlen

### 8.1 Grundlagen, Tokens, Skalierung

| Thema | Wert | Quelle / Begründung |
|---|---|---|
| **Bildschirm-Designfläche** | 1920 × 1080 px, alle Koordinaten in diesem Raum | identisch zu `rolescreen.gd` (`_world.size = Vector2(1920,1080)`) |
| **Bildschirm-Skalierung** | `k = min(vp.x/1920, vp.y/1080)`, uniform, zentriert | `rolescreen.gd:_fit()` — verhindert Abschneiden auf 20:9 (B188-17) |
| **Handy-Designfläche** | 1600 × 900 px (Querformat), alle Koordinaten in diesem Raum | `handy_hud.gd` / `handy_shop.gd` |
| **Handy-Skalierung** | `k = clamp(min(vp.y/900, vp.x/1600), 0.45, 1.60)` | `UiStyle.k()` in `ui_style.gd:53` — deckt 1600×900 bis 2712×1220 |
| **Handy-Sicherheitsrand** | 3 % der kurzen Kante | `UiStyle.SAFE_PCT = 0.03` |
| **Schrift** | Pixel-Schrift `res://assets/fonts/PixelifySans.ttf`, Fallback Standard | `UiStyle._shop_font()` |
| **Label-Outline** | immer `#0F0D1A`, Dicke 4–12 px je nach Größe | `UiStyle._make_label_settings()` |
| **Panel-Stil** | Comic-Panel: Füllung + Kontur 7 px `#0F0D1A` + Radius 4 px + Schatten (5,6)/10 px | `_comic_panel_sb()` in `ui_style.gd:221` |
| **Knopf-Stil** | Comic-Knopf: Kontur 5 px, Radius 3 px, Versatz-Schatten (5,5) | `_comic_button_sb()` in `ui_style.gd:208` |
| **Mindest-Touchfläche (Handy)** | 96 × 96 px (Basis 900-Kante), skaliert mit `k` | `UiStyle.TOUCH_MIN` |

### 8.2 Farbpalette (Hex, verbindlich)

| Rolle | Hex | Herkunft |
|---|---|---|
| Hintergrund Scrim | `#080A12` @ 0.92 | `UiStyle.BG_UNTEN` |
| Panel-Füllung | `#171F36` @ 0.98 | `UiStyle.COMIC_PAPER` |
| Kontur / Outline | `#0F0D1A` | `UiStyle.INK` |
| Akzent / Titel / Auswahl | `#FCCC38` | `UiStyle.COMIC_YELLOW` |
| Text normal | `#FFFFFF` | `UiStyle.TEXT` |
| Text gedämpft | `#C7D1E8` | `UiStyle.TEXT_DIM` |
| Erfolg / BEREIT / START | `#3DC76B` | `UiStyle.GRUEN` |
| Warnung / wartet / Änderung | `#FAD12E` | `PLAYER_COLORS[3].shirt` |
| Fehler / getrennt | `#EB3B4D` | `UiStyle.ROT` |
| Fehler tief (gesperrt) | `#9E1A24` | `UiStyle.ROT_KRITISCH` |
| Info / IP / Join-Code | `#8CF2FF` | `UiStyle.CYAN` |
| Sekundär / Modus | `#5C9EFA` | `UiStyle.BLAU` |
| Gold / Münzen | `#FFD94D` | `UiStyle.GOLD` |
| Gesperrt-Fläche | `#3A4361` | neu (abgeleitet aus `TEXT_DIM`/Panel) |

**Spielerfarben** (Slot-Farbe, aus `tex_draw.gd:365` `PLAYER_COLORS`):

| Slot | Name | Hex (shirt) | pants |
|---|---|---|---|
| P1 | BLAU | `#3399FF` | `#26408C` |
| P2 | ROT | `#E63D38` | `#732121` |
| P3 | GRUEN | `#47C752` | `#215729` |
| P4 | GELB | `#FAD12E` | `#806119` |

> Weitere 6 Farben (WEISS `#F0F0F5`, ORANGE `#FA8524`, CYAN `#33D6E0`, ROSA `#FA6BB8`, STAHL `#94A3B8`) sind über `PLAYER_COLORS` wählbar; die Lobby zeigt die 4 Slot-Varianten, das Char-Menü kann frei wählen.

### 8.3 BILDSCHIRM-LOBBY — Raster und Koordinaten (Basis 1920×1080)

| Element | x | y | w | h | Schrift | Farbe | Zustände |
|---|---|---|---|---|---|---|---|
| **Scrim** (Fullscreen) | 0 | 0 | 1920 | 1080 | — | `#080A12` @0.92 | — |
| **Lobby-Panel** | 90 | 54 | 1690 | 972 | — | `#171F36` @0.98, Kontur 7 px `#0F0D1A` | — |
| **Titel „LOBBY"** | 134 | 84 | 600 | 88 | 76 px, Outline 12 | `#FCCC38` | — |
| **Netz-Chip** (IP · Port · Ping) | 1290 | 92 | 446 | 56 | 26 px | `#8CF2FF`, Chip `#8CF2FF` @0.12, Kontur 2 px | Standard |
| **Kopftrennlinie** | 134 | 186 | 1602 | 4 | — | `#FCCC38` @0.35 | — |
| **Spaltenüberschrift „SPIELER"** | 134 | 206 | 700 | 40 | 30 px, Outline 6 | `#FCCC38` | — |
| **Unterstrich Überschrift** | 134 | 250 | 700 | 3 | — | `#FCCC38` @0.45 | — |
| **Slot-Karte P1** | 134 | 264 | 340 | 150 | s. 8.5 | s. 8.5 | Standard / Hover / Bereit / Frei / Getrennt |
| **Slot-Karte P2** | 494 | 264 | 340 | 150 | " | " | " |
| **Slot-Karte P3** | 134 | 434 | 340 | 150 | " | " | " |
| **Slot-Karte P4** | 494 | 434 | 340 | 150 | " | " | " |
| **Überschrift „MODUS"** | 134 | 610 | 700 | 36 | 26 px | `#FCCC38` | — |
| **Modus-Toggle ENDLOS** | 134 | 652 | 220 | 76 | 28 px | s. 8.6 | s. 8.6 |
| **Modus-Toggle RUNDEN** | 374 | 652 | 220 | 76 | 28 px | " | " |
| **Modus-Toggle CHALLENGE** | 614 | 652 | 220 | 76 | 28 px | " | " (gesperrt ohne Challenge) |
| **Überschrift „SCHWIERIGKEIT"** | 134 | 744 | 700 | 36 | 26 px | `#FCCC38` | — |
| **Grad-Toggle LEICHT** | 134 | 786 | 160 | 76 | 22 px | s. 8.6 | s. 8.6 |
| **Grad-Toggle NORMAL** | 314 | 786 | 160 | 76 | 22 px | " | " |
| **Grad-Toggle SCHWER** | 494 | 786 | 160 | 76 | 22 px | " | " |
| **Grad-Toggle HARDCORE** | 674 | 786 | 160 | 76 | 22 px | " | " |
| **Änderungs-Feed** | 134 | 872 | 700 | 44 | 24 px | `#FAD12E` (Blitz) / `#C7D1E8` | Standard / Blitz |
| **Überschrift „KARTE"** | 860 | 206 | 430 | 40 | 30 px | `#FCCC38` | — |
| **Mini-Map-Fläche** (16:9) | 860 | 254 | 430 | 242 | — | Karte @0.35 + Spielerpunkte | Leer / Gefüllt |
| **Pfeil „◀" Karte** | 868 | 350 | 48 | 48 | 28 px | `#FCCC38` | Standard / Hover |
| **Pfeil „▶" Karte** | 1134 | 350 | 48 | 48 | 28 px | `#FCCC38` | Standard / Hover |
| **Kartenname** | 860 | 506 | 430 | 40 | 30 px | `#FFFFFF` | — |
| **Saison + Biom** | 860 | 548 | 430 | 36 | 22 px | `#C7D1E8` | — |
| **Challenge-Auswahl** (nur Modus CHALLENGE) | 860 | 592 | 430 | 120 | 20 px | `#FFFFFF` | Auswahl / Hover / Gesperrt |
| **Challenge-Karte** (je) | 860 + n×210 | 592 | 200 | 120 | 20 px | `#171F36`, Kontur 3 px `#3A4361` | Standard / Gewählt (`#FCCC38` 4 px) / Gesperrt |
| **Überschrift „WIRKUNG" (rechte Spalte)** | 1310 | 206 | 426 | 40 | 30 px | `#FCCC38` | — |
| **Schwierigkeits-Meter** (8 Segmente) | 1310 | 254 | 426 | 24 | — | `#3DC76B` @0.25 / aktiv `#3DC76B` | gefüllt je Stufe |
| **Wert „Gegner 1.0×"** | 1310 | 288 | 426 | 32 | 24 px | `#FFFFFF` | — |
| **Wert „Herzen 5"** | 1310 | 322 | 426 | 32 | 24 px | `#FFFFFF` | — |
| **Wert „Tempo 1.0×"** | 1310 | 356 | 426 | 32 | 24 px | `#FFFFFF` | — |
| **Wert „Münzen 1.0×"** | 1310 | 390 | 426 | 32 | 24 px | `#FFFFFF` | — |
| **Panel „LETZTE ÄNDERUNG"** | 1310 | 440 | 426 | 120 | 22 px | `#FAD12E` | Leer / gefüllt |
| **Panel „HINWEIS"** (Bedienhinweis) | 1310 | 580 | 426 | 200 | 20 px | `#C7D1E8` | — |
| **Fuß-Trennlinie** | 134 | 902 | 1602 | 3 | — | `#FCCC38` @0.25 | — |
| **Knopf „ROLLE WECHSELN"** | 134 | 926 | 300 | 76 | 24 px | `#5C9EFA` @0.30, Kontur 3 px `#5C9EFA` | Standard / Hover / Gedrückt / Gesperrt |
| **Knopf „LOBBY VERLASSEN"** | 454 | 926 | 300 | 76 | 24 px | `#9E1A24` @0.30, Kontur 3 px `#9E1A24` | Standard / Hover / Gedrückt |
| **Statuszeile** (x/4 bereit) | 790 | 926 | 460 | 76 | 26 px, 2 Zeilen | `#FFFFFF` / `#C7D1E8` | — |
| **START-Knopf „▶ LOS GEHT'S"** | 1290 | 916 | 446 | 94 | 40 px | `#3DC76B`, Text `#0F0D1A`, Kontur 5 px `#0F0D1A` | Standard / Hover / Gedrückt / **Gesperrt** (disabled) |
| **Countdown-Overlay** (Start) | 560 | 240 | 800 | 600 | 220 px „3" / „CHARGE" 120 px | `#FCCC38` | — |

**Raster:** Panel x=90…1780 (1690 px), y=54…1026 (972 px). Innenrand horizontal 44 px (134…1736), vertikal 30 px oben / 24 px unten.
Drei Spalten: **links** 134–834 (700 px) · **Mitte** 860–1290 (430 px) · **rechts** 1310–1736 (426 px). Spaltenabstand 26 px (links→Mitte) bzw. 20 px (Mitte→rechts).

**Abstände (Gap-Regeln):** Slot-Karten 20 px (Raster 2×2), Toggles 20 px, Modus↔Grad-Blöcke 16 px (Titelzeile 26 px + 10 px), Karten-Pfeile 48 px, Panelspalten 20–26 px, Panel-Innenrand 44 px horizontal / 30 px vertikal.

### 8.4 HANDY-LOBBY — Raster und Koordinaten (Basis 1600×900, `k`-skaliert)

| Element | x | y | w | h | Schrift | Farbe | Zustände |
|---|---|---|---|---|---|---|---|
| **Hintergrund** | 0 | 0 | 1600 | 900 | — | `#080A12` @1.0 (deckend, kein Weltbild) | — |
| **Kopf-Avatar** (eigenes Profil) | 24 | 16 | 64 | 64 | — | Spielerfarbe | — |
| **Eigener Name** | 104 | 18 | 420 | 50 | 38 px | `#FFFFFF` | — |
| **Slot-Chip „(P2)"** | 104 | 66 | 150 | 34 | 20 px | Spielerfarbe @0.20, Kontur 2 px | — |
| **Änderungs-Blitz (Kopf)** | 760 | 26 | 816 | 42 | 26 px, rechtsbündig | `#FAD12E` | Leer / sichtbar 2 s |
| **Kopf-Trennlinie** | 0 | 96 | 1600 | 3 | — | `#FCCC38` @0.30 | — |
| **Info-Zeile Karte** (read-only) | 40 | 118 | 1520 | 42 | 34 px | `#FFFFFF` | — |
| **Info-Zeile Grad** (read-only) | 40 | 166 | 1520 | 42 | 34 px | `#FFFFFF` | — |
| **Überschrift „MODUS"** | 40 | 262 | 400 | 34 | 24 px | `#FCCC38` | — |
| **Modus-Toggle ENDLOS** | 40 | 302 | 300 | 130 | 34 px | s. 8.6 | s. 8.6 |
| **Modus-Toggle RUNDEN** | 360 | 302 | 300 | 130 | 34 px | " | " |
| **Modus-Toggle CHALLENGE** | 680 | 302 | 300 | 130 | 34 px | " | " (gesperrt ohne Challenge) |
| **Überschrift „SCHWIERIGKEIT"** | 40 | 452 | 600 | 34 | 24 px | `#FCCC38` | — |
| **Grad-Toggle LEICHT** | 40 | 492 | 220 | 120 | 30 px | s. 8.6 | s. 8.6 |
| **Grad-Toggle NORMAL** | 276 | 492 | 220 | 120 | 30 px | " | " |
| **Grad-Toggle SCHWER** | 512 | 492 | 220 | 120 | 30 px | " | " |
| **Grad-Toggle HARDCORE** | 748 | 492 | 220 | 120 | 30 px | " | " |
| **Mitspieler-Ampel** (Punkte) | 40 | 630 | 640 | 60 | 22 px + 4 Punkte 28 px | `#3DC76B` / `#FAD12E` / `#3A4361` | — |
| **Knopf „VERLASSEN"** | 24 | 780 | 170 | 92 | 24 px | `#9E1A24` @0.35, Kontur 3 px | Standard / Hover / Gedrückt |
| **Status-/Hinweiszeile** | 220 | 780 | 1000 | 92 | 26 px | `#C7D1E8` | — |
| **BEREIT-Knopf** | 1290 | 690 | 290 | 180 | 44 px | s. 8.6 | s. 8.6 (Standard/Hover/Gedrückt/Bereit/Gesperrt) |
| **Countdown** | 680 | 300 | 240 | 240 | 160 px | `#FCCC38` | — |
| **Onboarding-Tafel** (1. Beitritt) | 120 | 240 | 1360 | 300 | 28 px | `#171F36`, Kontur 4 px `#FCCC38` | Einblenden 400 ms / aus 400 ms |
| **„?"-Knopf** (Tafel zurück) | 1520 | 18 | 56 | 56 | 30 px | `#3A4361` @0.5 | Standard / Hover |

**Daumen-Zonen-Prüfung (Querformat):** links-unterer Quadrant = Modus/Grad (x 40–980, y 302–612) — 44 % der Bildhöhe; rechter Daumen = BEREIT (x 1290–1580, y 690–870) — 44–97 % der Bildhöhe, 80–99 % der Bildbreite. Alles Interaktive liegt **unterhalb y = 262** (29 % von oben frei) und **innerhalb 3 % Sicherheitsrand** (Safe-Area links 24 px ≈ 1.5 %, rechts 1580–1600 = 20 px ≈ 1.3 %).

### 8.5 Slot-Karte im Detail (beide Geräte)

| Feld | Position (in Karte) | Größe | Standard | Hover | Bereit | Frei | Getrennt |
|---|---|---|---|---|---|---|---|
| Avatar-Bild | +18, +18 | 96×96 (Handy 72×72) | `player_c{c}_h{h}` | — | — | ausgegraut `#6B7280` | ausgegraut |
| Slot-Badge | +18, +18 (rechtsbündig über Avatar) | 44×34 | `#FCCC38` 24 px | — | — | `#94A3B8` | `#94A3B8` |
| Name | +132, +22 | max. 340×40 | `#FFFFFF` 30 px | — | — | `#94A3B8` | `#94A3B8` |
| Status-Chip | +132, +70 | 200×40 | „wartet" `#FAD12E` 22 px | — | „BEREIT ✓" `#0F0D1A` auf `#3DC76B` | „Frei" `#C7D1E8` 22 px, Kontur 2 px `#3A4361` gestrichelt | „getrennt" `#EB3B4D` 22 px |
| Rand der Karte | 0,0 | 340×150 | 3 px `#3A4361` | 4 px `#FCCC38` | 4 px `#3DC76B` | 3 px `#3A4361` gestrichelt (10/8 px) | 3 px `#EB3B4D` @0.5 |
| Linke Farbleiste | 0,0 | 10×150 | Spielerfarbe | — | Spielerfarbe | transparent | `#3A4361` |
| „DU"-Punkt | +306, +14 | 16×16 | `#FCCC38` (nur eigener Slot) | — | — | — | — |
| Ping (nur Bildschirm) | +132, +112 | 120×26 | `#C7D1E8` 18 px | — | — | — | — |

### 8.6 Zustandsmatrix der Toggles und Knöpfe

| Zustand | Füllung | Kontur | Textfarbe | Text | Zusatz |
|---|---|---|---|---|---|
| **Standard (nicht gewählt)** | `#5C9EFA` @0.18 (Modus) / `#3A4361` @0.55 (Grad) | 3 px `#5C9EFA` / `#3A4361` | `#FFFFFF` | normal | kein Schattenwurf |
| **Hover** | +0.14 Lighter | 4 px `#FCCC38` | `#FFFFFF` | normal | Schatten (5,5) |
| **Gedrückt** | −0.22 Darker | 4 px `#FFFFFF` | `#C7D1E8` | normal | Versatz (2,2) |
| **Gewählt (aktiv)** | `#FCCC38` @1.0 | 5 px `#0F0D1A` | `#0F0D1A` | fett | Schatten (5,5), darüber ein 4-px-Balken `#0F0D1A` |
| **Bereit (nur BEREIT-Knopf)** | `#3DC76B` @1.0 | 5 px `#0F0D1A` | `#0F0D1A` | „BEREIT ✓" | pulsierender Ring 600 ms, Ton „ok" |
| **Gesperrt (disabled)** | `#3A4361` @0.55 | 3 px `#3A4361` | `#8A93AD` | unverändert | kein Hover, kein Ton, Tooltip |
| **Gesperrt + Begründung** | wie gesperrt | 3 px `#3A4361` | `#8A93AD` | + Zeile 18 px „Erst eine Challenge wählen" | — |

**START-Knopf gesperrt:** Füllung `#3DC76B` @0.22, Kontur `#3A4361` 4 px, Text `#8A93AD`, Tooltip „Mindestens 1 Handy muss bereit sein".

### 8.7 Animationswerte

| Animation | Dauer | Kurve | Details |
|---|---|---|---|
| Slot-Karte „klopft an" (bereit) | 120 ms | `EASE_OUT` | scale 1.0 → 1.06 → 1.0, position +3 px |
| Änderungs-Blitz | 400 ms | `EASE_IN_OUT` | Füllung → Spielerfarbe @0.45 → normal |
| Karten-Cross-Fade | 300 ms | `LINEAR` | `modulate.a` 1 → 0 / 0 → 1 |
| Stempel-Puls (freier Slot) | 1600 ms Schleife | `SINE` | Outline-Alpha 0.35 ↔ 0.85 |
| Countdown-Zahl | 700 ms je Ziffer | `EASE_OUT` | scale 0.6 → 1.15 → 1.0, alpha 0 → 1 → 0 |
| „CHARGE"-Blitz | 250 ms | `EASE_OUT` | weißer Vollbild-Flash alpha 0.85 → 0 |
| Onboarding-Tafel | 400 ms ein / 400 ms aus | `EASE_OUT` | alpha + scale 0.96 → 1.0 |

### 8.8 Bild-Prompt: Bildschirm-Lobby (für qwen-image-3.0-pro)

> Fertiger englischer Prompt. Er rendert das Mockup des Bildschirm-Lobby-Fensters; die exakten Zahlen aus 8.3 gelten für die Implementierung, der Prompt beschreibt das **Bild**.

```
A flat 2D vector UI mockup of a video game multiplayer lobby screen for a couch co-op game, 16:9 landscape, 1920x1080.

STYLE: dark comic-book style. Very dark navy-black background (#080A12) with a single large dark indigo panel (#171F36) centered on screen, outlined with a thick 7px near-black ink border (#0F0D1A) and a hard offset drop shadow. Bold yellow comic accents (#FCCC38) for headings, thin yellow rules and yellow arrow buttons. Crisp flat vector shapes, no gradients, no 3D, no photorealism, no texture noise, high legibility, clean vector infographic look, generous spacing, thin uppercase sans-serif labels with dark outlines.

LAYOUT: the panel is split into three vertical columns under a title bar.
TOP BAR: on the far left a large bold yellow title reading "LOBBY". On the far right a small rounded cyan-outlined chip reading "IP 192.168.178.42 · PORT 7777". A thin yellow horizontal rule spans the full width below the title bar.

LEFT COLUMN, heading "SPIELER": four player cards arranged in a 2x2 grid. Each card is a dark rounded rectangle with a 3px muted blue-grey border and a 10px vertical color stripe on its left edge, and contains a small square cartoon hero avatar, a slot badge in the top-left corner reading "P1" / "P2" / "P3" / "P4", a white player name ("LINA", "MAX") and a status chip. The first two cards (P1 LINA, P2 MAX) show a solid green chip reading "BEREIT". The third card (P3) shows an amber chip reading "WARTET" with a muted avatar. The fourth card (P4) is empty: dashed muted outline, dimmed avatar placeholder and the word "FREI".
Below the player grid: a section heading "MODUS" with three horizontal toggle buttons reading "ENDLOS", "RUNDEN", "CHALLENGE" - the first one is highlighted: filled solid yellow with black text, the other two are dark translucent blue-grey.
Below that: a section heading "SCHWIERIGKEIT" with four smaller toggle buttons reading "LEICHT", "NORMAL", "SCHWER", "HARDCORE" - "NORMAL" is the active one, filled solid yellow with black text, the others dark and muted.
At the bottom of the left column a small amber note line with a lightning-bolt icon reading "MAX → SCHWER · vor 3 s".

MIDDLE COLUMN, heading "KARTE": a wide 16:9 preview panel showing a simple flat top-down cartoon map of a green meadow with brown paths, a few small blue-roof houses and scattered round trees, dimmed and stylized. A small yellow circular arrow button on the left edge and one on the right edge of the preview. Below the preview a white line reading "ERDE · FRÜHLING" and a smaller muted line reading "Biometre-Erde".

RIGHT COLUMN, heading "WIRKUNG": a horizontal 8-segment bar meter, the first 4 segments filled green and the rest muted. Under it four stacked small value rows reading "GEGNER 1.0x", "HERZEN 5", "TEMPO 1.0x", "MUENZEN 1.0x". Below that a small outlined panel headed "LETZTE ÄNDERUNG" containing one amber line reading "MAX → SCHWER".

BOTTOM BAR, separated by a thin yellow rule: on the left a small dark blue outline button reading "ROLLE WECHSELN", next to it a small dark red outline button reading "LOBBY VERLASSEN", in the middle a two-line status reading "2 / 4 BEREIT" and "Mindestens 1 bereit zum Start", and on the far right a large solid green button with black bold text and a play triangle reading "LOS GEHT'S".

All text must be in German and clearly legible. No watermark, no extra decorations, no characters outside the panels.
```

### 8.9 Bild-Prompt: Handy-Lobby (für qwen-image-3.0-pro, verkürzt)

```
A flat 2D vector UI mockup of a mobile game lobby screen, landscape orientation, 16:9, 1600x900.

STYLE: dark comic-book style, very dark navy-black background (#080A12), solid flat vector shapes, no gradients, no 3D, bold yellow comic accents (#FCCC38), crisp uppercase sans-serif labels with dark outlines, high legibility, thumb-friendly large buttons, lots of empty space.

LAYOUT:
TOP BAR: on the left a small square cartoon hero avatar with a blue accent ring, a white name "MAX", and a small slot chip reading "(P2)". On the far right a small amber line with a lightning bolt reading "MAX → SCHWER". A thin yellow rule under the top bar.
UPPER MIDDLE: two left-aligned muted white lines reading "ERDE · FRÜHLING" and "GRAD: NORMAL", both display-only.
MIDDLE: a small yellow heading "MODUS" above three large horizontal buttons in a row reading "ENDLOS", "RUNDEN", "CHALLENGE" - "ENDLOS" is active, filled solid yellow with black text, the other two are dark blue-grey. Below that a yellow heading "SCHWIERIGKEIT" above four large buttons in a row reading "LEICHT", "NORMAL", "SCHWER", "HARDCORE" - "NORMAL" is active, filled solid yellow with black text, the others dark and muted.
LOWER LEFT: a row of four small circular player indicators, two solid green, one amber, one dark grey.
BOTTOM LEFT: a small dark red outline button reading "VERLASSEN". Bottom center a small muted grey hint line.
BOTTOM RIGHT: one very large green rounded button with bold black text reading "BEREIT" with a white checkmark - the biggest element on the screen.

All text in German and clearly legible. The bottom-right button and the bottom-left button sit in the thumb zones. No world or gameplay image in the background. No watermark.
```

---

## 9. Offene Risiken und Grenzfälle

### 9.1 Technische Risiken

| # | Risiko | Auswirkung | Gegenmaßnahme |
|---|---|---|---|
| R1 | **Kein Ready-Bit im neuen MP-Kern.** `c_send_lobby_ready()` liegt im alten Net-Manager (`COMIC_NET=alt`). | „BEREIT" ist im aktiven Kern nicht implementierbar, ohne den Kern zu erweitern. | Ready als **eigener Zustand im Server** (`lobby_zustand.bereit`), über einen neuen Pakettyp (§4.6 Variante a). Nicht über den alten Kanal. |
| R2 | **60-Byte-Payload-Limit** des Ereigniskanals (`mp_net.gd:236`). | Vollständiger Lobby-Zustand passt nicht. | Eigener Pakettyp `P_LOBBY` (§4.6). Alternativ Zustand in 2–3 Blöcke aufteilen (Reserve-Plan). |
| R3 | **Host-authoritatives Run-Init** (`h_send_init`, `gm_mp_sync.gd:300`): der Host setzt Modus/Grad beim Run-Start. | Lobby-Werte können von den tatsächlich gespielten Werten abweichen. | Der Server übernehmen den Lobby-Zustand **unverändert** in `h_send_init` — der Client darf nichts überschreiben. Regel: Lobby-Zustand ist die Quelle, `h_send_init` ist nur der Transport. |
| R4 | **Challenge startet nicht über den MP-Kern** (`chal_start` läuft lokal, `challenge_page.gd:337`). | Modus „CHALLENGE" wäre in der Lobby wählbar, aber nicht multiplayer-fähig. | **Entweder** Challenge-Multiplayer in v1 ausschließen (Toggle gesperrt, Tooltip) **oder** `chal_id`/`chal_stufe` in `h_send_init` ergänzen. Empfehlung: v1 ausschließen, sonst wird die falsche Erwartung geweckt. |
| R5 | **Verteilte Uhr** bei „letzte Änderung gewinnt". | Falscher Gewinner bei Uhrenversatz. | Konflikt wird **über die Server-Sequenz** entschieden, nicht über Gerätezeit. Gerätezeit wird nur für die Anzeige („vor 3 s") benutzt. |
| R6 | **Falsche Modus-Werte:** Ist-Code hat `game_mode` 0/1/2, wobei 1 = Wellen **entfernt** ist (`gm_handy_shop.gd:462`) und auf ENDLOS fällt. | Ein Client mit alter Profil-Version sendet „Modus 1" → unerwartetes Ergebnis. | Der Server validiert jeden Request gegen eine Whitelist (`endlos/runden/challenge`) und lehnt alles andere **stillschweigend** ab (kein Fehler-Popup, der Zustand bleibt einfach stehen). |
| R7 | **Saison-Kopplung:** `Rounds.DIFFICULTY_STUFEN` (leicht/normal/schwer/**hart**) vs. `Balance.STUFEN` (leicht/normal/schwer/**hardcore**). | Der Grad-Wert bedeutet je nach Modus etwas anderes. | Die Lobby zeigt **einen** Grad-Begriff mit **4 Stufen** (`Balance.STUFEN`) und mappt intern auf `round_difficulty` (`hart` ↔ `schwer`). Mapping-Tabelle als Konstante im Code, Anzeige bleibt „HARDCORE". |
| R8 | **Karte/Saison im MP-Kern:** `h_send_init` überträgt `active_map` und `season_id` bereits. | — | Kein Risiko, nur Bestätigung: die Kartenwahl ist technisch bereits multiplayer-fähig. |
| R9 | **Rollenwechsel mitten in der Lobby** würde Slots verschieben. | Unübersichtliche Ready-Liste. | Rollenwechsel wirkt erst beim nächsten Rundenende (§5.1). |
| R10 | **Performance des Lobby-Rebuilds:** `lobby.gd:update_lobby()` baut alle Zeilen bei jedem Update neu auf (`queue_free` + Neubau). | Bei 20 Hz Snapshot-Update flackert die Lobby. | Rebuild nur bei **Zustandsänderung** (Vergleich des Zustands-Hashes), nicht pro Snapshot. 4 Karten + 10 Felder = unkritisch, wenn nicht pro Frame. |

### 9.2 UX- und Nutzungsrisiken

| # | Risiko | Auswirkung | Gegenmaßnahme |
|---|---|---|---|
| R11 | **„Letzte Änderung gewinnt" erzeugt Face-Konflikte** (zwei Leute drücken gleichzeitig „SCHWER" und „HARDCORE"). | Kurze Frustration, Gefühl von Willkür. | Sichtbare Herkunft (Idee 2) + 400-ms-Cooldown pro Gerät + Der letzte Vorschlag bleibt aktiv, sodass niemand „zurücksetzen" muss. Kein erneutes Nachfragen. |
| R12 | **Zu viele Änderungen** (Hot-Spotting-Gerät in der Hand). | Die Lobby springt dauernd um. | Rate-Limit 8/s + Heartbeat 1 Hz + alle Werte bleiben sichtbar, es fliegt nichts weg. |
| R13 | **Falsche Erwartung „Bildschirm spielt mit"**. | Enttäuschung, wenn der Bildschirm nur zuschaut. | Der Bildschirm zeigt in der Lobby explizit „DU SCHAUST ZU" bzw. „DU SPIELST MIT (P1)" in der Kopfzeile. |
| R14 | **Handy in Hochformat** (Sensor Landscape ist erzwungen, `handy_hud.gd:5`). | Overlay passt nicht. | Es wird **kein** Hochformat-Zweig gebaut; das Projekt erzwingt Querformat. Falls doch: 90°-Hinweis-Overlay. |
| R15 | **Kleine Display-Ausschnitte** ( Notch, 20:9). | Bedienelemente liegen im Notch. | 3 % Safe-Area (`UiStyle.SAFE_PCT`) + Daumen-Zonen-Prüfung (§8.4). |
| R16 | **„FREI"-Slots werden als Fehler gelesen.** | Nutzer denkt, das Handy sei kaputt. | Stempelkarte mit Einladungstext (Idee 3) + Kopfzeile „Scanne nach Handys…". |
| R17 | **Host verlässt die Lobby → alle Handys fallen.** | Runde unerwartet beendet. | Beim Verlassen Modal „Alle Handys trennen?" + auf den Handys ein Hinweis „Der Bildschirm hat die Lobby verlassen". |
| R18 | **Bereitschaft wird nie gesetzt** (alle warten auf jemanden). | Runde startet nie. | START-Button aktiv ab **1** bereitem Handy (nicht „alle") + Countdown sichtbar, sobald der Host startet, mit 3 s Vorlauf zum Nachklicken. |
| R19 | **Viele Karten im Challenge-Modus.** | Unübersichtliche Auswahl. | Challenge-Auswahl horizontal scrollbar, max. 6 sichtbar, Auswahl pro Karte. |
| R20 | **Altlast im Netzwerk-Code:** alter Net-Manager parallel aktiv (`COMIC_NET=alt`). | Zwei Lobby-Implementierungen, Verwirrung. | Die neue Lobby ersetzt den alten Pfad vollständig; der alte wird nur noch für den Legacy-Testpfad gepflegt. |

### 9.3 Grenzfälle, die explizit entschieden sind

| Grenzfall | Entscheidung |
|---|---|
| Host startet, während ein Handy noch „wartet" | Start ist erlaubt (≥1 bereit genügt). Das nicht-bereite Handy wird **trotzdem** mitgenommen und spawnt in der Runde — Bereitschaft steuert nur, **wer den Startknopf bedienen darf**, nicht die Teilnahme. Das ist die fairste Couch-Regel. |
| Letztes Handy verbindet sich **während** des Countdowns | Es wird **nicht** mehr aufgenommen (Cutoff bei Countdown-Start). Es sieht „Die Runde läuft schon" und wartet auf die nächste Lobby. |
| Zwei Handys verbinden sich gleichzeitig | Slots werden serverseitig in Eingangsreihenfolge vergeben (2, 3, 4). Kein Konflikt. |
| Ein Handy wechselt den Grad, während der Host gerade den Start drückt | Der letzte Server-Request gewinnt. Gewinnt der Grad-Wechsel, startet die Runde mit dem neuen Grad; der Countdown gibt 3 s Puffer. |
| Gerät wechselt die Rolle „Bildschirm → Spieler" | Slot 1 wird belegt; ein Client-Slot bleibt bis zum Rundenende belegt (§5.1). |
| Einstellung wird im Run geändert | Gesperrt, mit Begründung im UI (§5.2). |
| Der Bildschirm zeigt „0 Handys" | Leerzustand mit Join-Anleitung (§7, Idee 8), START gesperrt. |
| Handy-Version älter als Bildschirm-Version | Der Server sendet den vollen Zustand; die alte Version kennt unbekannte Felder nicht und ignoriert sie. Solange die alten Version „Modus/Grad/Bereit" nicht kennt, ist sie nicht startfähig → Fehlermeldung „Bitte App aktualisieren". |
| Zwei Geräte mit **demselben Namen** | Zulässig; die Slot-Nummer macht sie unterscheidbar, die Slot-Farbe trennt sie zusätzlich. |

### 9.4 Nicht entscheidbare Punkte (Klärung durch den Nutzer erwünscht)

| # | Frage | Mein Vorschlag | Auswirkung, wenn anders |
|---|---|---|---|
| F1 | Startet der Bildschirm mit **automatisch** oder manuell? | **Automatisch** — die Lobby erscheint direkt nach HOSTEN (A1). | Bei manuell: ein zusätzlicher „Lobby öffnen"-Schritt. |
| F2 | Muss der Bildschirm **mitspielen** können? | **Ja** (Annahme A-3). | Bei „Nein": Bildschirm belegt nie einen Slot, Lobby zeigt ihn nur als Zuschauer. |
| F3 | Darf der **Grad** während der Lobby mehrfach gewechselt werden? | **Ja**, beliebig, letzte Änderung gewinnt. | Bei „einmalig": Sperre nach dem ersten Setzen. |
| F4 | Ist Challenge-Multiplayer in v1 drin? | **Nein** — Toggle gesperrt (R4). | Bei „Ja": `chal_id`/`chal_stufe` müssen in `h_send_init`. |
| F5 | Soll die Lobby **vor jeder** Runde erscheinen, auch nach einem Rundenende? | **Ja** — automatisch nach jeder Runde. | Bei „Nein": Rückkehr direkt ins Spiel. |

---

## 10. Selbst-Checkliste A1–A7

| Anforderung | Erfüllt? | Wo im Dokument |
|---|---|---|
| **A1** Vor JEDER Runde erscheint ein schickes Lobby-Fenster; Run startet erst nach Start-Bestätigung | **Ja** | §2.1–2.5 (Panel-Aufbau, Wireframe), §2.4 Ablauf (Schritt 3 + 7), §7 Idee 5 (Countdown), §8.3 komplette Koordinatenliste, §9.4 F1/F5 |
| **A2** Mitspieler sichtbar (Slot, Name, Farbe, bereit/frei) | **Ja** | §2.3 E5, §2.5 Slot-Karten (Slot-Badge, Name, Farbleiste, Status-Chip, frei/verbunden/getrennt), §8.2 Spielerfarben, §8.5 Detailwerte |
| **A3** Karte + Schwierigkeit + Modus sichtbar | **Ja** | §2.3 E6/E7/E8 (Mini-Map, Modus-Toggles, Grad-Toggles + Messwerte), §8.3 Zeilen „Mini-Map-Fläche", „Modus-Toggle", „Grad-Toggle", „Schwierigkeits-Meter", §7 Idee 4 |
| **A4** JEDES Gerät kann Spielmodus UND Schwierigkeit einstellen | **Ja** | §4.2 (symmetrische Felder), §4.3 (T1/T2/T3, jede Richtung), §4.4 (Debounce/Rate-Limit), §3.3 H3/H4 (Handy-Toggles), §4.7 (Sichtbarkeit der Herkunft) |
| **A5** Modus-Wechsel-Konzept (Rolle Bildschirm↔Spieler + Spielmodus) | **Ja** | §5.1 Rollenwechsel inkl. Sperre im Run, §5.2 Spielmodus-Wechsel inkl. Challenge-Sonderfall, §5.3 Verlassen des Couch-Modus, §5.2 Tabelle „gesperrt im Run" |
| **A6** Startkachel umbenennen | **Ja** | §6.2 „MEHRSPIELER" + Untertitel + Icon + Farbe + Tooltip, §6.3 Begründung + begleitende Umbenennungen |
| **A7** Ist→Soll + kreative UX-Ideen | **Ja** | §1.1 Ist-Zustand (mit Datei:Zeile), §1.2 Was fehlt (L1–L9), §1.3 Nicht-Ziele, §7 acht UX-Ideen mit Begründung |

**Vollständigkeit der Struktur (Vorgabe aus dem Brief):**

| Abschnitt | Status |
|---|---|
| 1. Ist → Soll | ✅ §1 |
| 2. Lobby-Fenster am Bildschirm (Wireframe + Elemente) | ✅ §2 |
| 3. Handy-Lobby reduziert (Wireframe + Bedienelemente + Begründung) | ✅ §3 |
| 4. Live-Sync-Mechanik (wer sendet was, Konfliktregel, Rate-Limit, Beitritt) | ✅ §4 |
| 5. Modus-Wechsel (Rolle + Spielmodus, Sperre, Verlassen) | ✅ §5 |
| 6. Startkachel-Umbenennung | ✅ §6 |
| 7. 5–8 kreative UX-Ideen mit Begründung | ✅ §7 (8 Ideen) |
| 8. Layout-Spezifikation mit Zahlen (getrennt Bildschirm/Handy, Hex, Schrift, Zustände) + Bild-Prompts | ✅ §8 (8.3 Bildschirm, 8.4 Handy, 8.5–8.7 Zustände/Animationen, 8.8/8.9 Prompts) |
| 9. Offene Risiken / Grenzfälle | ✅ §9 |
| Selbst-Checkliste | ✅ §10 |

**Regel-Konformität:** Genau **eine** Datei geschrieben (`KONZEPT_A_MINIMAX.md`), **keine** Projektdatei geändert, **kein** Code geändert, Deutsch, Zahlen statt Prosa, Unklarheiten als begründete Annahmen A-1…A-4 und Klärungspunkte F1…F5 markiert.

---

*Ende des Konzepts A (MiniMax).*
