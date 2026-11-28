# biom_jungle.gd - v1.89 (A7-S1): Dschungel-Daten (stillgelegt, bleiben vollstaendig)
# aus map_generator.gd.
# Palette + Prop-Gamma, Schattenfarbe + Gelaende/Cluster.
class_name BiomJungle
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Biomdaten bleiben vollstaendig
# erhalten (Farben, Props, Bodenmuster "canopy"), der Pfad ist in game_manager.gd
# gesperrt. Rueckkehr = SeasonsModule.JUNGLE_AKTIV auf true.
const PALETTE := {
	"light": Color(0.26, 0.54, 0.28), "dark": Color(0.16, 0.40, 0.20),
	"grid": Color(0.10, 0.28, 0.12, 0.25),
	"speck_a": Color(0.14, 0.38, 0.16, 0.55), "speck_b": Color(0.55, 0.85, 0.40, 0.40),
	"plant": Color(0.10, 0.35, 0.14, 0.90),
	"flower_a": Color(1.0, 0.75, 0.20), "flower_b": Color(0.95, 0.35, 0.65),
	"tree": "palm", "rock": "bush"
}

const GAMMA := 0.88
const SCHATTEN := Color(0.04, 0.05, 0.04, 1.00)

const TERRAIN := {
	"ground": "canopy",
	"river": true,
	# Runde 26: weichere Töne + keine dunklen Grasbueschel (Nutzerfeedback)
	"plants": false, "flowers": true, "flower_tex": "mushroom", "flower_dens": 26, "fern_clusters": 0,
	"obstacles": [
		# Runde 18: Dschungel nach den Referenzbildern des Nutzers
		# (runde Wolkenkronen, Palmen, Trauerweide, seltener Urbaum) - bewusst
		# NICHT so dicht wie in der Vorlage, damit man noch kaempfen kann
		{ "kind": "tree", "tex": "jtree_round", "clusters": 18, "smin": 0.42, "smax": 0.70,
		  "radius": 26.0, "rbase": 26.0, "yoff": 46.0, "foot": true, "footat": 0.90, "cmin": 1, "cmax": 2 },
		{ "kind": "tree", "tex": "jtree_tall", "clusters": 12, "smin": 0.44, "smax": 0.72,
		  "radius": 22.0, "rbase": 22.0, "yoff": 52.0, "foot": true, "footat": 0.92, "cmin": 1, "cmax": 2 },
		# Runde 57: Palme als echte Bilddatei (CC0 Kenney, gruen abgestimmt
		# + schwarze Kontur). hmin/hmax = gewuenschte Hoehe auf dem Schirm.
		{ "kind": "tree", "tex": "jpalm_png", "clusters": 10, "smin": 0.48, "smax": 0.78,
		  "hmin": 104.0, "hmax": 152.0,
		  "radius": 20.0, "rbase": 20.0, "yoff": 56.0, "foot": true, "footat": 0.90, "cmin": 1, "cmax": 2 },
		{ "kind": "tree", "tex": "jtree_willow", "clusters": 7, "smin": 0.42, "smax": 0.66,
		  "radius": 24.0, "rbase": 24.0, "yoff": 44.0, "foot": true, "footat": 0.90, "cmin": 1, "cmax": 1 },
		{ "kind": "tree", "tex": "jtree_ancient", "clusters": 3, "smin": 0.55, "smax": 0.85,
		  "radius": 34.0, "rbase": 34.0, "yoff": 52.0, "foot": true, "footat": 0.90, "cmin": 1, "cmax": 1 },
		{ "kind": "tree", "tex": "bamboo", "clusters": 10, "smin": 1.0, "smax": 1.55,
		  "radius": 12.0, "rbase": 9.0, "yoff": 42.0, "cmin": 3, "cmax": 5 },
		# Runde 57: Buesche als echte Bilddateien (zwei Varianten, per texs gemischt)
		{ "kind": "rock", "tex": "jbush_big_png", "texs": ["jbush_big_png", "jbush_small_png"],
		  "clusters": 14, "smin": 0.55, "smax": 0.95, "hmin": 38.0, "hmax": 66.0,
		  "radius": 12.0, "rbase": 12.0, "yoff": 10.0, "cmin": 2, "cmax": 3 },
		# Runde 57: Blaetterhaufen auf dem Boden (nur Deko, keine Kollision)
		{ "kind": "rock", "tex": "jleafpile", "clusters": 9, "smin": 0.48, "smax": 0.78,
		  "radius": 10.0, "rbase": 0.0, "yoff": 0.0, "cmin": 2, "cmax": 4 },
		{ "kind": "rock", "tex": "fern", "clusters": 12, "smin": 0.8, "smax": 1.3,
		  "radius": 8.0, "rbase": 8.0, "yoff": 14.0, "cmin": 2, "cmax": 3 },
		{ "kind": "rock", "tex": "jvine", "clusters": 8, "smin": 0.7, "smax": 1.1,
		  "radius": 6.0, "rbase": 0.0, "yoff": -40.0, "cmin": 1, "cmax": 2 },
		{ "kind": "rock", "tex": "jmushroom_brown", "texs": ["jmushroom_brown", "jmushroom_brown", "jmushroom_red"],
		  "clusters": 7, "smin": 0.7, "smax": 1.2,
		  "radius": 5.0, "rbase": 5.0, "yoff": 6.0, "cmin": 2, "cmax": 5 },
		{ "kind": "rock", "tex": "jreed", "clusters": 7, "smin": 0.7, "smax": 1.1,
		  "radius": 5.0, "rbase": 5.0, "yoff": 6.0, "cmin": 2, "cmax": 4 },
		{ "kind": "rock", "tex": "jrock", "clusters": 10, "smin": 0.6, "smax": 1.0,
		  "radius": 12.0, "rbase": 12.0, "yoff": 6.0, "cmin": 1, "cmax": 3 },
		{ "kind": "rock", "tex": "jflower", "texs": ["jflower", "jflower_pink", "jflower_yellow", "jflower_blue"],
		  "clusters": 15, "smin": 0.7, "smax": 1.1,
		  "radius": 4.0, "rbase": 4.0, "yoff": 4.0, "cmin": 2, "cmax": 4 }
	
	]
}
