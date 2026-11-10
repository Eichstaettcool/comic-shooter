# STATUS — Stand 10.11.2026 (v1.62)

## v1.62 — Ketten-Kreuz, Gold-Wirtschaft, Spieler-Level, Kartenpreise — FERTIG

Spec: `project/SPEC_V162_WIRTSCHAFT.md` (A → E → B → C → D → F, alle Punkte `[x]`).
Fehler: `project/BUGLISTE.md` X-B87…X-B89.

### A — Sammlung: Ketten-Kreuz mit Schloss

| Punkt | Beleg |
|---|---|
| A1 Kreuz aus zwei Diagonalen, 4 Glieder je Arm | `[TEX][LOCK] px=150 kette=2 kreuz=true glieder_je_arm=4 …` (`logs_v162_A_coll2.log`) |
| A2 Schloss in der Kreuzmitte | `schloss_mitte=(75.0,75.0) abweichung=0.0px mitte_ok=true` (96 px: `(48.0,48.0)`, 48 px: 0,5 px Rastergrenze) |
| A3 Item bleibt lesbar | `deckung=10.0% hart=10.4%` (Grenze 25 %), Kette mit Alpha 0.90 |
| A4 nur gesperrte Kacheln | Kontaktblatt Reihe 1 (gesperrt/frei/ausgerüstet) · echte Seite: `[A][PLATZ] kacheln=52 kreuze=47 deckungsgleich=47 maxdiff=0.0px` |
| A5 skaliert, kein Abschneiden | `[A][GROESSE] px=48/96/150 … rand=0`, bei 150 px `schloss_breite=40` |

Bilder: `screenshots/162-A-kontaktblatt.png` (angesehen), `screenshots/162-A-sammlung.png` (angesehen).

### E — Wirtschaftsprüfung (Zahlen an einer Stelle: `scripts/core/economy.gd`)

```
[ECO][CHECK] kiste_holz=12000 runden=3.6 gold_pro_runde=3321 ok=true
[ECO][CHECK] level_wert=16000 kisten=1.33 ok=true
[ECO][CHECK] kurs=200 gold_pro_gem=200 kiste_in_gems=60 konsistent=true loottable_gleich=true
[ECO][CHECK] karte_mars=25000 runden=7.5 karte_volt=75000 runden=22.6 ok=true
```
(`logs_v162_E_econ3.log`; Kistenpreise in Gold 12 000 / 30 000 / 64 000, Kurs 1 ◆ = 200 Gold,
GEM_PACKAGES 1 000 → 5 ◆ / 10 000 → 50 ◆.)

### B — Account-Gold gestaffelt

| Punkt | Beleg |
|---|---|
| B1 ≥ Faktor 60 | 3,5 Runden = 12 532 Gold gegen 147 heute = **85×** (`[GOLD][ZIEL] gold35=12532 ok35=true`) |
| B2 Formel + Faktor | `[GOLD][FORMEL] faktor=10.50 diff=normal mult=1.00` (Abweichung zu 7.0 in der Spec begründet) |
| B3 Schwierigkeit zahlt mehr | `[GOLD][PROBE] stufe=leicht gold=11856 · normal 14814 · schwer 20730 · hardcore 28125` + je ein Lauf: `[GOLD][RUN] stufe=leicht mult=0.80 gold=+27430` … `hardcore mult=1.90` |
| B4 4 Runden = 1 Holzkiste | `[GOLD][ZIEL] median_score_pro_runde=341.0 gold_pro_runde=3581 gold4=14322 ziel=12000..30000 ok4=true` |
| B5 Anzeige im Ergebnis | `[GOLD][ANZEIGE] text="+29 530 GOLD · +1 LEVEL" sichtbar=true` · `screenshots/162-B-ergebnis.png` (angesehen) |
| B6 In-Run-Münzen unverändert | `[WAVE][ECO] runde=1 kills=8 muenzen=+8 bonus=+22 gesamt=30` — `core/rounds.gd`/`core/balance.gd` nicht angefasst |

### C — Account-XP + Spieler-Level (Profil v5)

| Punkt | Beleg |
|---|---|
| C1 Profil v5 + Migration | `[PROFILE][MIGR] von=v4 nach=v5 p_level=1 p_xp=0 rueckwirkend=0 gems_umgerechnet=60 gems=300 ok=true` |
| C2 XP pro Run | `[XP][RUN] score=1479 p_xp=1479 level=1 naechste=6000` |
| C3 Kurve | `[XP][KURVE] level=1 need=6000 … level=10 need=33000` |
| C4 Level-Up zahlt Gold+Diamanten | `[XP][LEVELUP] level=2 gold=+8000 gems=+40 wert=16000 kisten=1.33` |
| C5 mehrere Level je Run | zwei `[XP][LEVELUP]`-Zeilen, `[XP][ERGEBNIS] … level_nachher=3 levelups=2 ok=true` |
| C6 überlebt Neustart | zweiter Prozess: `[PROFILE][CHECK] nach_neustart p_level=3 p_xp=1234 … neustart_ok=true` |
| C7 Anzeige | `[UI][LEVEL] text="LEVEL 4 · 979 / 15 000" sichtbar=true` · `screenshots/162-C-level.png` (angesehen) |
| C8 keine rückwirkenden Level | `[PROFILE][CHECK] rueckwirkend_level=0 ok=true (xp_total=193145 …)` |

### D — Kartenpreise + Gate raus

| Punkt | Beleg |
|---|---|
| D1 Preise | `[KARTE][PREIS] planet=mars preis=25000` / `jungle 50000` / `volt 75000` |
| D2 Gate weg | `[KARTE][GATE] planet=mars gate=[] blockiert=false` (alle drei) |
| D3 prereq weg | `[KARTE][TEST] d3_volt_ohne_mars ok=true mars_frei=false volt_frei=true` |
| D4 kein XP-Text/Balken | `[LAYOUT] karten_seite xp_zeile=false schalter_texte=0 sichtbare_balken=0` · `screenshots/162-D-karten.png` (angesehen) |
| D5 zu wenig Gold | `[KARTE][KAUF] planet=mars preis=25000 gold=9000 ok=false grund=zu_wenig_gold gold_nachher=9000` |

### F — Abschluss

| Punkt | Beleg |
|---|---|
| F1 Version | `[BUILD] Versionsanzeige v1.62 aktiv (Build 62)` · `export_presets.cfg` 62/1.62 |
| F2 Golden | 8/8 `rest_diff=0 script_errors=0`, „OK: Verhalten unveraendert." (`logs_v162_F_golden.log`) |
| F3 Gate | 8 Gates BESTANDEN · **G5 offen** (schon vor v1.62 rot, X-B90, kein v1.62-Zusammenhang) · G8 nach Export BESTANDEN |
| F4 APK | `--export-debug`, `CN=Godot`, SHA-256 `4ee47a2bf6694488…` == v1.61, `versionName=1.62/62`, `adb install -r` → Success, App gestartet (`screenshots/162-geraet-start.png`) |
| F5 EXE | `balmodel` auf der EXE: `version=1.62 … fehler=0` (`logs_v162_F_exe_smoke.log`) |
| F6 Auslieferung | `Downloads/ComicShooter-v162.apk` 31 822 204 B `7b656ef1da5cdafe…` · `ComicShooter-v162.exe` 112 418 176 B `06bb5ff08b918d1b…` |

### Nutzerdaten

Die Diag-Läufe schreiben `user://profile.save` (Gold/XP). Der Stand vor den v1.62-Messungen
liegt als `profile.vor_xp162.bak` im Godot-User-Ordner und wurde nach den Läufen
zurückgespielt (md5 `7ac3b13b…`).

### Befehle

```bash
COMIC_LANTEST=collcross162 ./Godot.exe --resolution 1920x1080 --position -3000,-3000 --path project
COMIC_LANTEST=econ162      ./Godot.exe --headless --path project
COMIC_LANTEST=xp162        ./Godot.exe --headless --path project   # + profilecheck162 danach
COMIC_LANTEST=mapkauf162   ./Godot.exe --resolution 1920x1080 --position -3000,-3000 --path project
COMIC_LANTEST=goldmedian162 ./Godot.exe --headless --path project  # 3 Runden-Läufe, Median
COMIC_LANTEST=result162    ./Godot.exe --resolution 1920x1080 --position -3000,-3000 --path project
```
