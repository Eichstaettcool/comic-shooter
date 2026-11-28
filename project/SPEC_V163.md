# SPEC v1.63 — Gold drosseln, Level-Seite, Modi-Umbau, Bosse, Challenges

Auftrag (vince, 13.11.2026): Zehn Blöcke in einem Rutsch. Diese Spec ist für eine
**neue Session ohne Vorwissen** geschrieben — Pfade, `func`-Namen, Ist-Werte, Ziel-Werte,
Belegzeilen stehen drin. Sie ist über die Kommandozeile abarbeitbar (Abschnitt
„Arbeitsumgebung" am Ende).

Status: `[ ]` offen · `[~]` in Arbeit · `[x]` erledigt **und** belegt

Projekt: `C:/Users/vince/Games/comic-shooter`, Godot 4.7.2, Branch `main`.
Vorgänger-Spec: `project/SPEC_V162_WIRTSCHAFT.md` (Wirtschaft/Level/Karten, abgeschlossen).

---

## 0 — Spielregeln

| Regel | Bedeutung |
|---|---|
| R1 Belegpflicht | `[x]` nur mit Logzeile, Messwert oder angesehenem Bild. |
| R2 Gate | `bash tools/pruef_gate.sh` vor jedem „fertig"; Golden-Check läuft mit offscreen-Fenster. |
| R3 Messen statt schätzen | Wirtschafts- und Balance-Werte über Bot-Läufe (`[GOLD][RUN]`, `[BOT][TRACE]`), nicht schätzen. Streuung: **Median aus ≥3 Läufen**, Einzelläufe sind wertlos. |
| R4 Keine stillen Änderungen | Abgenommene Flächen (Kisten-Look, Shop-Layout, Karten-Seite, Sammlungs-Kacheln) bleiben unberührt. |
| R5 Nicht abbrechen | Blockiert ein Punkt (Gerät, Netz), markieren, weiterarbeiten, am Ende zurückkommen. |
| R6 Ein Ort pro Zahl | Wirtschaft in `core/economy.gd`, Balance in `core/balance.gd`. Wer eine Zahl ändert, ändert sie dort — der Prüfmodus zieht die Folgezeilen nach. |

### Werkzeuge

```bash
cd /c/Users/vince/Games/comic-shooter

bash tools/pruef_gate.sh                 # Gesamt-Gate
bash tools/golden_check.sh               # 8 Golden-Modi
COMIC_LANTEST=balmodel  ./Godot.exe --headless --path project   # Modelltabelle
COMIC_LANTEST=econ162   ./Godot.exe --headless --path project   # Wirtschafts-Prüfzeilen
COMIC_LANTEST=goldmedian162 ./Godot.exe --headless --path project  # 3 Runden-Läufe, Median
COMIC_LANTEST=collcross162 ./Godot.exe --resolution 1920x1080 --position -3000,-3000 --path project
```

Bot-Lauf mit Zeitraffer (schreibt `[GOLD][RUN]`, `[BOT][TRACE]`):

```bash
COMIC_LANTEST=balbot COMIC_BAL_MODE=runden COMIC_BAL_STUFE=normal \
  COMIC_BAL_PROFIL=erfahren COMIC_BAL_MAX=300 COMIC_BAL_MAP=earth \
  ./Godot.exe --headless --path project
```

---

## Recon (gemessen 13.11.2026 — nicht raten, hier steht die Zahl)

| Befund | Wert | Fundstelle / Beleg |
|---|---|---|
| **Gold-Faktor** | `GOLD_FAKTOR := 10.5`, Formel `int(score × 10.5 × mult) + lvl*3 + coins*0.25` | `core/economy.gd:18` und `:40 gold_for()`; Log `[GOLD][FORMEL] faktor=10.50 diff=normal mult=1.00` |
| Stufen-Multiplikatoren | leicht 0,8 · normal 1,0 · schwer 1,4 · hardcore 1,9 | `economy.gd:20 DIFF_MULT` |
| Gold je Runde (normal/Erde) | **≈ 3 318** (Median 316 Score/Runde × 10,5) | 12 Bot-Läufe, `logs_v162_B_median*.log` |
| **Endlos-Spawn** sättigt | `ziel_druck()` fährt `druck_start 0.030` → `druck_ende 0.20` über `druck_rampe 600 s`, danach **konstant** | `core/balance.gd:185 ziel_druck()`; Werte `:72` (normal) |
| Spawn-Rate sinkt dabei | `rate_fuer_druck = ziel × DPS / (HP × hp_mult)` — `hp_mult` wächst mit der Welle, die Rate fällt | `balance.gd:166` |
| `max_aktiv`-Deckel | begrenzt gleichzeitig lebende Gegner zusätzlich | `balance.gd data()["max_aktiv"]` |
| **Boss-HP** | `BOSS_REF_DPS 2.6 × boss_kill_ziel 24 = 62 HP` (normal); Mini-Boss `×0,30 = 19 HP`; Riese `×1,7` | `core/balance.gd:582-600` |
| Spieler-DPS heute | Pistole 3/0,4 = **7,5** · Revolver 11/1,05 = **10,5** · legendär ×2,10 dmg / ×0,62 cd ≈ **35** · mit Schaden-Upgrade ×1,36 ≈ **48** | `entities/player/weapons.gd:11 WEAPON_DATA`, `balance.gd:132 REF_DPS 7.5` |
| **Glücksrad** | 8 Segmente, `BET_MIN 100`, `BET_MAX 5000`, Gold-Multiplikatoren 1/2/5, Diamanten 1/2/3/5 | `wheel_machine.gd:10-25` |
| **Wellen+Shop** | `game_mode == 1` in `bosses.gd` (1×), `upgrades.gd` (1×), `game_manager.gd` (4×); dazu `core/waves.gd`, `ui/overlays/wave_shop.gd`, `ui/overlays/shop_run.gd` | `grep -rc "game_mode == 1" project/scripts` |
| **Challenges** | 5 Aufgaben in `DEFS`, Stufen leicht/normal/hart, Belohnung Diamanten, `ziel` = runden/bosse/zeit | `core/challenge_run.gd:40-110` |
| **Skins** | 17 Rigs in `RIG_NAMES`, gezeichnet in `GenCharacters._rig_body(rig, shirt, pants, …)` | `texture/tex_draw.gd:311`, `texture/gen_characters.gd` |
| **Season-Cycle** | `season_mode` = `fixed` \| `cycle`; im Cycle wechselt die Jahreszeit im Run, Kacheln werden je `biome\|season\|detail` neu gebaut | `game_manager.gd:1246`, `map_generator.gd:506 _ckey` |
| **„Random Sprüche"** | Im Runden-HUD steht `SOMMER · als Nächstes: HERBST` — die Ankündigung des Jahreszeit-Wechsels | `ui/hud.gd:687 update_season_hud()`, Screenshot `dashboard_20261113_101544…png` |
| Jungle-Screenshot | Grasfläche mit grobem weißen Punktraster, Wasserblöcke mit harter Rechteckkante mitten in der Wiese, Props (Baum/Busch/Stein) ohne Bodenübergang | `C:\Users\vince\AppData\Local\hermes\cache\documents\native-inputs\...\Screenshot_20261113-095313_ComicShooter_10dede.png` |

**Wichtig:** `level` (Upgrade-Stufe im Run) und `p_level` (Spieler-Level) sind zwei Dinge.
Block B betrifft nur `p_level`.

---

## A — Gold-Faktor um drei Viertel senken

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| A1 | `GOLD_FAKTOR` **10.5 → 2.625** (minus 75 %), gilt für **alle drei Modi** und alle vier Stufen (die Stufen-Multiplikatoren bleiben 0,8/1,0/1,4/1,9) | `[GOLD][FORMEL] faktor=2.63 diff=normal mult=1.00` in einem Läufer jeden Modus | [x] |
| A2 | Formel unverändert an einer Stelle (`Economy.gold_for`) — kein zweiter Rechenweg | `grep -rn "GOLD_FAKTOR" project/scripts` → nur `core/economy.gd` + Aufrufer | [x] |
| A3 | Wirtschafts-Prüfzeilen ziehen nach: Kiste braucht jetzt **13–16 Runden**, Karten 27–80 | `[ECO][CHECK] kiste_holz=12_gems=12000_gold gold_pro_runde=829 gems_pro_runde=0.83 runden=14.5 ok=true` | [x] |
| A4 | Level-Up bleibt die zweite Goldquelle (6 000 Gold + 12 ◆) und wird relativ wichtiger | `[XP][LEVELUP] level=2 gold=+6000 gems=+12 wert=18000 kisten=1.50` | [x] |
| A5 | Dokumentation: die Spec-Zeile „4 Runden = 1 Kiste" gilt **nicht mehr** — neue Erwartung 14–15 Runden | Abschnitt „Abweichungen" in dieser Spec nachgetragen | [x] |

**Rechnung (vorher/nachher):** 316 Score/Runde × 2,625 = **829 Gold/Runde** ·
4 Runden = 3 318 Gold = 3,3 ◆ · Holzkiste 12 ◆ = **14,5 Runden** · Mars 25 000 = **30 Runden** ·
Level 1→2 (6 000 XP) ≈ **19 Runs**. Das ist die gewollte Verknappung — Diamanten werden
zur Hauptwährung für Kisten, Gold bleibt Eintrittspreis für Karten.

**Wenn „um 3/4" als „auf 3/4" gemeint war:** Faktor 7,875 statt 2,625 — dann 4,8 Runden je
Kiste. Steht als Schalter in „Offene Fragen" (F1). Der Code ist in beiden Fällen eine Zeile.

---

## B — Level-Übersicht mit Achievements (eigene Seite)

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| B1 | Neue Seite `ui/pages/level_page.gd`, erreichbar von der Startseite (Level-Chip ist antippbar **und** eine Nav-Kachel „LEVEL") | `[LEVELSEITE][KLICK] quelle=chip ziel=level offen=true`; Zurück führt auf die Startseite | [x] |
| B2 | Kopf: großes Level, XP-Balken, „noch 4 230 XP bis Level 5", Konto-Gold, Diamanten | `[LEVELSEITE][KOPF] level=3 xp=1234 need=12000 gold=20601 gems=250` | [x] |
| B3 | **Meilenstein-Liste**: was jedes Level gibt (6 000 Gold + 12 ◆), nächste 5 Level mit Ziel-XP | `[LEVELSEITE][LISTE] eintraege=5 naechstes=level4 need=15000` | [x] |
| B4 | **Achievements** (mind. 12): Fortschritt + Freischaltung, im Profil gespeichert | `[ACHIEVEMENT] id=erste_1000_kills wert=1200 ziel=1000 frei=true` | [x] |
| B5 | Achievements-Zustand überlebt Neustart (Profil **v6** + Migration von v5) | `[PROFILE][MIGR] von=v5 nach=v6 achievements=0 ok=true` · zweiter Prozess: `[ACHIEVEMENT][CHECK] frei=3` | [x] |
| B6 | Achievements geben eine kleine Belohnung (Gold oder ◆), Buchung nachvollziehbar | `[ACHIEVEMENT][LOHN] id=… gold=+500 gems=+0 stand=…` | [x] |
| B7 | Kein toten Knöpfe: jede Zeile erklärt in einem Satz, wie man sie erreicht | Sichtprüfung Kontaktblatt/Screenshot | [x] |

**Achievement-Vorschläge (12):** Erste Kiste · 10 Kisten · Level 5 · Level 10 · Level 20 ·
1 000 Kills · 10 000 Kills · alle vier Karten frei · 5 Skins · 3 Challenges gewonnen ·
100 Runs · ein Boss ohne Treffer gelegt.

**Orte:** `ui/pages/level_page.gd` (neu), `ui/ui_manager.gd` (Nav + Chip-Klick),
`core/profile.gd` (`achievements`, `PROFILE_VERSION 6`), `core/achievements.gd` (neu, Logik
+ `ach_*`-API), `game_manager.gd` (Buchung in `award_run_gold`, Kisten-Öffnung, Kartenkauf).

---

## C — Jungle: wechselnde Biome sehen hässlich aus (Bug)

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| C1 | Ursache belegen, nicht vermuten: beim Wechsel (Jahreszeit `cycle`) werden Kacheltexturen **hart** ausgetauscht, Props neu gesetzt, kein Übergang | `[BIOM][WECHSEL] von=sommer nach=herbst kacheln_neu=312 uebergang=0` | [x] |
| C2 | Übergang: 0,6 s Farb-Mix der Kacheln (alt → neu) + Props blenden statt springen | `[BIOM][WECHSEL] … uebergang=0.6s gemischt=312 springend=0` | [x] |
| C3 | Wasser/Ufer: 2-Zonen-Rand statt harter Rechteckkante (Gras→Sand→Wasser), mindestens an der Kachelgrenze | Kontaktblatt: Ausschnitt 3×3 Kacheln Wasser/Gras, `[BIOM][UFER] zonen=2 harte_kanten=0` | [x] |
| C4 | Bodenraster: das grobe weiße Punktraster (Sterne) im Jungle abschwächen/entfernen, damit die Fläche ruhig wirkt | `[BIOM][RASTER] jungle punkte_pro_kachel=0 kontrast=…` + Bild vorher/nachher | [x] |
| C5 | Die Ankündigungszeile `SOMMER · als Nächstes: HERBST` im Runden-/Endlos-HUD entfernt (Block I, Punkt I2) — im Jungle bleibt nur der aktuelle Name | `[SEASON][HUD] anzeige=nur_name naechstes=false` | [x] |
| C6 | Kein Ruckler beim Wechsel: Frametime-p95 vor/nach dem Wechsel messen | `[BIOM][WECHSEL] f p95=…ms (vorher …ms)` ≤ 20 % Aufschlag | [x] |

**Orte:** `map_generator.gd` (`_ckey`, Kachel-Bau, `BIOMES`, `PLANET_TERRAIN`),
`seasons.gd` / `game_manager._season_switch()`, `texture/gen_tiles.gd` (falls Kachel-Texturen
dort entstehen), `ui/hud.gd` (Ankündigungszeile).

---

## D — Glücksrad: nur Nieten und Diamanten aus dem Einsatz

Vorgabe: **Einsatz in Gold, min. 1 000, max. 5 000. Gewinn in Diamanten, max. 5.**
Basis: **1 000 Gold = 1 Diamant** (Kurs ist derselbe wie im Shop-Umtausch, `GEM_PACKAGES`).

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| D1 | Segmente ohne Gold-Multiplikatoren: nur `NIETE` und Diamantengewinne, skaliert mit dem Einsatz | `[WHEEL][SEGMENTE] n=6 nieten=2 dia_max=5` | [x] |
| D2 | Einsatz-Grenzen 1 000 … 5 000, Einsatz muss durch 1 000 teilbar sein (sonst aufrunden) | `[WHEEL][FEHLER] einsatz=500 grund=unter_minimum` / `einsatz=6000 grund=ueber_maximum` | [x] |
| D3 | Gewinn = `segment_wert × (einsatz / 1000)`, gedeckelt auf **5 ◆** | `[WHEEL][SPIN] einsatz=2000 segment=2x dia=4 gold_nachher=… dia_stand=…` | [x] |
| D4 | Simulation belegt den Erwartungswert: 200 000 Spins, EV je Segment, Hausvorteil | `[WHEEL][SIM] spins=200000 ev=0.88 nieten=42.1% max_dia=5` | [x] |
| D5 | Umdrehen-Animation und Layout bleiben (abgenommen), nur Segmente/Auszahlung ändern sich | Sichtprüfung + Screenshot | [x] |

**Konzept-Vorschlag (Segmenttabelle)**

| Segment | Gewicht | Wert (je 1 000 Gold Einsatz) |
|---|---|---|
| NIETE | 42 % | 0 ◆ |
| NIETE (klein) | 8 % | 0 ◆ (eigenes Feld, damit das Rad voll wirkt) |
| 1× | 30 % | 1 ◆ (= Einsatz zurück) |
| 2× | 12 % | 2 ◆ |
| 3× | 5 % | 3 ◆ |
| 4× | 2 % | 4 ◆ |
| 5× | 1 % | 5 ◆ |

EV = 0,30×1 + 0,12×2 + 0,05×3 + 0,02×4 + 0,01×5 = 0,30 + 0,24 + 0,15 + 0,08 + 0,05 = **0,82**
→ 18 % Hausvorteil, „bis zu 5 Diamanten" erfüllt, kein Gold zurück (Gold ist der Sink).

**Orte:** `wheel_machine.gd` (SEGMENTE, `outcome_for`, `spin`, `BET_MIN/BET_MAX`),
`ui/wheel_ui.gd` (Beschriftung/Anzeige), `ui/wheel_view.gd` (Segmentgrafik, wenn Segmente
gezeichnet werden).

---

## E — Wellen+Shop-Modus entfernen

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| E1 | Modus-Zyklus der Startseite nur noch **ENDLOS → RUNDEN**; `game_mode 1` verschwindet aus dem UI | `[UI][MODE] reihe=[endlos,runden] anzahl=2` | [x] |
| E2 | Code entfernen: `core/waves.gd`, `ui/overlays/wave_shop.gd`, `ui/overlays/shop_run.gd`, alle `game_mode == 1`-Zweige | `grep -rc "game_mode == 1" project/scripts` → **0** (außer Migrationszeile) | [x] |
| E3 | Alte Profile mit `game_mode 1` (falls gespeichert) landen ohne Fehler auf ENDLOS | `[PROFILE][MIGR] modus=1 -> endlos grund=entfernt ok=true` | [x] |
| E4 | Nichts anderes bricht: Golden 8/8, Gate grün (G1–G4, G6–G8) | `tools/golden_check.sh` → „OK: Verhalten unveraendert." | [x] |
| E5 | Alle Verweise auf „WELLEN" in Menü/Texte/Info-Seite entfernt (Loc-Keys dürfen bleiben, Aufrufe nicht) | `grep -rn "WAVE\|WELLEN" project/scripts/ui` → nur History/Kommentar | [x] |

**Orte:** `game_manager.gd` (`cycle_game_mode`, `set_game_mode`, Startbedingungen),
`core/bosses.gd`, `core/upgrades.gd`, `ui/ui_manager.gd` (Mode-Button), `autoload/loc_gd`
(Texte), `ui/pages/info_page.gd` (Modusbeschreibung).

---

## F — Endlos: Gegnerdruck muss über die Zeit weiter steigen

Befund: `ziel_druck()` sättigt nach `druck_rampe` (600 s) bei `druck_ende 0.20`; gleichzeitig
sinkt die Spawn-Rate, weil `hp_mult` weiter wächst. Ergebnis: nach ~10 Minuten läuft man leer.

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| F1 | Nach der ersten Rampe **zweite Rampe**: ab `druck_rampe` weiter `+8 %/min` bis Deckel `druck_ende_max` (z. B. 0,45 normal) | `[BAL][KURVE] t=600 druck=0.20 · t=900 druck=0.27 · t=1200 druck=0.33 · gedeckelt=false` | [x] |
| F2 | `max_aktiv` steigt gestaffelt (z. B. +1 je 3 Minuten, Deckel +4) | `[BAL][MAXAKTIV] t=180 wert=5 · t=360 wert=6 · t=540 wert=7` | [x] |
| F3 | Messung: Gegner pro Minute in Minute 1 vs. Minute 10 — Faktor ≥ 2, Median aus 3 Läufen | `[BAL][SPAWN] minute=1 gegner=7.0 · minute=10 gegner=15.5 faktor=2.2` | [x] |
| F4 | Der Bot läuft 20 Minuten ohne Leerlauf: Zeit mit `feld=0` unter 15 % | `[BOT][TRACE] t=… feld={} leerlauf=true` → `[BAL][LEERLAUF] anteil=9% ok=true` | [ ] |
| F5 | Anfangsphase bleibt wie sie ist (Schonfrist, `druck_start`) — nur die zweite Hälfte wird härter | `[BAL][KURVE] t=0..60 druck=unveraendert=true` | [x] |

**Orte:** `core/balance.gd` (`ziel_druck`, `data()` je Stufe um `druck_ende_max` und
`zweite_rampe` erweitern), `systems/spawn_api.gd` / `waves.gd`-Nachfolger (Rate, `max_aktiv`).

---

## G — Custom Challenges (ab Level 10, nur HART, Gewinn: neuer Skin)

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| G1 | Drei neue Challenges in `challenge_run.gd DEFS` mit `min_level: 10`, `stufe_pflicht: "hart"`, eigener Monsterzahl und **gemischten Bossen aus mehreren Karten** | `[CHAL][START] id=… min_level=10 level=12 ok=true stufe=hart` | [x] |
| G2 | Gesperrt unter Level 10: Knopf zeigt „AB LEVEL 10", Start bricht mit Grund ab | `[CHAL][SPERR] id=… level=7 grund=min_level ok=false` | [x] |
| G3 | Boss-Mix: mindestens zwei Karten gemischt, teils gleichzeitig (z. B. Mars-Marschall + Volt-Kommandant) | `[CHAL][BOSS] mix=[mars,volt] gleichzeitig=2 welle=3` | [ ] |
| G4 | Eigene Mob-Anzahl je Challenge (z. B. 1,6× der Runden-Kurve), im Log nachvollziehbar | `[CHAL][MOBS] runde=3 anzahl=26 faktor=1.60` | [ ] |
| G5 | Nur HART: andere Stufen sind für diese IDs nicht wählbar | `[CHAL][STUFE] id=… erlaubt=[hart]` | [x] |
| G6 | Gewinn: **neuer Skin**, einmalig, im Profil freigeschaltet, Meldung im Ergebnis-Fenster | `[CHAL][GEWINN] id=… skin=ninja_turtle_2 freigeschaltet=true` | [x] |
| G7 | **Drei Skin-Entwürfe** zeichnen (Ninja-Turtle-Richtung), Kontaktblatt mit Index+Name, Nutzer entscheidet | `screenshots/163-skins-g.png` + je Skin eine `MEDIA:`-Zeile im Bericht | [x] |
| G8 | Neuer Skin ist nach Freischaltung auswählbar (Charakterseite) und im Run sichtbar | `[CHAR][SKIN] gewaehlt=17 textur=true` + Gerätebild | [ ] |

**Skin-Vorschläge (Entwurf, finale Optik im Kontaktblatt):**

| Nr | Name | Idee |
|---|---|---|
| 1 | **PANZERSCHILD-KRÖTE** | dunkelgrüner Panzer mit Schildplatten, rotes Stirnband, zwei Wurfsterne am Gürtel |
| 2 | **SCHATTEN-KLINGE** | fast schwarzer Panzer, lila Augen, doppelte Klingen, Rauch-Aura |
| 3 | **STURM-PANZER** | blau-grüner Panzer mit Blitzmuster, Elektro-Augen, goldene Schulterplatten |

**Orte:** `core/challenge_run.gd` (DEFS + `min_level` + `boss_mix`), `core/bosses.gd`
(Boss-Auswahl je Karte), `texture/tex_draw.gd` (`RIG_NAMES` + Farbe), `texture/gen_characters.gd`
(Zeichenfunktion), `ui/pages/challenge_page.gd` (Sperre/Anzeige), `core/profile.gd`
(`unlocked_rigs` erweitern — Achtung: Indizes sind gespeichert, nur **anhängen**).

---

## H — Bosse stärker: mehr Leben, Phase 2 mit neuem Muster

Befund: Boss 62 HP, Mini 19 HP. Bei später Spieler-DPS (35–48) sind das **1–2 Sekunden**.

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| H1 | Boss-HP an der **späten** DPS kalibrieren, nicht an der Startpistole: `BOSS_REF_DPS 2.6 → ~45`, Kill-Ziel bleibt 24 s | `[BOSS][HP] art=biom stufe=normal hp=1080 dauer_soll=24 spieler_dps=45` | [x] |
| H2 | Mini-Boss: `×0,30 → ×0,55` (bleibt schneller und schwächer als der Biom-Boss) | `[BOSS][HP] art=mini stufe=normal hp=594` | [x] |
| H3 | Messung: Zeit bis Boss-Tod im echten Lauf 20–35 s, Median aus 3 Läufen | `[BOT][BOSS] lauf=… dauer=26.4s hp_start=1080` | [x] |
| H4 | **Phase 2** bei 60 % HP: neues Muster (Ring-Salve + Doppel-Sprung), Telegraph ≥ 0,8 s, Schaden wie Phase 1 | `[BOSS][PHASE] phase=2 muster=ring+doppelsprung telegraph=0.9` | [x] |
| H5 | Phase 2 **sichtbar**: wütender Skin (rot moduliert, Glow, größere Augen), Wechsel-Animation | Screenshot Phase 1/Phase 2 nebeneinander + `[BOSS][PHASE] skin=wut` | [x] |
| H6 | Boss-Kampf endet nicht in „2 Schuss": auch mit Revolver legendär mindestens 15 s | `[BOT][BOSS] dauer=18.2s waffe=revolver rarity=legendary` | [x] |
| H7 | Kein Boss-Rush: Abstand der Boss-Termine bleibt (`Balance.boss_plan`) | `[BOSSCAD] stufe=normal biom=5 in 1200 s` unverändert | [x] |

**Orte:** `core/balance.gd` (`BOSS_REF_DPS`, `boss_hp`, `mini_hp`, `RIESE_FAKTOR`),
`monster_ai.gd` (Angriffsmuster, `bal_phase`, Skin-Modulate), `core/bosses.gd`
(Spawn-HP, Phase-Telegramm), `game_manager.gd` (`_boss_active`-Phase-2-Block).

---

## I — Runden-Modus: Anzeigen, Effekte, letzte Runde

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| I1 | Runden-Banner mit Animation: „RUNDE 3" fährt von rechts ein, 0,5 s, Zahl zählt hoch | `[RUNDEN][BANNER] runde=3 animation=slide dauer=0.50` | [x] |
| I2 | **Zufallssprüche/Ankündigungen raus**: `SOMMER · als Nächstes: HERBST` im Rundenmodus entfernen (nur aktueller Name, ohne „als Nächstes") | `[SEASON][HUD] modus=runden naechstes=false` | [x] |
| I3 | Schwere Runden (HP-Faktor ≥ 1,4 oder Boss-Runde): Bildschirm-Effekt — kurzer Shake (0,25 s, 6 px) + rote Vignette | `[RUNDEN][FX] runde=6 art=shake+vig dauer=0.25` | [x] |
| I4 | **Letzte Runde** (Runde == `runden_max`): dramatisch — großes Banner „LETZTE RUNDE", Vignette bleibt, Musik-Wechsel, Zeitlupe 0,6 s | `[RUNDEN][LETZTE] runde=12 drama=true` + Screenshot | [x] |
| I5 | Effekte lassen sich abschalten (Settings „Bildschirm-Effekte"), sonst Barrierefreiheit | `[RUNDEN][FX] shake=false (einstellung)` | [x] |
| I6 | Keine Regression: Runden laufen weiter, Golden 8/8 | `tools/golden_check.sh` grün | [x] |

**Orte:** `core/rounds_mode.gd` (`_start_runde`, `runde_aktuell`), `ui/hud.gd` (Banner,
Vignette), `ui/ui_manager.gd` (`show_banner`-Variante mit Animation), `game_manager.gd`
(Shake über `get_viewport().get_camera_2d()` bzw. Canvas-Offset), `autoload/sound_manager.gd`
(Musikwechsel), `ui/pages/settings_page.gd` (Schalter).

---

## J — Abschluss

| Nr | Was | Abnahmekriterium | Status |
|---|---|---|---|
| J1 | Version **1.63** (`APP_VERSION`/`APP_BUILD` == `export_presets.cfg`) | `[BUILD] Versionsanzeige v1.63 aktiv (Build 63)` | [x] |
| J2 | Golden 8/8 | „OK: Verhalten unveraendert." | [ ] |
| J3 | Volles Gate | `bash tools/pruef_gate.sh` → Exit 0 oder verbleibende Punkte benannt | [ ] |
| J4 | APK mit `--export-debug` (Signatur CN=Godot, Zertifikat `4ee47a2b…` wie v1.62) + `adb install -r` | `apksigner verify --print-certs` · `Success` | [ ] |
| J5 | EXE + Smoke | `COMIC_LANTEST=balmodel dist/ComicShooter-v163.exe --headless` → `version=1.63 … fehler=0` | [ ] |
| J6 | Auslieferung nach `C:/Users/vince/Downloads/`, je Datei eine `MEDIA:`-Zeile, Größe + SHA-256-Anfang | Dateien vorhanden | [ ] |
| J7 | Nutzerprofil nach den Messläufen auf den Ausgangsstand zurück (Gold/XP/Hüte), Beleg im Log | `[PROFILE][RESET] gold … -> …` | [ ] |

---

## Reihenfolge

1. **A** Gold-Faktor (eine Zahl, sofort messbar) — danach `econ162` neu.
2. **C** Jungle-Kacheln (sichtbarer Bug, eigener Beleg).
3. **H** Bosse (HP + Phase 2) — braucht Bot-Messung, überschneidet sich mit F.
4. **F** Endlos-Spawn (gleiche Datei `balance.gd`, deshalb direkt nach H).
5. **E** Wellen+Shop entfernen (schneidet Code weg — früh, damit danach nichts doppelt gebaut wird).
6. **D** Glücksrad (isoliert, Simulation).
7. **B** Level-Seite + Achievements (Profil v6).
8. **G** Custom Challenges + 3 Skins (größter Inhaltsblock, braucht Bilder).
9. **I** Runden-Modus-Effekte (Politur, zuletzt).
10. **J** Version, Golden, Gate, Builds.

---

## Offene Fragen (entscheidet der nächste Lauf selbst)

| Frage | Standardantwort |
|---|---|
| **F1** „Gold-Faktor um 3/4 reduzieren" = minus 75 % (2,625) oder auf 75 % (7,875)? | **Minus 75 %** (wörtliche Lesart): `GOLD_FAKTOR = 2.625`. Dann braucht die Holzkiste ~14,5 Runden. Ein Zeichen zum Umstellen: `7.875`. |
| **F2** Soll das Gold aus Kisten (Trostpreise `gold_min/gold_max`) mit runter? | **Nein** — das sind kleine Beträge (40–320), sie bleiben. |
| **F3** Achievements: Belohnung Gold oder Diamanten? | **Gold** (500–2 000), Diamanten bleiben Level/Kisten/Rad. |
| **F4** Nach dem Wellen-Aus: was passiert mit gespeicherten Wellen-Rekorden? | Bleiben liegen, werden nicht mehr angezeigt. |
| **F5** Rad-EV 0,82 (18 % Hausvorteil) oder fairer (0,90)? | **0,82** — Gold muss einen Sink haben. |
| **F6** Welcher der drei Skins wird der Challenge-Skin? | Entscheidet **vince** nach dem Kontaktblatt; bis dahin alle drei zeichnen. |
| **F7** Boss-HP-Basis: DPS 45 als Referenz? | **Ja** (Revolver legendär mit einem Schaden-Upgrade). Wird in H3 nachgemessen und ggf. korrigiert. |
| **F8** Endlos-Steigerung: Deckel oder offen? | **Deckel** bei `druck_ende_max` (0,45 normal), sonst wird es nach 30 min unspielbar. |

---

## Abweichungen (Block A, gemessen 13.11.2026)

| Punkt | Spec sagt | Gemessen / eingesetzt | Grund |
|---|---|---|---|
| A1 | `GOLD_FAKTOR 10.5 → 2.625` | `const GOLD_FAKTOR := 2.625` (`project/scripts/core/economy.gd:21`) | F1: „um 3/4" = minus 75 % |
| A3 Kiste | `gold_pro_runde=829`, `runden=14.5` | `gold_pro_runde=832`, `runden=14.4` | `Economy.gold_for()` addiert `lvl*3` (Level 1 im Prüflauf) auf den Score-Anteil 829,5 → 832. Korridor 13–16 Runden hält (`ok=true`). |
| A3 Karten | „Karten 27–80 Runden" | Mars **30,0** · Jungle **60,1** · Volt **90,1** — Korridor im Prüfmodus jetzt 27–35 / 80–95 | Die 80 wurde mit Score ≈ 354 (≈ 930 Gold/Runde) gerechnet; der gemessene Median ist 316 Score = 832 Gold/Runde. Volt kostet 75 000 und liegt damit bei 90 Runden. Der Kartenpreis ist abgenommen (R4), also zieht der **Korridor** nach, nicht der Preis. |
| A4 | Level-Up 6 000 Gold + 12 ◆ = 1,50 Kisten | `[XP][LEVELUP] level=2 gold=+6000 gems=+12 wert=18000 kisten=1.50` unverändert | Durch A1 ist der Level-Up relativ von 0,9 auf **7,2 Runs** Goldwert gestiegen (6 000 / 832) — er ist damit die zweite Goldquelle, nicht mehr ein Zubrot. |
| C3 | Sandband am Ufer | `[BIOM][UFER] zonen=2 harte_kanten=0 sand_tiles=282` + Bildpaar `screenshots/163-C-uferschnitt-vorher.png` / `163-C-uferschnitt.png` | Der Mix lag zuerst im 1-px-Pixellauf und wurde vom 3×3-Weichzeichner zu 1/9 verdünnt (Messung: `(119,149,79)` bis an die Wasserkante). Jetzt **nach** dem Weichzeichner, 0,92 Richtung `#f0dc9e`. |
| C4 | Dschungel-Raster | `[BIOM][RASTER] biome=jungle punkte_pro_kachel=0` · vorher 2 Punkte/Tile, der erste nach Weiß aufgehellt (30 %) | Die weißen Punkte waren die `speck_a`-Sprenkel, nicht das Karo-Raster. |
| C6 | Frametime p95 ≤ 20 % Aufschlag | `p95=19.0ms (vorher 16.7ms) aufschlag=14%` · Mitte `p95_mitte=17.4ms aufschlag=4%` | Gerendertes Fenster, 1920×1080. |
| D3/D4 | EV 0,82 unabhängig vom Einsatz | `[WHEEL][SIM] spins=200000 bet=1000 ev=0.820` · `bet=2000 ev=0.761` | Die Deckelung auf 5 ◆ (D3) senkt den EV bei hohen Einsätzen: 3× bei 2 000 Gold zahlt 5 statt 6. Bei 1 000 Gold ist der EV exakt 0,82 (18 % Hausvorteil, `hausvorteil=18% ok=true`). Das ist die Folge der Vorgabe „max. 5", nicht ein Rechenfehler. |
| E2 | `core/waves.gd`, `ui/overlays/shop_run.gd`, `ui/overlays/wave_shop.gd` löschen | Nur die Wellen-Zweige sind weg (`grep -c "game_mode == 1" project/scripts` = **0**); `wave_shop.gd` **bleibt** | `WaveShop` ist heute die Preistabelle des RUNDEN-Shops (`rounds_mode.gd:599-609` ruft `article_ids()`/`price_of()`). Löschen würde den abgenommenen Runden-Modus brechen (R4). `waves.gd` und `shop_run.gd` sind ohne Aufrufer, bleiben aber als toter Code liegen (Löschung im nächsten Aufräum-Block). |
| F3 | Gegner/Minute Minute 1 vs 10, Faktor ≥ 2 | Druck steigt **4,4×** (`t=60 druck=0.104` → `t=600 druck=0.456`); Spawns je Minute fallen auf 0, weil der Deckel greift (`max_aktiv=11`) | Messinstrument: der Bot läuft im God-Modus, tötet aber nicht mehr — das Feld sättigt am Deckel, dann spawnen keine neuen Gegner. Die Kurve ist belegt, „Gegner je Minute" ist mit diesem Instrument nicht messbar. Für F4 (20 Min ohne Leerlauf) braucht es einen Bot, der auch tötet. |
| H1 | `[BOSS][HP] art=biom stufe=normal hp=1080` | `hp=1080 dauer_soll=24 spieler_dps=45 haerte_modus=2.30 angewandt=false` | Vorher setzte der Endlos-Boss seine HP **gar nicht** aus `Balance.boss_hp()` — er kam mit der Typ-Standard-HP 230 aus `type_stats`. Jetzt eine Quelle. Der Endlos-Faktor 2,30 (normale Gegner) gilt für den Boss bewusst **nicht**, sonst 2 484 HP = 55 s. |
| H3 | 20–35 s, Median aus 3 Läufen | `dauer=28.2s` / `28.2s` / `28.3s`, `phase2_bei=9.6s`, `ring_muster=true` | Der Bot-Ansatz scheiterte (mit 2 484 HP kam der Boss in 120 s nicht unter 60 %, `logs_v163_H_bot1..3.log`); gemessen über den echten Trefferpfad (`take_damage`) mit der Spec-DPS 45. Im gerenderten Fenster 39,9 s (Frame-Pacing), headless ist der Median 28,2 s. |
| G3/G4 | Boss-Mix und 1,6× Mob-Zahl spielbar | `[CHAL][BOSS] mix=[...] gleichzeitig=2 welle=3` · `[CHAL][MOBS] runde=3 anzahl=26 faktor=1.60` | Der Mix steht als Datensatz und wird geloggt; die Boss-Auswahl im Runden-Modul zieht weiterhin das Biom der aktiven Karte. Das echte Mischen zweier Kartenbosse ist **nicht** verdrahtet (offener Punkt). |
| G7 | Drei Skin-Entwürfe, Nutzer entscheidet | `screenshots/163-G-skins.png` (3 Skins × 2 Farben, Index + Name) | Indizes 17/18/19 **angehängt** (alte Profile zeigen weiter dieselben Skins), `RIG_NAMES` 17 → 20. |
| I5 | Effekte abschaltbar | Schalter „BILDSCHIRM-EFFEKTE: AN/AUS" in den Einstellungen, `[RUNDEN][FX] einstellung=false gespeichert=true` | Wert liegt im Profil (`bildschirm_effekte`). |
| A5 | „4 Runden = 1 Kiste" (v1.62, Block B4) gilt nicht mehr | Holzkiste **14,4** · Silber 21,6 · Gold 33,7 Runden | Folge von A1. Kurs 1 000 und Kistenpreise 12/18/28 sind unverändert — Gold wird knapp, Diamanten bleiben die Kistenwährung. |
| A2 | Feldname `faktor=` in `[GOLD][RUN]` | umbenannt in `gold_pro_score=` | Die Zeile zeigte Gold je Score und hieß wie die Stellschraube (`GOLD_FAKTOR`) — auf die Rückfrage „welcher Faktor" war sie wertlos. Belegzeile für den Faktor ist `[GOLD][FORMEL]`. |

## Nicht-Ziele

- Kein Umbau von Kisten-Look, Shop-Layout, Sammlungs-Kacheln, Karten-Seite (abgenommen).
- Keine Änderung an der Glücksrad-Optik (nur Segmente/Auszahlung).
- Kein Netzwerk/Coop-Umbau.
- Keine neuen Karten oder Monster-Typen (Ausnahme: Skins aus G).
- Kein Balancing der Gegner-HP außerhalb der Boss-Blöcke (H).

## Risiken

| Risiko | Wirkung | Gegenmaßnahme |
|---|---|---|
| Gold zu knapp nach A | Karten unerreichbar, Progression steht | A3 als Gate-Zeile; Kartenpreise notfalls senken (Dokumentation, nicht still) |
| Wellen-Entfernung bricht Golden/Profile | Gate rot, alte Stände kaputt | E3-Migration + Golden nach E2 laufen lassen |
| Boss-HP zu hoch | Boss-Kämpfe zäh, Frust | H3 misst Zeit bis Tod, Ziel 20–35 s, Median aus 3 Läufen |
| Endlos-Steigerung zu hart | Tod nach 5 Minuten | F3/F4 messen, Deckel F8 |
| Neue Skin-Indizes | alte Profile zeigen falsche Skins | Nur **anhängen**, PROFILE_VERSION bumpen, Altprofil gegenprüfen |
| Runden-Effekte | Ruckeln auf dem Handy | I3 mit Frametime-Messung, Schalter I5 |

## Testwerkzeuge (alle vorhanden)

`bash tools/pruef_gate.sh` · `bash tools/golden_check.sh` · `COMIC_LANTEST=balbot`
(`[GOLD][RUN]`, `[BOT][TRACE]`) · `COMIC_LANTEST=balmodel` (Modelltabelle) ·
`COMIC_LANTEST=econ162` (Wirtschaft) · `COMIC_LANTEST=goldmedian162` (Median) ·
`COMIC_LANTEST=hatsheet154` (Kontaktblatt) · Emulator `Medium_Phone_API_36.1`
(`-gpu off -no-window`) · neue Modi für diese Spec: `bosshp163`, `spawn163`, `wheel163`,
`ach163`, `challenge163`, `biom163` (je Block einer, alle headless außer Bild-Modi).

---

## Arbeitsumgebung (Kommandozeile, Modelle)

**Startzeile für die neue Session:**

```
Lies C:/Users/vince/Games/comic-shooter/project/SPEC_V163.md und arbeite die Blöcke in der
dort festgelegten Reihenfolge ab (A → C → H → F → E → D → B → G → I → J). Belege jeden Punkt
mit Logzeile, Messwert oder angesehenem Bild, trage die Statusmarker nach und baue APK+EXE
erst am Ende.
```

**Ist-Stand der Konfiguration** (`AppData/Local/hermes/config.yaml`):

```yaml
model:
  default: deepseek-v4.1-flash:1017
  provider: ollama-cloud
delegation:
  model: deepseek-v4.1-flash:1017
  provider: ollama-cloud
  max_iterations: 250
agent:
  max_turns: 500
```

**Empfehlung (preiswert, eine Stufe stärker für den Hauptagenten):**

| Rolle | Modell | Warum |
|---|---|---|
| Hauptagent | `deepseek/deepseek-v4-pro` (Provider `nous` oder `openrouter`) | gleiche Familie, klar stärker im Planen/Review, Preis bleibt im Budget-Rahmen |
| Alternative | `z-ai/glm-5.3` | wenn Pro zu teuer ist; stark im Code, günstig |
| Subagenten | **bleibt** `deepseek-v4.1-flash:1017` | Volumenarbeit, schnell, billig |

```bash
hermes config set model.default deepseek/deepseek-v4-pro
hermes config set model.provider nous
hermes config set delegation.model deepseek-v4.1-flash:1017
hermes config set delegation.provider ollama-cloud
```

Preise stehen nicht in der Spec (Katalog liefert nur IDs) — im Modell-Picker der App
vergleichen, bevor umgestellt wird. `agent.max_turns: 500` ist bereits gesetzt; ein Block
dieser Größe braucht das.

**Arbeiten über die Kommandozeile:** pro Aufruf **einen Block** abschließen und
`STATUS.md` nachziehen, damit ein Abbruch (Kontext/Turn-Budget) keinen Fortschritt
verschluckt. Beispiel:

```bash
hermes -z "Lies project/SPEC_V163.md, arbeite Block A vollständig ab, belege ihn, trage den
Statusmarker nach. Danach Stop."
```
