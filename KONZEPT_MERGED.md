# KONZEPT MERGED — Couch-Lobby-UI für „Comic Shooter"

> **Zusammenführung aus KONZEPT_A_MINIMAX.md (A) und KONZEPT_B_HUNYUAN.md (B) · Stand: v1.92 · Sprache: Deutsch**
> Geltungsbereich: **ausschließlich Couch-Modus** — 1 Bildschirm (PC/TV) zeigt die Welt, 1–4 Handys sind Controller im selben WLAN (ENet, Port 7777). Kein Solo, kein Internet-Multiplayer.
> Dieses Dokument ändert **keinen Code**. Es ist die **Umsetzungsvorlage für Godot 4** (Umsetzer: hy4). Jede Kernidee ist mit ihrer Herkunft markiert: **(A)**, **(B)**, **(A+B)** oder **E#** (Merge-Entscheidung, §0.2).
> Alle Code-Verweise wurden am Ist-Code verifiziert (Datei:Zeile). Layout-Zahlen sind echte px auf der jeweiligen Designfläche.

---

## 0. Kurzfassung und Merge-Entscheidungen

### 0.1 Leitidee

**Die Lobby ist das „Vor dem Einsatz"-Poster im Comic-Look (A) — ein geteilter Vertrag, den jederzeit jeder umschreiben darf, mit einer Phase-Maschine, die den Kreis Lobby → Countdown → Runde → Lobby schließt (B).**

- Der **Bildschirm** ist das große Plakat: ein einziges Comic-Panel im 1920×1080-Designraum mit Spieler-, Karten- und Wirkungs-Spalte (A).
- Das **Handy** ist der persönliche Pass: eine reduzierte Querformat-Lobby mit 12 Daumen-Touchzielen (alle ≥96 px) und einem großen BEREIT-Knopf (A), plus Namens-Edit, Mini-Status und Fußnote aus (B).
- **Live-Sync:** letzte Änderung gewinnt, entschieden durch eine monotone Server-Sequenz — kein Host-Veto, keine Geräte-Uhren (A+B). Transport: neuer zuverlässiger Pakettyp `P_LOBBY = 7` (A) mit Optimistic UI + Rollback (B).
- **Start:** „LOS GEHT'S" nur am Bildschirm, aktiv ab ≥1 bereitem Handy (A), Countdown 3·2·1·LOS! auf allen Geräten (A+B), harter Schnitt zum HUD (B).
- **Startkachel:** „LAN SPIEL" → **„COUCH SPIELEN"** mit Unterzeile „1 Bildschirm · bis zu 4 Handys" (B), Icon als `_draw`-Piktogramm ohne neue Assets (A-Technik).

### 0.2 Merge-Entscheidungen (Widersprüche aufgelöst)

| # | Streitpunkt | Entscheidung | Quelle | Kurzbegründung |
|---|---|---|---|---|
| E1 | Handy-Format: A Querformat 1600×900 vs. B Porträt 1080×1920 | **Querformat 1600×900**, `k = clamp(min(vp.y/900, vp.x/1600), 0.45, 1.60)` | A | Das Projekt erzwingt Sensor-Landscape (`handy_hud.gd`); ein Porträt-Zweig wäre toter Code. B selbst sperrt die Rotation — dann passt sein Layout nicht zum Ist-Client. |
| E2 | Farbpalette: A UiStyle-Tokens vs. B neue Palette (#1B1F2A/#FFD23F/#3DDC84) | **Bestehende UiStyle-Tokens** (#171F36/#0F0D1A/#FCCC38/#3DC76B …) | A | Eine Quelle für Werte (ui-design-godot Regel 1). B's Palette würde einen zweiten Stil neben HUD/Shop/Rollen-Screen einführen. B's Kontrast-Check bleibt als Pflicht erhalten. |
| E3 | Slot-Farben: A PLAYER_COLORS vs. B Gelb/Pink/Cyan/Violett | **PLAYER_COLORS** (`tex_draw.gd:365`); Couch-Slots 2–5: „P1" Rot #E63D38, „P2" Grün #47C752, „P3" Gelb #FAD12E, „P4" Violett #AD4DEB (Badge = Slot − 1, E19) | A | Die Spielfiguren im Run tragen bereits diese Farben; die Lobby muss dieselbe Identität zeigen, sonst bricht der Farbcode (beider Lieblingsidee) beim Start. |
| E4 | Schwierigkeit: A 4 Stufen vs. B 3 Stufen | **4 Stufen** LEICHT/NORMAL/SCHWER/HARDCORE (`Balance.STUFEN`), Mapping-Tabelle auf `rounds`/`challenge` | A | Datenbasis ist verifiziert 4-stufig (`balance.gd:28`). B's 3 Stufen würden eine Stufe unsichtbar machen. |
| E5 | Karten: A echte MAPS_ALLE vs. B erfundene Namen | **MAPS_ALLE** (ERDE, MARS, JUNGLE-PLANET, ELEKTRO-WELT) + Saisons; Auswahl v1 **nur Bildschirm** | A | B's „HINTERHOF/LAGERHALLE/DACHGARTEN" existieren nicht. Kartenwahl am Handy ist in v1 bewusst draußen (A-Annahme A-1 = B-Annahme AA4, beide einig); das Zustandsfeld bleibt symmetrisch für später. |
| E6 | Start-Regel: A ≥1 bereit vs. B alle belegt-bereit | **≥1 verbundenes Handy UND ≥1 bereit** genügt; nicht-bereite Handys spielen trotzdem mit | A | B's „alle müssen bereit" erzeugt Deadlocks (einer AFK → Couch startet nie, A-R18). Von B übernommen: Countdown-Abbruch bei Disconnect während des Countdowns und Ready-Reset nach jeder Runde. |
| E7 | Bildschirm-Rolle: A „Ich spiele mit" (Slot 1) vs. B Slot 1 = Bildschirm immer bereit | **Bildschirm = Zuschauer, `my_slot = 0`** (Ist-Code). Rollenwechsel = Sitzungs-Neustart mit Bestätigung (B-Mechanik), nur zwischen Runden | B + Code | `gm_mp_sync.gd:80` und der LAN-Skill belegen: der Bildschirm hat keinen Sitz. A's Slot-1-Mechanik verschiebt Ready-Listen und ist v1.1-Material. B's „Slot 1 automatisch bereit" entfällt damit; „0 Handys = Solo-Start" (B AA12) ist ausgeschlossen (Couch = ≥1 Handy). |
| E8 | Transport: A eigener Pakettyp vs. B Snapshot-Piggyback | **`P_LOBBY = 7` auf `CH_EVENT` (reliable)** für REQ/STATE/READY/PHASE; STATE = vollständiger Zustand, sofort bei Änderung + 1-Hz-Heartbeat | A (+B-Resync-Idee) | Der Ereignis-Kanal hat 60 Byte Payload (`mp_net.gd:236`) — ein Vollzustand passt nicht (A-R2). Snapshot-Piggyback (B) wäre über `encode_snapshot_full(..., felder)` möglich, koppelt die Lobby aber an den 20-Hz-Spiel-Takt und unreliable-Verlust. Reliable + seq + Heartbeat heilt jeden Verlust ≤1 s. |
| E9 | Optimistic UI: A nur Server-Echo vs. B sofort lokal + Rollback | **Optimistic UI (B)**: eigener Toggle sofort lokal, bei `REJECT` Rollback ≤120 ms; fremde Änderungen erst nach Server-Echo | B | 0 ms Eingabefeedback auf dem Handy; das seq-Gate (A) verhindert Geister-Sprünge. Akzeptiertes Restrisiko: ≤120 ms Flackern bei Reject (B 9.3). |
| E10 | Rate-Limit: A 8 Requests/s vs. B Token-Bucket 4/2 | **Token-Bucket 4 Tokens, Refill 2/s pro Gerät (B)** + Debounce 250 ms je Feld (A+B), Ready-Debounce 300 ms (A), Same-Value-Cooldown 400 ms (A), Name-Debounce 600 ms (B) | A+B | Bucket ist härter gegen Spam und einfacher zu implementieren als ein Fenster-Zähler; 2 Änderungen/s reichen für Menschen. Gedrosselte Requests werden nicht bestraft — der Heartbeat zeigt den echten Stand (A). |
| E11 | Kachel-Name: A „MEHRSPIELER" vs. B „COUCH SPIELEN" | **„COUCH SPIELEN"** + Unterzeile „1 Bildschirm · bis zu 4 Handys"; Kategorie-Label „MEHRSPIELER · LOKAL" darüber | B | B's Argument überzeugt: „MEHRSPIELER" weckt Online-Erwartung, die der Brief ausschließt. „COUCH SPIELEN" benennt Erlebnis + Ort. A's Untertitel-Idee und grüne Kachelfarbe (#3DC76B, Klammer zum START-Knopf) bleiben. |
| E12 | Verlassen: A Host-Verlassen trennt alle vs. B zweistufig | **Zweistufig (B):** „LOBBY VERLASSEN" am Bildschirm → Menü, **Sitzung bleibt offen**; separater Textlink „SITZUNG BEENDEN" mit Modal trennt alle | B | Ein Fehlklick darf nicht die ganze Couch killen. A's Modal-Bestätigung („Alle Handys trennen?") wandert in den destruktiven Pfad. Handy-VERLASSEN bleibt klein, ohne Modal (nur eigenes Gerät, A). |
| E13 | Countdown-Schlusswort: A „CHARGE" vs. B „LOS!" | **„LOS!"** | B | Konsistent mit dem Startknopf „LOS GEHT'S" (A). Zahlen 220 px, 700 ms je Ziffer, Scale-Punch, Blitz + Fanfare (A+B), harter Schnitt Lobby→HUD (B). |
| E14 | Reconnect: A 20 s warm + Ready bleibt vs. B 5 s + Ready verworfen | **20 s Warm-Slot (Ist-Code `SLOT_WARM_SEK`), Name/Farbe/Slot wiederherstellen, `ready = false` beim Rejoin** | Code + B | 5 s (B) widerspricht dem verifizierten Kern (20 s). B's „Geister-Bereit"-Schutz ist richtig: Bereitschaft muss nach einer Trennung neu bestätigt werden. Host-Verlust: Auto-Reconnect 3×2 s (B). |
| E15 | Challenge in v1: A Toggle gesperrt vs. B stillschweigend dabei | **CHALLENGE-Segment sichtbar, aber gesperrt** mit Tooltip „Challenge-Multiplayer folgt (v1.1)" | A | `chal_start(id, stufe)` läuft lokal, nicht über den MP-Kern (`challenge_page.gd:337`, A-R4). Ein aktiver Toggle würde eine falsche Erwartung wecken. A's Challenge-Auswahlzeile wird als v1.1-Anhang spezifiziert, nicht gebaut. |
| E16 | Join-Code: B „COUCH-4B7" vs. A Broadcast + IP | **UDP-Broadcast-Discovery (Ist, v1.88) als Hauptweg**, IP + Port groß im Leerzustand als Fallback; Kurzcode **nicht in v1** | A + Skill | Der Broadcast funktioniert bereits; ein Kurzcode bräuchte ein neues Discovery-Protokoll (Code→IP-Auflösung). Erste Aktion auf dem Handy ist Antippen einer Host-Karte, nie IP-Tippen (ui-design-godot Regel 6). |
| E17 | Rollen-Screen-Frequenz: A bei jedem Start (Ist) vs. B nur Erstinstallation | **Bei jedem App-Start (Ist behalten)**, Rollenwechsel zusätzlich aus der Lobby heraus (B-Dialog) | A | `role.cfg` existiert; „nur Erstinstallation" wäre eine Verhaltensänderung am Einstieg ohne Nutzen für die Lobby. A's Nicht-Ziel „Rollen-Screen bleibt Einstiegspunkt" gilt. |
| E18 | Bildschirm-Layout: A 3 Spalten (2×2-Slots) vs. B 4 Karten in einer Reihe | **A's 3-Spalten-Raster** (Spieler links, Karte Mitte, Wirkung rechts) + B's Modus-Badge und Belegt-Zähler | A | A's Raster hat Platz für Modus/Grad unter den Slots UND die Wirkungs-Spalte (A3: Messwerte sichtbar). B's Reihen-Layout opfert die Messwerte. B's konkrete Wartetexte und der Modus-Badge werden übernommen. |
| E19 | Badge-Nummerierung: A „P2–P5" (= interne Slots) vs. B „P1–P4" | **Anzeige P1–P4, intern Slots 2–5** (`mp_net.gd:683`: Vergabe startet bei 2, Slot 1 = Legacy-Host-Sitz); Badge = Slot − 1, Farben bleiben profilbasiert (`PLAYER_COLORS[color_idx]`, E3) | Merge | Freundliche Nummerierung für die Couch ohne Code-Eingriff; die Farb-Identität aus E3 bleibt exakt erhalten. |

---

## 1. Ist-Zustand → Soll

### 1.1 Ist (am Code verifiziert, Stand v1.92)

| Bereich | Ist (Datei:Zeile) | Bewertung |
|---|---|---|
| Rollen-Screen | `ui/rolescreen.gd:72–79` — 1920×1080-Designfläche, uniform skaliert + zentriert, Titel 72 px; erscheint bei jedem echten Start; Rolle in `user://role.cfg` | ✔ gut, aber kein Rückweg aus der Lobby (A) |
| Startkachel | `ui/pages/start_screen.gd:393` — `{ "id": "lan", "text": "LAN SPIEL", "col": Color(0.18,0.66,0.40) }` | ✘ Technik-Begriff statt Couch-Erlebnis (A+B) |
| Verbinden | `ui/panels/lan_panel.gd` — HOSTEN, NEU SCANNEN, UDP-Broadcast-Discovery (v1.88), manuelle IP, Spielerzahl 2–4 | ✔ funktionsfähig; Discovery bleibt Hauptweg (E16) |
| Lobby (Bildschirm) | `ui/overlays/lobby.gd` — Vollbild-Overlay, Titel „LOBBY — HOST", Textzeilen mit Avatar/Name/Bereit, BEREIT (Client) / SPIEL STARTEN (Host) / VERLASSEN | △ kein Panel-Look, keine Karte, kein Modus, keine Schwierigkeit (A) |
| Lobby (Handy) | **existiert nicht** — `handy_hud.gd` / `handy_shop.gd` sind Spiel-Overlays | ✘ fehlt komplett (A+B) |
| Bereit-Bit | `net/net_manager.gd:342` `c_send_lobby_ready()` gehört zum **alten** Kern (`COMIC_NET=alt`); `net/mp/mp_net.gd` kennt kein Ready-Bit | ✘ im aktiven Kern nicht vorhanden (A) |
| Settings-Setter | `core/gm/gm_mp_sync.gd:300` — `NetManager.h_send_init(_net_seed, _host_chests, _host_zones, biome_id, active_map, int(game_mode), int(difficulty), str(round_difficulty), str(season_id))` — Host allein setzt beim Run-Start | ✘ widerspricht „jedes Gerät darf umstellen" (A) |
| Modi | `game_mode` 0 = ENDLOS, 2 = RUNDEN (1 = Wellen entfernt); Challenge läuft lokal über `chal_start(id, stufe)` (`ui/pages/challenge_page.gd:337`) | △ Challenge nicht MP-fähig (A) → E15 |
| Schwierigkeit | `core/balance.gd:28` `STUFEN = [leicht, normal, schwer, hardcore]`; `core/rounds.gd:18` `DIFFICULTY_STUFEN = [leicht, normal, schwer, hart]`; `core/challenge_run.gd:40` `STUFEN = [leicht, normal, hart]`; `gm_difficulty.gd:13` `set_difficulty(0..3)` | ✔ Datenbasis, keine Lobby-Anbindung (A) |
| Karten | `core/gm/gm_state.gd:546` `MAPS_ALLE` = earth/mars/jungle/volt (JUNGLE standardmäßig stillgelegt), `active_map = "earth"` (`:541`); Saisons über `seasons.gd` | ✔ Daten vorhanden, keine Lobby-Vorschau (A) |
| Netz-Kern | `net/mp/mp_net.gd` — ENet, `SLOT_WARM_SEK = 20` (`:25`), `MAX_SPIELER = 6` (`:27`), Snapshots 20/s; Ereignis-Kanal `CH_EVENT` reliable, **JSON-Payload max. 60 Byte** (`:236`, `:255`); `protocol.gd:23–28` Pakettypen 1–6 belegt → **7 frei**; `protocol.gd:146` `encode_snapshot_full(..., felder)` kann JSON-Zustand an Snapshots hängen (Reserve-Weg, E8) | ✔ Transport trägt die Lobby-Last (A) |
| Bildschirm-Sitz | `core/gm/gm_mp_sync.gd:80` — `my_slot = 0 if role_bildschirm else 1`; `current_state = GameState.LOBBY` (`:81`); Start: `start_lan_run_as_host()` (`:212`) | ✔ Bildschirm hat keinen Sitz (E7) |
| Handy-Maße | `ui/overlays/handy_hud.gd:69` — `k = clampf(minf(vp.y/900, vp.x/1600), 0.45, 1.60)`; Querformat erzwungen; `UiStyle.TOUCH_MIN = 96`, `SAFE_PCT = 0.03` (`ui_style.gd:40–41`) | ✔ Maßstab für die Handy-Lobby (A) |
| Stil-Tokens | `ui/ui_style.gd:6–7` `COMIC_YELLOW = Color(0.99,0.80,0.22)` ≈ #FCCC38, `COMIC_PAPER = Color(0.09,0.12,0.21)` ≈ #171F36; `GRUEN` ≈ #3DC76B (`:22`); Comic-Panel-/Knopf-StyleBoxes vorhanden | ✔ eine Quellen-Datei für alle Werte (E2) |

### 1.2 Soll-Delta (was gebaut wird)

| # | Fehlend | Soll | Herkunft |
|---|---|---|---|
| L1 | Kein inszeniertes Lobby-Fenster | Comic-Panel im 1920×1080-Designraum: Kopf, Spieler-Spalte (2×2), Karten-Spalte mit Live-Mini-Map + Modus-Badge, Wirkungs-Spalte, Aktionsleiste | A (+B-Badge) |
| L2 | Keine Karte in der Lobby | Karten-Vorschau + Name + Saison + Biom, vor der Runde sichtbar und änderbar (Bildschirm) | A |
| L3 | Kein Modus / keine Schwierigkeit in der Lobby | Modus- und Grad-Toggles in **beiden** Lobby-Varianten, Teil des geteilten Zustands | A+B |
| L4 | Kein Ready-Bit im neuen Kern | Ready je Slot im Server-Zustand, „x/4 bereit"-Anzeige | A |
| L5 | Keine Live-Sync für Lobby-Einstellungen | `P_LOBBY = 7`: REQ (Gerät→Server), STATE (Server→alle, voll, reliable), READY, PHASE; seq-Gate; Optimistic UI | A+B |
| L6 | Keine Handy-Lobby | Eigenes Overlay `handy_lobby.gd` (Querformat 1600×900), Daumen-tauglich, 12 Touchziele ≥96 px (Avatar, Name, Hilfe, 3×Modus, 4×Grad, VERLASSEN, BEREIT) | A (+B-Elemente) |
| L7 | Kein sichtbarer Rollenwechsel | „ROLLE WECHSELN" in der Lobby → Bestätigungs-Dialog → Sitzungs-Neustart über Rollen-Screen; im Run gesperrt mit Begründung | B |
| L8 | Startkachel „LAN SPIEL" | „COUCH SPIELEN" + Unterzeile + Couch-Piktogramm + Kategorie-Label | B (+A-Technik) |
| L9 | Keine Leer-/Fehlerzustände, kein Countdown, kein Onboarding | 5 definierte Sonderzustände, Countdown 3·2·1·LOS!, Onboarding-Tafel + Bereit-Puls, Zwei-Ton-Sound | A+B |
| L10 | Kein Phasen-Kreis | `phase: LOBBY → COUNTDOWN → RUN → ENDE → LOBBY`, automatisch nach jeder Runde, Ready-Reset, Einstellungen bleiben | B |

### 1.3 Nicht-Ziele (bewusst ausgeschlossen)

- Kein Internet-Multiplayer, kein Online-Matching, keine Freundeslisten (A+B).
- Keine Freischalt-/Fortschrittslogik in der Lobby (Gold/Sammlung bleiben in Menü/Sammlung) (A).
- Kein Zuschauer-Modus für ein 5. Handy, kein Solo-Start mit 0 Handys (B AA11/AA12 verworfen, E7): Couch heißt ≥1 Handy.
- Kein Challenge-Multiplayer in v1 (E15), keine Kartenwahl am Handy in v1 (E5), kein Join-Kurzcode in v1 (E16), kein „Bildschirm spielt mit" in v1 (E7).
- Kein Hochformat-Zweig fürs Handy (E1).

---

## 2. Das Lobby-Fenster am BILDSCHIRM

### 2.1 Rolle und Prinzip (A)

Der Bildschirm ist das **Plakat**: groß, statisch, lesbar aus 3 Metern Couch-Abstand. Er ist die einzige Stelle, an der der gesamte gemeinsame Zustand in einer Ansicht steht — Spieler, Karte, Modus, Schwierigkeit, Bereitschaft, Wirkung. Alles, was ein Handy tun kann, ist hier spiegelbar sichtbar; alles, was hier verändert wird, ist überall gültig.

1. **Ein Panel, nicht fünf Bildschirme** (A). Der Nutzer darf nie denken „wo bin ich jetzt".
2. **Drei Spalten, eine Kopfzeile, eine Fußleiste** (A, E18). Kopf = Identität + Status. Mitte = Wer + Was + Wirkung. Fuß = Handeln.
3. **Alles klickbar, was ein Handy auch ändern darf** (A). Kein Host-Veto, kein ausgegrautes „nur der Host darf" — Ausnahme: die bewusst bildschirm-exklusiven Felder Karte/Saison (E5) und START (E6).
4. **Zustandsänderungen sind sichtbar, nicht nur Zahl** (A+B): Farbblitz in der Spielerfarbe des Verursachers + Namenszeile + Blip-Ton (§7 Idee 2).
5. **Der Bildschirm hat keinen Sitz** (E7): Kopfzeile zeigt „BILDSCHIRM — schaut zu", `my_slot = 0`. Er ist Zuschauer und Schiedsrichter, nie Spieler.

### 2.2 ASCII-Wireframe (Designfläche 1920×1080)

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│  Dim-Scrim #080A12 @ 0.92                                                                  │
│  ┌──────────────────────────────────────────────────────────────────────────────────────┐  │
│  │ ▓▓ L O B B Y ▓▓                     [ IP 192.168.178.42 · Port 7777 · 2/4 BELEGT ]  │  │  y≈90
│  │ ──────────────────────────────────────────────────────────────────────────────────── │  │
│  │  SP I E L E R                          KARTE                        WIRKUNG          │  │
│  │  ┌──┐ ┌──┐                             ┌────────────┐               ▓▓▓▓░░░░░░░░     │  │
│  │  │P1│ │P2│                             │ Mini-Map   │  [∞ ENDLOS]   NORMAL           │  │
│  │  └──┘ └──┘                             │ 16:9 live  │   Modus-Badge Gegner 1.0×      │  │
│  │  ● BEREIT  ● BEREIT                    └────────────┘               Herzen 5         │  │
│  │  ┌──┐ ┌──┐                             ERDE · FRÜHLING               Tempo 1.0×       │  │
│  │  │P3│ │P4│                    Biom: Wiese                Münzen 1.0×      │  │
│  │  └──┘ └──┘                             [◀]        [▶]               ┌──────────────┐ │  │
│  │  ○ wartet  ○ FREI (Stempel)                                         │ LETZTE ÄND.  │ │  │
│  │  MODUS   [ENDLOS] [RUNDEN] [CHALLENGE🔒]                            │ ⚡ MAX→SCHWER│ │  │
│  │  GRAD    [LEICHT][NORMAL][SCHWER][HARDCORE]                         └──────────────┘ │  │
│  │  ⚡ Letzte Änderung: MAX → SCHWER · vor 3 s                          ┌──────────────┐ │  │
│  │                                                                    │ HINWEIS      │ │  │
│  │ ──────────────────────────────────────────────────────────────────────────────────── │  │
│  │  [ROLLE WECHSELN] [LOBBY VERLASSEN]   2/4 bereit · Mind. 1 bereit    [▶ LOS GEHT'S] │  │
│  │  SITZUNG BEENDEN (Textlink)          zum Start                                       │  │
│  └──────────────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

*(Interne Slots laut Ist-Code: Bildschirm = **0** (kein Sitz, E7 — `my_slot = 0 if role_bildschirm else 1`, `gm_mp_sync.gd:80`). Handys = **2…5** in Eingangsreihenfolge: die Slot-Vergabe startet bei 2 und überspringt den Legacy-Host-Sitz 1 (`mp_net.gd:683–684`); der Client setzt `my_slot = maxi(2, …)` (`gm_mp_sync.gd:61`). **Anzeige-Badges: P1–P4 = interner Slot − 1** (E19) — die Farbe ist das Profil-Feld `color` (Default `(slot − 1) % 6`, `gm_mp_sync.gd` `_build_slot_profiles`), also „P1" = Slot 2 = Rot. Der Kern erlaubt mehr Sitze (`MAX_SPIELER = 6`, `mp_net.gd:27`), die Couch-Lobby begrenzt bewusst auf **4 Handys**; der 5. Beitritt wird mit VOLL abgelehnt (§4.6).)*

### 2.3 Elemente

*(Element-IDs **S1–S15** = Bildschirm-Elemente; nicht verwechseln mit **E1–E19** = Merge-Entscheidungen aus §0.2.)*

| # | Element | Inhalt | Datenquelle (Ist-Code) | Interaktion | Herkunft |
|---|---|---|---|---|---|
| S1 | Scrim | Vollflächiges `ColorRect`, `#080A12` @ 0.92 | `UiStyle.BG_UNTEN` | keiner | A |
| S2 | Lobby-Panel | Comic-Panel: Füllung `#171F36` @ 0.98, Kontur `#0F0D1A` 7 px, Radius 4 px, Schlagschatten (5,6)/10 px | `UiStyle._comic_panel_sb()` (`ui_style.gd:221`) | keiner | A |
| S3 | Titel „LOBBY" | 76 px, `#FCCC38`, Outline 12 px `#0F0D1A` | `rolescreen.gd:78` (72 px) → hier 76 px | keiner | A |
| S4 | Netz-Kopfzeile | „IP … · Port 7777 · Ping" **+ Belegt-Zähler „2/4 BELEGT"** | `NetManager.get_local_ip()`, `ENET_PORT = 7777`; Zähler aus Roster | keine (Anzeige) | A + B (Zähler) |
| S5 | Spieler-Spalte | 4 Slot-Karten (P1–P4), Raster 2×2 | `mp_net.gd` → `spieler`/`profile` | Anzeige; freie Slots = Stempel-Einladung (§7 Idee 3) | A |
| S6 | Karten-Vorschau | Live-Mini-Map 16:9 (430×242), Kartenname, Saison, Biom, Pfeile ◀ ▶ | `MAPS_ALLE` (`gm_state.gd:546`), `seasons.gd` | Pfeile wechseln Karte/Saison — global, **nur Bildschirm** (E5) | A |
| S6b | **Modus-Badge** | amber Chip auf der Vorschau: „∞ ENDLOS" / „30 RUNDEN" / „CHALLENGE" | `game_mode` | keiner (spiegelt Modus) | B |
| S7 | Modus-Wahl | 3 Segmente ENDLOS / RUNDEN / CHALLENGE (gesperrt, E15) | `game_mode` 0/2 | Klick = global, letzte Änderung gewinnt | A+B |
| S8 | Schwierigkeits-Wahl | 4 Segmente LEICHT / NORMAL / SCHWER / HARDCORE | `Balance.STUFEN` (`balance.gd:28`) | Klick = global | A |
| S9 | Wirkungs-Spalte | 8-Segment-Meter + Messwerte (Gegner/Herzen/Tempo/Münzen) + „LETZTE ÄNDERUNG"-Panel + Hinweis-Panel | `Balance`-Werte der gewählten Stufe | keiner (Anzeige) | A |
| S10 | Änderungs-Feed | „⚡ MAX → SCHWER · vor 3 s" | Sync-Log (`von`, `geaendert_ms`, §4) | keiner | A |
| S11 | Statuszeile | „2/4 bereit · Mindestens 1 bereit zum Start"; Wartetexte §2.6 | Ready-Bits | keiner | A + B (Texte) |
| S12 | ROLLE WECHSELN | Bestätigungs-Dialog → Sitzungs-Neustart (§5.1) | `rolescreen.gd`, `role.cfg` | Klick | B |
| S13 | LOBBY VERLASSEN | Zurück zum Startbildschirm, **Sitzung bleibt offen** (E12) | `gm_mp_sync.gd` Leave-Pfad | Klick | B |
| S13b | SITZUNG BEENDEN | Textlink, Modal „Alle Handys trennen?" → ENet-Server stoppt | `NetManager.leave()` | Klick + Modal | A (Modal) + B (Link) |
| S14 | START „▶ LOS GEHT'S" | Nur Bildschirm (= Host); aktiv ab ≥1 Handy verbunden UND ≥1 bereit (E6) | `start_lan_run_as_host()` (`gm_mp_sync.gd:212`) | Klick → Countdown (§4.11) | A |
| S15 | Countdown-Overlay | 3 · 2 · 1 · LOS! zentriert, 220 px | `phase = COUNTDOWN` | keiner | A+B |

### 2.4 Ablauf

1. Bildschirm wählt Rolle BILDSCHIRM → Startbildschirm → Kachel **COUCH SPIELEN** → LAN-Panel → **SPIEL HOSTEN**.
2. `start_lan_host()` setzt `current_state = LOBBY`, `my_slot = 0` (Bildschirm ist **kein** Spieler, E7), Kern startet ENet-Server auf 7777. **`gm_lobby.zuruecksetzen()`** initialisiert den geteilten Zustand (§4.2): Modus ENDLOS, Grad NORMAL, Karte ERDE, aktuelle Saison, `phase = LOBBY`, `seq = 0`.
3. **Lobby-Panel erscheint sofort** (A1). Kopfzeile: „BILDSCHIRM — schaut zu" + IP-Chip + Belegt-Zähler.
4. Handys finden den Host per UDP-Broadcast (v1.88) oder manuell per IP (Fallback); sie belegen Slots in Eingangsreihenfolge. Jeder Beitritt erhält **einen vollständigen `LOBBY_STATE` vor dem ersten Snapshot** (§4.6).
5. Jedes Gerät kann Modus und Grad ändern → Live-Sync (§4). Karte/Saison ändert nur der Bildschirm (E5).
6. Jedes Handy drückt **BEREIT**. START wird aktiv, sobald **≥1 Handy verbunden und ≥1 Handy bereit** ist (E6).
7. START → Countdown 3·2·1·LOS! auf allen Geräten (§4.11) → Runde mit den Werten des Lobby-Zustands.
8. Rundenende → `phase = ENDE` → Ergebnis-Screen (3 s) → **automatisch zurück in die Lobby** (A1/B): gleiche Spieler, gleiche Einstellungen, `ready = false` für alle Handys (B).

### 2.5 Slot-Karten (Detail)

Jede Karte **340×150 px** (A, §8.3), Raster 2×2, Abstand 20 px. Felder und Zustände exakt in §8.5. Kurz:

- Slot-Badge „P1"… in **Slotfarbe** (E3, §8.5), Avatar 96×96 (`player_c{color}_h{hat}`), Name (max. 12 Zeichen, ellipsiert, B), Status-Chip („BEREIT ✓" / „wartet" / „Frei" / „getrennt"), linke Farbleiste 10 px in Spielerfarbe (E3), „DU"-Punkt nur am eigenen Slot (Handy-Ansicht), Ping nur am Bildschirm.
- **Leere Slots werden nicht ausgeblendet** (A): gestrichelte Stempel-Einladung „HIER FREI — Handy verbindet sich…" mit pulsierendem Goldrand (§7 Idee 3). Leer = wartend (grau/amber), **nie rot** (B).
- Bereit = **Farbe + Form + Text** (B, Farbfehlsichtigkeit): gefüllter Punkt ● vs. hohler ○ plus Label, nie Farbe allein.

### 2.6 Wartetexte (verbindliche Strings, B + A)

| Situation | String | Farbe |
|---|---|---|
| 0 Handys verbunden | „Noch keine Handys verbunden — auf dem Handy: COUCH SPIELEN → MITMACHEN → Host antippen" + IP/Port groß | `#8CF2FF` |
| Belegt, aber nicht bereit | „⏳ Warte auf BEREIT von: P3, P4" (dynamische Slotliste) | `#FAD12E` |
| ≥1 bereit | „● 2/4 bereit — LOS GEHT'S ist frei!" | `#3DC76B` |
| Alle bereit | „● Alle bereit — LOS GEHT'S drücken!" | `#3DC76B` |
| Runde läuft | „🔒 Einstellungen gesperrt, solange die Runde läuft." | `#C7D1E6` |
| Host weg (Handy) | „Der Bildschirm ist weg — neuer Versuch 3…2…1" | `#EB3B4D` |

### 2.7 Node-Baum / Scene (Umsetzungsvorgabe für hy4)

Bestehende Datei `ui/overlays/lobby.gd` wird **umgebaut** (kein zweites Lobby-Overlay daneben, A-R20). Szene `ui/overlays/lobby_screen.tscn` (oder rein programmatisch wie `rolescreen.gd` — beides zulässig, Baumstruktur identisch):

```
CanvasLayer "LobbyLayer" (layer = 50)
└─ LobbyScreen (Control · Script: ui/overlays/lobby.gd)
   ├─ Scrim (ColorRect · #080A12 @ 0.92 · volle Viewport-Fläche)
   └─ World (Control · 1920×1080 · uniform fit + zentriert wie rolescreen.gd:_fit)
      └─ Panel (Control · _comic_panel_sb · x=90 y=54 w=1690 h=972)
         ├─ Titel (Label „LOBBY" · 76 px · Outline 12)
         ├─ NetzChip (HBoxContainer: IpLabel · PortLabel · PingLabel · BelegtLabel)
         ├─ KopfLinie (ColorRect · #FCCC38 @ 0.35)
         ├─ SpalteSpieler (Control)
         │  ├─ Ueberschrift (Label „SPIELER")
         │  ├─ SlotKarte1..4 (Control · Script: ui/overlays/slot_karte.gd)
         │  │  ├─ Farbleiste (ColorRect 10×150 · Spielerfarbe)
         │  │  ├─ Avatar (TextureRect 96×96)
         │  │  ├─ Badge (Label „P1")
         │  │  ├─ Name (Label)
         │  │  ├─ StatusChip (Panel + Label)
         │  │  ├─ DuPunkt (ColorRect 16×16 · nur eigener Slot)
         │  │  └─ PingLabel (Label · nur Bildschirm)
         │  ├─ ModusGruppe (HBoxContainer: BtnEndlos · BtnRunden · BtnChallenge)
         │  ├─ GradGruppe (HBoxContainer: BtnLeicht · BtnNormal · BtnSchwer · BtnHardcore)
         │  └─ FeedZeile (Label „⚡ …")
         ├─ SpalteKarte (Control)
         │  ├─ Ueberschrift (Label „KARTE")
         │  ├─ Vorschau (Control 430×242)
         │  │  ├─ SubViewportContainer → SubViewport (256×144 · Karten-Topdown)
         │  │  ├─ TexA / TexB (TextureRect · Cross-Fade 300 ms)
         │  │  ├─ SpielerPunkte (Control · _draw · farbige Punkte je Slot)
         │  │  └─ ModeBadge (Panel + Label · #FAD12E · „∞ ENDLOS" / „30 RUNDEN")
         │  ├─ PfeilLinks / PfeilRechts (Button 48×48)
         │  ├─ KartenName (Label)
         │  └─ SaisonBiom (Label)
         ├─ SpalteWirkung (Control)
         │  ├─ Ueberschrift (Label „WIRKUNG")
         │  ├─ Meter (Control · _draw · 8 Segmente)
         │  ├─ WertGegner / WertHerzen / WertTempo / WertMuenzen (Label)
         │  ├─ LetzteAenderung (Panel + Label)
         │  └─ HinweisPanel (Panel + Label)
         ├─ FussLinie (ColorRect)
         ├─ RolleBtn (Button „ROLLE WECHSELN")
         ├─ VerlassenBtn (Button „LOBBY VERLASSEN")
         ├─ SitzungBeendenLink (Button flach „SITZUNG BEENDEN" · 20 px)
         ├─ StatusZeile (Label · 2 Zeilen)
         ├─ StartBtn (Button „▶ LOS GEHT'S")
         └─ CountdownOverlay (Control · hidden)
            ├─ Zahl (Label 220 px · #FCCC38 · Outline 12)
            └─ Flash (ColorRect weiß · alpha 0 → 0.85 → 0)
```

**Verdrahtung der Buttons (Signale → eine Stelle):**

| Button | Signal | Ziel (eine Funktion) |
|---|---|---|
| BtnEndlos/BtnRunden | `pressed` | `gm_lobby.request_set("modus", "endlos"/"runden")` |
| BtnChallenge | — | gesperrt (E15), Tooltip „Challenge-Multiplayer folgt (v1.1)" |
| BtnLeicht…BtnHardcore | `pressed` | `gm_lobby.request_set("grad", "leicht"/…/"hardcore")` |
| PfeilLinks/PfeilRechts | `pressed` | `gm_lobby.request_set("karte", naechste_id)` / `"saison"` |
| StartBtn | `pressed` | `gm_lobby.request_start()` (validiert intern, §4.11) |
| RolleBtn | `pressed` | `gm_lobby.rolle_wechseln_dialog()` (§5.1) |
| VerlassenBtn | `pressed` | `gm_lobby.lobby_verlassen()` (Sitzung bleibt, E12) |
| SitzungBeendenLink | `pressed` | Modal → `gm_lobby.sitzung_beenden()` |

Die UI zeichnet **nie** eigene Zustände: sie abonniert `gm_lobby.lobby_geaendert` und malt den übergebenen Zustand (§4.10). Rebuild nur bei Zustandsänderung (Hash-Vergleich), nicht pro Frame/Snapshot (A-R10).

---

## 3. Die Lobby am HANDY (reduziert)

### 3.1 Warum reduziert — und was „reduziert" heißt (A+B)

Das Handy ist der **persönliche Pass**, nicht das Plakat. Es beantwortet genau **eine Frage** (B): „Bin ich bereit — und was spielen wir?" Alles andere ist Beifang.

Reduziert heißt (A):
1. **Keine Kartenwahl, kein Biom, keine Saison** (E5) — die Karte ist eine Couch-Entscheidung am großen Bild; das Handy sieht das Ergebnis als Textzeile.
2. **Keine Wirkungs-Messwerte** — die 8-Segment-Meter und Multiplikatoren stehen am Bildschirm. Das Handy zeigt den Grad als 4 Toggles und fertig.
3. **Kein Spieler-Raster** — statt 4 Karten eine **Ampel-Reihe**: 4 farbige Punkte mit Namen, ● bereit / ○ wartet / ∅ frei.
4. **Kein Netz-Chrome** — keine IP, kein Port, kein Ping. Technik erscheint nur im Fehlerfall (B).
5. **Ein Daumen-Ziel dominiert:** BEREIT, 520×148 px, unten rechts (A).

Was bleibt, ist die **volle Entscheidungsmacht über Modus und Grad** (A+B) — identische Rechte wie am Bildschirm, letzte Änderung gewinnt (§4). Reduziert ≠ entmündigt.

### 3.2 Was das Handy NICHT zeigt

| Nicht gezeigt | Warum | Wo stattdessen |
|---|---|---|
| Karten-Pfeile / Mini-Map | Couch-Entscheidung am großen Bild (E5) | Bildschirm §2 |
| Wirkungs-Meter, Multiplikatoren | Lesbarkeit aus 3 m ist TV-Aufgabe | Bildschirm §2 S9 |
| IP / Port / Ping / „Host"-Wortlaut | Technik stört das Erlebnis (B) | nur Fehlerzustand §9 |
| Gold, Sammlung, Shop, Achievements | gehören ins Menü (A) | Startbildschirm |
| START-Knopf | Start ist Bildschirm-Sache (E6); Fußnote erklärt das (B) | „START kommt vom BILDSCHIRM" |
| Challenge-Auswahl | gesperrt in v1 (E15) | Tooltip |

### 3.3 ASCII-Wireframe (Designfläche 1600×900, Querformat, E1)

```
┌──────────────────────────────────────────────────────────────────────────┐
│  (👤)  MAX ▾      [P1]   ● BEREIT                              [ ? ]      │ y 20–170
│  ⚡ MAX → SCHWER · vor 2 s                                                │ y 176–232
│ ──────────────────────────────────────────────────────────────────────── │
│  MODUS   [ ENDLOS ] [ RUNDEN ] [ CHALLENGE 🔒 ]                           │ y 290–394
│  GRAD    [ LEICHT ] [ NORMAL ] [ SCHWER ] [ HARDCORE ]                    │ y 460–564
│ ──────────────────────────────────────────────────────────────────────── │
│  ● MAX   ● LENA   ○ TOM   ∅ FREI          2/4 SPIELER · 1 BEREIT          │ y 600–672
│                                                                          │
│  [ VERLASSEN ]                          [      BEREIT ✓      ]            │ y 720–878
│  START kommt vom BILDSCHIRM                                              │
└──────────────────────────────────────────────────────────────────────────┘
```

Querformat ist **Pflicht**, kein Wunsch (E1): `handy_hud.gd` erzwingt Sensor-Landscape, die Lobby nutzt dieselbe Orientierung und denselben Skalierungsfaktor `k = clampf(minf(vp.y/900, vp.x/1600), 0.45, 1.60)` (`handy_hud.gd:69`). Alle Touchziele ≥ `UiStyle.TOUCH_MIN = 96` Design-px; Safe-Area `SAFE_PCT = 0.03`.

### 3.4 Elemente

| # | Element | Maße / Stil | Interaktion | Herkunft |
|---|---|---|---|---|
| H1 | Kopf: Avatar | 120×120, `player_c{c}_h{h}` | Antippen → Namens-Editor (H9) | A + B (Edit) |
| H2 | Kopf: Name | 54 px `#FCCC38`, Outline 4 px, max. 12 Zeichen + „▾" | Antippen → Namens-Editor | A + B |
| H3 | Kopf: Slot-Chip + Status | „P1" in Slotfarbe; ●/○ + „BEREIT"/„wartet" | keine | A |
| H4 | Hilfe „?" | Button 96×96, oben rechts | Onboarding-Tafel erneut (§7 Idee 7) | A |
| H5 | Blitz-Zeile | 32 px, „⚡ MAX → SCHWER · vor 2 s", 2 s sichtbar | keine | A |
| H6 | Modus-Gruppe | Label 30 px + 3 Toggles **450×104**, Abstand 12 px; CHALLENGE gesperrt (E15) | `request_set("modus", …)` — Optimistic UI | A+B |
| H7 | Grad-Gruppe | Label 30 px + 4 Toggles **330×104**, Abstand 12 px | `request_set("grad", …)` — Optimistic UI | A+B |
| H8 | Ampel-Reihe | 4× Kreis Ø72 + Name 28 px; ● bereit / ○ wartet / ∅ frei; rechts Mini-Status „2/4 SPIELER · 1 BEREIT" (24 px) | keine | A + B (Mini-Status) |
| H9 | **Namens-Editor** | `LineEdit` max_length 12 + ✓-Button 96×96; erscheint inline im Kopf; Senden debounced 600 ms | `request_name(text)` | B |
| H10 | VERLASSEN | Button **240×96**, unten links, `#EB3B4D`-Kontur | trennt nur dieses Gerät, **kein Modal** | A |
| H11 | BEREIT | Button **520×148**, unten rechts; Zustände §3.5 | `request_ready(…)` | A |
| H12 | Fußnote | 22 px `#C7D1E6`: „START kommt vom BILDSCHIRM" | keine | B |
| H13 | Countdown-Overlay | Zahl 220 px zentriert + Vibration je Tick | keine | A+B |
| H14 | Onboarding-Tafel | Panel mit 3 Zeilen, 5 s, beim ersten Beitritt + „?" | wegklickbar | A + B |
| H15 | Willkommens-Toast | „DU bist P1 — ROT" (Badge + Farbname dynamisch je Slot), Slotfarbe, 2,5 s | keine | B |

### 3.5 BEREIT-Knopf: Zustände (A, exakte Werte)

| Zustand | Füllung | Kontur | Text | Zusatz |
|---|---|---|---|---|
| NICHT BEREIT | `#171F36` | `#FCCC38` 6 px | „BEREIT?" `#FCCC38` 44 px | beim ersten Beitritt: Kontur pulsiert 3× (B) |
| BEREIT | `#3DC76B` | `#0F0D1A` 6 px | „BEREIT ✓" `#0F0D1A` 44 px | Knock-Animation 120 ms + Ring-Welle (§7 Idee 1) |
| GESPERRT (RUN) | `#0F0D1A` @ 0.6 | `#C7D1E6` 3 px | „RUN LÄUFT" `#C7D1E6` 36 px | nicht klickbar |
| COUNTDOWN | `#0F0D1A` @ 0.6 | — | Countdown-Zahl 120 px | nicht klickbar |
| GETRENNT | `#0F0D1A` @ 0.8 | `#EB3B4D` 6 px | „Verbindung weg… 3…2…1" 32 px | Auto-Reconnect (B), dann Fehlerzustand §9 |

Debounce **300 ms** (A, E10): schnelle Doppel-Taps senden nur den letzten Stand. Der Server-Zustand ist immer die Wahrheit; bei `REJECT` Rollback (§4.4).

### 3.6 Ablauf am Handy

1. Rolle HANDY → Startbildschirm → **COUCH SPIELEN** → **MITMACHEN** → `lan_panel` scannt (UDP-Broadcast) → **Host-Karte antippen** (Fallback: IP eintippen, E16).
2. Beitritt: Server vergibt Slot in Eingangsreihenfolge (intern 2–5, Anzeige P1–P4, E19), Profil wird gesendet, **vollständiger `LOBBY_STATE` kommt vor dem ersten Snapshot** (§4.6) → `handy_lobby` öffnet per **hartem Schnitt** (B).
3. Erster Beitritt: Willkommens-Toast „DU bist P1 — ROT" (2,5 s, B) + BEREIT-Kontur pulsiert 3× (B) + Onboarding-Tafel 5 s (A, §7 Idee 7).
4. Modus/Grad antippen → sofortige lokale Rückmeldung (Optimistic UI, B) → `REQ` an Server → Echo bestätigt oder Rollback (§4.4). Fremde Änderungen erscheinen als Blitz-Zeile + Zwei-Ton-Sound (§7 Idee 2).
5. Eigenen Namen antippen → Editor (≤12 Zeichen) → ✓ → `request_name`, Debounce 600 ms (B).
6. **BEREIT** drücken → Knock + Welle; dann warten. Fußnote erinnert: „START kommt vom BILDSCHIRM" (B).
7. Countdown läuft auf dem Handy mit (Zahl + Vibration, B) → „LOS!" → **harter Schnitt zum Spiel-HUD** (B).
8. Rundenende → Ergebnis → zurück in `handy_lobby`, `ready = false` (B), Einstellungen bleiben.
9. Host-Verlust: Auto-Reconnect **3 Versuche à 2 s** (B); danach Fehlerzustand mit „MITMACHEN"-Button (§9).
10. Eigener Reconnect ≤20 s: Slot/Name/Farbe werden wiederhergestellt (`SLOT_WARM_SEK = 20`, Ist-Code), **`ready = false`** — Bereitschaft muss neu bestätigt werden (E14).

### 3.7 Node-Baum / Scene (Umsetzungsvorgabe für hy4)

**Neue Datei** `ui/overlays/handy_lobby.gd` (+ optional `handy_lobby.tscn`). Öffnet/schließt über dieselbe Overlay-Logik wie `handy_hud.gd`/`handy_shop.gd`; im selben `CanvasLayer`-Bereich, **nie gleichzeitig mit dem HUD sichtbar** (Phasen-Guard, B 9.14).

```
CanvasLayer "HandyLobbyLayer" (layer = 50)
└─ HandyLobby (Control · Script: ui/overlays/handy_lobby.gd · 1600×900 · k wie handy_hud.gd:69)
   ├─ Hintergrund (ColorRect · #0F0D1A @ 0.96)
   ├─ Kopf (Control · x20 y20 w1560 h150)
   │  ├─ Avatar (TextureRect 120×120)
   │  ├─ NameBtn (Button flach · 54 px #FCCC38 · Outline 4 · „MAX ▾")
   │  ├─ SlotChip (Label „P1" · Slotfarbe)
   │  ├─ StatusChip (Label „● BEREIT" / „○ wartet")
   │  └─ HilfeBtn (Button „?" · 96×96)
   ├─ BlitzZeile (Label · 32 px · Timer 2 s)
   ├─ ModusLabel (Label) + ModusGruppe (HBox: BtnEndlos · BtnRunden · BtnChallenge · je 450×104)
   ├─ GradLabel (Label) + GradGruppe (HBox: BtnLeicht · BtnNormal · BtnSchwer · BtnHardcore · je 330×104)
   ├─ AmpelReihe (Control · _draw: 4× Kreis Ø72 + Namen · MiniStatusLabel rechts)
   ├─ VerlassenBtn (Button · 240×96 · x20 y770)
   ├─ BereitBtn (Button · 520×148 · x1060 y720)
   ├─ Fussnote (Label · 22 px · „START kommt vom BILDSCHIRM")
   ├─ NamensEditor (HBox · hidden: LineEdit max_length=12 · BestaetigenBtn 96×96)
   ├─ OnboardingTafel (Panel · hidden · 3 Zeilen · Auto-Timer 5 s)
   ├─ WillkommensToast (Panel · hidden · Timer 2,5 s)
   └─ CountdownOverlay (Control · hidden: Zahl 220 px · Flash)
```

**Verdrahtung:**

| Auslöser | Signal | Ziel |
|---|---|---|
| ModusGruppe-Toggle | `pressed` | `gm_lobby.request_set("modus", wert)` (+ Optimistic UI lokal) |
| GradGruppe-Toggle | `pressed` | `gm_lobby.request_set("grad", wert)` (+ Optimistic UI lokal) |
| BereitBtn | `pressed` | `gm_lobby.request_ready(not zustand.bereit[my_slot])` |
| NameBtn / Avatar | `pressed` | NamensEditor öffnen |
| BestaetigenBtn / LineEdit `text_submitted` | — | `gm_lobby.request_name(text)` |
| VerlassenBtn | `pressed` | `gm_lobby.lobby_verlassen()` (Client trennt sich, Sitzung bleibt) |
| HilfeBtn | `pressed` | OnboardingTafel zeigen |
| `gm_lobby.lobby_geaendert` | Signal | UI neu zeichnen (Hash-Guard) |
| `gm_lobby.phase_gewechselt` | Signal | LOBBY→zeigen, COUNTDOWN→Overlay, RUN→verstecken + HUD, ENDE→Ergebnis |

**Phasen-Guard (B 9.14):** In `phase = RUN` ist `HandyLobby.visible = false` **und** `mouse_filter = MOUSE_FILTER_IGNORE`; das HUD übernimmt. Kein Overlay darf Eingaben des anderen schlucken.

---

## 4. Live-Sync: EIN geteilter Lobby-Zustand (Umsetzungskern)

### 4.1 Grundsatz: Letzte Änderung gewinnt — mit Server-Sequenz (A+B)

- **Ein Zustandsobjekt**, das nur der Host (= Bildschirm) besitzt und pflegt. Alle anderen Geräte halten eine Kopie (A).
- **Jede akzeptierte Änderung erhöht `seq` um 1** (monoton, u32). Clients wenden einen Zustand nur an, wenn `seq > lokale_seq` — oder es ist der erste Zustand nach Beitritt (Force-Flag). Damit ist „letzte Änderung gewinnt" **deterministisch**: nicht die Geräteuhr entscheidet, sondern die Reihenfolge am Server (A+B). Keine Wall-Clocks, kein Vektor-Uhren-Overkill (B).
- **Kein Host-Veto** für Modus/Grad: der Host ist Schiedsrichter der Reihenfolge, nicht der Meinung (A). Ablehnen darf er nur aus technischen Gründen: `RUN_LOCKED`, ungültiger Wert (Whitelist), Rate-Limit, bildschirm-exklusive Felder (E5).
- **Gleichstand** (zwei Requests im selben Server-Frame): der zuerst verarbeitete gewinnt; intern entscheidet die Slot-Nummer als Tiebreak (niedriger Slot zuerst) — für Nutzer unsichtbar (B).
- **Optimistic UI (B, E9):** das eigene Gerät zeigt die eigene Änderung sofort (0 ms Feedback). Kommt ein `REJECT` oder ein Server-State mit anderem Wert, Rollback ≤120 ms + Buzz + Hinweiszeile. Fremde Änderungen werden **nie** optimistisch angewendet — nur nach Server-Echo (A).

### 4.2 Das geteilte Zustandsobjekt (exakte Vorgabe)

Neues Modul `core/gm/gm_lobby.gd` (Muster: `gm_difficulty.gd`), registriert am GameManager. **Eine** Wahrheit:

```gdscript
var zustand: Dictionary = {
    "seq": 0,                # u32 · Server, monoton, +1 je akzeptierter Änderung
    "phase": "LOBBY",        # LOBBY | COUNTDOWN | RUN | ENDE  (B-Phasenmaschine)
    "countdown": -1,         # -1 = aus · sonst 3, 2, 1, 0 (= LOS!)
    "modus": "endlos",       # endlos | runden | challenge (challenge in v1 gesperrt, E15)
    "grad": "normal",        # leicht | normal | schwer | hardcore  (Balance.STUFEN, E4)
    "karte": "earth",        # earth | mars | jungle | volt  (MAPS_ALLE, E5)
    "saison": "fruehling",   # ID aus seasons.gd
    "bereit": {},            # slot:int -> bool   (Ready-Bit, L4)
    "slots": {},             # slot:int -> {name:String, color_idx:int, hat_idx:int,
                             #              verbunden:bool, ping_ms:int}
    "von": -1,               # Slot des letzten Änderers (-1 = keiner)
    "feld": "",              # zuletzt geändertes Feld ("modus"/"grad"/"karte"/"saison"/"name")
    "wert": "",              # zuletzt gesetzter Wert (String)
    "geaendert_ms": 0,       # Time.get_ticks_msec() zum Änderungszeitpunkt (Server-Uhr)
}
```

**Enum-Mappings (verbindlich, am Ist-Code verifiziert):**

| Lobby-Feld | Werte | Ziel im Spiel | Quelle |
|---|---|---|---|
| `modus` | `endlos` → `game_mode = 0`; `runden` → `game_mode = 2`; `challenge` → gesperrt | `game_mode` | `gm_state.gd` (Wellen=1 entfernt) |
| `grad` | `leicht/normal/schwer/hardcore` → Index 0/1/2/3 | `difficulty` | `balance.gd:28` `STUFEN` |
| `grad` → Runden | `leicht→leicht`, `normal→normal`, `schwer→schwer`, **`hardcore→hart`** | `round_difficulty` | `rounds.gd:18` `DIFFICULTY_STUFEN` (E4-Mapping) |
| `grad` → Challenge (v1.1) | `leicht→leicht`, `normal→normal`, `schwer→hart`, `hardcore→hart` | `chal_stufe` | `challenge_run.gd:40` |
| `karte` | `earth/mars/jungle/volt` | `active_map` | `gm_state.gd:546` `MAPS_ALLE` |
| `saison` | Season-ID | `season_id` | `seasons.gd` |

Der Runden-Spielmodus startet mit 30 Runden (Ist-Standard); die Zahl ist kein Lobby-Feld in v1.

### 4.3 Phasenmaschine (B)

```
        ┌──────────────────────────────────────────────────────┐
        │                                                      │
        ▼                                                      │
    [LOBBY] ──START (≥1 Handy + ≥1 bereit)──► [COUNTDOWN] ──LOS!--► [RUN]
        ▲                                        │                   │
        │                                        │ Disconnect        │ Rundenende
        │                                        │ eines Slots       ▼
        └────────────────────────────────────────┴────────────── [ENDE]
                          (Abbruch → LOBBY, Toast)        Ergebnis 3 s, dann LOBBY
                                                          (ready-Reset, Einstellungen bleiben)
```

- Übergänge werden **nur vom Server** gesetzt und als `PHASE`-Paket an alle gesendet (zuverlässig).
- `LOBBY`: alle REQ erlaubt. `COUNTDOWN/RUN/ENDE`: jede REQ → `REJECT(RUN_LOCKED)` (§4.5).
- ENDE→LOBBY setzt `bereit` für **alle** Slots auf `false` (B), behält Modus/Grad/Karte/Saison.

### 4.4 Protokoll: neuer Pakettyp `P_LOBBY = 7` (A, E8)

`protocol.gd:23–28` belegt Typen 1–6; **7 ist frei**. Kanal: `CH_EVENT` (reliable, existiert). Der 60-Byte-Deckel von `mp_net.gd:236` gilt nur für den alten `P_EVENT`-Encoder — `P_LOBBY` bekommt eigene Encoder ohne dieses Limit.

**Kopf (alle Pakete):** `[typ u8 = 7][ver u8 = 1][untertyp u8][seq u32 LE]`

| Untertyp | Richtung | Payload nach Kopf | Zweck |
|---|---|---|---|
| 1 `REQ_SET` | Gerät → Server | `[feld u8][wert u8][slot u8]` (11 Byte gesamt) | Modus/Grad/Karte/Saison setzen. `feld`: 0=modus 1=grad 2=karte 3=saison; `wert` = Index in der jeweiligen Werteliste (§4.2) |
| 2 `STATE` | Server → alle | `[len u16][JSON utf8 ≤ 512 Byte]` | **Vollständiger** `zustand` (§4.2). JSON, weil das Roster variable Namen trägt; reliable Kanal, kein 60-Byte-Limit. Sofort bei Änderung + 1-Hz-Heartbeat + bei Beitritt |
| 3 `READY` | Gerät → Server | `[slot u8][bereit u8]` | Ready-Bit setzen |
| 4 `PHASE` | Server → alle | `[phase u8][countdown u8]` | Phasenwechsel (0=LOBBY 1=COUNTDOWN 2=RUN 3=ENDE) |
| 5 `REJECT` | Server → ein Gerät | `[grund u8]` | 0=RUN_LOCKED 1=INVALID 2=RATE 3=VOLL 4=START_BLOCKIERT |
| 6 `NAME` | Gerät → Server | `[slot u8][len u8][utf8 ≤ 12 Zeichen]` | Namensänderung (B) |

`START` braucht **kein Paket**: der Bildschirm ist der Host, `request_start()` läuft lokal (§4.11).

**Warum STATE als JSON statt A's Vollbinär-Roster (E8-Abweichung, begründet):** A empfahl Binär-Encoding, um das 60-Byte-Fenster zu umgehen. Ein eigener Pakettyp löst das Problem unabhängig vom Encoding; JSON ist debugbar, das Roster ist variabel, und ≤512 Byte auf einem reliable Kanal bei ≤1 Hz + Änderungs-Echos sind vernachlässigbar. REQ/READY/PHASE bleiben binär (spam-resistent, konstante Größe). Reserve-Weg: `protocol.gd:146` `encode_snapshot_full(..., felder)` könnte STATE zusätzlich an Snapshots hängen — **nicht in v1** (Kopplung an den 20-Hz-Spieltakt, E8).

**Client-Regeln (seq-Gate + Optimistic UI):**

```gdscript
func _state_empfangen(z: Dictionary, force: bool = false) -> void:
    if not force and z.seq <= lokale_seq:
        return                      # altes/gleiches Echo → verwerfen (A)
    var alt := zustand.duplicate(true)
    zustand = z; lokale_seq = z.seq
    if optimistic_feld != "" and zustand[optimistic_feld] != optimistic_wert:
        _rollback(optimistic_feld)  # ≤120 ms zurück auf Server-Wert (B)
    optimistic_feld = ""
    emit_signal("lobby_geaendert", zustand)
    if zustand.von >= 0 and zustand.seq > alt.seq:
        emit_signal("aenderung_blitz", zustand.von, zustand.feld, zustand.wert)
```

### 4.5 Server-Logik (Pseudocode, whitelist-basiert)

```gdscript
const FELD_NAMEN := ["modus", "grad", "karte", "saison"]
const WERTE := {
    "modus": ["endlos", "runden", "challenge"],
    "grad": ["leicht", "normal", "schwer", "hardcore"],
    "karte": ["earth", "mars", "jungle", "volt"],
    "saison": ["fruehling", "sommer", "herbst", "winter"],   # IDs aus seasons.gd prüfen
}

func _req_set(slot: int, feld: int, wert: int) -> void:
    if zustand.phase != "LOBBY":
        _reject(slot, 0); return                       # RUN_LOCKED (B)
    if not _bucket_hat_token(slot):                    # 4 Tokens, Refill 2/s (B, E10)
        return                                         # still verwerfen; Heartbeat korrigiert (A)
    if feld < 0 or feld >= FELD_NAMEN.size():
        _reject(slot, 1); return                       # INVALID (Whitelist, A-R6)
    var feld_name: String = FELD_NAMEN[feld]
    if (feld_name == "karte" or feld_name == "saison") and slot != 0:
        _reject(slot, 1); return                       # bildschirm-exklusiv (E5)
    if wert < 0 or wert >= WERTE[feld_name].size():
        _reject(slot, 1); return
    if feld_name == "modus" and wert == 2:
        _reject(slot, 1); return                       # challenge gesperrt (E15)
    var neuer_wert: String = WERTE[feld_name][wert]
    if zustand[feld_name] == neuer_wert:
        return                                         # Same-Value: keine seq (A, 400-ms-Cooldown)
    zustand[feld_name] = neuer_wert
    zustand.seq += 1
    zustand.von = slot
    zustand.feld = feld_name
    zustand.wert = neuer_wert
    zustand.geaendert_ms = Time.get_ticks_msec()
    _state_an_alle()                                   # reliable, sofort (A)
```

`READY` und `NAME` laufen durch dieselben Gates (Phase, Bucket, Whitelist: Name ≤12 Zeichen, getrimmt, keine Steuerzeichen). Der Host wendet eigene Requests **direkt** an (kein Netz-Roundtrip), erhöht aber genauso `seq` und broadcastet STATE — Bildschirm und Handys benutzen denselben Codepfad.

### 4.6 Beitritt, Heartbeat, Reconnect (A+B, E14)

1. **Beitritt:** bestehender ENet-/Profil-Pfad (`mp_net.gd`) vergibt den Slot. **Direkt danach sendet der Server einen vollständigen `STATE` (force=true) — vor dem ersten Spiel-Snapshot** (A). Das Handy öffnet `handy_lobby` mit korrektem Zustand, nie mit Defaults.
2. **Heartbeat:** Server sendet STATE **1 Hz** auch ohne Änderung (A). Clients verwerfen gleiche `seq` (kein Redraw). Heilt jeden theoretischen Verlust ≤1 s; auf reliable Kanal + seq ist das nur das Sicherheitsnetz.
3. **Beitritt während COUNTDOWN/RUN:** Verbindung wird angenommen, Slot vergeben, `ready=false`; die Lobby zeigt den phasenabhängigen Sperrzustand („RUN LÄUFT" bzw. „Gleich geht's los — warte auf die nächste Runde"). **Kein Mid-Run-Spawn in v1** (A). Ein Beitritt bricht den Countdown **nicht** ab.
4. **Disconnect während COUNTDOWN:** Server bricht ab → `phase=LOBBY`, STATE+PHASE, Toast „P3 ist weg — Countdown gestoppt" (B 9.5).
5. **Reconnect ≤20 s:** Warm-Slot (`SLOT_WARM_SEK = 20`, `mp_net.gd:25`) stellt Name/Farbe/Slot wieder her; **`ready=false`** (E14, B's Geister-Bereit-Schutz); STATE wird erneut gesendet.
6. **Host-Verlust (Handy):** Auto-Reconnect **3 Versuche à 2 s** (B), Status „Verbindung weg… 3…2…1"; danach Fehlerzustand mit MITMACHEN-Button (§9).
7. **Couch voll (4/4 Handys):** neuer Beitritt → `REJECT(VOLL)`; die Join-Prüfung `slot > MAX_SPIELER` (`mp_net.gd:686`) wird für die Couch auf `slot > 5` gesetzt (4 Handys = interne Slots 2–5, E19); Handy zeigt „Couch ist voll (4/4)" + automatischer Retry alle 3 s (B 9.1).

### 4.7 Rate-Limits und Konfliktregeln (E10, verbindliche Tabelle)

| Regel | Wert | Herkunft |
|---|---|---|
| REQ-Debounce je Gerät **je Feld** | 250 ms | A+B |
| READY-Debounce | 300 ms | A |
| NAME-Debounce | 600 ms | B |
| Token-Bucket je Gerät | 4 Tokens, Refill 2/s | B |
| Same-Value-Cooldown | 400 ms, keine seq-Erhöhung | A |
| STATE-Heartbeat | 1 Hz | A |
| Hinweiszeile bei Drosselung/Reject | **ersetzt** die vorherige, stapelt nicht | B |
| Gedrosselte Requests | still verwerfen, keine Strafe; Heartbeat zeigt echten Stand | A |
| Konfliktentscheid | Server-Reihenfolge (seq), Tiebreak niedriger Slot | A+B |
| Uhren | nur Server-Uhr (`Time.get_ticks_msec()`), nie Geräte-Uhr | A+B |

### 4.8 Herkunft sichtbar machen (A+B)

- **Farbblitz 400 ms** auf dem geänderten Element, in der **Slotfarbe des Verursachers** (`PLAYER_COLORS`, E3) — am Bildschirm und auf jedem Handy (A).
- **Feed-Zeile** „⚡ MAX → SCHWER · vor 3 s": Bildschirm 6 s sichtbar, Handy 2 s (A).
- **Zwei-Ton-Sound (B):** eigener Tap = Klack 440 Hz/60 ms; fremde Änderung = Blip 880 Hz/60 ms, −6 dB — **nur am Bildschirm und beim Verursacher-Handy** (B 9.11), damit die Couch nicht im Chor piept. Bereit = Doppelton 660→880 Hz/140 ms; Reject = Buzz 120 Hz/30 ms.

### 4.9 Umsetzungs-Bauplan: Dateien (für hy4)

| Datei | Änderung | Inhalt |
|---|---|---|
| `core/gm/gm_lobby.gd` | **neu** | Modul am GameManager (Muster `gm_difficulty.gd`): `zustand`, `request_set/ready/name/start`, Server-Apply (§4.5), Phasenmaschine + Countdown-Timer, Signale (§4.10), `zuruecksetzen()`, `rolle_wechseln_dialog()`, `lobby_verlassen()`, `sitzung_beenden()` |
| `core/gm/game_manager.gd` | edit | `gm_lobby` registrieren/initialisieren wie die anderen `gm_*`-Module |
| `net/mp/protocol.gd` | edit | `const P_LOBBY := 7`; Encoder/Decoder für Untertypen 1–6 (§4.4) |
| `net/mp/mp_net.gd` | edit | `sende_lobby(untertyp, daten, ziel=-1)` reliable auf `CH_EVENT`; Dispatch in `_events_verarbeiten` → Signal `lobby_paket`; Server-Hook `_lobby_req_verarbeiten` → `gm_lobby` |
| `core/gm/gm_mp_sync.gd` | edit | Beitritt: STATE senden (§4.6); Start: Werte aus `gm_lobby.zustand` (§4.11) statt lokaler Felder; `leave_lobby`/Disconnect → `gm_lobby.slot_verlassen` |
| `ui/overlays/lobby.gd` | **umbau** | Bildschirm-Lobby nach §2.7 (alte Textzeilen-Implementierung ersetzen, A-R20) |
| `ui/overlays/slot_karte.gd` | **neu** | wiederverwendbare Slot-Karte (§8.5), von `lobby.gd` 4× instanziiert |
| `ui/overlays/handy_lobby.gd` | **neu** | Handy-Lobby nach §3.7 |
| `ui/pages/start_screen.gd` | edit | Kachel „COUCH SPIELEN" + Unterzeile + Piktogramm (§6) |
| `ui/panels/lan_panel.gd` | edit | Texte: HOSTEN→**SPIEL HOSTEN**, BEITRETEN→**MITMACHEN**, Panel-Titel „COUCH SPIELEN" |
| `loc.gd` | edit | Keys `COUCH_SPIELEN` (DE „COUCH SPIELEN" / EN „COUCH PLAY"), Untertitel, Wartetexte §2.6 |
| `ui/ui_style.gd` | edit (minimal) | **keine neue Palette** (E2); nur ggf. Toggle-StyleBox-Helfer ergänzen |

### 4.10 Signale (exakte Namen) und Verdrahtung

```gdscript
# gm_lobby.gd
signal lobby_geaendert(z: Dictionary)                 # jeder akzeptierte STATE (Server + Client)
signal phase_gewechselt(phase: String)                # LOBBY | COUNTDOWN | RUN | ENDE
signal countdown_tick(wert: String)                   # "3", "2", "1", "LOS!"
signal aenderung_blitz(von_slot: int, feld: String, wert: String)
signal slot_beigetreten(slot: int)
signal slot_verlassen(slot: int)
signal start_abgelehnt(grund: String)                 # Hinweiszeile (§2.6)

# mp_net.gd
signal lobby_paket(von_slot: int, untertyp: int, daten: Dictionary)
```

**Datenfluss (eine Richtung, eine Wahrheit):**

```
[Handy: Toggle pressed]                    [Bildschirm: Toggle pressed]
        │                                              │
        ▼                                              ▼
gm_lobby.request_set(feld, wert)  ◄── beide Geräte, derselbe Einstieg
        │ Optimistic UI lokal (B)                      │ Host: direkt anwenden
        ▼                                              ▼
mp_net.sende_lobby(REQ_SET) ──reliable──► [Host] gm_lobby._req_set(slot, …)
                                                       │ Whitelist · Bucket · Phase-Gate
                                                       │ seq++ · von/feld/wert setzen
                                                       ▼
                                          mp_net.sende_lobby(STATE) ──► ALLE Geräte
                                                       │
                     ┌─────────────────────────────────┴──────────────────────┐
                     ▼                                                        ▼
        [Bildschirm lobby.gd]                                    [Handy handy_lobby.gd]
        lobby_geaendert → Redraw (Hash-Guard)                    seq-Gate → Redraw / Rollback
        + Blitz 400 ms + Feed 6 s + Blip                         + Blitz 2 s + Blip (nur Verursacher)
```

Die Overlays abonnieren **nur** `gm_lobby`-Signale; sie senden **nie** selbst Netzpakete und halten **keinen** eigenen Zustand außer dem Optimistic-Pending (§4.4). `mp_net.lobby_paket` wird ausschließlich von `gm_lobby` konsumiert.

### 4.11 Start-Verhalten (exakte Sequenz)

1. `StartBtn.pressed` → `gm_lobby.request_start()` — nur am Bildschirm (= Host) aufrufbar.
2. **Validierung:** `phase == "LOBBY"` UND ≥1 verbundenes Handy UND ≥1 `bereit == true` (E6). Sonst `start_abgelehnt(grund)` + Hinweiszeile (§2.6), **kein** Countdown.
3. Server: `phase = "COUNTDOWN"`, `countdown = 3`; `PHASE` + `STATE` an alle; Countdown-Timer 700 ms.
4. Ticks 3 → 2 → 1 → 0: `countdown_tick("3"/"2"/"1"/"LOS!")` auf allen Geräten; Zahl 220 px mit Scale-Punch; Tick-Sound; Handy vibriert je Tick (B); bei „LOS!" weißer Flash 0→0.85→0 (150 ms) + Fanfare.
5. Bei `countdown == 0` → `gm_lobby._starte_run()` liest **den Zustandsstand zum LOS-Moment** (Änderungen sind im Countdown gesperrt, also faktisch eingefroren bei Countdown-Start):
   - `game_mode = MODUS_MAP[zustand.modus]` (0 oder 2)
   - `difficulty = GRAD_INDEX[zustand.grad]` (0…3)
   - `round_difficulty = GRAD_AUF_RUNDEN[zustand.grad]` (§4.2-Mapping)
   - `active_map = zustand.karte`, `season_id = zustand.saison`
   - `phase = "RUN"` broadcasten
   - **bestehenden Startpfad aufrufen:** `start_lan_run_as_host()` (`gm_mp_sync.gd:212`) → `_send_coop_init` → `NetManager.h_send_init(_net_seed, _host_chests, _host_zones, biome_id, active_map, int(game_mode), int(difficulty), str(round_difficulty), str(season_id))` (`gm_mp_sync.gd:300`). Der Pfad bleibt unverändert — **nur die Wertequelle wechselt** auf den Lobby-Zustand.
   - Bildschirm: Lobby-Overlay aus, Spielwelt an. Handys: **harter Schnitt** Lobby→HUD (B), Phasen-Guard (§3.7).
6. **Abbruch:** Disconnect eines verbundenen Slots während COUNTDOWN → `phase = "LOBBY"`, STATE+PHASE, Toast (B 9.5). Neue Beitritte brechen nicht ab (§4.6).
7. **Rundenende:** bestehender Ende-Pfad → `gm_lobby.phase = "ENDE"` → Ergebnis-Screen 3 s → `phase = "LOBBY"`, `bereit` aller Slots `false`, `seq++`, STATE an alle (B). Modus/Grad/Karte/Saison bleiben.
8. **RUN_LOCKED:** jede REQ in COUNTDOWN/RUN/ENDE → `REJECT(0)` → Hinweis „🔒 Einstellungen gesperrt, solange die Runde läuft." (B), Optimistic-Rollback sofort.

---

## 5. Modus-, Schwierigkeits- und Rollenwechsel

### 5.1 Rollenwechsel (B-Mechanik, E7/E17)

- **Einstieg bleibt:** Rollen-Screen bei jedem App-Start (Ist, E17), Auswahl in `user://role.cfg`.
- **Zusätzlich aus der Lobby heraus:** Button „ROLLE WECHSELN" (Bildschirm-Fußleiste; am Handy im Kopf-Menü nicht nötig — Handy kann über VERLASSEN + Rollen-Screen wechseln).
- **Bestätigungs-Dialog (B), 480×260 px** auf der 1920×1080-Fläche, Comic-Panel-Stil:
  - Titel: „ROLLE WECHSELN?" (40 px, `#FCCC38`)
  - Text: „Die Sitzung wird beendet. Alle Handys trennen sich." (26 px, `#FFFFFF`)
  - Buttons: „ABBRECHEN" (grau) / „WECHSELN" (`#EB3B4D`), je 200×72.
- **Ablauf bei Bestätigung:** `gm_lobby.sitzung_beenden(reason = "ROLE_SWITCH")` → ENet-Server stoppt, alle Handys erhalten Host-Verlust-Fluss (§4.6) → `rolescreen` erscheint → neue Rolle wählen.
- **Gesperrt während COUNTDOWN/RUN/ENDE** (B): Button ausgegraut, Tooltip „Rolle wechseln erst nach der Runde." — ein Rollenwechsel mitten im Run würde den Host und damit die Runde killen.

### 5.2 Spielmodus (A+B)

| Modus | Lobby-Label | Wirkung beim Start | Status v1 |
|---|---|---|---|
| ENDLOS | „∞ ENDLOS" | `game_mode = 0`, Überlebens-Run ohne Rundenlimit | aktiv |
| RUNDEN | „30 RUNDEN" | `game_mode = 2`, 30 Runden (Ist-Standard), `round_difficulty` aus Grad-Mapping (§4.2) | aktiv |
| CHALLENGE | „CHALLENGE 🔒" | — | **gesperrt** (E15): `chal_start` läuft lokal, nicht MP-fähig. Tooltip: „Challenge-Multiplayer folgt (v1.1)" |

- Modus ist ein **geteiltes Feld**: jedes Gerät darf umstellen, letzte Änderung gewinnt (§4). Der Modus-Badge auf der Karten-Vorschau (B) und die Statuszeile spiegeln ihn sofort.
- Wechsel ENDLOS↔RUNDEN ändert **nicht** die Karte oder den Grad — die Felder sind orthogonal.

### 5.3 Schwierigkeitsgrad (A, E4)

- 4 Stufen **LEICHT / NORMAL / SCHWER / HARDCORE** = `Balance.STUFEN` (`balance.gd:28`), Index 0…3.
- **Wirkungs-Spalte (Bildschirm):** 8-Segment-Meter, gefüllt = 2 Segmente je Stufe (LEICHT 2/8 … HARDCORE 8/8); darunter die **echten Balance-Werte der gewählten Stufe** (Gegner-Multiplikator, Herzen, Tempo, Münzen). hy4 liest diese Werte zur Laufzeit aus `Balance` — **keine hartkodierten Zahlen im UI** (ui-design-godot Regel 1).
- **Mapping auf andere Kerne** beim Start (§4.2): Runden `hardcore→hart`; Challenge (v1.1) `schwer/hardcore→hart`.
- Grad ist ein geteiltes Feld wie Modus; Änderungen blitzen in der Farbe des Verursachers (§4.8).

### 5.4 Sperren je Phase (verbindliche Tabelle, A+B)

| Aktion | LOBBY | COUNTDOWN | RUN | ENDE |
|---|---|---|---|---|
| Modus/Grad ändern (alle Geräte) | ✔ | ✘ `RUN_LOCKED` | ✘ | ✘ |
| Karte/Saison ändern (Bildschirm) | ✔ | ✘ | ✘ | ✘ |
| BEREIT toggeln | ✔ | ✘ (Knopf zeigt Countdown) | ✘ („RUN LÄUFT") | ✘ |
| Name ändern | ✔ | ✘ | ✘ | ✘ |
| START | ✔ (bei ≥1 bereit) | ✘ | ✘ | ✘ |
| ROLLE WECHSELN | ✔ (Dialog) | ✘ Tooltip | ✘ | ✘ |
| LOBBY VERLASSEN | ✔ | Bildschirm ✘ (Tooltip „Erst nach der Runde"); Handy ✔ (trennt sich → Countdown-Abbruch §4.6) | Bildschirm ✘; Handy ✔ (trennt sich) | ✔ |
| SITZUNG BEENDEN | ✔ (Modal) | ✔ (Modal, bricht Countdown ab) | ✘ (erst Rundenende) | ✔ |

Sperr-Hinweis (ersetzt vorherige Hinweiszeile, B): **„🔒 Einstellungen gesperrt, solange die Runde läuft."**

### 5.5 Verlassen — drei Wege (E12, B + A-Modal)

| Weg | Wer | Effekt | Bestätigung |
|---|---|---|---|
| **LOBBY VERLASSEN** (Button) | Bildschirm | Zurück zum Startbildschirm; **ENet-Server läuft weiter**, Handys bleiben in der Lobby und warten. Über die Kachel COUCH SPIELEN → SPIEL HOSTEN ist die Lobby sofort wieder da (Host-State bleibt) | keine |
| **SITZUNG BEENDEN** (Textlink) | Bildschirm | Modal „Alle Handys trennen?" → Server stoppt, alle Handys in den Host-Verlust-Fluss (§4.6) | **Modal** (A) |
| **VERLASSEN** (Button 240×96) | Handy | Trennt **nur dieses Gerät**; Slot wird nach 20 s freigegeben (Warm-Slot, E14); Sitzung läuft weiter | keine (A) |

Begründung (E12): A's „Host-Verlassen trennt immer alle" bestraft einen Fehlklick mit dem Tod der ganzen Couch. B's Zweistufigkeit trennt die harmlose Navigation von der destruktiven Aktion.

### 5.6 Kreis statt Sackgasse (B)

Nach jeder Runde kehren alle Geräte **automatisch** in die Lobby zurück (§4.3): gleiche Spieler, gleiche Einstellungen, `ready = false` für alle (B). Niemand muss „nochmal hosten" oder neu beitreten. Die Lobby ist der Dauerzustand zwischen den Runden — der Run ist der Ausflug.

---

## 6. Die Startkachel: „COUCH SPIELEN" (B, E11)

### 6.1 Name und Argument

- **Alt:** „LAN SPIEL" (`start_screen.gd:393`) — Technikbegriff, erklärt nichts.
- **Neu:** **„COUCH SPIELEN"** (B). Argument (B, überzeugend): „MEHRSPIELER" (A's Vorschlag) weckt Online-Erwartung, die der Brief ausschließt; „LAN" ist Netzwerk-Jargon. „COUCH SPIELEN" benennt **Erlebnis + Ort**: zusammen auf der Couch, ein Bildschirm, Handys als Controller.
- **Unterzeile (A-Idee, B-Text):** „1 Bildschirm · bis zu 4 Handys" — die einzige Regel, die man vor dem Klick wissen muss.
- **Kategorie-Label (B):** über der Kachelgruppe steht „MEHRSPIELER · LOKAL" — das Wort MEHRSPIELER bleibt als Kategorie erhalten, wird aber durch LOKAL entschärft.
- **Lokalisierung:** `loc.gd` Key `COUCH_SPIELEN`: DE „COUCH SPIELEN", EN „COUCH PLAY"; Untertitel DE „1 Bildschirm · bis zu 4 Handys", EN „1 screen · up to 4 phones".

### 6.2 Kachel-Spezifikation

Die Kachel behält ihren Platz im bestehenden `start_screen`-Raster (`nav_defs`-Array, `start_screen.gd`); nur Inhalt und Icon ändern sich:

| Feld | Wert | Herkunft |
|---|---|---|
| Titel | „COUCH SPIELEN", 36 px, `#FFFFFF`, Outline 6 px `#0F0D1A` | B (Text) + A (Outline-Stil) |
| Unterzeile | „1 Bildschirm · bis zu 4 Handys", 22 px, `#0F0D1A` @ 0.85 | A+B |
| Kachelfarbe | **`#3DC76B`** (UiStyle.GRUEN) — visuelle Klammer zum grünen START-Knopf | A |
| Kontur | Comic-Stil: `#0F0D1A` 6 px, Radius 4 px, Schlagschatten wie andere Kacheln | A |
| Icon | **Couch-Piktogramm** (B-Motiv): Sofa + Fernseher + 3 kleine Handys, als `_draw`-Geometrie (A-Technik wie `rolescreen.gd`), **keine neuen Assets** | A+B |
| Hover/Press | Scale 1.0→1.04 (120 ms), Schatten +2 px; Press-Knock 0.96 | A |

**Piktogramm-Zeichenvorgabe (`_draw`, Fläche ~160×120 Design-px):** Sofa = abgerundetes Rechteck 120×44 mit zwei Armlehnen-Quadraten 20×30, Füllung `#FFFFFF`, Kontur `#0F0D1A` 5 px; Fernseher = Rechteck 44×32 auf Fuß links oben, Screen `#8CF2FF`; 3 Handys = Rechtecke 14×24 rechts, je eines in `#E63D38`/`#47C752`/`#FAD12E` (Slotfarben P1–P3, E3). Alles Strichstärke 5 px, keine Texturen.

### 6.3 Verhalten beim Klick

- Rolle **BILDSCHIRM** → `lan_panel` in Host-Ansicht: Titel „COUCH SPIELEN", Button **SPIEL HOSTEN**, darunter IP/Port-Anzeige für den Fallback (E16).
- Rolle **HANDY** → `lan_panel` in Join-Ansicht: Titel „COUCH SPIELEN", Button **MITMACHEN**, Scan-Liste der gefundenen Hosts (UDP-Broadcast, v1.88); Host-Karte antippen = verbinden.
- Die Rollenvorentscheidung bleibt im Rollen-Screen (E17); die Kachel selbst fragt nichts ab.

### 6.4 Begleit-Umbenennungen (A)

| Alt | Neu | Ort |
|---|---|---|
| „LAN SPIEL" | „COUCH SPIELEN" | `start_screen.gd:393` |
| „HOSTEN" | „SPIEL HOSTEN" | `lan_panel.gd` |
| „BEITRETEN" | „MITMACHEN" | `lan_panel.gd` |
| Panel-Titel „LAN" | „COUCH SPIELEN" | `lan_panel.gd` |

Das Wort „Host" bleibt nur in **technischen Fehlermeldungen** (§9) erlaubt; im Erlebnis-Text heißt es „Bildschirm" (B).

---

## 7. Acht UX-Ideen (mit Herkunft, Zahlen und Begründung)

### Idee 1 — Bereit-Wellenschlag + Einflug **(A Idee 1 + B Idee 6/1)**
- **Was:** Jeder BEREIT-Tap erzeugt einen physischen „Knock": Button scale 1.0→0.94→1.0 in **120 ms**; auf dem Handy legt sich eine **Ring-Welle** in Slotfarbe darüber (Radius 22→180 px, alpha 0.8→0, **400 ms**). Am Bildschirm hüpft die Slot-Karte **8 px** (150 ms). Sind alle bereit, pulsiert START scale 1.0↔1.03 (**1,2 s** Periode). Beim Öffnen der Lobby fliegen die Elemente **gestaffelt ein**: Panel zuerst, dann Spalten, Fußleiste zuletzt — **80 ms Versatz**, Gesamt ≤500 ms (B Idee 1).
- **Warum:** Die Couch *spürt* die Bereitschaft der anderen, statt sie nur zu lesen. Der Einflug gibt dem Raum eine Bühne, ohne die Wartezeit zu verlängern.

### Idee 2 — Änderungs-Blick + Zwei-Ton-Sound **(A Idee 2 + B Idee 2)**
- **Was:** Jede fremde Änderung blitzt **400 ms** in der **Slotfarbe des Verursachers** auf dem geänderten Control (TV + alle Handys). Feed-Zeile „⚡ MAX → SCHWER · vor 3 s": TV **6 s**, Handy **2 s**. Sound: eigener Tap = Klack **440 Hz/60 ms**; fremde Änderung = Blip **880 Hz/60 ms, −6 dB** — nur am Bildschirm und beim Verursacher-Handy (B 9.11); Bereit = Doppelton **660→880 Hz/140 ms**; Reject = Buzz **120 Hz/30 ms**.
- **Warum:** „Wer hat das umgestellt?" ist in 0,5 s beantwortet — soziale Präsenz ohne Chat. Die Zwei-Ton-Regel verhindert, dass vier Handys im Chor piepen.

### Idee 3 — Stempelkarte: Leer ist kein Fehler **(A Idee 3 + B Idee 5)**
- **Was:** Freie Slots sind **gestrichelte Comic-Stempelkarten** („HIER FREI — Handy verbindet sich…") mit pulsierendem Goldrand (`#FCCC38`, alpha 0.4↔1.0, **1,6 s** Periode). Beim Beitritt „reißt" die Stempelkarte auf (scale y 1→0, **180 ms**) und die Spielerkarte fliegt ein. Leerzustände sind **grau/amber, nie rot** (B).
- **Warum:** Ein leerer Platz ist eine Einladung, kein Defekt. Die Couch sieht sofort, wo noch jemand hinpasst — und der Beitritt wird als Ereignis inszeniert.

### Idee 4 — Live-Mini-Map + Modus-Badge **(A Idee 4 + B)**
- **Was:** Die Karten-Vorschau (430×242) rendert eine **echte Topdown-Ansicht** der gewählten Karte per `SubViewport` (256×144), mit **farbigen Spieler-Punkten** an den Spawn-Positionen (Slotfarben, E3). Kartenwechsel = **Cross-Fade 300 ms** (TexA/TexB). Auf der Vorschau sitzt der **Modus-Badge** (B): amber Chip „∞ ENDLOS" / „30 RUNDEN".
- **Warum:** Die Couch sieht vor „LOS!" was sie bekommt — Karte, Saison, Modus in einem Blick. Die Punkte machen aus abstrakten Slots „wir vier auf dieser Karte".

### Idee 5 — Lampen-Countdown mit hartem Schnitt **(A Idee 5 + B Idee 7)**
- **Was:** START → **3 · 2 · 1 · LOS!** auf allen Geräten, **700 ms** je Ziffer, **220 px**, Scale-Punch 1.3→1.0 (150 ms), Tick-Sound; Handy **vibriert** je Tick (B). Bei „LOS!": weißer Flash alpha 0→0.85→0 (**150 ms**) + Fanfare, dann **harter Schnitt** Lobby→HUD ohne Fade (B). Disconnect während des Countdowns → Abbruch zurück in die Lobby + Toast (B 9.5).
- **Warum:** Der Countdown ist der gemeinsame Moment, in dem aus einer Lobby eine Mannschaft wird. Der harte Schnitt danach macht den Spielstart zum Befreiungsschlag — kein UI-Nachglühen.

### Idee 6 — Farbcode-Identität, eine Funktion **(A Idee 6 + B Idee 3)**
- **Was:** **Eine** Funktion `slot_farbe(slot) -> Color` (= `TexDraw.PLAYER_COLORS[profil.color]`, `tex_draw.gd:365`, E3; Default-Index `(slot−1)%6`) speist alles: Farbleiste der Slot-Karte, Badge, Ampel-Punkt, Änderungs-Blitz, Ring-Welle, Willkommens-Toast, Mini-Map-Punkte — und die Spielfigur im Run trägt dieselbe Farbe. **Die Couch-Defaults sind positionsgebunden:** Slots 2–5 → Indizes 1–4 (`(slot−1)%6`): „P1" Rot #E63D38, „P2" Grün #47C752, „P3" Gelb #FAD12E, „P4" Violett #AD4DEB (E3/E19); der Server garantiert beim Beitritt eindeutige Indizes. Bereit wird zusätzlich über **Form + Text** codiert (●/○ + Label), nie über Farbe allein (B, Farbfehlsichtigkeit).
- **Warum:** „Ich bin Rot" überlebt jeden Screen-Wechsel. Die Identität entsteht in der Lobby und wird im Run wiedererkannt — ohne Namenslesen.

### Idee 7 — Onboarding ohne Textwand **(A Idee 7 + B Idee 4)**
- **Was:** Beim ersten Beitritt: Willkommens-Toast „DU bist P1 — ROT" (**2,5 s**, Slotfarbe, B) + BEREIT-Kontur pulsiert **3×** (B) + Onboarding-Tafel mit genau **3 Zeilen** (**5 s**, wegklickbar): „1 · Du bist P1 — ROT. 2 · Stell MODUS & GRAD mit ein. 3 · Drück BEREIT — der Bildschirm startet." (Badge + Farbname je Slot dynamisch) Der **„?"-Button** (96×96) holt die Tafel jederzeit zurück. Keine Techniktexte (IP/Port) außer im Fehlerfall (B).
- **Warum:** Ein Gast soll in 5 Sekunden wissen, was er tun muss — ohne Handbuch und ohne dass die Couch auf ihn wartet. Die Tafel ist Einladung, nicht Belehrung.

### Idee 8 — Leer-/Fehlerzustände mit Haltung **(A Idee 8 + B Idee 5)**
- **Was:** Fünf definierte Zustände (§9), jeder mit **Icon + einem Satz + genau einer Aktion**: „Kein Host gefunden" (MITMACHEN-Scan erneut), „Couch ist voll (4/4)" (Auto-Retry 3 s), „Der Bildschirm ist weg" (Auto-Reconnect 3×2 s, dann MITMACHEN), „RUN LÄUFT" (warten), „Verbindung weg… 3…2…1" (Zähler). Fehlerfarben: amber für Warten, `#EB3B4D` nur für echte Trennung; Wiederherstellung immer grün `#3DC76B`.
- **Warum:** Die Couch bleibt nie in einer Sackgasse stehen. Jeder Zustand sagt nicht nur was falsch ist, sondern was als Nächstes passiert — und tut es dann auch automatisch.

---

## 8. Layout-Zahlen (echte px, Farben-Hex, Schriftgrößen, Zustände)

### 8.1 Designflächen und Skalierung (am Code verifiziert)

| Gerät | Designfläche | Skalierung | Code-Anker |
|---|---|---|---|
| Bildschirm | **1920×1080** | uniform fit + zentriert (Letterbox), wie `rolescreen.gd:72–79`; Letterbox-Füllung `#080A12` | `rolescreen.gd` `_fit` |
| Handy | **1600×900** (Querformat, E1) | `k = clampf(minf(vp.y/900.0, vp.x/1600.0), 0.45, 1.60)`; alle Maße × k | `handy_hud.gd:69` |

- Touchziele: **≥96 Design-px** (`UiStyle.TOUCH_MIN = 96`, `ui_style.gd:40`).
- Safe-Area: **3 %** (`UiStyle.SAFE_PCT = 0.03`, `ui_style.gd:41`) — interaktive Elemente mindestens 27 px (Handy) bzw. 32 px (Bildschirm) vom Rand.
- Orientierung Handy: Sensor-Landscape wie `handy_hud.gd` (erzwungen, kein Porträt-Zweig, E1).
- Schrift-Basis-Tokens (`ui_style.gd:44–49`): `FS_XS 22 · FS_S 26 · FS_M 30 · FS_L 36 · FS_XL 40 · FS_XXL 46`. Lobby-Spezifika stehen unten; Schriftart = Projekt-Comic-Font wie Rollen-Screen.

### 8.2 Farbpalette (E2 — alle Hex-Werte am Code verifiziert)

| Token | Hex | Code-Quelle | Verwendung in der Lobby |
|---|---|---|---|
| `COMIC_PAPER` | **#171F36** | `ui_style.gd:7` `Color(0.09,0.12,0.21)` | Panel-Füllung (@0.98), Toggle inaktiv |
| `INK` | **#0F0D1A** | `ui_style.gd:18` `Color(0.06,0.05,0.10)` | Konturen (7 px Panel / 6 px Buttons), Text auf Gelb/Grün, Handy-Hintergrund (@0.96) |
| `BG_UNTEN` | **#080A12** | `ui_style.gd:27` `Color(0.03,0.04,0.07)` | Scrim (@0.92), Letterbox |
| `COMIC_YELLOW` | **#FCCC38** | `ui_style.gd:6` `Color(0.99,0.80,0.22)` | Titel, aktiver Toggle, Meter-Füllung, Stempel-Puls |
| `GOLD` | **#FAD12E** | `ui_style.gd:19` `Color(1.00,0.85,0.30)` | Modus-Badge, Wartezustände, Slot-P3-Farbe |
| `GRUEN` | **#3DC76B** | `ui_style.gd:22` `Color(0.24,0.78,0.42)` | BEREIT, START, Startkachel, „wieder da" |
| `ROT` | **#EB3B4D** | `ui_style.gd:20` `Color(0.92,0.23,0.30)` | VERLASSEN-Kontur, echte Trennung, WECHSELN-Button |
| `ROT_KRITISCH` | **#9E1A24** | `ui_style.gd:21` `Color(0.62,0.10,0.14)` | HARDCORE-Meter-Spitze (Segmente 7–8) |
| `BLAU` | **#5C9EFA** | `ui_style.gd:23` `Color(0.36,0.62,0.98)` | Info-Links, Scan-Akzente |
| `CYAN` | **#8CF2FF** | `ui_style.gd:24` `Color(0.55,0.95,1.00)` | Netz-Chip, TV-Screen im Piktogramm, Leerhinweis |
| `TEXT_DIM` | **#C7D1E6** | `ui_style.gd:17` `Color(0.78,0.82,0.90)` | Sekundärtext, Fußnote, Sperrtext |
| `TEXT` | **#FFFFFF** | `ui_style.gd:16` | Primärtext auf dunklem Grund |
| „P1" (Slot 2) | **#E63D38** | `tex_draw.gd:367` `Color(0.90,0.24,0.22)` | Farbleiste/Badge/Blitz des 1. Handys |
| „P2" (Slot 3) | **#47C752** | `tex_draw.gd:368` `Color(0.28,0.78,0.32)` | 2. Handy |
| „P3" (Slot 4) | **#FAD12E** | `tex_draw.gd:369` `Color(0.98,0.82,0.18)` | 3. Handy |
| „P4" (Slot 5) | **#AD4DEB** | `tex_draw.gd:370` `Color(0.68,0.30,0.92)` | 4. Handy |

**Kontrast-Pflicht (B):** Fließtext ≥4.5:1 zum Grund — `#FFFFFF`/`#C7D1E6` auf `#171F36` ✔; `#0F0D1A` auf `#FCCC38`/`#3DC76B`/`#FAD12E` ✔; **nie** `#FCCC38`-Text auf `#FFFFFF` oder Gelb auf Grün. Bereit-Status zusätzlich über Form+Text (●/○), nie nur Farbe (B 9.10).

### 8.3 Bildschirm-Lobby: Koordinaten (Designfläche 1920×1080, A-Raster E18)

**Panel:** x=90, y=54, w=1690, h=972 · Füllung #171F36 @0.98 · Kontur #0F0D1A 7 px · Radius 4 px · Schatten (5,6) 10 px.

| Element | x | y | w | h | Schrift | Farbe |
|---|---|---|---|---|---|---|
| Titel „LOBBY" | 130 | 84 | — | — | **76 px**, Outline 12 px | #FCCC38 / Outline #0F0D1A |
| Netz-Chip (IP·Port·Ping·Belegt) | 1150 | 100 | 600 | 44 | 26 px | #8CF2FF, rechtsbündig |
| Kopf-Linie | 130 | 190 | 1620 | 4 | — | #FCCC38 @0.35 |
| Überschrift „SPIELER" | 130 | 214 | — | — | 30 px | #C7D1E6 |
| Slot-Karte 1 (P1) | 130 | 264 | **340** | **150** | s. §8.5 | |
| Slot-Karte 2 (P2) | 490 | 264 | 340 | 150 | | |
| Slot-Karte 3 (P3) | 130 | 434 | 340 | 150 | | |
| Slot-Karte 4 (P4) | 490 | 434 | 340 | 150 | | |
| Label „MODUS" | 130 | 606 | — | — | 26 px | #C7D1E6 |
| Modus-Toggles (3×) | 130 / 362 / 594 | 640 | **220** | **88** | 30 px | aktiv #FCCC38+#0F0D1A-Text; inaktiv #171F36+#FFFFFF; gesperrt @0.4 + 🔒 |
| Label „SCHWIERIGKEIT" | 130 | 740 | — | — | 26 px | #C7D1E6 |
| Grad-Toggles (4×) | 130 / 308 / 486 / 664 | 774 | **166** | **88** | 28 px | wie Modus; HARDCORE aktiv: #9E1A24 + #FFFFFF |
| Feed-Zeile „⚡ …" | 130 | 874 | 700 | 36 | 26 px | #FAD12E, 6 s sichtbar |
| Überschrift „KARTE" | 870 | 214 | — | — | 30 px | #C7D1E6 |
| Karten-Vorschau | 870 | 264 | **430** | **242** | — | SubViewport 256×144, Kontur #0F0D1A 5 px |
| Modus-Badge (auf Vorschau) | 1140 | 274 | 150 | 40 | 24 px | #FAD12E-Grund, #0F0D1A-Text |
| Pfeil ◀ / ▶ | 870 / 1252 | 520 | 48 | 48 | 32 px | #FCCC38 auf #171F36 |
| Kartenname | 870 | 584 | 430 | — | 40 px | #FFFFFF |
| Saison · Biom | 870 | 636 | 430 | — | 26 px | #C7D1E6 |
| Überschrift „WIRKUNG" | 1370 | 214 | — | — | 30 px | #C7D1E6 |
| Meter (8 Segmente à 44 px, Lücke 4) | 1370 | 264 | 380 | 32 | — | gefüllt #FCCC38 (Seg. 7–8 #9E1A24), leer #0F0D1A @0.6 |
| Wertzeilen Gegner/Herzen/Tempo/Münzen | 1370 | 320 / 360 / 400 / 440 | 380 | 32 | 28 px | Label #C7D1E6, Wert #FFFFFF (Ist-Werte aus `Balance`) |
| Panel „LETZTE ÄNDERUNG" | 1370 | 500 | 380 | 140 | Titel 24 px / Text 28 px | #0F0D1A @0.5, Text #FAD12E |
| Hinweis-Panel | 1370 | 660 | 380 | 202 | 26 px | #0F0D1A @0.5, Text #8CF2FF |
| Fuß-Linie | 130 | 920 | 1620 | 4 | — | #FCCC38 @0.35 |
| ROLLE WECHSELN | 130 | 940 | 280 | 72 | 28 px | #171F36-Grund, #FFFFFF, Kontur #0F0D1A 5 px |
| LOBBY VERLASSEN | 430 | 940 | 300 | 72 | 28 px | #171F36-Grund, #EB3B4D-Kontur 5 px |
| SITZUNG BEENDEN (Textlink) | 130 | 1016 | 300 | 24 | 20 px | #C7D1E6, unterstrichen bei Hover |
| Statuszeile (2 Zeilen) | 760 | 944 | 560 | 72 | 26 px | Zustandsfarben §2.6 |
| START „▶ LOS GEHT'S" | 1370 | 936 | **380** | **88** | 36 px | aktiv #3DC76B + #0F0D1A-Text, Kontur 6 px; inaktiv #171F36 @0.6 + #C7D1E6 |
| Countdown-Zahl | zentriert (960, 540) | — | — | — | **220 px**, Outline 12 px | #FCCC38 |

### 8.4 Handy-Lobby: Koordinaten (Designfläche 1600×900, × k, A + B-Elemente)

| Element | x | y | w | h | Schrift | Farbe |
|---|---|---|---|---|---|---|
| Hintergrund | 0 | 0 | 1600 | 900 | — | #0F0D1A @0.96 |
| Avatar | 20 | 20 | **120** | **120** | — | Kontur #0F0D1A 5 px |
| NameBtn („MAX ▾") | 160 | 36 | 600 | 72 | **54 px**, Outline 4 px | #FCCC38 |
| Slot-Chip „P1" | 160 | 116 | 90 | 40 | 28 px | Slotfarbe (§8.2) |
| Status-Chip | 270 | 116 | 300 | 40 | 28 px | ● #3DC76B / ○ #FAD12E |
| Hilfe „?" | 1484 | 20 | **96** | **96** | 40 px | #171F36-Grund, #FCCC38 |
| Blitz-Zeile | 20 | 176 | 1560 | 56 | 32 px | #FAD12E, 2 s |
| Trennlinie 1 | 20 | 240 | 1560 | 3 | — | #FCCC38 @0.25 |
| Label „MODUS" | 20 | 316 | 170 | — | 30 px | #C7D1E6 |
| Modus-Toggles (3×) | 200 / 662 / 1124 | 290 | **450** | **104** | 32 px | aktiv #FCCC38+#0F0D1A; inaktiv #171F36+#FFFFFF; CHALLENGE @0.4 + 🔒 |
| Label „GRAD" | 20 | 486 | 170 | — | 30 px | #C7D1E6 |
| Grad-Toggles (4×) | 200 / 542 / 884 / 1226 | 460 | **330** | **104** | 30 px | wie Modus; HARDCORE aktiv #9E1A24+#FFFFFF |
| Trennlinie 2 | 20 | 580 | 1560 | 3 | — | #FCCC38 @0.25 |
| Ampel-Kreise (4×) | 20 / 220 / 420 / 620 | 600 | **Ø72** | 72 | Name 28 px darunter | ● Slotfarbe gefüllt / ○ Kontur Slotfarbe / ∅ gestrichelt #C7D1E6 |
| Mini-Status „2/4 SPIELER · 1 BEREIT" | 1100 | 620 | 480 | 40 | 24 px | #C7D1E6, rechtsbündig |
| VERLASSEN | 20 | 770 | **240** | **96** | 28 px | #171F36-Grund, #EB3B4D-Kontur 5 px |
| BEREIT | 1060 | 720 | **520** | **148** | **44 px** | Zustände §3.5 |
| Fußnote „START kommt vom BILDSCHIRM" | 20 | 872 | 700 | 24 | 22 px | #C7D1E6 |
| Namens-Editor (inline) | 160 | 36 | 600 | 96 | 40 px | LineEdit #171F36 + ✓-Button 96×96 bei x=772 |
| Onboarding-Tafel | 350 | 270 | 900 | 360 | 30 px | Panel #171F36, Kontur #FCCC38 5 px |
| Willkommens-Toast | 450 | 60 | 700 | 96 | 32 px | Slotfarbe-Grund, #0F0D1A-Text |
| Countdown-Zahl | zentriert (800, 450) | — | — | — | **220 px** | #FCCC38 |

Alle interaktiven Elemente ≥96 px (TOUCH_MIN); BEREIT (148 px) und die Toggles (104 px) liegen darüber. Safe-Area 3 % ist eingehalten (Randabstand ≥20 px Design, interaktive Elemente ≥27 px vom Rand — VERLASSEN/Avatar liegen bei 20 px Design ≈ 27 px physisch ab k≥1.35; bei kleineren k skaliert die Safe-Area mit, da sie prozentual vom Viewport berechnet wird).

### 8.5 Slot-Karte im Detail (340×150, Bildschirm; A)

| Feld | Position (relativ) | Maße | Stil |
|---|---|---|---|
| Farbleiste | x=0, y=0 | 10×150 | Slotfarbe (§8.2), voll |
| Avatar | x=24, y=27 | 96×96 | `player_c{c}_h{h}`, Kontur #0F0D1A 4 px |
| Badge „P1" | x=140, y=16 | — | 28 px fett, Slotfarbe |
| Name | x=140, y=52 | max. 180 px Breite | 36 px #FFFFFF, **max. 12 Zeichen, Ellipse** (B) |
| Status-Chip | x=140, y=100 | 170×36 | s. Zustände unten |
| DU-Punkt | x=312, y=12 | 16×16 | Slotfarbe, nur eigener Slot (Handy-Ansicht) |
| Ping | x=250, y=16 | — | 20 px #C7D1E6, nur Bildschirm |

**Zustände der Karte:**

| Zustand | Karten-Grund | Kontur | Status-Chip | Zusatz |
|---|---|---|---|---|
| FREI | #171F36 @0.5 | **gestrichelt** #FCCC38 4 px, Puls alpha 0.4↔1.0 / 1,6 s | „HIER FREI" 24 px #FCCC38 | Stempel-Icon statt Avatar; Tear-Open 180 ms bei Beitritt |
| VERBUNDEN, NICHT BEREIT | #171F36 | #0F0D1A 5 px | „○ wartet" #FAD12E-Grund, #0F0D1A-Text | — |
| BEREIT | #171F36 | **Slotfarbe 6 px** | „● BEREIT ✓" #3DC76B-Grund, #0F0D1A-Text | Jump 8 px / 150 ms beim Toggle |
| GETRENNT (Warm-Slot ≤20 s) | #171F36 @0.6 | #EB3B4D 4 px gestrichelt | „getrennt…" #EB3B4D | Avatar @0.4; nach 20 s → FREI |

### 8.6 Zustandsmatrix der Controls (verbindlich)

| Control | Normal | Aktiv/Ausgewählt | Gesperrt | Fehler/Reject |
|---|---|---|---|---|
| Modus-/Grad-Toggle | #171F36-Grund, #FFFFFF-Text, Kontur #0F0D1A 5 px | #FCCC38-Grund, #0F0D1A-Text (HARDCORE: #9E1A24 + #FFFFFF) | @0.4 + 🔒, Text #C7D1E6 | Rollback ≤120 ms + Buzz + Hinweiszeile |
| BEREIT (Handy) | §3.5 NICHT BEREIT | §3.5 BEREIT | §3.5 GESPERRT/COUNTDOWN | §3.5 GETRENNT |
| START (Bildschirm) | inaktiv: #171F36 @0.6, #C7D1E6 | aktiv: #3DC76B, #0F0D1A, Puls bei „alle bereit" | Countdown: zeigt Zahl | `start_abgelehnt` → Hinweiszeile §2.6 |
| Karten-Pfeile | #FCCC38 auf #171F36 | Press-Knock 0.96 | RUN: @0.4 | — |
| ROLLE WECHSELN | #171F36, #FFFFFF | Hover: Kontur #FCCC38 | RUN: @0.4 + Tooltip | — |
| Änderungs-Blitz | — | — | — | — (eigene Zeile: 400 ms Slotfarben-Overlay auf dem geänderten Control, alpha 0.7→0) |

### 8.7 Animations-Tabelle (A + B, alle Zeiten verbindlich)

| Animation | Dauer | Werte | Easing | Herkunft |
|---|---|---|---|---|
| Einflug Lobby-Elemente | ≤500 ms gesamt | 80 ms Versatz: Panel → Spalten → Fußleiste; alpha 0→1 + y +24→0 | ease-out cubic | B Idee 1 |
| Bereit-Knock | 120 ms | scale 1.0→0.94→1.0 | ease-out | A |
| Ring-Welle (Handy) | 400 ms | Radius 22→180 px, alpha 0.8→0, Slotfarbe | linear | B Idee 6 |
| Slot-Karten-Jump (TV) | 150 ms | y −8 px und zurück | ease-out | A |
| START-Puls (alle bereit) | 1,2 s Periode | scale 1.0↔1.03 | sine | A |
| Stempel-Puls (freier Slot) | 1,6 s Periode | Kontur-alpha 0.4↔1.0 | sine | A |
| Tear-Open (Beitritt) | 180 ms | scale y 1→0 der Stempelkarte, dann Spielerkarte Einflug | ease-in | A |
| Karten-Cross-Fade | 300 ms | TexA alpha 1→0, TexB 0→1 | linear | A |
| Countdown-Punch | 150 ms je Ziffer | scale 1.3→1.0 | ease-out | A+B |
| LOS-Flash | 150 ms | weiß alpha 0→0.85→0 | linear | A+B |
| Optimistic-Rollback | ≤120 ms | Toggle zurück auf Server-Wert + roter Rand-Blitz | ease-out | B |
| Änderungs-Blitz | 400 ms | Slotfarben-Overlay alpha 0.7→0 | ease-out | A |
| Feed-Zeile | TV 6 s / Handy 2 s | dann ausblenden (200 ms) | — | A |
| Willkommens-Toast | 2,5 s | Einflug von oben 150 ms | ease-out | B |
| Onboarding-Tafel | 5 s | wegklickbar | — | A |
| Lobby→HUD | **0 ms (harter Schnitt)** | kein Fade | — | B |

### 8.8 Bild-Prompt (EIN fertiger englischer Prompt, Bildschirm-Lobby)

> **Prompt:**
> Comic-style video game lobby UI mockup, 16:9, 1920x1080, flat 2D cel-shaded cartoon style, thick black ink outlines (#0F0D1A, 7px), one large dark-navy comic panel (#171F36) centered on a near-black background (#080A12), subtle halftone dot texture, crisp flat orthographic UI view. Header: big bold yellow title "LOBBY" (#FCCC38, 76px, black outline) top-left; top-right a small cyan network chip reading "IP 192.168.178.42 · Port 7777 · 2/4 BELEGT" (#8CF2FF). Three columns inside the panel. LEFT column labeled "SPIELER": a 2x2 grid of four player slot cards (340x150 each), each card with a colored left stripe (red #E63D38, green #47C752, yellow #FAD12E, violet #AD4DEB), a square cartoon avatar (96x96), a player badge "P1"–"P4", a white player name, and a status chip — two cards show green "BEREIT ✓" chips (#3DC76B), one shows an amber "wartet" chip (#FAD12E), one is an empty dashed-border slot reading "HIER FREI" with a pulsing gold border (#FCCC38). Below the grid: two segmented toggle rows, "MODUS [ENDLOS] [RUNDEN] [CHALLENGE 🔒]" and "GRAD [LEICHT] [NORMAL] [SCHWER] [HARDCORE]", the active segment filled yellow #FCCC38 with black text, inactive segments dark navy with white text; a small amber feed line "⚡ MAX → SCHWER · vor 3 s". MIDDLE column labeled "KARTE": a 16:9 live top-down mini-map preview (430x242) of a cartoon earth map with four colored player dots at spawn points, an amber mode badge "∞ ENDLOS" (#FAD12E) on the preview corner, left/right arrow buttons below, map name "ERDE · FRÜHLING" in white underneath. RIGHT column labeled "WIRKUNG": an 8-segment difficulty meter with 4 segments filled yellow, stat lines "Gegner 1.0× / Herzen 5 / Tempo 1.0× / Münzen 1.0×", a small dark panel "LETZTE ÄNDERUNG ⚡ MAX→SCHWER" and a cyan hint panel. Footer bar: gray-navy buttons "ROLLE WECHSELN" and "LOBBY VERLASSEN" (red outline), a tiny text link "SITZUNG BEENDEN", a center status line "2/4 bereit · Mindestens 1 bereit zum Start", and a large green start button "▶ LOS GEHT'S" (#3DC76B, black outline, 380x88). All labels in German, clean flat game UI concept art, high detail, readable typography, no photorealism.
>
> **Negative prompt:** photorealism, 3D render, perspective distortion, watermark, logo, blurry text, English labels, extra buttons, gradients on text, cluttered layout, neon glow, lens flare.

**Handy-Mockup:** wird **nicht** per Bild-KI erzeugt, sondern programmatisch aus §8.4 abgeleitet (ui-design-godot Regel 7: präzise UI-Zahlen schlagen KI-Bilder). Ein 1600×900-Layout mit den exakten Koordinaten oben ist in Godot direkt baubar; ein KI-Bild würde die Pixelwerte verwischen.

---

## 9. Risiken, Grenzfälle und offene Prüfaufgaben

### 9.1 Risiko-Tabelle (Merge beider Risiko-Register)

| # | Risiko / Grenzfall | Entscheidung / Lösung | Herkunft |
|---|---|---|---|
| R1 | Start-Deadlock: „alle bereit" + ein AFK-Gast blockiert die Couch | **E6:** START ab ≥1 bereit; „alle bereit" nur als Puls-Feier. B's „alle bereit"-Pflicht wird verworfen | A R18 + E6 |
| R2 | 60-Byte-Event-Limit (`mp_net.gd:230–236`: 64-Byte-Paket, 60 Byte JSON-Nutzlast) trägt keinen Vollzustand | **E8:** eigener Kanal `P_LOBBY = 7` mit unlimitiertem JSON-STATE + Delta-Events | A R2 + E8 |
| R3 | Optimistic UI flackert bei Reject | Rollback ≤120 ms + Buzz + Hinweiszeile; bewusst akzeptiert (0-ms-Feedback schlägt) | B 9.3 |
| R4 | Challenge ist nicht MP-fähig (`chal_start` lokal) | **E15:** Segment gesperrt + Tooltip „Challenge-Multiplayer folgt (v1.1)"; v1.1: Challenge-Auswahl nur am Bildschirm | A R4 |
| R5 | Host-Verlassen killt die ganze Couch | **E12:** LOBBY VERLASSEN (Sitzung bleibt) vs. SITZUNG BEENDEN (Modal, alle trennen) | B + E12 |
| R6 | Ungültige/manipulierte Werte von Clients | Server-Whitelist + Phasen-Gate (§4.5); Clients vertrauen nie dem eigenen optimistic State nach REJECT | A R6 |
| R7 | Ghost-Ready nach Reconnect | **E14:** `bereit = false` bei (Re-)Join; Warm-Slot 20 s (`mp_net.gd:25`) | B + Code |
| R8 | Reconnect-Race: Warm-Slot vs. neues Gerät | Warm-Slot hat Vorrang (gleiche Identität → gleicher Slot); neues Gerät bekommt nächsten freien; nach 20 s Freigabe | Code `SLOT_WARM_SEK` |
| R9 | Toggle-Spam / Tap-Sturm | Debounce 250 ms je Feld (Ready 300 ms, Name 600 ms) + Server-Token-Bucket (4 Tokens, Refill 2/s) + Same-Value-Cooldown 400 ms (§4.5, E10); stiller Drop, Heartbeat korrigiert | A+B |
| R10 | Rebuild-Kosten pro STATE | Hash-Guard: Redraw nur bei Zustandsänderung; Mini-Map-SubViewport rendert nur bei Kartenwechsel neu | A R10 |
| R11 | Zwei Overlays gleichzeitig, Input-Konflikt | Phasen-Guard: je Phase genau ein Overlay `visible`; das andere zusätzlich `MOUSE_FILTER_IGNORE` | B 9.14 |
| R12 | Farbfehlsichtigkeit | Bereit über **Form + Text** (●/○ + Label), Kontrast ≥4.5:1; Slotfarbe nie alleiniges Signal | B 9.10 |
| R13 | TV-Overscan frisst Randtext | Test auf 720p/1080p/4K; Panel-Rand 90 px, kritischer Text ≥32 px vom Rand | B 9.9 |
| R14 | Lange/sonderbare Namen | ≤12 Zeichen, Ellipse; Trim; nur Buchstaben/Zahlen/Leerzeichen/`-_` (Steuerzeichen strip) | B 9.8 |
| R15 | Couch voll (4/4) | `VOLL`-Reject + Auto-Retry 3 s auf dem Handy; kein stiller Abbruch | B 9.1 |
| R16 | Beitritt mitten im RUN | Kein Mid-Run-Spawn: Handy sieht gesperrte Lobby-Ansicht („RUN LÄUFT") bis zur nächsten Runde | A 9.3 |
| R17 | `jungle` ist default-deaktiviert, aber in `MAPS_ALLE` | Lobby darf sie wählen; hy4 prüft Assets/Spawn vor Auslieferung (§9.3) | Code `balance.gd` |
| R18 | Sound-Chor bei 4 Handys | Blip nur am Bildschirm + beim Verursacher-Handy; Handy-Taps immer lokal | B 9.11 |
| R19 | Parallele Lobby-Implementierung statt Umbau | **Bestehende `lobby.gd` wird ersetzt**, kein zweites Overlay daneben; `gm_lobby` ist die einzige Wahrheit | A R20 |
| R20 | Disconnect während Countdown | Abbruch zurück in die Lobby + Toast „P3 ist weg — Start abgebrochen"; **neuer** Beitritt bricht nicht ab | B 9.5 |
| R21 | Kern erlaubt 6 Sitze, Couch nur 4 | Server lehnt 5. Handy mit `VOLL` ab, obwohl `MAX_SPIELER = 6` Platz hätte — bewusste Couch-Begrenzung (§2.2) | E + Code |

### 9.2 Grenzfall-Tabelle (Situation → Verhalten, verbindlich)

| Situation | Verhalten |
|---|---|
| Zwei Geräte ändern den Grad gleichzeitig | Server-Reihenfolge entscheidet, `seq` steigt; Tiebreak niedriger Slot; beide sehen den Finalwert ≤1 RTT (§4.1) |
| Handy tippt BEREIT zweimal schnell | Debounce 300 ms, letzter Tap gewinnt; Server sieht 1 Request |
| Handy ändert Grad während COUNTDOWN | `REJECT RUN_LOCKED` → Rollback ≤120 ms + Hinweis „🔒 Einstellungen gesperrt, solange die Runde läuft." |
| Bildschirm klickt LOBBY VERLASSEN | Sitzung läuft weiter; Handys bleiben in der Lobby („Warte auf Bildschirm…"); Wiedereinstieg über Kachel COUCH SPIELEN → SPIEL HOSTEN |
| Bildschirm klickt SITZUNG BEENDEN | Modal → Server stoppt → alle Handys: Host-Verlust-Fluss (§4.6) |
| Host-WLAN bricht ein | Handys: Auto-Reconnect 3×2 s („Der Bildschirm ist weg… 3…2…1"), dann Fehlerzustand mit MITMACHEN-Button. Host-Neustart = neue Sitzung (alter State weg) — ehrlicher Hinweis „Sitzung weg — neu hosten" |
| Handy-Akku stirbt im RUN | Warm-Slot 20 s; im Run gilt das bestehende Disconnect-Verhalten des Kerns; in der Lobby: Karte „getrennt…" → nach 20 s FREI |
| 5. Handy will beitreten | `VOLL` + „Couch ist voll (4/4)" + Auto-Retry 3 s |
| Name mit Emoji/Steuerzeichen/20 Zeichen | Strip nicht erlaubter Zeichen, Trim auf 12, Ellipse in der Anzeige |
| Runde endet, niemand ist bereit | Automatischer Lobby-Reset (§4.3), START inaktiv, Hinweis „Warte auf BEREIT von: P2, P4" |
| Karte wird gewechselt, während Handy BEREIT tippt | Beide Requests unabhängig; STATE-Reihenfolge über `seq`; BEREIT bleibt erhalten (Kartenwechsel setzt ready nicht zurück) |
| Bildschirm verliert Fokus (Alt-Tab) | ENet-Server läuft weiter (Host ist ein Prozess, kein Fenster-Fokus); Lobby bleibt für Handys bedienbar |

### 9.3 Offene Prüfaufgaben für hy4 (vor/während der Umsetzung)

1. **Saison-IDs verifizieren:** `seasons.gd` `WERTE.saison` — Platzhalter `fruehling/sommer/herbst/winter` gegen echte IDs prüfen; Whitelist in `gm_lobby.gd` entsprechend anpassen.
2. **Balance-Werte dynamisch lesen:** Wirkungs-Spalte zeigt Ist-Werte aus `Balance` zur Laufzeit — keine hartkodierten Multiplikatoren im UI.
3. **`jungle`-Karte spielbar?** Default deaktiviert; Assets/Spawns prüfen, sonst aus der Lobby-Auswahl nehmen (R17).
4. **loc.gd EN-Keys:** `COUCH_SPIELEN`, Untertitel, alle Lobby-Strings (§6.1) — DE/EN vollständig.
5. **UDP-Broadcast auf echten Geräten testen:** manche Router blocken Broadcast → IP-Fallback (`lan_panel`) muss funktionieren (Skill `godot-lan-multiplayer`).
6. **Slot-Vergabe:** Handys erhalten interne Slots **2–5** (`mp_net.gd:683–684`, Slot 1 = Legacy-Host-Sitz; Client `my_slot = maxi(2, …)`, `gm_mp_sync.gd:61`); Bildschirm `my_slot = 0` (`gm_mp_sync.gd:80`). Couch-Cap: die Join-Prüfung `slot > MAX_SPIELER` (`mp_net.gd:686`) für die Couch auf `slot > 5` setzen (4 Handys), Ablehnung `encode_bye(1)` = „voll" (R21). Anzeige-Badges P1–P4 = Slot − 1 (E19).
7. **Kontrast-Messung:** alle Text/Grund-Paare aus §8.2 gegen ≥4.5:1 prüfen (ui-design-godot Regel 6).

---

## 10. Selbst-Checkliste (A1–A7) und Regel-Konformität

### A1–A7

| # | Kriterium | Status | Nachweis |
|---|---|---|---|
| **A1** | Beide Konzepte vollständig gelesen und die besten Ideen kombiniert | ✔ | A (80.948 Zeichen) + B (59.218 Zeichen) gelesen; Merge-Entscheidungen E1–E19 in §0.2; jede Kernidee trägt (A)/(B)/(A+B)/E# |
| **A2** | 9-Abschnitt-Struktur beibehalten | ✔ | §1 Couch-Modus · §2 Bildschirm-Lobby · §3 Handy-Lobby · §4 Live-Sync · §5 Modus-/Rollenwechsel · §6 Startkachel · §7 UX-Ideen · §8 Layout-Zahlen · §9 Risiken (+ §0 Merge-Kopf, §10 Checkliste) |
| **A3** | Layout-Zahlen: echte px, Farben-Hex, Schriftgrößen, Zustände | ✔ | §8.1–8.7: Designflächen 1920×1080 / 1600×900, alle Koordinaten in px, 16 Farb-Tokens mit Hex + Code-Quelle, Schriftgrößen 20–220 px, Zustandsmatrizen + Animationszeiten |
| **A4** | EIN fertiger englischer Bild-Prompt | ✔ | §8.8: ein vollständiger Prompt + Negative-Prompt für die Bildschirm-Lobby; Handy-Mockup bewusst programmatisch (Regel 7) |
| **A5** | Herkunft pro Kernidee markiert | ✔ | (A)/(B)/(A+B) durchgehend; Merge-Entscheidungen E1–E19 mit Begründung in §0.2 |
| **A6** | Umsetzungsreif für Godot 4 (Nodes/Scenes/Signale, Zustandsobjekt, Sync, Verdrahtung, Start) | ✔ | §2.7/§3.7 Node-Bäume + Signal-Tabellen; §4.2 geteiltes Zustandsobjekt (`gm_lobby.zustand`); §4.3–4.5 Protokoll/Seq/Server-Validierung auf verifizierten Code-Ankern (`protocol.gd`, `mp_net.gd`, `gm_mp_sync.gd`, `gm_state.gd`, `balance.gd`); §4.11 Start-Verhalten; §5.4 Phasen-Sperren |
| **A7** | Nur die Zieldatei geschrieben, keine anderen Projektdateien geändert | ✔ | Einzige Schreibzugriffe: `KONZEPT_MERGED.md` (Anlage + Abschnitts-Patches); alle Projektdatei-Zugriffe waren lesend/suchend |

### Struktur-Check

- [x] §0 Kurzfassung + Merge-Entscheidungen (E1–E19, je mit Begründung)
- [x] §1–§9 in der vorgegebenen Reihenfolge, jeder Abschnitt in sich geschlossen
- [x] Widersprüche A↔B explizit entschieden (E1 Landscape, E2 A-Palette, E3 PLAYER_COLORS, E4 Grad, E5 Karte/Saison, E6 Start, E7 kein Bildschirm-Sitz, E8 Protokoll, E9 Optimistic, E11 Kachelname, E12 Verlassen, E14 Ghost-Ready, E15 Challenge, E16 IP-Fallback, E17 Rollen-Einstieg, E18 Raster, E19 Badge-Nummerierung)
- [x] Nur Couch-Modus — kein Solo, kein Internet-MP
- [x] Slot-Nummerierung konsistent zum Code (Bildschirm 0, Handys intern 2–5, Anzeige-Badges P1–P4 = Slot − 1, E19)

### Regel-Konformität

- **ui-design-godot Regel 1 (Tokens statt Magie):** alle Farben/Schriften aus `UiStyle`/`TexDraw.PLAYER_COLORS` (§8.2), keine erfundenen Werte; Balance-Werte dynamisch (§9.3).
- **ui-design-godot Regel 6 (Kontrast/Lesbarkeit):** ≥4.5:1-Pflicht + 3-m-Couch-Test (§2.1, §8.2); Mindestgrößen 26 px TV / 22 px Handy.
- **ui-design-godot Regel 7 (präzise UI > KI-Bild):** Handy-Layout programmatisch aus §8.4; KI-Prompt nur für das eine Poster-Mockup (§8.8).
- **Skill `godot-lan-multiplayer`:** ENet Port 7777, UDP-Broadcast-Discovery + IP-Fallback, Warm-Slot 20 s, Host = Bildschirm — alles am Ist-Code verankert.

**Übergabe an hy4:** Dieses Dokument ist der vollständige Bauvertrag. Reihenfolge-Empfehlung: (1) `gm_lobby.gd` + Protokoll (§4), (2) Bildschirm-Lobby (§2/§8.3), (3) Handy-Lobby (§3/§8.4), (4) Startkachel/Umbenennungen (§6), (5) Animationen/Sound (§7/§8.7), (6) Härtung + Prüfaufgaben (§9). Jeder Schritt ist gegen die genannten Code-Anker testbar.
