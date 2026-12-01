# Changelog
## v1.96 (01.12.2026) — Couch-Session-Fixes, Galerie, aufgeräumtes Repo

*Hinweis: 1.88–1.95 sind nicht einzeln nachgetragen; die Arbeit daran steht in
`CHANGELOG`-Lücken bzw. in den Gate-/Handover-Dokumenten.*

- Fix: **Doppel-Spawn im Mehrspieler.** `_spawn_slot_player()` ist jetzt
  idempotent (drei Pfade riefen es für denselben Slot auf) — die sichtbare Figur
  blieb vorher stehen, während ein unsichtbarer Schütze von der Kartenmitte
  feuerte. Beleg: `[COOP][SPAWN] slot=2 idempotent=true figuren=1`.
- Fix: **Monster schieben die Figur nicht mehr an den Kartenrand.** `sim.gd`
  trennt `spawn_ausweichen()` (einmalig beim Anlegen) von `monster_ausweichen()`
  (Tick: blockieren wie eine Wand, zustandslos, Server und Client identisch).
  Vorher Random-Walk über die Karte, Steuerung wirkungslos.
  Beleg: `[PROBE][B196-3] drift7=176.83 -> 0.00 px / 60 ticks`.
- Fix: **Solo-Couch ohne Tod-/Neustart-Loop.** Kein OVER mehr bei einem Sitz,
  die Overkarte setzt `mouse_filter` im Fight zurück. Lokal belegt, am Gerät
  noch nicht abgenommen.
- Neu: **Touch-Emulation der Maus** (`pointing/emulate_touch_from_mouse`) — ein
  Desktop-Couch-Client konnte über den `TouchScreenButton` nie feuern.
- Fix: **`verify.sh` wertet Proben als Gate** — `PROBE_FAIL > 0` beendet mit
  Exit 1, statt „Import 0 Fehler“ als grün zu melden.
- Neu: **Diag-Modus `shots196`** (13 Galerie-Bilder, 1920×1080, echtes Fenster)
  und **`slotrtp`** (RTP-Messung). Gemessen: RTP 90,17 %, Gewinn in 21,11 % der
  Spins über 200.000 Spins à 100 Gold.
- Neu: **README auf 1.96** — zwei statt drei Spielmodi (Wellen+Shop gibt es seit
  v1.63 nicht mehr), Stufen heißen Leicht/Normal/Schwer/Hart, komplette neue
  Bilderserie in `screenshots/`.
- Aufgeräumt: **Repo enthält nur noch Spielinhalte.** 67 MB Arbeitsmaterial
  (Alt-APK, alte Screenshots, Pläne, Gate-Berichte) sind raus, `.gitignore`
  hält die Pfade draußen.

## v1.87 (24.11.2026) — Controller-HUD auf dem Handy

- Neu: **Handy-HUD als eigener Overlay-Layer** (`scripts/ui/hud_gd.gd` rollen=getaet):
  Name links oben (Sitzfarbe), darunter HP-Herzen, rechts oben Punkte/Münzen mit
  Kopf-Zeile „Werte", unten links Platz für die Waffe. Alles aus dem Server-Snapshot,
  Tick alle 250 ms. Beleg: `[HANDYHUD][BAU] overlay=an panels=aus slot=4`,
  Screenshot `screenshots/v186_geraet/12_kopfleiste.png`.
- Neu: **Waffenname im Handy-HUD** (Restpunkt 1). Der Server schreibt je Sitz die
  Waffe in den Snapshot-Shop (`_mp_sitz_waffe_id` → `get_weapon_key()`), das HUD
  liest `zustand.shop[slot].waffe`. Beleg: `[MP][SHOP][SERVER] … waffe=weapon_pistol`
  und `[HANDYHUD][WAFFE] slot=2 text=PISTOLE quelle=snapshot_shop`.
- Fix: **B186-6 — getrennte Sitze blieben belegt.** Warm-Slots laufen jetzt aktiv ab
  (`_warm_abrufen()`, 1 Hz), Lobby- und Discovery-Zähler rechnen live+warm statt
  Geister-Sitze. Beleg: `[MP][WARM] abgelaufen slot=2 sitz_frei=true` → zweiter Gast
  erhält wieder `welcome slot=2`.
- Fix: **Bildschirm bleibt Schirm.** Kein Zuschauer-Overlay, kein zweites Steuerkreuz
  auf dem Monitor (`my_slot`-Guard, `[SPEC][BILDSCHIRM] overlay=aus`).

## v1.86 (23./24.11.2026) — Couch-Gegensteuer: Handy als Voll-Controller

- Neu: **Voll-Modus für alle Sitze.** Jedes Handy steuert seine eigene Figur auf dem
  Bildschirm; Sitz 1 (Bildschirm) bleibt wie bisher. Netzwerk: Hello/Welcome mit
  Token-Wiederaufnahme, 20-Hz-Snapshots, Eingaben mit Zählersprung, Abschiedspaket.
  Beleg: `[MP][SERVER] welcome slot=2`, `[MP][CLIENT] t=N snaps/s=20 … verlust=0`.
- Neu: **Lobby auf dem Handy** (`scripts/ui/handys/handy_lobby.gd`) mit Geraeteliste
  statt IP-Tippen: Host broadcasts alle 1,5 s Name/Port/Sitze per UDP
  (`[DISCO][SENDEN] port=7777 host=… sitze=…`), das Handy sammelt und zeigt
  „WER SPIELT?". Kein Spiel sichtbar, bis der Run startet.
- Neu: **Wiederverbinden nach Abbruch** — gleiches Token auf der SD-Karte, der
  Bildschirm übernimmt den Sitz (`willkommen zurueck, slot=N`), bis 20 s warm.
- Fix: **Firewall-Falle aus v1.86-Blocker** — LAN-Profil-Regel für Godot
  („Godot LAN alle Profile") gesetzt; Host und Handy finden sich im WLAN.
- Fix: **Trenne-Knopf** sendet Bye und der Bildschirm setzt den Sitz auf wartend,
  statt ihn als Geisterspieler hängen zu lassen.

## v1.85 (23.11.2026) — Couch im Runden-Modus, Münzen im Endlos-Modus

- Neu: **Couch-Betrieb läuft im Runden-Modus.** Nach jeder Runde öffnet der Bildschirm
  die Shop-Phase für alle Sitze, die Handys kaufen auf ihrem Gerät, „WEITER" startet
  die nächste Runde — **erst wenn alle Sitze fertig sind** (ein getrenntes Handy zählt
  als fertig). Beleg: `[MP][WEITER] slot=2 … offen=[1]` → `[MP][WEITER] slot=1 …
  offen=[]` → `[WAVE][START] runde=2`.
- Neu: **Eine Kauf-Logik für Bildschirm und Handy** (`scripts/core/rounds_shop.gd`).
  `wave_shop.gd` (Panel) und `game_manager.mp_kauf` (Handy) rufen beide
  `kauf_fuer_sitz(slot, kind, id, rar, rabatt)`: Preis, Grenzen, Deckung aus der Kasse
  des Sitzes, Effekt an der Figur des Sitzes. Beleg: `[RSHOP][KAUF] slot=1 kind=artikel
  id=herz preis=90 … ok=true muenzen=410`.
- Neu: **Münzen im Endlos-Modus.** Kills zahlen auf das Lauf-Konto
  (`punkte * 0.05 * Schwierigkeitsfaktor`, kein Wellenfaktor). Damit sind die
  Karten-Shops (Sondenstation, Rover-Wrack, Mars-Lager) bezahlbar statt toter Code.
  Beleg: `[ECO][MUENZ] quelle=kill … muenzen=+2`, `[E2][KAUF] ok=true preis=12`.
- Neu: **Wellenbilanz im Log**: `[ECO][BILANZ] welle=N muenzen_welle=… billigster=…
  bezahlbar=true` — zeigt pro Welle, ob der Automat erreichbar ist.
- Entfernt: **Wellen-Modus komplett** aus dem Leaderboard. Modus-Achse nur noch
  ENDLOS/RUNDEN (Client und `tools/lb_server.py`), `mode_name()` kennt kein WELLEN
  mehr, alte lokale Bestwerte/Zeilen und Server-Zeilen werden beim Laden gelöscht
  (`[LB][MIGR] wellen_ignoriert=…`, `[LB-SRV][MIGR] wellen_entfernt=…`).
  Ladebildschirm- und Info-Texte ohne Wellen-Modus.
- Fix: **Endlos-Modus hatte keine Münzen** — `coins` wurde nur im Runden-Modus erhöht,
  `buy_mobile()` konnte deshalb nie etwas verkaufen (BUGLISTE B185-1).

## v1.84 (in Arbeit, 23.11.2026) — Handy-Shop (jeder kauft auf seinem Gerät)

- Neu: **Handy-Shop im Querformat** (`scripts/ui/overlays/handy_shop.gd`). Eigenes
  Overlay, deckend, drei Karten nebeneinander (Icon, Name, Preis), Kopfzeile mit
  Titel/Münzen/Käufen, „WEITER" unten. Gespeist aus dem Snapshot, kein Weltbild
  dahinter. Bild `screenshots/v184/shop_handy_quer.png`.
- Neu: **Angebote je Sitz im Snapshot** — `shop[slot] = {offen, angebote, muenzen, kaeufe}`,
  Angebots-Tupel `[id, preis, rabatt, gekauft]`. Bildschirm und Handy lesen dieselbe
  Quelle (`game_manager.mp_shop_daten`). Beleg: `[MP][SHOP] slot=2 angebote=3
  muenzen=500 offen=true kaeufe=3 ids=["weapon_shotgun:140", "revive:220", "bombe:55"]`.
- Neu: **Kauf pro Sitz** (`mp_kauf`, Ereignis `MP_EV_KAUF` = 13). Der Bildschirm prüft
  Phase, Belegung und Deckung **des Sitzes**, zieht von dessen Kasse ab und wendet den
  Effekt auf dessen Figur an. „WEITER" (`MP_EV_WEITER` = 14) startet die nächste Runde.
- Neu: **Drei Karten je Runde** aus dem Runden-Shop-Katalog (Waffe, Leben, Trank);
  das Tagesangebot trägt 25 % Rabatt. Wellen-Shop (toter Pfad seit v1.63) bleibt
  versorgt, ist aber nicht mehr die Quelle.
- Neu: **Eigene Kasse je Sitz im Runden-Modus.** Kill-Münzen gehen an den Schützen
  (`slot_coins[owner_slot]`), der Rundenbonus bleibt beim Bildschirm.
- Fix: **Im Handy-Shop wird nicht mehr global pausiert** (`get_tree().paused` bleibt
  aus, Shop-Uhr und Welt laufen weiter). Der einkaufende Sitz steht still und ist
  unverwundbar (`is_protected`). Beleg: `[SHOP][PAUSE] global=false … wellenuhr=weiter`,
  `[SHOP184][SCHUTZ] treffer_versuche=20 … unverwandbar=true`.
- Fix: **Ereignis-Echo buchte fremde Käufe mit.** Der Kern verteilt Ereignisse an alle
  Handys; dort wurde der Kauf ein zweites Mal ausgeführt. Jetzt führt nur der
  Bildschirm aus.
- Fix: **Angezeigter Shop-Preis war kleiner als der abgebuchte** (Karte rechnete nur
  `basis * kartenfaktor`, abgebucht wurde zusätzlich der Wellenfaktor). Karte und
  Abbuchung nutzen jetzt beide `game_manager.shop_price`.
- Fix: **`gold_plus` schrieb immer auf den Host-Sitz** — im Handy-Shop wäre das Gold
  beim falschen Spieler gelandet. Jetzt Ziel-Sitz als Parameter.
- Fix: **Der Handy-Client zeigte das große Bildschirm-Panel** (`show_shop`) statt
  seines eigenen Overlays; im MP-Modus bleibt es aus.
- Neu (Teil von S6): **Spieler-Leben im Snapshot** — die Figur des Handy-Sitzes
  meldet ihr echtes Leben, das Handy zeigt denselben Wert
  (`[MP][HP] slot=2 leben=2 quelle=bildschirm`).

## v1.83 (in Arbeit, 23.11.2026) — Couch-/Bildschirm-Modus

- Neu: **Rollen-Screen vor dem Menü** („WER SPIELT?"). Zwei gezeichnete Karten,
  SPIELER und BILDSCHIRM, Auswahl wird in `user://role.cfg` gespeichert.
  Bild `screenshots/v183_couch/rollen_screen.png`.
- Neu: **Bildschirm-Rolle.** Ein Tablet/TV simuliert und rendert die Welt, hat aber
  keinen lokalen Spieler: Slot 1 fällt weg, die Kamera folgt dem ersten verbundenen
  Handy, Lebens-/Waffen-HUD sind aus. Beleg `[COUCH183] rolle=bildschirm spieler=0`,
  `[COUCH][KAMERA] quelle=slot_2`.
- Neu: **Lobby im Bildschirm-Modus.** Der Host startet automatisch, listet nur die
  Handys, START ist erst ab einem verbundenen Controller aktiv.
- Fix: **start_game ohne lokalen Spieler** (alle Spieler-HUD-Aufrufe mit Guard), sonst
  brach der Run mit „Cannot call method 'call' on a null value" ab.
- Fix: **NetManager pollt auch im pausierten Baum** (`PROCESS_MODE_ALWAYS`) — Vorsorge
  für den alten P1-Abbruch beim Karten-Empfang (Ursache weiterhin nicht bewiesen).
- Doku: `SPEC_V183.md`, Design `scratch/couch_ui_v183.md`.

### Mehrspieler-Kern neu (SPEC_MP_V183, A1–A7 grün)

- Neu: `scripts/net/mp/` — `protocol.gd` (INPUT 60 Hz, SNAP 20 Hz + Zustandsfelder,
  HELLO/WELCOME/BYE/EVENT), `sim.gd` (eine Bewegungsregel mit Kollision, bitgleich
  auf Server und Handy), `map_kollision.gd` (Karte → Zahlenliste), `mp_net.gd`
  (Server/Client mit Prädiktion, Abgleich, Interpolation, Reconnect).
- Gemessen: 4 Handys → 20 Snapshots/s, 2,15 kB/s, Prädiktionsfehler 1,3–10,9 mm,
  0 Verlust, 0 SCRIPT ERROR.
- Echte Spielfigur folgt dem Kern: `abweichung=0.000px` über 5 s, `figur_gesteuert=true`
  (Messmodus `COMIC_LANTEST=mpfigur183`).
- Zustand im Snapshot statt eigener Nachrichten: `felder={"boss":0,"gold":36844,
  "pause":0,"shop":0,"welle":0}` kommt beim Handy an.
- Ereignisse in beide Richtungen, Reconnect behält den Slot
  (`slot_vorher=2 slot_nachher=2`), ein abgehendes Handy pausiert das Spiel nicht
  (`spieler_bleibt=true`).
- Opt-in: `COMIC_MP=1` schaltet den neuen Kern ein; Standard bleibt der alte Pfad,
  bis Monster und Shop über den Snapshot laufen.

### Korrigierte Bewegung (v1.83.1)

- Fix: `sim.gd` rechnete mit **220 px/s** und ohne `speed_mult`, `slow` und
  Mars-`drift` — die Figur wäre im neuen Kern schneller gelaufen als im Spiel.
  Jetzt exakt die Regel aus `player_controller` (160 px/s, `lerp(dt*(1-drift)*14)`).
  Beleg: `[MPFIGUR][TEMPO] weg_in_1s=160.0px erwartet=160.0px abweichung=0.0px`.
- Fix: Eingabe wird vor der Prädiktion auf 1/1000 gerundet (`Proto.quantisiere`),
  sonst laufen Server und Handy durch Rundung auseinander (0,3–0,8 px/s).
- Fix: nach einer Uhrenkorrektur fällt die Prädiktion auf den letzten eigenen
  Zustand zurück statt auf (0,0) — vorher 1,6-m-Sprünge.
- Neu: **Entity-Format auf 12 Byte** (Viertelpixel-Koordinaten) statt 20 Byte;
  **Gegner sind im Snapshot** (`typ` 0 = Spieler, 1+ = Gegnertyp, Ids ab 128).
  Beleg: `[MP][SERVER] t=9 snaps/s=20 kb/s=3.38 spieler=1 gegner=5`.
- Offen: Gegner-Puppen auf dem Handy erzeugen, Delta-Kompression (5 Spieler +
  30 Gegner ≈ 8,6 kB/s), Shop/Kisten als Zustand.

### Gegner-Puppen, Delta, Skins (v1.83.2)

- Neu: `monster_puppet.gd` — das Handy erzeugt Anzeige-Gegner aus dem Snapshot
  (Typ → Textur aus `monster_ai.type_stats`, Leben → Balken, kein KI-Anteil).
  Beleg: `[MP][PUPPE] bau typ=26 textur=monster_volt_trooper hp_max=16`,
  `puppen=5 neu=5 weg=0`.
- Neu: **Delta-Kompression** im Snapshot — nur bewegte/geänderte Einheiten, Vollbild
  alle 2 s; das Handy setzt sie aus dem letzten bekannten Stand zusammen.
  Beleg: `ent/sp=0,4–1,3` statt 7, `delta_gespart=126`, **3,71–3,92 kB/s** bei
  2 Spielern + 5 Gegnern. Grenze: 35 *bewegte* Einheiten wären ~8,4 kB/s — noch
  nicht unter dem 6-kB/s-Ziel.
- Fix: **Skins der Mitspieler** (B183-1) — im alten Pfad fehlte `rig` in der
  Lobby-RPC, im neuen Kern reist das Profil im HELLO und im Snapshot mit.
  Beleg: `[MP][SERVER] profil slot=2 name=Handy-Test farbe=3 hut=2 skin=7`.

### Bandbreite und Zustand (v1.83.3)

- Optimiert: Gegner nur noch mit 10 Hz im Snapshot (Schwelle 0,5 px), Zustandsfelder
  (Profile, Gold, Kisten, Shop) nur bei Änderung oder im 2-s-Vollbild.
- **Lastlauf 5 Spieler + 35 bewegte Gegner: 4,20–4,69 kB/s** — Ziel ≤ 6 kB/s erfüllt
  (`[MP][SERVER] t=10 … kb/s=4.69 spieler=5 gegner=35 ent/sp=18.3 delta_gespart=85`).
  Leerlauf mit 2 Spielern + 5 Gegnern: 0,43 kB/s.
- Neu: **Kisten und Shop sind Zustand** — Position/Seltenheit je Kiste, Shop-Belegung je
  Sitz, alles im Snapshot. Beleg: `t=20s puppen=5 kisten=22 shop_slots=2 gold=36856`.

### Spiel-Aktionen über den Kern (v1.83.4)

- Schuss, Kiste und Kauf sind Ereignisse (Art 10/12/13); der Bildschirm führt sie aus,
  das Handy schickt nur den Wunsch. Damit kann ein Handy in der neuen Welt handeln,
  ohne dass es eine zweite Spiellogik gibt.
- Damit ein Schuss ausführbar ist, legt der Bildschirm beim Verbinden eine Figur für
  den Sitz an (`_spawn_slot_player`, vom Kern gefahren).
- Belege: `[MP][RUN] figur angelegt slot=2 node_ok=true`,
  `[MP][SCHUSS] slot=2 richtung=(1.00,0.00) ausgefuehrt=true`,
  `[MP][KISTE] geoeffnet slot=2 abstand=0`, beide Prozesse 0 Fehler.
- Kauf ist verdrahtet (`MP_EV_KAUF` → `_on_net_shop_buy`), im Lauf aber noch nicht geprüft.

## v1.82 (23.11.2026)

- Fix: **Die Volt-Karte war leer.** Generatoren existierten nur als Daten:
  `bauen()` füllte `generatoren` nie, der Blackout war toter Code, und die Gruppe
  `volt_generator` hatte weder Erzeuger noch Aufrufer — kein Schuss konnte einen
  Generator treffen. Jetzt stehen vier Generatoren je Karte (Gehäuse + Pulsring,
  Kollision, 6 Treffer), das Projektil ruft den Trefferpfad, und fällt der letzte,
  folgen 20 s Blackout mit Sicht 240 px und Monster-Fähigkeiten auf 60 %.
  Beleg `logs_v182_volt.log`, Bilder `screenshots/v182_volt/*.png`.
- Fix: **Der Schaltschrank stand bei (0,0)** und war damit unerreichbar; jetzt
  gebaut und im Log `[VOLT][SCHRANK] bau=true`.
- Fix: **Biom-Bosse liefen nie in ihr Muster.** In `monster_patterns._biome_boss()`
  fehlte `boss_timer -= delta`; alle drei Bosse standen für immer in Zustand 0,
  und das Phase-2-Muster blieb nach der ersten Salve stehen. Jetzt läuft
  0 → 5 → 0 (Beleg `staende=0/0,…,5/1,5/2,0/0`).
- Neu: **Phase 2 je Biom.** Erde Ring + Doppelsprung, Mars Kraterlinie + Felskegel,
  Volt Blitzkette + Generator-Heilung, Dschungel Sporenkranz + Diener. Dazu eigene
  Stärken je Biom (Schaden 0,90–1,25, Tempo 0,90–1,15, Diener 1–3) und ein eigener
  Diener-Deckel — angewendet in **beiden** Spawn-Pfaden (Sägezahn-Spawner für
  Endlos, `bosses._spawn_boss` für Runden). Beleg `[BOSS][BIOM]`, `[BOSS][PHASE] biom=…`.
- Fix: **Phase 2 wurde doppelt gesetzt** — der Game-Manager schrieb `boss_state=2`,
  `monster_ai._check_phase2()` schrieb `5`; je nach Frame-Reihenfolge lief das neue
  Muster nie. Jetzt setzt nur noch `_check_phase2()` den Zustand.
- Fix: **Der Volt-Boss schoss das Muster des Erd-Bosses** (8er-Ring) — jetzt eigene
  Dreier-Salve in Phase 1.
- Neu: **Drei Volt-Orte** (UMSPANNWERK, RELAISSTATION, WERKSTATT). `orte.gd` baut jetzt
  je Biom statt nur für Mars; die Häuser nutzen dieselbe Formtabelle (16-px-Raster),
  Tür, Dach-Tween, Terminal und Spawn-Sperre. Eigene Dachmotive (Schaltfeld,
  Richtfunkschüssel, Kran/Werkbank). Beleg `[ORT][BAU] karte=volt orte=3`,
  `screenshots/v182_volt_orte/`.
- Fix: **Die Erde hatte keine Boden-Deko mehr.** `if not _do_plants: continue` stand
  vor dem Blumen-Zweig; da die Erde `plants=false, flowers=true` hat, wurden Blumen
  und Büschel nie erzeugt. Messung 0 → 1682 Blumen im Sommer
  (`screenshots/v182_boden/erde_sommer.png`). Winter bleibt kahl, weil die
  Grastextur grün ist und auf Schnee schmutzig wirkt (`v182_boden/zoom.png`).
- Fix: **Musik blieb auf demselben Titel.** Die Reihe las ihren Zähler aus
  `_current_music` und stand bei `boss_1` still; zusätzlich setzte der Boss-Tod auf
  `game_1` zurück; die Track-Länge war als 16-bit-mono gerechnet (bei Stereo halbiert).
  Jetzt eigener Zähler, `resume_after_boss()`, korrekte Länge und ein
  Zeitgeber-Rückfall, wenn die Wiedergabe steht (`logs_v182_musik.log`).
- Neu: Diagnose-Modi `COMIC_LANTEST=veg182|volt182|musik182|boss182`.
- Doku: `SPEC_V182.md`, `BUGLISTE.md` (B182-1 … B182-10),
  `scratch/boss_muster_v182.md`, `scratch/musik_v182.md`, Obsidian-Canvas
  (`Obsidian/ComicShooter Stand.canvas`).

## v1.81 (in Arbeit, 22.11.2026)

- Fix: **Die Musik war praktisch stumm** - und das erklaert beide Nutzer-Meldungen
  ("Spiel zu leise" v1.73, "Boss-Sound viel zu laut" v1.81). `_gen_beat()` rechnete
  die Oszillator-Inkremente mit 2^16, adressierte die 256-Werte-Tabelle aber ueber
  einen 26-Bit-Phasenakkumulator mit `>> 16`; der Ton lief damit **1024x zu
  langsam** (220 Hz -> 0,21 Hz). Messung: `game_1` hatte 3 Nulldurchgaenge pro
  Sekunde, 96,5 % der Energie unter 5 Hz, 0,00 % zwischen 20 Hz und 5 kHz. Nach der
  Korrektur (Inkremente auf 2^26, Index `>> 18`): 695 Nulldurchgaenge/s, Spektralspitzen
  exakt auf den Akkordtoenen (110/220/262/329/523/659/1047 Hz), +32,6 dB im
  Handylautsprecher-Band. Musikpegel von -10,5 auf -16 dB RMS (der alte Wert war fuer
  einen stummen Track gerechnet).
- Fix: **Boss-Sound neu synthetisiert.** Vorher ein ungefilterter Saegezahn-Sweep
  90->40 Hz, dessen Grundton kein Handylautsprecher wiedergibt, mit Aliasing und
  abgerissenem Ende; sein Zielpegel (-0,5 dB) lag ueber dem Spitzendeckel (-1 dB),
  also lief er dauerhaft am Anschlag. Jetzt `_gen_boss_sting()`: Sub 90->45 Hz,
  zwei tiefpassgefilterte Saegezaehne auf 116 Hz, Rausch-Einschlag, vier Metallteile,
  Cosinus-Ausblendung auf 0, weiche Saettigung; eigener Spitzendeckel je Klang
  (`SFX_PEAK_DB_PER_KEY`). Messung im Hoerband 200-5000 Hz: Boss-Sting -19,3 dB,
  Spielmusik -19,1 dB (vorher ~30 dB auseinander).
- Fix: **Boss-Track war auf dem Handy stumm** (Akkorde 55/77,8/110 Hz, Herzschlag
  55 Hz): eine Oktave hoeher, Herzschlag 110 Hz bei 0,35. Vorher -27,3 dB im
  Hoerband, jetzt -20,7 dB bei -19,1 dB der Spielmusik.
- Fix: **Vorschaubild des Skins war verschwommen.** `HeroPreview` und `MainHero`
  hatten keinen `texture_filter` (Engine-Standard linear) und keine ganzzahligen
  Skalierungen. Jetzt 256/128/384 px (4x/2x/6x von 64) mit NEAREST; Belegzeile
  `[UI][VORSCHAU] ... skala=6.00x filter=nearest`.
- Doku: `SPEC_V181.md` (Ablauf, Abnahmekriterien, Belege), `PLAN_ONLINE_V181.md`
  (Online-Modus), `PLAN_COUCH_V181.md` (TV + Handys als Controller),
  `scratch/volt_design_v181.md`, `scratch/mars_haeuser_form_v181.md`,
  `scratch/lb_ui_v181.md` + Mockup. BUGLISTE: B181-1 bis B181-9.


## v1.72
- Fix: **Gegner teleportieren nach einem Treffer am Spieler nicht mehr.** Der Rueckstoss
  schrieb `global_position` direkt (90 px in einem Frame). Jetzt laeuft er als
  Geschwindigkeitsanteil (480 px/s, gedeckelt auf ~7 px/Frame) durch `move_and_slide` -
  kollidiert mit Waenden statt zu springen. Messung: vorher 10 von 10 Treffern mit einem
  89,9-px-Sprung, nachher 0 von 50 Treffern in ENDLOS **und** RUNDEN
  (`logs_v172_A2_hit50_*.log`). Neuer Sprung-Waechter im Monster (`_jump_watch`) und
  `[ENEMY][RESPAWN]`-Marker fuer Graben/Teilung.
- Fix: **Baeume schrumpfen beim Jahreszeitenwechsel nicht mehr.** `set_season()` hat die
  Textur jedes Baumes gegen EINE Saison-Textur getauscht und die Scale stehen lassen - im
  Dschungel (vier Baumarten, Scale 0,42-1,55) wurden die Baeume dadurch kleiner. Jetzt bleibt
  Textur, Scale, Position und Node unveraendert; angepasst wird nur die Farbe (modulate +
  Schnee-Anteil ueber einen geteilten Shader). Beleg `[SEASON][SWITCH] … scale_identisch=true
  tex_identisch=true refs=10/10/10` ueber 10 Wechsel.
- Fix: **Saisonwechsel ruckelt nicht mehr** - die Bodenbilder aller Jahreszeiten werden beim
  Run-Start vorberechnet (`[SEASON][PREWARM] saisonen=4 gesamt_ms=711`), der Wechsel selbst
  liegt bei 24-44 ms (Kriterium < 100 ms).
- Neu: **Online-Bestenliste (PlayFab Development Mode, Milestone 1)** - anonymer Login,
  Score-Abgabe am Run-Ende (ein Request, nur `score > 0`, Retry mit Backoff, lokale
  Warteschlange bei fehlender Verbindung), Top-100-Seite `BESTENLISTE` im Menue mit
  Modus-/Grad-Filter, Lade- und Offline-Zustand, eigener Eintrag hervorgehoben.
  TitleId per `PLAYFAB_TITLE_ID` oder `project.godot [online] playfab_title_id`; Endpunkt
  per `PLAYFAB_API` umschaltbar (Pruefserver `tools/playfab_mock.py`).
- Werkzeug: `scripts/run_gameplay_autotest.py` (Treiber fuer den Treffer-/Sprungtest),
  `COMIC_LANTEST=hit50|seasons172|lb172`.
- Doku: `project/SPEC_JUNGLE_FIXES.md`, `project/STATUS_v172.md`, `project/BUGLISTE.md`
  (B72-1 … B72-8).

## v1.71
- Fix: **Level-Up-Loehne stehen jetzt als pendent auf der Startseite** (Profil
  v7, `pending_levelups`) — Abholknopf mit Pulsieren, Aufzaehl-Animation
  (LEVEL UP! + Gold/Diamanten), Buchung genau einmal (vor dem Abspielen,
  ueberlebt Neustarts)
- Fix: der Grad-Knopf im ENDLOS-Modus ging an Loc vorbei — in englischer
  Oberflaeche stand "GRAD: SCHWER"; jetzt uebersetzt wie RUNDEN
- Fix: **Audio** — DC-Offset (1000-5000 Einheiten) auf allen Tracks entfernt
  (Grundrausen), weisses Rauschen im Boss-Track halbiert und geglattet
  (12238 -> 37 Klickstellen), Wavetable 64 -> 256 Werte
- Musik: game_1..game_4 tragen je ein eigenes Arp-/Melodie-Muster und starten
  die Akkordfolge an einer anderen Stelle — die vier Tracks sind im
  Arp/Melodie-Band in 32/32 Segmenten unterschiedlich (vorher: derselbe Klang)
- Fix: Übergänge am Loop-/Reihenpunkt ohne Crossfade-Dip (instant Wechsel)
- Fix: fehlende Tracks werden im Lauf nur noch einzeln nachgebaut (vorher
  blockierte `music_force()` bis ~2,8 s = das "Haken")
- Fix: `endlos.modus_haerte` auf den abgenommenen 1.65 + NORMAL-Kurve für
  Anfänger gesenkt (druck_start 0.02→0.008, druck_ende 0.10→0.06, speed
  0.88→0.78, hp_wachstum 0.045→0.035)
- Neu: Anfänger-Rettungsanker (ENDLOS leicht/normal, einmal je Run unter 40 %
  HP: 1 Herz + sofort eine Upgrade-Karte)
- Neu: drei Ladescreen-Designs ("panel" / "nacht" / "tisch"), Modus-Tipps in
  beiden Sprachen, Ladescreens nur bei App-Start/Run-Start
- APP_VERSION 1.68 → 1.71 (das Wasserzeichen im Menü zeigte 1.68, obwohl die
  APK 1.70 war)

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
