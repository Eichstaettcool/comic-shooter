# biom_ice.gd - v1.89 (A7-S1): Eis-Daten aus map_generator.gd.
# Palette + Prop-Gamma.
class_name BiomIce
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

const PALETTE := {
	"light": Color(0.80, 0.90, 0.98), "dark": Color(0.66, 0.80, 0.94),
	"grid": Color(0.35, 0.55, 0.75, 0.18),
	"speck_a": Color(0.92, 0.97, 1.0, 0.60), "speck_b": Color(0.60, 0.78, 0.95, 0.45),
	"plant": Color(0.40, 0.62, 0.75, 0.85),
	"flower_a": Color(1.0, 1.0, 1.0), "flower_b": Color(0.75, 0.92, 1.0),
	"tree": "pine", "rock": "ice_rock"
}

const GAMMA := 0.92
