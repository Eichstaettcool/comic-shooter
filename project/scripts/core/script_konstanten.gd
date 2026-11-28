# script_konstanten.gd — v1.88 (A3): Konstanten einer Script-VERERBUNGSKETTE lesen.
#
# Grund: seit dem A3-Split liegt der Zustand des Controllers in gm_state.gd und die
# Funktionen in den gm_*.gd-Dateien darunter. Godots get_script_constant_map() liefert
# aber NUR die Konstanten der einen Datei, in der man aufruft — fuer das Blett
# game_manager.gd ist die Map leer (gemessen: [KETTE][KONST] Blett_eigen=0).
# Wer also APP_VERSION, MAPS oder RIG_RARITY von aussen ueber die Script-Map liest,
# muss die Kette ablaufen. Das passiert hier, einmal, statt an sechs Aussenstellen.
#
# Kein class_name (Projektmuster): preload + statischer Aufruf.
extends RefCounted


static func kette(s: Script) -> Array:
	"""Alle Scripts der Kette, Blett zuerst."""
	var out: Array = []
	var k: Script = s
	while k != null:
		out.append(k)
		k = k.get_base_script()
	return out


static func karte(s: Script) -> Dictionary:
	"""Konstanten-Map ueber die ganze Kette; eigene Werte eines frueheren
	Scripts gewinnen nicht gegen den des Bletts (Blett zuerst gelesen)."""
	var out := {}
	for k in kette(s):
		var m: Dictionary = k.get_script_constant_map()
		for key in m.keys():
			if not out.has(key):
				out[key] = m[key]
	return out


static func hol(s: Script, key: String, def):
	var m := karte(s)
	return m[key] if m.has(key) else def
