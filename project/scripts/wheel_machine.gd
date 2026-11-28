class_name WheelMachine
extends RefCounted

# v1.45 (Z1): Gluecksrad - reine Mathematik, keine UI. Vorbild: slot_machine.gd
# (statische Regeln + simulate()). Ein Spin waehlt GENAU EIN Segment; das
# Ergebnis steht also vor der Drehung fest, die UI zielt nur darauf.
#
# 8 Segmente, Gewichte summieren auf 100. Gold-RTP = 0,92. v1.48: nur Gold/Diamanten.

const BET_MIN := 1000
const BET_MAX := 5000
const SEGMENTS := 8
const DIA_MAX := 5

# v1.70 (D1): ACHT Segmente, 45 Grad je Feld (die Zeichnung rechnete schon
# immer mit 45 Grad - bei 6 Segmenten lagen deshalb Anzeige und Treffer
# auseinander). Neu dabei: GOLD-Gewinne als Rueckfluss, und drei
# UNTERSCHEIDBARE Nieten statt zwei identischer grauer Felder.
#
# Wert-Basis: "wert" gilt je 1 000 Gold Einsatz.
#   art "gems" -> Diamanten, art "gold" -> Gold, art "miss*" -> nichts.
# Gewichte summieren auf 100, RTP = 0,82 (unveraendert zum Stand davor):
#   0,19*1 + 0,08*1,0 + 0,14*2 + 0,07*3 + 0,03*2,0 = 0,82
# Kein Preis steht neben seinesgleichen (auch nicht ueber die Naht 7->0).
const SLICES := [
	{ "key": "miss_x",    "w": 20.0, "wert":    0.0, "label": "NIETE",       "farbe": "grau",  "art": "miss_x",    "kurz": "NIETE" },
	{ "key": "d1",        "w": 19.0, "wert":    1.0, "label": "DIAMANT 1x",  "farbe": "blau",  "art": "gems",      "kurz": "+1" },
	{ "key": "gold_1000", "w":  8.0, "wert": 1000.0, "label": "GOLD 1000",   "farbe": "gold",  "art": "gold",      "kurz": "+1000" },
	{ "key": "miss_leer", "w": 12.0, "wert":    0.0, "label": "LEER",        "farbe": "grau2", "art": "miss_leer", "kurz": "LEER" },
	{ "key": "d2",        "w": 14.0, "wert":    2.0, "label": "DIAMANT 2x",  "farbe": "blau",  "art": "gems",      "kurz": "+2" },
	{ "key": "d3",        "w":  7.0, "wert":    3.0, "label": "DIAMANT 3x",  "farbe": "blau",  "art": "gems",      "kurz": "+3" },
	{ "key": "miss_pech", "w": 17.0, "wert":    0.0, "label": "PECH",        "farbe": "grau3", "art": "miss_pech", "kurz": "PECH" },
	{ "key": "gold_2000", "w":  3.0, "wert": 2000.0, "label": "GOLD 2000",   "farbe": "gold",  "art": "gold",      "kurz": "+2000" },
]


static func _total_weight() -> float:
	var t: float = 0.0
	for s in SLICES:
		t += float(s["w"])
	return t


static func weight_sum() -> float:
	return _total_weight()


static func slice_angle_deg() -> float:
	return 360.0 / float(SEGMENTS)


static func index_of(key: String) -> int:
	for i in range(SLICES.size()):
		if str(SLICES[i]["key"]) == key:
			return i
	return -1


static func pick_index(rng: RandomNumberGenerator) -> int:
	# Gewichteter Zug: erst das Segment, dann steht das Ergebnis fest.
	var roll: float = rng.randf() * _total_weight()
	var acc: float = 0.0
	for i in range(SLICES.size()):
		acc += float(SLICES[i]["w"])
		if roll <= acc:
			return i
	return SLICES.size() - 1


static func outcome_for(idx: int, bet: int) -> Dictionary:
	# Was der Treffer in Gold/Diamanten bedeutet (ohne Buchung).
	if idx < 0 or idx >= SLICES.size():
		return { "ok": false, "error": "bad_index" }
	var s: Dictionary = SLICES[idx]
	var art: String = str(s.get("art", "miss_x"))
	var dia: int = 0
	var gold_win: int = 0
	if art == "gems":
		dia = clampi(int(round(float(s["wert"]) * float(bet) / 1000.0)), 0, DIA_MAX)
	elif art == "gold":
		gold_win = int(round(float(s["wert"]) * float(bet) / 1000.0))
	return {
		"ok": true, "index": idx, "key": str(s["key"]), "label": str(s["label"]),
		"art": art, "win": gold_win, "gems": dia, "error": "",
	}


static func spin(bet: int, gold: int, gems: int, rng: RandomNumberGenerator) -> Dictionary:
	# Ergebnis-Dictionary: ok, index, key, label, gems, gold_after, gems_after, error
	if bet < BET_MIN:
		print("[WHEEL][FEHLER] einsatz=%d grund=unter_minimum (min %d)" % [bet, BET_MIN])
		return { "ok": false, "error": "under_min", "gold_after": gold, "gems_after": gems }
	if bet > BET_MAX:
		print("[WHEEL][FEHLER] einsatz=%d grund=ueber_maximum (max %d)" % [bet, BET_MAX])
		return { "ok": false, "error": "over_max", "gold_after": gold, "gems_after": gems }
	if bet % 1000 != 0:
		# v1.63 (D2): nur volle Tausender - aufrunden statt ablehnen
		var auf: int = int(ceil(float(bet) / 1000.0)) * 1000
		print("[WHEEL][EINSATZ] einsatz=%d aufgerundet=%d" % [bet, auf])
		bet = auf
	if bet > gold:
		print("[WHEEL][FEHLER] zu_wenig_gold einsatz=%d gold=%d" % [bet, gold])
		return { "ok": false, "error": "no_gold", "gold_after": gold, "gems_after": gems }
	var idx: int = pick_index(rng)
	var out: Dictionary = outcome_for(idx, bet)
	var gold_gewinn: int = int(out.get("win", 0))
	var gold_nachher: int = gold - bet + gold_gewinn
	var dia_stand: int = gems + int(out["gems"])
	out["gold_after"] = gold_nachher
	out["gems_after"] = dia_stand
	out["bet"] = bet
	print("[WHEEL][SPIN] einsatz=%d segment=%s art=%s gold_gewinn=%d dia=%d gold_nachher=%d dia_stand=%d" % [
		bet, str(out["key"]), str(out.get("art", "?")), gold_gewinn, int(out["gems"]), gold_nachher, dia_stand])
	return out


static func odds_table() -> Array:
	# Dieselben Gewichte und Auszahlungen wie spin() - keine zweite Zahlenquelle.
	var total: float = _total_weight()
	var out: Array = []
	for i in range(SLICES.size()):
		var s: Dictionary = SLICES[i]
		var art: String = str(s.get("art", "miss_x"))
		out.append({
			"index": i, "key": str(s["key"]), "label": str(s["label"]), "art": art,
			"kurz": str(s.get("kurz", "")), "farbe": str(s.get("farbe", "grau")),
			"wert": float(s["wert"]),
			"chance": 100.0 * float(s["w"]) / total,
			"mult": 0.0,
			"gems": int(s["wert"]) if art == "gems" else 0,
			"gold": int(s["wert"]) if art == "gold" else 0,
		})
	return out


static func rtp_gold() -> float:
	# Erwartungswert je 1 000 Gold Einsatz, in Diamanten-Aequivalenten
	# (1 Diamant = 1 000 Gold). Goldgewinne zaehlen mit wert/1000.
	var total: float = _total_weight()
	var ev: float = 0.0
	for s in SLICES:
		var art: String = str(s.get("art", ""))
		var anteil: float = float(s["w"]) / total
		if art == "gems":
			ev += anteil * float(s["wert"])
		elif art == "gold":
			ev += anteil * float(s["wert"]) / 1000.0
	return ev


static func win_chance() -> float:
	# Anteil der Felder mit Gewinn in Prozent (fuer die Kopfzeile).
	var total: float = _total_weight()
	var win: float = 0.0
	for s in SLICES:
		if str(s.get("art", "")).begins_with("miss") == false:
			win += float(s["w"])
	return 100.0 * win / total


static func miss_chance() -> float:
	return 100.0 - win_chance()


static func nachbar_kollisionen() -> Array:
	# Prueft, ob zwei gleiche Preise nebeneinander liegen (auch ueber die Naht).
	var out: Array = []
	var n: int = SLICES.size()
	for i in range(n):
		var a: String = str(SLICES[i]["key"])
		var b: String = str(SLICES[(i + 1) % n]["key"])
		var ka: String = str(SLICES[i].get("art", ""))
		var kb: String = str(SLICES[(i + 1) % n].get("art", ""))
		if a == b or (ka.begins_with("miss") and kb.begins_with("miss")):
			out.append({ "links": a, "rechts": b, "index": i })
	return out


static func simulate(n: int, bet: int) -> Dictionary:
	# Fester Seed -> reproduzierbar. Zaehlt je Segment, Nieten und den EV.
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261113
	var counts: Array = []
	for i in range(SLICES.size()):
		counts.append(0)
	var nieten: int = 0
	var total_dia: int = 0
	var total_gold: int = 0
	var max_dia: int = 0
	for _i in range(n):
		var idx: int = pick_index(rng)
		counts[idx] = int(counts[idx]) + 1
		var o: Dictionary = outcome_for(idx, bet)
		var d: int = int(o["gems"])
		var gw: int = int(o.get("win", 0))
		if d <= 0 and gw <= 0:
			nieten += 1
		total_dia += d
		total_gold += gw
		max_dia = maxi(max_dia, d)
	var ev: float = 0.0
	if n > 0:
		# Rueckfluss je 1 000 Gold Einsatz, in Diamanten-Aequivalenten
		ev = (float(total_dia) + float(total_gold) / 1000.0) * 1000.0 / (float(n) * float(bet))
	return {
		"n": n, "bet": bet, "counts": counts, "rtp": ev, "ev": ev,
		"won": total_dia, "won_gold": total_gold, "wagered": n * bet,
		"nieten_pct": 100.0 * float(nieten) / float(maxi(1, n)), "max_dia": max_dia,
	}


static func segment_center_deg(idx: int) -> float:
	# Mittelpunkt eines Segments in Grad, 0 = oben (Zeiger), im Uhrzeigersinn.
	return float(idx) * slice_angle_deg() + slice_angle_deg() * 0.5
