class_name ChestOverlayPanel
extends RefCounted

# v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht CHEST).
# Muster wie pages/*.gd: Zustand bleibt in der Fassade, jeder Zugriff laeuft ueber `host`.
var host: Node = null

const LootTable = preload("res://scripts/systems/loot_table.gd")

func _on_chest_open(chest_id: String) -> void:
	if host.game_manager == null:
		return
	# v1.57b: Karte UND Knopf loesen denselben Kauf aus (grosse Trefferflaeche).
	# Ein Doppel-Tipp auf dem Handy darf nur EINE Kiste kaufen.
	var jetzt: int = Time.get_ticks_msec()
	if jetzt - host._chest_kauf_ms < 600:
		print("[TOUCH][DOPPEL] tier=%s ignoriert (%.0f ms seit dem letzten Kauf)" % [
			chest_id, float(jetzt - host._chest_kauf_ms)])
		return
	host._chest_kauf_ms = jetzt
	# Flash beim Kauf: kurzer weisser Blitz ueber der Seite
	var fl := ColorRect.new()
	fl.color = Color(1, 1, 1, 0)
	fl.anchor_right = 1.0
	fl.anchor_bottom = 1.0
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.chest_page.add_child(fl)
	var ftw := fl.create_tween()
	ftw.tween_property(fl, "color:a", 0.75, 0.06)
	ftw.tween_property(fl, "color:a", 0.0, 0.22)
	ftw.tween_callback(fl.queue_free)
	var gems_vor: int = int(host.game_manager.gems)
	var res: Dictionary = host.game_manager.call("buy_chest", chest_id)
	print("[SHOP][KAUF] tier=%s abgebucht=%d gems_vorher=%d nachher=%d ok=%s" % [
		chest_id, gems_vor - int(host.game_manager.gems), gems_vor, int(host.game_manager.gems),
		str(bool(res.get("ok", false)))])
	host.refresh_chest_page()
	if not bool(res.get("ok", false)):
		if host.chest_msg != null:
			host.chest_msg.text = "Nicht genug Diamanten für die Kiste"
		# v1.57b: Der kleine Hinweis am Seitenende wird auf dem Handy uebersehen -
		# deshalb zusaetzlich ein deutliches Banner + Log mit den Zahlen.
		host.show_banner("NICHT GENUG DIAMANTEN", Color(1.0, 0.45, 0.35))
		print("[TOUCH][KAUF] tier=%s ok=false grund=zu_wenig_diamanten haben=%d braucht=%d" % [
			chest_id, int(host.game_manager.gems), int(LootTable.chest_cost(chest_id))])
		return
	# v1.52: Standard ist die neue Inszenierung (chest_open_ui); das alte
	# Laufband bleibt per COMIC_CHEST_STYLE=0 erreichbar (Golden-Referenz).
	var stil_env: String = OS.get_environment("COMIC_CHEST_STYLE")
	var neuer_weg: bool = stil_env != "0"
	print("[CHEST][PFAD] oeffnung=%s" % ("chest_open_ui" if neuer_weg else "chest_ui (alt)"))
	var ui = load("res://scripts/ui/chest_open_ui.gd" if neuer_weg else "res://scripts/ui/chest_ui.gd").new()
	ui.setup(host.game_manager)
	host.add_child(ui)
	# Seite ausblenden, sonst scheint der Text durch Titel und Laufband
	if host.chest_page != null:
		host.chest_page.hide()
	if host.start_screen != null:
		host.start_screen.hide()
	ui.call("open", chest_id, res)
	ui.connect("closed", _on_chest_closed)

func _on_chest_closed() -> void:
	# v1.39 B4: eigener Weg (statt Lambda), damit der Diag-Modus denselben
	# Code benutzt und der Shop-Refresh im Log belegt ist.
	if host.chest_page != null:
		host.chest_page.show()
	if host.start_screen != null:
		host.start_screen.show()
	host.refresh_chest_page()
	host.refresh_shop_ui()
	host._sui("CHEST", "geschlossen -> shop refresh (chest_page=%s)" % str(
		host.chest_page != null and host.chest_page.visible))

func _chest_icon_texture(res: Dictionary) -> Texture2D:
	# v1.52: Der Gewinn zeigt SICH SELBST. Vorher fiel fast alles auf das
	# Kisten-Icon zurueck (res hat kein "icon"-Feld) - genau das hat der Nutzer
	# als "statt der Items kommen die Kisten" gesehen.
	var kind := str(res.get("kind", ""))
	var idx := int(res.get("index", -1))
	var tex: Texture2D = null
	match kind:
		"hat":
			tex = TextureManager.get_hat_only_texture(idx)
		"skin":
			tex = TextureManager.get_skin_texture(int(host.game_manager.get("p_color")), idx)
		"color":
			tex = TextureManager.get_skin_texture(idx, int(host.game_manager.get("p_rig")))
		"gold":
			tex = TextureManager.get_texture("slot_gold1")
		"gems":
			tex = TextureManager.get_texture("slot_gem1")
	if tex == null:
		tex = TextureManager.get_texture("chest")
	print("[CHEST][ICON] kind=%s index=%d tex=%s eigenes_item=%s" % [
		kind, idx, "ja" if tex != TextureManager.get_texture("chest") else "kiste_fallback",
		str(kind == "hat" or kind == "skin" or kind == "color")])
	return tex

func _build_chest_overlay() -> void:
	host.chest_overlay = ColorRect.new()
	host.chest_overlay.name = "ChestOverlay"
	host.chest_overlay.color = Color(0.02, 0.03, 0.05, 0.96)
	host.chest_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.chest_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	host.chest_overlay.z_index = 40
	host.add_child(host.chest_overlay)

	# Runde 48: ZWEI Modi im Overlay
	#  - "confirm": neues Fenster mit der Kiste + Bestaetigungs-Button
	#  - "result":  die geoeffnete Kiste mit den Items
	host.chest_overlay.set_meta("mode", "confirm")


	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	# Runde 48: grosses Fenster - der ganze Fokus liegt auf der Kiste
	panel.offset_left = -700.0
	panel.offset_right = 700.0
	# Runde 48: 800px reichen fuer Truhe + zwei Item-Zeilen - vorher
	# waren es 960px mit 250px Leerraum.
	panel.offset_top = -400.0
	panel.offset_bottom = 400.0
	# Runde 40: Comic-Panel mit schwarzer Kontur
	panel.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.06, 0.06, 0.11, 0.97), Color(0.98, 0.80, 0.20), 8, 18))
	host.chest_overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var t := Label.new()
	t.text = "KISTE GEOEFFNET"
	t.label_settings = host._make_label_settings(64, Color(1.0, 0.86, 0.35), 12)
	t.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)

	# Buehne: Kiste (wackelt) + Preis (poppt) am selben Platz
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(1000, 230)
	box.add_child(stage)

	host.chest_box_icon = TextureRect.new()
	host.chest_box_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	host.chest_box_icon.texture = TextureManager.get_texture("chest_gold")
	# Runde 48: per Anker mittig - eine feste Position landete links,
	# weil die Buehne auf die volle Panelbreite gestreckt wird.
	host.chest_box_icon.set_anchors_preset(Control.PRESET_CENTER)
	host.chest_box_icon.offset_left = -140.0
	host.chest_box_icon.offset_right = 140.0
	host.chest_box_icon.offset_top = -140.0
	host.chest_box_icon.offset_bottom = 140.0
	host.chest_box_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	host.chest_box_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.chest_box_icon.pivot_offset = Vector2(140, 140)
	host.chest_box_icon.visible = false
	stage.add_child(host.chest_box_icon)

	host.chest_result_icon = TextureRect.new()
	host.chest_result_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Runde 48: auch dieses Icon per Anker mittig
	host.chest_result_icon.set_anchors_preset(Control.PRESET_CENTER)
	host.chest_result_icon.offset_left = -140.0
	host.chest_result_icon.offset_right = 140.0
	host.chest_result_icon.offset_top = -140.0
	host.chest_result_icon.offset_bottom = 140.0
	host.chest_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	host.chest_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.chest_result_icon.pivot_offset = Vector2(140, 140)
	host.chest_result_icon.visible = false
	stage.add_child(host.chest_result_icon)

	# Runde 48: die Item-Liste bekommt eigene Zeilen (Icon + Text
	# nebeneinander). Vorher lag alles in EINEM Label, sodass sich
	# Text und Icons ueberlagerten.
	# Runde 48: Die Item-Liste ist eine eigene, ZENTRIERTE Box.
	# Jede Item-Zeile ist ein eigenes Panel (Icon + Text nebeneinander).
	host.chest_item_box = VBoxContainer.new()
	host.chest_item_box.name = "ChestItems"
	host.chest_item_box.alignment = BoxContainer.ALIGNMENT_CENTER
	host.chest_item_box.add_theme_constant_override("separation", 12)
	host.chest_item_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	host.chest_item_box.custom_minimum_size = Vector2(1240, 0)
	# Runde 48: die Box zentriert ihre Zeilen - ohne das bleiben sie
	# linksbuendig platziert.
	host.chest_item_box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(host.chest_item_box)

	host.chest_result_label = Label.new()
	host.chest_result_label.label_settings = host._make_label_settings(30, Color(1, 1, 1), 6)
	host.chest_result_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	host.chest_result_label.custom_minimum_size = Vector2(600, 40)
	host.chest_result_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	host.chest_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(host.chest_result_label)

	# Runde 48: Bestaetigungs-Button (oeffnet die Kiste) und
	# Ergebnis-Button (schliesst das Fenster)
	host.chest_confirm_btn = host._make_comic_button("OEFFNEN", Color(0.92, 0.62, 0.12), 34)
	host.chest_confirm_btn.custom_minimum_size = Vector2(520, 100)
	# Runde 48: Buttons zentrieren (sonst spannen sie ueber die ganze Breite)
	host.chest_confirm_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	host.chest_confirm_btn.pressed.connect(host._on_chest_confirm)
	box.add_child(host.chest_confirm_btn)

	host.chest_ok_btn = host._make_comic_button("WEITER", Color(0.20, 0.60, 0.36), 32)
	host.chest_ok_btn.custom_minimum_size = Vector2(440, 96)
	host.chest_ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	host.chest_ok_btn.pressed.connect(_on_chest_ok)
	box.add_child(host.chest_ok_btn)

	# Hinweis-Text fuer den Bestaetigungs-Schritt
	host.chest_confirm_hint = Label.new()
	host.chest_confirm_hint.label_settings = host._make_label_settings(24, Color(0.82, 0.88, 0.94), 5)
	host.chest_confirm_hint.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	host.chest_confirm_hint.text = ""  # v1.80 (B): sinnloser Kommentar entfernt
	host.chest_confirm_hint.custom_minimum_size = Vector2(700, 34)
	host.chest_confirm_hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(host.chest_confirm_hint)

	host.chest_overlay.visible = false

func _play_chest_open_animation(res: Dictionary) -> void:
	# Runde 48: NEUER Ablauf im Stil von Clash Royal / CS:GO.
	#   1) Truhe bebt und waechst (Scale-Punch)
	#   2) Deckel springt nach oben weg
	#   3) Lichtstrahl waechst aus der Truhe
	#   4) Items SPRUDELN in einem Bogen nach oben (Fountain)
	#   5) Items fallen auf IHREN Platz in der Item-Liste
	#   6) Die Item-Zeile erscheint, wenn ihr Item ankommt
	#
	# Wichtig: die fliegenden Items liegen im OVERLAY, nicht in der
	# Buehne - sonst fliegen sie in falsche Koordinaten.
	if host.chest_overlay == null or host.chest_box_icon == null:
		return
	var rar: String = str(res.get("rarity", "common"))
	var ov_pos: Vector2 = host.chest_overlay.get_global_rect().position
	var chest_center: Vector2 = host.chest_box_icon.get_global_rect().get_center() - ov_pos

	# --- Zielpositionen: Mitte der Icon-Kachel jeder Item-Zeile ---
	var targets: Array = []
	for row_v in host.chest_item_rows:
		var row: Control = row_v
		var fr = row.find_child("ItemIconFrame", true, false) as Control
		if fr != null:
			targets.append(fr.get_global_rect().get_center() - ov_pos)
		else:
			targets.append(chest_center)

	# --- 1) Truhe bebt und waechst ---
	var base_scale: Vector2 = host.chest_box_icon.scale
	var shake = host.chest_box_icon.create_tween()
	shake.tween_property(host.chest_box_icon, "scale", Vector2(1.12, 0.90), 0.07)
	shake.tween_property(host.chest_box_icon, "scale", Vector2(0.94, 1.10), 0.07)
	shake.tween_property(host.chest_box_icon, "scale", Vector2(1.08, 0.96), 0.07)
	shake.tween_property(host.chest_box_icon, "scale", Vector2(1.0, 1.0), 0.07)
	shake.tween_callback(func():
		var big = host.chest_box_icon.create_tween()
		big.tween_property(host.chest_box_icon, "scale", Vector2(1.18, 1.18), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		big.tween_property(host.chest_box_icon, "scale", base_scale, 0.10))

	# Runde 48: Die Truhe verblasst, sobald die Items draussen sind.
	# Der Deckel ist eine Kopie, die Truhe selbst verschwindet komplett.
	var fade = host.chest_box_icon.create_tween()
	fade.tween_interval(0.74)
	fade.tween_property(host.chest_box_icon, "scale", Vector2(0.88, 0.88), 0.20)
	fade.tween_property(host.chest_box_icon, "modulate:a", 0.0, 0.22)
	fade.tween_callback(func(): host.chest_box_icon.visible = false)

	# --- 2) Deckel springt nach oben weg ---
	# Runde 48: Der Deckel ist eine exakte Kopie der Truhen-Groesse
	# (gleiche Anker + Offsets) - vorher lag er schief auf der Truhe.
	var lid := TextureRect.new()
	lid.texture = host.chest_box_icon.texture
	lid.set_anchors_preset(Control.PRESET_CENTER)
	lid.offset_left = host.chest_box_icon.offset_left
	lid.offset_right = host.chest_box_icon.offset_right
	lid.offset_top = host.chest_box_icon.offset_top
	lid.offset_bottom = host.chest_box_icon.offset_bottom
	lid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lid.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lid.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lid.pivot_offset = Vector2(140, 140)
	lid.modulate = Color(1, 1, 1, 0.95)
	host.chest_overlay.add_child(lid)
	var ltw := lid.create_tween()
	ltw.set_parallel(true)
	# Der Deckel springt nach oben weg und dreht sich dabei
	ltw.tween_property(lid, "offset_top", lid.offset_top - 250.0, 0.55).set_delay(0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ltw.tween_property(lid, "offset_bottom", lid.offset_bottom - 250.0, 0.55).set_delay(0.34)
	ltw.tween_property(lid, "rotation", 0.55, 0.55).set_delay(0.34)
	ltw.tween_property(lid, "scale", Vector2(0.80, 0.80), 0.55).set_delay(0.34)
	ltw.tween_property(lid, "modulate:a", 0.0, 0.30).set_delay(0.64)
	ltw.chain().tween_callback(lid.queue_free)

	# --- 3) Lichtstrahl aus der Truhe ---
	# Runde 48: Kein Balken-Strahl mehr (der ragte in die Item-Liste).
	# Stattdessen ein weicher Licht-Kreis (Textur) hinter der Truhe.
	# Runde 48: Kein dauerhafter Strahl-Hintergrund. Stattdessen ein
	# kurzer Blitz, der zusammen mit der Truhe wieder verschwindet.
	var flash_box := ColorRect.new()
	flash_box.color = Color(1.0, 0.95, 0.70, 0.0)
	# Runde 48: kleiner Blitz, der NUR nach oben aus der Truhe kommt -
	# vorher ragte der 240er-Balken in die Item-Liste.
	flash_box.size = Vector2(200, 110)
	flash_box.position = chest_center - Vector2(100, 110)
	flash_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.chest_overlay.add_child(flash_box)
	var btw := flash_box.create_tween()
	btw.tween_property(flash_box, "color", Color(1.0, 0.95, 0.70, 0.0), 0.18).set_delay(0.34)
	btw.tween_property(flash_box, "color", Color(1.0, 0.95, 0.70, 0.55), 0.09).set_delay(0.52)
	btw.tween_property(flash_box, "color", Color(1.0, 0.95, 0.70, 0.0), 0.22).set_delay(0.61)
	btw.chain().tween_callback(flash_box.queue_free)

	# --- 4/5) Items sprudeln nach oben und fallen auf ihren Platz ---
	var items: Array = res.get("items", [])
	var count: int = items.size()
	for i in range(count):
		var it: Dictionary = items[i]
		var icon_key: String = str(it.get("icon", "icon_coin"))
		var tex = TextureManager.get_texture(icon_key)
		if tex == null:
			continue
		var fly := TextureRect.new()
		fly.texture = tex
		fly.size = Vector2(110, 110)
		fly.position = chest_center - Vector2(55, 55)
		fly.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fly.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fly.pivot_offset = Vector2(55, 55)
		host.chest_overlay.add_child(fly)

		# Ziel: die Icon-Kachel dieses Items
		var tgt: Vector2 = chest_center
		if i < targets.size():
			tgt = targets[i]
		# Start: leicht seitlich versetzt (sprudelt breit)
		var start_off := Vector2(-70.0 + float(i) * 140.0, 0.0)
		# Bogen-Spitze: hoch ueber der Truhe
		var apex: Vector2 = chest_center + start_off + Vector2(0, -230.0)

		var delay: float = 0.42 + float(i) * 0.13
		var ftw := fly.create_tween()
		ftw.set_parallel(true)
		# Phase 1: hoch springen (Fountain)
		ftw.tween_property(fly, "position", apex, 0.30).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ftw.tween_property(fly, "scale", Vector2(1.35, 1.35), 0.30).set_delay(delay)
		ftw.tween_property(fly, "rotation", 1.2, 0.30).set_delay(delay)
		# Phase 2: auf den Platz fallen
		ftw.tween_property(fly, "position", tgt - Vector2(55, 55), 0.34).set_delay(delay + 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		ftw.tween_property(fly, "scale", Vector2(0.95, 0.95), 0.34).set_delay(delay + 0.30)
		ftw.tween_property(fly, "rotation", 2.4, 0.34).set_delay(delay + 0.30)
		# Phase 3: verschwinden, die Zeile erscheint
		ftw.tween_property(fly, "modulate:a", 0.0, 0.12).set_delay(delay + 0.60)
		ftw.chain().tween_callback(fly.queue_free)
		# Die Item-Zeile wird sichtbar, wenn ihr Item ankommt
		if i < host.chest_item_rows.size():
			var row: Control = host.chest_item_rows[i]
			var rt: Tween = row.create_tween()
			rt.tween_interval(delay + 0.52)
			rt.tween_property(row, "modulate:a", 1.0, 0.16)

	# --- 6) Funken-Ring (Staerke nach Seltenheit) ---
	var spark_count: int = 8
	var spark_col: Color = Color(0.85, 0.85, 0.85)
	var flash: float = 0.0
	if rar == "rare":
		spark_count = 14
		spark_col = Color(0.40, 0.72, 1.0)
	elif rar == "epic":
		spark_count = 22
		spark_col = Color(1.0, 0.72, 0.25)
		flash = 0.35
	for i in range(spark_count):
		var sp := ColorRect.new()
		sp.color = spark_col
		sp.size = Vector2(12, 12)
		sp.position = chest_center - Vector2(6, 6)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.chest_overlay.add_child(sp)
		var ang: float = TAU * float(i) / float(spark_count) + randf() * 0.3
		var dist: float = randf_range(130.0, 250.0)
		var stw := sp.create_tween()
		stw.set_parallel(true)
		stw.tween_property(sp, "position", chest_center + Vector2(cos(ang), sin(ang)) * dist, 0.7).set_delay(0.40)
		stw.tween_property(sp, "modulate:a", 0.0, 0.5).set_delay(0.40)
		stw.tween_property(sp, "scale", Vector2(0.3, 0.3), 0.7).set_delay(0.40)
		stw.chain().tween_callback(sp.queue_free)

	# --- 7) Bildschirm-Blitz bei episch ---
	if flash > 0.0:
		var fl := ColorRect.new()
		fl.set_anchors_preset(Control.PRESET_FULL_RECT)
		fl.color = Color(1.0, 0.92, 0.60, 0.0)
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.chest_overlay.add_child(fl)
		var flt := fl.create_tween()
		flt.tween_property(fl, "color", Color(1.0, 0.92, 0.60, flash), 0.10).set_delay(0.40)
		flt.tween_property(fl, "color", Color(1.0, 0.92, 0.60, 0.0), 0.45).set_delay(0.50)
		flt.chain().tween_callback(fl.queue_free)

func show_chest_result(res: Dictionary) -> void:
	if host.chest_overlay == null:
		_build_chest_overlay()
	var tex := _chest_icon_texture(res)
	var kind := str(res.get("kind", ""))
	var is_new: bool = (kind == "color" or kind == "hat" or kind == "map" or kind == "rig")
	host.chest_result_icon.texture = tex
	# Runde 48: Das grosse Ergebnis-Icon entfaellt - die Item-Liste
	# traegt das Ergebnis. Vorher lag der Herz-Icon ueber der Liste.
	host.chest_result_icon.visible = false
	# Die Truhe ist in der ANIMATION sichtbar und blendet dort aus
	host.chest_box_icon.visible = true
	host.chest_box_icon.modulate.a = 1.0
	# Runde 48: jedes Item bekommt eine EIGENE Zeile (Icon + Text).
	# Vorher stand alles in einem Label und ueberlagerte sich mit den
	# Icons der Animation.
	var item_list: Array = res.get("items", [])
	var txt: String = ""
	# alte Zeilen entfernen
	if host.chest_item_box != null:
		for c in host.chest_item_box.get_children():
			host.chest_item_box.remove_child(c)
			c.queue_free()
	if item_list.size() > 0:
		for g in item_list:
			var gl: String = str(g.get("label", ""))
			var gk: String = str(g.get("kind", ""))
			var gicon: String = str(g.get("icon", ""))
			var gnew: bool = (gk == "color" or gk == "rig" or gk == "hat" or gk == "map")
			var gclean: String = gl
			if gclean.begins_with("NEU!"):
				gclean = gclean.substr(4).strip_edges()
			# Runde 48: JEDE Item-Zeile ist ein eigenes Pixel-Panel.
			# So steht jede Zeile mittig untereinander und Text/Icon
			# ueberlagern sich nicht.
			# Runde 48: Die Zeile schrumpft auf ihren Inhalt und sitzt
			# mittig. Vorher spannte sie 900px und der Inhalt klebte links.
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", host._make_pixel_panel_sb(Color(0.10, 0.12, 0.18, 0.92), Color(0.42, 0.50, 0.64), 4, 8))
			# Runde 48: alle Zeilen gleich breit (760px) und mittig -
			# vorher waren sie unterschiedlich breit und linksbuendig.
			row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			row.custom_minimum_size = Vector2(760, 136)
			var rowbox := HBoxContainer.new()
			rowbox.alignment = BoxContainer.ALIGNMENT_CENTER
			rowbox.add_theme_constant_override("separation", 22)
			row.add_child(rowbox)
			# Icon-Kachel
			var frame := PanelContainer.new()
			frame.name = "ItemIconFrame"
			frame.add_theme_stylebox_override("panel", host._make_pixel_panel_sb(Color(0.16, 0.19, 0.28, 0.95), Color(0.62, 0.72, 0.88), 3, 3))
			frame.custom_minimum_size = Vector2(118, 118)
			frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			rowbox.add_child(frame)
			var ic := TextureRect.new()
			var itex = TextureManager.get_texture(gicon) if gicon != "" else null
			if itex == null:
				itex = TextureManager.get_texture("icon_coin")
			ic.texture = itex
			ic.custom_minimum_size = Vector2(106, 106)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			frame.add_child(ic)
			# Text
			var lbl := Label.new()
			lbl.text = ("NEU!  " if gnew else "") + gclean
			lbl.label_settings = host._make_label_settings(32, Color(1, 1, 1), 6)
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT
			# Runde 48: das Label schrumpft auf seinen Text - vorher
			# erzwang die feste 480px-Breite einen leeren Rand in der
			# Zeile, in dem der Icon allein stand.
			lbl.custom_minimum_size = Vector2(560, 128)
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			rowbox.add_child(lbl)
			host.chest_item_box.add_child(row)
			# Runde 48: Die Zeile startet unsichtbar und wird sichtbar,
			# wenn ihr Item ankommt. KEIN Scale auf der Zeile - sonst
			# waere die Zielposition der fliegenden Items nicht stabil.
			row.modulate.a = 0.0
			host.chest_item_rows.append(row)
		txt = ""
	else:
		txt = ("NEU!  " if is_new else "") + str(res.get("label", ""))
	host.chest_result_label.text = txt
	# Runde 37: Seltenheitsfarbe (grau/blau/lila/gold) statt nur "neu"
	var rcol: Color = Color(1, 1, 1)
	if host.game_manager != null and host.game_manager.has_method("rarity_color"):
		rcol = host.game_manager.call("rarity_color", str(res.get("rarity", "common")))
	host.chest_result_label.add_theme_color_override("font_color", Color(0.62, 1.0, 0.80) if is_new else rcol)
	host.chest_result_icon.modulate = rcol

	# Runde 48: Ergebnis-Modus - Bestaetigungs-Knopf weg, WEITER-Button da
	host.chest_overlay.set_meta("mode", "result")
	for c in host.chest_overlay.find_children("*", "Label", true, false):
		if (c as Label).text == "KISTE VERWENDEN":
			(c as Label).text = "KISTE GEOEFFNET"
	if host.chest_confirm_btn != null:
		host.chest_confirm_btn.visible = false
	if host.chest_ok_btn != null:
		host.chest_ok_btn.visible = true
	if host.chest_confirm_hint != null:
		host.chest_confirm_hint.visible = false
	if host.chest_result_label != null:
		host.chest_result_label.visible = true
	host.chest_overlay.visible = true
	# Runde 43: Kisten-Animation abspielen
	_play_chest_open_animation(res)
	# Runde 38: Flashy-Overglow + Funken-Ring hinter dem Inhalt
	var glow := ColorRect.new()
	glow.name = "ChestGlow"
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.color = Color(1, 0.92, 0.55, 0.0)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.chest_overlay.add_child(glow)
	var gcol: Color = Color(1, 1, 1)
	if host.game_manager != null and host.game_manager.has_method("rarity_color"):
		gcol = host.game_manager.call("rarity_color", str(res.get("rarity", "common")))
	glow.color = Color(gcol.r, gcol.g, gcol.b, 0.0)
	var gtw := glow.create_tween()
	gtw.tween_property(glow, "color", Color(gcol.r, gcol.g, gcol.b, 0.42), 0.18)
	gtw.tween_property(glow, "color", Color(gcol.r, gcol.g, gcol.b, 0.0), 0.55)
	gtw.tween_callback(glow.queue_free)
	# Runde 39: Deckel fliegt weg + Funken + RARE-Punch
	var icon_node: TextureRect = null
	for c in host.chest_overlay.find_children("*", "TextureRect", true, false):
		icon_node = c
		break
	if icon_node != null:
		var lid := TextureRect.new()
		lid.texture = icon_node.texture
		lid.size = icon_node.size
		lid.position = icon_node.position
		lid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lid.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.chest_overlay.add_child(lid)
		var ltw := lid.create_tween()
		ltw.set_parallel(true)
		ltw.tween_property(lid, "position:y", icon_node.position.y - 190.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ltw.tween_property(lid, "rotation", 1.1, 0.75)
		ltw.tween_property(lid, "modulate:a", 0.0, 0.75)
		ltw.chain().tween_callback(lid.queue_free)
		# Funken
		for i in range(10):
			var sp := ColorRect.new()
			sp.color = gcol
			sp.size = Vector2(9, 9)
			sp.position = icon_node.position + icon_node.size * 0.5
			sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			host.chest_overlay.add_child(sp)
			var ang: float = TAU * float(i) / 10.0 + randf() * 0.4
			var dist: float = randf_range(90.0, 190.0)
			var stw := sp.create_tween()
			stw.set_parallel(true)
			stw.tween_property(sp, "position", sp.position + Vector2(cos(ang), sin(ang)) * dist, 0.65)
			stw.tween_property(sp, "modulate:a", 0.0, 0.65)
			stw.chain().tween_callback(sp.queue_free)
	# RARE!-Punch
	var rar: String = str(res.get("rarity", "common"))
	if rar == "rare" or rar == "epic" or rar == "legendary":
		var punch := Label.new()
		punch.text = "RARE!" if rar == "rare" else ("EPIC!!" if rar == "epic" else "LEGENDARY!!!")
		punch.label_settings = host._make_label_settings(64, gcol, 6)
		punch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		punch.position = Vector2(200, 40)
		punch.scale = Vector2(2.4, 2.4)
		host.chest_overlay.add_child(punch)
		var ptw := punch.create_tween()
		ptw.set_parallel(true)
		ptw.tween_property(punch, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ptw.tween_property(punch, "modulate:a", 0.0, 1.0).set_delay(0.5)
		ptw.chain().tween_callback(punch.queue_free)

func _on_chest_ok() -> void:
	# Runde 48: Fenster schliessen und zurueck in den Shop
	if host.chest_overlay != null:
		host.chest_overlay.visible = false
	host.chest_pending_tier = ""
	if host.chest_overlay:
		host.chest_overlay.visible = false
