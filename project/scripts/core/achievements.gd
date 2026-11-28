extends RefCounted

# v1.63 (SPEC_V163 Block B4-B6): Erfolge (Achievements).
# Reine Daten + Rechenregeln, kein Knoten. Wird per preload eingebunden
# (kein class_name, damit der Klassen-Cache beim headless-Start nicht fehlt).
#
# Eine Quelle je Wert: `wert` kommt IMMER aus dem Spielfeld-Zustand (Profile,
# Zaehler), nie aus einer zweiten Formel. Der Game-Manager fragt hier nur die
# Liste ab und bucht die Belohnung.

const DEFS := [
	{ "id": "erste_kiste",   "name": "ERSTE KISTE",      "ziel": 1,     "gold": 500,  "text": "Oeffne deine erste Kiste." },
	{ "id": "zehn_kisten",   "name": "KISTEN-SAMMLER",   "ziel": 10,    "gold": 1000, "text": "Oeffne zehn Kisten." },
	{ "id": "level5",        "name": "AUFSTEIGER",       "ziel": 5,     "gold": 500,  "text": "Erreiche Spieler-Level 5." },
	{ "id": "level10",       "name": "VETERAN",          "ziel": 10,    "gold": 1000, "text": "Erreiche Spieler-Level 10." },
	{ "id": "level20",       "name": "LEGENDE",          "ziel": 20,    "gold": 2000, "text": "Erreiche Spieler-Level 20." },
	{ "id": "erste_1000_kills", "name": "AUFRAEUMER",    "ziel": 1000,  "gold": 800,  "text": "Besiege 1 000 Gegner." },
	{ "id": "zehntausend_kills", "name": "SCHLACHTER",   "ziel": 10000, "gold": 2000, "text": "Besiege 10 000 Gegner." },
	{ "id": "alle_karten",   "name": "WELTENREISENDER",  "ziel": 4,     "gold": 1500, "text": "Schalte alle vier Karten frei." },
	{ "id": "fuenf_skins",   "name": "GARDEROBE",        "ziel": 5,     "gold": 800,  "text": "Besitze fuenf Skins." },
	{ "id": "drei_chals",    "name": "HERAUSFORDERER",   "ziel": 3,     "gold": 1200, "text": "Gewinne drei Challenges." },
	{ "id": "hundert_runs",  "name": "STAMMGAST",        "ziel": 100,   "gold": 1000, "text": "Beende 100 Runs." },
	{ "id": "boss_ohne_treffer", "name": "UNBERUEHRT",   "ziel": 1,     "gold": 1500, "text": "Lege einen Boss, ohne getroffen zu werden." },
]


static func by_id(id: String) -> Dictionary:
	for d in DEFS:
		if str(d["id"]) == id:
			return d
	return {}


static func leer() -> Dictionary:
	# Startzustand: alle Erfolge offen, Fortschritt 0.
	var out: Dictionary = {}
	for d in DEFS:
		out[str(d["id"])] = { "wert": 0, "frei": false }
	return out


static func fortschritt_text(d: Dictionary, wert: int) -> String:
	var ziel: int = int(d["ziel"])
	if wert >= ziel:
		return "geschafft"
	return "%d / %d" % [wert, ziel]
