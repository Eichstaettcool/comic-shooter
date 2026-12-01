# BEFUND B196-8 — Monster: verschwinden / teleportieren / Schuesse treffen nicht / durch Mobs laufen

Artefakt: `C:\Users\vince\Games\comic-shooter\game-studio\gates\BEFUND_B196_8_MONSTER.md`
Groesse: `19290` Bytes
Stand: Lauf B188-12 (`logs_b18812/`), Godot 4.7.2. Reine Lese-Arbeit, kein Spielcode geaendert.

## 0. Messbasis und eine Zuordnungs-Warnung

**Die Log-Dateinamen sind vertauscht.** Es gilt:

| Datei | Rolle im Log | Beleg |
|---|---|---|
| `logs_b18812/echter_client.log` | **SERVER** (Bildschirm, rechnet die Welt) | 609 Zeilen `[MP][SERVER]`, z. B. Zeile 420 `[MP][RUN] rolle=server port=7777 spieler=0 bildschirm=true` |
| `logs_b18812/echter_host.log` | **CLIENT** (Handy-Fenster) | 401 Zeilen `[MP][CLIENT]`, z. B. Zeile 476 `[MP][CLIENT] hello token=ja …` |
| `logs_b18812/echter2_host.log` | **SERVER** (Lauf 2) | 439 `[MP][SERVER]` |
| `logs_b18812/echter2_client.log` | **CLIENT** (Lauf 2) | 288 `[MP][CLIENT]` |

Zaehlungen (per `grep -ac`, beide Laeufe):

| Groesse | Lauf 1 | Lauf 2 |
|---|---|---|
| `input slot=2`-Zeilen am Server | 199 | 142 |
| davon `tasten=1` | **0** | 5 |
| `[MP][FEUER]` (Host feuert wirklich) | **0** | 61 |
| `[MP][SCHUSS]` (Ereignis-Pfad art=10) | 0 | 0 |
| `[ENEMY][RESPAWN] art=graben` | 14 | 6 |
| `[ENEMY][JUMP]` | 3 | 2 |
| `[ECO][MUENZ] quelle=kill` | 0 | 5 |

Der Server ist in beiden Laeufen **Bildschirm ohne lokalen Spieler** (echter_client.log:865
`[COUCH][RUN] host ohne lokalen spieler - spieler-hud uebersprungen`), es gibt genau **einen**
echten Spieler (Slot 2, Handy). `[COUCH][KAM] … n=1` ist deshalb korrekt und kein Fehler.

---

## 1. Ist `art=graben` mit 300–900 px Spruengen Design oder Fehler?

**Antwort: die Absicht ist Design, die Umsetzung ist ein ungedeckelter Teleport — und damit ein
Fehler. Zusaetzlich schaltet der Burrow den hauseigenen Teleport-Detektor stumm.**

Der Graeber soll sich eingraben und beim Helden wieder auftauchen:

- `project/scripts/entities/monster/monster_phases.gd:160-168`:
  ```
  160|elif host.type == MonsterType.BURROWER:
  161|	# GRABER (Wüste): gräbt sich unter und taucht beim Helden wieder auf
  166|	if host.burrow_timer <= 0.0 and dist > 240.0 and host.gm != null:
  167|		host.burrow_timer = 4.0
  168|		host._burrow_near()
  ```
- `project/scripts/entities/monster/monster_patterns.gd:401-415`:
  ```
  406|	var np: Vector2 = host.target.global_position + Vector2(cos(ang), sin(ang)) * randf_range(130.0, 210.0)
  407|	var bounds: Rect2 = Rect2(140.0, 140.0, 3600.0, 2300.0)
  410|	np.x = clampf(np.x, bounds.position.x + 40.0, bounds.end.x - 40.0)
  412|	host.global_position = np
  413|	host.sprite.modulate.a = 0.2
  414|	var tw = host.create_tween()
  415|	tw.tween_property(host.sprite, "modulate:a", 1.0, 0.35)
  ```

Damit ist die Sprunglaenge **rechnerisch** `dist(zum Helden) − 130…210`. Der gemessene Bereich
68,8–886,1 px ist also genau das, was diese Formel liefert, wenn der Abstand zum Helden gross ist.
886,1 px heisst: das Monster stand ~1000 px weg, bevor es sprang.

Log-Zitate (Server-Lauf 1):

- `echter_client.log:938`
  `[ENEMY][RESPAWN] art=graben id=294054268576 typ=8 pos_alt=(230.3,218.1) pos_neu=(971.6,703.5) delta=886.1px`
- `echter_client.log:1219`
  `[ENEMY][RESPAWN] art=graben id=294054268576 typ=8 pos_alt=(776.5,185.0) pos_neu=(337.8,204.6) delta=439.2px`
  (die Kamera/Figur stand 2 s vorher auf `(776,185)`, also praktisch auf dem Monster — der Sprung
  geht 439 px **weg** vom Helden; siehe Grenze dieser Korrelation in §5.)
- `echter_client.log:1516`
  `[ENEMY][RESPAWN] art=graben id=294054268576 typ=8 pos_alt=(1686.7,297.1) pos_neu=(946.6,296.8) delta=740.1px`

Vier Gruende, warum das trotz „Design" ein Fehler ist:

1. **Kein Deckel.** Es gibt keine Obergrenze fuer `dist`; `dist > 240` (monster_phases.gd:166) ist
   die einzige Bedingung. Ein Monster, das 2600 px weg ist (Snapshot-Grenze, s. §4/H3), springt
   in einem Frame heran.
2. **Keine Positionspruefung.** `_burrow_near` prueft nur die Kartengrenze (monster_patterns.gd:410-411),
   **nicht** Waende und **nicht** Gebaeude-Innenraeume. Genau diese Pruefung ist fuer Spawns
   Pflicht — `project/scripts/core/spawn_api.gd:10-18`:
   ```
   10|	# v1.78 (B3): Nicht in einem Gebaeude-Innenraum spawnen - sonst steht das
   11|	# Monster in der Wand und die Welle wird nie fertig.
   12|	if host.has_method("ort_gesperrt") and bool(host.call("ort_gesperrt", position)):
   ```
   Der Burrow verletzt also die Regel, die der Spawner einhaelt.
3. **Kein Uebergang am alten Ort.** Der Sprite wird hart versetzt (`global_position = np`, Zeile 412);
   der Fade (0,2 → 1,0 in 0,35 s) laeuft am **neuen** Ort. Am alten Ort verschwindet das Sprite im
   selben Frame. Sichtbar ist genau: „weg, dann irgendwo halbtransparent wieder da".
4. **Der eigene Teleport-Waechter wird stummgeschaltet.** `monster_ai.gd:703-709` setzt direkt nach
   dem Burrow `_respawn_mark("graben")`, und `monster_ai.gd:453-459` zaehlt einen Sprung nur, wenn
   er **nicht** innerhalb von 2 Frames nach einem Respawn-Marker passiert:
   ```
   453|		if _jd > JUMP_SCHWELLE_PX:
   454|			var _rf: int = int(get_meta("respawn_frame", -999))
   455|			if absi(Engine.get_physics_frames() - _rf) > 2:
   456|				jump_gesamt += 1
   ```
   `JUMP_SCHWELLE_PX := 40.0` (monster_ai.gd:432). Folge: die 886-px-Spruenge erscheinen **nicht**
   in `[ENEMY][JUMP]`, sondern nur als `art=graben`. Die Zahl `[ENEMY][JUMP]` ist als
   Teleport-Metrik damit unbrauchbar — sie zaehlt genau die Faelle, die **keinen** Marker haben.

**Zusatzbefund Takt:** `burrow_timer` wird **nur beim Ausloesen** auf 4,0 gesetzt
(monster_phases.gd:167). Bleibt der Abstand ≤ 240 px, laeuft der Timer ins Negative und feuert in
dem Moment, in dem der Abstand 240 px ueberschreitet. Ergebnis: 14 Ereignisse in ~2 min auf
**einer** id (294054268576), mit 68,8–886,1 px.

**Kategorie:** Verhalten gewollt (Gap-Closer zum Helden), Aufloesung falsch (ungedeckelt, ohne
Ort-/Wandpruefung, ohne Telegraph, Detektor stumm) → **Fehler**, nicht Feature.

---

## 2. Was bedeutet `collision_mask = 0` auf den Monster-Bodies?

Godot-Semantik: `collision_layer` = „wer sieht mich", `collision_mask` = „wen sehe/treffe ich".
`mask = 0` heisst: der Body **erzeugt selbst keine** Kollisionsereignisse (kein `body_entered`,
kein Slide, kein Schieben) — als `StaticBody2D` bewegt er sich ohnehin nie.

### 2a. Der Geist (Client) — `gm_mp_sync.gd:675-702`

```
680|	var body := StaticBody2D.new()
681|	body.collision_layer = 2
682|	body.collision_mask = 0
683|	body.add_to_group("monsters")
...
694|	var cs := CollisionShape2D.new()
696|	shape.radius = 16.0 * sc
```

- **Kontaktschaden:** der Geist kann nie Kontakt ausloesen (`mask=0`). Das ist folgenlos, weil der
  Client gar keine Gegner-KI rechnet — `monster_ai.gd:523-524`:
  ```
  523|	if gm != null and bool(gm.get("coop_client")):
  524|		return
  ```
- **Projektiltreffer:** `mask=0` ist **nicht** der Blocker. Der Treffer haengt an der Maske des
  Projektils; Spieler-Projektile haben `layer=4 / mask=2` (`projectile.gd:34-35`), sehen also den
  Geist auf Layer 2 und wuerden `body_entered` ausloesen (`projectile.gd:20`, Trefferpfad
  `projectile.gd:156-162`). Der Blocker ist ein anderer:
  1. Die Projektile, die der Client selbst erzeugt, sind **0/0** — `gm_mp_client.gd:258-266`:
     ```
     264|	proj.collision_layer = 0
     265|	proj.collision_mask = 0
     ```
     Sie koennen nichts treffen, per Konstruktion.
  2. Selbst ein treffendes Client-Projektil koennte keinen Schaden melden: `ghost_body.gd:16-34`
     meldet den Treffer ueber den **alten** NetManager (`NetManager.c_send_hit`), und im neuen Kern
     gibt es kein Treffer-Ereignis — `gm_state.gd:236-245` kennt nur SCHUSS/KISTE/KAUF/WEITER/NEUSTART,
     `gm_mp_events.gd:300-326` behandelt genau diese fuenf.
     ```
     33|	if gm != null and bool(gm.get("coop_client")) and net_id > 0:
     34|		NetManager.c_send_hit(net_id, amount)
     ```

### 2b. Das echte Monster (Server) — Kollision ist intakt

`project/scenes/Monster.tscn:9-10` → `collision_layer = 2`, `collision_mask = 1`.
Das Monster **sieht** den Spieler (Layer 1) und stoppt an ihm.

### 2c. Ist der Kontaktschaden-Pfad (`take_damage`) im MP-Modus aktiv? — **Ja, belegt.**

- Pfad A (physischer Slide-Kontakt), `monster_ai.gd:648-673`, ruft
  `collider.call("take_damage", …)` und wertet den Rueckgabewert aus (Zeile 658-659); bei `true`
  druckt es `monster_ai.gd:667`:
  ```
  667|	print("[KB][QUELLE] art=kontakt ziel=self hit=true id=%d dist=90" % get_instance_id())
  ```
- Pfad B (Annaeherung < 46 px, nur MP), `monster_ai.gd:674-695` — gleicher `take_damage`-Aufruf,
  `damage_cooldown = 1.0`.
- `player_controller.gd:837` `func take_damage(amount: int) -> bool` — gibt es wirklich zurueck.

Messbelege (Server-Lauf 2, `echter2_host.log`):

- Zeile 851 `[KB][QUELLE] art=kontakt ziel=self hit=true id=310630158017 dist=90`
  (Pfad A hat gegriffen, `take_damage` hat `true` geliefert)
- Zeile 906 `[LAN][86.89][SOLO/1][DEATH] Spieler gefallen - Downed-Zweig (players=[2])`
- Zeile 910 `[REVIVE] Slot 2 health=3 (max=5)` — der Kontaktschaden toetet also wirklich.

`spawn_api.gd:22-23` („Kontaktschaden laeuft direkt ueber take_damage") ist damit **bestaetigt**,
nicht nur ein Kommentar.

### 2d. Und warum treffen die Schuesse des Handys dann nicht?

Weil der Client im Desktop-Fenster **gar nicht schiesst**. Der einzige lebende Weg zum Schuss-Bit
ist das Touch-Panel (`touch_controls.gd:19-22`, `42-52`):
```
22|			r.call("eingabe_setzen", _mp_move, _mp_aim, (1 if _mp_fire else 0))
44|			host.player.set_shoot_held(true)
```
Die Figur selbst kann es nicht liefern: fuer einen `lan_local`-Client kehrt
`player_controller.gd:480-502` **vorher** zurueck, der MP-Block mit `eingabe_setzen` und dem
art-10-Ereignis steht aber erst bei `player_controller.gd:585-600`:
```
480|	if remote_controlled:
481|		if lan_local:
...
502|			return
```
```
589|			NetManager.mp_ref.call("eingabe_setzen", mv, ziel_mp, (1 if shoot_held else 0))
599|					NetManager.mp_ref.call("ereignis_senden", 10, {"ax": ziel_mp.x, "ay": ziel_mp.y})
```
`shoot_held` setzt im Desktop nur die **linke Maustaste** (`player_controller.gd:812-813`); die
Tastatur (`Space`) setzt es nie, und `key_shoot` (Zeile 631-648) ist im MP toter Code.
Konsequenz in Zahlen: Lauf 1 → 199 Inputs, **0** mit `tasten=1`, **0** `[MP][FEUER]`, **0** Kills.
Lauf 2 (Feuer ueber das Panel) → 5× `tasten=1` (`echter2_host.log:919`
`[MP][SERVER] input slot=2 move=(0.00,0.00) tasten=1 n=2760`), 61 `[MP][FEUER]` (= jeder 5.
geloggt, also ~305 Schuesse) und 5 Kills (`echter2_host.log:982`
`[ECO][MUENZ] quelle=kill welle=0 punkte=10 muenzen=+1 gesamt=1`).

Der Host feuert dann korrekt aus der Figur (`mp_net.gd:501-510` → `fig.call("_shoot")`), das echte
Host-Projektil trifft Layer 2 und toetet — 5 Kills auf ~305 Schuesse sind aber nur ~1,6 % Treffer.
Das art-10-Ereignis (`gm_mp_events.gd:301-310`, `MP_EV_SCHUSS`) wurde in **beiden** Laeufen nie
ausgefuehrt (0 Zeilen `[MP][SCHUSS]`).

---

## 3. „Ich kann durch Mobs laufen" — drei Stellen, alle belegt

1. **Die Sim blockiert nur den Eintritt.** `sim.gd:117-132`, Kernzeile 126:
   ```
   126|		if pos.distance_to(c) < mind and alt.distance_to(c) >= mind:
   ```
   mit `MONSTER_RAD = 24.0`, `RADIUS = 12.0` (sim.gd:51-52) → `mind = 36`. Steht der Spieler
   schon innerhalb, ist die Bewegung **frei**; der Kommentar sagt das ausdruecklich
   (`sim.gd:112-116`: „Wer schon in der Traube steht, darf sich frei HERAUSbewegen").
2. **Client:** die Figur wird mit direkter Positionsaddition bewegt, ohne `move_and_slide` —
   `player_controller.gd:482-488`:
   ```
   482|			# v1.70 (E3): lokale Vorhersage OHNE Kollision und ohne Schaden -
   487|			global_position += ziel_v * delta
   ```
3. **Server:** die Figur des Handys wird jeden Frame **gesetzt**, nicht bewegt —
   `gm_mp_events.gd:400` `(node as Node2D).global_position = ziel`. `move_and_slide` steht nur im
   Nicht-MP-Zweig (`player_controller.gd:617`).

Folge: die Kollision ist **einseitig**. Das Monster stoesst am Spieler an (Monster-Maske 1, Beleg
§2c) und macht Kontaktschaden; der Spieler-Body laeuft durch, weil er nie eine Physikbewegung
macht. Die Maske aus der Szene (`Player.tscn:10` `collision_mask = 26`, also inkl. Layer 2) ist im
MP wirkungslos.
**Nebenbefund:** `create_scenes.gd:35-36` schreibt `collision_mask = 10`, die vorhandene
`Player.tscn` hat 26. Wird die Szene neu erzeugt, aendert sich die Maske stillschweigend.

---

## 4. Hypothesen fuer „Gegner verschwinden" (falsifizierbar)

### H1 — Burrow landet in Wand/Gebaeude (Server)
`_burrow_near` prueft nur `bounds` (monster_patterns.gd:407-412), nicht `ort_gesperrt` und nicht
`map_kollision`. `spawn_api.gd:10-18` verbietet genau das fuer Spawns („sonst steht das Monster in
der Wand"). Ein Treffer im Gebaeude-Innenraum = Sprite hinter dem Dach/Wand = sichtbar „weg".
**Falsifikation:** am Burrow-Punkt `gm.ort_gesperrt(np)` und `MpSim.frei(np, waende)` mitloggen.
Erwartung bei „Design": 0 von N. Ein einziger `ort=true` widerlegt die Design-Lesart.

### H2 — Das Client-Fenster zeigt gar keine Gegner (Client)
Puppen entstehen in `mp_net.gd:1004-1034` und werden an `gm.ysort` gehaengt (Zeile 1009, 1024);
im Couch-Client ist der `ysort` aber **ausgeblendet** — `gm_mp_events.gd:244-245`:
```
244|	if ysort != null and is_instance_valid(ysort):
245|		ysort.visible = false
```
und `_on_mp_snapshot` (gm_mp_events.gd:98-108) wertet die Entities **nicht** aus, es startet nur
den Client-Run. Beleg: `echter2_client.log:379` `[KERN][CLIENT-RUN] welt=false hud=true slot=2`.
**Falsifikation:** im Client-Fenster ein Monster sehen, das im Server-Log als `gegner=N` steht,
oder `NetManager.mp_ref.puppen_stand()` > 0 **sichtbar**. Sieht man keins, ist H2 bestaetigt.

### H3 — Delta-„weg"-Liste loescht lebende Gegner (nur alter `gm_mp_sync`-Pfad)
Der Host filtert Monster > 2600 px um jeden Anker (`gm_mp_sync.gd:730-739`) und meldet alles, was
im Frame nicht in `jetzt_seen` steht, als entfernt (`gm_mp_sync.gd:770-779`); der Client
`queue_free`t den Geist (`gm_mp_client.gd:133-137`). Ein **lebendes** Monster verschwindet damit
aus dem Client-Bild, sobald es weit weg ist.
**Falsifikation:** `[SYNC][CLIENT] … weg=N` gegen die echte Gegnerzahl zaehlen.
In **diesen** Laeufen ist der Pfad inaktiv: `coop_host=false`
(`echter_client.log:866` `LAN: Run gestartet (Host=false, Partner=false)`) und **keine** Zeile
`[NET][RATE] mobs` (der 1/s-Druck aus gm_mp_sync.gd:788 fehlt komplett) sowie keine
`[SYNC][CLIENT]`-Zeile im Client-Log. H3 ist also eine Hypothese fuer andere Konfigurationen,
nicht fuer diesen Lauf.

### H4 — Einzelframe-Sprung von 287,2 px im Todes-/Revive-Fenster (Server)
`echter2_host.log:913-915`:
```
913|[ENEMY][HIT] id=310630158017 typ=0 pos_alt=(410.7,441.2) pos_neu=(604.6,653.1) delta=287.20px frame=3997
914|[ENEMY][KNOCK] id=310630158017 typ=0 schritte=1 gesamt=287.2px max_schritt=287.20px start=(410.7,441.2) ende=(604.6,653.1) abbruch=keiner
915|[ENEMY][JUMP] id=310630158017 typ=0 delta=287.2px frame=3998 art=-
```
Normal sind 7,36 px/Schritt (Zeile 892). `KNOCK_SPEED_PX_S := 480.0` (monster_ai.gd:94) ⇒ 287,2 px
entsprechen **einem** `move_and_slide` mit `delta ≈ 0,598 s`. Direkt davor stirbt der Spieler
(Zeilen 906-912). `art=-` heisst: es war **kein** Burrow, sondern eine Positionsaenderung, die der
Waechter nicht erklaeren kann.
**Falsifikation:** `delta` in die `[ENEMY][HIT]`-Zeile schreiben. Bleibt der Sprung bei
`delta≈0,0167`, ist es keine Frame-Dehnung, sondern eine zweite Positionsschreibung im selben Frame
(Kandidaten: Depenetration aus einer Wand, `_escape_timer`-Clamp monster_ai.gd:561-570).

---

## 5. Messvorschlag am sichtbaren Spiel (entscheidet, nicht headless)

**Aufbau:** ein lokaler Lauf, **zwei sichtbare Fenster** (`./Godot.exe --path project`, Server +
Client ueber die Lobby), 90 s, ein Mensch. Feuer **ausschliesslich** ueber das Touch-Panel des
Client-Fensters (Maus-Klick darauf), nicht ueber die Tastatur. Zusaetzlich: einmal 10 s gerade
durch eine Monstertraube laufen.

**Drei temporaere Zeilen** (nach der Messung entfernen, keine Logik aendern):

| Nr | Ort | Zeile | entscheidet |
|---|---|---|---|
| M1 | `monster_patterns.gd:_burrow_near`, nach Zeile 412 | `[TEST][GRAB] id=%d tgt=(%.1f,%.1f) dist_vor=%.1f dist_nach=%.1f ort=%s wand=%s` (tgt = `host.target.global_position`, `ort=host.gm.call("ort_gesperrt", np)`, `wand=not MpSim.frei(np, host.gm.get("waende"))`) | §1 (Deckel/Radius) und H1 |
| M2 | `monster_ai.gd:take_damage` | `[TEST][MON_DMG] id=%d dmg=%d hp=%d slot=%d` | ob Host-Schuesse ankommen, in welcher Zahl |
| M3 | `gm_mp_events.gd:_mp_sync` nach Zeile 400 | 1×/s: naechster Gegner < 36 px → `[TEST][DURCH] slot=%d dist=%.1f move=%.2f` | §3 (Durchlaufen) mit Zahl |

**Abnahmekriterien (FAIL = Symptom belegt):**

1. Graben: `dist_nach` ausserhalb 130–210 px **oder** `dist_vor ≤ 240` (Regelverstoss) **oder**
   `ort=true`/`wand=true` in ≥ 1 von N. → §1 ist Fehler, H1 bestaetigt.
2. Schuesse: `[MP][FEUER]` > 0 **und** `[TEST][MON_DMG]` = 0 ⇒ das Host-Projektil trifft nicht
   (Masken-/Ursprungsfehler). `[MP][FEUER]` = 0 bei gehaltenem Panel-Feuer ⇒ das Bit kommt nicht an.
   Verhaeltnis `[TEST][MON_DMG]` / `[MP][FEUER]` ist die Trefferquote (heute ~1,6 % aus 5 Kills/305).
3. Durchlaufen: `[TEST][DURCH]` mit `move>0.5` und `dist<36` ueber > 0,5 s ⇒ Spieler steht/laeuft
   **in** einem Monster. Zusaetzlich Screenshot: ueberlappen sich Spieler- und Monster-Sprite?

**Warum diese Korrelation aus dem Log allein nicht reicht:** `[COUCH][KAM]` wird nur alle 120
Physikframes gedruckt (game_manager.gd:367-371), also ≤ 2 s alt; bei 160 px/s sind das bis 320 px
Fehler. Genau deshalb steht in M1 die Zielposition **in derselben Zeile** wie der Sprung.
Vier der 14 Graben-Zeilen in Lauf 1 (z. B. 1219, 1389, 1516, 1699) zeigen das Monster 2 s vorher
praktisch **auf** dem Helden und danach 439–740 px entfernt — das ist mit dem 2-s-Fehler allein
nicht aufloesbar, mit M1 sofort.

---

## 6. Status

- [ ] **1** `art=graben` 300–900 px: als Absicht Design, als Umsetzung Fehler (kein Deckel, kein
      Ort-/Wandcheck, Fade nur am neuen Ort, Waechter stummgeschaltet). Belegt (Code + 3 Log-Zitate),
      **Ursache des wahrgenommenen Teleports nicht behoben** — offen bis M1 misst.
- [ ] **2** `collision_mask = 0`: betrifft nur den Client-Geist, nicht den Server-Kontaktschaden;
      Kontaktschaden ist im MP aktiv und toedlich (belegt). Projektiltreffer scheitern nicht an
      `mask=0`, sondern an 0/0-Projektilen des Clients und am fehlenden Treffer-Ereignis. Offen,
      weil die Client-Schuss-Kette (Touch-Bit → Host-Schuss → Treffer) nicht am sichtbaren Spiel
      abgenommen ist.
- [ ] **3** „durch Mobs laufen": Kette belegt (Eintritts-Sperre, Positionssetzung beidseitig,
      einseitige Kollision). Offen bis M3 + Screenshot.
- [ ] **4** „verschwinden": H1/H2/H3/H4 formuliert, keine davon gemessen. Offen.

**Nicht geprueft:** Handy-Touchpfad am Geraet, ob `_mp_sync` jeden Frame laeuft, Gebaeude-/Dach-Layer
per Sicht, Trefferquote je Waffe. Keine dieser Aussagen ist ohne die Messung aus §5 als erledigt zu
markieren.
