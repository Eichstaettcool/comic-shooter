# Gemalte Skins (PNG) — so kommen sie ins Spiel

Jeder Skin kann **gemalt** statt generiert werden. Das Spiel prüft beim Laden
zuerst `res://assets/skins/`; liegt dort eine Datei, gewinnt sie gegen den
Zeichencode. Die Hut-Schicht und die Spielerfarbe bleiben unverändert.

## Dateiname

Beides geht, der Index ist die kürzere Form:

```
assets/skins/skin_17.png
assets/skins/skin_ninja-panzerschild.png
```

Zusätzlich `..._nw.png` (z. B. `skin_17_nw.png`) für die Fassung **ohne**
gezeichnete Waffe — die braucht das Spiel, wenn der Held die echte Waffe in
der Hand hält (sonst liegen zwei Waffen übereinander).

Die Indizes stehen in `project/scripts/texture/tex_draw.gd` → `RIG_NAMES`.

## Bildformat

| Punkt | Wert |
|---|---|
| Größe | **64 × 64 px**, quadratisch |
| Hintergrund | transparent (Alpha 0) |
| Format | PNG, RGBA |
| Kontur | dunkel, 2–3 px, Farbe `#14141a` |
| Licht | von **oben links** (wie alle anderen Figuren) |
| Palette | 8–12 Farben, je Material 3 Stufen (Basis, Schatten, Licht) |

## Ankerpunkte (damit Hüte und Waffen passen)

| Teil | Position |
|---|---|
| Kopfmitte | `(32, 20)`, Radius ~10 px |
| Augen | `y = 21–22`, links `x ≈ 27–30`, rechts `x ≈ 34–37` |
| Körpermitte | `(32, 36)` |
| Füße | bis `y ≈ 53` |
| Waffenhand | rechts, `x ≈ 45–56`, `y ≈ 30–38` |

Die Augen müssen **sichtbar** bleiben: das Spiel setzt Hüte darüber und prüft,
ob sie die Augen verdecken.

## Ablauf

1. Bild malen (GIMP, Krita, Blender, Pixelorama, Aseprite …).
2. Als PNG nach `project/assets/skins/` legen.
3. Einmal importieren: `./Godot.exe --headless --path project --import`
4. Starten — im Log steht dann
   `[SKIN][PNG] rig=17 name=NINJA-PANZERSCHILD datei=res://assets/skins/skin_17.png px=64x64 quelle=gemalt`

Fehlt die Datei, zeichnet das Spiel den Skin wie bisher selbst
(`[SKIN][PNG]` bleibt dann aus).

## Prüfwerkzeug

```
COMIC_LANTEST=skin164 ./Godot.exe --resolution 1920x1080 --position -3000,-3000 --path project
```

Erzeugt `screenshots/164-skins-farbe.png`, `-grau.png`, `-48px.png` und
`164-silhouetten.png` und misst die Ähnlichkeit (IoU) gegen alle anderen Skins.

## Vorlage und Palette (liegen hier im Ordner)

| Datei | Zweck |
|---|---|
| `vorlage_64x64.png` | 64×64 mit Hilfslinien: Kopfkreis (32/20, r 10), Torso-Rahmen, Augenlinie y=22, Fußlinie y=53, Waffenhand rechts. In Pixelorama als **zweite Ebene** öffnen, darüber malen, Hilfsebene am Ende ausblenden. |
| `palette_spiel.png` | Die Farben des Spiels (8 Shirt-/Hosentöne, Kontur, Haut, Schatten, Weiß) — in Pixelorama über *Palette → Import* laden. |

Beide Dateien haben absichtlich **kein** `skin_`-Präfix und werden vom Spiel ignoriert.
