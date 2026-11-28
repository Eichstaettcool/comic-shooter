# biom_mars.gd - v1.89 (A7-S1): Mars-Daten aus map_generator.gd.
# Palette + Prop-Gamma, Schattenfarbe + Gelaende/Cluster.
class_name BiomMars
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

const PALETTE := {
	"light": Color(0.74, 0.38, 0.28), "dark": Color(0.58, 0.27, 0.20),
	"grid": Color(0.35, 0.12, 0.08, 0.25),
	"speck_a": Color(0.45, 0.18, 0.12, 0.55), "speck_b": Color(0.95, 0.62, 0.42, 0.40),
	"plant": Color(0.50, 0.24, 0.16, 0.85),
	"flower_a": Color(1.0, 0.55, 0.25), "flower_b": Color(0.85, 0.35, 0.20),
	"tree": "mars_rock", "rock": "mars_crater"
}

const GAMMA := 0.88
const SCHATTEN := Color(0.10, 0.05, 0.04, 0.95)

const TERRAIN := {
	"ground": "regolith",
	# v1.88: Mars hatte GAR keine Boden-Deko - der Boden war leer.
	# Statt Gras stehen hier kleine Felsbrocken (mars_small_*).
	"plants": true, "plant_tex": "mars_small_2", "plant_dens": 6,
	"flowers": false, "flower_tex": "", "fern_clusters": 0,
	"obstacles": [
		# RIESIGE Felsen aus echten Bilddateien (res://assets/rocks/, CC0 Kenney-Meteoriten
		# auf Mars-Rostorange umgefaerbt). Keine gezeichneten Krater/Wolken mehr.
		{ "kind": "tree", "tex": "mars_big_1", "texs": ["mars_big_1", "mars_big_2", "mars_big_3", "mars_big_4"],
		  "clusters": 13, "smin": 0.34, "smax": 0.62, "radius": 74.0, "rbase": 70.0, "yoff": 44.0, "cmin": 1, "cmax": 2 },
		{ "kind": "tree", "tex": "mars_big_3", "texs": ["mars_big_1", "mars_big_2", "mars_big_3", "mars_big_4"],
		  "clusters": 9, "smin": 0.30, "smax": 0.52, "radius": 66.0, "rbase": 62.0, "yoff": 40.0, "cmin": 1, "cmax": 2 },
		{ "kind": "rock", "tex": "mars_mid_1", "texs": ["mars_mid_1", "mars_mid_2", "mars_mid_3", "mars_mid_4"],
		  "clusters": 30, "smin": 0.34, "smax": 0.64, "radius": 46.0, "rbase": 44.0, "yoff": 24.0, "cmin": 1, "cmax": 3 },
		{ "kind": "rock", "tex": "mars_small_1", "texs": ["mars_small_1", "mars_small_2", "mars_small_3", "mars_small_4"],
		  "clusters": 34, "smin": 0.30, "smax": 0.55, "radius": 26.0, "rbase": 30.0, "yoff": 14.0, "cmin": 1, "cmax": 4 }
	]
}

const OBST_KLAR := Color(1, 1, 1)
const OBST_STAUB := Color(1, 1, 1)
const OBST_DAEMMERUNG := Color(1, 1, 1)
const SAISON_OBST := { "klar": OBST_KLAR, "staub": OBST_STAUB, "daemmerung": OBST_DAEMMERUNG }
