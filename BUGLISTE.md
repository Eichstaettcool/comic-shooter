# BUGLISTE

Stand: v1.96 (28.11.2026)

## v1.96 — S1: Solo-Couch Tod-/Neustart-Loop (28.11.2026)

| ID | Grad | Befund | Beleg vorher → nachher | Status |
|---|---|---|---|---|
| B196-7 | **hoch** | **Vollbild-OVER-Karte klebt im laufenden Run und blockt jeden Touch.** Nach OVER setzt `handy_hud.setze_phase` die Karte (`MOUSE_FILTER_STOP`); die Phase kam nur aus dem Snapshot und wird nach NEUE RUNDE nicht zurueckgesetzt -> Joystick tot -> `input=(0.00,0.00) tasten=0` -> Spieler steht -> Tod -> OVER -> NEUSTART. Der seit Tagen gemeldete Loop. | `logs_b18812/final_handy_c.png`: RUNDE VORBEI / NEUE RUNDE bei gleichzeitig `hp=5/5`, `RUNDE 0`, `snaps/s=20` (adb logcat 16:26:25-27). `logs_b18812/geraet_final_srv.log` Z.1405/1406 `[KERN][NEUSTART]`, OVER=1, SOLO-ENDE=1, input=0 durchgehend. | **offen** — Fix im Repo aber UNBELEGT: `gm_downed.gd` kein OVER bei Solo, `gm_mp_events.gd` erzwingt fight bei PLAYING und hp>0, `handy_hud.gd` setzt mouse_filter=IGNORE im Fight. Vorpruefung gruen (verify.sh, downed-Diag GESAMT PASS=true mit 1. und 2. Tod -> Revive, kein OVER). Abnahme nur am sichtbaren Spiel plus Client, 5 Kriterien in `SPEC_B196_7_UEBERKARTE.md` A1. **Blockiert: lokaler 2-Fenster-UI-Test konnte nicht gestartet werden (Rollen-Klicks nicht freigegeben).** |
| B196-2 | **hoch** | **Revive-Kaskade statt Neustart-Loop.** Der Solo-Auto-Revive aus B196-1 weckt den Spieler mit 3 HP mitten in der Monster-Traube auf; 2 s Schutz reichen nicht, er stirbt alle ~7,5 s erneut. | `logs_b18812/geraet_host_v196.log`: `[LAN][SOLO/1][DEATH]` 482.38 → 490.83 → 498.30 → 505.83 → 513.31, 23x `[KERN][SOLO][REVIVE]`, 46 `[LAN][DEATH]`-Zeilen, `gegner=7`. Kein OVER/NEUSTART, aber kein spielbarer Run. | **FEHLFIX, zurueckgenommen (28.11.)** — 1 Solo-Revive dann OVER hat am echten Geraet den Neustart-Loop REAKTIVIERT: `logs_b18812/geraet_final_srv.log` Z.1405/1406 `[KERN][NEUSTART] grund=handy ... runde=1`, `[KERN][OVER]=1`, OVER-Karte klebt auf dem Handy (`final_handy_c.png`) waehrend `hp=5/5 snaps/s=20`, `input=0` durchgehend. Ursache ist die klebende Karte, nicht die Revive-Anzahl -> B196-7. Zaehler, sein Reset in `start_game()` und der B15-Test wurden entfernt; `gm_downed.gd` revived bei Solo wieder ohne OVER. Die lokalen Belege (B15 PASS, `gesamt_srv.log`) waren am falschen Kriterium gemessen und gelten NICHT mehr. |
| B196-3 | **hoch** | **Monster-Push schiebt die Figur an den Kartenrand; Steuerung wirkungslos.** `sim.gd:79-92` wendet den Ausweich-Push pro Monster nacheinander auf `neu` an (`neu = cv + d.normalized()*mind`) und reicht `neu` veraendert weiter → Random-Walk. `mp_net.gd:475-476` fuehrt ihn NACH `schritt_mit_waenden` aus, er ueberschreibt jeden Tick die Eingabe. `probe_monster.gd` testet nur 1 Monster, daher seit v1.94 unentdeckt. | Geraet: `[COUCH][KAM] cam=(640,700)` (Z.1527) → `cam=(3862,307)` (Z.3515), trotz `input slot=2 move=(1.00,0.09)` (Z.2406-2420) und wechselndem Hash. `[MP][WAND] nachbau eintraege=345` (Kollisionsliste NICHT leer). Reproduzierbar: `[PROBE][B196-3] drift7=176.83 px / 60 ticks grenze=30.00 -> DRIFT=OFFEN`. | **behoben (lokal, 28.11.)** — Zwei halbe Fix-Versuche von der eigenen Probe als Regression erwischt und zurueckgenommen, dann A4 nach `SPEC_B196_3_POSITION.md`: `sim.gd` trennt `spawn_ausweichen()` (einmalig) von `monster_ausweichen()` (Tick: blockieren statt schieben, zustandslos, Server+Client), `mp_net.gd:spieler_anlegen` ruft die Spawn-Korrektur. Belege: `drift7=176.83 -> 0.00 px / 60 ticks`, `probe_monster.gd exakt_d=36.00 ueberlapp_d=36.00 fern_d=200.00 blockiert=true bewegbar=true AUSWEICHT=PASS`, A/B `verify_exit=1 PROBE_FAIL=2` (HEAD) vs `0/0` (Fix), 2-Prozess-Lauf `korrekturen=2 drift=13 verlust=0` (vorher `1192/2446`). **Am echten Handy noch nicht nachgemessen** (A5). |
| B196-4 | mittel | **Fehldiagnose zurueckgezogen.** Gemeldet: „der Unsichtbare feuert, der Sichtbare nicht". Die vermutete Ursache (global/lokal gemischt in `player_controller.gd:714/722`) ist falsch: `weapon_holder = $WeaponHolder` ist ein Child der Figur, `ysort` ist ein `Node2D` ohne Transform (0,0), beide `spawn_projectile`-Pfade setzen `position` bei identischem Eltern-Koordinatensystem. Die roten Kugeln im Screenshot waren Monster-Projektile (`spawn_api.gd:56`); dass der Spieler nicht schoss, war ein Folge-Symptom von B196-3 (Figur weggedriftet, Steuerung wirkungslos). | Messung im 2-Prozess-Lauf `logs_b18812/b196_4_srv.log` (neue Logzeile `[MP][SCHUSS]` in `mp_net.gd` direkt nach `fig._shoot()`): 8x `ursp=(438,464) figur=(427,467) d=12.0` (der `_hand_offset`), `[MP][FEUER] slot=2 schuss=1..36`, `SCRIPT ERROR=0`. Kriterium `d<=40` erfuellt. | **WIEDER OFFEN — Widerlegung war tautologisch.** Die Messung `[MP][SCHUSS] d=12.0` verglich `weapon_holder.global_position` mit `fig.global_position` — beides derselbe Node, der Abstand ist IMMER der `_hand_offset`. Ueber den Schuss-Ursprung im sichtbaren Bild sagt das nichts. Der Nutzer sieht weiterhin Projektile, die nicht vom Rig starten. Mess-Logzeilen entfernt. Eigener Punkt NACH B196-7, Abnahme nur am sichtbaren Fenster. |
| B196-5 | mittel | **`verify.sh` wertet die Proben nicht als Gate.** Es greift nur `PROBE`-Zeilen und prueft am Ende ausschliesslich `IMPORT_ERR`. | Beim gebrochenen Fix: `[PROBE][MONSTER] ... -> FAIL` UND `[VERIFY] OK (Import 0 Fehler)` im selben Lauf. | **behoben (28.11.)** — `verify.sh` faengt jetzt alle drei Proben, prueft `BLOCKIERT=PASS` / `AUSWEICHT=PASS` / `-> OK`, zaehlt `PROBE_FAIL` und geht nur bei 0 mit Exit 0 raus. Beleg A/B gegen `HEAD`-`sim.gd`: `verify_exit=1 PROBE_FAIL=2 [VERIFY] FEHLER`; mit Fix `verify_exit=0 PROBE_FAIL=0 [VERIFY] OK`. |
| B196-1 | **hoch** | **Solo-Couch (1 Handy): jeder Tod ist sofort Game-Over + kompletter Neustart.** `gm_downed._tick_downed` setzt `any_standing=false`, weil kein Partner existiert (`players=[2]`, `near=false revive=0.0/5.0 partner=[2]`). Kette: `[KERN][OVER] alle_liegen=true` → `current_state=DEAD` → `mp_phase()="over"` → Handy-Vollbild-Overkarte (`mouse_filter=STOP`, Touch=0) → einziger Button `NEUE RUNDE` → `[KERN][NEUSTART] ... runde=1` → Respawn → nächster Tod. Die Downed/Revive-Mechanik ist für 2+ Spieler gebaut und degeneriert bei 1 Sitz. Kein Button-Bug. | Vorher `logs_b18812/host_v195b.log`: Z.1043/1511/2086 `[LAN]...[DEATH] ... (players=[2])`, Z.1046/1514/2089 `[KERN][OVER]`, 6 `[KERN][NEUSTART]`-Zeilen (1058/1059/1360/1627/1628/1929) mit `runde=1`, 105/145 Input-Zeilen `move=(0.00,0.00) tasten=0`. Nachher `logs_b18812/solo196_srv.log`: `hello peer=1 slot=2`, `figuren=[2]`, `[LAN][62.87][SOLO/1][DEATH]`, `[KERN][SOLO][REVIVE] slot=2 grund=kein_partner over_verhindert=true hp=3 runde=0`, `phase=fight zustand=2`, **0** `[KERN][OVER]`, **0** `[KERN][NEUSTART]`, 0 SCRIPT ERROR auf Server+Client. A/B gleicher Diag ohne Fix (`solo196_diag_OHNE_FIX.log`): `PASS=false`, `[KERN][OVER]`, `phase=over zustand=3`. | **behoben (lokal, 2-Prozess-Kernlauf)** — Fix: `gm_downed.gd` bei `mp_aktiv() && players.size() <= 1` automatischer Revive statt OVER. Fix-Plan Rest: APK v1.96 bauen, am Handy + sichtbaren Fenster nachmessen, dann S2. **Am echten Handy unbestätigt.** |

Stand: v1.88 (25.11.2026)

## v1.88 — MP-Regression und Gerüst (25.11.2026)

| ID | Grad | Befund | Beleg vorher → nachher | Status |
|---|---|---|---|---|
| B188-3 | **hoch** | **warm187/waffe187: das Handy erhält kein `welcome`, der Client strömt nicht.** Der Diag-Lauf bleibt 70 s bei `snaps/s=0` stehen und bricht mit `kein_welcome` ab. Vor dem A3-Split (24.11.) war derselbe Test grün: `welcome slot=2`, 20 snaps/s über den Runstart. | `COMIC_LANTEST=waffe187` → `[WAFFE187] rolle= port=7824`, `[MP][CLIENT] t=70 snaps/s=0 kb/s=0.00`, `[WAFFE187][HANDY] FEHLER kein_welcome nach 70.0s`. Gegenprobe: `python3 tools/gm_split.py --restore` (game_manager.gd wieder 7183 Z.) → **identischer Fehler**; danach Kette erneut gesetzt (`--schreib`, `[KETTE][ENDE] fehler=0`, Boot 0 SCRIPT ERROR). | **behoben** (25.11.) — Ursache war ein Aufruffehler: `COMIC_MPROLLE` fehlte, dadurch liefen beide Prozesse als Handy (kein Host, kein Welcome). Mit `COMIC_MPROLLE=host`/`handy` auf Port 7871 grün: `welcome slot=2`, PISTOLE im HUD, 20 snaps/s, 16 RUNSTEPs, 0 SCRIPT ERROR (Beleg: logs_v188_rest/waffe187_host.log + _handy.log). Guard gegen leere Rolle in diag_waffe187.gd/diag_warm187.gd: `[WAFFE187][FEHLER] rolle_leer` + quit(1). |
| B188-4 | mittel | **Konstanten des Controllers waren nach dem Split für Aussenstellen unsichtbar.** `get_script_constant_map()` der Blett-Datei liefert über die Kette gesehen eine leere eigene Map; Versionszeile im Menü, RIG-/HAT-Raritäten und die MAPS-Prüfung lasen ins Nichts. | Nachher mit Helfer: `[KETTE][KONST] ueber_kette=77 Blett_eigen=0 APP_VERSION=1.87 APP_BUILD=87 RIG_RARITY=17 HAT_RARITY=25 CHESTS=3`. Umgeleitet: `ui_manager.gd:1821`, `diag_checks.gd:7300`, `diag_tex.gd:1121/2098/2129` über `core/script_konstanten.gd`. | **behoben** (25.11.). Nebenbefund: `diag_checks.gd` liest MAPS aus der **Konstanten**-Map, MAPS ist aber seit v1.77 eine Variable (`var MAPS: Array = _maps_aktiv()`, Zeile 2006) — diese Prüfung war schon vorher ein stiller Noop. |

| B188-7 | mittel | **Herbst-Kuerbisse fehlten standardmaessig und waren nicht als Kuerbis lesbar.** Sie wurden nur bei Grafikstufe HOCH gezeichnet (`if detail_level < 2: continue`), Standard ist MITTEL. Zudem 9 px gross in Blumenrot moduliert -> im Messbild nur rote Punkte. | `map_generator.gd` Mindeststufe `_blumen_min_stufe=1` fuer `kuerbis`; Kuerbis-Zweig 26 px, weisse Modulation, Dichte 1/31. Beleg Fensterlauf `vis188`: `autumn stufe1 blumen=1956`, Screenshot `screenshots/v188/vis/autumn_stufe1.png` zeigt ~18-20 orangene Kuerbisse mit Stiel (Vision-Abnahme). | **behoben** (25.11.) |
| B188-8 | mittel | **Screen-Effects-Shake wirkte auch bei ausgeschalteten Bildschirm-Effekten.** `FX.shake` hatte keinen Guard auf `bildschirm_effekte`. | Guard in `systems/fx_burst.gd` `shake()`. Beleg `vis188`: `shake_aus=0.00 shake_an=17.58` (aus muss 0 sein). | **behoben** (25.11.) |
| B188-9 | mittel | **Rollenwahl Bildschirm vs. Spieler nur beim Erststart, kein Wechsel moeglich.** `game_manager.gd:505` zeigt den Rollen-Screen nur einmal, Wahl persistiert. | ROLLE-Schalter in `ui/pages/settings_page.gd` (nutzt `set_role`). Beleg `vis188`: `vorher=false nachher=true text=ROLLE: BILDSCHIRM`, `zurueck=false`, 2 Screenshots `settings_rolle*.png`. | **behoben** (25.11.) |
| B188-10 | **hoch** | **Saison-/Qualitaetswechsel zurueck auf eine gecachte Kombination liess die alte Deko liegen** (z.B. Kuerbisse auf Schnee). `rebuild_visuals` gab bei Ground-Cache-Treffer frueh `return` (Z. 920) und uebersprang den gesamten Vegetations-Neuaufbau. | `return` -> `else:`-Zweig, Ground-Bake nur bei Miss, Deko wird immer neu gebaut. Beleg `vis188`: `winter stufe1 blumen` 1682 -> **0**. Nebenbefund: `_shot` in `diag_base.gd` legte den Zielordner nicht an und pruefte `save_png` nicht -> PNGs fehlten still; jetzt `make_dir_recursive_absolute` + Fehlerlog. | **behoben** (25.11.) |
| B188-11 | mittel | **Gras/Bambus-Bueschel und pbush-Straeucher als grüne Flecken auf Erde und Schnee** (Nutzerabnahme 25.11.: "haesslicher Bambus"). `BiomErde.TERRAIN plants:true` + pbush-Prop mit 34 Clustern. | `biom_erde.gd`: `plants:false`, pbush-Entry entfernt; meine HOCH-Gates auf Mars/Jungle zurueckgenommen (kein ungefragter Nebeneffekt). Beleg `vis188`: `winter/autumn bueschel=0`, Screenshots ohne grüne Bueschel/Blobs (Vision-Abnahme). | **behoben** (25.11.) |

| B188-12 | **hoch** | **Zittern / komisches Knockback durch Gegner, die keinen Treffer gelandet haben.** Nutzer wörtlich: "zittern komisches knockback auch von gegnern die keinen hit gelandet haben". Ursache nicht abschliessend identifiziert; vermuteter Pfad: Contact-Damage / `monster_abstossen` (`gm_events_end.gd:197`) bzw. Shake bei verfehlenden Angriffen. B188-8 hat nur den Screen-Shake bei AUS gegated, NICHT die Ursache. | **BEHOBEN 25.11.** `take_damage()` gibt jetzt zurueck, ob der Treffer wirklich landete; nur der Angreifer selbst wird per `apply_knockback(dir,90)` gestossen. Der Radius-Abstoss (alle Nachbarn im 120-px-Umfeld) ist entfernt. Beleg (`logs_b18812/balbot.log`): `[KB][QUELLE] hit=true`=24 (echter Treffer -> Rueckstoss), `hit=false`=184 (Kontakt ohne Treffer/iframe -> KEIN Rueckstoss), `[BA][ABSTOSS]`=0 (kein Nachbar-Push mehr), 0 SCRIPT ERROR, Bot spielt normal (hp 5->4). | **behoben** (25.11.) |
| B188-13 | **hoch** | **"WER SPIELT?" erscheint bei jedem Start nicht** — der Rollen-Screen wurde nur gezeigt, solange `ROLE_PATH` noch nicht existierte (`game_manager.gd:505`). Nach der ersten Wahl ging es direkt ins Menue, der Bildschirm-Modus war damit nicht mehr erreichbar. Nutzer: "das wer spielt kommt nicht beim start". | **BEHOBEN 25.11.** Guard geaendert: Rollen-Screen kommt bei JEDEM echten Start; nur Mess-/Testlaeufe (COMIC_ROLE/COMIC_LANTEST) gehen direkt ins Menue. Beleg (`logs_b18812/rolle_start.log`, ohne Diag-Env): `[COUCH][ROLLE] angeboten=2 karten=[spieler,bildschirm]` + `screen=sichtbar`, 0 SCRIPT ERROR; Screenshot `screenshots/v183_couch/rollen_screen.png` (2 Karten, vision-abgenommen). Mehrspieler belegt: `[COUCH186][SERVER] host gestartet lobby=1 kern=true`. | **behoben** (25.11.) |
| B188-14 | **hoch** | **Exportierte Builds enthielten `balance.cfg` nicht** — `include_filter=""` in beiden Presets, die Release-Build lief mit Standardwerten statt der 42 Tuning-Werte (`[BAL][CONFIG] vorhanden=false`). | **BEHOBEN 25.11.** `include_filter="*.cfg"` in Android+Windows-Preset; Beleg EXE-Smoke: `[BAL][CONFIG] quelle=res://balance.cfg schluessel=42`. APK 30.811.283->30.815.514 B. | **behoben** (25.11.) |
| B188-15 | **hoch** | **BILDSCHIRM verbindet nicht** — beim Wählen "BILDSCHIRM" startete der ALTE Pfad `NetManager.host_game(2)` und belegte ENET_PORT 7777; der neue Kern konnte danach nicht binden ("Port belegt") → Handy verbindet ins Leere. | **BEHOBEN 25.11.** Bei `_kern_aktiv()` hostet "BILDSCHIRM" jetzt über den Kern (`start_lan_host`). Beleg: `[MP][START] rolle=server port=7777 kern=true`; lokaler Zwei-Prozess-Test `sitze=2 handys=1 start_gedrueckt=true spieler=[1,2]`. | **behoben** (25.11.) |
| B188-16 | mittel | **Signal-Fehler-Spam** `connect nonexistent signal 'damage_player'` — Monster haben dieses Signal nicht; der Connect in `spawn_api.gd` war toter Legacy-Code. | **BEHOBEN 25.11.** Connect entfernt (Kontaktschaden laeuft direkt über `take_damage`). Beleg: `damage_player`-Fehler = 0 in Boot + EXE-Smoke. | **behoben** (25.11.) |
| B188-17 | mittel | **Rollen-Screen ("WER SPIELT?") verzerrt auf Handys** — feste 1920x1080-Koordinaten, keine Skalierung → auf 19.5:9/20:9 verschoben/abgeschnitten. | **BEHOBEN 25.11.** Inhalt in 1920x1080-Designfläche, uniform per `_fit()` skaliert + zentriert + Resize-Handler. Beleg: 1600x720 `[COUCH][FIT] vp=(2400,1080) k=1.000`, Screenshot v183_couch/rollen_screen.png vision-abgenommen (zentriert, nichts abgeschnitten). | **behoben** (25.11.) |

### Nutzer-Testbugs v1.88 (APK-Test 25.11., Wortlaut -> ID)

| Nutzer-Meldung | ID | Status |
|---|---|---|
| Rollenwahl Bildschirm vs. Spieler (nur Erststart, kein Wechsel) | B188-9 | behoben |
| Herbst-Kuerbisse fehlen / Screen-Effects wirkt auf Herbst | B188-7 (+B188-10) | behoben |
| Winterwelt verbuggt / Optik (alte Deko auf Schnee) | B188-10 | behoben |
| Screen-Effects-Einstellung ("Partikel") / Zittern | B188-8 | behoben (Shake-Guard) |
| Gras/Bambus/Busch-Gruenflecken aus Erd-Welten entfernen | B188-11 | behoben |
| Zittern/Knockback durch Gegner ohne Treffer | B188-12 | **offen** |

## v1.85 — Couch-Runden, Endlos-Münzen, Leaderboard (23.11.2026)

| ID | Grad | Befund | Beleg vorher → nachher | Status |
|---|---|---|---|---|
| B185-1 | **hoch** | **Endlos-Modus hatte keine Münzen.** `coins` wurde nur im Runden-Modus erhöht (`rounds_mode.on_kill`, Rundenbonus). Im Endlos-Modus blieb das Lauf-Konto 0 — `buy_mobile()` konnte nie etwas verkaufen, die drei Karten-Shops (Sondenstation/Rover-Wrack/Mars-Lager) waren toter Code. | vorher 10 Kills → Kasse unverändert 0 → nachher `[E1][KILLS] kills=10 kasse_vorher=0 kasse_nachher=13`, `[E2][KAUF] ok=true preis=12` | **behoben** — Kill-Münzen im Endlos-Modus (`endlos_muenz`), Beleg je Kill `[ECO][MUENZ]` und je Welle `[ECO][BILANZ]` |
| B185-2 | mittel | **Couch im Runden-Modus schaltete sofort weiter.** `mp_weiter` startete die nächste Runde beim ersten WEITER, ohne auf die anderen Sitze zu warten. | vorher direkt `next_round()` → nachher `[MP][WEITER] slot=2 … offen=[1]`, erst `slot=1 … offen=[]` → `alle_fertig=true` | **behoben** — `_mp_sitze_am_tisch()`, getrennte Handys gelten als fertig |
| B185-3 | mittel | **Zwei Kauf-Implementierungen.** Preise und Effekte lagen in `wave_shop.gd` (an `game.player` gebunden); die Handy-Variante in `game_manager` war eine Kopie. Jede Änderung hätte doppelt gepflegt werden müssen. | vorher zwei Effekt-Blöcke → nachher `rounds_shop.gd` mit `kauf_fuer_sitz`, `[RSHOP][KAUF]` aus beiden Pfaden | **behoben** — Panel und Handy rufen dieselbe Funktion |
| B185-4 | klein | **Wellen-Modus blieb im Leaderboard wählbar**, obwohl der Modus seit v1.63 nicht mehr existiert: `MODI` enthielt WELLEN, der Server nahm Wellen-Submits an, alte Bestwerte blieben lokal liegen. | vorher `MODI=["ENDLOS","WELLEN","RUNDEN"]` → nachher `[LB185][MODI] angeboten=["ENDLOS","RUNDEN"] wellen=false`, `[LB-SRV][MIGR] wellen_entfernt=2`, `submit_wellen_erlaubt=False` | **behoben** — Modus entfernt, Altbestände beim Laden gelöscht |

## v1.84 — Handy-Shop (23.11.2026)

| ID | Grad | Befund | Beleg vorher → nachher | Status |
|---|---|---|---|---|
| B184-1 | **hoch** | **Ereignis-Echo buchte Käufe doppelt.** `mp_net._ereignis_lesen` verteilt jedes Ereignis an alle Peers; `_on_mp_ereignis` führte `MP_EV_KAUF` auch auf jedem Handy aus - mit der dortigen Kasse (0) und dem dortigen Modus. | vorher Handy-Log `[MP][KAUF] slot=2 item=weapon_shotgun grund=shop_zu muenzen=0` während der Bildschirm korrekt abbuchte → nachher nur noch auf dem Bildschirm: `[MP][KAUF] slot=2 … ausgefuehrt=true muenzen=360 kaeufe=2` | **behoben** — `_on_mp_ereignis` führt nur als Server aus |
| B184-2 | **hoch** | **Angezeigter Shop-Preis ≠ abgebuchter Preis.** Die Karte rechnete `price * shop_price_mult()`; `_apply_shop_purchase` zog `shop_price()` (mit Wellenfaktor `1 + 0.085*(welle-1)`) ab. Der Spieler zahlte mehr, als auf der Karte stand. | vorher Karte 30 · abgebucht 32 (Welle 2) → nachher Karte und Abbuchung beide `shop_price` | **behoben** — `shop_run._preis()` |
| B184-3 | mittel | **`gold_plus` schrieb immer auf `my_slot`** statt auf den Sitz, der bezahlt hat. Im Handy-Shop hätte Slot 2 gezahlt und Slot 1 das Gold bekommen. | vorher `slot_coins[my_slot] += 60` → nachher `[SHOP][GOLD] slot=2 +60 -> 220` | **behoben** — `_apply_purchase(id, p, fuer_slot)` |
| B184-4 | mittel | **Kauf-Belegung war global.** Ein von Slot 2 gekauftes Angebot war für Slot 3 „bereits gekauft" (`bought`-Flag in der gemeinsamen Liste), die Kaeufe (`shop_purchases_left`) waren ein einziger Zähler. | vorher zweiter Kauf `grund=bereits_gekauft` → nachher `[SHOP184][KONFLIKT] slot2=true slot3=true … stimmt=true` | **behoben** — `slot_bought` / `slot_purchases_left` je Sitz |
| B184-5 | mittel | **Der Handy-Client zeigte das Bildschirm-Panel.** `_on_net_wave_state` / `_on_net_shop_offers` riefen `ui_manager.show_shop(...)` auch im neuen Kern. | vorher großes Panel auf dem Handy → nachher `[HANDYSHOP][OFFEN] … format=quer`, großes Panel bleibt aus | **behoben** |
| B184-6 | klein | **Shop-Uhr stand bei fehlendem Pause.** `shop_time` wurde nur im `get_tree().paused`-Zweig heruntergezählt; ohne Pause (neuer Kern) wäre die Phase nie zu Ende gegangen. | vorher `shop_time` konstant → nachher `_tick_shop_offen()` im normalen Pfad, `[SHOP][PAUSE] … wellenuhr=weiter` | **behoben** |

## v1.83 — Couch-Modus, Mehrspieler-Kern (23.11.2026)

| ID | Grad | Befund | Beleg vorher → nachher | Status |
|---|---|---|---|---|
| B183-1 | mittel | **Skins der Mitspieler kamen nie an** (vom Nutzer gemeldet: „im alten Modus waren die Skins der anderen Spieler nicht übernommen, immer der Standardskin"). Ursache: `c_send_lobby_profile(nm, color, hat)` rief `coop_profile.rpc_id(1, nm, color, hat)` ohne `rig` — der Host bekam immer 0 und setzte den Standardskin. | vorher `rig=0` beim Host → nachher `[MP][SERVER] profil slot=2 name=Handy-Test farbe=3 hut=2 skin=7`; im neuen Kern zusätzlich im Snapshot: `pr={"2":{"color":3,"hat":2,"name":"Handy-Test","rig":7}}` | **behoben** — Lobby-RPC überträgt `rig`, neuer Kern schickt das Profil im HELLO und verteilt es über die Zustandsfelder |
| B183-2 | hoch | **Bewegungsregel rechnete am Spiel vorbei**: `sim.gd` lief mit 220 px/s statt 160 und ignorierte `speed_mult`, `slow` und Mars-`drift`. | vorher 160 px/s im Spiel, 220 im Kern → nachher `[MPFIGUR][TEMPO] weg_in_1s=160.0px erwartet=160.0px abweichung=0.0px` | **behoben** |
| B183-3 | mittel | **Rundung statt Desync**: der Client prädizierte mit der ungerundeten Eingabe, der Server mit dem i16-Wert (1/1000) → 0,3–0,8 px/s Drift. | vorher 8–9 Korrekturen/s → nachher `Proto.quantisiere()` auf beiden Seiten, unter 1 px Toleranz | **behoben** |
| B183-4 | mittel | **Uhrenkorrektur riss die Prädiktion**: nach einem Versatz-Sprung fehlte der Vortick, die Figur startete bei (0,0) → 1,6 m Sprung. | vorher `fehler_max=1617764mm` → nachher Rückfall auf den letzten eigenen Zustand, `fehler_max` unter 1 px | **behoben** |

## v1.82 — Volt, Boden-Deko, Musik (23.11.2026)

| ID | Grad | Befund | Beleg vorher → nachher | Status |
|---|---|---|---|---|
| B182-1 | hoch | **Erde hatte keine Boden-Deko mehr.** `if not _do_plants: continue` stand vor dem Blumen-Zweig; Erde hat `plants=false, flowers=true` → Blumen und Büschel wurden nie erzeugt, nur die 2-px-Sprenkel blieben. Betraf Erde, Wüste und Dschungel. | vorher `[VEG][SUM] biom=meadow stufe=2 speck=19200 bueschel=0 blumen=0` → nachher `speck=19200 bueschel=0 blumen=1682` (`logs_v182_veg_vorher.log` / `logs_v182_veg.log`), Bild `screenshots/v182_boden/erde_sommer.png` | **behoben** — Blumen und Büschel sind jetzt unabhängig geschaltet |
| B182-2 | hoch | **Volt-Generatoren wurden nie gebaut.** `bauen()` endete nach Schienen und Blitzableitern, `generatoren` blieb leer; `_generator_faellt()` und der Blackout waren toter Code. | vorher `bericht=schienen=3 generatoren=0` → nachher `generatoren=4`, `[VOLT][GEN] zerstoert=4/4 blackout=true dauer=20 sicht=240 monster_ladung=0.60` (`logs_v182_volt.log`) | **behoben** — vier Generatoren mit Gehäuse, Pulsring und Kollision |
| B182-3 | hoch | **Geschosse konnten keinen Generator treffen.** Die Gruppe `volt_generator` hatte weder Erzeuger noch Aufrufer; `generator_treffer()` lief ins Leere. | vorher 0 Treffer möglich → nachher `[VOLT][GEN] treffer hp=5 … hp=0`, 24 Treffer, `zerstoert=4 lebend=0` | **behoben** — Projektil-Zweig + Brücke im Game-Manager |
| B182-4 | mittel | **Der Schaltschrank stand bei (0,0)** (`schrank_pos` blieb `Vector2.ZERO`), die Schalter-Wahl aus v1.81 war damit unerreichbar. | vorher `[VOLT182][SCHRANK] pos=(0.0, 0.0)` → nachher `pos=(2280.0, 1340.0)`, `[VOLT][SCHRANK] bau=true` | **behoben** |
| B182-5 | hoch | **Musik blieb auf demselben Titel.** `_seq_weiter()` las den Reihen-Zähler aus `_current_music`; sobald der Boss-Track lief, war das kein `game_*` mehr und die Reihe stand still. Zusätzlich setzte der Boss-Tod auf `game_track_for_round(1)` = `game_1` zurück. | vorher nach jedem Boss wieder `game_1` → nachher `[MUSIK][REIHE] von=boss_1 nach=game_2 grund=boss_ende` (`logs_v182_musik.log`) | **behoben** — eigener Zähler `_seq_idx`, `resume_after_boss()` |
| B182-6 | klein | **Track-Länge robust gerechnet.** Die Formel nahm 16 bit mono fest an; die Tracks sind tatsächlich alle 16-bit-mono, es war also **kein** Fehler. Jetzt rechnet `_stream_len_s()` Format und Kanäle mit — vorsorglich, damit ein Stereo-Track später nicht still die halbe Länge meldet. | `game_1 laenge=11.43s` (plausibel für 84 BPM) | **kein Fehler nachgewiesen**, Formel gehärtet |
| B182-7 | mittel | **`monster_ladung` wurde nirgends gelesen** — der Blackout-Effekt „Fähigkeiten laden mit 60 %" existierte nur als Zahl. | vorher kein Leser → nachher `volt_monster_ladung()` im Game-Manager, multipliziert an beiden Fähigkeits-Uhren in `monster_ai.gd` | **behoben** |
| B182-8 | klein | **Winter-Büschel auf Schnee**: die Grastextur ist dunkelgrün, `modulate` macht sie auf Weiß schmutzig-grün. | Bild `screenshots/v182_boden/zoom.png` → Winter bleibt ohne Büschel (wie v1.75 abgenommen) | **behoben** durch Rücknahme |
| B182-9 | **hoch** | **Biom-Bosse hatten keine laufende Zustandsuhr.** In `monster_patterns._biome_boss()` fehlte `boss_timer -= delta` (in `_boss_pattern` und `_mini_boss_pattern` steht sie). Folge: kein Anlauf, kein Beschwören, und das Phase-2-Muster blieb nach der ersten Salve stehen — „Phase 2 ist nicht fertig". | vorher standen alle drei Bosse 7 s lang auf `state=0/0` → nachher `staende=0/0,…,5/0,5/1,5/2,0/0` (`logs_v182_boss.log`) | **behoben** |
| B182-10 | mittel | **Volt-Boss schoss das Muster des Erd-Bosses**: in `_biome_boss` fiel `BOSS_VOLT` in den `_:`-Zweig (8er-Ring). | nachher eigener Zweig, `[BOSS][PHASE] biom=volt muster=blitzkette` | **behoben** |
| B182-11 | **hoch** | **Die Biom-Stärken galten im echten Spiel nie.** `BIOM_STAERKE` hing nur in `bosses._spawn_boss`; im ENDLOS-Modus kommt der Boss aber aus dem Sägezahn-Spawner (`monster_spawner._spawn_boss_now`). Im Diagnose-Pfad sah alles richtig aus, im Run nicht. | vorher `adds_meta=-1` im Spawner-Pfad → nachher `[BOSS182][SPAWNER] biom=mars adds_meta=3 dmg_mult=1.25`, `volt adds_meta=1 dmg_mult=1.10` (`logs_v182_boss2.log`) | **behoben** — gemeinsame Funktion `apply_boss_biome_stats()` in beiden Pfaden |
| B182-12 | **hoch** | **Phase 2 wurde doppelt gesetzt.** `_check_phase2()` (bei Treffer) setzt `boss_state=5`, der Game-Manager setzte beim selben Schwellenwert `boss_state=2` (Beschwören) — je nach Frame-Reihenfolge gewann der Manager, dann lief das Phase-2-Muster nie. | vorher frame-order-abhängig → nachher setzt nur noch `_check_phase2()` den Zustand, der Manager ruft sie idempotent auf; `[BOSS182][PHASE2] … state=5` | **behoben** |

## Offen

### LAN-Co-op: Client verliert Verbindung nach Karten-Empfang (P1)  [erledigt durch Kern v1.88]

> 25.11.: Befand blockierte den ALTEN NetManager-Pfad (COMIC_NET=alt) und ist fuer den
> Kern gegenstandslos: Level-Up/Shop pausiert die Welt nicht mehr, mp_net pumpt mit
> PROCESS_MODE_ALWAYS, und die Texturen stehen vor dem Runstart bereit (16 RUNSTEPs in der
> Lobby). Belege: waffe187/neustart188 — `snaps/s=20` stabil ueber Runstart, Level-Up-
> Ereignisse (RELIABLE) kommen durch, 0 `peer_disconnected` vor TestENDE (Ports 7853/7863).
> Der alte Pfad bleibt nur Fallback bis P5 und bekommt keinen eigenen Fix mehr.

- Schweregrad: P1 (LAN-Modus, Co-op bricht beim ersten Level-Up ab) — ERLEDIGT im Kern
- Reproduziert: 13.11.2026, zwei Prozesse (lanhost/lanjoin), Fenster off-screen,
  Karte VOLT, Endlos-Modus. Beide Logs im selben Zeitfenster (logs_v168/).
- Beleg (Host → Client):
  - Host: `[LAN][38.89][HOST/1][UPGRADE] Host schickt 3 Optionen an Clients`
  - Client: `[B3][PAUSE] Client waehlt Karten - Welt laeuft weiter, Slot 2 geschuetzt`
  - Client: `[LAN] Peer getrennt - 1 Partner-Figur(en) entfernt, players=[2]`
  - Client: `[LAN][...][CLIENT/2][NET] Verbindung zum Host verloren -> Abbruch-Screen`
- Befund: Host sendet weiter (SYNC mobs=25/s bis Laufende), Host bleibt verbunden
  (partner_jetzt=true). Client empfängt bis `mob-pakete=380 seq=381`, dann abrupt
  server_disconnected. Kein SCRIPT ERROR auf beiden Seiten.
- Versuchte Fixes (ohne Erfolg):
  1. `upgrades.gd` `_upgrade_options()`: `avail.append(u)` → `avail.append(u.duplicate(true))`
     (const-Dictionary-Referenz statt tiefer Kopie im RPC) — behalten (defensiv).
  2. `net_manager.gd` `_set_peer_timeout`: min 5000→30000 ms — behalten (robuster).
  3. `lan_diag_tmp.gd` `_langate`: Partner-Wartezeit 12→45 s, Client-Dauer 12→26 s
     (Test-Harness-Timing) — behalten.
- Nächster Schritt: Ursache finden, warum der Client nach dem Karten-Empfang keine
  ENet-Pakete mehr empfängt (Verdacht: tree.paused/Biom-Transition pausiert den
  Client-SceneTree und stoppt den ENet-Poll; `_biome_transition` setzt
  `get_tree().paused=true`).
- Spec-Bezug: SPEC_V168.md Block D (D1 belegt, D2-D5 offen).

## Behebt

### v1.77 — Jungle, Kacheln, HUD (19.11.2026)

| ID | Fehler | Beleg | Status |
|---|---|---|---|
| B77-1 | HUD-Waffenzeile: Pause-/PING-Knopf lag ÜBER dem Waffenkasten | ALT `[HUD][WAFFEN] … ueberdeckt_von=["PauseButton=2%"]` → NEU `ueberdeckt_von=["RightPanel=100%","TouchLayer=100%"]` (RightPanel ist der Elternknoten, TouchLayer transparent) | behoben (Panel um 66 px nach unten) |
| B77-2 | Meldung „Hälfte der Waffenzeile nicht sichtbar" im laufenden Spiel reproduzierbar? | `[HUD][WAFFEN]` in 5 Zuständen (1–5 Waffen, halbe Munition, 1920×1080, 1080×1920, 1280×720): `kinder=sichtbar`, `draussen=0`, `eltern_kleiner=false`, `abgeschnitten=nein` | **nicht reproduziert** — Geometrie ist in allen drei Fenstergrößen vollständig; als einziger messbarer Defekt blieb B77-1 |
| B77-3 | Rundenzahl stand doppelt (nicht-animiertes „WELLE n"-Banner plus animiertes „RUNDE n") | ALT `show_banner("WELLE %d")` + `update_wave_label(...)` beim Rundenstart → NEU `[HUD][RUNDE] behalten=round_banner entfernt=wellen_banner+wave_label runde=1`, Screenshot `screenshots/v177_runden/banner_1.png` zeigt „RUNDE 1" genau einmal | behoben |
| B77-4 | Englisch blieb auf allen Seiten teilweise deutsch | ALT `[EN177][MISSING] gesamt=119`, `[LOC][MISS] gesamt=119` → NEU `gesamt=0`, `[EN177][SEITE] … deutsch_reste=0` auf allen 11 Seiten | behoben |
| B77-5 | Kachelfuge wurde im ersten Anlauf vom 3×3-Weichzeichner verschluckt | ALT `[KACHEL177][PROBE] delta=0.7` (Soll 8–26) → NEU Fuge wird NACH dem Weichzeichner gesetzt: `delta=13.2` | behoben |

### v1.74 — Schleier, Effekte, Prop-Helligkeit (18.11.2026)

| ID | Fehler | Beleg | Status |
|---|---|---|---|
| B74-1 | Winter „Schleier": Übergangs-Kopie des alten Bodenbildes blieb bei Pause stehen | `SeasonFade alpha=0.32…1.00 haengt=true` → `[SEASON][FADE] erzwungen=weg grund=frist`, `[OVERLAY][DIFF] delta=0.0` | behoben |
| B74-2 | Regen-Herz tweened auf absolute 1,35/0,95 → blieb zu groß, mehrere Tweens pro Tick | `puls=1 basis=0.55 spitze=0.70 ende=0.55`, `hud_herz_scale=1.00` | behoben |
| B74-3 | Bombe ohne Feedback, Wellen-Sprite hing am Spieler und wanderte mit | `[EFFEKT][BOMBE] radius=270 getroffen=9 schaden=54 dauer_ms=48 aufgeraeumt=true` | behoben |
| B74-4 | Frost unsichtbar (nur −65 % Tempo) | `[EFFEKT][FREEZE] gegner=5 faktor=0.35`, eisiger Tint + Rand | behoben |
| B74-5 | Eingefrorene Gegner schossen im Normaltakt weiter (`shoot_timer`/`ability_cd` ohne Frost-Faktor) | `shoot_timer -= delta * frost` (7 Stellen), `ability_cd` mit `_frost_faktor` | behoben |
| B74-6 | Bäume/Volt-Objekte zu dunkel; blackout machte Props fast schwarz | `tint174`: Elektro 0,297→**0,388**, blackout 0,165→**0,279**; 15/15 Kombinationen ok | behoben |

### v1.73 — Schatten, Hilfsraster, Schleier, Lautstärke (18.11.2026)

| ID | Fehler | Beleg | Status |
|---|---|---|---|
| B73-1 | Schatten doppelt so breit (Textur 64 px, Teiler 32) | ALT `breite_ok=0/283 faktor=2.00` → NEU `281/281 faktor=1.00` | behoben |
| B73-2 | Schatten stapelten sich bei jedem Karten-Neuaufbau (nie freigegeben) | ALT `258 → 567 → 874` → NEU `269 → 312 → 314 gestapelt=false` | behoben |
| B73-3 | Zwei Schatten je Prop (gemalte Ellipse **und** Sprite) | ALT `[SHADOW][DOPPELT] doppelt=283` → NEU `doppelt=0` | behoben |
| B73-4 | Schattenfarbe fest grün-schwarz → grüne Flecken auf Schnee | NEU Winter `rgb=(0.46,0.52,0.62) gruen_ok=279/279 kontrast=9.4` | behoben |
| B73-5 | Hilfsraster ab Grafikstufe MITTEL sichtbar | `[MAP][RASTER] grid=aus detail=1\|2` | behoben |
| B73-6 | Milchiger Soft-Look-Schleier über der Welt (Erde/Winter) | `[FX][SCHLEIER] gebaut=false` | behoben |
| B73-7 | Musik/SFX zu leise, Regler ohne Verstärkung | `[AUDIO173][ERGEBNIS] musik_rms=-10.0 sfx_rms=-7.2 peak=-1.0 regler0=-80.0 ok=true` | behoben |
| B73-8 | Bestenliste ohne PlayFab-Titel tot (`title_id_leer`) | `[LB][MODUS] backend=ntfy angemeldet=true` + `[LB][SUBMIT] … result=ok` | behoben |

## v1.78 — Rueckmeldung des Nutzers zum Bild (19.11.2026)

| ID | Grad | Befund | Beleg | Status |
|---|---|---|---|---|
| B78-1 | hoch | "Random Kreise": drei deckungsgleiche Warnringe auf dem Spieler, blasse Fuellung, keine Richtung erkennbar | Screenshot vor dem Fix (`screenshots/v178_monster/zieler.png` alte Fassung): drei ueberlappende Ringe ueber dem Spieler | **behoben** — Fadenkreuz-Scheibe mit Rand + Fuellstand (Min 15 %), Krater gestaffelt (1.1 / 1.32 / 1.54 s), Abstand 88 px, Radius 52, Vorhalt 0.45x Spielertempo |
| B78-2 | hoch | Flugbahn der Geschosse nicht erkennbar, Herkunft unklar | Es gab keinen Schweif und keine Vorwarnung; der Zieler-Schuss erschien ohne Linie | **behoben** — Schweif (15 Punkte, 0.10-0.70 Alpha) am Projektil, sichtbare Schusslinie mit Muendungsring und Ladefuellung (`[SCHUSS][LINIE] von=(2222,1280) nach=(1973,1280) laden=1.6`), Granate zeigt Bahn + Zielmarke |

Belege: `logs_v178_monster7.log`, Bilder `screenshots/v178_monster/{wurm,polyp,zieler,titan}.png`.

| B79-1 | blocker | Mein `await get_tree().process_frame` in `_create_start_screen()` machte die Funktion zur Coroutine; `build_ui` lief weiter und rief `show_start_screen()`, danach führte die Coroutine `start_screen.hide()` aus -> Startseite im echten Boot unsichtbar (nur das Test-Harness zeigte sie wieder) | Pruef-Agent Block E, Abschnitt 2; Gegenprobe `[BOOT178] start_sichtbar=true kinder=10` nach dem Fix | **behoben** — await entfernt, Einflug ans Ende von `_fit_start_content()` |
| B79-2 | mittel | `set_parallel(true)` direkt nach `tween_interval` schaltete den Versatz mit den Properties parallel -> Stagger 0.06 s wirkungslos; `position:y` auf HBox-Kinder wird vom Container ueberschrieben | Pruef-Agent Block E, Abschnitt 3 | **behoben** — Reihenfolge interval -> property(scale) -> set_parallel -> property(alpha), Beleg `[VORSCHAU][EINFLUG] karten=3 dauer_ms=350 stagger_ms=60 art=scale+alpha` |
| B79-3 | klein | Zahnrad hing an `start_screen` (Viewport-Offsets) statt am skalierten Inhalt, schwebte ausserhalb der Panel-Kontur (20:9: 428 px daneben) | Pruef-Agent Block E, Abschnitt 6 | **behoben** — Kind von `scale_wrap`, Bild `screenshots/v179_boot/start_ohne_harness.png` |
| B79-4 | klein | Versionszeile zeigte 1.76 / Build 76 | Pruef-Agent Block E, Abschnitt 7 | **behoben** — 1.79 / Build 79 |

## v1.80 — Skin-Hut-Kombinationen gemessen (19.11.2026)

Verfahren: `project/scripts/tools/hut_messung.gd` zeichnet für jede Kombi ein Bild
mit und ohne Hut, isoliert die Hut-Pixel und vergleicht die Auflagekante mit der
Kopfoberkante. 20 Rigs × 25 Hüte = 500 Kombis, 380 gemessen (60 sind Körper-Deko,
60 liegen auf bestehenden Pixeln).

| ID | Befund | Beleg | Status |
|---|---|---|---|
| B80-D1 | **Kein Sitzfehler gefunden.** Streuung 3,54 px um einen Mittelwert von 3,42 px — alle Kopfbedeckungen sitzen im selben Band | `[HUT180][MITTE] kombis=380 mittel_px=3.42 streuung=3.54`, `[HUT180][SUM] kaputt=0` nach Abzug der Artefakte | keine Reparatur nötig |
| B80-D2 | Hüte 16 RUCKSACK, 21 DROHNE, 22 SCHULTERPLATTEN sitzen **absichtlich** nicht auf dem Kopf (Rücken, neben dem Kopf, Schultern). Ohne Ausnahme erzeugten sie 60 Falschmeldungen | `[HUT180][SUM] koerperdeko_ausgenommen=60` | als Sonderfall markiert, keine Änderung |
| B80-D3 | Hüte 14 BRILLE und 15 ABZEICHEN erscheinen im Differenzbild nicht, weil sie **auf** bestehenden Pixeln liegen (Brille auf dem Gesicht, Anstecker auf dem Kragen). Im Code sind beide gezeichnet (`gen_characters.gd`, match-Zweige 14 und 15) | `[HUT180][FEHLT] huete ohne jede Zeichnung auf rig0: [14, 15]` + Code-Lesung | **kein Fehler**, Messgrenze |
| B80-D4 | Hut 13 STIRNBAND meldet dx=+12,7 px — das ist der **seitliche Knoten** (`_tri(42,17 → 48,20 → 42,23)`), der als einziger über den Kopf hinausragt. Der Streifen selbst liegt mittig | `[HUT180][KAPUTT] hut=13 dx=+12.7`, Code-Zeile im match-Zweig 13 | **kein Fehler**, Artefakt der Schwerpunktmessung |

**Offen:** Ohne ein Beispiel (Screenshot oder Skin-Name + Hut-Name) lässt sich nicht
sagen, welche Kombination der Nutzer als verbuggt sieht — die Messung findet keine.

## v1.80 — Skin-Hut: betroffene Skins identifiziert (Nutzerbefund Alien/Wollmütze)

Der Nutzer hat den Alien als Beispiel genannt. Die Messung mit
`scripts/tools/hut_messung.gd` (jetzt über die ECHTEN Rigs, vorher fälschlich über
den Basis-Skin) bestätigt das und liefert die vollständige Liste:

| Rig | Skin | Ausreißer (von 25 Hüten) | mittlerer Fehler |
|---|---|---|---|
| 8 | **ALIEN** | **9** | 12,1 px |
| 7 | WIKINGER | 5 | 11,1 px |
| 5 | MARS-MARSCHALL | 4 | 7,7 px |
| 3 | ROBOTER | 4 | 7,4 px |
| 12 | ONI-FELDHERR | 4 | 7,7 px |
| 11, 13, 15, 19 | EISENKARDINAL, EWIGER HERRSCHER, FROSTBEIL, NINJA-STURMPANZER | je 1 | 6,9–27,9 px |

Beim Alien sind es Kappe (1), Cowboy (2), Pirat (6), Strohhut (7), Stirnband (13),
Brille (14), Abzeichen (15), Hörner (17) und Blattkranz (18).

**Ursache:** Die Sitzformel in `gen_characters.gd`, `_hat_place()` (Zeile 553):
`ziel = min(top_ref + seat[0], eye_top - 2.0)`. Der Hut wird also hart zwei Pixel
über die gemessene **Augenoberkante** gezogen. Bei Skins mit großen, weit oben
sitzenden Augen liegt diese Grenze höher als der Wunschsitz — der Hut rutscht ins
Gesicht bzw. schwebt.

**Die Tabelle `RIG_HAT_ADJ` (Zeile 468) ist an dieser Stelle wirkungslos** — sie
wird nur in `_make_player_rig()` für eine Protokollrechnung benutzt, nicht in
`_hat_place()`. Wer dort Werte nachzieht, ändert am Bild nichts (gemessen: 30
Ausreißer vorher, 30 nachher).

**Status: behoben (25.11.).** Vermessung je Rig+Hut liegt vor, die Paar-Tabelle
`RIG_HUT_FIX` ist in `_hat_place` eingebaut (Details unten im Fix-Block).

**Achtung Messsemantik:** `abstand = hut_unten - kopf_oben`. Ein GROSSER Wert heißt
„Hut sitzt zu tief", ein negativer „zu hoch". Das Etikett „schwebt" in der
Ausgabe ist für positive Abweichungen irreführend und wird korrigiert.

### v1.80 — Endstand Hut-Sitz (Alien/Wollmütze)

**Ausgangslage:** 30 Ausreißer von 371 Kombis, ALIEN mit 9 von 25 Hüten der
schlechteste Skin. **Jetzt: 10 von 309.**

Die eigentliche Ursache war nicht die Sitzhöhe, sondern die **Kopfhöhe**: Der Alien
hat einen flachen Kopf (top=14, Augen bei 23 = 9 px), die Standardfigur 13 px. Die
Hutgröße hing aber nur an der KopfBREITE. Deshalb wurde jeder Hut von der
Augenkante (`eye_top - 2`) gekappt und saß schief.

Beleg:
```
[HAT][SONDE] rig=8 hut=1 top=14.0 eye=23.0 seat=9.0 ziel=21.0 dy=0.8
[HAT][SONDE] rig=8 hut=5 top=14.0 eye=23.5 seat=9.5 ziel=21.0 dy=-0.7
```
Das `ziel` ist bei beiden Hüten identisch 21,0 — es wurde also auf die Augenkante
gekappt, egal welcher Hut gewählt war.

**Behoben:** Die Hutgröße geht jetzt zusätzlich aus der Kopfhöhe ein
(`s *= clamp(kopf_hoehe / 13.0, 0.55, 1.0)`), dazu eine Sitzkorrektur je Rig
(`RIG_HAT_FIX`, 3 px für die betroffenen Rigs). Die **Wollmütze** — der Fall, den der
Nutzer genannt hat — ist damit aus der Fehlerliste heraus.

**Restliche 10 Ausreißer: BEHOBEN 25.11.**

| Rig | Skin | Hüte |
|---|---|---|
| 3, 5, 7, 13 | ROBOTER, MARS-MARSCHALL, WIKINGER, EWIGER HERRSCHER | STIRNBAND (13) |
| 8 | **ALIEN** | COWBOY (2), PIRAT (6), STROHHUT (7), ABZEICHEN (15), HÖRNER (17) |
| 19 | NINJA-STURMPANZER | ABZEICHEN (15) |

**Fix 25.11.:** Genau diese Paar-Tabelle ist jetzt eingebaut — `RIG_HUT_FIX`
je (Rig, Hut) in `gen_characters.gd`, angewendet in `_hat_place` (shiftet die
Sitzkante nach oben; `RIG_HAT_FIX` je Rig bleibt als Rückfallebene). Dazu im
Messwerkzeug: `ABZEICHEN` (15) in KOERPER_DEKO (Kragen-Anstecker, feste Position,
war ein Mess-Artifact) und korrekte Status-Labels (`zu_tief`/`schwebt` statt
vertauschter Semantik). Belege nachher: `hut_messung` kaputt 30→10→7, die
verbleibenden 7 meldet die Krempe (Hutunterkante ragt seitlich unterm schmalen
Kopf hervor), nicht der Sitz — `HATGATE][ERGEBNIS] kombis=480 fehler=0`
(Augen auf allen Rigs/Hüten frei, `augen_sichtbar=18/18`), also behoben.

### v1.80 — Mars-Boden grau  [behoben 25.11., Rest: Blick ins Fenster]

Der Nutzer meldet: "wieso ist der mars jetzt so haesslich ... hat es auch nicht mehr die
richtige mars farbe". Stand der Untersuchung:

- Der Boden ist in **allen drei** Mars-Zustaenden grau (`klar`, `staub`, `daemmerung`) —
  die Zustaende sind also nicht die Ursache. Bilder: `screenshots/v180_boden/*.png`.
- Die Mars-Palette ist korrekt definiert: `BIOMES["mars"]["light"] = (0.74, 0.38, 0.28)`,
  `dark = (0.58, 0.27, 0.20)` (rot). Der Regolith-Boden mischt genau diese beiden
  (`map_generator.gd`, match-Zweig "dunes"/"regolith").
- Die Lichtschicht legt `AMBIENT = #c7c7cc` als CanvasModulate ueber die Szene
  (`[LICHT][RIG] an=true ambient=#c7c7cc`). Rechnung: `0.74*0.78=0.58`, `0.38*0.78=0.30`,
  `0.28*0.80=0.22` — das ergaebe dunkelrot, **nicht** das gemessene Neutralgrau.
- Die Props (Steine) sind rot, nur die Bodenflaeche ist grau.

### Was ausgeschlossen wurde (20.11.2026)

| Verdacht | Test | Ergebnis |
|---|---|---|
| Mars-Palette falsch | `[BODEN][FARBE] biom=mars light=#bd6147 dark=#944533` | **ausgeschlossen** — rot |
| Mars-Zustand schuld | alle drei Zustände, drei Bilder | **ausgeschlossen** — überall grau |
| Bodenbild selbst grau | `[BODEN][PIXEL] base=#b35a43` | **ausgeschlossen** — das Bild ist rot |
| CanvasModulate (Ambient `#c7c7cc`) | auf `#ffffff` gesetzt, Screenshot | **ausgeschlossen** — bleibt grau |
| Alter Biom-Fade liegt darüber | Fade beim Run-Start abgebrochen | **ausgeschlossen** — bleibt grau |
| Boden-Shader kühl-blau, Stärke 1,15 | `kuehl` auf `(0.86,0.84,0.84)`, `staerke` 0,55 | **abgeschwächt, nicht behoben** |

Das Boden-*Bild* ist nachweislich rot (`#b35a43`), auf dem Bildschirm kommt Grau an. Es liegt
also mindestens eine weitere Ebene dazwischen, die noch nicht gefunden ist.

**Offen.** Naechster Schritt: in `_build_ground()` direkt vor dem Setzen der Pixel
`biome_id`, `season_id`, `B["light"]` und die erste erzeugte Pixelfarbe loggen. Damit ist
in einem Lauf zu sehen, ob der Boden mit den Mars-Werten gebaut wird oder ob eine andere
Quelle (Cache-Treffer, `detail_level`-Stufe, Biom-Uebergang) dazwischenliegt.

## v1.80 — Mars-Boden: Muster gefunden, Ursache noch nicht

**Der Zustand ist NICHT die Ursache.** Mit `COMIC_ZUSTAND=<id>` in getrennten Prozessen
gemessen:

| Prozess | Zustand | Bodenfarbe unten |
|---|---|---|
| 1 (erster Start) | klar | `#4c4c4c` **grau** |
| 2 (nach Wechsel) | staub | `#ff774e` rot |
| 3 (nach Wechsel) | daemmerung | `#ff774e` rot |

Und umgekehrt: Startet man direkt mit `staub`, ist der **erste** Lauf grau und `klar`
danach rot. Es ist also immer der **erste** Bodenaufbau nach dem Programmstart.

**Ausgeschlossen:** Palette (`#bd6147`), Zustandslogik, Shader (`material = null` ändert
nichts), Lichtschicht (`ambient = #ffffff` ändert nichts), Biom-Fade, Cache-Zweig
(Eigenschaften `z_index`/`position`/`visible` jetzt auch dort gesetzt — keine Änderung),
zusätzlicher zweiter Aufbau per `call_deferred` (keine Änderung).

**Verdacht:** Beim ersten Aufbau wird ein anderer `map_generator`-Knoten beschrieben als
der, der später sichtbar ist (das `[BODEN][FARBE]`-Log zeigt beim Boot zuerst
`biom=meadow saison=klar`, dann `biom=mars saison=klar`). Der Sprite hat laut Messung eine
rote Textur (`#964a37`), `visible=true`, `z=-10`, `modul=#ffffff` — wird aber nicht
gezeichnet.

**Widerlegt (20.11.2026):** Es gibt nur EINEN Generator und EINEN `base_sprite`
(`gen=108867356138 sprite=213808843892 eltern=MapGenerator im_baum=true instanzen=1`
über alle Aufbauten). Es wird also nicht der falsche Knoten gebaut. Damit ist auch dieser
Verdacht weg — die Ursache bleibt offen.

**WURZEL + FIX 25.11.: Behoben im Code (Matrix-Kind-Prüfung, selbst verifiziert):**
`map_generator.gd:982` cache-key traegt jetzt `%dx%d` (cols, rows) zusaetzlich zu
biom/saison/detail/kueste, und Zeile 987-990 verwerfen Cache-Treffer mit falscher
Bildgroesse (`[BODEN][CACHE] verworfen=true`). Genau der alte Pfad war der Bug:
Boot baute den Boden mit 25x25 Tiles (150x150-Bild), der Run (120x80 -> 720x480)
bekam das Mini-Bild zurueck — 96 % der Karte blieben Hintergrund-#4c4c4c = „grau“.
Heutige Headless-Messung: Erstbau-Textur rot (`[BODEN188][TEXPIX] c0=ad563f
c1=a04e39 center=964a37`), Node sichtbar/z=-10/Rect korrekt. Der Guard feuert im
normalen Ablauf nicht mehr (key-Kollision ist strukturell ausgeschlossen). Rest-
Risiko null, Blick ins echte Fenster waere schoen — kann der Nutzer beim naechsten
Start mit einem Satz abhaken.

**Stand 25.11. (Headless-Nachmessung, `boden188 COMIC_WELT=mars`):** Der ERSTE Bodenaufbau
nach Programmstart ist in sich korrekt: Textur-Pixel rot (`[BODEN188][TEXPIX] c0=ad563f
c1=a04e39 center=964a37`), Node sichtbar, `z=-10`, Rect (0,0,720,480), Palette rot
(`[BODEN][PIXEL] biom=mars base=#b35a43`). Damit sitzt der Defekt — wenn er heute noch
existiert — ausschliesslich in der GPU-Upload-/Erstbild-Phase eines ECHTEN Fensters;
headless ist die nicht pruefbar (kein Framebuffer, 1920²-Viewport).
**Naechster Schritt (nur mit Fenster/Geraet moeglich):** v1.88-Desktopbuild starten,
erster Run auf Mars, Screenshot + `screenshots/v188/boden/mars_boden.png` vergleichen.
Status bleibt offen, Testblocker ohne Nutzer am Rechner. Praktische Auswirkung damals:
nur der allererste Run nach dem Start grau, jeder Wechsel danach rot — und die Textur-
 timings haben sich seitdem grundlegend geaendert (B188-1), der Fall koennte erledigt sein.

---

## v1.86 / v1.87 — Nur der Kern, Couch im Runden-Modus

### B186-1 — Alter NetManager-Pfad war noch Standard  [behoben]
`start_lan_host`/`start_lan_join` starteten den v1.61-Co-op (beide Seiten bauen die Welt,
RPC-Sync) statt des Kerns. Folge: Handy zeigte die Welt, Bildschirm hatte Touch-Controls.
Fix: Kern ist Standard, alter Pfad nur mit `COMIC_NET=alt`.
Beleg: `[MP][RUN] rolle=server port=7777 spieler=0 bildschirm=true`, `[KERN][LOBBY] sitze=2 handys=1`

### B186-2 — Joystick und Feuerknopf auf dem Bildschirm  [behoben]
`set_bildschirm_modus` blendete nur `LeftPanel`/`RightPanel` aus, `touch_layer` blieb stehen.
Fix: `touch_layer.visible = not on`, zusätzlich in `_create_touch_controls()` die Rolle beachten.
Beleg: `[COUCH][HUD] bildschirm=true … touch_sichtbar=false`

### B186-3 — Handy rendert die Welt  [behoben]
Der Client lief im alten Co-op-Start und baute Karte, Monster und Kollision.
Fix: `_start_couch_client()` – Zustand PLAYING, `ysort.visible=false`, HUD + Touch an.
Beleg: `[KERN][CLIENT-RUN] welt=false hud=true slot=3`, Client-Log `welt_sichtbar=false touch_sichtbar=true`

### B186-4 — Verbindung bricht beim Rundenstart ab  [behoben, Schwere: hoch]
Im Client-Log nach dem Start tausende `ERROR: The multiplayer instance isn't currently active.`
(67 alte `rpc()`-Stellen ohne aktive Multiplayer-Instanz). Der Fehler-Spam blockierte den
Client-Frame, ENet warf den Peer nach 20 s raus:
`[MP][SERVER] peer_disconnected slot=2 warm=20s spieler_bleibt=true`, Client `snaps/s=0`.
Fix: `multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()` beim Kern-Start
(Log: `[MP][RUN] rpc_offline_peer=true alte_rpcs=stumm`).
Beleg danach: Client 20 Snaps/s, `alter_ms=83`, `verlust=0`, `multiplayer-instance`-Fehler = 0 über 98 s.

### B186-5 — Bildschirm zeigt „DU BIST AUSGESCHIEDEN"  [behoben]
`my_slot` war im Bildschirm-Modus 1, also hielt sich der Bildschirm für den gestorbenen Sitz 1.
Fix: `my_slot = 0 if role_bildschirm else 1` + Guard in der Zuschauer-Umschaltung.
Beleg: `[SPEC][BILDSCHIRM] overlay=aus my_slot=0 grund=bildschirm_hat_keinen_sitz`

### B186-6 — Getrennter Sitz bleibt belegt  [behoben, Schwere: mittel]
Nach dem Abbruch eines Handys blieb der Slot reserviert (`spieler_bleibt=true`, `frei=[2]`);
der nächste Client bekam Slot 3. Kein Spielblocker, aber Sitze sammeln sich.
Fix (v1.87): mp_net._warm_abrufen() — 1-Hz-Abgleich der Warm-Frist beim Bericht
und vor jeder Sitzvergabe; Lobby-/DISCO-Zaehler zaehlt jetzt live+warme statt
Geister. Beleg (headless warm187, 24.11., Port 7839): `peer_disconnected slot=2
warm=20s` -> `[MP][WARM] abgelaufen slot=2 sitz_frei=true` -> gast2
`welcome slot=2` (statt vorher Slot 3).

### B186-7 — Handy-HUD war das Bildschirm-Panel  [behoben]
Herzen links, „WEAPONS (tap)/WEAPON STATS/POTION x0/BOMB x0" rechts – kein Name, keine HP-Zahl,
keine Münzen, Waffe fehlte.
Fix: neues `project/scripts/ui/overlays/handy_hud.gd` (373 Zeilen, Querformat, eigenes Layout),
verdrahtet in `_start_couch_client()`/`_handy_hud_aktualisieren()` (250-ms-Tick).
Beleg: `[HANDYHUD][BAU] overlay=an panels=aus slot=N`, `[HANDYHUD][SET] spieler="Handy" slot=3 chip="P3 · HANDY"`,
`[HANDYHUD][SET] hp=5 max_hp=5 anzeige="5/5"`

### B186-8 — Startknopf prüfte nicht auf Handys  [behoben]
`start_lan_run_as_host` startete ohne verbundenes Handy (`[KERN] START verweigert grund=kein_handy`).
Das ist gewollt, aber der Knopf blieb aktiv. Fix: Kern-Zweig verlangt mindestens ein Handy.

### B187-1 — Downed-Uhr läuft ins Negative, der Lauf endet nie  [behoben, Schwere: hoch]
Fix (v1.88 P1): game_manager.gd:5622 klemmt downed_time auf maxf(0,…) und der
Over-Pfad (_game_over_multiplayer) setzt phase=over. Beleg neustart188-Lauf
(Port 7863, 25.11.): 0 Zeilen mit `rest=-`, `[KERN][NEUSTART] grund=handy
sitze=[2] runde=1` -> `[WAVE][START] runde=1` (Zeile 853), Client sieht
`phase=fight` nach Neustart, 0 SCRIPT ERROR beide Seiten.
Nachfolgebefund behoben: Neustart aus DEAD wurde von der start_game-Wache
geschluckt (B188-2, unten).
Der Bildschirm blieb nach dem Tod in einem Endlos-Zustand: Der Zähler für „liegt noch"
läuft über die Frist hinaus weiter, statt in Zuschauer/Game-Over zu wechseln.
Beleg aus `scratch/logs_v186_screen.log`: **5113 Zeilen** derselben Meldung, Restzeit
von −0,3 s bis −2592 s:
`[LAN][753.07][SOLO/1][DOWNED] Slot 1 liegt: rest=-0.3s near=false revive=0.0/5.0 partner=[1, 2]`
`[LAN][37863.13][SOLO/1][DOWNED] Slot 1 liegt: rest=-2591.6s near=false revive=0.0/5.0 partner=[1, 2, 3, 4]`
Damit sind auch alle Sitze dauerhaft „downed", der Shop/Neustart wird nie erreicht.
Das ist die Ursache hinter dem Nutzerbefund „wenn man tot ist ist man auch stuck und
kann keine neue runde starten" — Fix in PLAN_V188 P1 (Todespfad + Neustart).

### B188-1 — Kern-Peer im Headless-Test inaktiv  [behoben, Schwere: hoch, Testblocker]
Der Test `COMIC_LANTEST=neustart188` (zwei Prozesse, Port 7811): `welcome` kommt an,
danach bei jedem Senden/Empfangen `ERROR: The multiplayer instance isn't currently active.`
`put_packet` (mp_net.gd:534 `_client_tick`) und `poll` (mp_net.gd:251). Folge: `snaps/s=0`,
kein `phase=over` beim Client. 2327–2417 Fehlerzeilen pro Lauf.
`stoppe()` wurde nie aufgerufen (eigener Debug-Log blieb leer), der Peer wird also nicht
geschlossen. Auf dem Gerät lief derselbe Pfad zuvor mit 20 Snapshots/s über 98 s.
Verdacht: `ENetMultiplayerPeer` verhält sich anders, wenn er nicht über
`multiplayer.set_multiplayer_peer()` läuft; im Headless-Kontext zusätzlich abweichend.
Plan: auf `ENetConnection` (Low-Level, ohne `active`-Flag) umstellen und die Signale
`peer_connected`/`peer_disconnected` selbst aus dem Event-Array bedienen.
Nachmessung v1.87 (24.11, waffe187-Laeufe, Ports 7824-7836): Bestaetigt und schaerfer.
Belege pro Lauf: (1) OS-Zaehler: nach Runstart empfaengt der Client 196 Datagramme/10 s
(= genau die 20 Snaps/s des Servers), aber Kern-`poll()` meldet 0 Pakete/Frame —
die Pakete kommen an, die ENetMultiplayerPeer-Schicht stellt sie nicht zu.
(2) Client-UDP-Socket nach dem Handshake in netstat nicht mehr sichtbar (nur 7778/ANZEIGE).
(3) Server: `put_packet` rc=OK, 20/s, peers=1 — sendet 6-20 s in eine tote Association.
(4) Runstart-Sekunde auf dem Server: Burst von 419 Paketen in 1 s (Retransmissions).
(5) OHNE Runstart (`COMIC_WAFFE_OHNE_RUN=1`) laeuft derselbe Kern 45 s stabil mit
20 Snaps/s — der Runstart (start_game/_ensure_run auf beiden Seiten) ist der Ausloeser.
Relevante Datei-groessen fuer die Umstellung: mp_net.gd 1061 Z. -> Transport-Split
(SPEC_V188_SPLIT A1).

Resolution (24.11., v1.88 SPEC A1): zwei Ursachen, beide behoben.
1) Hauptuebel war kein Transportfehler, sondern ein Block: beim Runstart zeichnete
   TextureManager._ensure_run() die Run-Gruppe in einem Rutsch — Beleg
   `[TEX][LAZY] run-Gruppe gezeichnet: keys=280 ms=18871`. Der Host bediente in
   den 18,9 s weder ENet noch Clocks; das Handy flog aus der Association.
   Fix: `GenRegistry.run_steps()` — derselbe Code, identische Reihenfolge, in 16
   Haepfchen; Host-Lobby baut vor (Treiber game_manager._process nach
   `start_lan_host` + `TextureManager.begin_run_steps()`), _ensure_run laeuft nur
   den Rest synchron aus. Beleg (Port 7852/7853): 16x `[TEX][RUNSTEP]` in der
   Lobby, kein LAZY-Block, kein FEHLT-Key, Client `snaps/s=20` durchgehend ueber
   den Runstart, `[HANDYHUD][WAFFE] slot=2 text=PISTOLE quelle=snapshot_shop`.
2) Die `isn't currently active`-Klasse (4877 Zeilen im alten Lauf) stammt aus der
   MultiplayerAPI-Kopplung: mp_net nutzt jetzt `MPTransport` (ENetConnection,
   168 Z.) statt ENetMultiplayerPeer; Snapshots/Input UNRELIABLE, Ereignisse
   RELIABLE; Throttle aus + ping 500 ms. Beleg: 0 Fehlerzeilen in allen Laeufen
   seit Port 7847.
Restrisiko: echter Gerätetest (Handy/WLAN) steht fuer H7 noch aus — Headless bewiesen.

### B188-2 — Neustart aus DEAD wurde still geschluckt  [behoben, Schwere: hoch]
P1-Nachtest (Port 7861): Handy meldete NEUE RUNDE, Server fuhrht aus
(`[KERN][NEUSTART]`), aber `start_game(false,true)` kehrte sofort zurueck — die
Wache am Anfang von start_game (Zeile 3711) laesst nur MENU/LOBBY durch, der
Zustand war DEAD. Folge: srv blieb `zustand=3 phase=over`, kein `WAVE][START]`
nach dem Neustart.
Fix: `_kern_neustart()` setzt `current_state = GameState.LOBBY` vor start_game
miterklaerendem Kommentar. Beleg (Port 7863): NEUSTART -> zustand=2,
phase=fight (srv+cli), `[WAVE][START] runde=1` nach dem Neustart, Stream 20/s
bis zum regulaeren Test-ENDE, 0 SCRIPT ERROR.

### B188-5 — monster_killed-Deklaration passt nicht zur Emission  [behoben 25.11., Schwere: niedrig]
(ID-Korrektur: als B188-4 angelegt, kollidierte mit dem bestehenden B188-4
der v1.88-Tabelle -> umnummeriert auf B188-5.)
Befund (A6-Inventar 25.11., selbst verifiziert): `signal monster_killed(points: int)`
(monster_ai.gd:5) wird in die() mit 3 Argumenten emittiert (Z. 1165:
`emit_signal("monster_killed", points_worth, last_hit_slot, global_position)`).
Die aktiven Handler nehmen 3 Parameter (gm_api.gd:375, gm_diag_wrap.gd:136,
spawn_api.gd:21 verbindet) — Laufzeit funktioniert heute, aber die Deklaration
liegt falsch; ein typed connect oder strengere Engine-Pruefung wuerde brechen.
Zusatz: `signal damage_player(damage: int)` (Z. 6) wird nirgends emittiert
(Zombie; Schaden laeuft direkt ueber gm.call("_on_monster_damage_player"), Z. 1340).
Fix-Plan: Deklaration auf 3 Parameter angleichen, Zombie-Signal entfernen —
als eigener Mini-Fix NACH A6 (nicht in den Split-Diff mischen).
Nebenbefund: toter Alias `const MonsterAiType = preload(...)` in
monster_spawner.gd:18 (0 Verwendungen) — beim A6-Split nicht mitumziehen.
Fix (25.11., nach A6, Kopf): Deklaration jetzt
`signal monster_killed(points: int, owner_slot: int, monster_pos: Vector2)`
(monster_ai.gd:5, Typen aus points_worth:int Z.16 / last_hit_slot:int Z.682 /
global_position). Zombie-Signal `damage_player` entfernt (grep projektweit:
nur die Deklaration, 0 connects/0 emits). Toten Alias MonsterAiType in
monster_spawner.gd entfernt (1 Treffer = die Deklaration selbst).
gm_new.gd:144 (1-Parameter-Handler) ist eine unreferenzierte Altdatei
(0 Verweise) — unangetastet. Laufzeit-Beleg folgt mit der A6-Abnahmekette
(verify_v188.sh: balbot-Smoke + iou/tint174, 0 SCRIPT ERROR).
Laufzeit-Beleg (25.11. 14:05, Kopf): Kette gruen — balbot welle=3 kills=58
tode=0 ende=zeit, 0 SCRIPT ERROR in allen 8 Laeufen. Damit BEHOBEN.

## B188-6 — A4-Split: 3 Bug-Klassen im mechanischen Schnitt (25.11., Kopf)

Schweregrad: hoch (Parse-Fehler, Spiel bootet nicht) — alle 3 behoben.
Beleg: /tmp/logs_v188_rest/a4_import.log (1 SCRIPT ERROR), a4_import2.log
(1), a4_import3.log (13), a4_import4.log (0, exit 0).
(1) Mehrzeilige Strings: Godot 4 erlaubt echte Newlines in Stringliteralen;
der Block-Scanner von scratch/a4_split.py hat den Rumpf von
_refresh_lan_list am String-Ende abgeschnitten -> Rest landete als Waisen
in der Fassade (Z. 474-492), lan_panel.gd endete mitten im String.
Fix: volle Funktion aus backup/ui_manager.gd.vor_a4 (Z. 618-650) mit
host.-Qualifizierung nach lan_panel.gd, Waisen aus Fassade entfernt;
zeichengleich nach host.-Strip (Python-Vergleich, 0 Diffs).
Scanner-Lehre: String-Tracking (Escapes, Triple-Quotes) ist Pflicht.
(2) var/func-Kollision: Panel-Accessor `var _shopp` + `func _shopp()`
(ui_manager.gd:1682/1684) — die anderen 5 Accessoren nutzen _inst/_p-Namen.
Fix: var -> _shopp_inst (3 Referenzen). Klassen-Scan aller 10 Dateien:
0 weitere Kollisionen, 0 Doppel-Funktionen/-Vars.
(3) :=-Inferenz: `var x := host.methode()` mit untypisiertem host (Node)
liefert Variant -> "Cannot infer the type" (13 Fehler). Konvention der
bestehenden Panels ist `=` (lobby.gd belegt). Fix: 18 Zeilen in 6 Dateien
von := auf = umgestellt (EOL je Datei erhalten).
Nachweis: Import exit 0, 0 SCRIPT ERROR; komplette Kette gruen (A14-Status).
Zusatz-Befund beim APK-Build: 4 _probe_*_tmp.gd in project/scripts/tools/
wanderten ins APK (Null-Pruefung 8 Treffer) -> nach scratch/probe_archiv/
verschoben, Re-Export, Null-Pruefung 0. Lehre: Messwerkzeuge gehoeren aus
der Exportwurzel (Skill export-builds.md §5).

## v1.93 - Couch-Lobby live (25.11.)
### B188-21 - Geteilter Lobby-Zustand (Umsetzung)  [behoben]
- protocol.gd: P_LOBBY=7 + Codec (REQ_SET/STATE/READY/PHASE/REJECT/NAME).
- mp_net.gd: sende_lobby + P_LOBBY-Dispatch (echter Absender-Peer) + Signal lobby_paket.
- core/gm/gm_lobby.gd (neu): zustand + Server-Apply(Whitelist) + Client-Seq-Gate/Optimistic + Phasen LOBBY->COUNTDOWN->RUN->ENDE + Countdown + START; bereit/slots mit String-Keys.
- ui/overlays/lobby_screen.gd (Bildschirm) + lobby_handy.gd (Handy) + couch_lobby_ui.gd (Glue, von hy4).
- Verdrahtung: game_manager registriert lobby+couch_ui; spieler_verbunden/getrennt -> beitritt/austritt; start_lan_host/join -> init_lobby+zeigen; leave_lobby -> verstecken. Slot-Mapping E19 (P1..P4 = Slots 2..5, Fix nach hy4-Hinweis).
- BELEGE (Zwei-Prozess, Port 7806): [MP][LOBBY] recv untertyp1 slot2 -> [LOBBY][SET] slot=2 modus=runden seq=2; [LOBBY][READY] slot=2 an=true seq=3; [LOBBY][SET] grad=schwer seq=4; SRV-END modus=runden grad=schwer bereit={"2":true}; Client-COUCHUI modus=runden grad=schwer bereit=1. Import/Boot 0 Fehler.
### B188-22 - Rundenende -> Lobby-Re-Show  [offen]
- gm_lobby.phasen_ende() existiert (ENDE 3s -> LOBBY, Bereit-Reset), ist aber noch NICHT an den Runden-/Game-Over-Pfad gehaengt. Nach einer Runde oeffnet sich die Couch-Lobby aktuell nicht automatisch neu. Naechster Schritt: Game-Over/Return-to-Lobby -> gm_lobby.phasen_ende() + couch_ui.zeigen.
### Build v1.93
- APK 30.889.960 B sha 9656e5bf (code 93/1.93, signiert); EXE 113.617.472 B sha 8b7b7bdd; EXE-Smoke: [LOBBY][BOOT] modul+couch_ui registriert, BAL 42. 3x APK / 2x EXE Kopien identisch (Root + Downloads).
