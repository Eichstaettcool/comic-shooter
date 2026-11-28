# biom_erde.gd - v1.89 (A7-S1): Erde/Wiese-Daten aus map_generator.gd.
# Palette (BIOMES["meadow"]) + Prop-Gamma, Gelaende/Cluster (PLANET_TERRAIN["earth"]).
class_name BiomErde
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

# GAMMA gilt fuer "earth" UND "meadow" (PROP_GAMMA kennt beide Schluessel).
const PALETTE := {
	"light": Color(0.60, 0.85, 0.50), "dark": Color(0.45, 0.70, 0.35),
	"grid": Color(0.25, 0.45, 0.20, 0.20),
	"speck_a": Color(0.30, 0.55, 0.28, 0.55), "speck_b": Color(0.75, 0.95, 0.60, 0.45),
	"plant": Color(0.20, 0.45, 0.18, 0.85),
	"flower_a": Color(1.0, 0.45, 0.60), "flower_b": Color(1.0, 0.90, 0.30),
	"tree": "tree", "rock": "rock"
}

const GAMMA := 0.90

const TERRAIN := {
	"ground": "checker",
	"river": true,
	# v1.88 (B188-11): Grasbueschel auf der Erde komplett aus (Nutzerabnahme
	# 25.11.: "haesslicher Bambus", gruene Flecken im Winter). Kuerbisse bleiben.
	"plants": false, "plant_dens": 7, "flowers": true, "flower_tex": "", "flower_dens": 9, "fern_clusters": 0,
	"obstacles": [
		# Runde 63: Wiese war zu leer (76 Baeume auf der ganzen Karte).
		# Mehr Baeume, mehr Steine, mehr Blueten als Farbtupfer.
		{ "kind": "tree", "tex": "tree", "clusters": 96, "smin": 0.9, "smax": 1.25,
		  "radius": 12.0, "rbase": 11.0, "yoff": 12.0, "foot": true, "footat": 0.9, "cmin": 1, "cmax": 2 },
		# v1.88 (B188-11): pbush-Straeucher raus - grüne Flecken auf Schnee,
		# Nutzerabnahme 25.11. ("haesslicher Bambus"). Baeume/Steine bleiben.
		{ "kind": "rock", "tex": "rock", "clusters": 56, "smin": 0.8, "smax": 1.3,
		  "radius": 10.0, "rbase": 9.0, "yoff": 6.0, "cmin": 1, "cmax": 2 },
		# Runde 26: Blueten als Farbtupfer
		{ "kind": "rock", "tex": "jflower", "clusters": 18, "smin": 0.8, "smax": 1.2,
		  "radius": 4.0, "rbase": 4.0, "yoff": 4.0, "cmin": 2, "cmax": 4 },
		{ "kind": "rock", "tex": "jflower", "texs": ["jflower", "jflower_pink", "jflower_yellow", "jflower_blue"],
		  "clusters": 12, "smin": 0.9, "smax": 1.3,
		  "radius": 3.0, "rbase": 0.0, "yoff": 3.0, "cmin": 2, "cmax": 5 },
		# v1.42 (P7.5): Steinfelder - Gruppen aus 2-5 Steinen verschiedener
		# Groesse und Form (5 Varianten), damit ein "Feld" erkennbar ist.
		{ "kind": "rock", "tex": "stone_v0",
		  "texs": ["stone_v0", "stone_v1", "stone_v2", "stone_v3", "stone_v4"],
		  "clusters": 22, "smin": 0.30, "smax": 0.75,
		  "radius": 9.0, "rbase": 8.0, "yoff": 6.0, "cmin": 2, "cmax": 5, "feld": true }
	]
}
