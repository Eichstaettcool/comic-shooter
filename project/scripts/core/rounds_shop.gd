# rounds_shop.gd — v1.85 (C1): die Kauf-Logik des Runden-Shops an EINER Stelle.
# Vorher steckten Preise und Effekte in `ui/overlays/wave_shop.gd` und hingen an
# `game.player` und `game.coins` (dem Bildschirm-Sitz). Fuer den Couch-Betrieb muss
# derselbe Kauf auch fuer einen beliebigen Sitz laufen - mit dessen Kasse und dessen
# Figur. Deshalb hier: Preis, Pruefung, Abbuchung, Effekt. Die UI (wave_shop.gd)
# und das Handy-Ereignis (game_manager.mp_kauf) rufen nur noch `kauf_fuer_sitz`.
#
# Der Katalog (WEAPONS/LIFE/POTIONS/RARITIES) bleibt in wave_shop.gd - er ist die
# Ware des Shops, nicht die Kasse.
#
# Kein `class_name`: so ist die Datei ohne Editor-Import nutzbar (preload + new),
# genau wie die anderen Module (mp_net, waves ...).
extends RefCounted

const WS = preload("res://scripts/ui/overlays/wave_shop.gd")

var host: Node = null          # game_manager


func _rm():
	return host.call("_rm")


func _figur(slot: int) -> Node:
	if host == null or not host.has_method("_player_for_slot"):
		return null
	var p = host.call("_player_for_slot", int(slot))
	if p != null and is_instance_valid(p):
		return p
	return null


func _rundennr() -> int:
	return int(host.call("rounds_round_no"))


func _stufe() -> String:
	return str(host.get("round_difficulty"))


# ------------------------------------------------------------------ Preise
func preis_von(kind: String, id: String, rar: String = "", rabatt: bool = false) -> int:
	# kind: "waffe" | "artikel" | "skill"
	if kind == "waffe":
		var wdef: Dictionary = {}
		for e in WS.WEAPONS:
			if str(e["id"]) == id:
				wdef = e
		var rd: Dictionary = {}
		for rr in WS.RARITIES:
			if str(rr["key"]) == rar:
				rd = rr
		if wdef.is_empty() or rd.is_empty():
			return 0
		var pw: int = WS.weapon_price(wdef, rd, _rundennr(), _stufe())
		if rabatt:
			pw = maxi(1, int(round(float(pw) * 0.75 / 5.0)) * 5)
		return pw
	if kind == "skill":
		var stufe: int = 0
		if host != null and host.has_method("skill_stacks_of"):
			stufe = int(host.call("skill_stacks_of", id))
		return WS.skill_price(id, _rundennr(), _stufe(), stufe)
	return WS.price_of(id, _rundennr(), _stufe(), rabatt)


func _kasse(slot: int) -> int:
	# Im Handy-Shop fuehrt jeder Sitz seine eigene Kasse; ohne Kern ist es der
	# eine Spieler (game.coins) - beide werden beim Kauf gleichgefuehrt.
	if host == null:
		return 0
	var tab = host.get("slot_coins")
	if tab is Dictionary and (tab as Dictionary).has(int(slot)):
		return int((tab as Dictionary)[int(slot)])
	return int(host.get("coins"))


func _buchen(slot: int, neu: int) -> void:
	var tab = host.get("slot_coins")
	if tab is Dictionary:
		(tab as Dictionary)[int(slot)] = neu
	if int(slot) == int(host.get("my_slot")):
		host.set("coins", neu)


# ------------------------------------------------------------------ Kauf
func kauf_fuer_sitz(slot: int, kind: String, id: String, rar: String = "", rabatt: bool = false) -> Dictionary:
	# Ein Kauf fuer GENAU diesen Sitz: Limit -> Deckung -> Effekt -> Beleg.
	var preis: int = preis_von(kind, id, rar, rabatt)
	if preis <= 0:
		print("[RSHOP][KAUF] slot=%d kind=%s id=%s ok=false grund=unbekannt" % [slot, kind, id])
		return { "ok": false, "grund": "unbekannt" }
	# Grenzen VOR dem Bezahlen (wie im Panel)
	if kind == "artikel":
		if id == "revive" and not bool(_rm().can_buy_revive()):
			print("[RSHOP][KAUF] slot=%d kind=%s id=%s ok=false grund=limit_leben" % [slot, kind, id])
			return { "ok": false, "grund": "limit_leben", "preis": preis }
		if id == "herz" and not bool(_rm().can_buy_heart()):
			print("[RSHOP][KAUF] slot=%d kind=%s id=%s ok=false grund=limit_herzen" % [slot, kind, id])
			return { "ok": false, "grund": "limit_herzen", "preis": preis }
	if kind == "skill" and not bool(_rm().skill_available(id)):
		print("[RSHOP][KAUF] slot=%d kind=%s id=%s ok=false grund=maximum" % [slot, kind, id])
		return { "ok": false, "grund": "maximum", "preis": preis }
	var kasse: int = _kasse(slot)
	if kasse < preis:
		print("[RSHOP][KAUF] slot=%d kind=%s id=%s preis=%d ok=false grund=zu_teuer muenzen=%d" % [
			slot, kind, id, preis, kasse])
		return { "ok": false, "grund": "zu_teuer", "preis": preis, "muenzen": kasse }
	var neu: int = kasse - preis
	_buchen(slot, neu)
	var p: Node = _figur(slot)
	effekt_anwenden(kind, id, rar, p, slot)
	if rabatt:
		_rm().set("offer_bought", true)
		print("[WSHOP][ANGEBOT] runde=%d artikel=%s gekauft=true ausverkauft=true" % [_rundennr(), id])
	print("[RSHOP][KAUF] slot=%d kind=%s id=%s rar=%s preis=%d rabatt=%s ok=true muenzen=%d figur=%s" % [
		slot, kind, id, rar, preis, str(rabatt), neu, "ja" if p != null else "fehlt"])
	return { "ok": true, "preis": preis, "muenzen": neu }


# ------------------------------------------------------------------ Effekte
func effekt_anwenden(kind: String, id: String, rar: String, p: Node, slot: int) -> void:
	# Die Wirkung selbst - fuer Panel und Handy identisch. Logtexte wie bisher,
	# damit alte Belege weiter passen.
	if kind == "waffe":
		if is_instance_valid(p):
			p.call("add_weapon", id)
			var rr = p.get("weapon_rarity")
			if rr is Dictionary:
				(rr as Dictionary)[id] = rar
			if int(slot) == int(host.get("my_slot")) and host.has_method("refresh_weapon_hud"):
				host.call("refresh_weapon_hud", p.get("owned_weapons"), id)
		var stats: Dictionary = _stat_values(id)
		var dmg_mult: float = 1.0
		for r2 in WS.RARITIES:
			if str(r2["key"]) == rar:
				dmg_mult = float(r2["dmg"])
		print("[WSHOP][WAFFE] key=%s seltenheit=%s schaden=%d rpm=%d slot=%d gekauft=true" % [
			id, rar, maxi(1, int(round(float(stats.get("damage", 1)) * dmg_mult))),
			int(round(60.0 / maxf(0.05, float(stats.get("cooldown", 0.4))))), slot])
		return
	if kind == "skill":
		_rm().set("skill_stacks", _skill_stacks_plus(id))
		if is_instance_valid(p):
			match id:
				"skill_speed":
					p.call("add_speed_mult", 0.10)
				"skill_reload":
					p.set("cooldown_mult", maxf(0.45, float(p.get("cooldown_mult")) * 0.92))
				"skill_damage":
					p.call("add_damage_mult", 0.12)
		print("[WSHOP][SKILL] id=%s stufe=%d slot=%d ausgefuehrt=true" % [
			id, int(_rm().skill_stacks_of(id)), slot])
		return
	match id:
		"herz":
			if is_instance_valid(p):
				p.set("max_health", int(p.get("max_health")) + 1)
				p.set("health", int(p.get("health")) + 1)
			_rm().set("hearts_bought", int(_rm().get("hearts_bought")) + 1)
			print("[WSHOP][LEBEN] art=herz wert=1 slot=%d ok=true max=%d" % [
				slot, int(p.get("max_health")) if is_instance_valid(p) else -1])
		"revive":
			_rm().set("lives", int(_rm().get("lives")) + 1)
			print("[WSHOP][LEBEN] art=revive wert=%d slot=%d ok=true" % [int(_rm().get("lives")), slot])
		"schild":
			if is_instance_valid(p):
				p.set("shield", int(p.get("shield")) + 2)
				p.set("shield_time", 9999.0)
			print("[WSHOP][LEBEN] art=schild wert=2 slot=%d ok=true" % slot)
		"potion":
			if is_instance_valid(p):
				p.call("add_utility", "potion", 1)
			print("[WSHOP][TRANK] art=potion effekt=1 slot=%d ok=true" % slot)
		"bombe":
			if is_instance_valid(p):
				p.call("add_utility", "bomb", 1)
			print("[WSHOP][TRANK] art=bombe effekt=1 slot=%d ok=true" % slot)
		"frost":
			host.set("freeze_time", 10.0)
			print("[WSHOP][TRANK] art=frost effekt=10s slot=%d ok=true" % slot)
		_:
			if id.begins_with("weapon_"):
				effekt_anwenden("waffe", id, "common", p, slot)
				return
			print("[RSHOP][WARN] artikel=%s unbekannt slot=%d" % [id, slot])


func _skill_stacks_plus(id: String) -> Dictionary:
	var d: Dictionary = (_rm().get("skill_stacks") as Dictionary).duplicate()
	d[id] = int(d.get(id, 0)) + 1
	return d


func _stat_values(key: String) -> Dictionary:
	# WEAPON_STAT_VALUES liegt als Konstante im ui_manager (wie in wave_shop).
	if host == null:
		return {}
	var uim = host.get("ui_manager")
	if uim == null:
		return {}
	var map: Dictionary = uim.get_script().get_script_constant_map()
	var all_v: Dictionary = map.get("WEAPON_STAT_VALUES", {})
	return all_v.get(key, {})
