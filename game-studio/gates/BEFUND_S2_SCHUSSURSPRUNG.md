# BEFUND S2 — Schussursprung am Handy (Projektile starten „versetzt")

Stand: 28.11.2026 · Autor: Lese-Auftrag S2 (kein Spielcode geaendert)
Auftrag: Ursache finden, warum Projektile eines Handy-Spielers nicht am sichtbaren Rig
starten. **Ergebnis vorab: der Spawn-Pfad ist NICHT die Ursache — er ist auf 12–24 px
an der Hand festgenagelt. Der Versatz muss entweder aus dem BILD (drei verschiedene
Muendungs-Abstaende) oder aus dem zweiten Feuerweg kommen. Beides ist unterscheidbar,
die Messung steht unten.**

Status: **[ ] offen** — keine Abnahme, keine Ursache bewiesen.

---

## 0. Harte Vorbedingung: das Handy zeichnet gar keine Welt

Damit ist die Beobachtung des Nutzers eindeutig auf den **Bildschirm (Host-Fenster)**
verortet, nicht auf das Handy. Das ist fuer alle Hypothesen bindend.

- `project/scripts/core/gm/gm_mp_events.gd:243-245`
  ```
  	# Welt aus: das Handy ist Controller (v1.83-Entwurf, Abschnitt 4.2).
  	if ysort != null and is_instance_valid(ysort):
  		ysort.visible = false
  ```
- `logs_b18812/b196_4_cli.log`: `[KERN][CLIENT-RUN] welt=false hud=true slot=2` (1 Treffer).
- `logs_b18812/handy_fight_196.png` (Handy, Kampf): nur Joystick, Feuerknopf, HP, Muenzen,
  RUNDE/SCORE — **keine Karte, keine Figur, kein Projektil im Bild**.
- `logs_b18812/geraet_final_sichtbar.png` (Bildschirm, gleiche Sitzung 16:25): Karte,
  Figur Slot 2 bei Bildmitte, Projektile sichtbar.

Folge: Projektile, die der Nutzer sieht, werden **im Host-Prozess gespawnt und im
Host-Fenster gezeichnet.** Der Client-Kosmetik-Pfad kann per Konstruktion nicht die
Ursache sein (siehe §4, toter Pfad).

---

## 1. Vollstaendige Kette: Feuer-Bit → sichtbares Projektil

### 1.1 Client (Handy): Feuerknopf
| # | Schritt | Datei:Zeile |
|---|---|---|
| 1 | `TouchScreenButton` „ShootButton" gebaut, `pressed` → `_on_shoot_down` | `project/scripts/ui/hud.gd:498-507` (P2-Knopf `519-528`, Abschaltung im Bildschirm-Modus `530-534`) |
| 2 | `_on_shoot_down`: `host.player.set_shoot_held(true)`, `_mp_fire = true`, `_push_mp()` | `project/scripts/ui/hud/touch_controls.gd:42-46` |
| 3 | `_push_mp()` → `eingabe_setzen(_mp_move, _mp_aim, 1)` | `touch_controls.gd:19-22` |
| 4 | `_mp_aim` kommt **nur** vom Bewegungs-Stick, Default `Vector2.RIGHT` | `touch_controls.gd:12` (`var _mp_aim: Vector2 = Vector2.RIGHT`), `:28-29` |

### 1.2 Client: zwei parallele Feuerwege
| # | Schritt | Datei:Zeile |
|---|---|---|
| 5 | Jeder Physik-Frame im mp-Modus: `eingabe_setzen(mv, ziel_mp, 1 if shoot_held else 0)` → **Feuer-Bit** | `project/scripts/player_controller.gd:585-591` |
| 6 | Zusaetzlich alle 0.12 s **Ereignis 10** mit der Zielrichtung | `player_controller.gd:592-597` (`NetManager.mp_ref.call("ereignis_senden", 10, {"ax": ziel_mp.x, "ay": ziel_mp.y})`) |
| 7 | Im mp-Modus kehrt `_physics_process` **vor** jedem lokalen `_shoot()` zurueck → Handy spawnt nie selbst | `player_controller.gd:603-604` (`_update_body_anim(...)` / `return`) |

### 1.3 Netz
| # | Schritt | Datei:Zeile |
|---|---|---|
| 8 | Client-Tick baut `Proto.encode_input(jetzt, _seq, eingabe_move, eingabe_ziel, eingabe_tasten)` und sendet unreliable | `project/scripts/net/mp/mp_net.gd:665-676` |
| 9 | Ereignis 10 geht reliable raus (`ereignis_senden` / `sende_ereignis`) | `mp_net.gd:242-260` |
| 10 | Server liest den Puffer bei `t_sim = tick - Proto.INPUT_DELAY` (Delay = 2 Ticks, `protocol.gd:18`), `_letzte_tasten[slot] = buttons` | `mp_net.gd:451-470` |
| 11 | Ereignis-Verteilung: `_ereignis_lesen` → `ereignis_angekommen` (Server broadcastet) | `mp_net.gd:960-980` |

### 1.4 Host: Figur feuert
| # | Schritt | Datei:Zeile |
|---|---|---|
| 12 | Figur = `gm.players[slot]` (der **gezeichnete** Knoten) | `mp_net.gd:482-487` |
| 13 | Cooldown-Tick im Kern, `can_shoot = true` bei 0 | `mp_net.gd:495-500` |
| 14 | Feuer-Bit → Ziel setzen → `_update_facing_visuals()` → `fig.call("_shoot")` | `mp_net.gd:501-507` |
| 15 | Ereignis-10-Pfad (nur auf dem Server): `facing_direction` setzen, **ohne** `_update_facing_visuals()`, **ohne** Cooldown-Pruefung, dann `p.call("_shoot")` | `project/scripts/core/gm/gm_mp_events.gd:301-310` |
| 16 | Figur folgt der Sim: `node.global_position = ziel` aus `mp.zustand_von(slot)` | `gm_mp_events.gd:393-400`, Aufrufer `project/scripts/game_manager.gd:296-297` |

### 1.5 Projektil
| # | Schritt | Datei:Zeile |
|---|---|---|
| 17 | `_shoot`: Ursprung = `weapon_holder.global_position`, Eltern = `get_parent()` (= `ysort`) | `player_controller.gd:682-731`, Ursprung `:714` (Shotgun) und `:722`, `add_child` `:719`/`:726` |
| 18 | `weapon_holder.position` wird **ausschliesslich** in `_update_facing_visuals()` gesetzt | `player_controller.gd:733-742`, `:736` (`weapon_holder.position = _hand_offset().rotated(angle)`) |
| 19 | `_hand_offset()` = `hand_anchor - (32,32)`; Default `hand_anchor = (56,32)` ⇒ **(24,0)**; Skin ueberschreibt via `apply_profile` | `player_controller.gd:101-103`, `:213`, `:86-93` |
| 20 | Muendungsfeuer sitzt bei **(40,0)** — nicht am Projektilpunkt | `player_controller.gd:768-776`, `:772` (`flash.position = Vector2(40, 0).rotated(angle)`) |
| 21 | Rueckstoss setzt den Halter auf `(_hand_offset() - (12,0))` und tunt 0,07 s zurueck | `player_controller.gd:783-787` |
| 22 | `YSort` ist ein transformloser `Node2D` ⇒ lokal == global (12/24/40 px sind Weltpixel) | `project/scripts/create_scenes.gd:194-197`; `WeaponHolder` bei `(24,0)`: `create_scenes.gd:52-55` |
| 23 | Flug/Spur: `position += direction*speed*delta`, Spur in `_draw()` | `project/scripts/entities/projectile.gd:52-62`, `:38-49` |

### 1.6 Client-Kosmetik (im mp-Kern TOT — wichtig fuer §4)
| # | Schritt | Datei:Zeile |
|---|---|---|
| 24 | Host spiegelt Schuss: `h_send_shot(p.global_position.x/y, ...)` — **Figur-MITTE, nicht Waffe** | `project/scripts/core/gm/gm_mp_sync.gd:821-833`, Wache `coop_host` `:826` |
| 25 | Client empfaengt: eigener Slot wird verworfen, wenn `_client_fires_locally` | `project/scripts/core/gm/gm_mp_client.gd:230-246`, `:237-238` |
| 26 | `_spawn_cosmetic_projectile(pos, angle)`: `proj.position = pos; ysort.add_child(proj)` | `gm_mp_client.gd:258-266` |
| 27 | `_client_fires_locally` ist `true` und wird **nirgends** auf `false` gesetzt | `project/scripts/core/gm/gm_state.gd:163` (Grep: nur Definition + `gm_mp_client.gd:237`) |

**Konsequenz der Kette:** Auf dem Bildschirm kann ein Spieler-Projektil nur an
`players[slot] + _hand_offset.rotated(angle)` entstehen, also 24 px neben der
Figurmitte — genau dort, wo die Waffe gezeichnet ist. Ein *weiter* Versatz ist mit
diesem Code nicht erzeugbar. Genau deshalb sind die folgenden Hypothesen so geschnitten,
dass sie den Rest erklaeren.

---

## 2. Hypothesen (falsifizierbar, mit Code-Beleg)

### H1 — „Drei Muendungs-Abstaende": Bild-Offset, nicht Spawn-Offset  *(Rang A)*
Waffe, Muendungsfeuer und Projektil benutzen drei verschiedene Werte:
`_hand_offset()` (24 px, Skin-abhaengig), Flash **40 px**, Rueckstoss **12 px**.
Der Schuss *beginnt* korrekt an der Hand — aber das Bild zeigt den Knall 16 px weiter
aussen und die Waffe 12 px innen. Zusaetzlich verschiebt der Skin `_hand_offset`:
Prediction: der Versatz haengt **vom Skin** und **nicht** von der Zielrichtung ab,
und der Projektilstart liegt in der Bildmitte zwischen Waffenende und Flash.

Belege:
```
player_controller.gd:722   proj.position = weapon_holder.global_position
player_controller.gd:736   weapon_holder.position = _hand_offset().rotated(angle)
player_controller.gd:772   flash.position = Vector2(40, 0).rotated(angle)
player_controller.gd:783   weapon_holder.position = (_hand_offset() - Vector2(12, 0)).rotated(angle)
player_controller.gd:103   return hand_anchor - Vector2(32.0, 32.0)
```
Falsifikation: Aendert sich der Bildfehler mit dem Skin (`apply_profile`), aber nicht mit
der Zielrichtung ⇒ H1 haelt. Bleibt er bei jedem Skin konstant 0 ⇒ H1 ist tot.

### H2 — „Zweiter Feuerweg feuert ohne Blickachse und ohne Cooldown"  *(Rang B)*
Dasselbe Feuer-Bit erzeugt zwei Schussquellen: das Input-Bit (`mp_net.gd:501-507`,
mit `_update_facing_visuals()` **vor** `_shoot`) und Ereignis 10
(`gm_mp_events.gd:301-310`, **ohne** `_update_facing_visuals()`, **ohne** `can_shoot`).
Der Event-Schuss startet damit an der Hand der **alten** Achse (bis 2 × 24 = 48 px
senkrecht zur gezeichneten Waffe) und feuert auch mitten im Cooldown.
```
gm_mp_events.gd:306          p.set("facing_direction", Vector2(float(daten.get("ax",1.0)), float(daten.get("ay",0.0))))
gm_mp_events.gd:307-308      if p.has_method("_shoot"): p.call("_shoot")
mp_net.gd:505-507            fig.set("facing_direction", _z.normalized()) / fig.call("_update_facing_visuals") / fig.call("_shoot")
player_controller.gd:682-687 _shoot() prueft `can_shoot` NICHT (setzt es nur auf false)
```
Falsifikation: Zaehlt man im sichtbaren Lauf Projektile pro Tipp (Bild!) und Logzeilen
`[MP][SCHUSS] ... richtung=` (Event-Pfad) gegen `[MP][FEUER]` (Input-Pfad): bleibt pro
Tipp genau **ein** Projektil und `richtung=` bei 0, ist H2 tot.
Vorbelastung: im Vorlauf war `richtung=` nur **2×** bei **76** Input-Schuessen
(`geraet_final_srv.log`, s. §3.3) — H2 erklaert damit hoechstens Einzelfaelle.

### H3 — Kontrollhypothese „Frame-Reihenfolge" (soll 0 ergeben)
Der Autoload `MpNet` tickt vor dem Szenen-`_process`; `_mp_sync` schreibt die Figur
**nach** dem Schuss. Prediction: Ursprung = Knotenposition des Vorbild-Frames,
Fehler ≤ `SPEED/60` = **2,7 px** bei 160 px/s, exakt **0** im Stand.
```
mp_net.gd:507                      fig.call("_shoot")        (im Autoload-Tick)
game_manager.gd:296-297            if NetManager.mp_modus: _mp_sync()
gm_mp_events.gd:400                (node as Node2D).global_position = ziel
```
Falsifikation: Jeder gemessene Versatz > 5 px im Stand widerlegt H3 **und** jede reine
Ursprungs-Hypothese — dann ist es Bild (H1) oder ein fremdes Projektil.

---

## 3. Messvorschlag — entscheidet am SICHTBAREN FENSTER

Headless-Zahlen entscheiden hier nichts. Alles wird **im Bild** gemessen und mit genau
einer nicht-tautologischen Logzeile gegengelesen.

### 3.1 Aufbau
1. Zwei Fenster **ohne Handy**: Rolle BILDSCHIRM (Host) + Rolle SPIELER (Client),
   beide 1920×1080 (Zoom-Beleg `[KAM][ASPECT] ... zoom=1.60`).
2. Client-Fenster zeigt nur HUD (erwartet `[KERN][CLIENT-RUN] welt=false`) — die Welt
   wird **nur** im Host-Fenster beurteilt.
3. Diag (Kopf-Aufgabe, nicht Teil dieses Auftrags): beim Spawn des Projektilknotens
   **nach** `add_child`, genau eine Zeile pro Schuss:
   ```
   [S2][URSPRUNG] n=<nr> tick=<Engine.get_frames_drawn()> proj=(x,y) fig=(x,y)
                  hand=(x,y) hand_rot=<rad> sprite_rect=<rect> aim=<rad> weg=<px> skin=<rig>
   ```
   `proj` = `(proj as Node2D).global_position` **des Projektils**, `hand` =
   `weapon_holder.global_position`, `sprite_rect` = `sprite.get_global_rect()`.
   `fig` darf **nicht** gegen `hand` verglichen werden (das war der tautologische Fehler,
   §5). Zusaetzlich pro Schuss ein PNG des Host-Viewports im **ersten** Frame nach dem Spawn
   (`get_viewport().get_texture().get_image().save_png(...)`).

### 3.2 Vier Messlagen (je 3 Schuesse, Bild + Logzeile)
| Lage | Ablauf | erwartete Zahlen je Hypothese |
|---|---|---|
| L1 Stand | stehen, 3× feueren | H1: konstant; H3: 0 px |
| L2 Laufen | seitlich laufen, 3× feueren | H3: 2–3 px **in** Laufrichtung |
| L3 Achswechsel | Stick nach rechts, loslassen, sofort feueren (90° zur letzten Achse) | H2: bis 48 px **senkrecht** zur Waffe + evtl. 2. Projektil |
| L4 Skin | Profil/Skin wechseln (`rig`>0), L1 wiederholen | H1: Fehler aendert sich mit `skin=` |

### 3.3 Entscheidungsregel (am Bild, nicht am Log)
Im PNG pro Schuss messen: Abstand **Waffenende → Projektilmitte** im ersten Frame.
- **≤ 8 px in allen vier Lagen** ⇒ Ursprung ist in Ordnung; die Meldung betrifft dann
  ein fremdes Projektil (Gegnerball) oder das Handy ohne Schuss-Feedback. → H1/H2/H3 tot,
  neuer Punkt noetig.
- **≈ 16 px, unabhaengig von Achse und Skin** ⇒ H1 (Flash 40 vs. Start 24).
- **aendert sich mit `skin=`, nicht mit der Achse** ⇒ H1 (Skin-`hand_anchor`).
- **bis ~48 px senkrecht zur Waffe, nur in L3, dabei 2 Projektile** ⇒ H2.
- **2–3 px nur in L2** ⇒ H3 (harmlos, nicht der gemeldete Fehler).

### 3.4 Zusatz-Gegenprobe (ohne Code-Aenderung)
Zaehlen im selben Lauf: `[MP][FEUER]`-Zeilen (Input-Pfad, jeder 5.) vs.
`[MP][SCHUSS] ... richtung=` (Event-Pfad, jede Ausfuehrung). Verhaeltnis ≈ 76:2 ⇒ H2
unwahrscheinlich; Verhaeltnis ≈ 1:1 je Tipp ⇒ H2 sofort bestaetigt.

---

## 4. Befund: der Kosmetik-Pfad ist im mp-Kern tot (kein Kandidat)

Nicht nur theoretisch: in 76 Schuessen wurde **kein** Spiegelungs-Log geschrieben.
- `grep -ac "COOP\]\[SHOT" logs_b18812/b196_4_srv.log` → **0**; `b196_4_cli.log` → **0**;
  `geraet_final_srv.log` → **0**. `notify_shot` verlangt `coop_host`
  (`gm_mp_sync.gd:826`), das im Kern-Pfad nicht gesetzt ist (`game_manager.gd:590-591`).
- `grep -ac "COOP\]\[PRED" logs_b18812/b196_4_cli.log` → **0** (keine Vorhersage-Korrektur
  protokolliert, weil die Client-Figur unsichtbar ist und kein Schuss ankommt).
- Selbst wenn gespiegelt wuerde: der Client legt das Projektil in `ysort`
  (`gm_mp_client.gd:263`), und `ysort` ist auf dem Handy unsichtbar
  (`gm_mp_events.gd:245`). Zusaetzlich wuerde der eigene Slot wegen
  `_client_fires_locally = true` (`gm_state.gd:163`) verworfen (`gm_mp_client.gd:237-238`).

⇒ **Das Handy bekommt heute gar keine Schuss-Optik.** Wer einen Schuss sieht, sieht den
Host. Damit ist die „Kosmetik am Handy"-Erzaehlung aus frueheren Runden erledigt.

---

## 5. Widerlegte fruehere Behauptungen

1. **`[MP][SCHUSS] slot=2 ursp=(983,686) figur=(988,697) d=12.0` ist KEIN Beleg fuer den
   sichtbaren Schussort.** `ursp` war `weapon_holder.global_position`, `fig` war
   `fig.global_position` — Kind vs. Eltern desselben Nodes. Der Abstand ist per Definition
   genau `_hand_offset()` (Default 24 px, hier 12 px durch Skin). Die Zeile kann nur
   beweisen, dass `_hand_offset` gilt; sie kann keinen Bildfehler widerlegen.
   (Zusaetzlich: die Zeile existiert im Code **nicht mehr** — `grep -rn "ursp"` in
   `project/scripts` → 0 Treffer; uebrig ist nur `gm_mp_events.gd:309` mit `richtung=`.)

2. **Die 16×1:1-Nachbarschaft `[MP][FEUER]` → `[MP][SCHUSS]` im Log beweist keine
   Doppel-Schuss-Kanone.** Zaehlung (Skript ueber `geraet_final_srv.log`): 16 `[MP][FEUER]`
   (jeder 5. Schuss von 76), 16 `[MP][SCHUSS]`, **16/16 mit Abstand 1 Zeile**. Haetten
   Input-Pfad (76×) und Event-Pfad (unabhaengig) getrennt gefeuert, waere diese Paarung
   unmoeglich. Also stand die Messzeile **im selben Codeblock** wie `[MP][FEUER]`
   (`mp_net._server_tick`, wie in BUGLISTE B196-4 beschrieben) — nicht im Event-Pfad.
   Der Event-Pfad ist an `richtung=` messbar und kam **2×** vor.

3. **„Global/lokal gemischt in `player_controller.gd:714/722`" (erste B196-4-These)** —
   bleibt falsch. `get_parent()` der Figur ist `ysort` (`game_manager.gd:856`), `ysort`
   ist ein transformloser `Node2D` (`create_scenes.gd:194-197`), und `ysort` bekommt
   nirgends eine Position/Skalierung (`grep "ysort.position|ysort.scale"` → 0 Treffer).
   Lokal == global.

4. **„Der Nutzer sieht das Projektil am Handy"** — widerlegt: Welt aus
   (`gm_mp_events.gd:245`, `[KERN][CLIENT-RUN] welt=false`), HUD-only-Screenshot
   `logs_b18812/handy_fight_196.png`. Jede Messung am Handy-Bild misst nichts.

5. **„Rote Kugeln waren Monster-Projektile (`spawn_api.gd:56`)"** — nicht widerlegt, aber
   auch **nicht** belegt. Im Zoom von `geraet_final_sichtbar.png` liegt die weisse Kugel
   neben der Figur ~55 px **unter** der Waffenachse — sie ist damit nicht der Schuss
   dieser Figur. Das stuetzt die These „fremde Projektile im Bild", ist aber eine
   Einzelaufnahme und kein Beweis.

---

## 6. Was als naechstes zu tun ist (Kopf entscheidet)

1. Diag-Zeile aus §3.1 **plus** PNG-Schuss einfuegen (Kopf, nicht Kind).
2. L1–L4 am sichtbaren Fenster fahren, Bilder archivieren, Entscheidungsregel §3.3 anwenden.
3. Erst danach genau **ein** Fix. Kandidaten in Reihenfolge der Wahrscheinlichkeit:
   a) `_spawn_muzzle_flash` auf `_hand_offset()` statt `(40,0)` ziehen (H1, 16 px),
   b) `gm_mp_events.gd:301-310`: `_update_facing_visuals()` vor `_shoot()` + Cooldown-Pruefung (H2),
   c) Skin-`hand_anchor` gegen die Skin-Textur kalibrieren (H1, Skin-Variante).
4. Kein `[x]` in `COUCH_GATE.md`/`BUGLISTE.md` vor dem Bild-Beleg.
