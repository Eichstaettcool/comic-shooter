class_name ShopPanelScript
extends RefCounted

# v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht SHOP).
# Muster wie pages/*.gd: Zustand bleibt in der Fassade, jeder Zugriff laeuft ueber `host`.
var host: Node = null

func open_rounds_shop() -> void:
	# Overlay des Wellen-Shops (pausiert den Baum ueber game_manager)
	if host.game_manager == null:
		return
	if host.wave_shop != null and is_instance_valid(host.wave_shop):
		host.wave_shop.queue_free()
	host.wave_shop = load("res://scripts/ui/overlays/wave_shop.gd").new()
	host.add_child(host.wave_shop)
	host.wave_shop.call("open", host.game_manager)
	print("[WSHOP][UI] offen=true")

func shop_price_mult() -> float:
	# Runde 33: Preise skalieren mit der Karte (Mars/Jungel geben mehr Gold)
	if host.game_manager != null and host.game_manager.has_method("shop_price_mult"):
		return float(host.game_manager.call("shop_price_mult"))
	return 1.0

func _open_slot_ui() -> void:
	var ui = load("res://scripts/slot_ui.gd").new()
	ui.setup(host.game_manager)
	host.add_child(ui)
	if host.chest_page != null:
		host.chest_page.hide()
	if host.start_screen != null:
		host.start_screen.hide()
	ui.call("open")
	ui.connect("closed", func():
		if host.chest_page != null:
			host.chest_page.show()
		if host.start_screen != null:
			host.start_screen.show()
		host.refresh_chest_page())
	print("[SLOT][UI] Seite geoeffnet")

func show_challenge_result(id: String, stufe: String, gewonnen: bool, gems: int,
		fortschritt: int, runden_max: int, grund: String) -> void:
	# C14: Ergebnis-Fenster am Run-Ende. Bleibt stehen, bis WEITER gedrueckt wird
	# (Prozess laeuft weiter, damit der Knopf auch bei pausiertem Spiel wirkt).
	if host.chal_result != null and is_instance_valid(host.chal_result):
		host.chal_result.queue_free()
	host.chal_result = Control.new()
	host.chal_result.name = "ChalResult"
	host.chal_result.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.chal_result.z_index = 120
	host.chal_result.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(host.chal_result)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.06, 0.82)
	host.chal_result.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(900, 0)
	panel.offset_left = -450
	panel.offset_right = 450
	panel.offset_top = -260
	panel.offset_bottom = 260
	var rand_col := Color(0.30, 0.78, 0.45) if gewonnen else Color(0.95, 0.45, 0.35)
	panel.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.09, 0.10, 0.16, 0.99), rand_col, 7, 26))
	host.chal_result.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)

	var titel := Label.new()
	titel.text = "CHALLENGE GESCHAFFT!" if gewonnen else "CHALLENGE VERFEHLT"
	titel.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	titel.label_settings = host._make_label_settings(58, rand_col, 12)
	col.add_child(titel)

	var def: Dictionary = host.game_manager.call("chal_defs").filter(func(d): return str(d["id"]) == id)[0]
	var name_lbl := Label.new()
	name_lbl.text = str(def.get("name", id))
	name_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.label_settings = host._make_label_settings(36, Color(1.0, 0.90, 0.45), 8)
	col.add_child(name_lbl)

	var stufe_lbl := Label.new()
	stufe_lbl.text = "STUFE %s  ·  %d/%d RUNDEN" % [str(stufe).to_upper(), fortschritt, runden_max]
	stufe_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	stufe_lbl.label_settings = host._make_label_settings(26, Color(0.86, 0.92, 0.98), 4)
	col.add_child(stufe_lbl)

	var reward := Label.new()
	reward.text = ("BELOHNUNG: +%d DIAMANTEN  ·  auf der Karte abholen" % gems) if gewonnen else ("GRUND: %s  ·  Fortschritt bleibt erhalten" % grund)
	reward.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	reward.label_settings = host._make_label_settings(24, Color(0.55, 1.0, 0.70) if gewonnen else Color(0.95, 0.72, 0.60), 4)
	col.add_child(reward)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(btn_row)
	var weiter: Button = host._make_pixel_button("WEITER", Color(0.98, 0.80, 0.20), 34)
	weiter.name = "ChalResultWeiter"
	weiter.custom_minimum_size = Vector2(360, 78)
	weiter.pressed.connect(_close_challenge_result)
	btn_row.add_child(weiter)
	print("[CHAL][BANNER] id=%s gewonnen=%s gems=%d grund=%s" % [id, str(gewonnen), gems, grund])

func _close_challenge_result() -> void:
	host.hide_challenge_hud()
	if host.chal_result != null and is_instance_valid(host.chal_result):
		host.chal_result.queue_free()
		host.chal_result = null
	if host.game_manager != null:
		host.game_manager.call("quit_to_menu")

func _open_wheel_ui() -> void:
	# v1.45 (Z7): zweiter Automat - eigenes Overlay, gleiche Rueckkehr wie die Walze.
	var ui = load("res://scripts/ui/wheel_ui.gd").new()
	ui.setup(host.game_manager)
	host.add_child(ui)
	if host.chest_page != null:
		host.chest_page.hide()
	if host.start_screen != null:
		host.start_screen.hide()
	ui.call("open")
	ui.connect("closed", func():
		if host.chest_page != null:
			host.chest_page.show()
		if host.start_screen != null:
			host.start_screen.show()
		host.refresh_chest_page())
	print("[WHEEL][UI] Seite geoeffnet quelle=shop")

func refresh_shop_ui() -> void:
	if host.game_manager == null or host.shop_page == null:
		return
	var l = host.shop_gold_chip.get_meta("label")
	if l:
		l.text = "GOLD: %d" % host.game_manager.gold
	for i in range(host.chest_cards.size()):
		var c: Dictionary = host.chest_cards[i]
		var b: Button = c["btn"]
		b.disabled = host.game_manager.gold < int(c["price"])
