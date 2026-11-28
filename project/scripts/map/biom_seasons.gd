# biom_seasons.gd - v1.89 (A7-S1): Jahreszeit-Tabellen aus map_generator.gd.
# Basiswerte; die Volt-/Mars-Zustaende stehen in biom_volt.gd / biom_mars.gd.
class_name BiomSeasons
extends RefCounted

# Reine Daten (kein Node, kein Autoload). Werte zeichengleich aus
# map_generator.gd uebernommen (A7-S1); Rechenfunktionen bleiben dort.

const TINT := {
	"": Color(1, 1, 1),
	"spring": Color(1.00, 1.04, 0.98),
	"summer": Color(1.14, 1.04, 0.66),
	"autumn": Color(1.20, 0.86, 0.52),
	"winter": Color(1.00, 1.00, 1.00)
}

# Misch-Anteil Richtung Schneefarbe (Multiply kann nicht aufhellen)
# v1.80 (A2): Schnee gibt es nur auf der Erde. Mars-Zustaende (klar/sturm/
# daemmerung) und die Volt-Zustaende stehen hier bewusst NICHT drin - der
# Fallback 0.0 sorgt dafuer, dass dort nie Schnee liegt.
const MIX := { "": 0.0, "spring": 0.0, "summer": 0.0, "autumn": 0.0, "winter": 0.62,
	"klar": 0.0, "staub": 0.0, "daemmerung": 0.0 }

const MIX_COLOR := { "": Color(1, 1, 1), "spring": Color(1, 1, 1), "summer": Color(1, 1, 1),
	"autumn": Color(1, 1, 1), "winter": Color(0.93, 0.96, 1.0) }

# v1.72 (A1): Farbe je Jahreszeit fuer Props (Multiplikator). Die Zustaende
# darunter bleiben weiss.
const OBST_LEER := Color(1, 1, 1)
const OBST_FRUEHLING := Color(1.05, 1.12, 1.05)
const OBST_SOMMER := Color(1.06, 1.00, 0.70)
const OBST_HERBST := Color(1.18, 0.78, 0.42)
const OBST_WINTER := Color(0.80, 0.88, 1.00)
const OBST := { "": OBST_LEER, "spring": OBST_FRUEHLING, "summer": OBST_SOMMER,
	"autumn": OBST_HERBST, "winter": OBST_WINTER }

# v1.75: Im Winter steht ein KAHLER Baum auf der Karte, kein belaubter mit
# Schnee-Anstrich. Getauscht wird nur die Textur - Scale, Position und Offset
# bleiben unveraendert, deshalb schrumpft und springt nichts (Fehler aus v1.72).
const WINTER_TEXTUR := { "tree": "tree_winter" }
