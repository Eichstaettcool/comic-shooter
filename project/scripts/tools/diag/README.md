# diag — Ein Modus, eine Datei

Neue Diagnose-Laeufe kommen **nicht** mehr in `../lan_diag_tmp.gd` (Historie:
16.000 Zeilen). Die einzige Klammer zum Monolithen ist der Link-Block oben in
dessen `_run()`:

```
COMIC_LANTEST=<modus>  ->  ResourceLoader.exists("res://scripts/tools/diag/diag_<modus>.gd")
```

Existiert die Datei, wird sie instanziert, `start(gm)` aufgerufen, fertig.
Der Monolith macht bei verlinkten Modi **nichts** mehr — kein Import, kein
Registrieren, keine Pflegenummer.

## Vertrag fuer jede diag-Datei

- Dateiname: `diag_<modus>.gd` (klein, ohne Sonderzeichen) — der Modusname ist
  der Teil zwischen `diag_` und `.gd`.
- `extends Node`, `func start(g: Node)`: nimmt die Game-Manager-Referenz an.
- Die Datei beendet den Prozess **selbst** (`get_tree().quit()`), nach einem
  klaren End-Beleg (`[MODUS][ENDE]` o. a.).
- Konfiguration **nur ueber Umgebungsvariablen** mit `COMIC_`-Praefix;
  Defaultwerte so, dass ein einziger Aufruf ohne Params schon laeuft.
- Erste Comment-Zeile: was der Modus beweist, wie er aufgerufen wird, welche
  Belegzeile am Ende erwartet wird. Ein Fremder muss die Datei starten koennen
  ohne diesen Chat.
- Belegzeilen im Projektformat `[MODUL][AKTION] key=wert` — der Shell-Beweis
  ist immer ein grep auf genau diese Zeilen.

## Vorhandene Modi

| Modus | Beweis | Belegzeile |
|-------|--------|-----------|
| warm187 | B186-6: Warm-Slot laeuft ab, naechster Gast erbt den Sitz | `[MP][WARM] abgelaufen slot=N sitz_frei=true` + `[WARM187][GAST] rolle=gast2 slot=N wiederverwendet=true` |
| waffe187 | v1.87-Rest 1: Handy-HUD zeigt die Waffe des Sitzes (echter Couch-Pfad bis Run) | `[HANDYHUD][WAFFE] slot=N text=PISTOLE quelle=snapshot_shop` |

## Gruppen-Module (v1.88, SPEC A2)

Alt-Modi wohnen in Gruppendateien, verlinkt ueber das `gruppen`-Dict im
Link-Block (Modus -> Gruppe, Aufruf `start(gm, mode)`):

| Datei | Inhalt | Modi |
|---|---|---|
| `diag_checks.gd`   | Prueflaeufe 15x/16x (bal, chest-152, hat, skins, langate, gold/xp/biom) | 49 |
| `diag_checks18.gd` | Prueflaeufe 17x/18x (maps, kachel, couch186, neustart188, disco188, vegi188) | 37 |
| `diag_alt141.gd`   | Alt-Cluster 141-144 (mksetup, pause, ui142, walk143, shop144, chest144) | 26 |
| `diag_c148.gd`     | Cluster 146c-173 (icon146c, wheel148/170, shop148, v148*, chalicons, shadow173, audio171) | 23 |
| `diag_tex.gd`      | Tex/Hut/Collection/Chest-Mess-Cluster (iou, hatfit, headmeas, dcheck, coll, chestskip, rounds/boss*, menu/shop/stats141) | 31 |
| `diag_base.gd`     | gemeinsame Basis: gm, mode, SHOT_DIR, WM, _shot/_sheet/_tex_img/_shot_crop/_diag_*/_bot_env/_alpha_mask/_iou/_rgb_dist/_hat_metrics/_nav_hit | — |

Regeln: Gruppendateien extenden `diag_base.gd`; **LF-Zeilenenden** (CRLF =>
"Stray carriage return"); Monolith-Schnitte nur in Python mit io.open(newline=
"\n"); Reihenfolge jedes Schnitts: erst Region loeschen, dann Zweige, dann
gruppen-Dict; danach immer Boot-Check + 1-2 Modi-Stichproben.
