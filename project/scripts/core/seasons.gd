class_name SeasonsModule
extends RefCounted

# Runde 138: Jahreszeiten aus game_manager.gd
var host: Node = null

# v1.80 (A2): Mars hat KEINE Jahreszeiten - dort liegt kein Schnee, und Blueten
# im Frost sind Unsinn. Statt der vier Erd-Jahreszeiten hat Mars drei eigene
# Zustaende mit eigener Wirkung (Nutzerentscheidung 19.11.2026).
const MARS_STATES := [
	{ "id": "klar", "name": "KLARE SICHT", "desc": "Ruhige Luft, weiter Horizont - keine Mali",
	  "veg": 1.0, "speed": 1.0, "damage": 1.0, "loot": 1.0, "drift": 0.20, "ground_slow": 1.0,
	  "color": Color(0.95, 0.55, 0.30), "price": 0 },
	# WICHTIG (v1.80 Korrektur): Die ID ist "staub", NICHT "sturm". "sturm" ist bei
	# Volt belegt (dunkelblaues Gewitter) - mit derselben ID bekam Mars den blauen
	# Volt-Tint und einen dunkelblauen Boden.
	{ "id": "staub", "name": "STAUBSTURM", "desc": "Staubschleier, kurze Sicht - Gegner -10% Tempo, +25% Loot",
	  "veg": 1.0, "speed": 0.90, "damage": 1.0, "loot": 1.25, "drift": 0.24, "ground_slow": 0.97,
	  "color": Color(0.86, 0.55, 0.32), "price": 0 },
	{ "id": "daemmerung", "name": "DAEMMERUNG", "desc": "Kalte blaue Stunde, harte Schatten - Gegner +10% Tempo",
	  "veg": 1.0, "speed": 1.10, "damage": 1.0, "loot": 1.0, "drift": 0.18, "ground_slow": 1.0,
	  "color": Color(0.55, 0.60, 0.95), "price": 0 },
]


const SEASONS := [
	{ "id": "spring", "name": "FRUEHLING", "desc": "Dichte Blaetter, Blueten — ruhiger Start",
	  "veg": 1.0, "speed": 1.0, "damage": 1.0, "loot": 1.0, "drift": 0.0, "ground_slow": 1.0,
	  "color": Color(0.55, 0.95, 0.65), "price": 0 },
	{ "id": "summer", "name": "SOMMER", "desc": "Kahle, schuettere Baeume, Hitze — Gegner +10% Tempo",
	  "veg": 0.62, "speed": 1.10, "damage": 1.0, "loot": 1.0, "drift": 0.0, "ground_slow": 0.97,
	  "color": Color(1.0, 0.85, 0.35), "price": 2500 },
	{ "id": "autumn", "name": "HERBST", "desc": "Orange Blaetter, Laubfall — mehr Kisten und Loot",
	  "veg": 1.10, "speed": 1.0, "damage": 1.0, "loot": 1.40, "drift": 0.0, "ground_slow": 1.0,
	  "color": Color(0.95, 0.62, 0.25), "price": 6000 },
	{ "id": "winter", "name": "WINTER", "desc": "Schnee, kahle Zweige, glatter Boden — Gegner -15% Tempo",
	  "veg": 0.75, "speed": 0.85, "damage": 1.0, "loot": 1.0, "drift": 0.17, "ground_slow": 0.92,
	  "color": Color(0.75, 0.88, 1.0), "price": 12000 }
]


func season_ids() -> Array:
	var out: Array = []
	for se in SEASONS:
		out.append(str(se["id"]))
	return out


func season_data(sid: String = "") -> Dictionary:
	var want = sid if sid != "" else host.season_id
	for se in SEASONS:
		if str(se["id"]) == want:
			return se
	# v1.80 (A2): Mars-Zustaende tragen dieselben Felder wie eine Jahreszeit
	for se in MARS_STATES:
		if str(se["id"]) == want:
			return se
	return SEASONS[0]


func season_name(sid: String) -> String:
	for se in SEASONS:
		if str(se["id"]) == sid:
			return str(se["name"])
	return sid


func season_display_name(planet: String, sid: String) -> String:
	# Runde 38: Anzeigenamen (die Season-IDs sind intern)
	match sid:
		"sturm":
			return "STURM"
		"ueberlast":
			return "UEBERLAST"
		"blackout":
			return "BLACKOUT"
		"nebel":
			return "NEBEL"
		# v1.80 (A2): Mars-Zustaende
		"klar":
			return "KLARE SICHT"
		"daemmerung":
			return "DAEMMERUNG"
	return sid.to_upper()


func season_gate_need(planet: String, sid: String) -> int:
	# Runde 136 (I1): Jahreszeiten kosten Gold, kein XP-Gate mehr.
	return 0


# v1.44 (K1): Preis je Jahreszeit PRO PLANET = Kartenpreis / 3.
# ERDE ist kostenlos (Preis 0) und hat darum feste Einstiegspreise.
const ERDE_SEASON_PRICES := [800, 1200, 1600]      # SOMMER / HERBST / WINTER
# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - der EINE Schalter fuer die Map.
# Auf true stellen = Planet wieder in der Auswahl, Auswahl, Jahreszeiten und
# Spielstand-Rueckfall ziehen automatisch nach. Kein zweiter Ort zu suchen.
const JUNGLE_AKTIV := false
# v1.77: PLANETS baut sich aus dem Schalter. Reihenfolge der Auswahl bleibt erhalten,
# weil jungle vor volt einsortiert wird.
var PLANETS: Array = (["earth", "mars", "jungle"] if JUNGLE_AKTIV else ["earth", "mars"]) + ["volt"]


func season_price_for(planet: String, sid: String) -> int:
	# v1.80: Mars-Zustaende und Volt-Jahreszeiten sind keine kaufbaren Erdsaisons.
	# Vorher rechnete die Formel mit dem Kartenpreis und verlangte 8333 Gold fuer
	# "klar" - deshalb war auf dem Mars NICHTS waehlbar.
	if planet != "earth":
		return 0
	var d: Dictionary = season_data(sid)
	if str(d["id"]) == "spring":
		return 0
	var card: int = int(host.map_data(planet).get("price", 0))
	if card <= 0:
		var idx: int = 0
		match str(d["id"]):
			"summer":
				idx = 0
			"autumn":
				idx = 1
			"winter":
				idx = 2
			_:
				idx = 0
		return int(ERDE_SEASON_PRICES[clampi(idx, 0, 2)])
	return int(round(float(card) / 3.0))


func price_log() -> void:
	# K1-Beleg: Preis je Jahreszeit fuer alle vier Planeten.
	for planet in PLANETS:
		var card: int = int(host.map_data(planet).get("price", 0))
		for se in SEASONS:
			var sid := str(se["id"])
			var price: int = season_price_for(planet, sid)
			var ratio: float = 0.0 if card <= 0 else float(price) / float(card)
			print("[KARTE][PREIS] planet=%s karte=%d saison=%s preis=%d verhaeltnis=%.2f" % [
				planet, card, sid, price, ratio])


func season_price(sid: String) -> int:
	# Altlast: globaler Preis (nur noch als Rueckfall fuer Anzeigen ohne Planet)
	return int(season_data(sid).get("price", 0))


func season_mode_of(planet: String) -> String:
	# Runde 136 (I2): FEST oder WECHSELND, pro Planet gespeichert
	if not host.season_mode.has(planet):
		host.season_mode[planet] = "fixed"
	return str(host.season_mode[planet])


func entries_for(planet: String) -> Array:
	# v1.80: Die Karten-Seite baute bisher IMMER die vier Erd-Jahreszeiten - auf dem
	# Mars standen damit Fruehling/Sommer/Herbst/Winter als gesperrte Knoepfe, und
	# weil er keine Erd-Jahreszeit mehr freischalten kann, war dort nichts waehlbar.
	if planet == "mars":
		return MARS_STATES
	if planet == "volt":
		# Die Volt-Zustaende haben keine eigene Tabelle - die Felder kommen aus
		# season_data() (Rueckfall auf die Erd-Werte), nur Name und Farbe sind eigen.
		# Ohne die vollstaendigen Felder bricht die Karten-Seite bei "desc" ab.
		var out: Array = []
		for sid in host.volt_seasons():
			var d: Dictionary = season_data(str(sid)).duplicate()
			d["id"] = str(sid)
			d["name"] = season_display_name(planet, str(sid))
			d["color"] = Color(0.60, 0.70, 1.00)
			d["price"] = 0
			out.append(d)
		return out
	return SEASONS


func season_pool(planet: String) -> Array:
	# Nur freigeschaltete Jahreszeiten dieses Planeten, in SEASONS-Reihenfolge
	var out: Array = []
	if planet == "volt":
		for sid in host.volt_seasons():
			if host.is_season_unlocked(planet, sid):
				out.append(sid)
		return out
	# v1.80 (A2): Mars bekommt keine Erd-Jahreszeiten mehr (kein Schnee auf Mars)
	if planet == "mars":
		for sid in host.mars_states():
			if host.is_season_unlocked(planet, sid):
				out.append(sid)
		return out
	for se in SEASONS:
		var sid := str(se["id"])
		if host.is_season_unlocked(planet, sid):
			out.append(sid)
	return out


func season_progress_text(planet: String) -> String:
	# naechste gesperrte Jahreszeit dieses Planeten
	for se in SEASONS:
		var sid := str(se["id"])
		if host.is_season_unlocked(planet, sid):
			continue
		var need := season_gate_need(planet, sid)
		if need <= 0:
			continue
		return "%s: %d XP in einem Run (Bestwert %d)" % [str(se["name"]), need, host.best_run_xp]
	return ""


func _season_label(sid: String) -> String:
	if sid == "":
		return ""
	if host.active_map == "volt":
		return season_display_name(host.active_map, sid)
	return season_name(sid)


func season_summary() -> String:
	if not host.seasons_enabled():
		return ""
	return season_name(host.season_id)


func buy_season(planet: String, sid: String) -> bool:
	# Runde 136 (I1): Jahreszeit mit Gold freischalten
	var price: int = season_price_for(planet, sid)
	if host.is_season_unlocked(planet, sid):
		print("[SEASON][KAUF] %s auf %s ist schon frei" % [sid, planet])
		return true
	if host.gold < price:
		print("[SEASON][KAUF] FEHLER: zu wenig Gold (%d noetig, %d vorhanden)" % [price, host.gold])
		host.ui_manager.show_banner("ZU WENIG GOLD (%s NÖTIG)" % host._num_dots_local(price), Color(1.0, 0.6, 0.4))
		return false
	var before: int = host.gold
	host.gold -= price
	if not host.season_unlocks.has(planet):
		host.season_unlocks[planet] = ["spring"]
	(host.season_unlocks[planet] as Array).append(sid)
	host._save_profile()
	print("[SEASON][KAUF] planet=%s saison=%s preis=%d gold_vorher=%d nachher=%d gespeichert=true" % [
		planet, sid, price, before, host.gold])
	host.ui_manager.show_banner("%s FREIGESCHALTET (−%s GOLD)" % [season_name(sid), host._num_dots_local(price)], Color(0.6, 1.0, 0.8))
	SoundManager.play("levelup")
	host.ui_manager.refresh_maps_ui()
	return true


func _check_season() -> void:
	# Runde 136 (I2): FEST bleibt, WECHSELND laeuft nur durch die
	# freigeschalteten Jahreszeiten dieses Planeten.
	if not host.seasons_enabled():
		return
	var pool: Array = season_pool(host.active_map)
	if pool.is_empty():
		return
	if season_mode_of(host.active_map) == "fixed":
		var want_fixed: String = host.planet_season(host.active_map)
		if not pool.has(want_fixed):
			want_fixed = str(pool[0])
		if host.season_id != want_fixed:
			host.season_id = want_fixed
			host.map_generator.set_season(host.season_id)
			print("[SEASON][FEST] planet=%s jahreszeit=%s (fest, kein Wechsel)" % [host.active_map, host.season_id])
		host._update_season_hud()
		return
	if pool.size() < 2:
		host._update_season_hud()
		return
	var steps: int = int(host.score / SEASON_STEP)
	var idx: int = ((steps % pool.size()) + pool.size()) % pool.size()
	var base: int = maxi(0, pool.find(host.planet_season(host.active_map)))
	var want: String = str(pool[(base + idx) % pool.size()])
	if want != host.season_id:
		var from: String = host.season_id
		host.season_id = want
		host.map_generator.set_season(host.season_id)
		var sd: Dictionary = season_data(host.season_id)
		host.ui_manager.show_banner(_season_label(host.season_id), sd["color"])
		print("[SEASON][WECHSEL] planet=%s von=%s nach=%s pool=%s" % [host.active_map, from, host.season_id, str(pool)])
	host._update_season_hud()


func _check_season_gates() -> void:
	# Runde 136 (I1): Jahreszeiten werden mit Gold gekauft (buy_season()).
	# Der fruehere XP-Schalter ist damit weg - die Aufrufstelle bleibt stehen.
	return

# Konstanten aus der Fassade (ui_manager.gd)
const SEASON_STEP := 1400.0        # Score pro Jahreszeiten-Wechsel im Run


func migrate_unlocks() -> void:
	# K5: gekaufte Jahreszeiten bleiben; fehlt die Startjahreszeit, wird sie
	# nachgetragen (sie gehoert zum Kartenkauf). Es wird NIE eine weitere
	# Jahreszeit gratis freigeschaltet.
	var alt: int = 0
	var neu: int = 0
	var gratis: int = 0
	for planet in host.season_unlocks.keys():
		var arr: Array = host.season_unlocks[planet]
		alt += arr.size()
		if not arr.has("spring"):
			arr.push_front("spring")
		neu += arr.size()
	print("[PROFILE][MIGR] saisons alt=%d neu=%d gratis=%d" % [alt, neu, gratis])
	# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Log nur ueber die aktive Liste
	for planet in PLANETS:
		print("[PROFILE][SEASON] %s frei=%d" % [planet, (host.season_unlocks.get(planet, []) as Array).size()])
