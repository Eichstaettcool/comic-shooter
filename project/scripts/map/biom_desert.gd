# biom_desert.gd - v1.89 (A7-S1): Wueste-Daten aus map_generator.gd.
# Palette + Prop-Gamma + Gelaende/Cluster.
class_name BiomDesert
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

const PALETTE := {
	"light": Color(0.93, 0.82, 0.55), "dark": Color(0.84, 0.72, 0.45),
	"grid": Color(0.55, 0.42, 0.20, 0.18),
	"speck_a": Color(0.75, 0.62, 0.35, 0.55), "speck_b": Color(1.0, 0.95, 0.75, 0.45),
	"plant": Color(0.45, 0.55, 0.25, 0.85),
	"flower_a": Color(0.95, 0.55, 0.25), "flower_b": Color(0.90, 0.85, 0.55),
	"tree": "cactus", "rock": "rock_desert"
}

const GAMMA := 0.90

const TERRAIN := {
	"ground": "sand", "river": false,
	"plants": false, "flowers": true, "flower_tex": "", "flower_dens": 5, "fern_clusters": 0,
	# Felder wie im Erde-Eintrag: radius/rbase/yoff/foot/footat/cmin/cmax sind
	# Pflicht - ohne sie bricht der Platzierer mit "Invalid key cmin" ab.
	"obstacles": [
		{ "kind": "tree", "tex": "cactus", "clusters": 46, "smin": 0.85, "smax": 1.15,
		  "radius": 11.0, "rbase": 9.0, "yoff": 10.0, "foot": true, "footat": 0.9, "cmin": 1, "cmax": 3 },
		{ "kind": "rock", "tex": "rock_desert", "clusters": 60, "smin": 0.8, "smax": 1.3,
		  "radius": 8.0, "rbase": 0.0, "yoff": 2.0, "cmin": 2, "cmax": 4 },
		{ "kind": "rock", "tex": "rock_desert", "clusters": 22, "smin": 0.55, "smax": 0.85,
		  "radius": 5.0, "rbase": 0.0, "yoff": 1.0, "cmin": 2, "cmax": 5 },
	]
}
