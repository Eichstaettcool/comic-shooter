# biom_volt.gd - v1.89 (A7-S1): Volt-Daten (Elektro-Welt) aus map_generator.gd.
# Palette + Prop-Gamma, Schattenfarbe + Gelaende/Cluster.
class_name BiomVolt
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

# Runde 35: Elektro-Welt - dunkles Stahlblau mit gelben Energieleitungen
const PALETTE := {
	"light": Color(0.27, 0.30, 0.45), "dark": Color(0.17, 0.19, 0.30),
	"grid": Color(0.45, 0.50, 0.70, 0.22),
	"speck_a": Color(0.55, 0.60, 0.80, 0.50), "speck_b": Color(0.98, 0.86, 0.30, 0.45),
	"plant": Color(0.60, 0.66, 0.85, 0.80),
	"flower_a": Color(1.0, 0.85, 0.25), "flower_b": Color(0.55, 0.90, 1.0),
	"tree": "volt_pylon", "rock": "volt_capacitor"
}

const GAMMA := 0.78
const SCHATTEN := Color(0.02, 0.02, 0.03, 1.00)

const TERRAIN := {
	"ground": "voltgrid",
	"river": false,
	"plants": false, "flowers": false, "flower_tex": "", "flower_dens": 30, "fern_clusters": 0,
	"obstacles": [
		{ "kind": "tree", "tex": "volt_pylon", "clusters": 17, "smin": 0.50, "smax": 0.85,
		  "radius": 22.0, "rbase": 20.0, "yoff": 34.0, "foot": true, "footat": 0.90, "cmin": 1, "cmax": 1 },
		{ "kind": "tree", "tex": "volt_antenna", "clusters": 13, "smin": 0.50, "smax": 0.80,
		  "radius": 18.0, "rbase": 16.0, "yoff": 30.0, "foot": true, "footat": 0.90, "cmin": 1, "cmax": 1 },
		{ "kind": "rock", "tex": "volt_capacitor", "clusters": 28, "smin": 0.50, "smax": 0.95,
		  "radius": 17.0, "rbase": 16.0, "yoff": 14.0, "cmin": 1, "cmax": 3 },
		{ "kind": "rock", "tex": "volt_spool", "clusters": 22, "smin": 0.40, "smax": 0.75,
		  "radius": 15.0, "rbase": 14.0, "yoff": 12.0, "cmin": 1, "cmax": 2 },
		{ "kind": "rock", "tex": "volt_wreck", "clusters": 20, "smin": 0.45, "smax": 0.85,
		  "radius": 17.0, "rbase": 16.0, "yoff": 14.0, "cmin": 1, "cmax": 2 }
	]
}

const OBST_STURM := Color(0.86, 0.94, 1.18)        # Gewitter: kuehl-blaues Flackern
const OBST_UEBERLAST := Color(1.24, 0.72, 0.60)   # Ueberlast: gluehend rot
const OBST_BLACKOUT := Color(0.52, 0.54, 0.72)    # Blackout: dunkel und kalt
const OBST_NEBEL := Color(0.92, 0.96, 0.98)       # Nebel: milchig
const SAISON_OBST := { "sturm": OBST_STURM, "ueberlast": OBST_UEBERLAST, "blackout": OBST_BLACKOUT, "nebel": OBST_NEBEL }
