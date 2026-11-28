# kachel_werte.gd - v1.89 (A7-S1): Kachelfugen- und Schatten-Masszahlen
# aus map_generator.gd. Reine Tabellen; _kachel_fuge/_luminanz bleiben im
# Generator.
class_name KachelWerte
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

# v1.77 (B): Kachelfugen im BODENBILD (kein Overlay-Sprite - das Raster ist seit
# v1.73 aus). ZWEI Stufen: die grobe Platte (KACHEL_KANTE) und darin eine feine
# Unterteilung (KACHEL_FEIN_KANTE), die deutlich schwacher ist. Volt bringt seine
# Plattenfuge schon selbst mit (11 Tiles, voller Farbwechsel) und bekommt keine
# zweite grobe Fuge darueber.
# v1.77b: Groessen von 16/13/14 auf 8 herunter - 512 px wirkten wie ein Brett,
# gefordert war "klein, aber groesser als ein Prop" (Props sind 40-90 px).
const KACHEL_KANTE := { "checker": 8, "regolith": 8, "dunes": 8, "canopy": 8, "junglefloor": 8, "voltgrid": 11 }
const KACHEL_FEIN_KANTE := { "checker": 4, "regolith": 4, "dunes": 4, "canopy": 4, "junglefloor": 4, "voltgrid": 0 }
const KACHEL_FUGE_EIGEN := ["voltgrid"]
# Soll-Abstand der Helligkeit (0-255) zwischen Fugenband und Kachelmitte.
const KACHEL_DELTA := 22.0
# Anteil, mit dem die Fuge ueber den weichgezeichneten Boden gelegt wird. Unter 1.0,
# damit im Band noch etwas Bodentextur stehen bleibt (keine gemalte Leiste).
const KACHEL_MISCH := 0.75
# Feine Stufe: halb so tief, damit sie als Struktur liest und nicht als zweites Gitter.
const KACHEL_FEIN_DELTA := 11.0
const KACHEL_FEIN_MISCH := 0.40
# Sehr leichte Helligkeitsvariation je Kachel (+-3 %) - nimmt der Flaeche das
# Plastikflache. Genau das macht den Volt-Boden lebendig.
const KACHEL_VAR := 0.03

# v1.73 (A1-A5): Schatten sind eigene Sprites; Masse der Radialtextur.
const SHADOW_TEX := 64
const SHADOW_BREITE_FAKTOR := 0.40
const SHADOW_HOEHE_FAKTOR := 0.34

# 8er-Nachbarschaft (Fluss-Ufer).
const nahes8 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]
