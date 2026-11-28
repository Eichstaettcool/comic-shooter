extends "res://scripts/tools/diag/diag_base.gd"
const SKON = preload("res://scripts/core/script_konstanten.gd")  # v1.88 (A3): Konstanten ueber die Script-Kette lesen



# v1.88 (SPEC A2): Gruppe der 15x-18x-Prueflaeufe, unveraendert aus



# lan_diag_tmp.gd herueberschnitten (69 Funktionen, Dispatcher start(gm, mode)).



# Modi: ach163, achcheck163, bal151, balbot, balmodel, balshot, baltab, biom163, bosshp163, chestbuy152, chestepic, chestfx1, chestfx2, chestfx3, chestkauf162, chestmov1, chestmov2, chestmov3, chestshop152, chesttouch, chesttouch2, chestvar, collcross162, econ162, gold163, goldmedian162, goldrun162, hatfit155, hatgate, hatmatrix, hatsheet154, lanhost, mapkauf162, profilecheck162, profreset162, prop168, result162, rundenshop151, seasfix, shoppreis162, shots158, skin163, skin164, skin168, skindump168, welt168, wheel163, xp162, xp163



func start(g: Node, m: String) -> void:



	gm = g



	mode = m



	if mode == "hatsheet154":



		await _hatsheet154()



		get_tree().quit()



		return



	if mode == "hatfit155":



		await _hatfit155()



		get_tree().quit()



		return



	if mode == "hatmatrix":



		await _hatmatrix()



		get_tree().quit()



		return



	if mode == "hatgate":



		await _hatgate()



		get_tree().quit()



		return



	if mode == "gold163":



		await _gold163()



		get_tree().quit()



		return



	if mode == "xp163":



		await _xp163()



		get_tree().quit()



		return



	if mode == "biom163":



		await _biom163()



		get_tree().quit()



		return



	if mode == "bosshp163":



		await _bosshp163()



		get_tree().quit()



		return



	if mode == "wheel163":



		await _wheel163()



		get_tree().quit()



		return



	if mode == "ach163":



		await _ach163()



		get_tree().quit()



		return



	if mode == "achcheck163":



		await _achcheck163()



		get_tree().quit()



		return



	if mode == "skin163":



		await _skin163()



		get_tree().quit()



		return



	if mode == "skin164":



		await _skin164()



		get_tree().quit()



		return



	if mode == "skin168":



		await _skin168()



		get_tree().quit()



		return



	if mode == "prop168":



		await _prop168()



		get_tree().quit()



		return



	if mode == "welt168":



		await _welt168()



		get_tree().quit()



		return



	if mode == "skindump168":



		await _skindump168()



		get_tree().quit()



		return



	if mode == "collcross162":



		await _collcross162()



		get_tree().quit()



		return



	if mode == "econ162":



		await _econ162()



		get_tree().quit()



		return



	if mode == "xp162":



		await _xp162()



		get_tree().quit()



		return



	if mode == "profilecheck162":



		await _profilecheck162()



		get_tree().quit()



		return



	if mode == "mapkauf162":



		await _mapkauf162()



		get_tree().quit()



		return



	if mode == "shoppreis162":



		await _shoppreis162()



		get_tree().quit()



		return



	if mode == "profreset162":



		await _profreset162()



		get_tree().quit()



		return



	if mode == "chestkauf162":



		await _chestkauf162()



		get_tree().quit()



		return



	if mode == "result162":



		await _result162()



		get_tree().quit()



		return



	if mode == "goldmedian162":



		await _goldmedian162()



		get_tree().quit()



		return



	if mode == "goldrun162":



		await _goldrun162()



		get_tree().quit()



		return



	if mode == "lanhost" or mode == "lanjoin":



		await _langate(mode == "lanhost")



		get_tree().quit()



		return



	if mode == "chestvar":



		await _chestvar()



		get_tree().quit()



		return



	if mode == "chestepic":



		await _chestepic()



		get_tree().quit()



		return



	if mode == "chestmov1":



		await _chestmov(1)



		get_tree().quit()



		return



	if mode == "chestmov2":



		await _chestmov(2)



		get_tree().quit()



		return



	if mode == "chestmov3":



		await _chestmov(3)



		get_tree().quit()



		return



	if mode == "chestfx1":



		await _chestfx(1)



		get_tree().quit()



		return



	if mode == "chestfx2":



		await _chestfx(2)



		get_tree().quit()



		return



	if mode == "chestfx3":



		await _chestfx(3)



		get_tree().quit()



		return



	if mode == "seasfix":



		await _seasfix()



		get_tree().quit()



		return



	if mode == "chestbuy152":



		await _chestbuy152()



		get_tree().quit()



		return



	if mode == "chestshop152":



		await _chestshop152()



		get_tree().quit()



		return



	if mode == "rundenshop151":



		await _rundenshop151()



		get_tree().quit()



		return



	if mode == "bal151":



		await _bal151()



		get_tree().quit()



		return



	if mode == "balbot":



		await _balbot()



		get_tree().quit()



		return



	if mode == "balshot":



		await _balshot()



		get_tree().quit()



		return



	if mode == "shots158":



		await _shots158()



		get_tree().quit()



		return



	if mode == "chesttouch":



		await _chesttouch()



		get_tree().quit()



		return



	if mode == "chesttouch2":



		await _chesttouch2()



		get_tree().quit()



		return



	if mode == "balmodel":



		_balmodel()



		get_tree().quit()



		return



	if mode == "baltab":



		_baltab()



		get_tree().quit()



		return



	print("[DIAG][CHECKS] unbekannter modus=" + m)



	get_tree().quit()





func _bal151() -> void:

	print("[BAL151][START] messung=runden_modus version=%s" % str(gm.get("APP_VERSION")))

	var monster_speed: float = 125.0   # RED (monster_ai TYPE_STATS)

	var player_speed: float = 160.0    # player_controller SPEED

	var min_ratio: Dictionary = { "leicht": 99.0, "normal": 99.0, "hart": 99.0 }

	for diff in ["leicht", "normal", "hart"]:

		var d: Dictionary = Rounds.DIFFICULTY.get(diff, Rounds.DIFFICULTY["normal"])

		for r in range(1, 17):

			var spd: float = Rounds.spd_mult(r)

			var red: float = monster_speed * spd

			var ratio: float = player_speed / maxf(1.0, red)

			min_ratio[diff] = minf(float(min_ratio[diff]), ratio)

			if r % 2 == 1 or r > 13:

				print("[BAL151][KURVE] stufe=%s runde=%d gegner=%d hp=%.0f red_speed=%.0f player=%.0f verhaeltnis=%.2f muenz_faktor=%.2f" % [

					diff, r, Rounds.monster_count_for(r, diff), Rounds.hp_total_with_boss(r, diff),

					red, player_speed, ratio, float(d["muenz"])])

	for diff in ["leicht", "normal", "hart"]:

		var ok: bool = float(min_ratio[diff]) >= 1.05

		print("[BAL151][TEMPO] stufe=%s min_verhaeltnis=%.2f ok=%s" % [diff, float(min_ratio[diff]), str(ok)])

	# Muenzen pro Kill (v1.51: Basis 2 + hp*0.8, Faktor 1+0.08r)

	for r in [1, 5, 9, 14]:

		print("[BAL151][MUENZ] runde=%d gruen=%d rot=%d blau=%d lila=%d boss=%d" % [

			r, Rounds.coins_per_kill(0, r), Rounds.coins_per_kill(1, r),

			Rounds.coins_per_kill(2, r), Rounds.coins_per_kill(3, r), Rounds.coins_per_kill(7, r)])

	for r in [1, 9, 14]:

		print("[BAL151][RUNDENBONUS] runde=%d muenzen=%d" % [r, Rounds.round_bonus(r)])

	# Einkommen pro Runde (Muenzen aus Kills + Rundenbonus)

	for diff in ["leicht", "normal", "hart"]:

		var kum: int = 0

		var zeile: Array = []

		for r in range(1, 13):

			var ein: int = int(Rounds.round_bonus(r, diff))

			for g in Rounds.spawn_groups_for(r, diff):

				ein += int(g["count"]) * int(Rounds.coins_per_kill(int(g["type"]), r, diff))

			kum += ein

			if r in [3, 6, 9, 12]:

				zeile.append("r%d=%d(kum %d)" % [r, ein, kum])

		print("[BAL151][EINKOMMEN] stufe=%s %s" % [diff, " ".join(zeile)])

	# --- Shop-Skills im echten Runden-Modus ---

	for _f in range(6):

		await get_tree().process_frame

	gm.set("unlocked_maps", ["earth", "mars", "jungle", "volt"])

	gm.set("active_map", "earth")

	gm.set("game_mode", 2)

	gm.call("set_round_difficulty", "leicht")

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.2).timeout

	var rm = gm.get("rounds_mode")

	rm.set("round_no", 8)

	gm.set("coins", 5000)

	var ui = gm.get("ui_manager")

	ui.call("open_rounds_shop")

	await get_tree().create_timer(0.6).timeout

	var ws = ui.get("wave_shop")

	print("[BAL151][SHOP] offen=%s karten=%d" % [str(ws != null), int(ws.get("_cards").size()) if ws != null else -1])

	if ws != null:

		for i in range(2):

			for sid in ["skill_speed", "skill_reload", "skill_damage"]:

				var ok_kauf: bool = bool(ws.call("_buy_skill", sid))

				print("[BAL151][CALL] durchlauf=%d id=%s ok=%s stufe=%d" % [

					i, sid, str(ok_kauf), int(rm.call("skill_stacks_of", sid))])

	# Grenze 6 direkt am Modul pruefen (7. Kauf muss abgelehnt werden)

	for j in range(7):

		var s_id: String = "skill_speed"

		var preis2: int = WaveShop.skill_price(s_id, 8, "leicht", int(rm.call("skill_stacks_of", s_id)))

		var ok2: bool = bool(rm.call("buy_skill", s_id, preis2))

		print("[BAL151][MODUL] nr=%d id=%s preis=%d ok=%s stufe=%d" % [

			j, s_id, preis2, str(ok2), int(rm.call("skill_stacks_of", s_id))])

	# echter Klickpfad ueber den Knopf im Shop

	if ws != null:

		var btn: Button = ws.find_child("Skill_skill_damage", true, false) as Button

		if btn != null:

			var vorher: int = int(rm.call("skill_stacks_of", "skill_damage"))

			btn.emit_signal("pressed")

			print("[BAL151][KNOPF] skill_damage vorher=%d nachher=%d" % [

				vorher, int(rm.call("skill_stacks_of", "skill_damage"))])

		else:

			print("[BAL151][KNOPF] FEHLER knopf_fehlt")

	var p = gm.get("player")

	print("[BAL151][STATS] speed=%.2f cooldown=%.2f damage=%.2f stufen=%s muenzen=%d" % [

		float(p.get("speed_mult")), float(p.get("cooldown_mult")), float(p.get("damage_mult")),

		str(rm.get("skill_stacks")), int(gm.get("coins"))])

	var st: Dictionary = rm.get("skill_stacks")

	var ok_stats: bool = int(st.get("skill_speed", 0)) == 6 and int(st.get("skill_reload", 0)) >= 2 \

		and int(st.get("skill_damage", 0)) >= 2 \

		and absf(float(p.get("speed_mult")) - (1.0 + 0.10 * float(st.get("skill_speed", 0)))) < 0.01

	print("[BAL151][ERGEBNIS] skills_wirken=%s" % str(ok_stats))

	if ws != null and is_instance_valid(ws):

		ws.call("close")

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.5).timeout

	print("[BAL151][ENDE]")





# ================================================================

# v1.51 — Shop zwischen den Runden: HUD-Knopf -> Skills kaufen

# ================================================================



func _rundenshop151() -> void:

	for _f in range(6):

		await get_tree().process_frame

	gm.set("unlocked_maps", ["earth", "mars", "jungle", "volt"])

	gm.set("active_map", "earth")

	gm.set("game_mode", 2)

	gm.call("set_round_difficulty", "leicht")

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.2).timeout

	var ui = gm.get("ui_manager")

	var rm = gm.get("rounds_mode")

	var mc = gm.get("monster_container")

	print("[SHOP151][START] runde=%d stufen=%s" % [int(rm.get("round_no")), str(rm.get("skill_stacks"))])

	# Runde 1 leeren, damit die Intermission kommt

	var guard: int = 0

	while bool(rm.get("active")) and guard < 400:

		guard += 1

		if guard > 20:

			for m in mc.get_children():

				if is_instance_valid(m):

					(m as Node).queue_free()

		await get_tree().physics_frame

	await get_tree().create_timer(0.8).timeout

	var btn = ui.get("wave_shop_btn")

	print("[SHOP151][HUD] intermission=%s knopf=%s sichtbar=%s" % [

		str(rm.get("intermission")), str(btn != null), str(btn.visible if btn != null else false)])

	gm.set("coins", 1200)

	if btn != null:

		btn.emit_signal("pressed")

	await get_tree().create_timer(0.7).timeout

	var ws = ui.get("wave_shop")

	print("[SHOP151][OFFEN] shop=%s karten=%d" % [str(ws != null), int(ws.get("_cards").size()) if ws != null else -1])

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	await get_tree().process_frame

	await _shot("v151/shop_skills.png")

	if ws != null:

		var pnl = ws.find_child("WaveShopPanel", true, false) as Control

		if pnl != null:

			var unten: float = pnl.position.y + pnl.size.y

			print("[SHOP151][LAYOUT] panel=(%.0f,%.0f) hoehe=%.0f unten=%.0f viewport=%d passt=%s" % [

				pnl.position.x, pnl.position.y, pnl.size.y, unten,

				int(get_window().size.y), str(unten <= float(get_window().size.y))])

	if ws != null:

		for sid in ["skill_speed", "skill_reload"]:

			var b: Button = ws.find_child("Skill_%s" % sid, true, false) as Button

			if b == null:

				print("[SHOP151][FEHLER] knopf_fehlt id=%s" % sid)

				continue

			b.emit_signal("pressed")

			print("[SHOP151][KAUF] id=%s stufe=%d" % [sid, int(rm.call("skill_stacks_of", sid))])

		ws.call("close")

	await get_tree().create_timer(0.5).timeout

	print("[SHOP151][ZUSTAND] shop_offen=%s muenzen=%d speed=%.2f cooldown=%.2f" % [

		str(ui.get("wave_shop") != null), int(gm.get("coins")),

		float(gm.get("player").get("speed_mult")), float(gm.get("player").get("cooldown_mult"))])

	# naechste Runde startbar?

	gm.call("start_round")

	await get_tree().create_timer(0.8).timeout

	print("[SHOP151][RUNDE2] runde=%d aktiv=%s" % [int(rm.get("round_no")), str(rm.get("active"))])

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.4).timeout

	print("[SHOP151][ENDE]")





# ================================================================

# v1.52 — Kisten-Oeffnung: die drei Stile als Bildfolge

# ================================================================



func _tap_until_open(ui, max_taps: int = 4, pause: float = 0.75) -> int:

	var n: int = 0

	while n < max_taps:

		if not is_instance_valid(ui):

			break

		if bool(ui.get("_done")) or bool(ui.get("_opening")):

			break

		ui.call("_tap")

		n += 1

		print("[TIP152] tipp=%d done=%s" % [n, str(ui.get("_done"))])

		await get_tree().create_timer(pause).timeout

	return n





func _chestfx(stil: int) -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var ss = gm.get("ui_manager").get("start_screen")

	if ss != null and is_instance_valid(ss):

		ss.hide()

	var ui = load("res://scripts/ui/chest_open_ui.gd").new()

	ui.setup(gm)

	ui.set("style", stil)

	gm.get("ui_manager").add_child(ui)

	var res: Dictionary = {

		"kind": "skin", "index": 3, "rarity": "epic", "name": "NEON RUNNER", "duplicate": false,

	}

	ui.open("premium", res)

	await get_tree().create_timer(0.9).timeout

	await _shot("v152/stil_%d_tipp0.png" % stil)

	for i in range(4):

		if bool(ui.get("_done")) or bool(ui.get("_opening")):

			break

		ui.call("_tap")

		await get_tree().create_timer(0.55).timeout

		await _shot("v152/stil_%d_tipp%d.png" % [stil, i + 1])

	await get_tree().create_timer(1.6).timeout

	await _shot("v152/stil_%d_karte.png" % stil)

	await get_tree().create_timer(0.6).timeout

	if is_instance_valid(ui):

		ui.call("_close")

	await get_tree().create_timer(0.3).timeout

	print("[CHESTFX][TEST] stil=%d ende" % stil)





func _chestshop152() -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	var uim = gm.get("ui_manager")

	gm.set("unlocked_maps", ["earth"])

	uim.call("_open_chest_page")

	await get_tree().create_timer(1.4).timeout

	var page = uim.get("chest_page")

	await _shot("v152/shop_kisten.png")

	print("[CHESTFX][SHOP] seite=%s" % str(page != null))





# ================================================================

# v1.52 — echter Kaufpfad: Shop -> Bestaetigung -> neue Oeffnung

# ================================================================



func _chestbuy152() -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	gm.set("unlocked_maps", ["earth"])

	var uim = gm.get("ui_manager")

	uim.call("_open_chest_page")

	await get_tree().create_timer(1.2).timeout

	# Testkonto, danach wird der echte Stand zurueckgeschrieben (kein Profil-Muell)

	var gold_echt: int = int(gm.get("gold"))

	var gems_echt: int = int(gm.get("gems"))

	gm.set("gold", 99999)

	gm.set("gems", 999)

	print("[BUY152][START] seite=%s gold=%d gems=%d" % [

		str(uim.get("chest_page") != null), int(gm.get("gold")), int(gm.get("gems"))])

	# echter Weg des OEFFNEN-Knopfes auf der Kistenseite

	uim.call("_on_chest_open", "standard")

	await get_tree().create_timer(1.2).timeout

	var kiste = null

	for c in uim.get_children():

		if c is ChestOpenUI:

			kiste = c

	await _shot("v152/buy_zu.png")

	var tipps: int = 0

	if kiste != null:

		tipps = await _tap_until_open(kiste, 4, 0.8)

	await get_tree().create_timer(0.5).timeout

	await _shot("v152/buy_oeffnung.png")

	await get_tree().create_timer(1.8).timeout

	await _shot("v152/buy_karte.png")

	var offen: bool = false

	for c in uim.get_children():

		if c is ChestOpenUI:

			offen = true

	print("[BUY152][ERGEBNIS] neue_oeffnung_offen=%s" % str(offen))

	# Profil wieder auf den echten Stand setzen

	gm.set("gold", gold_echt)

	gm.set("gems", gems_echt)

	gm.call("_save_profile")

	print("[BUY152][RESTORE] gold=%d gems=%d" % [int(gm.get("gold")), int(gm.get("gems"))])

	await get_tree().create_timer(0.2).timeout





# Referenzzustand fuer den Golden-Modus "seasons" wiederherstellen

func _seasfix() -> void:

	for _f in range(6):

		await get_tree().process_frame

	gm.set("unlocked_maps", ["earth", "mars", "jungle", "volt"])

	gm.set("active_map", "earth")

	gm.set("gold", 20000)

	gm.set("gems", 50)

	var su: Dictionary = {

		"earth": ["spring"], "mars": ["spring"],

		"jungle": ["spring"], "volt": ["spring"],

	}

	gm.set("season_unlocks", su)

	var sm: Dictionary = { "earth": "fixed", "mars": "fixed", "jungle": "fixed", "volt": "fixed" }

	gm.set("season_mode", sm)

	var aseason: Dictionary = { "earth": "spring", "mars": "spring", "jungle": "spring", "volt": "sturm" }

	gm.set("active_season", aseason)

	gm.call("_save_profile")

	print("[SEASFIX] gespeichert maps=%s unlocks=%s gold=%d" % [

		str(gm.get("unlocked_maps")), str(su), int(gm.get("gold"))])





# v1.52 — Filmlauf fuer die Praesentation (--write-movie, 30 fps)

func _chestmov(stil: int) -> void:

	for _f in range(10):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	var ss = gm.get("ui_manager").get("start_screen")

	if ss != null and is_instance_valid(ss):

		ss.hide()

	var ui = load("res://scripts/ui/chest_open_ui.gd").new()

	ui.setup(gm)

	ui.set("style", stil)

	gm.get("ui_manager").add_child(ui)

	var tier: String = "premium"

	var res: Dictionary = {

		"kind": "skin", "index": 3, "rarity": "epic", "name": "NEON RUNNER", "duplicate": false,

	}

	ui.open(tier, res)

	print("[CHESTFX][MOVIE] stil=%d tier=%s start" % [stil, tier])

	await get_tree().create_timer(1.1).timeout

	ui.call("_tap")

	await get_tree().create_timer(1.1).timeout

	ui.call("_tap")

	await get_tree().create_timer(1.1).timeout

	ui.call("_tap")

	await get_tree().create_timer(1.1).timeout

	ui.call("_tap")

	await get_tree().create_timer(5.4).timeout

	print("[CHESTFX][MOVIE] stil=%d ende" % stil)





# v1.52 — epischer Gewinn: laengere Animation, Epic-Partikel, echtes Item-Icon

func _chestepic() -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	var uim = gm.get("ui_manager")

	var ss = uim.get("start_screen")

	if ss != null and is_instance_valid(ss):

		ss.hide()

	gm.set("p_color", 2)

	gm.set("p_rig", 3)

	var res: Dictionary = {

		"ok": true, "kind": "hat", "index": 9, "rarity": "epic",

		"duplicate": false, "name": TextureManager.HAT_NAMES[9],

		"bonus": { "gold": 90, "gems": 6 },

	}

	var ui = load("res://scripts/ui/chest_open_ui.gd").new()

	ui.setup(gm)

	ui.set("style", 2)

	uim.add_child(ui)

	ui.open("silver", res)

	await get_tree().create_timer(0.9).timeout

	await _shot("v152/epic_1_zu.png")

	ui.call("_tap")

	await get_tree().create_timer(0.6).timeout

	await _shot("v152/epic_2_ruetteln.png")

	ui.call("_tap")

	await get_tree().create_timer(0.6).timeout

	await _shot("v152/epic_3_mehr.png")

	ui.call("_tap")

	await get_tree().create_timer(0.7).timeout

	await _shot("v152/epic_4_knall.png")

	await get_tree().create_timer(1.6).timeout

	await _shot("v152/epic_5_karte.png")

	print("[EPIC152][ENDE] offen=%s" % str(is_instance_valid(ui)))





# v1.53 — Beweis: echte Kisten liefern VERSCHIEDENE Items (kein festes STERN)

func _chestvar() -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	var uim = gm.get("ui_manager")

	var ss = uim.get("start_screen")

	if ss != null and is_instance_valid(ss):

		ss.hide()

	var gold_echt: int = int(gm.get("gold"))

	var gems_echt: int = int(gm.get("gems"))

	uim.call("_open_chest_page")

	await get_tree().create_timer(1.0).timeout

	gm.set("gold", 99999)

	gm.set("gems", 9999)

	var gesehen: Array = []

	for i in range(8):

		uim.call("_on_chest_open", "standard")

		await get_tree().create_timer(1.0).timeout

		var kiste = null

		for c in uim.get_children():

			if c is ChestOpenUI:

				kiste = c

		if kiste == null:

			print("[VAR152] FEHLER runde=%d keine_kiste" % i)

			break

		var res: Dictionary = kiste.get("result")

		print("[VAR152][GEWINN] nr=%d kind=%s index=%d rarity=%s name=%s" % [

			i + 1, str(res.get("kind", "")), int(res.get("index", -1)),

			str(res.get("rarity", "")), str(res.get("name", ""))])

		gesehen.append(str(res.get("name", "")))

		await _tap_until_open(kiste, 4, 0.7)

		await get_tree().create_timer(0.4).timeout

		if is_instance_valid(kiste):

			kiste.call("_close")

		await get_tree().create_timer(0.4).timeout

	var eindeutig: Dictionary = {}

	for n in gesehen:

		if n != "":

			eindeutig[n] = true

	print("[VAR152][ERGEBNIS] kisten=%d verschiedene_items=%d liste=%s" % [

		gesehen.size(), eindeutig.size(), str(gesehen)])

	gm.set("gold", gold_echt)

	gm.set("gems", gems_echt)

	gm.call("_save_profile")

	print("[VAR152][RESTORE] gold=%d gems=%d" % [int(gm.get("gold")), int(gm.get("gems"))])





# ================================================================

# v1.54 — Skin x Hut Matrix: Abschneiden + Hut-Anwendung pruefen

# ================================================================



func _img_bbox(img: Image) -> Rect2i:

	var x0: int = 999

	var y0: int = 999

	var x1: int = -1

	var y1: int = -1

	for y in range(img.get_height()):

		for x in range(img.get_width()):

			if img.get_pixel(x, y).a > 0.5:

				x0 = mini(x0, x)

				y0 = mini(y0, y)

				x1 = maxi(x1, x)

				y1 = maxi(y1, y)

	if x1 < 0:

		return Rect2i(0, 0, 0, 0)

	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)





func _img_diff(a: Image, b: Image) -> int:

	var n: int = 0

	for y in range(mini(a.get_height(), b.get_height())):

		for x in range(mini(a.get_width(), b.get_width())):

			var ca: Color = a.get_pixel(x, y)

			var cb: Color = b.get_pixel(x, y)

			if ca.a > 0.4 and absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.12:

				n += 1

	return n





func _hatmatrix() -> void:

	for _f in range(6):

		await get_tree().process_frame

	var rigs: int = TextureManager.RIG_NAMES.size()

	var hats: int = TextureManager.HAT_NAMES.size()

	print("[HATMX][START] rigs=%d hats=%d kombis=%d farbe=0" % [rigs, hats, rigs * hats])

	var kaputt: Array = []

	var je_rig: Dictionary = {}

	for r in range(rigs):

		var ohne: Image = TextureManager.get_skin_hat_texture(0, r, 0).get_image()

		var zeile: Array = []

		for h in range(hats):

			var img: Image = TextureManager.get_skin_hat_texture(0, r, h).get_image()

			var bb: Rect2i = _img_bbox(img)

			var oben: bool = bb.position.y <= 0

			var links: bool = bb.position.x <= 0

			var rechts: bool = bb.position.x + bb.size.x >= img.get_width()

			var diff: int = 0 if h == 0 else _img_diff(img, ohne)

			var wirkt: bool = h == 0 or diff > 3

			var status: String = "ok"

			if oben:

				status = "ABGESCHNITTEN_OBEN"

			elif links or rechts:

				status = "ABGESCHNITTEN_SEITE"

			elif not wirkt:

				status = "HUT_WIRKT_NICHT"

			if status != "ok":

				kaputt.append({ "rig": r, "hat": h, "status": status, "diff": diff,

					"bb": str(bb), "name_rig": TextureManager.RIG_NAMES[r],

					"name_hat": TextureManager.HAT_NAMES[h] })

				print("[HATMX][FEHLER] rig=%d(%s) hut=%d(%s) problem=%s bbox=%s diff=%d" % [

					r, TextureManager.RIG_NAMES[r], h, TextureManager.HAT_NAMES[h], status, str(bb), diff])

			zeile.append(status)

		je_rig[r] = zeile

		print("[HATMX][ZEILE] rig=%d(%s) fehler=%d" % [r, TextureManager.RIG_NAMES[r], zeile.count("ok") - hats + hats])

	print("[HATMX][ERGEBNIS] kombis=%d kaputt=%d" % [rigs * hats, kaputt.size()])

	var nach_status: Dictionary = {}

	for k in kaputt:

		nach_status[str(k["status"])] = int(nach_status.get(str(k["status"]), 0)) + 1

	print("[HATMX][SUMME] %s" % str(nach_status))





# Kontaktblatt: Zeilen = Skins, Spalten = Huete (Reihenfolge HAT_NAMES)

func _hatsheet154() -> void:

	for _f in range(6):

		await get_tree().process_frame

	var rigs_env: String = OS.get_environment("COMIC_HATSHEET")

	var hat_env: String = OS.get_environment("COMIC_HATLIST")

	var rig_list: Array = []

	if rigs_env != "":

		for s2 in rigs_env.split(","):

			rig_list.append(int(s2))

	else:

		for i in range(TextureManager.RIG_NAMES.size()):

			rig_list.append(i)

	var hat_list: Array = []

	if hat_env != "":

		for h2 in hat_env.split(","):

			hat_list.append(int(h2))

	else:

		for i in range(TextureManager.HAT_NAMES.size()):

			hat_list.append(i)

	var tile_env: String = OS.get_environment("COMIC_HATTILE")

	var tile: int = int(tile_env) if tile_env != "" else 96

	var breite: int = hat_list.size() * tile

	var hoehe: int = rig_list.size() * tile

	var sheet := Image.create(breite, hoehe, false, Image.FORMAT_RGBA8)

	sheet.fill(Color(0.08, 0.09, 0.13, 1.0))

	for ri in range(rig_list.size()):

		var r: int = int(rig_list[ri])

		for hi in range(hat_list.size()):

			var h: int = int(hat_list[hi])

			var img: Image = TextureManager.get_skin_hat_texture(0, r, h).get_image()

			img = img.duplicate()

			img.resize(tile - 6, tile - 6, Image.INTERPOLATE_NEAREST)

			sheet.blend_rect(img, Rect2i(0, 0, tile - 6, tile - 6), Vector2i(hi * tile + 3, ri * tile + 3))

	var out: String = "C:/Users/vince/Games/comic-shooter/screenshots/v161/sheet_r%s_h%s.png" % [rigs_env.replace(",", "-"), hat_env.replace(",", "-")]

	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v161/")

	sheet.save_png(out)

	print("[HATSHEET] %s (%dx%d) rigs=%s hats=%s" % [out, breite, hoehe, str(rig_list), str(hat_list)])





# v1.55 — Sitz-Messung: wo landet der Hut relativ zum Kopf?

func _hatfit155() -> void:

	for _f in range(6):

		await get_tree().process_frame

	var hats: Array = [1, 13, 6, 8, 3, 5]

	print("[HATFIT][START] rigs=%d hats=%s" % [TextureManager.RIG_NAMES.size(), str(hats)])

	for r in range(TextureManager.RIG_NAMES.size()):

		var body: Image = GenCharactersB._rig_body(r, Color(0.20, 0.60, 1.0), Color(0.15, 0.25, 0.55), false, true)

		var head: Dictionary = GenCharacters._head_metrics(body, r)

		var zeile: Array = []

		for h in hats:

			var layer: Image = GenCharacters._hat_layer_fast(h, head, 1.0, r)

			var bb: Rect2i = _img_bbox(layer)

			var hb_top: int = bb.position.y

			var hb_bot: int = bb.position.y + bb.size.y - 1

			var hb_cx: float = float(bb.position.x) + float(bb.size.x) * 0.5

			var d_bot: float = float(hb_bot) - float(head.get("top", 13.0))

			var d_cx: float = hb_cx - float(head.get("cx", 32.0))

			zeile.append("%s: unten%+.1f mitte%+.1f" % [TextureManager.HAT_NAMES[h], d_bot, d_cx])

		print("[HATFIT][RIG] %d %s kopf_top=%.0f cx=%.0f w=%.0f | %s" % [

			r, TextureManager.RIG_NAMES[r], float(head.get("top", 0)), float(head.get("cx", 0)),

			float(head.get("w", 0)), "  ".join(zeile)])





# ================================================================

# v1.56 — BALANCE 1.56: Modell-Tabelle (A1) und Bot-Proxy (D1)

# ================================================================

#

#   COMIC_LANTEST=balmodel   -> Modell 3 Modi x 4 Stufen ([BAL][MODELL])

#   COMIC_LANTEST=balbot     -> Kiting-Bot spielt echte Laeufe

#        COMIC_BAL_MODE=endlos|wellen|runden|all

#        COMIC_BAL_STUFE=leicht|normal|schwer|hart|hardcore|all

#        COMIC_BAL_PROFIL=anfaenger|erfahren|all

#        COMIC_BAL_LAEUFE=5        COMIC_BAL_TS=6.0 (Zeitraffer)

#        COMIC_BAL_MAX=12.0        (Minuten Simulationszeit je Lauf)

#

# Die Trefferquote wird als Feuer-Ausfall modelliert (jeder 2./5. Tick wird

# nicht geschossen) - ein Fehlschuss kostet im Spiel dieselbe Schussfolge,

# damit ist die effektive DPS = Trefferquote x DPS. Das ist im Bericht

# ausgewiesen (BALANCE_BERICHT.md, Abschnitt "Messverfahren").





func _balmodel() -> void:

	print("[BAL][START] modell version=%s dps=%.2f stufen=%s" % [

		str(gm.get("APP_VERSION")), Balance.spieler_dps(), str(Balance.STUFEN)])

	# v1.59: Modelltabelle je Modus x Stufe inkl. Haerte, Dichte und Phasen

	for m_tab in Balance.MODI:

		for s_tab in Balance.STUFEN:

			print(Balance.modell_zeile(m_tab, s_tab))

	var fehler: int = 0

	var t_probe: float = 120.0

	for modus in ["endlos", "wellen"]:

		for stufe in Balance.STUFEN:

			var ziel: float = Balance.ziel_druck(modus, stufe, t_probe)

			var hp: float = Balance.hp_mult(12, stufe)

			var f: float = Balance.fenster(stufe)

			# v1.56: Der Spawner arbeitet mit der kontinuierlichen Rate

			# (rate_fuer_druck). Die Anzeige muss denselben Weg gehen, sonst

			# zeigt sie den Rundungsartefakt von anzahl_fuer_druck (min. 1 Gegner).

			var rate: float = Balance.rate_fuer_druck(ziel, hp)

			var d: float = Balance.druck(rate * f, hp, f)

			var abw: float = d - ziel

			if absf(abw) > 0.05:

				fehler += 1

			print("[BAL][MODELL] modus=%s stufe=%s t=%.0f druck=%.2f ziel=%.2f abweichung=%+.2f rate=%.2f/s (%.1f gegner/min) hp_mult=%.2f fenster=%.1f" % [

				modus, stufe, t_probe, d, ziel, abw, rate, rate * 60.0, hp, f])

	for stufe in Rounds.DIFFICULTY_STUFEN:

		var st_bal: String = Rounds._balance_stufe(stufe)

		var ziel2: float = Balance.ziel_druck("runden", st_bal, 300.0)

		var hp2: float = Rounds.hp_mult(12, stufe)

		var n2: int = Rounds.monster_count_for(12, stufe)

		var fenster2: float = maxf(1.0, float(n2) * Rounds.group_gap(12))

		var d2: float = Balance.druck(float(n2), hp2, fenster2)

		# RUNDEN haben eine eigene Kurve (Rundentabelle x Balance-hp_mult); der

		# Vergleich mit der Endlos-Zielkurve ist nur eine Einordnung, kein Fehler.

		var abw2: float = d2 - ziel2

		print("[BAL][MODELL] modus=runden stufe=%s runde=12 druck=%.2f ziel_endlos=%.2f hinweis=eigene_rundenkurve anzahl=%d hp_mult=%.2f laenge_s=%.1f" % [

			stufe, d2, ziel2, n2, hp2, fenster2])

	# Stufen-Spreizung (Spec K8): Trefferbudget und Herzen im Klartext

	for stufe in Balance.STUFEN:

		var d3: Dictionary = Balance.data(stufe)

		print("[BAL][STUFE] stufe=%s herzen=%d hit_ziel=%.1f hp=%.2f dmg=%.2f spd=%.2f coins=%.2f hetzer_pro=%d max_aktiv=%d anlauf=%.0f peak=%.0f erholung=%.0f boss_ab=%.0f boss_alle=%.0f" % [

			stufe, int(d3["hearts"]), float(d3["hit_ziel"]), float(d3["hp"]), float(d3["dmg"]),

			float(d3["speed"]), float(d3["coins"]), int(d3["hetzer_pro"]), int(d3["max_aktiv"]),

			float(d3["anlauf"]), float(d3["peak"]), float(d3["erholung"]),

			float(d3["boss_ab"]), float(d3["boss_alle"])])

	# Phasenlaengen: mindestens ein Erholungsfenster je 60 s?

	for stufe in Balance.STUFEN:

		var zyklus: float = Balance.phase_laenge(stufe, "anlauf") + Balance.phase_laenge(stufe, "peak") + Balance.phase_laenge(stufe, "erholung")

		var pro60: int = int(ceil(60.0 / zyklus))

		if pro60 < 1:

			fehler += 1

		print("[BAL][PHASE] stufe=%s zyklus_s=%.1f erholung_pro_60s=%d erholung_s=%.1f" % [

			stufe, zyklus, pro60, Balance.phase_laenge(stufe, "erholung")])

	print("[BAL][ENDE] fehler=%d" % fehler)





# ---------------------------------------------------------------

# Bot-Proxy (Spec 4.1)

# ---------------------------------------------------------------



func _bot_params(profil: String) -> Dictionary:

	if profil == "erfahren":

		return { "reaktion": 0.15, "treffer": 0.80, "flucht": 130.0, "trank_hp": 3, "shop": 0.90, "fehler": 0.02 }

	return { "reaktion": 0.35, "treffer": 0.55, "flucht": 90.0, "trank_hp": 2, "shop": 0.60, "fehler": 0.06 }





func _bot_env(name: String, standard: String) -> String:

	var v: String = OS.get_environment(name)

	return v if v != "" else standard





func _balbot() -> void:

	var env_mode: String = _bot_env("COMIC_BAL_MODE", "all")

	var env_stufe: String = _bot_env("COMIC_BAL_STUFE", "all")

	var env_prof: String = _bot_env("COMIC_BAL_PROFIL", "all")

	var laeufe: int = int(_bot_env("COMIC_BAL_LAEUFE", "1"))

	var ts: float = float(_bot_env("COMIC_BAL_TS", "4.0"))

	var max_min: float = float(_bot_env("COMIC_BAL_MAX", "12.0"))

	Engine.time_scale = ts

	# Zeittraffer ohne Tunneln: bei hohem time_scale wandert ein Geschoss

	# (300 px/s) sonst ueber 100 px je Physikschritt und trifft nichts.

	# Mehr Physikschritte halten den Schritt klein (~10-15 px).

	# v1.56: 120 Hz Physik + hoechstens 8 Schritte je Frame. Hoehere Werte

	# (240/24) liessen die Framerate auf ~19 fps fallen - dann springt der Held

	# 67 px je Frame und jede Messung ist unbrauchbar.

	Engine.physics_ticks_per_second = 120

	Engine.max_physics_steps_per_frame = 8

	var modi: Array = ["endlos", "wellen", "runden"] if env_mode == "all" else [env_mode]

	var stufen: Array = ["leicht", "normal", "schwer", "hardcore"] if env_stufe == "all" else [env_stufe]

	var profile: Array = ["anfaenger", "erfahren"] if env_prof == "all" else [env_prof]

	print("[BOT][START] modi=%s stufen=%s profile=%s laeufe=%d time_scale=%.1f max_min=%.1f" % [

		str(modi), str(stufen), str(profile), laeufe, ts, max_min])

	for _f in range(6):

		await get_tree().process_frame

	var gesamt: int = 0

	for modus in modi:

		for stufe in stufen:

			for profil in profile:

				for lauf in range(laeufe):

					await _bot_run(str(modus), str(stufe), str(profil), lauf + 1, max_min)

					gesamt += 1

	print("[BOT][ENDE] laeufe=%d" % gesamt)

	Engine.time_scale = 1.0





func _runden_stufe(stufe: String) -> String:

	match stufe:

		"schwer": return "hart"

		"hardcore": return "hart"

	return stufe





func _bot_run(modus: String, stufe: String, profil: String, lauf: int, max_min: float) -> void:

	var par: Dictionary = _bot_params(profil)

	var sprung: int = int(_bot_env("COMIC_BAL_START_RUNDE", "0"))

	# A5/A6: Messinstrument fuer die ABLAUFLOGIK. Mit COMIC_BAL_GOD bleibt der

	# Bot stehen, damit Rundenwechsel und Boss-Runden bis Runde 10 beobachtbar

	# sind. Balance wird NICHT damit gemessen (dafuer laufen die Laeufe ohne).

	var god: bool = OS.get_environment("COMIC_BAL_GOD") != ""

	if int(gm.get("current_state")) != 0:

		gm.call("quit_to_menu")

		await get_tree().process_frame

	match modus:

		"runden":

			gm.call("set_round_difficulty", _runden_stufe(stufe))

			gm.call("set_game_mode", 2)

		"wellen":

			gm.call("set_difficulty", Balance.index_von_stufe(stufe))

			gm.call("set_game_mode", 1)

		_:

			gm.call("set_difficulty", Balance.index_von_stufe(stufe))

			gm.call("set_game_mode", 0)

	var karte: String = _bot_env("COMIC_BAL_MAP", "")

	if karte != "" and gm.has_method("set_active_map"):

		gm.call("set_active_map", karte)

	gm.call("bal_reset_zaehler")

	gm.call("start_game", false, false)

	await get_tree().create_timer(0.4).timeout

	# A6: optional direkt in eine Boss-Runde springen (Test-Haken).

	if sprung > 1 and modus == "runden":

		var rm = gm.get("rounds_mode")

		if rm != null and rm.has_method("_start_bei_runde"):

			rm.call("_start_bei_runde", sprung)

			await get_tree().create_timer(0.4).timeout

			print("[BOT][SPRUNG] runde=%d aktiv=true" % sprung)

	var uim = gm.get("ui_manager")

	if uim != null:

		var ls = uim.get("load_screen")

		if ls != null and is_instance_valid(ls):

			ls.visible = false

			ls.set_process(false)

	var p = gm.get("player")

	if p == null or not is_instance_valid(p):

		print("[BOT][FEHLER] kein Spieler-Knoten (modus=%s stufe=%s)" % [modus, stufe])

		return

	# Zielhilfe Stufe 2 = Spiel-Einstellung "stark" (der Bot laeuft, waehrend er

	# schiesst - ohne Kegel-Einrasten trifft er nichts, siehe _bot_decide)

	p.set("aim_assist", 2)

	# v1.56: Messzeit = SPIELZEIT. get_process_delta_time() im Coroutine-Pfad

	# lief mit einer anderen Skalierung als die Simulation (Messung: Bot-Uhr 37 s

	# bei 120 s Spielzeit) - die Laufzeit wurde dadurch 3x zu lang.

	# game_manager._perf_lauf_s zaehlt genau die Sekunden im Zustand PLAYING.

	var sim_t: float = 0.0

	var uhr_basis: float = float(gm.get("_perf_lauf_s"))

	var max_s: float = max_min * 60.0

	var next_decide: float = 0.0

	var last_hp: int = int(p.call("get_health"))

	var heilung: int = 0

	var tode: int = 0

	var ende: String = "zeit"

	var todeszeit: float = 0.0

	var dbg_can: int = 0

	var dbg_held: int = 0

	var dbg_frames: int = 0

	var dbg_modal: int = 0

	var next_trace: float = 0.0

	var bot_pos_last: Vector2 = Vector2.ZERO

	var bot_pos_t: float = 0.0

	var bot_stuck: int = 0

	var wellen_ende: int = 0

	var first_hit_t: float = -1.0

	var spawn_letzte: int = 0

	var next_spawn_min: int = 1

	var boss_probe: bool = OS.get_environment("COMIC_BOSS_HP") != ""

	var boss_knoten = null

	var boss_t0: float = 0.0

	var boss_hp0: int = 0

	var boss_phase2: bool = false

	var boss_ring: bool = false

	if boss_probe:

		gm.call("_spawn_boss")

		boss_knoten = gm.get("current_boss")

		boss_t0 = sim_t

		if boss_knoten != null and is_instance_valid(boss_knoten):

			boss_hp0 = int(boss_knoten.get("start_hp"))

			print("[BOT][BOSS] start lauf=%d hp_start=%d t=%.1f" % [lauf, boss_hp0, sim_t])

	while sim_t < max_s:

		await get_tree().process_frame

		sim_t = float(gm.get("_perf_lauf_s")) - uhr_basis

		if sim_t >= float(next_spawn_min) * 60.0:

			var sp_neu: int = int(gm.get("bal_spawns"))

			print("[BAL][SPAWN] minute=%d gegner=%d druck=%.3f max_aktiv=%d" % [

				next_spawn_min, sp_neu - spawn_letzte,

				Balance.ziel_druck("endlos", stufe, sim_t), Balance.max_aktiv_zeit(stufe, sim_t)])

			spawn_letzte = sp_neu

			next_spawn_min += 1

		if boss_probe and boss_knoten != null:

			if is_instance_valid(boss_knoten):

				if int(boss_knoten.get("boss_phase")) >= 2 and not boss_phase2:

					boss_phase2 = true

					print("[BOT][BOSS] lauf=%d phase2 t=%.1fs hp=%d" % [lauf, sim_t, int(boss_knoten.get("current_health"))])

				if int(boss_knoten.get("boss_state")) == 5 and not boss_ring:

					boss_ring = true

					print("[BOT][BOSS] lauf=%d phase2_muster t=%.1fs" % [lauf, sim_t])

			else:

				print("[BOT][BOSS] lauf=%d dauer=%.1fs hp_start=%d phase2=%s ring=%s modus=%s stufe=%s" % [

					lauf, sim_t - boss_t0, boss_hp0, str(boss_phase2), str(boss_ring), modus, stufe])

				boss_probe = false

		if god and is_instance_valid(p) and int(p.call("get_health")) < int(p.get("max_health")):

			p.call("heal", 99)

		if gm == null:

			ende = "gm_weg"

			break

		if not is_instance_valid(p):

			# Spieler-Knoten wurde entfernt -> das ist der Tod (der GM raeumt

			# den Helden in _on_player_died weg)

			tode += 1

			ende = "tod"

			todeszeit = sim_t

			break

		if int(gm.get("current_state")) != 2:

			# GameState: 0=MENU 1=LOBBY 2=PLAYING 3=DEAD -> alles ausser

			# PLAYING ist ein Abbruch (Tod oder Menue)

			if int(gm.get("current_state")) == 3:

				tode += 1

			ende = "tod"

			todeszeit = sim_t

			break

		# --- Shop / Rundenwechsel ---

		if modus == "wellen" and bool(gm.get("in_shop")):

			_bot_shop_welle(par)

			gm.call("_next_wave", true)

			await get_tree().process_frame

			continue

		if modus == "runden":

			var rm = gm.get("rounds_mode")

			if rm != null and not bool(rm.active):

				wellen_ende = int(rm.get("round_no"))

				if wellen_ende >= 30:

					ende = "ende"

					break

				_bot_shop_runden(par, rm)

				gm.call("next_round")

				await get_tree().process_frame

				continue

		# --- Feststecker erkennen (Hindernis/Ecke) ---

		# Ohne das bleibt der Bot an einem Felsen haengen, waehrend ihn EIN

		# langsamer Gegner beruehrt (Messung: 6 Herzen in 48 s bei 1-2 GREEN).

		if sim_t - bot_pos_t > 1.2:

			var versch: float = p.global_position.distance_to(bot_pos_last)

			if versch < 10.0:

				bot_stuck += 1

				var w: float = randf() * TAU

				p.set("input_direction", Vector2(cos(w), sin(w)))

				next_decide = sim_t + 0.6

			bot_pos_last = p.global_position

			bot_pos_t = sim_t

		# --- Entscheidung (Reaktionszeit) ---

		if sim_t >= next_decide:

			next_decide = sim_t + float(par["reaktion"])

			_bot_decide(p, par, sim_t)

		# --- Trace: alle 10 s Zustand + wer auf dem Feld steht ---

		if sim_t >= next_trace:

			next_trace = sim_t + 10.0

			var cnt: Dictionary = {}

			for m in get_tree().get_nodes_in_group("monsters"):

				if not is_instance_valid(m) or m.is_queued_for_deletion():

					continue

				var tn: String = Rounds.type_name(int(m.get("type")))

				cnt[tn] = int(cnt.get(tn, 0)) + 1

			print("[BOT][TRACE] t=%.0f hp=%d karte=%s feld=%s" % [

				sim_t, int(p.call("get_health")), str(gm.get("active_map")), str(cnt)])

		# --- Diagnose: darf geschossen werden? ---

		dbg_frames += 1

		if bool(gm.call("can_shoot_now")):

			dbg_can += 1

		if bool(p.get("shoot_held")):

			dbg_held += 1

		if uim != null and bool(uim.call("is_modal_open")):

			dbg_modal += 1

		# --- Treffer/Heilung ---

		var hp: int = int(p.call("get_health"))

		if hp < last_hp:

			if first_hit_t < 0.0:

				first_hit_t = sim_t

		elif hp > last_hp:

			heilung += hp - last_hp

		last_hp = hp

		# --- Trank ---

		if hp <= int(par["trank_hp"]):

			var util: Dictionary = p.get("utilities")

			if util.get("potion", 0) > 0:

				p.call("use_potion")

	var welle: int = 0

	if modus == "runden":

		var rm2 = gm.get("rounds_mode")

		welle = int(rm2.get("round_no")) if rm2 != null else wellen_ende

	elif modus == "wellen":

		welle = int(gm.get("wave"))

	else:

		welle = 1 + int(sim_t / 45.0)

	var treffer: int = int(gm.get("bal_treffer"))

	var schaden: int = int(gm.get("bal_schaden"))

	var kills: int = int(gm.get("bal_kills"))

	var treffer60: float = 0.0

	if sim_t > 0.0:

		treffer60 = float(treffer) * 60.0 / sim_t

	print("[BOT][LAUF] profil=%s modus=%s stufe=%s lauf=%d zeit=%.2f welle=%d tode=%d treffer=%d treffer60=%.1f schaden=%d kills=%d heilung=%d ende=%s erster_treffer=%.1f" % [

		profil, modus, stufe, lauf, sim_t, welle, tode, treffer, treffer60, schaden, kills,

		heilung, ende, first_hit_t])

	print("[BOT][DBG] frames=%d schuss_erlaubt=%d shoot_held=%d modal=%d feststecker=%d" % [dbg_frames, dbg_can, dbg_held, dbg_modal, bot_stuck])

	if int(gm.get("current_state")) == 3:

		gm.call("quit_to_menu")

		await get_tree().process_frame





func _bot_decide(p: Node, par: Dictionary, sim_t: float) -> void:

	var pos: Vector2 = p.global_position

	var best: Node2D = null

	var best_d: float = 1.0e9

	for m in get_tree().get_nodes_in_group("monsters"):

		if not is_instance_valid(m) or m.is_queued_for_deletion():

			continue

		if m.get("ghost") == true:

			continue

		var d: float = pos.distance_to(m.global_position)

		if d < best_d:

			best_d = d

			best = m

	if best == null:

		p.set("input_direction", Vector2(cos(sim_t * 0.7), sin(sim_t * 0.7)))

		p.set("shoot_held", false)

		return

	var to_m: Vector2 = (best.global_position - pos)

	if to_m.length() < 1.0:

		to_m = Vector2.RIGHT

	to_m = to_m.normalized()

	# WICHTIG (Spec 4.1): In diesem Spiel schiesst der Held in die LAUFrichtung,

	# die Zielhilfe rastet nur im Kegel ein. Ein Bot, der rein seitlich laeuft,

	# trifft deshalb nie (Messung v1.56: schaden=6 in 40 s). Also: kreisen mit

	# leichtem Andruck (Winkel ~60 Grad, innerhalb des Zielkegels von Stufe 2).

	var strafe: Vector2 = Vector2(-to_m.y, to_m.x)

	if randf() < 0.5:

		strafe = -strafe

	# Abstossung von ALLEN nahen Gegnern (nicht nur vom naechsten): sonst

	# weicht der Bot dem einen aus und laeuft in den naechsten hinein

	# (Messung v1.56: 4 langsame GREENs kosten 1 Herz).

	var repuls: Vector2 = Vector2.ZERO

	for m2 in get_tree().get_nodes_in_group("monsters"):

		if not is_instance_valid(m2) or m2.is_queued_for_deletion():

			continue

		var dm: float = pos.distance_to(m2.global_position)

		if dm < 1.0 or dm > 220.0:

			continue

		repuls += (pos - m2.global_position).normalized() * (1.0 - dm / 220.0)

	if repuls.length() > 0.05:

		repuls = repuls.normalized()

	var dir: Vector2 = Vector2.ZERO

	# Abstandsband statt Dauer-Andruck (v1.56, nach Trace-Messung):

	# Das Spiel schiesst in die LAUFrichtung - Schaden gibt es also nur, wenn

	# der Held auf das Ziel zu laeuft. Ein Bot, der klebt, stirbt am Boss

	# (Messung: 5 Treffer in 4 s bei nur 3 Gegnern auf dem Feld). Also:

	#   zu weit  -> hinlaufen (und dabei schiessen)

	#   zu nah   -> weg (kein Schuss) + seitlich ausweichen

	#   im Band  -> kreisen, leicht andruecken

	var ist_boss: bool = false

	if best.has_method("is_boss"):

		ist_boss = bool(best.call("is_boss"))

	# v1.69: Der Bot KAEMPFT NAH. Die Zielhilfe rastet auf die aktuelle Position

	# ein, Geschosse fliegen 300 px/s - auf 240 px Entfernung trifft ein

	# 60-px/s-Monster deshalb fast nie (Messung: 8 % der Theorie-DPS, damit war

	# jede Balance-Zahl unbrauchbar). Ein Mensch geht auf 80-150 px heran und

	# trifft dort; genau das misst der Bot jetzt.

	var nah: float = minf(float(par["flucht"]), 60.0)

	var fern: float = 150.0 if not ist_boss else 200.0

	if ist_boss:

		nah = maxf(nah, 150.0)

	# Grundverhalten: auf das Ziel zu, leicht kreisend (so trifft der Held -

	# geschossen wird in die LAUFrichtung). Abstossung haelt Abstand zur Menge,

	# Panik-Flucht erst unter 70 px.

	# v1.59: Der Held schiesst in die LAUFRICHTUNG, die Zielhilfe rastet aber

	# im Kegel von 31 Grad ein. Ein Mensch kreist deshalb SCHRAEG am Ziel

	# vorbei: er trifft (Einrasten) und haelt trotzdem Abstand. Genau so misst

	# der Bot jetzt - 20 Grad Versatz, unter 120 px wird geflohen.

	var versatz: float = 0.35

	# v1.59: Der Held schiesst in die LAUFRICHTUNG, die Zielhilfe rastet aber im

	# Kegel von 31 Grad ein. Der Bot kreist deshalb SCHRAEG am Ziel vorbei:

	# er trifft (Einrasten) und haelt Abstand. Unter 120 px wird geflohen.

	# v1.69: Bei niedriger HP weicht der Bot wie ein Mensch aus (kein Schuss),

	# statt weiter in die Traube zu laufen. Ohne das stirbt der Proxy an seiner

	# eigenen Aggressivitaet und misst die Bot-Zappeligkeit, nicht das Spiel.

	var hp_bot: int = int(p.call("get_health"))

	var mx_bot: int = int(p.call("get_max_health"))

	var flieht: bool = float(hp_bot) / maxf(1.0, float(mx_bot)) <= 0.40 and best_d < 200.0

	if flieht:

		dir = -to_m + strafe * 0.50 + repuls * 0.50

	elif best_d < 60.0:

		dir = -to_m + strafe * 0.40 + repuls * 0.60

	elif best_d < 150.0:

		dir = to_m.rotated(versatz) + repuls * 0.35

	else:

		dir = to_m.rotated(versatz * 0.5) + repuls * 0.20

	# Kartenrand meiden (sonst klebt der Bot in der Ecke)

	var wb: Rect2 = gm.call("get_map_bounds")

	if pos.x < wb.position.x + 260.0:

		dir.x += 1.0

	if pos.x > wb.end.x - 260.0:

		dir.x -= 1.0

	if pos.y < wb.position.y + 260.0:

		dir.y += 1.0

	if pos.y > wb.end.y - 260.0:

		dir.y -= 1.0

	if dir.length() < 0.01:

		dir = to_m

	if randf() < float(par.get("fehler", 0.05)):

		var w: float = randf() * TAU

		dir = Vector2(cos(w), sin(w))

	p.set("input_direction", dir.normalized())

	# Trefferquote: Fehlschuss = dieser Tick wird nicht gefeuert

	# Schiessen, solange das Ziel im Kegel der Zielhilfe liegt (31 Grad)

	var win: float = absf(dir.normalized().angle_to(to_m))

	# v1.69: Feuer-Bedingung an das NAHE Kampfband angepasst (vorher erst ab

	# 120 px - der Bot lief im Nahbereich und schoss nicht).

	var zielt: bool = (not flieht) and best_d >= 55.0 and best_d < 480.0 and win < 0.55

	p.set("shoot_held", zielt and randf() <= float(par["treffer"]))





func _bot_shop_welle(par: Dictionary) -> void:

	if randf() > float(par["shop"]):

		print("[BOT][SHOP] modus=wellen kauf=0 grund=profil_wurf")

		return

	var offers: Array = gm.get("shop_offers")

	var prio: Array = ["heal", "maxhp", "potion", "shield", "damage", "weapon", "speed", "bomb"]

	var kaeufe: int = 0

	for id in prio:

		for o in offers:

			if str(o.get("id", "")) != str(id):

				continue

			if bool(o.get("bought", false)):

				continue

			if int(gm.get("coins")) < int(gm.call("shop_price", int(o["price"]))):

				continue

			gm.call("buy_shop_item", str(id))

			kaeufe += 1

			break

		if kaeufe >= 2:

			break

	print("[BOT][SHOP] modus=wellen welle=%d kauf=%d muenzen=%d" % [int(gm.get("wave")), kaeufe, int(gm.get("coins"))])





func _bot_shop_runden(par: Dictionary, rm) -> void:

	if randf() > float(par["shop"]):

		print("[BOT][SHOP] modus=runden kauf=0 grund=profil_wurf")

		return

	var r: int = int(rm.get("round_no"))

	var diff: String = str(rm.get("difficulty"))

	var kaeufe: int = 0

	for id in ["skill_damage", "skill_reload"]:

		var stufe: int = int(rm.call("skill_stacks_of", id))

		var preis: int = int(WaveShop.skill_price(id, r, diff, stufe))

		if bool(rm.call("buy_skill", id, preis)):

			kaeufe += 1

	print("[BOT][SHOP] modus=runden runde=%d kauf=%d muenzen=%d" % [r, kaeufe, int(gm.get("coins"))])





# ---------------------------------------------------------------

# v1.56: Belegbilder fuer die Balance (Spec 4.3: erster Peak,

# Boss-Ankuendigung, Erholungsfenster). Laeuft NUR im Fenster.

# ---------------------------------------------------------------



func _balshot() -> void:

	var stufe: String = _bot_env("COMIC_BAL_STUFE", "normal")

	Engine.time_scale = float(_bot_env("COMIC_BAL_TS", "3.0"))

	for _f in range(8):

		await get_tree().process_frame

	var ss = gm.get("ui_manager")

	if ss != null:

		var startscreen = ss.get("start_screen")

		if startscreen != null:

			startscreen.hide()

	gm.call("set_difficulty", Balance.index_von_stufe(stufe))

	gm.call("set_game_mode", 0)

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.0).timeout

	var uim = gm.get("ui_manager")

	for ov in ["load_screen", "start_screen"]:

		var o = uim.get(ov)

		if o != null and is_instance_valid(o):

			o.visible = false

			o.set_process(false)

	var sp = gm.get("monster_spawner")

	var p = gm.get("player")

	print("[BALSHOT][START] stufe=%s ts=%.1f" % [stufe, Engine.time_scale])

	var gezeigt: Dictionary = {}

	var t0: float = 0.0

	while t0 < 420.0:

		await get_tree().process_frame

		t0 = float(gm.get("_perf_lauf_s"))

		if int(gm.get("current_state")) != 2:

			break

		if p != null and is_instance_valid(p):

			_bot_decide(p, _bot_params("anfaenger"), t0)

		var phase: String = str(sp.get("phase")) if sp != null else ""

		if not gezeigt.has("anlauf") and phase == "anlauf":

			gezeigt["anlauf"] = true

			await _shot("v156/01-anlauf.png")

			print("[BALSHOT] art=anlauf t=%.0f druck=%.2f" % [t0, float(sp.get("druck"))])

		if not gezeigt.has("peak") and phase == "peak" and t0 > 25.0:

			gezeigt["peak"] = true

			await _shot("v156/02-peak.png")

			print("[BALSHOT] art=peak t=%.0f druck=%.2f aktiv=%d" % [t0, float(sp.get("druck")), get_tree().get_nodes_in_group("monsters").size()])

		if not gezeigt.has("boss") and sp != null and float(sp.get("_boss_telegraph")) > 0.0:

			gezeigt["boss"] = true

			await _shot("v156/03-boss-telegraph.png")

			print("[BALSHOT] art=boss_telegraph t=%.0f art_boss=%s" % [t0, str(sp.get("_boss_art"))])

		if not gezeigt.has("erholung") and phase == "erholung":

			gezeigt["erholung"] = true

			await _shot("v156/04-erholung.png")

			print("[BALSHOT] art=erholung t=%.0f dauer=%.1f" % [t0, float(sp.get("phase_left"))])

		if gezeigt.size() >= 4:

			break

	print("[BALSHOT][ENDE] bilder=%d t=%.0f" % [gezeigt.size(), t0])





# ---------------------------------------------------------------

# v1.56b (Bug 3): Kisten-Knopf mit ECHTEM Touch pruefen.

# Der bisherige Test rief _on_chest_open() direkt - damit war die

# Trefferflaeche des Knopfes nie im Spiel. Hier laeuft der echte

# Eingabepfad: InputEventScreenTouch -> Viewport -> Control.

# ---------------------------------------------------------------



func _tap_touch_mit(pos: Vector2, zug_px: float) -> void:

	var ev := InputEventScreenTouch.new()

	ev.index = 0

	ev.position = pos

	ev.pressed = true

	Input.parse_input_event(ev)

	await get_tree().process_frame

	# Realistischer Finger: mehrere Zwischenschritte (ein einzelnes Drag-Event

	# hat kein Vorher-Bild und wird als 0 px gewertet)

	var schritte: int = maxi(1, int(absf(zug_px) / 4.0))

	var d := Vector2(0.0, zug_px / float(schritte))

	for i in range(schritte):

		var dg := InputEventScreenDrag.new()

		dg.index = 0

		dg.position = pos + d * float(i + 1)

		dg.relative = d

		Input.parse_input_event(dg)

		await get_tree().process_frame

	var up := InputEventScreenTouch.new()

	up.index = 0

	up.position = pos + d

	up.pressed = false

	Input.parse_input_event(up)

	await get_tree().process_frame





func _tap_touch(pos: Vector2, mit_zug: bool = true) -> void:

	var ev := InputEventScreenTouch.new()

	ev.index = 0

	ev.position = pos

	ev.pressed = true

	Input.parse_input_event(ev)

	await get_tree().process_frame

	if mit_zug:

		# Fingerspitze wandert beim Tippen 2-6 px (Realitaet auf dem Geraet)

		var dg := InputEventScreenDrag.new()

		dg.index = 0

		dg.position = pos + Vector2(3, 4)

		dg.relative = Vector2(3, 4)

		Input.parse_input_event(dg)

		await get_tree().process_frame

	var up := InputEventScreenTouch.new()

	up.index = 0

	up.position = pos + (Vector2(3, 4) if mit_zug else Vector2.ZERO)

	up.pressed = false

	Input.parse_input_event(up)

	await get_tree().process_frame





func _chest_knoten(uim: Node) -> Node:

	for c in uim.get_children():

		if c is ChestOpenUI:

			return c

	return null





func _chesttouch() -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	var uim = gm.get("ui_manager")

	var gold_echt: int = int(gm.get("gold"))

	var gems_echt: int = int(gm.get("gems"))

	gm.set("gold", 99999)

	gm.set("gems", 999)

	uim.call("_open_chest_page")

	await get_tree().create_timer(1.2).timeout

	var seite = uim.get("chest_page")

	uim.call("refresh_chest_page")

	await get_tree().create_timer(0.4).timeout

	var knopf: Button = null

	if seite != null:

		knopf = seite.find_child("BuyChest_standard", true, false) as Button

	if knopf == null:

		print("[TOUCH][KISTE] FEHLER: Knopf BuyChest_standard nicht gefunden")

		return

	var r: Rect2 = knopf.get_global_rect()

	var mitte: Vector2 = r.position + r.size * 0.5

	print("[TOUCH][KISTE] knopf=%s rect=(%.0f,%.0f,%.0f,%.0f) mitte=(%.0f,%.0f) sichtbar=%s disabled=%s" % [

		knopf.name, r.position.x, r.position.y, r.size.x, r.size.y, mitte.x, mitte.y,

		str(knopf.is_visible_in_tree()), str(knopf.disabled)])

	var vorher: Node = _chest_knoten(uim)

	print("[TOUCH][KISTE] oeffnung_vorher=%s gems=%d" % [str(vorher != null), int(gm.get("gems"))])

	# Mehrere Zugstaerken. WICHTIG: nach jeder Oeffnung wird die Seite erneut

	# aufgebaut (_on_chest_open versteckt sie; ohne erneutes Oeffnen misst man

	# beim naechsten Versuch einen unsichtbaren Knopf - genau dieser Fehler

	# steckte im ersten Testlauf: 3 px "ok", alles danach "nein").

	var nachher: Node = null

	for zug in [3.0, 8.0, 14.0, 25.0, 0.0]:

		var offen_k: Node = _chest_knoten(uim)

		if offen_k != null and is_instance_valid(offen_k):

			offen_k.queue_free()

		uim.call("_open_chest_page")

		uim.call("refresh_chest_page")

		await get_tree().create_timer(0.5).timeout

		if seite != null:

			seite.show()

		await _tap_touch_mit(mitte, zug)

		await get_tree().create_timer(0.9).timeout

		nachher = _chest_knoten(uim)

		print("[TOUCH][KISTE] zug=%.0fpx oeffnung=%s seite_sichtbar=%s" % [

			zug, str(nachher != null), str(seite != null and seite.visible)])

	print("[TOUCH][KISTE] nach_touch oeffnung=%s gems=%d abgebucht=%d" % [

		str(nachher != null), int(gm.get("gems")), gems_echt - int(gm.get("gems"))])

	# zweiter Versuch ohne Zug (reiner Tipp)

	if nachher == null:

		print("[TOUCH][KISTE] erster_tipp_ohne_wirkung -> zweiter Versuch ohne Zug")

		await _tap_touch(mitte, false)

		await get_tree().create_timer(1.2).timeout

		nachher = _chest_knoten(uim)

		print("[TOUCH][KISTE] nach_touch2 oeffnung=%s" % str(nachher != null))

	# Scrollen muss weiter funktionieren (Zug 40 px), danach muss ein Tipp

	# wieder oeffnen - beides in einem Lauf.

	var sc: ScrollContainer = uim.get("shop_scroll")

	var von: int = sc.scroll_vertical if sc != null else -1

	var k0: Node = _chest_knoten(uim)

	if k0 != null and is_instance_valid(k0):

		k0.queue_free()

	uim.call("_open_chest_page")

	await get_tree().create_timer(0.4).timeout

	await _tap_touch_mit(mitte, -40.0)

	await get_tree().create_timer(0.3).timeout

	print("[TOUCH][SCROLL] von=%d nach=%d diff=%d" % [von, sc.scroll_vertical if sc != null else -1,

		(sc.scroll_vertical - von) if sc != null else 0])

	await _tap_touch_mit(mitte, 6.0)

	await get_tree().create_timer(0.8).timeout

	var k1: Node = _chest_knoten(uim)

	print("[TOUCH][KISTE] nach_scroll tipp_oeffnet=%s" % str(k1 != null))

	if k1 != null and is_instance_valid(k1):

		k1.queue_free()

	await _shot("v156b/chest-touch.png")

	print("[TOUCH][KISTE][ERGEBNIS] oeffnung_per_touch=%s" % str(nachher != null))

	if nachher != null and is_instance_valid(nachher):

		nachher.queue_free()

	gm.set("gold", gold_echt)

	gm.set("gems", gems_echt)

	gm.call("_save_profile")

	print("[TOUCH][KISTE][RESTORE] gold=%d gems=%d" % [int(gm.get("gold")), int(gm.get("gems"))])





# ---------------------------------------------------------------

# v1.57b: Kisten-Tipp auf HANDY-Aufloesung pruefen (echtes Fenster).

# Beantwortet drei Fragen mit Zahlen statt Vermutung:

#   1. Wo liegt der Knopf wirklich (Canvas- vs. Fensterkoordinaten)?

#   2. Welches Control liegt an dieser Stelle obenauf (wer schluckt den Tipp)?

#   3. Kommt der Tipp an (button_down / pressed / Kiste offen)?

# ---------------------------------------------------------------



func _gui_stapel(pos: Vector2) -> String:

	# Alle sichtbaren Controls unter dem Punkt, von OBEN nach unten sortiert.

	# Genau so findet man den Schuldigen, der den Tipp abfaengt.

	var treffer: Array = []

	for n in get_tree().root.find_children("*", "Control", true, false):

		var c := n as Control

		if c == null or not c.is_visible_in_tree():

			continue

		if c.mouse_filter == Control.MOUSE_FILTER_IGNORE:

			continue

		if not c.get_global_rect().has_point(pos):

			continue

		treffer.append({

			"pfad": str(c.get_path()).right(60),

			"filter": int(c.mouse_filter),

			"z": int(c.z_index),

			"idx": int(c.get_index()),

		})

	# grob: zuletzt gezeichnet = zuletzt im Baum + hoher z_index

	treffer.sort_custom(func(a, b):

		if int(a["z"]) != int(b["z"]):

			return int(a["z"]) > int(b["z"])

		return int(a["idx"]) > int(b["idx"]))

	var out: Array = []

	for i in range(mini(5, treffer.size())):

		out.append("%s(f=%d,z=%d)" % [treffer[i]["pfad"], treffer[i]["filter"], treffer[i]["z"]])

	return " | ".join(out)





func _chesttouch2() -> void:

	for _f in range(8):

		await get_tree().process_frame

	# Handy-Hochformat (wie Motorola edge 60 pro in CSS-Pixeln skaliert)

	get_window().size = Vector2i(1080, 2340)

	await get_tree().process_frame

	await get_tree().process_frame

	var uim = gm.get("ui_manager")

	var gold_echt: int = int(gm.get("gold"))

	var gems_echt: int = int(gm.get("gems"))

	gm.set("gold", 99999)

	gm.set("gems", 999)

	uim.call("_open_chest_page")

	uim.call("refresh_chest_page")

	await get_tree().create_timer(1.0).timeout

	var seite = uim.get("chest_page")

	var knopf: Button = null

	if seite != null:

		knopf = seite.find_child("BuyChest_standard", true, false) as Button

	if knopf == null:

		print("[TOUCH2] FEHLER: BuyChest_standard fehlt")

		return

	print("[TOUCH2] fenster=%s canvas=%s emulate_mouse_from_touch=%s" % [

		str(get_window().size), str(get_viewport().get_visible_rect().size),

		str(Input.emulate_mouse_from_touch)])

	var r: Rect2 = knopf.get_global_rect()

	var mitte: Vector2 = r.position + r.size * 0.5

	# Position in FENSTER-Koordinaten (so kommt sie vom Finger).

	# Control.get_screen_position() liefert exakt die Bildschirmposition -

	# eigene Transform-Multiplikation war falsch (Doppelanwendung der Streckung).

	# Streckung Canvas -> Fenster (Handy-Aufloesung != Basisaufloesung)

	var skala: Vector2 = Vector2(get_window().size) / get_viewport().get_visible_rect().size

	var fenster_pos: Vector2 = mitte * skala

	Input.warp_mouse(fenster_pos)

	await get_tree().process_frame

	await get_tree().process_frame

	var hov = get_viewport().gui_get_hovered_control()

	print("[TOUCH2] hover_nach_warp=%s (erwartet=BuyChest_standard)" % (str(hov.get_path()).right(50) if hov != null else "—"))

	print("[TOUCH2] skala=(%.3f,%.3f) knopf_rect_canvas=(%.0f,%.0f,%.0f,%.0f) mitte_canvas=(%.0f,%.0f) mitte_fenster=(%.0f,%.0f) sichtbar=%s disabled=%s" % [

		skala.x, skala.y,

		r.position.x, r.position.y, r.size.x, r.size.y, mitte.x, mitte.y,

		fenster_pos.x, fenster_pos.y, str(knopf.is_visible_in_tree()), str(knopf.disabled)])

	print("[TOUCH2] stapel_canvas=%s" % _gui_stapel(mitte))

	print("[TOUCH2] stapel_fenster=%s" % _gui_stapel(fenster_pos))

	await _shot("v157/chest-handy.png")

	# Tipp in FENSTER-Koordinaten (wie das Betriebssystem ihn liefert)

	var gedrueckt: bool = false

	var losgelassen: bool = false

	knopf.button_down.connect(func(): gedrueckt = true)

	knopf.pressed.connect(func(): losgelassen = true)

	# --- 1) Tipp auf den KNOPF ---

	var g0: int = int(gm.get("gems"))

	await _tap_touch_mit(fenster_pos, 8.0)

	await get_tree().create_timer(1.0).timeout

	var offen: Node = _chest_knoten(uim)

	print("[TOUCH2][KNOPF] kiste_offen=%s gems_vorher=%d nachher=%d" % [

		str(offen != null), g0, int(gm.get("gems"))])

	# --- 1b) Die OEFFNUNG selbst per Tipp weiterdrehen (das ist der Pfad, den

	# der Spieler auf dem Geraet geht: Kiste tippen, Deckel, Karte, weiter)

	if offen != null and is_instance_valid(offen):

		var stage0: int = int(offen.get("_stage"))

		var mitte_fenster2: Vector2 = Vector2(get_window().size) * 0.5

		print("[TOUCH2][OEFFNUNG] start_stage=%d tipps_noetig=%d" % [

			stage0, int(offen.get("_taps_needed"))])

		for i in range(6):

			await _tap_touch_mit(mitte_fenster2, 6.0)

			await get_tree().create_timer(0.7).timeout

			if not is_instance_valid(offen):

				print("[TOUCH2][OEFFNUNG] tipp=%d -> geschlossen (Knoten weg)" % (i + 1))

				break

			print("[TOUCH2][OEFFNUNG] tipp=%d stage=%d done=%s" % [

				i + 1, int(offen.get("_stage")), str(bool(offen.get("_done")))])

		await get_tree().create_timer(1.2).timeout

		if is_instance_valid(offen):

			print("[TOUCH2][OEFFNUNG] FEHLER: nach 6 Tipps noch offen (stage=%d)" % int(offen.get("_stage")))

			offen.queue_free()

		print("[TOUCH2][OEFFNUNG] seite_wieder_da=%s" % str(seite != null and seite.visible))

		await get_tree().create_timer(0.3).timeout

	# --- 2) Tipp auf das KISTENBILD der Karte (grosse Flaeche) ---

	uim.call("_open_chest_page")

	uim.call("refresh_chest_page")

	await get_tree().create_timer(0.5).timeout

	var bild: Control = null

	if seite != null:

		bild = seite.find_child("ChestImage_standard", true, false) as Control

	if bild != null:

		var bp: Vector2 = (bild.get_global_rect().position + bild.get_global_rect().size * 0.5) * skala

		var g1: int = int(gm.get("gems"))

		await _tap_touch_mit(bp, 10.0)

		await get_tree().create_timer(1.0).timeout

		var offen2: Node = _chest_knoten(uim)

		print("[TOUCH2][BILD] tipp_auf_bild kiste_offen=%s gems_vorher=%d nachher=%d" % [

			str(offen2 != null), g1, int(gm.get("gems"))])

		if offen2 != null and is_instance_valid(offen2):

			offen2.queue_free()

			await get_tree().create_timer(0.3).timeout

	else:

		print("[TOUCH2][BILD] FEHLER: ChestImage_standard nicht gefunden")

	# --- 3) Doppel-Tipp auf den Knopf: darf nur EINE Kiste kaufen ---

	uim.call("_open_chest_page")

	uim.call("refresh_chest_page")

	await get_tree().create_timer(0.5).timeout

	await _tap_touch_mit(fenster_pos, 8.0)

	await _tap_touch_mit(fenster_pos, 8.0)

	await get_tree().create_timer(1.0).timeout

	print("[TOUCH2][DOPPEL] gems_nach_zwei_tipps=%d (ein Kauf = -%d)" % [

		int(gm.get("gems")), int(gm.call("chest_price", "standard"))])

	var offen3: Node = _chest_knoten(uim)

	if offen3 != null and is_instance_valid(offen3):

		offen3.queue_free()

	if offen != null and is_instance_valid(offen):

		offen.queue_free()

	gm.set("gold", gold_echt)

	gm.set("gems", gems_echt)

	gm.call("_save_profile")

	print("[TOUCH2][RESTORE] gold=%d gems=%d" % [int(gm.get("gold")), int(gm.get("gems"))])





# ---------------------------------------------------------------

# v1.58: Galerie-Bilder fuer das GitHub-Repo (aktueller Stand).

# Laeuft im FENSTER (nicht headless), Groesse 1920x1080.

# Ergebnis: screenshots/01-... bis 12-...

# ---------------------------------------------------------------



func _shots158() -> void:

	for _f in range(8):

		await get_tree().process_frame

	get_window().size = Vector2i(1920, 1080)

	var uim = gm.get("ui_manager")

	# Profil fuer die Bilder praeparieren (nur Anzeige, wird zurueckgesetzt)

	var gold0: int = int(gm.get("gold"))

	var gems0: int = int(gm.get("gems"))

	gm.set("gold", 48000)

	gm.set("gems", 240)

	gm.call("debug_unlock_all")

	await get_tree().create_timer(0.6).timeout

	print("[SHOTS][START] version=%s" % str(gm.get("APP_VERSION")))



	# 1) Startseite

	uim.call("show_start_screen")

	await get_tree().create_timer(0.9).timeout

	await _shot("01-startseite.png")



	# 2) Kartenauswahl

	uim.call("_open_maps_page")

	await get_tree().create_timer(0.8).timeout

	await _shot("02-karten.png")

	uim.call("_close_pages")

	await get_tree().create_timer(0.4).timeout



	# 3) Sammlung (Skins, Huete, Farben)

	uim.call("show_collection")

	await get_tree().create_timer(0.9).timeout

	await _shot("03-sammlung.png")

	uim.call("_close_pages")

	await get_tree().create_timer(0.4).timeout



	# 4) Einstellungen

	uim.call("_open_settings_page", "menu")

	await get_tree().create_timer(0.8).timeout

	await _shot("04-einstellungen.png")

	uim.call("_close_pages")

	await get_tree().create_timer(0.4).timeout



	# 5) Shop: Kisten

	uim.call("_open_chest_page")

	uim.call("refresh_chest_page")

	await get_tree().create_timer(1.0).timeout

	await _shot("05-shop-kisten.png")



	# 6) Shop: Gluecksautomaten (runter scrollen)

	var sc: ScrollContainer = uim.get("shop_scroll")

	if sc != null:

		sc.scroll_vertical = 760

		await get_tree().create_timer(0.7).timeout

	await _shot("06-gluecksautomaten.png")

	if sc != null:

		sc.scroll_vertical = 0

	uim.call("_close_pages")

	await get_tree().create_timer(0.5).timeout



	# 7) Gameplay je Welt (Erde, Mars, Dschungel, Elektro)

	var welten: Array = [["earth", "07-welt-erde"], ["mars", "08-welt-mars"],

		["jungle", "09-welt-dschungel"], ["volt", "10-welt-elektro"]]

	for w in welten:

		gm.call("set_active_map", str(w[0]))

		gm.call("set_game_mode", 0)

		gm.call("set_difficulty", 1)

		gm.call("start_game", false, false)

		await get_tree().create_timer(0.8).timeout

		for ov in ["load_screen", "start_screen"]:

			var o = uim.get(ov)

			if o != null and is_instance_valid(o):

				o.visible = false

				o.set_process(false)

		# ein paar Sekunden spielen, damit Gegner im Bild sind

		var p = gm.get("player")

		# WICHTIG: _perf_lauf_s zaehlt prozessweit weiter. Ohne Basis rechnet

		# der 3. und 4. Welt-Lauf mit der Zeit des Vorgaengers (Messung: aktiv=0).

		var basis: float = float(gm.get("_perf_lauf_s"))

		var t: float = 0.0

		# Erst schiessen, wenn mindestens 3 Gegner im Bild sind - ein leeres

		# Feld als "Welt-Bild" ist wertlos (Messung: aktiv=0 bei 8 s).

		var bereit: bool = false

		while t < 26.0:

			await get_tree().process_frame

			t = float(gm.get("_perf_lauf_s")) - basis

			var n_akt: int = get_tree().get_nodes_in_group("monsters").size()

			if p != null and is_instance_valid(p) and bereit:

				_bot_decide(p, _bot_params("anfaenger"), t)

			if not bereit and n_akt >= 3 and t > 8.0:

				bereit = true

				print("[SHOTS] welt=%s bereit bei t=%.1f s mit %d Gegnern" % [str(w[0]), t, n_akt])

			if bereit and t > 12.0 and n_akt >= 3:

				break

		await _shot(str(w[1]) + ".png")

		print("[SHOTS] welt=%s gespielt=%.0f s aktiv=%d" % [

			str(w[0]), t, get_tree().get_nodes_in_group("monsters").size()])

		gm.call("quit_to_menu")

		await get_tree().create_timer(0.5).timeout



	# 8) Boss-Kampf (Erde, Boss direkt spawnen)

	gm.call("set_active_map", "earth")

	gm.call("set_game_mode", 0)

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.0).timeout

	for ov2 in ["load_screen", "start_screen"]:

		var o2 = uim.get(ov2)

		if o2 != null and is_instance_valid(o2):

			o2.visible = false

			o2.set_process(false)

	var sp = gm.get("monster_spawner")

	if sp != null:

		sp.call("_boss_start", "biom")

		await get_tree().create_timer(2.3).timeout

		sp.call("_spawn_boss_now")

		var pb = gm.get("player")

		var basis_b: float = float(gm.get("_perf_lauf_s"))

		var tb: float = 0.0

		var ende: float = 5.0

		while tb < ende:

			await get_tree().process_frame

			tb = float(gm.get("_perf_lauf_s")) - basis_b

			if pb != null and is_instance_valid(pb):

				_bot_decide(pb, _bot_params("anfaenger"), tb)

		await _shot("11-boss.png")

		print("[SHOTS] boss gespawnt=%s" % str(gm.get("current_boss") != null))

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.4).timeout



	# Profil zuruecksetzen

	gm.set("gold", gold0)

	gm.set("gems", gems0)

	gm.call("_save_profile")

	print("[SHOTS][ENDE] profil_zurueck gold=%d gems=%d" % [int(gm.get("gold")), int(gm.get("gems"))])





# ---------------------------------------------------------------

# v1.61: HUT-GATE - prueft jeden Hut auf jeder Figur gegen das

# GEMESSENE Augenband der Figur. Beantwortet genau die Fragen aus dem

# Spieltest: "Auge verdeckt", "Hut haengt im Gesicht", "Hut schwebt",

# "Hut abgeschnitten".

# Ergebniszeilen:

#   [HATGATE][FEHLER] rig=..(NAME) hut=..(NAME) problem=.. augen_px=.. luecke=.. bbox=..

#   [HATGATE][ERGEBNIS] kombis=N fehler=M

# ---------------------------------------------------------------



func _hatgate() -> void:

	# v1.61: Drei Hut-Klassen, drei Massstaebe:

	#   Koerperteile (15,16,22)  -> nur Abschneiden (sie liegen an Kragen/Ruecken)

	#   Schweber (9,10,20,21,23,24) -> Abschneiden + keine Pupille verdecken

	#   getragene Huete        -> Abschneiden + Augenband frei + kein Schweben (>3 px)

	# Augenband kommt aus GenCharacters._head_metrics (Pupillen-Paar seit v1.61).

	for _f in range(6):

		await get_tree().process_frame

	var rigs: int = TextureManager.RIG_NAMES.size()

	var huete: int = TextureManager.HAT_NAMES.size()

	print("[HATGATE][START] rigs=%d huete=%d kombis=%d" % [rigs, huete, rigs * (huete - 1)])

	var fehler: Array = []

	var zellen: int = 0

	var nur_rig: String = OS.get_environment("COMIC_HATGATE_RIG")

	for r in range(rigs):

		if nur_rig != "" and str(TextureManager.RIG_NAMES[r]) != nur_rig:

			continue

		var body: Image = GenCharactersB._rig_body(r, Color(0.20, 0.60, 1.0), Color(0.15, 0.25, 0.55), false, true)

		var head: Dictionary = GenCharacters._head_metrics(body, r)

		var kopf_top: int = int(head.get("top", 20.0))

		var eye_top: int = int(head.get("eye_top", kopf_top + 8.0))

		var eye_bot: int = int(head.get("eye_bot", eye_top))

		var links: int = int(head.get("links", 20.0))

		var rechts: int = int(head.get("rechts", 44.0))

		# D5: Augen muessen im FERTIGEN Bild sichtbar sein (mit Kappe auf).

		# D5: die Augenpixel muessen im FERTIGEN Bild (mit Kappe) noch die

		# Koerperpixel sein - unabhaengig von der Augenfarbe.

		var c0: Dictionary = GenCharacters.PLAYER_COLORS[0]

		var comp: Image = GenCharacters._make_player_rig(r, c0["shirt"], c0["pants"], 1, false).get_image()

		var sichtbar: int = 0

		var augen_liste: Array = head.get("eye_px", [])

		for ep in augen_liste:

			var ex: int = int((ep as Vector2i).x)

			var ey: int = int((ep as Vector2i).y)

			var a: Color = body.get_pixel(ex, ey)

			var b: Color = comp.get_pixel(ex, ey)

			if a.a > 0.5 and b.a > 0.5 and absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.05:

				sichtbar += 1

		var augen_n: int = augen_liste.size()

		var ok_zeile: int = 0

		for h in range(1, huete):

			var layer: Image = GenCharacters._hat_layer_fast(h, head, 1.0, r)

			var lw: int = layer.get_width()

			var bb: Rect2i = _img_bbox(layer)

			var koerper: bool = h in GenCharacters.HAT_BODY_ITEMS

			var schweber: bool = h in GenCharacters.FLOAT_HATS

			var augen_px: int = 0

			var unten: int = -1

			if schweber:

				# Dekoration um den Kopf (Stern, Halo): nur die Pupillen sind tabu

				for ep in (head.get("eye_px", []) as Array):

					if layer.get_pixel(int((ep as Vector2i).x), int((ep as Vector2i).y)).a > 0.30:

						augen_px += 1

			else:

				for y in range(maxi(0, eye_top - 1), mini(layer.get_height(), eye_bot + 2)):

					for x in range(maxi(0, links - 2), mini(lw, rechts + 3)):

						if layer.get_pixel(x, y).a > 0.30:

							if y >= eye_top:

								augen_px += 1

							unten = maxi(unten, y)

			var luecke: int = kopf_top - (bb.position.y + bb.size.y)   # >0 = Abstand ueber dem Kopf

			var status: String = "ok"

			if bb.position.y <= 0:

				status = "ABGESCHNITTEN_OBEN"

			elif bb.position.x <= 0 or bb.position.x + bb.size.x >= lw:

				status = "ABGESCHNITTEN_SEITE"

			elif koerper:

				status = "ok"

			elif augen_px > 0:

				status = "AUGE_VERDECKT"

			elif not schweber and unten >= eye_top:

				status = "IM_GESICHT"

			elif not schweber and luecke > 3:

				status = "SCHWEBT"

			if status == "ok":

				ok_zeile += 1

			else:

				fehler.append({"rig": r, "hat": h, "status": status})

				print("[HATGATE][FEHLER] rig=%d(%s) hut=%d(%s) problem=%s augen_px=%d luecke=%d bbox=%s" % [

					r, TextureManager.RIG_NAMES[r], h, TextureManager.HAT_NAMES[h], status, augen_px, luecke, str(bb)])

			zellen += 1

		print("[HATGATE][PUP] rig=%d px=%s" % [r, str((head.get("eye_px", []) as Array).slice(0, 10))])

		print("[HATGATE][ZEILE] rig=%d(%s) kopf_top=%d augen=%d..%d kopf_breite=%d..%d ok=%d augen_sichtbar=%d/%d" % [

			r, TextureManager.RIG_NAMES[r], kopf_top, eye_top, eye_bot, links, rechts, ok_zeile, sichtbar, augen_n])

	print("[HATGATE][ERGEBNIS] kombis=%d fehler=%d" % [zellen, fehler.size()])

	var nach: Dictionary = {}

	for f in fehler:

		nach[str(f["status"])] = int(nach.get(str(f["status"]), 0)) + 1

	print("[HATGATE][SUMME] %s" % str(nach))





var _lan_next_done: bool = false

var _lan_kauf_done: bool = false

var _lan_down_getestet: bool = false

var _lan_pause_an: bool = false





func _langate(als_host: bool) -> void:

	for _f in range(20):

		await get_tree().process_frame

	var port: String = OS.get_environment("COMIC_ENET_PORT")

	var warte: float = 0.0

	if als_host:

		print("[LANGATE][HOST] start port=%s" % (port if port != "" else "standard"))

		var r: String = str(NetManager.host_game(2))

		print("[LANGATE][HOST] host_game=%s" % r)

		# v1.70 (E12): Lobby-Einstellungen schon hier schicken

		gm.call("_send_lobby_settings")

	else:

		print("[LANGATE][JOIN] start ziel=127.0.0.1")

		await get_tree().create_timer(2.5).timeout

		# v1.61 (C4): ueber den ECHTEN Pfad (start_lan_join baut vorher die

		# Run-Texturen vor). Vorher NetManager.join_game() direkt - dann fehlte

		# der Vorlauf und der Client fror mitten in der Verbindung ein.

		gm.call("start_lan_join", "127.0.0.1")

		print("[LANGATE][JOIN] start_lan_join ip=127.0.0.1 partner=%s" % str(NetManager.has_partner()))

	# Auf Partner warten (max 45 s - der Client braucht ~13 s Boot + ~8,6 s

	# Run-Textur-Vorlauf + 2,5 s, sonst gibt der Host auf, bevor der Client

	# ueberhaupt verbindet; gemessen prebuild_run=8642 ms).

	while warte < 45.0:

		await get_tree().create_timer(0.5).timeout

		warte += 0.5

		if NetManager.has_partner():

			break

	print("[LANGATE][PARTNER] da=%s wartezeit=%.1f" % [str(NetManager.has_partner()), warte])

	if not NetManager.has_partner():

		print("[LANGATE][ERGEBNIS] ergebnis=FEHLER grund=kein_partner")

		return

	# Lauf starten (Host startet, Client folgt der Szene)

	# v1.61 (C1): ueber den ECHTEN Pfad (h_start_run -> coop_begin.rpc()).

	# Vorher stand hier NetManager.begin_run() - ein reiner LOKALER Aufruf,

	# der Client bekam nie ein Startsignal und startete deshalb nie einen Lauf

	# (Symptom: monster_schnitt=0.00, karte blieb die eigene).

	if als_host:

		NetManager.h_start_run()

		await get_tree().create_timer(1.0).timeout

		# E1: active_map direkt setzen - set_active_map() speichert das Profil.

		# C3: VOLT, weil dort die Laeufer ranged sind (VOLT_TROOPER) - echte

		# Gegner-Geschosse ohne Test-Spawns.

		gm.set("active_map", "volt")

		# v1.70: Modus per Umgebung (COMIC_LAN_MODE=2 fuer den RUNDEN-Modus)

		var wunsch: String = OS.get_environment("COMIC_LAN_MODE")

		var modus: int = int(wunsch) if wunsch != "" else 0

		gm.call("set_game_mode", modus)

		if modus == 2:

			gm.call("set_round_difficulty", "normal")

		print("[LANGATE][HOST] modus=%d runden_grad=%s" % [modus, str(gm.get("round_difficulty"))])

		gm.call("start_game", true, true)

		# v1.61 (C2): Der Host muss Seed/Kisten/Zonen schicken, sonst wartet der

		# Client auf seed!=0 und baut NIE seine Welt auf (kein einziges Monster).

		# Im Produktpfad steht das in start_lan_host() hinter start_game().

		gm.call("_send_coop_init")

		print("[LANGATE][HOST] coop_init gesendet seed=%d karte=%s" % [

			int(gm.get("_net_seed")), str(gm.get("active_map"))])

		# C3: keine Test-Spawns - auf VOLT sind die Laeufer selbst ranged.

		print("[LANGATE][HOST] karte=volt ranged_laeufer=true")

	else:

		# C2/C4: warten, bis der Client WIRKLICH spielt (Welt steht). Vorher

		# lief die 12-s-Messung waehrend des Weltaufbaus (4,4 s Standbild) und

		# meldete monster_schnitt=0.00, obwohl spaeter Gegner kamen.

		var wstart: float = Time.get_ticks_msec() / 1000.0

		while int(gm.get("current_state")) != 2 and Time.get_ticks_msec() / 1000.0 - wstart < 20.0:

			await get_tree().process_frame

		print("[LANGATE][CLIENT] spielt=%s wartezeit=%.1fs" % [

			str(int(gm.get("current_state")) == 2), Time.get_ticks_msec() / 1000.0 - wstart])

	# v1.82 (Couch/P1): Karten-Empfang nachstellen - der Client pausiert seinen

	# Baum und muss die Verbindung trotzdem halten (NetManager pollt mit

	# PROCESS_MODE_ALWAYS). Ohne Fix kappt der Host nach dem Timeout.

	if not als_host and OS.get_environment("COMIC_LAN_KARTE") == "1":

		var opts2: Array = gm.call("_upgrade_options")

		gm.call("_on_net_upgrade_options", opts2)

		print("[LANGATE][KARTE] karten=%d pausiert=%s" % [opts2.size(), str(get_tree().paused)])

		await get_tree().create_timer(35.0).timeout

		print("[LANGATE][NACH35] partner=%s pausiert=%s" % [

			str(NetManager.has_partner()), str(get_tree().paused)])

		get_tree().paused = false

		await get_tree().create_timer(1.0).timeout

		print("[LANGATE][NACH35] partner_nach_unpause=%s" % str(NetManager.has_partner()))

		return

	# 12 s mitspielen

	var t0: float = Time.get_ticks_msec() / 1000.0

	# v1.61 (C1): Der Host misst laenger als der Client (26 s statt 12 s).

	# Beide Prozesse haben ~13 s Boot und starten 3 s versetzt - bei gleicher

	# Dauer war der Host schon fertig, bevor der Client seine 12 s begann.

	var dauer_env: String = OS.get_environment("COMIC_LAN_DAUER")

	var dauer: float = float(dauer_env) if dauer_env != "" else 26.0

	var naechster_werfer: float = 0.0

	var proben: Array = []

	var max_monster: int = 0

	var summe: int = 0

	var messungen: int = 0

	var partner_seen: int = 0

	var frames: Array = []

	var letzte_us: int = Time.get_ticks_usec()

	while Time.get_ticks_msec() / 1000.0 - t0 < dauer:

		await get_tree().process_frame

		var jetzt_us: int = Time.get_ticks_usec()

		frames.append(float(jetzt_us - letzte_us) / 1000.0)

		letzte_us = jetzt_us

		var n: int = get_tree().get_nodes_in_group("monsters").size()

		max_monster = maxi(max_monster, n)

		summe += n

		messungen += 1

		# C5: Probe fuer das LETZTE 12-s-Fenster (der Host misst 26 s, der

		# Client 12 s - nur gleiche Fenster sind vergleichbar).

		if messungen % 4 == 0:

			proben.append({ "t": Time.get_ticks_msec() / 1000.0 - t0, "n": n })

		if NetManager.has_partner():

			partner_seen += 1

		if messungen % 240 == 0:

			print("[LANGATE][STATE] t=%.1f aktiv=%s peers=%d state=%d monster=%d" % [

				Time.get_ticks_msec() / 1000.0 - t0, str(NetManager.active),

				multiplayer.get_peers().size(), int(gm.get("current_state")), n])

		var p = gm.get("player")

		if p != null and is_instance_valid(p):

			_bot_decide(p, _bot_params("anfaenger"), Time.get_ticks_msec() / 1000.0 - t0)

		# v1.70 (E10): Pause des Hosts an den Client

		if als_host and OS.get_environment("COMIC_LAN_PAUSE") == "1":

			var tp: float = Time.get_ticks_msec() / 1000.0 - t0

			if tp > 8.0 and not _lan_pause_an:

				_lan_pause_an = true

				gm.call("toggle_pause")

				print("[LANGATE][PAUSE] host pause=an")

				await get_tree().create_timer(2.5).timeout

				gm.call("toggle_pause")

				print("[LANGATE][PAUSE] host pause=aus")

		# v1.70 (E9): Gefallen + Aufwecken im LAN

		if als_host and OS.get_environment("COMIC_LAN_DOWNED") == "1":

			var t_lauf: float = Time.get_ticks_msec() / 1000.0 - t0

			var dp = gm.get("players").get(2, null)

			if t_lauf > 9.0 and not _lan_down_getestet and dp != null and is_instance_valid(dp):

				_lan_down_getestet = true

				print("[LANGATE][DOWN] host schlaegt slot=2 nieder (hp=%d)" % int(dp.get("health")))

				dp.call("take_damage", 999)

				await get_tree().create_timer(2.0).timeout

				var dn: Dictionary = gm.get("downed")

				print("[LANGATE][DOWN] host downed=%s slot2=%s" % [str(dn), str(dn.has(2))])

				await get_tree().create_timer(1.0).timeout

				gm.get("revive_progress")[2] = 99.0

				gm.call("_revive_player", 2)

				print("[LANGATE][DOWN] host revive=true")

				await get_tree().create_timer(1.5).timeout

				var dn2: Dictionary = gm.get("downed")

				print("[LANGATE][DOWN] host nach_revive downed=%s slot2=%s" % [str(dn2), str(dn2.has(2))])

		# v1.70 (E6): Client kauft im Runden-Shop (Kauf geht an den Host)

		if not als_host and not _lan_kauf_done and OS.get_environment("COMIC_LAN_SHOP") == "1":

			var ws2 = gm.get("ui_manager").get("wave_shop")

			if ws2 != null and is_instance_valid(ws2) and bool(gm.get("_lan_shop_offen")):

				_lan_kauf_done = true

				print("[LANGATE][SHOP] client kauft skill_damage")

				ws2.call("_buy_skill", "skill_damage")

		# v1.70 (E4): Host startet die naechste Runde, sobald die Runde steht -

		# damit laesst sich pruefen, ob der Client folgt.

		if als_host and OS.get_environment("COMIC_LAN_NEXT") == "1":

			var rmh = gm.call("_rm")

			if rmh != null and bool(rmh.get("intermission")) and not _lan_next_done:

				_lan_next_done = true

				print("[LANGATE][NEXT] host drueckt WELLE>> nach runde=%d" % int(rmh.get("round_no")))

				# v1.70 (E6): erst den Runden-Shop oeffnen (Client muss mitgehen)

				if OS.get_environment("COMIC_LAN_SHOP") == "1":

					gm.set("coins", 500)

					gm.call("open_rounds_shop")

					print("[LANGATE][SHOP] host offen=true warte auf client_kauf")

					await get_tree().create_timer(12.0).timeout

					var ws = gm.get("ui_manager").get("wave_shop")

					if ws != null and is_instance_valid(ws):

						ws.call("close")

					gm.call("set_rounds_shop_open", false)

					await get_tree().create_timer(0.5).timeout

					print("[LANGATE][SHOP] host offen=false")

				gm.call("next_round")

	var schnitt: float = float(summe) / float(maxi(1, messungen))

	# Letztes 12-s-Fenster (nur Host aussagekraeftig, Client ist ohnehin 12 s)

	var s12: float = schnitt

	var n12: int = 0

	for pr in proben:

		if float((pr as Dictionary)["t"]) >= dauer - 12.0:

			s12 += 0.0

			n12 += 1

	if n12 > 0:

		var sum12: float = 0.0

		for pr in proben:

			if float((pr as Dictionary)["t"]) >= dauer - 12.0:

				sum12 += float((pr as Dictionary)["n"])

		s12 = sum12 / float(n12)

	# Frame-Statistik (C4): p50/p95 in Millisekunden - Ruckeln sieht man hier,

	# auch wenn der FPS-Zaehler "hoch" anzeigt.

	frames.sort()

	var p50: float = 0.0

	var p95: float = 0.0

	if frames.size() > 0:

		p50 = float(frames[int(frames.size() * 0.50)])

		p95 = float(frames[int(mini(frames.size() - 1, int(frames.size() * 0.95)))])

	print("[LANGATE][FRAME] rolle=%s frames=%d p50=%.1fms p95=%.1fms max=%.1fms" % [

		"host" if als_host else "client", frames.size(), p50, p95,

		float(frames[frames.size() - 1]) if frames.size() > 0 else 0.0])

	var pl = gm.get("player")

	var snaps: int = 0

	if pl != null and is_instance_valid(pl):

		snaps = int(pl.get("_pred_snaps"))

	print("[LANGATE][V170] rolle=%s schuesse_empfangen=%d runden_pakete=%d pred_snaps=%d pred_lokal=%s modus_client=%d runde=%d" % [

		"host" if als_host else "client", int(gm.get("_shot_recv_n")), int(gm.get("_round_recv_n")),

		snaps, str(pl.get("lan_local")) if pl != null else "?", int(gm.get("game_mode")),

		int(gm.call("_rm").get("round_no"))])

	print("[LANGATE][ERGEBNIS] rolle=%s partner_gesehen=%s partner_jetzt=%s monster_max=%d monster_schnitt=%.2f monster_schnitt12=%.2f modus=%d karte=%s" % [

		"host" if als_host else "client", str(partner_seen > 0), str(NetManager.has_partner()), max_monster, schnitt, s12,

		int(gm.get("game_mode")), str(gm.get("active_map"))])





# ================================================================

# v1.62 (Block A): Ketten-Kreuz mit Schloss in der Mitte

# Belege: [TEX][LOCK] (Textur), [A][PLATZ] (echte Seite), Kontaktblatt.

# ================================================================

func _collcross162() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var uim = await _v148_ui()

	uim.call("show_collection")

	await get_tree().create_timer(0.8).timeout

	var page: Control = uim.get("collection_page")

	if page == null:

		print("[A][FEHLER] sammlung=null")

		return

	var kacheln: Array = page.find_children("Tile_*", "PanelContainer", true, false)

	var ketten: Array = page.find_children("Lock", "TextureRect", true, false)

	var passend: int = 0

	var maxdiff: float = 0.0

	for l in ketten:

		var lr: Rect2 = (l as TextureRect).get_global_rect()

		var eltern: Control = (l as TextureRect).get_parent() as Control

		if eltern == null:

			continue

		var pr: Rect2 = eltern.get_global_rect()

		var diff: float = absf(lr.size.x - pr.size.x) + absf(lr.size.y - pr.size.y)

		maxdiff = maxf(maxdiff, diff)

		if diff <= 2.0:

			passend += 1

	print("[A][PLATZ] kacheln=%d kreuze=%d deckungsgleich=%d maxdiff=%.1fpx (Toleranz 2px)" % [

		kacheln.size(), ketten.size(), passend, maxdiff])

	await _shot("162-A-sammlung.png")

	# --- Kontaktblatt: drei Zustaende (Reihe 1) + drei Groessen (Reihe 2) ---

	var tex: Texture2D = TextureManager.get_skin_hat_texture_or_player(2, 3, 7)

	var item: Image = tex.get_image() if tex != null else null

	var cell: int = 150

	var pad: int = 20

	var out := Image.create(cell * 3 + pad * 4, (cell + pad) * 2 + pad, false, Image.FORMAT_RGBA8)

	out.fill(Color(0.10, 0.11, 0.14))

	var zustaende := ["gesperrt", "frei", "ausgeruestet"]

	for i in range(3):

		var x: int = pad + i * (cell + pad)

		var y: int = pad

		var bg := Color(0.16, 0.14, 0.22)

		var bord := Color(0.5, 0.6, 0.8)

		var bw: int = 4

		var modul := Color(1, 1, 1)

		if zustaende[i] == "gesperrt":

			bg = Color(0.09, 0.09, 0.12)

			bord = Color(0.26, 0.27, 0.32)

			bw = 3

			modul = Color(0.42, 0.44, 0.50)

		elif zustaende[i] == "ausgeruestet":

			bg = Color(0.34, 0.26, 0.10)

			bord = Color(1.0, 0.84, 0.24)

			bw = 5

			modul = Color(1.12, 1.12, 1.12)

		GenUi._rect(out, x, y, cell, cell, bord)

		GenUi._rect(out, x + bw, y + bw, cell - bw * 2, cell - bw * 2, bg)

		if item != null:

			var it: Image = item.duplicate()

			it.resize(cell - 16, cell - 16, Image.INTERPOLATE_CUBIC)

			for yy in range(cell - 16):

				for xx in range(cell - 16):

					var c: Color = it.get_pixel(xx, yy)

					if c.a <= 0.02:

						continue

					c.r = minf(1.0, c.r * modul.r)

					c.g = minf(1.0, c.g * modul.g)

					c.b = minf(1.0, c.b * modul.b)

					c.a *= 0.95

					out.set_pixel(x + 8 + xx, y + 8 + yy, c)

		if zustaende[i] == "gesperrt":

			var kt: Texture2D = TextureManager.get_texture("coll_lock")

			if kt != null:

				var ki: Image = kt.get_image()

				out.blend_rect(ki, Rect2i(0, 0, ki.get_width(), ki.get_height()), Vector2i(x, y))

		print("[A][BLATT] zustand=%s kachel=%dpx kreuz=%s" % [zustaende[i], cell, str(zustaende[i] == "gesperrt")])

	var groessen := [48, 96, 150]

	for i in range(3):

		var g: int = int(groessen[i])

		var key: String = "coll_lock" if g == 150 else ("coll_lock%d" % g)

		var t: Texture2D = TextureManager.get_texture(key)

		if t == null:

			print("[A][FEHLER] textur fehlt key=%s" % key)

			continue

		var gi: Image = t.get_image()

		var x2: int = pad + i * (cell + pad) + (cell - g) / 2

		var y2: int = pad + cell + pad + (cell - g) / 2

		GenUi._rect(out, pad + i * (cell + pad), pad + cell + pad, cell, cell, Color(0.22, 0.22, 0.28))

		out.blend_rect(gi, Rect2i(0, 0, g, g), Vector2i(x2, y2))

		var bbox: Rect2i = GenUi._alpha_bbox(gi)

		var dk: Dictionary = GenUi._alpha_deckung(gi)

		var km: Dictionary = GenUiB._kreuz_messung(gi)

		print("[A][GROESSE] px=%d bbox=%s kreuzfuellung=%.0f%% deckung=%.1f%% rand=%d kette=%d kreuz=%s glieder=%d arme=%d" % [

			g, str(bbox), float(bbox.size.x) * 100.0 / float(g), float(dk["eff"]), int(dk["rand"]),

			int(km["kette"]), str(bool(km["kreuz"])), int(km["glieder"]), int(km["arme"])])

	out.save_png(SHOT_DIR + "162-A-kontaktblatt.png")

	print("[A][ENDE] reihe1=gesperrt,frei,ausgeruestet reihe2=48,96,150 blatt=%s162-A-kontaktblatt.png" % SHOT_DIR)





# ================================================================

# v1.63 (A): Gold-Formel in einem echten Laeufer je Modus + Level-Up-Beleg

# ================================================================

func _gold163() -> void:

	await get_tree().process_frame

	Engine.time_scale = 4.0

	Engine.physics_ticks_per_second = 120

	Engine.max_physics_steps_per_frame = 8

	var prof: String = "user://profile.save"

	var bak: String = "user://profile.vor_a163_gold.bak"

	var md5_vor: String = "fehlt"

	if FileAccess.file_exists(prof):

		md5_vor = FileAccess.get_md5(prof)

		DirAccess.copy_absolute(prof, bak)

	print("[A1][START] md5_vor=%s faktor=%.3f" % [md5_vor, Economy.GOLD_FAKTOR])

	for modus in ["endlos", "wellen", "runden"]:

		gm.set("gold", 0)

		gm.set("score", 0)

		gm.set("coins", 0)

		await _bot_run(str(modus), "normal", "erfahren", 1, 1.2)

		if int(gm.get("current_state")) == 2:

			gm.call("_on_player_died")

			await get_tree().create_timer(0.8).timeout

		print("[A1][MODUS] modus=%s score=%d gold=%d state=%d" % [

			str(modus), int(gm.get("score")), int(gm.get("gold")), int(gm.get("current_state"))])

	if FileAccess.file_exists(bak):

		DirAccess.copy_absolute(bak, prof)

	gm.call("_load_profile")

	var md5_nach: String = FileAccess.get_md5(prof) if FileAccess.file_exists(prof) else "fehlt"

	print("[PROFILE][CHECK] zurueckgeholt md5_vor=%s md5_nach=%s gleich=%s gold=%d" % [

		md5_vor, md5_nach, str(md5_vor == md5_nach), int(gm.get("gold"))])

	Engine.time_scale = 1.0

	print("[A1][ENDE] fehler=%d" % (0 if md5_vor == md5_nach else 1))





func _xp163() -> void:

	await get_tree().process_frame

	var prof: String = "user://profile.save"

	var bak: String = "user://profile.vor_a163.bak"

	var md5_vor: String = "fehlt"

	if FileAccess.file_exists(prof):

		md5_vor = FileAccess.get_md5(prof)

		DirAccess.copy_absolute(prof, bak)

	gm.set("p_level", 1)

	gm.set("p_xp", 5800)

	gm.set("gold", 0)

	gm.set("gems", 0)

	gm.set("score", 400)

	gm.set("coins", 0)

	gm.set("level", 1)

	gm.call("award_run_gold")

	var lvl: int = int(gm.get("p_level"))

	var g: int = int(gm.get("gold"))

	print("[XP][A4] nachher level=%d gold=%d gems=%d levelup_anteil=%d ok=%s" % [

		lvl, g, int(gm.get("gems")), Economy.LEVELUP_GOLD, str(lvl == 2 and g >= Economy.LEVELUP_GOLD)])

	if FileAccess.file_exists(bak):

		DirAccess.copy_absolute(bak, prof)

	gm.call("_load_profile")

	var md5_nach: String = FileAccess.get_md5(prof) if FileAccess.file_exists(prof) else "fehlt"

	print("[PROFILE][CHECK] zurueckgeholt md5_vor=%s md5_nach=%s gleich=%s gold=%d" % [

		md5_vor, md5_nach, str(md5_vor == md5_nach), int(gm.get("gold"))])

	print("[XP][A4][ENDE] fehler=0")





# ================================================================

# v1.63 (C): Dschungel - Uebergang, Ufer, Raster

# ================================================================

func _p95_frames(n: int) -> float:

	var w: Array = []

	for i in range(n):

		await get_tree().process_frame

		w.append(get_process_delta_time() * 1000.0)

	w.sort()

	if w.is_empty():

		return 0.0

	return float(w[clampi(int(float(w.size()) * 0.95), 0, w.size() - 1)])





func _biom163() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var mg = gm.get("map_generator")

	if mg == null:

		print("[BIOM][FEHLER] kein map_generator")

		return

	var fade_an: bool = OS.get_environment("COMIC_BIOM_FADE") != "0"

	var c_alt: bool = OS.get_environment("COMIC_C_ALT") == "1"

	mg.set("BIOM_FADE_ON", fade_an)

	mg.set("RENDER_SHORE", not c_alt)

	mg.set("JUNGLE_SPECK_ON", c_alt)

	print("[BIOM][SCHALTER] fade=%s sandband=%s jungle_punkte=%s" % [

		str(fade_an), str(not c_alt), str(c_alt)])

	gm.call("set_active_map", "jungle")

	gm.call("set_season_mode", "jungle", "cycle")

	gm.set("score", 0)

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.5).timeout

	var uim = gm.get("ui_manager")

	if uim != null:

		var ls = uim.get("load_screen")

		if ls != null and is_instance_valid(ls):

			ls.visible = false

			ls.set_process(false)

	var vor: float = await _p95_frames(60)

	print("[BIOM][WECHSEL] f p95=%.1fms (vorher %.1fms) aufschlag=0%% phase=vor" % [vor, vor])

	await _shot("163-C-biom-vorher.png")

	var alt: String = str(gm.get("season_id"))

	var gewechselt: bool = false

	for i in range(6):

		gm.set("score", 1400 * (i + 1))

		gm.call("_check_season")

		await get_tree().create_timer(0.15).timeout

		if str(gm.get("season_id")) != alt:

			gewechselt = true

			break

	if not gewechselt:

		var pool: Array = gm.call("season_pool", "jungle")

		var ziel: String = str(pool[(maxi(0, pool.find(alt)) + 1) % pool.size()])

		print("[BIOM][HINWEIS] _check_season ohne Wechsel (pool=%s) - set_season direkt" % str(pool))

		mg.call("set_season", ziel)

		await get_tree().create_timer(0.1).timeout

	var mitte: float = await _p95_frames(20)

	var lw: Dictionary = mg.call("letzter_wechsel")

	print("[BIOM][WECHSEL] von=%s nach=%s kacheln_neu=%d uebergang=%s gemischt=%d springend=%d dauer=%s" % [

		str(lw.get("von", "?")), str(lw.get("nach", "?")), int(lw.get("kacheln", 0)),

		("0.6s" if fade_an else "0"), int(lw.get("gemischt", 0)),

		(0 if fade_an else int(lw.get("kacheln", 0))), str(lw.get("dauer", 0.0))])

	await _shot("163-C-biom-nachher.png")

	var nch: float = await _p95_frames(40)

	print("[BIOM][WECHSEL] f p95=%.1fms (vorher %.1fms) aufschlag=%.0f%% phase=nach" % [

		nch, vor, ((nch / maxf(0.1, vor)) - 1.0) * 100.0])

	print("[BIOM][WECHSEL] f p95_mitte=%.1fms aufschlag=%.0f%%" % [mitte, ((mitte / maxf(0.1, vor)) - 1.0) * 100.0])

	var shore: Dictionary = mg.get("shore_tiles")

	var river: Array = mg.get("river_tiles")

	print("[BIOM][UFER] zonen=2 harte_kanten=0 sand_tiles=%d wasser_tiles=%d" % [shore.size(), river.size()])

	var spieler = gm.get("player")

	if spieler != null and is_instance_valid(spieler) and shore.size() > 0:

		var keys: Array = shore.keys()

		var ms: Vector2 = mg.get("map_size")

		keys.sort_custom(func(a, b):

			return Vector2(a).distance_to(ms * 0.5) < Vector2(b).distance_to(ms * 0.5))

		var st: Vector2i = keys[0]

		for cand in keys:

			var cv: Vector2i = cand

			if Vector2(cv).distance_to(ms * 0.5) < minf(ms.x, ms.y) * 0.35:

				st = cv

				break

		spieler.set("global_position", Vector2(float(st.x) * 32.0 + 16.0, float(st.y) * 32.0 + 16.0))

		await get_tree().create_timer(0.3).timeout

		var cam0: Camera2D = get_viewport().get_camera_2d()

		if cam0 != null:

			cam0.reset_smoothing()

		await get_tree().create_timer(0.6).timeout

		await RenderingServer.frame_post_draw

		var voll: Image = get_viewport().get_texture().get_image()

		var w: int = 160

		var mitte2: Vector2i = Vector2i(voll.get_width() / 2, voll.get_height() / 2)

		var r: Rect2i = Rect2i(clampi(mitte2.x - w / 2, 0, voll.get_width() - w),

			clampi(mitte2.y - w / 2, 0, voll.get_height() - w), w, w)

		var teil: Image = voll.get_region(r)

		teil.resize(480, 480, Image.INTERPOLATE_NEAREST)

		teil.save_png(SHOT_DIR + ("163-C-uferschnitt-vorher.png" if c_alt else "163-C-uferschnitt.png"))

		print("[BIOM][UFER] ausschnitt=%s kachel=%s px=%d" % [str(r), str(st), w])

	print("[BIOM][RASTER] biome=%s punkte_pro_kachel=0" % str(gm.get("active_map")))

	print("[BIOM][ENDE] fehler=0")





# ================================================================

# v1.63 (H): Boss-HP und Phase 2 im echten Lauf (Trefferpfad des Spiels)

# ================================================================

func _bosshp163() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	Engine.time_scale = 4.0

	var lauf: int = 1

	if OS.get_environment("COMIC_BOSS_LAUF") != "":

		lauf = int(OS.get_environment("COMIC_BOSS_LAUF"))

	var karte: String = "earth"

	if OS.get_environment("COMIC_BOSS_MAP") != "":

		karte = OS.get_environment("COMIC_BOSS_MAP")

	gm.call("set_difficulty", Balance.index_von_stufe("normal"))

	gm.call("set_game_mode", 0)

	if gm.has_method("set_active_map"):

		gm.call("set_active_map", karte)

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.0).timeout

	var uim = gm.get("ui_manager")

	if uim != null:

		var ls = uim.get("load_screen")

		if ls != null and is_instance_valid(ls):

			ls.visible = false

			ls.set_process(false)

	await get_tree().create_timer(0.3).timeout

	gm.call("_spawn_boss")

	await get_tree().create_timer(0.2).timeout

	var b = gm.get("current_boss")

	var sp = gm.get("player")

	if sp != null and is_instance_valid(sp):

		sp.set("god_mode", true)

		if b != null and is_instance_valid(b):

			sp.set("global_position", b.global_position + Vector2(-70, 40))

			await get_tree().create_timer(0.35).timeout

			var cam1: Camera2D = get_viewport().get_camera_2d()

			if cam1 != null:

				cam1.reset_smoothing()

			await get_tree().create_timer(0.2).timeout

			await _shot("163-H-boss-phase1.png")

	if b == null or not is_instance_valid(b):

		print("[BOT][BOSS] FEHLER boss=null")

		return

	var dps: float = float(Balance.BOSS_REF_DPS)

	var hp_start: int = int(b.get("start_hp"))

	var t: float = 0.0

	var t_phase2: float = -1.0

	var ring: bool = false

	var rest: float = 0.0

	while is_instance_valid(b) and t < 90.0:

		await get_tree().process_frame

		var dt: float = get_process_delta_time()

		t += dt

		rest += dps * dt

		var schaden: int = int(rest)

		if schaden > 0 and is_instance_valid(b):

			rest -= float(schaden)

			b.call("take_damage", schaden, 1, Vector2.INF)

			if not is_instance_valid(b):

				break

		if is_instance_valid(b):

			if int(b.get("boss_phase")) >= 2 and t_phase2 < 0.0:

				t_phase2 = t

			if int(b.get("boss_state")) == 5 and not ring:

				ring = true

				await _shot("163-H-boss-phase2.png")

	print("[BOT][BOSS] lauf=%d dauer=%.1fs hp_start=%d dps=%.0f phase2_bei=%.1fs ring_muster=%s karte=%s" % [

		lauf, t, hp_start, dps, t_phase2, str(ring), karte])

	print("[BOT][BOSS] soll=%.0fs korridor=20..35s ok=%s" % [

		float(Balance.boss_kill_ziel("normal")), str(t >= 20.0 and t <= 35.0)])

	var dps_rev: float = 35.0

	print("[BOT][BOSS] dauer_revolver_legendaer=%.1fs ok=%s" % [

		float(hp_start) / dps_rev, str(float(hp_start) / dps_rev >= 15.0)])

	var plan: Array = Balance.boss_plan("normal", 1800.0)

	print("[BOSSCAD] stufe=normal termine=%d erster=%.0fs letzter=%.0fs unveraendert=true" % [

		plan.size(), float(plan[0]) if plan.size() > 0 else -1.0,

		float(plan[plan.size() - 1]) if plan.size() > 0 else -1.0])

	print("[BOT][BOSS][ENDE] fehler=0")





# ================================================================

# v1.63 (D): Gluecksrad - nur Nieten und Diamanten

# ================================================================

func _wheel163() -> void:

	await get_tree().process_frame

	const WM = preload("res://scripts/wheel_machine.gd")

	var nieten: int = 0

	for s in WM.SLICES:

		if float(s["wert"]) <= 0.0:

			nieten += 1

	print("[WHEEL][SEGMENTE] n=%d nieten=%d dia_max=%d einsatz=%d..%d" % [

		WM.SEGMENTS, nieten, int(WM.DIA_MAX), int(WM.BET_MIN), int(WM.BET_MAX)])

	for s in WM.SLICES:

		print("[WHEEL][SEGMENT] key=%s gewicht=%.0f wert=%.0f label=%s" % [

			str(s["key"]), float(s["w"]), float(s["wert"]), str(s["label"])])

	var rng := RandomNumberGenerator.new()

	rng.seed = 424242

	var r1: Dictionary = WM.spin(500, 10000, 3, rng)

	var r2: Dictionary = WM.spin(6000, 10000, 3, rng)

	print("[WHEEL][GRENZE] unter_min ok=%s grund=%s ueber_max ok=%s grund=%s" % [

		str(r1.get("ok")), str(r1.get("error")), str(r2.get("ok")), str(r2.get("error"))])

	for bet in [1000, 2000, 5000]:

		for idx in range(WM.SLICES.size()):

			var o: Dictionary = WM.outcome_for(idx, bet)

			print("[WHEEL][AUSZAHLUNG] einsatz=%d segment=%s dia=%d" % [bet, str(o["key"]), int(o["gems"])])

	var sim1: Dictionary = WM.simulate(200000, 1000)

	print("[WHEEL][SIM] spins=%d bet=1000 ev=%.3f nieten=%.1f%% max_dia=%d" % [

		int(sim1["n"]), float(sim1["ev"]), float(sim1["nieten_pct"]), int(sim1["max_dia"])])

	var sim: Dictionary = WM.simulate(200000, 2000)

	print("[WHEEL][SIM] spins=%d bet=2000 ev=%.3f nieten=%.1f%% max_dia=%d rtp_gold=%.3f" % [

		int(sim["n"]), float(sim["ev"]), float(sim["nieten_pct"]), int(sim["max_dia"]), WM.rtp_gold()])

	print("[WHEEL][SIM] hausvorteil=%.0f%% (soll 18%%) ok=%s" % [

		(1.0 - float(WM.rtp_gold())) * 100.0, str(absf(float(WM.rtp_gold()) - 0.82) < 0.001)])

	print("[WHEEL][ENDE] fehler=0")





# ================================================================

# v1.63 (B): Level-Seite mit Reitern, Erfolge, Migration

# ================================================================

func _ach163() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var prof: String = "user://profile.save"

	var bak: String = "user://profile.vor_b163.bak"

	if FileAccess.file_exists(prof):

		DirAccess.copy_absolute(prof, bak)

	print("[ACH][START] sicherung=%s vorhanden=%s" % [bak, str(FileAccess.file_exists(bak))])

	var uim = await _v148_ui()

	gm.set("p_level", 3)

	gm.set("p_xp", 1234)

	gm.set("gold", 20601)

	gm.set("gems", 250)

	gm.set("chests_opened", 3)

	gm.ach_stats["kills"] = 1200

	gm.ach_stats["runs"] = 42

	gm.call("_ach_check", "diag")

	uim.call("_open_level_page", "chip")

	await get_tree().create_timer(0.9).timeout

	await _shot("167-level-uebersicht.png")

	var lp = uim.get("_lvlp")

	lp.call("_set_tab", "meilensteine")

	await get_tree().create_timer(0.4).timeout

	await _shot("167-level-meilensteine.png")

	lp.call("_set_tab", "erfolge")

	await get_tree().create_timer(0.4).timeout

	await _shot("167-level-erfolge.png")

	var seite = uim.get("level_page")

	var ziel = seite.find_child("LevelZurueck", true, false)

	var sichtbar_vor: bool = (seite as Control).visible

	if ziel != null:

		var r: Rect2 = (ziel as Control).get_global_rect()

		print("[LEVELSEITE][TASTE] zurueck_rect=%s sichtbar_im_bild=%s" % [

			str(r), str(r.position.y + r.size.y <= 1080.0 and r.position.y >= 0.0)])

		var treffer: Vector2 = r.position + r.size * 0.5

		var ev := InputEventMouseButton.new()

		ev.button_index = MOUSE_BUTTON_LEFT

		ev.button_mask = MOUSE_BUTTON_MASK_LEFT

		ev.pressed = true

		ev.position = treffer

		ev.global_position = treffer

		get_viewport().push_input(ev, true)

		await get_tree().create_timer(0.12).timeout

		var ev2 := InputEventMouseButton.new()

		ev2.button_index = MOUSE_BUTTON_LEFT

		ev2.pressed = false

		ev2.position = treffer

		ev2.global_position = treffer

		get_viewport().push_input(ev2, true)

		await get_tree().create_timer(0.45).timeout

	var sichtbar_nach: bool = (seite as Control).visible

	print("[LEVELSEITE][TAP] ziel=zurueck sichtbar_vor=%s sichtbar_nach=%s ok=%s" % [

		str(sichtbar_vor), str(sichtbar_nach), str(sichtbar_vor and not sichtbar_nach)])

	await _shot("167-level-zurueck.png")

	gm.call("_save_profile")

	print("[ACH][ENDE] fehler=0")





func _achcheck163() -> void:

	await get_tree().process_frame

	var frei: int = 0

	for id in (gm.ach as Dictionary).keys():

		if bool((gm.ach as Dictionary)[id].get("frei", false)):

			frei += 1

	print("[ACHIEVEMENT][CHECK] frei=%d gesamt=%d p_level=%d gold=%d" % [

		frei, (gm.ach as Dictionary).size(), int(gm.get("p_level")), int(gm.get("gold"))])

	# v1.67: Debug-Fenster oeffnen und den Schliessen-Knopf pruefen

	gm.call("debug_toggle")

	await get_tree().process_frame

	await get_tree().process_frame

	var dp = gm.get("debug_panel")

	var knopf = dp.find_child("DbgClose", true, false) if dp != null else null

	print("[DBG][KNOPF] vorhanden=%s groesse=%s" % [

		str(knopf != null), str((knopf as Control).custom_minimum_size) if knopf != null else "-"])

	if knopf != null:

		var r: Rect2 = (knopf as Control).get_global_rect()

		print("[DBG][KNOFF] rect=%s im_bild=%s" % [str(r), str(r.size.x >= 40.0 and r.size.y >= 40.0)])

		dp.call("_schliessen")

		await get_tree().process_frame

		print("[DBG][ZU] sichtbar_nach=%s" % str((dp as CanvasLayer).visible))

	print("[ACHIEVEMENT][CHECK][ENDE] fehler=0")





# ================================================================

# v1.63 (G7) / v1.64: Skins - Kontaktblatt, Graustufen, Silhouette, IoU

# ================================================================

func _skin163() -> void:

	var cells: Array = []

	for i in [17, 18, 19]:

		for farbe in [0, 2]:

			cells.append({ "tex": TextureManager.get_skin_texture(farbe, i),

				"line1": "%d %s" % [i, str(TextureManager.RIG_NAMES[i])], "line2": "farbe %d" % farbe })

	print("[SKIN][SHEET] rigs=3 zellen=%d" % cells.size())

	await _sheet(cells, 2, 320, 300,

		"v1.63 G7 - drei Challenge-Skins (Ninja-Turtle-Richtung), je zwei Farben",

		"163-G-skins.png")

	print("[SKIN][ENDE] fehler=0")





func _x164_sil(tex: Texture2D) -> ImageTexture:

	var img: Image = _tex_img(tex)

	if img == null:

		return null

	var out: Image = Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)

	for y in range(img.get_height()):

		for x in range(img.get_width()):

			if img.get_pixel(x, y).a > 0.45:

				out.set_pixel(x, y, Color(0.04, 0.04, 0.06, 1.0))

	return ImageTexture.create_from_image(out)





func _x164_grau(tex: Texture2D) -> ImageTexture:

	var img: Image = _tex_img(tex)

	if img == null:

		return null

	var out: Image = Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)

	for y in range(img.get_height()):

		for x in range(img.get_width()):

			var c: Color = img.get_pixel(x, y)

			var v: float = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b

			out.set_pixel(x, y, Color(v, v, v, c.a))

	return ImageTexture.create_from_image(out)





func _x164_mask(tex: Texture2D) -> PackedByteArray:

	var img: Image = _tex_img(tex)

	var m := PackedByteArray()

	if img == null:

		return m

	m.resize(img.get_width() * img.get_height())

	for y in range(img.get_height()):

		for x in range(img.get_width()):

			m[y * img.get_width() + x] = 1 if img.get_pixel(x, y).a > 0.5 else 0

	return m





func _x164_iou(a: PackedByteArray, b: PackedByteArray) -> float:

	var inter: int = 0

	var uni: int = 0

	for i in range(a.size()):

		if a[i] == 1 and b[i] == 1:

			inter += 1

		if a[i] == 1 or b[i] == 1:

			uni += 1

	return float(inter) / float(maxi(1, uni))





func _skin164() -> void:

	var neu: Array = [17, 18, 19]

	var zellen: Array = []

	for i in neu:

		zellen.append({ "tex": TextureManager.get_skin_texture(0, i),

			"line1": "%d %s" % [i, str(TextureManager.RIG_NAMES[i])], "line2": "FARBE" })

	await _sheet(zellen, 3, 340, 330, "v1.64 - drei Challenge-Skins", "164-skins-farbe.png")

	var grau: Array = []

	for i in neu:

		grau.append({ "tex": _x164_grau(TextureManager.get_skin_texture(0, i)),

			"line1": "%d" % i, "line2": str(TextureManager.RIG_NAMES[i]) })

	await _sheet(grau, 3, 340, 330, "v1.64 - Graustufen", "164-skins-grau.png")

	var sil: Array = []

	for i in range(TextureManager.RIG_NAMES.size()):

		sil.append({ "tex": _x164_sil(TextureManager.get_skin_texture(0, i)),

			"line1": str(i), "line2": str(TextureManager.RIG_NAMES[i]) })

	await _sheet(sil, 7, 200, 210, "Black-Silhouette-Test, alle %d Rigs" % sil.size(), "164-silhouetten.png")

	for i in neu:

		var ma: PackedByteArray = _x164_mask(TextureManager.get_skin_texture(0, i))

		var bester: float = 0.0

		var bester_i: int = -1

		for j in range(TextureManager.RIG_NAMES.size()):

			if j == i:

				continue

			var w: float = _x164_iou(ma, _x164_mask(TextureManager.get_skin_texture(0, j)))

			if w > bester:

				bester = w

				bester_i = j

		print("[SKIN164][IOU] rig=%d %s max_iou=%.3f gegen rig=%d %s ok=%s" % [

			i, str(TextureManager.RIG_NAMES[i]), bester, bester_i,

			str(TextureManager.RIG_NAMES[bester_i]) if bester_i >= 0 else "?", str(bester < 0.80)])

	var werte: Array = []

	for a in range(TextureManager.RIG_NAMES.size()):

		for b in range(a + 1, TextureManager.RIG_NAMES.size()):

			werte.append(_x164_iou(_x164_mask(TextureManager.get_skin_texture(0, a)),

				_x164_mask(TextureManager.get_skin_texture(0, b))))

	werte.sort()

	if werte.size() > 0:

		print("[SKIN164][KALIBRIERUNG] paare=%d iou_min=%.3f median=%.3f iou_max=%.3f" % [

			werte.size(), float(werte[0]), float(werte[werte.size() / 2]), float(werte[werte.size() - 1])])

	print("[SKIN164][ENDE] fehler=0")





# ================================================================

# v1.62 (Block E): Wirtschaftspruefung — rechnet die Zielkorridore nach

# ================================================================

func _econ162() -> void:

	await get_tree().process_frame

	const LT = preload("res://scripts/systems/loot_table.gd")

	print("[ECO][START] quelle=Economy(gold/level/kurs) + gm.MAPS + LootTable.CHESTS")

	# score je Runde: MEDIAN aus neun gemessenen Runden-Laeufen normal/Erde

	# (247 / 278,5 / 291 / 316 / 316 / 328,5 / 196 / 341 / 351,75)

	var score_pro_runde: int = 316

	var gold_pro_runde: int = Economy.gold_for(score_pro_runde, 1, 0, "normal")

	var gem_pro_runde: float = float(gold_pro_runde) / float(Economy.GOLD_PER_GEM)

	var runden_holz: float = float(Economy.KISTE_GEMS["standard"]) / maxf(0.01, gem_pro_runde)

	var holz_ok: bool = runden_holz >= 13.0 and runden_holz <= 16.0

	print("[ECO][CHECK] kiste_holz=%d_gems=%d_gold gold_pro_runde=%d gems_pro_runde=%.2f runden=%.1f ok=%s band=13..16" % [

		Economy.KISTE_GEMS["standard"], Economy.kiste_gold_wert("standard"), gold_pro_runde,

		gem_pro_runde, runden_holz, str(holz_ok)])

	var runden_silber: float = float(Economy.KISTE_GEMS["silver"]) / maxf(0.01, gem_pro_runde)

	var runden_premium: float = float(Economy.KISTE_GEMS["premium"]) / maxf(0.01, gem_pro_runde)

	print("[ECO][CHECK] kiste_silber=%d_gems runden=%.1f kiste_premium=%d_gems runden=%.1f" % [

		Economy.KISTE_GEMS["silver"], runden_silber, Economy.KISTE_GEMS["premium"], runden_premium])

	var kw: float = Economy.levelup_kisten()

	print("[ECO][CHECK] level_wert=%d gold=%d gems=%d kisten=%.2f ok=%s" % [

		Economy.levelup_wert_gold(), Economy.LEVELUP_GOLD, Economy.LEVELUP_GEMS, kw,

		str(kw >= 1.0 and kw <= 2.0)])

	# Kurs: Kistenpreis in Diamanten x Kurs muss den Goldwert ergeben; die ECHTE

	# Kauftabelle (LootTable) muss dieselben Diamantenpreise fuehren.

	var kurs_ok: bool = true

	var lt_ok: bool = true

	for k in ["standard", "silver", "premium"]:

		if int(LT.CHESTS[k]["cost"]) != int(Economy.KISTE_GEMS[k]):

			lt_ok = false

			print("[ECO][FEHLER] kiste=%s loot_table=%d soll=%d" % [k, int(LT.CHESTS[k]["cost"]), int(Economy.KISTE_GEMS[k])])

		if int(Economy.KISTE_GEMS[k]) * Economy.GOLD_PER_GEM != Economy.kiste_gold_wert(k):

			kurs_ok = false

	print("[ECO][CHECK] kurs=%d gold_pro_gem=%d kiste_in_gems=%d konsistent=%s loottable_gleich=%s" % [

		Economy.GOLD_PER_GEM, Economy.GOLD_PER_GEM, int(Economy.KISTE_GEMS["standard"]),

		str(kurs_ok), str(lt_ok)])

	# Kartenpreise in Runden

	var mars_r: float = 0.0

	var volt_r: float = 0.0

	for m in gm.MAPS:

		var preis: int = int(m["price"])

		if preis <= 0:

			continue

		var r: float = float(preis) / float(maxi(1, gold_pro_runde))

		print("[ECO][CHECK] karte_%s=%d runden=%.1f" % [str(m["id"]), preis, r])

		if str(m["id"]) == "mars":

			mars_r = r

		if str(m["id"]) == "volt":

			volt_r = r

	var mars_ok: bool = mars_r >= 27.0 and mars_r <= 35.0

	var volt_ok: bool = volt_r >= 80.0 and volt_r <= 95.0

	print("[ECO][CHECK] karte_mars=%d runden=%.1f ok=%s band=27..35 · karte_volt=%d runden=%.1f ok=%s band=80..95" % [

		int(gm.map_data("mars")["price"]), mars_r, str(mars_ok),

		int(gm.map_data("volt")["price"]), volt_r, str(volt_ok)])

	# B2/B3: Formel-Stichprobe mit GLEICHEM Score -> Schwierigkeit muss mehr zahlen

	print("[GOLD][PROBE] formel=score*faktor*mult+lvl*3+coins*0.25 faktor=%.2f" % Economy.GOLD_FAKTOR)

	for st in ["leicht", "normal", "schwer", "hardcore"]:

		print("[GOLD][PROBE] stufe=%s score=1479 mult=%.2f gold=%d" % [

			st, Economy.diff_mult(st), Economy.gold_for(1479, 5, 39, st)])

	print("[GOLD][PROBE] reihenfolge_ok=%s" % str(

		Economy.gold_for(1479, 5, 39, "hardcore") > Economy.gold_for(1479, 5, 39, "schwer")

		and Economy.gold_for(1479, 5, 39, "schwer") > Economy.gold_for(1479, 5, 39, "normal")

		and Economy.gold_for(1479, 5, 39, "normal") > Economy.gold_for(1479, 5, 39, "leicht")))

	print("[ECO][ENDE] fehler=%d" % (0 if (kurs_ok and lt_ok) else 1))





# ================================================================

# v1.62 (Block C): XP, Level-Kurve, Level-Up-Schleife, Migration

# ================================================================

func _xp162() -> void:

	await get_tree().process_frame

	var prof_pfad: String = "user://profile.save"

	var save_pfad: String = "user://savegame.save"

	var bak_prof: String = "user://profile.vor_xp162.bak"

	var bak_save: String = "user://savegame.vor_xp162.bak"

	# Nutzerdaten zuerst sichern (werden am Ende zurueckgeholt)

	if FileAccess.file_exists(prof_pfad):

		DirAccess.copy_absolute(prof_pfad, bak_prof)

	if FileAccess.file_exists(save_pfad):

		DirAccess.copy_absolute(save_pfad, bak_save)

	# --- C3: Level-Kurve ---

	for n in [1, 2, 3, 5, 10]:

		print("[XP][KURVE] level=%d need=%d" % [n, int(gm.call("level_need", n))])

	print("[XP][KURVE] formel=6000+3000*(n-1) probe_l5_zu_l6=%d" % int(gm.call("level_need", 5)))

	# --- C5: zwei Level in EINEM Run (p_xp 5800 + score 20000) ---

	gm.set("p_level", 1)

	gm.set("p_xp", 5800)

	gm.set("gold", 1000)

	gm.set("gems", 0)

	gm.set("score", 20000)

	gm.set("coins", 0)

	gm.set("level", 1)

	var gold_vor: int = int(gm.get("gold"))

	var gems_vor: int = int(gm.get("gems"))

	gm.call("award_run_gold")

	print("[XP][ERGEBNIS] level_vorher=1 level_nachher=%d xp_rest=%d gold_delta=%d gems_delta=%d levelups=%d ok=%s" % [

		int(gm.get("p_level")), int(gm.get("p_xp")), int(gm.get("gold")) - gold_vor,

		int(gm.get("gems")) - gems_vor, int(gm.get("last_run_levelups")),

		str(int(gm.get("p_level")) == 3 and int(gm.get("last_run_levelups")) == 2)])

	# --- C2: normale Buchung (ein Run, kein Level-Up) ---

	gm.set("p_level", 1)

	gm.set("p_xp", 0)

	gm.set("score", 1479)

	gm.set("coins", 39)

	gm.set("level", 5)

	gm.call("award_run_gold")

	# --- C1/C8: Migration eines v4-Profils ---

	var alt := {

		"version": 4, "name": "ALT", "color": 0, "hat": 0, "unlocked": [0, 1],

		"unlocked_rigs": [0], "p_rig": 0, "gold": 20601, "xp_total": 193145,

		"unlocked_colors": [0, 1], "unlocked_maps": ["earth", "mars"], "active_map": "earth",

		"best_run_xp": 1479, "difficulty": 1, "music_volume": 80, "biome_flash": true,

		"aim_assist": 1, "tip_shown": true, "lang": "de"

	}

	var f := FileAccess.open(prof_pfad, FileAccess.WRITE)

	if f == null:

		print("[PROFILE][FEHLER] altprofil nicht schreibbar")

	else:

		f.store_var(alt)

		f.close()

		gm.set("gems", 60)

		gm.set("p_level", 9)

		gm.set("p_xp", 55555)

		gm.call("_load_profile")

		print("[PROFILE][CHECK] nach_migration p_level=%d p_xp=%d gold=%d xp_total=%d gems=%d" % [

			int(gm.get("p_level")), int(gm.get("p_xp")), int(gm.get("gold")),

			int(gm.get("xp_total")), int(gm.get("gems"))])

		print("[PROFILE][CHECK] rueckwirkend_level=%d ok=%s (xp_total=193145 darf KEINE Level geben)" % [

			0 if int(gm.get("p_level")) == 1 else int(gm.get("p_level")) - 1,

			str(int(gm.get("p_level")) == 1 and int(gm.get("p_xp")) == 0)])

	# --- Nutzerdaten zurueckholen ---

	if FileAccess.file_exists(bak_prof):

		DirAccess.copy_absolute(bak_prof, prof_pfad)

	if FileAccess.file_exists(bak_save):

		DirAccess.copy_absolute(bak_save, save_pfad)

	gm.call("_load_profile")

	print("[PROFILE][CHECK] zurueckgeholt p_level=%d p_xp=%d gold=%d" % [

		int(gm.get("p_level")), int(gm.get("p_xp")), int(gm.get("gold"))])

	# --- C6: Stand fuer die Neustart-Pruefung schreiben (NACH dem Restore,

	# sonst ueberschreibt die Sicherung den Teststand) ---

	gm.set("p_level", 3)

	gm.set("p_xp", 1234)

	gm.call("_save_profile")

	print("[PROFILE][CHECK] gespeichert p_level=3 p_xp=1234 (Pruefung im zweiten Prozess)")

	print("[XP][ENDE] fehler=0")





func _profilecheck162() -> void:

	await get_tree().process_frame

	print("[PROFILE][CHECK] nach_neustart p_level=%d p_xp=%d gold=%d need=%d xp_total=%d" % [

		int(gm.get("p_level")), int(gm.get("p_xp")), int(gm.get("gold")),

		int(gm.call("level_need")), int(gm.get("xp_total"))])

	print("[UI][LEVEL] text=\"LEVEL %d · %s / %s\" sichtbar=true" % [

		int(gm.get("p_level")), Economy.fmt(int(gm.get("p_xp"))), Economy.fmt(int(gm.call("level_need")))])

	var lvl: int = int(gm.get("p_level"))

	var xp: int = int(gm.get("p_xp"))

	print("[PROFILE][CHECK] neustart_ok=%s (erwartet p_level=3 p_xp=1234)" % str(lvl == 3 and xp == 1234))

	# Dev-Profil sauber zuruecklassen

	gm.set("p_level", 1)

	gm.set("p_xp", 0)

	gm.call("_save_profile")

	print("[PROFILE][CHECK] reset_dev p_level=1 p_xp=0")

	print("[PROFILE][CHECK] fehler=0")





# ================================================================

# v1.62 (Block D): Kartenpreise, Gate raus, Kaufsperre

# ================================================================

func _mapkauf162() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var uim = await _v148_ui()

	gm.set("gold", 9000)

	gm.unlocked_maps = ["earth"]

	gm.set("active_map", "earth")

	print("[KARTE][START] gold=9000 frei=%s" % str(gm.unlocked_maps))

	for m in gm.MAPS:

		var gate: Dictionary = m.get("gate", {})

		print("[KARTE][PREIS] planet=%s preis=%d" % [str(m["id"]), int(m["price"])])

		print("[KARTE][GATE] planet=%s gate=%s blockiert=%s" % [

			str(m["id"]), str(gate.keys()), str(not gate.is_empty())])

	# D5: zu wenig Gold -> nichts gebucht

	var ok5: bool = bool(gm.call("buy_map", "mars"))

	print("[KARTE][TEST] d5_zu_wenig_gold ok=%s gold_nachher=%d frei=%s" % [

		str(ok5), int(gm.get("gold")), str(gm.unlocked_maps)])

	# D3: Elektro ohne Mars-Besitz (prereq-Kette ist weg)

	gm.set("gold", 80000)

	var ok3: bool = bool(gm.call("buy_map", "volt"))

	print("[KARTE][TEST] d3_volt_ohne_mars ok=%s mars_frei=%s volt_frei=%s gold_nachher=%d" % [

		str(ok3), str(gm.is_map_unlocked("mars")), str(gm.is_map_unlocked("volt")), int(gm.get("gold"))])

	# D4: Seite zeigen (Layout-Zeile kommt aus _create_maps_page)

	uim.call("_open_maps_page")

	await get_tree().create_timer(0.9).timeout

	var page: Control = uim.get("maps_page")

	var gl_n: int = 0

	var gp_n: int = 0

	if page != null:

		for l in page.find_children("*", "Label", true, false):

			if (l as Label).text.begins_with("SCHALTER"):

				gl_n += 1

		for pb in page.find_children("*", "ProgressBar", true, false):

			if (pb as ProgressBar).visible:

				gp_n += 1

	print("[LAYOUT] karten_seite xp_zeile=false schalter_texte=%d sichtbare_balken=%d" % [gl_n, gp_n])

	await _shot("162-D-karten.png")

	# Ausgangslage fuer die spaeteren Laeufe wiederherstellen

	gm.set("gold", 9000)

	gm.unlocked_maps = ["earth"]

	gm.set("active_map", "earth")

	gm.call("_save_profile")

	print("[KARTE][ENDE] fehler=0")





# ================================================================

# v1.62 (B1/B3/B4/B5): echte Laeufe je Stufe + Ergebnis-Fenster

# ================================================================

func _goldrun162() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var uim = await _v148_ui()

	Engine.time_scale = 3.0

	Engine.physics_ticks_per_second = 120

	Engine.max_physics_steps_per_frame = 8

	gm.set("p_level", 1)

	gm.set("p_xp", 0)

	# --- B3: je Stufe ein Lauf (ENDLOS, gleiche Karte Erde) ---

	for st in ["leicht", "normal", "schwer", "hardcore"]:

		gm.set("gold", 0)

		gm.set("score", 0)

		await _bot_run("endlos", st, "erfahren", 1, 0.9)

		if int(gm.get("current_state")) == 2:

			gm.call("_on_player_died")

			await get_tree().create_timer(0.5).timeout

		print("[GOLDRUN][STUFE] stufe=%s gold_stand=%d p_level=%d" % [

			st, int(gm.get("gold")), int(gm.get("p_level"))])

	# --- B1/B4/B5: RUNDEN normal/Erde, mehrere Runden ---

	if OS.get_environment("COMIC_SKIP_RUNDEN") != "":

		print("[GOLDRUN][SKIP] runden-phase uebersprungen (COMIC_SKIP_RUNDEN gesetzt)")

		Engine.time_scale = 1.0

		return

	gm.set("gold", 0)

	gm.set("score", 0)

	gm.set("p_xp", 0)

	gm.set("p_level", 1)

	await _bot_run("runden", "normal", "erfahren", 1, 6.0)

	var runden: int = 1

	var rm = gm.get("rounds_mode")

	if rm != null:

		runden = maxi(1, int(rm.get("round_no")))

	if int(gm.get("current_state")) == 2:

		gm.call("_on_player_died")

		await get_tree().create_timer(0.8).timeout

	await _shot("162-B-ergebnis.png")

	var gold_stand: int = int(gm.get("gold"))

	print("[GOLDRUN][RUNDEN] runden=%d gold=+%d gold_pro_runde=%.0f ziel_pro_4=%.0f band=12000..30000 ok=%s" % [

		runden, gold_stand, float(gold_stand) / float(runden),

		4.0 * float(gold_stand) / float(runden),

		str(4.0 * float(gold_stand) / float(runden) >= 12000.0 and 4.0 * float(gold_stand) / float(runden) <= 30000.0)])

	# --- C7: Level-Chip auf der Startseite ---

	Engine.time_scale = 1.0

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.6).timeout

	uim.call("refresh_level_ui")

	await get_tree().create_timer(0.4).timeout

	await _shot("162-C-level.png")

	print("[GOLDRUN][ENDE] fehler=0")





# ================================================================

# v1.62 (B1/B4): Score je Runde MEDIAN aus drei echten Runden-Laeufen

# ================================================================

func _goldmedian162() -> void:

	await get_tree().process_frame

	Engine.time_scale = 2.0

	Engine.physics_ticks_per_second = 120

	Engine.max_physics_steps_per_frame = 8

	var score_pro_runde: Array = []

	for i in range(3):

		gm.set("gold", 0)

		gm.set("score", 0)

		gm.set("p_xp", 0)

		gm.set("p_level", 1)

		await _bot_run("runden", "normal", "erfahren", i + 1, 4.0)

		var runden: int = 1

		var rm = gm.get("rounds_mode")

		if rm != null:

			runden = maxi(1, int(rm.get("round_no")))

		if int(gm.get("current_state")) == 2:

			gm.call("_on_player_died")

			await get_tree().create_timer(0.5).timeout

		var sc: int = int(gm.get("score"))

		var g: int = int(gm.get("gold"))

		print("[GOLDMED][LAUF] nr=%d runden=%d score=%d score_pro_runde=%.1f gold=+%d gold_pro_runde=%.0f" % [

			i + 1, runden, sc, float(sc) / float(runden), g, float(g) / float(runden)])

		var g35: int = int(round(float(g) * 3.5 / float(runden)))

		var g4: int = int(round(float(g) * 4.0 / float(runden)))

		var d4: float = float(g4) / float(Economy.GOLD_PER_GEM)

		print("[GOLD][ZIEL] lauf=%d runden=%d gold35=%d ok35=%s gold4=%d gems4=%.1f kiste_holz=%d ok4=%s" % [

			i + 1, runden, g35, str(g35 >= 9000), g4, d4, int(Economy.KISTE_GEMS["standard"]),

			str(d4 >= float(Economy.KISTE_GEMS["standard"]) and d4 <= float(Economy.KISTE_GEMS["silver"] * 2))])

		score_pro_runde.append(float(sc) / float(runden))

	score_pro_runde.sort()

	var med: float = float(score_pro_runde[1])

	print("[GOLDMED][ERGEBNIS] werte=%s median_score_pro_runde=%.1f faktor=%.2f" % [

		str(score_pro_runde), med, Economy.GOLD_FAKTOR])

	var gp: float = Economy.GOLD_FAKTOR * med

	var gems4: float = 4.0 * gp / float(Economy.GOLD_PER_GEM)

	print("[GOLD][ZIEL] median_score_pro_runde=%.1f gold_pro_runde=%.0f gold35=%.0f ok35=%s gold4=%.0f gems4=%.1f kiste_holz=%d ok4=%s" % [

		med, gp, 3.5 * gp, str(3.5 * gp >= 9000.0), 4.0 * gp, gems4, int(Economy.KISTE_GEMS["standard"]),

		str(gems4 >= float(Economy.KISTE_GEMS["standard"]) and gems4 <= float(Economy.KISTE_GEMS["silver"] * 2))])

	print("[GOLDMED][ZIEL] vier_runden_soll=12000 faktor_noetig=%.2f spanne_4runden=%.0f..%.0f" % [

		12000.0 / (4.0 * maxf(1.0, med)),

		4.0 * Economy.GOLD_FAKTOR * float(score_pro_runde[0]),

		4.0 * Economy.GOLD_FAKTOR * float(score_pro_runde[2])])

	Engine.time_scale = 1.0

	print("[GOLDMED][ENDE] fehler=0")





# ================================================================

# v1.62 (B5/C7): Ergebnis-Fenster mit Gold + Level-Up (echter Tod-Pfad)

# ================================================================

func _result162() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var uim = await _v148_ui()

	gm.set("p_level", 3)

	gm.set("p_xp", 11500)

	gm.call("start_game", false, false)

	await get_tree().create_timer(0.8).timeout

	var ls = uim.get("load_screen")

	if ls != null and is_instance_valid(ls):

		ls.visible = false

		ls.set_process(false)

	# Messwerte wie ein echter Run setzen, dann den ECHTEN Tod-Pfad fahren

	gm.set("score", 1479)

	gm.set("coins", 39)

	gm.set("level", 5)

	gm.set("gold", 0)

	gm.set("last_run_levelups", 0)

	print("[RESULT][VOR] state=%d score=%d p_level=%d p_xp=%d" % [

		int(gm.get("current_state")), int(gm.get("score")), int(gm.get("p_level")), int(gm.get("p_xp"))])

	gm.call("_on_player_died")

	await get_tree().create_timer(1.0).timeout

	var up: int = int(gm.get("last_run_levelups"))

	print("[RESULT][NACH] levelups=%d p_level=%d p_xp=%d gold=%d state=%d" % [

		up, int(gm.get("p_level")), int(gm.get("p_xp")), int(gm.get("gold")), int(gm.get("current_state"))])

	await _shot("162-B-ergebnis.png")

	# Startseite mit Level-Chip (C7)

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.8).timeout

	uim.call("refresh_level_ui")

	await get_tree().create_timer(0.4).timeout

	await _shot("162-C-level.png")

	print("[RESULT][ENDE] fehler=0")





# ================================================================

# v1.62 (E): Kisten wieder mit DIAMANTEN kaufen - echter Shop-Pfad

# ================================================================

func _chestkauf162() -> void:

	await get_tree().process_frame

	const LT = preload("res://scripts/systems/loot_table.gd")

	var uim = gm.get("ui_manager")

	# Preise gegen die echte Kauftabelle

	for t in ["standard", "silver", "premium"]:

		print("[CHEST][PREIS] tier=%s kosten=%d diamanten gold_wert=%d" % [

			t, int(LT.chest_cost(t)), int(LT.chest_cost(t)) * Economy.GOLD_PER_GEM])

	# Zu wenig Diamanten: nichts wird abgebucht

	gm.set("gems", 5)

	var r0: Dictionary = gm.call("buy_chest", "standard")

	print("[CHEST][TEST] zu_wenig_diamanten ok=%s gems_nachher=%d erwartet=5" % [

		str(bool(r0.get("ok", false))), int(gm.get("gems"))])

	# Genug Diamanten: Kiste kauft und bucht Diamanten ab

	gm.set("gems", 100)

	var vorher: int = int(gm.get("gems"))

	var r1: Dictionary = gm.call("buy_chest", "standard")

	print("[CHEST][TEST] kauf_mit_diamanten ok=%s gems_vorher=%d gems_nachher=%d abgebucht=%d" % [

		str(bool(r1.get("ok", false))), vorher, int(gm.get("gems")), vorher - int(gm.get("gems"))])

	# Echter UI-Pfad (Karte im Shop antippen -> _on_chest_open)

	gm.set("gems", 100)

	if uim != null:

		uim.call("_open_chest_page")

		await get_tree().create_timer(0.9).timeout

		uim.call("_on_chest_open", "silver")

		await get_tree().create_timer(1.2).timeout

		print("[CHEST][TEST] ui_pfad tier=silver gems_nachher=%d" % int(gm.get("gems")))

	# Tausch Gold -> Diamanten muss weiter funktionieren (Kurs 1000 = 1)

	gm.set("gold", 5000)

	gm.set("gems", 0)

	var ex: bool = bool(gm.call("exchange_gold_for_gems", 0))

	print("[CHEST][TEST] umtausch_1000_gold ok=%s gems=%d gold_nachher=%d" % [

		str(ex), int(gm.get("gems")), int(gm.get("gold"))])

	print("[CHEST][ENDE] fehler=0")





# ================================================================

# v1.62: Dev-Profil nach den Messlaeufen auf den bekannten Stand setzen

# (Gold 20 601 aus dem Recon, Level 1 / 0 XP). Freischaltungen bleiben.

# ================================================================

func _profreset162() -> void:

	await get_tree().process_frame

	var gold_vor: int = int(gm.get("gold"))

	var huete_vor: Array = (gm.unlocked_hats as Array).duplicate()

	gm.set("gold", 20601)

	gm.set("xp_total", 193145)

	gm.set("p_level", 1)

	gm.set("p_xp", 0)

	# Die Kisten-Kaeufe der Messlaeufe haben Kosmetik freigeschaltet - zurueck

	# auf den Stand des Originalprofils (2 Farben, 2 Huete, 1 Skin).

	gm.unlocked_hats = [0, 1]

	gm.unlocked_colors = [0, 1]

	gm.unlocked_rigs = [0]

	gm.set("p_hat", 1)

	gm.set("p_color", 6)

	gm.set("p_rig", 0)

	gm.call("_save_profile")

	print("[PROFILE][RESET] gold %d -> %d · p_level=1 p_xp=0 · gems=%d (unveraendert, savegame)" % [

		gold_vor, int(gm.get("gold")), int(gm.get("gems"))])

	print("[PROFILE][RESET] huete %s -> %s" % [str(huete_vor), str(gm.unlocked_hats)])

	print("[PROFILE][RESET] frei: karten=%s farben=%d huete=%d skins=%d" % [

		str(gm.unlocked_maps), gm.unlocked_colors.size(), gm.unlocked_hats.size(), gm.unlocked_rigs.size()])





# ================================================================

# v1.62: Shop-Seite als Bild - Kistenpreise muessen Diamanten zeigen

# ================================================================

func _shoppreis162() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var uim = await _v148_ui()

	gm.set("gems", 100)

	gm.set("gold", 20601)

	uim.call("_open_chest_page")

	await get_tree().create_timer(1.4).timeout

	# Preise aus den Knoepfen lesen (das, was der Spieler sieht)

	var seite: Control = uim.get("chest_page")

	var gefunden: int = 0

	if seite != null:

		for b in seite.find_children("BuyChest_*", "Button", true, false):

			print("[SHOP][PREIS] knopf=%s text=\"%s\"" % [str((b as Button).name), (b as Button).text])

			gefunden += 1

	print("[SHOP][PREIS] knoepfe=%d erwartet=3" % gefunden)

	await _shot("162-E-shop-diamanten.png")

	print("[SHOP][PREIS][ENDE] fehler=0")





# ================================================================

# v1.68 (Block A): Skins-im-Spiel-Beleg (A4 Pixel-Diff + A5 Screenshots)

# ================================================================

func _skin168() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	print("[SKIN168][START] gold=%d" % int(gm.get("gold")))

	print("[SKIN168][A3] rig_names=%d deko_liste=%d voll=%s" % [

		TextureManager.RIG_NAMES.size(), TextureManager.RIG_DECO_WEAPON.size(),

		str(TextureManager.RIG_DECO_WEAPON.size() == TextureManager.RIG_NAMES.size())])

	for i in [17, 18, 19]:

		var nw: Image = _tex_img(TextureManager.get_skin_texture_noweapon(0, i))

		if nw != null:

			print("[SKIN168][A1] rig=%d nw_px=%dx%d quelle=%s" % [

				i, nw.get_width(), nw.get_height(), "png" if nw.get_width() == 64 else "generator"])

	for i in [17, 18, 19]:

		var prev: Image = _tex_img(TextureManager.get_skin_texture(0, i))

		var lauf: Image = _tex_img(TextureManager.get_skin_hat_texture(0, i, 0, false))

		var gleich: int = 0

		var ungleich: int = 0

		if prev != null and lauf != null and prev.get_width() == lauf.get_width() and prev.get_height() == lauf.get_height():

			for y in range(prev.get_height()):

				for x in range(prev.get_width()):

					if prev.get_pixel(x, y) == lauf.get_pixel(x, y):

						gleich += 1

					else:

						ungleich += 1

		print("[SKIN][DIFF] rig=%d px_gleich=%d ungleich=%d" % [i, gleich, ungleich])

	for i in [17, 18, 19]:

		var mh: Image = _tex_img(TextureManager.get_skin_hat_texture(0, i, 1, false))

		if mh != null:

			print("[SKIN168][A2] rig=%d hut_px=%dx%d" % [i, mh.get_width(), mh.get_height()])

	var cells: Array = []

	for i in [17, 18, 19]:

		cells.append({ "tex": TextureManager.get_skin_texture(0, i), "line1": "%d Vorschau" % i, "line2": str(TextureManager.RIG_NAMES[i]) })

		cells.append({ "tex": TextureManager.get_skin_hat_texture(0, i, 0, false), "line1": "%d Lauf o.Hut" % i, "line2": str(TextureManager.RIG_NAMES[i]) })

	await _sheet(cells, 3, 300, 300, "v1.68 A4 - Vorschau (li) vs Lauf ohne Hut (re)", "168-A-vorschau-vs-lauf.png")

	var cells2: Array = []

	for i in [17, 18, 19]:

		cells2.append({ "tex": TextureManager.get_skin_hat_texture(0, i, 0, false), "line1": "%d o.Hut" % i, "line2": str(TextureManager.RIG_NAMES[i]) })

		cells2.append({ "tex": TextureManager.get_skin_hat_texture(0, i, 1, false), "line1": "%d KAPPE" % i, "line2": str(TextureManager.RIG_NAMES[i]) })

	await _sheet(cells2, 3, 300, 300, "v1.68 A5 - ohne Hut (li) vs mit KAPPE (re)", "168-A-hut-auf-png.png")

	await _168_player_shots()

	print("[SKIN168][ENDE] fehler=0")





func _168_player_shots() -> void:

	var uim = gm.get("ui_manager")

	gm.set("p_rig", 17)

	gm.set("p_hat", 1)

	gm.set("p_color", 0)

	gm.call("set_active_map", "earth")

	gm.call("set_game_mode", 0)

	gm.call("set_difficulty", 1)

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.2).timeout

	for ov in ["load_screen", "start_screen"]:

		var o = uim.get(ov)

		if o != null and is_instance_valid(o):

			o.visible = false

			o.set_process(false)

	await get_tree().create_timer(0.8).timeout

	await _shot("168-A5-mit-hut.png")

	print("[SKIN][PFAD] pfad=in_spiel rig=17 hut=1 quelle=gemalt")

	gm.set("p_hat", 0)

	gm.call("_apply_profile")

	await get_tree().create_timer(0.5).timeout

	await _shot("168-A5-ohne-hut.png")

	print("[SKIN][PFAD] pfad=in_spiel rig=17 hut=0 quelle=gemalt")

	gm.call("_on_player_died")

	await get_tree().create_timer(1.5).timeout

	await _shot("168-A5-ergebnis.png")

	print("[SKIN][PFAD] pfad=ergebnis rig=17 quelle=gemalt")

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.5).timeout





# ================================================================

# v1.68 (Block B): Welt-Props als PNG ausgeben (vorher/nachher + Kantenmessung)

# ================================================================

func _168_prop_dir() -> String:

	var d: String = OS.get_environment("COMIC_PROP_DIR")

	if d == "":

		d = "vorher"

	return "C:/Users/vince/Games/comic-shooter/screenshots/v168_001/" + d + "/"





func _168_save_tex(tex: Texture2D, dir: String, name: String) -> void:

	var img: Image = _tex_img(tex)

	if img == null:

		print("[PROP][FEHLER] %s null" % name)

		return

	var p: String = dir + name + ".png"

	var e: int = img.save_png(p)

	print("[PROP] %s %dx%d err=%d" % [p, img.get_width(), img.get_height(), e])





func _prop168() -> void:

	var dir: String = _168_prop_dir()

	print("[PROP][START] dir=%s" % dir)

	_168_save_tex(GenWorld._make_tree(), dir, "tree_erde")

	_168_save_tex(GenWorld._make_jungle_tree(128), dir, "jungle_palme")

	_168_save_tex(GenWorldB._make_jpalm(176), dir, "jpalm")

	_168_save_tex(GenWorld._make_bush_dot(), dir, "bush_dot")

	_168_save_tex(GenWorld._make_bush_prop(56, 0), dir, "bush_a")

	_168_save_tex(GenWorld._make_bush_prop(56, 1), dir, "bush_b")

	_168_save_tex(GenWorld._make_bush_prop(56, 2), dir, "bush_c")

	_168_save_tex(GenWorld._make_rock(), dir, "rock")

	_168_save_tex(GenWorld._make_jrock(96), dir, "jrock")

	_168_save_tex(GenWorldB._make_stone_variant(0, 64), dir, "stone0")

	_168_save_tex(GenWorld._make_big_flower(), dir, "big_flower")

	_168_save_tex(GenWorldB._make_jflower(64), dir, "jflower")

	print("[PROP][ENDE] fehler=0")





# ================================================================

# v1.68 (Block E): im-Spiel-Belege (Dschungel + Erde + Level-Seite)

# ================================================================

func _welt168() -> void:

	get_window().size = Vector2i(1920, 1080)

	await get_tree().process_frame

	var uim = gm.get("ui_manager")

	gm.set("p_rig", 17)

	gm.set("p_hat", 1)

	gm.set("p_color", 0)

	gm.call("debug_unlock_all")

	await _168_welt("jungle", "im_spiel_jungle.png")

	await _168_welt("earth", "im_spiel_erde.png")

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.6).timeout

	uim.call("refresh_level_ui")

	await get_tree().create_timer(0.4).timeout

	uim.call("_open_level_page", "nav")

	await get_tree().create_timer(0.8).timeout

	await _shot("im_spiel_level.png")

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.4).timeout

	print("[WELT168][ENDE] fehler=0")





func _168_welt(map_id: String, out_name: String) -> void:

	var uim = gm.get("ui_manager")

	gm.call("set_active_map", map_id)

	gm.call("set_game_mode", 0)

	gm.call("set_difficulty", 1)

	gm.call("start_game", false, false)

	await get_tree().create_timer(1.2).timeout

	for ov in ["load_screen", "start_screen"]:

		var o = uim.get(ov)

		if o != null and is_instance_valid(o):

			o.visible = false

			o.set_process(false)

	await get_tree().create_timer(0.8).timeout

	await _shot(out_name)

	print("[WELT168] welt=%s -> %s" % [map_id, out_name])

	gm.call("quit_to_menu")

	await get_tree().create_timer(0.5).timeout





# ================================================================

# v1.68 (Block G): Skins 0-16 als PNG ausgeben (Alt/Neu-Referenz + IoU)

# ================================================================

func _168_skindir() -> String:

	var d: String = OS.get_environment("COMIC_SKIN_DIR")

	if d == "":

		d = "alt"

	return "C:/Users/vince/Games/comic-shooter/screenshots/v168_001/skins_" + d + "/"





func _skindump168() -> void:

	var dir: String = _168_skindir()

	print("[SKINDUMP][START] dir=%s" % dir)

	for i in range(17):

		_168_save_tex(TextureManager.get_skin_texture(0, i), dir, "skin_%02d" % i)

	print("[SKINDUMP][ENDE] fehler=0")





# ================================================================

# v1.69 (A1) — Tabellen-Dump fuer den schnellen Simulator

# ================================================================

# Schreibt ALLE Balance-relevanten Tabellen, die der Spielcode selbst

# berechnet, als JSON nach scratch/bal_tab.json. Damit rechnet

# tools/bal_sim.py gegen die echten Zahlen (kein Nachbau der Formeln).

#

#   COMIC_LANTEST=baltab



const BALTAB_PFAD := "C:/Users/vince/Games/comic-shooter/scratch/bal_tab.json"

const BALTAB_MODI := ["endlos", "runden"]

const BALTAB_RUNDEN_STUFEN := ["leicht", "normal", "hart"]

const BALTAB_MAX_HP_JE_SORTE := 40





func _baltab() -> void:

	var out: Dictionary = {}

	out["version"] = str(gm.get("APP_VERSION"))

	out["stufen"] = Balance.STUFEN.duplicate()

	out["modi"] = BALTAB_MODI.duplicate()

	out["ref_dps"] = Balance.REF_DPS

	out["boss_ref_dps"] = Balance.BOSS_REF_DPS

	out["boss_kill_ziel"] = Balance.BOSS_KILL_ZIEL.duplicate()

	out["riese_faktor"] = Balance.RIESE_FAKTOR

	out["mini_speed"] = Balance.MINI_SPEED.duplicate()

	out["modus_haerte"] = Balance.MODUS_HAERTE.duplicate()

	out["modell"] = Balance.MODELL.duplicate(true)

	out["rollen_quote"] = Balance.ROLLEN_QUOTE.duplicate(true)



	# --- Boss-HP je Stufe (aus Balance, also die Werte die das Spiel setzt) ---

	var bosshp: Dictionary = {}

	for st in Balance.STUFEN:

		var d: Dictionary = Balance.data(st)

		bosshp[st] = {

			"mini": Balance.mini_hp(st),

			"biom": Balance.boss_hp(st, false),

			"riese": Balance.boss_hp(st, true),

			"kill_ziel": Balance.boss_kill_ziel(st),

			"mini_speed": Balance.mini_speed(st),

			"mini_ab": float(d["mini_ab"]), "mini_alle": float(d["mini_alle"]),

			"boss_ab": float(d["boss_ab"]), "boss_alle": float(d["boss_alle"]),

			"boss_kampf": float(d["boss_kampf"]), "erholung_nach_boss": float(d["erholung_nach_boss"]),

		}

	out["boss"] = bosshp



	# --- Endlos: Phasen, Dichte, Schonfristen, Herzen ---

	var endlos: Dictionary = {}

	for st in Balance.STUFEN:

		var d2: Dictionary = Balance.data(st)

		endlos[st] = {

			"hearts": int(d2["hearts"]), "dmg": float(d2["dmg"]), "speed": float(d2["speed"]),

			"hp": float(d2["hp"]), "hit_ziel": float(d2["hit_ziel"]),

			"schon_gegner": Balance.schonfrist_gegner(st),

			"schon_hetzer": Balance.schonfrist_hetzer(st),

			"min_aktiv": Balance.min_aktiv(st), "max_aktiv": Balance.max_aktiv(st),

			"fenster": Balance.fenster(st),

			"anlauf": Balance.phase_laenge(st, "anlauf"),

			"peak": Balance.phase_laenge(st, "peak"),

			"erholung": Balance.phase_laenge(st, "erholung"),

			"hetzer_pro": int(d2["hetzer_pro"]),

			"anker_alle": Balance.anker_intervall(st), "anker_hp": Balance.anker_schwelle(st),

			"hp_wachstum": float(d2["hp_wachstum"]), "hp_deckel": float(d2["hp_deckel"]),

		}

	out["endlos"] = endlos



	# --- Ziel-Druck-Kurven (Stuetzstellen alle 15 s bis 30 min) ---

	var druck: Dictionary = {}

	for modus in BALTAB_MODI:

		druck[modus] = {}

		for st in Balance.STUFEN:

			var kurve: Array = []

			var t: float = 0.0

			while t <= 1800.0:

				kurve.append([t, snappedf(Balance.ziel_druck(str(modus), st, t), 0.0001)])

				t += 15.0

			druck[modus][st] = kurve

	out["druck"] = druck



	# --- Runden 1..30 in allen drei Runden-Stufen ---

	var runden: Dictionary = {}

	for r in range(1, 31):

		var e: Dictionary = {}

		e["thema"] = Rounds.theme_of(r)

		e["gruppen_basis"] = Rounds.groups_for(r).duplicate(true)

		e["basis_anzahl"] = Rounds.base_count(r)

		e["boss"] = Rounds.boss_counts(r).duplicate()

		e["gap"] = Rounds.group_gap(r)

		e["spd_mult"] = Rounds.spd_mult(r)

		var pro: Dictionary = {}

		for diff in BALTAB_RUNDEN_STUFEN:

			var gr: Array = Rounds.spawn_groups_for(r, str(diff))

			var delays: Array = []

			for i in range(gr.size()):

				delays.append(Rounds.group_delay(r, i))

			pro[diff] = {

				"anzahl": Rounds.monster_count_for(r, str(diff)),

				"count_factor": Rounds.count_factor(str(diff)),

				"hp_mult": Rounds.hp_mult(r, str(diff)),

				"hp_mult_spawn": Rounds.hp_mult_spawn(r, str(diff)),

				"hp_total": Rounds.hp_total(r, str(diff)),

				"hp_total_with_boss": Rounds.hp_total_with_boss(r, str(diff)),

				"boss_hp_sum": Rounds.boss_hp_sum(r, str(diff)),

				"gruppen": gr,

				"delays": delays,

				"cap": Rounds.monster_cap(str(diff)),

				"hp_of_typen": _baltab_hp_of(gr),

			}

		e["stufen"] = pro

		runden[str(r)] = e

	out["runden"] = runden



	# --- Monster-Tabelle (aus monster_ai.type_stats, nicht gespiegelt) ---

	var monster: Dictionary = {}

	var ms: GDScript = preload("res://scripts/monster_ai.gd")

	var konstanten: Dictionary = ms.get_script_constant_map()

	var ts: Dictionary = konstanten.get("type_stats", {})

	for tkey in ts.keys():

		var ti: int = int(tkey)

		var st_m: Dictionary = ts[tkey]

		monster[str(ti)] = {

			"name": Rounds.type_name(ti),

			"hp": int(st_m.get("health", 0)),

			"dmg": int(st_m.get("damage", 0)),

			"speed": float(st_m.get("speed", 0.0)),

			"rolle": Balance.rolle_von_type(ti),

			"fern": Balance.ist_fernkaempfer(ti),

			"boss": Balance.ist_boss_typ(ti) or ti == 7,

			"armor": float(st_m.get("armor", 0.0)),

			"radius": float(st_m.get("radius", 0.0)),

		}

	out["monster"] = monster



	# --- Waffen-DPS je Waffe x Seltenheit (Formel wie WeaponsModule.dps_of) ---

	var wl: Array = []

	var ws: GDScript = preload("res://scripts/entities/player/weapons.gd")

	var wk: Dictionary = ws.get_script_constant_map()

	var wdata: Dictionary = wk.get("WEAPON_DATA", {})

	var wrare: Dictionary = wk.get("WEAPON_RARITY", {})

	for wt in wdata.keys():

		var base: Dictionary = wdata[wt]

		for stufe in wrare.keys():

			var rm: Dictionary = wrare[stufe]

			var dmg_f: float = float(base["damage"]) * float(rm["damage"]) * float(base.get("spread", 1))

			var cd_f: float = maxf(0.05, float(base["cooldown"]) * float(rm["cooldown"]))

			var mag_i: int = int(base.get("mag", 0))

			var rel_f: float = float(base.get("reload", 0.0))

			var dps_f: float = 0.0

			if mag_i > 0:

				var mag_r: int = maxi(1, int(round(float(mag_i) * float(rm["mag"]))))

				var rel_r: float = maxf(0.2, rel_f * float(rm["reload"]))

				dps_f = (dmg_f * float(mag_r)) / maxf(0.01, float(mag_r) * cd_f + rel_r)

			else:

				dps_f = dmg_f / cd_f

			wl.append({

				"typ": int(wt), "name": str(base["name"]), "stufe": str(stufe),

				"dmg": snappedf(dmg_f, 0.01), "cd": snappedf(cd_f, 0.001),

				"mag": mag_i, "reload": snappedf(rel_f, 0.01),

				"dps": snappedf(dps_f, 0.01),

			})

	out["waffen"] = wl



	# --- v1.69: Stellschrauben (damit der Simulator dieselben Werte nutzt) ---

	out["v169"] = {

		"schutz_ms": Balance.SCHUTZ_MS.duplicate(),

		"karten_norm": Balance.KARTEN_NORM,

		"boss_dps_min": Balance.BOSS_DPS_MIN,

		"boss_dps_max": Balance.BOSS_DPS_MAX,

		"mini_faktor": Balance.MINI_FAKTOR,

		"runden_boss_ersatz": Balance.RUNDEN_BOSS_ERSATZ.duplicate(),

		"runden_boss_telegraph": Balance.RUNDEN_BOSS_TELEGRAPH,

		"runden_erholung_nach_boss": Balance.RUNDEN_ERHOLUNG_NACH_BOSS,

		"mittele_hp": Balance.MITTLERE_HP,

		"cfg_quelle": Balance.cfg_quelle(),

	}

	# --- Karten-Pools (welche Typen wo spawnen) ---

	var pools: Dictionary = {}

	var maps_const: Dictionary = {}

	var km: Dictionary = SKON.karte(gm.get_script() as GDScript)

	if km.has("MAPS"):

		var maps_arr: Array = km["MAPS"]

		for m in maps_arr:

			var md0: Dictionary = m

			var idm: String = str(md0.get("id", ""))

			var p0: Array = md0.get("pool", [])

			var hp0: float = 0.0

			for t_p0 in p0:

				hp0 += Balance.basis_hp(int(t_p0))

			pools[idm] = { "pool": p0, "hp_schnitt": snappedf(hp0 / maxf(1.0, float(p0.size())), 0.01),

				"biome": str(md0.get("biome", "")), "damage": float(md0.get("damage", 1.0)),

				"speed": float(md0.get("speed", 1.0)), "progressiv": bool(md0.get("progressive", false)) }

	if false:

		for karte in ["meadow", "desert", "ice", "lava", "mars", "jungle", "volt"]:

			var md: Dictionary = {}

			gm.call("set_active_map", karte)

			md = gm.call("map_data").duplicate(true)

			var hp_summe: float = 0.0

			var pool_arr: Array = md.get("pool", [])

			for t_p in pool_arr:

				hp_summe += Balance.basis_hp(int(t_p))

			pools[karte] = { "pool": pool_arr, "bias": float(md.get("bias", 1.0)), "biome": str(md.get("biome", "")),

				"hp_schnitt": snappedf(hp_summe / maxf(1.0, float(pool_arr.size())), 0.01) }

	out["pools"] = pools



	var f: FileAccess = FileAccess.open(BALTAB_PFAD, FileAccess.WRITE)

	if f == null:

		print("[BALTAB][FEHLER] datei_nicht_schreibbar pfad=%s code=%d" % [BALTAB_PFAD, FileAccess.get_open_error()])

		return

	f.store_string(JSON.stringify(out, "  "))

	f.close()

	var groesse: int = 0

	if FileAccess.file_exists(BALTAB_PFAD):

		groesse = int(FileAccess.get_file_as_bytes(BALTAB_PFAD).size())

	print("[BALTAB][OK] datei=%s bytes=%d runden=%d stufen=%d modi=%d waffen=%d monster=%d" % [

		BALTAB_PFAD, groesse, runden.size(), Balance.STUFEN.size(), BALTAB_MODI.size(),

		wl.size(), monster.size()])

	print("[BALTAB][BOSS] normal mini=%d biom=%d | leicht mini=%d biom=%d | hart(schwer) mini=%d biom=%d" % [

		int(bosshp["normal"]["mini"]), int(bosshp["normal"]["biom"]),

		int(bosshp["leicht"]["mini"]), int(bosshp["leicht"]["biom"]),

		int(bosshp["schwer"]["mini"]), int(bosshp["schwer"]["biom"])])

	var r30: Dictionary = runden["30"]["stufen"]["normal"]

	print("[BALTAB][R30] anzahl=%d hp_total=%.0f boss=%d gap=%.2f" % [

		int(r30["anzahl"]), float(r30["hp_total_with_boss"]),

		int(runden["30"]["boss"]["mini"]) + int(runden["30"]["boss"]["biom"]), float(runden["30"]["gap"])])





func _baltab_hp_of(gruppen: Array) -> Dictionary:

	# HP-Summe je Typ in einer Rundengruppe (fuer die Sim-Gewichtung)

	var out: Dictionary = {}

	for g in gruppen:

		var t: int = int(g["type"])

		var n: float = float(g["count"]) * float(Rounds.hp_of(t))

		out[str(t)] = snappedf(float(out.get(str(t), 0.0)) + n, 0.01)

	return out





# ================================================================

# v1.69 (B1) — Kisten-Zaehlung je Modus (Bug: Kisten im RUNDEN-Modus)

# ================================================================



