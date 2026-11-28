# biom_lava.gd - v1.89 (A7-S1): Lava-Daten aus map_generator.gd.
# Palette + Prop-Gamma.
class_name BiomLava
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

const PALETTE := {
	"light": Color(0.32, 0.22, 0.24), "dark": Color(0.24, 0.16, 0.18),
	"grid": Color(0.55, 0.22, 0.15, 0.25),
	"speck_a": Color(0.55, 0.20, 0.12, 0.55), "speck_b": Color(1.0, 0.55, 0.15, 0.45),
	"plant": Color(0.45, 0.18, 0.12, 0.85),
	"flower_a": Color(1.0, 0.50, 0.15), "flower_b": Color(0.95, 0.75, 0.25),
	"tree": "dead_tree", "rock": "lava_rock"
}

const GAMMA := 0.90
