class_name PauseOverlay
extends RefCounted

# Runde 138: aus ui_manager.gd ausgelagert.
# Zustand bleibt in der Fassade - jeder Zugriff laeuft ueber `host`.
var host: Node = null

const AIM_NAMES := ["AUS", "SCHWACH", "STARK"]
const DIFF_NAMES := ["LEICHT", "NORMAL", "SCHWER", "HARDCORE"]


func show_pause() -> void:
	hide_pause()
	host.pause_overlay = Control.new()
	host.pause_overlay.name = "PauseOverlay"
	host.pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	host.pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(host.pause_overlay)

	var dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.05, 0.78)
	host.pause_overlay.add_child(dim)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.pause_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", host._hud_comic_sb(0.97, COMIC_YELLOW, 8, 30))
	center.add_child(panel)

	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)

	var title = Label.new()
	title.text = "PAUSE"
	title.label_settings = host._make_label_settings(76, Color(1.0, 0.92, 0.55), 14)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var info = Label.new()
	var _dname := "NORMAL"
	if host.game_manager != null and host.game_manager.has_method("diff_data"):
		_dname = str(host.game_manager.diff_data()["name"])
	info.text = "Welle %d   ·   Schwierigkeit: %s   ·   %d Muenzen" % [host.game_manager.wave, _dname, host.game_manager.coins]
	info.label_settings = host._make_label_settings(30, Color(0.85, 0.90, 0.95), 8)
	info.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)

	# v1.70 (C1): Grad-Wahl aus der Pause entfernt - gilt nur vor dem Run.
	print("[SET][GRAD] entfernt=true herkunft=pause grund=nur_vor_dem_start")

	var atitle = Label.new()
	atitle.text = "ZIELHILFE"
	atitle.label_settings = host._make_label_settings(28, Color(0.80, 0.86, 0.92), 8)
	atitle.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(atitle)

	var arow = HBoxContainer.new()
	arow.alignment = BoxContainer.ALIGNMENT_CENTER
	arow.add_theme_constant_override("separation", 10)
	box.add_child(arow)
	host.aim_buttons.clear()
	for i in range(3):
		var ab = host._make_pixel_button(str(AIM_NAMES[i]), Color(0.24, 0.28, 0.38), 24)
		ab.custom_minimum_size = Vector2(210, 62)
		ab.pressed.connect(_on_aim_set.bind(i))
		arow.add_child(ab)
		host.aim_buttons.append(ab)

	var sep = Control.new()
	sep.custom_minimum_size = Vector2(10, 18)
	box.add_child(sep)

	var bcont = host._make_pixel_button("WEITER  (ESC)", Color(0.24, 0.62, 0.36), 32)
	bcont.custom_minimum_size = Vector2(520, 84)
	bcont.pressed.connect(func(): host.game_manager.call("toggle_pause"))
	box.add_child(bcont)

	var brow = HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	box.add_child(brow)

	var brest = host._make_pixel_button("NEUSTART", Color(0.55, 0.42, 0.16), 26)
	brest.custom_minimum_size = Vector2(250, 72)
	brest.pressed.connect(func(): host.game_manager.call("restart_run"))
	brow.add_child(brest)

	var bset = host._make_pixel_button("EINSTELLUNGEN", Color(0.28, 0.36, 0.52), 26)
	bset.custom_minimum_size = Vector2(250, 72)
	bset.pressed.connect(func():
		# v1.42 (P1): NICHT entpausieren - die Einstellungen uebernehmen den
		# pausierten Zustand und geben ihn beim ZURUECK wieder ab.
		host._open_settings_page("pause"))
	brow.add_child(bset)

	var bmenu = host._make_pixel_button("HAUPTMENÜ", Color(0.52, 0.24, 0.24), 26)
	bmenu.custom_minimum_size = Vector2(250, 72)
	bmenu.pressed.connect(func(): host.game_manager.call("quit_to_menu"))
	brow.add_child(bmenu)

	var hint = Label.new()
	hint.text = "Tipp: Feuerknopf gedrückt halten = Dauerfeuer   ·   Q = Trank   ·   E = Bombe"
	hint.label_settings = host._make_label_settings(24, Color(0.72, 0.78, 0.85), 6)
	hint.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)

	refresh_difficulty_ui()
	refresh_aim_ui()


func hide_pause() -> void:
	if host.pause_overlay != null and is_instance_valid(host.pause_overlay):
		host.pause_overlay.queue_free()
	host.pause_overlay = null


func _on_difficulty_set(i: int) -> void:
	host.game_manager.call("set_difficulty", i)
	refresh_difficulty_ui()


func _on_aim_set(i: int) -> void:
	host.game_manager.call("set_aim_assist", i)
	refresh_aim_ui()


func refresh_difficulty_ui() -> void:
	for i in range(host.diff_buttons.size()):
		var b = host.diff_buttons[i]
		if not is_instance_valid(b):
			continue
		b.modulate = Color(1.35, 1.35, 1.35, 1.0) if i == host.game_manager.difficulty else Color(0.72, 0.74, 0.80, 1.0)
	_sync_setting_rows()


func refresh_aim_ui() -> void:
	for i in range(host.aim_buttons.size()):
		var b = host.aim_buttons[i]
		if not is_instance_valid(b):
			continue
		b.modulate = Color(1.35, 1.35, 1.35, 1.0) if i == host.game_manager.aim_assist else Color(0.72, 0.74, 0.80, 1.0)
	_sync_setting_rows()


func _sync_setting_rows() -> void:
	if host.settings_diff_buttons.size() > 0:
		for i in range(host.settings_diff_buttons.size()):
			var b = host.settings_diff_buttons[i]
			if is_instance_valid(b):
				b.modulate = Color(1.35, 1.35, 1.35, 1.0) if i == host.game_manager.difficulty else Color(0.72, 0.74, 0.80, 1.0)
	if host.settings_aim_buttons.size() > 0:
		for i in range(host.settings_aim_buttons.size()):
			var b = host.settings_aim_buttons[i]
			if is_instance_valid(b):
				b.modulate = Color(1.35, 1.35, 1.35, 1.0) if i == host.game_manager.aim_assist else Color(0.72, 0.74, 0.80, 1.0)


func show_tip(text: String) -> void:
	var l := Label.new()
	l.name = "TipLabel"
	l.anchor_left = 0.0
	l.anchor_right = 1.0
	l.anchor_top = 1.0
	l.anchor_bottom = 1.0
	l.offset_top = -150.0
	l.offset_bottom = -104.0
	l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.70))
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	l.add_theme_constant_override("outline_size", 10)
	l.text = text
	l.process_mode = Node.PROCESS_MODE_ALWAYS
	# alten Tipp entfernen
	for c in host.get_children():
		if c is Label and c.name == "TipLabel":
			c.queue_free()
	host.add_child(l)
	var tw = host.create_tween()
	tw.tween_interval(5.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)

# Konstanten aus der Fassade (ui_manager.gd)
const COMIC_YELLOW := Color(0.99, 0.80, 0.22)


# ============ v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht PAUSE) ===========
func _build_confirm_page() -> void:
	# Runde 40: Zwischenfenster - man sieht Modus, Karte und ALLE Items,
	# die im naechsten Spiel angewendet werden, und bestaetigt erst dann.
	host.confirm_page = host._make_page("RUN-UEBERSICHT")
	host.confirm_box = host._page_box(host.confirm_page)
	host.confirm_page.visible = false

func show_confirm_page() -> void:
	# Runde 40: Seite mit dem aktuellen Run-Setup fuellen
	if host.confirm_page == null:
		return
	# erst die anderen Seiten schliessen, dann diese oeffnen
	if host.char_page:
		host.char_page.hide()
	if host.settings_page:
		host.settings_page.hide()
	if host.shop_page:
		host.shop_page.hide()
	if host.maps_page:
		host.maps_page.hide()
	if host.collection_page:
		host.collection_page.hide()
	if host.challenge_page:
		host.challenge_page.hide()
	# Runde 49: Die Waffen-Stats-Seite ist auch eine Unterseite
	if host.stats_page:
		host.stats_page.hide()
	if host.level_page:
		host.level_page.hide()
	_confirm_refresh()
	host.confirm_page.visible = true
	host.start_screen.show()
	if host.hud:
		host.hud.hide()
	if host.death_screen:
		host.death_screen.hide()
	if host.lan_panel:
		host.lan_panel.hide()

func _confirm_refresh() -> void:
	if host.confirm_box == null or host.game_manager == null:
		return
	for c in host.confirm_box.get_children():
		if c.get_index() > 0:
			host.confirm_box.remove_child(c)
			c.queue_free()
	# Modus + Karte
	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.08, 0.10, 0.16, 0.9), Color(0.36, 0.78, 0.92), 5, 14))
	host.confirm_box.add_child(head)
	var hcol := VBoxContainer.new()
	hcol.add_theme_constant_override("separation", 6)
	head.add_child(hcol)
	var mode_txt: String = "RUNDEN-MODUS" if int(host.game_manager.game_mode) == 2 else "ENDLOS-MODUS"
	var h1 := Label.new()
	h1.text = mode_txt + "     ·     KARTE: " + str(host.game_manager.map_data().get("name", "ERDE")).to_upper()
	h1.label_settings = host._make_label_settings(34, Color(1.0, 0.88, 0.36), 8)
	h1.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	hcol.add_child(h1)
	var h2 := Label.new()
	h2.text = "DEIN HELD FUER DIESEN RUN"
	h2.label_settings = host._make_label_settings(24, Color(0.72, 0.86, 0.96), 5)
	h2.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	hcol.add_child(h2)
	var items: Array = []
	# Ausgeruesteter Held
	var pcol: int = int(host.game_manager.p_color)
	var phat: int = int(host.game_manager.p_hat)
	var prig: int = int(host.game_manager.p_rig)
	var hero_txt: String = Loc.fmt("HELD: %s", [str(host.game_manager.p_name)])
	if prig > 0:
		hero_txt += "  ·  " + Loc.t("SKIN: ") + Loc.t(str(TextureManager.RIG_NAMES[clampi(prig, 0, 5)]))
	else:
		hero_txt += "  ·  " + Loc.t("FARBE: ") + Loc.t(str(TextureManager.COLOR_NAMES[pcol])) + "  ·  " + Loc.t("HUT: ") + Loc.t(str(TextureManager.HAT_NAMES[phat]))
	items.append(hero_txt)
	# Gekaufte Karten-Inhalte dieser Session (Skins/Farben/Huete sind dauerhaft)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 10)
	host.confirm_box.add_child(grid)
	if items.is_empty():
		var none_l := Label.new()
		none_l.text = ""  # v1.80 (B): sinnloser Kommentar entfernt
		none_l.label_settings = host._make_label_settings(26, Color(0.80, 0.84, 0.88), 5)
		none_l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(none_l)
	for it in items:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.14, 0.16, 0.22, 0.95), Color(0.98, 0.80, 0.20), 4, 10))
		grid.add_child(card)
		var l := Label.new()
		l.text = str(it)
		l.label_settings = host._make_label_settings(26, Color(1, 1, 1), 5)
		l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(l)
	# Knoepfe
	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 20)
	host.confirm_box.add_child(brow)
	# v1.43 (B29): Auf breiten Displays (2400x1080) lief der Kopf-Panel ueber die
	# volle Breite und der HELD-Chip klebte am linken Rand. Jetzt zentrieren
	# sich alle Bloecke auf ihre Mindestbreite.
	for c in host.confirm_box.get_children():
		if c is Control and (c as Control).get_index() > 0:
			(c as Control).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var back = host._make_comic_button("ZURUECK", Color(0.30, 0.36, 0.52), 30)
	back.custom_minimum_size = Vector2(300, 88)
	back.pressed.connect(func():
		host.confirm_page.visible = false
		host.show_start_screen())
	brow.add_child(back)
	var go = host._make_comic_button("LOS GEHT'S!", Color(0.16, 0.62, 0.34), 34)
	go.custom_minimum_size = Vector2(420, 88)
	go.pressed.connect(func():
		host.confirm_page.visible = false
		if host.game_manager:
			host.game_manager.call("start_game_deferred"))
	brow.add_child(go)

func _open_settings_page(origin: String = "") -> void:
	# v1.42 (P1): Die Einstellungen merken sich ihren Aufrufer. Aus der Pause
	# darf die Startseite NICHT aufgehen (sie lag vorher hinter den Einstellungen
	# und der Run galt als verlassen).
	if host.settings_page == null:
		return
	var org: String = origin
	if org == "":
		org = "pause" if host.pause_overlay != null else "menu"
	host.settings_origin = org
	# v1.91 (B188-19): Pause-Overlay IMMER schliessen, egal woher die Settings
	# geoeffnet werden - sonst liegt es ueber bzw. neben dem Einstellungsfenster.
	if host.pause_overlay != null:
		host.hide_pause()
	if org == "pause":
		# Pause-Overlay weg, Spiel bleibt pausiert, Startseite bleibt verborgen
		host.hide_pause()
		if host.game_manager != null:
			host.game_manager.paused = true
		host.get_tree().paused = true
		if host.start_screen:
			host.start_screen.hide()
	elif org == "run":
		# Gear im HUD: Spiel anhalten, Einstellungen zeigen
		if host.game_manager != null and host.game_manager.current_state == 1 and not host.game_manager.paused:
			host.game_manager.paused = true
			host.get_tree().paused = true
		if host.start_screen:
			host.start_screen.hide()
	else:
		host._close_pages()
	host._gear_sichtbar(false, "settings_page")
	host.settings_page.show()
	host.settings_page.z_index = 400   # v1.91: sicher ueber dem Pause-Overlay (z=0)
	# Runde 48: die Einstellungs-Seite nach oben in die Zeichenreihenfolge
	# holen, damit sie ueber den anderen Seiten liegt.
	if host.settings_page.get_parent() != null:
		var par = host.settings_page.get_parent()
		par.move_child(host.settings_page, par.get_child_count() - 1)
	host.refresh_settings_ui()
	# v1.46 (I1-I3): Pause-Aufruf ohne Schwierigkeit/Biom, Menue mit.
	host._set_p().apply_origin(org)
	var ss_vis: bool = host.start_screen.visible if host.start_screen != null else false
	print("[MENU][SETTINGS] origin=%s start_screen_sichtbar=%s pause_offen=%s paused=%s" % [
		org, str(ss_vis), str(host.pause_overlay != null), str(host.get_tree().paused)])

	# v1.43 (S1.1/S2.1): Layout-Beleg - Inhalt, Scroll, fester Fuss, Ueberlauf
	var li: Dictionary = host._set_p().layout_info()
	var vp: Vector2 = host.get_viewport().get_visible_rect().size
	var inhalt: Vector2 = li.get("inhalt", Vector2.ZERO)
	var fy: float = float(li.get("footer_y", 0.0))
	var fh: float = float(li.get("footer_h", 0.0))
	var max_rechts: float = 0.0
	if host.settings_page != null:
		for c in host.settings_page.find_children("*", "Control", true, false):
			var cc := c as Control
			if cc.is_visible_in_tree():
				max_rechts = maxf(max_rechts, cc.get_global_rect().end.x)
	print("[LAYOUT] einstellungen inhalt=(%.0f,%.0f) canvas=(%.0f,%.0f) scroll=%s knopf_fuss=%s knopf_y=%.0f knopf_h=%.0f ueberlauf=%s fehlt_unten=%.0f max_rechts=%.0f" % [
		inhalt.x, inhalt.y, vp.x, vp.y, str(bool(li.get("scroll", false))),
		str(bool(li.get("footer", false))), fy, fh,
		str(fy + fh > vp.y + 0.5), maxf(0.0, fy + fh - vp.y), max_rechts])
	if ss_vis and org == "pause":
		printerr("[MENU][SETTINGS] FEHLER: Startseite sichtbar aus der Pause")

func _close_settings_page() -> void:
	# v1.42 (P1.3): ZURUECK kehrt zum Aufrufer zurueck.
	var org: String = host.settings_origin
	if host.settings_page:
		host.settings_page.hide()
	host.settings_origin = "menu"
	if org == "pause":
		# Pause-Overlay wieder aufbauen, Spiel bleibt pausiert
		if host.game_manager != null:
			host.game_manager.paused = true
		host.get_tree().paused = true
		host.show_pause()
		print("[MENU][SETTINGS] zurueck=pause pause_offen=%s paused=%s" % [
			str(host.pause_overlay != null), str(host.get_tree().paused)])
		return
	if org == "run":
		if host.game_manager != null:
			host.game_manager.paused = false
		host.get_tree().paused = false
		print("[MENU][SETTINGS] zurueck=run paused=false")
		return
	host._close_pages()
	print("[MENU][SETTINGS] zurueck=menu")

func set_quality_label(name: String) -> void:
	if host.quality_info_label:
		host.quality_info_label.set_meta("tier_name", name)
	host.refresh_settings_ui()

func _on_difficulty_pressed() -> void:
	# v1.70 (C2): Der Grad wird NUR hier (Startseite, vor dem Run) gewaehlt -
	# fuer BEIDE Modi. ENDLOS hat vier Stufen, RUNDEN drei.
	if host.game_manager == null:
		return
	if int(host.game_manager.game_mode) == 2:
		var order: Array = Rounds.DIFFICULTY_STUFEN
		var i: int = order.find("schwer" if host.game_manager.round_difficulty == "hart" else str(host.game_manager.round_difficulty))
		if i < 0:
			i = 1
		host.game_manager.call("set_round_difficulty", str(order[(i + 1) % order.size()]))
		print("[MENU][GRAD] modus=runden stufe=%s naechster_run=runden" % str(host.game_manager.round_difficulty))
	else:
		var idx: int = (int(host.game_manager.difficulty) + 1) % DIFF_NAMES.size()
		host.game_manager.call("set_difficulty", idx)
		print("[MENU][GRAD] modus=endlos stufe=%s naechster_run=endlos" % str(Balance.stufe_von_index(idx)))
	refresh_difficulty_label()

func refresh_difficulty_label() -> void:
	if host.diff_btn == null or host.game_manager == null:
		return
	# v1.70 (C2): Der Knopf gilt fuer BEIDE Modi und ist immer bedienbar -
	# ENDLOS waehlt die Balance-Stufe, RUNDEN den Runden-Grad.
	var im_runden: bool = int(host.game_manager.game_mode) == 2
	host.diff_btn.visible = true
	host.diff_btn.disabled = false
	if im_runden:
		var d: Dictionary = Rounds.DIFFICULTY.get(str(host.game_manager.round_difficulty), {})
		host.diff_btn.text = Loc.fmt("GRAD: %s", [Loc.t(str(d.get("name", "NORMAL")))])
	else:
		# v1.71 (A1): der Knopf ging an Loc vorbei - in englischer Oberflaeche
		# stand "GRAD: SCHWER". Übersetzt über dieselbe Kette wie RUNDEN.
		var st: String = Balance.stufe_von_index(int(host.game_manager.difficulty))
		host.diff_btn.text = Loc.fmt("GRAD: %s", [Loc.t(str(st).to_upper())])
	print("[MENU][GRAD] modus=%d text=\"%s\" waehlbar=true quelle=startseite" % [
		int(host.game_manager.game_mode), host.diff_btn.text])
