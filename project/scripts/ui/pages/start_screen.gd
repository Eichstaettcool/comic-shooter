class_name StartScreenPanel
extends RefCounted

# v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht START).
# Muster wie pages/*.gd: Zustand bleibt in der Fassade, jeder Zugriff laeuft ueber `host`.
var host: Node = null

const SKON = preload("res://scripts/core/script_konstanten.gd")  # v1.88 (A3): Konstanten ueber die Script-Kette lesen

func _make_nav_tile(icon_key: String, text: String, fill: Color, cb: Callable) -> Control:
	# Runde 48: Kachel mit Icon + Text, die KLICKBAR ist.
	#
	# Warum nicht einfach Button+Icon: bei 196px Breite passten Icon
	# (96px) und Text nicht nebeneinander - Godot presste das Icon auf 0
	# und die Kachel sah leer aus.
	#
	# Aufbau: Control
	#   |- VBox (mouse_filter IGNORE): TextureRect(Icon) + Label(Text)
	#   |- Button (flat, leere Stylebox, full rect) - LETZTES Kind,
	#      also obenauf und faengt die Klicks.
	var tile := Control.new()
	# v1.39 M4: benannte Kachel, damit der Diag-Modus den echten Klickweg
	# (Menue -> Kachel) reproduzieren kann - ohne Namenssuche im Baum.
	tile.name = "NavTile_%s" % icon_key
	tile.custom_minimum_size = Vector2(196, 196)
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# v1.46 (A1): Kachel-Beschriftung als Beleg ausgeben - nach der Umbenennung
	# "AUFGABEN -> CHALLENGES" muss die Zeile den neuen Text tragen.
	if icon_key == "chal":
		print("[UI][NAV] kachel=%s" % text)

	# --- Rahmen (Farbe der Kachel) ---
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 0.0
	frame.offset_right = 0.0
	frame.offset_top = 0.0
	frame.offset_bottom = 0.0
	frame.add_theme_stylebox_override("panel", host._make_pixel_panel_sb(fill, Color(0.06, 0.05, 0.10), 5, 8))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(frame)

	# --- Icon + Text ---
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 8.0
	col.offset_right = -8.0
	col.offset_top = 10.0
	col.offset_bottom = -10.0
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(col)

	var ic := TextureRect.new()
	ic.name = "NavIcon"
	# Runde 48: der Icon-Key braucht den "nav_"-Prefix - vorher wurde
	# "lan" gesucht statt "nav_lan" und das Icon blieb leer.
	var full_key: String = icon_key if icon_key.begins_with("nav_") else "nav_" + icon_key
	ic.texture = TextureManager.get_texture(full_key)
	ic.set_meta("icon_key", full_key)
	ic.custom_minimum_size = Vector2(0, 104)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	col.add_child(ic)

	var lbl := Label.new()
	lbl.text = text
	lbl.label_settings = host._make_label_settings(20, Color(1, 1, 1), 6)
	lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(lbl)

	# --- Klick-Button (LETZTES Kind = liegt obenauf) ---
	var hit := Button.new()
	hit.name = "NavHit_%s" % icon_key
	hit.tooltip_text = text
	hit.flat = true
	hit.set_anchors_preset(Control.PRESET_FULL_RECT)
	hit.offset_left = 0.0
	hit.offset_right = 0.0
	hit.offset_top = 0.0
	hit.offset_bottom = 0.0
	hit.focus_mode = Control.FOCUS_NONE
	hit.mouse_filter = Control.MOUSE_FILTER_STOP
	hit.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	hit.pressed.connect(cb)
	tile.add_child(hit)
	return tile

func _create_start_screen():
	host.start_screen = Control.new()
	host.start_screen.name = "StartScreen"
	host.start_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.start_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(host.start_screen)

	# Runde 40: Comic-Hintergrund - Farbverlauf + Strahlenburst + Halbton
	var grad := Gradient.new()
	grad.set_color(0, Color(0.16, 0.13, 0.30))
	grad.set_color(1, Color(0.10, 0.20, 0.30))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 8
	gt.height = 8
	var bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = gt
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	host.start_screen.add_child(bg)

	# Runde 40: Strahlenburst (Comic-Sonnensstrahlen) hinter allem
	var burst := TextureRect.new()
	burst.name = "ComicBurst"
	burst.texture = host._make_burst_texture(512)
	burst.set_anchors_preset(Control.PRESET_FULL_RECT)
	burst.stretch_mode = TextureRect.STRETCH_SCALE
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	burst.modulate = Color(1.0, 0.95, 0.75, 0.85)
	host.start_screen.add_child(burst)
	var bspin := burst.create_tween()
	bspin.set_loops()
	bspin.tween_property(burst, "rotation", 0.12, 22.0).from(-0.12)
	bspin.tween_property(burst, "rotation", -0.12, 22.0)

	# Runde 40: Halbton-Punktraster (Ben-Day-Dots) ueber dem Verlauf
	var dots := TextureRect.new()
	dots.name = "Halftone"
	dots.texture = host._make_halftone_texture(64)
	dots.set_anchors_preset(Control.PRESET_FULL_RECT)
	dots.stretch_mode = TextureRect.STRETCH_TILE
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dots.modulate = Color(1, 1, 1, 0.75)
	host.start_screen.add_child(dots)

	# Runde 40: Comic-Baender oben/unten (schwarz + Akzent)
	for top_edge in [true, false]:
		var band = TextureRect.new()
		band.anchor_left = 0.0
		band.anchor_right = 1.0
		if top_edge:
			band.anchor_top = 0.0
			band.anchor_bottom = 0.0
			band.offset_top = 0.0
			band.offset_bottom = 14.0
		else:
			band.anchor_top = 1.0
			band.anchor_bottom = 1.0
			band.offset_top = -14.0
			band.offset_bottom = 0.0
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.start_screen.add_child(band)
		var band_bg := ColorRect.new()
		band_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		if top_edge:
			band_bg.anchor_top = 0.0
			band_bg.anchor_bottom = 0.0
			band_bg.offset_top = 0.0
			band_bg.offset_bottom = 14.0
		else:
			band_bg.anchor_top = 1.0
			band_bg.anchor_bottom = 1.0
			band_bg.offset_top = -14.0
			band_bg.offset_bottom = 0.0
		band_bg.color = Color(0.05, 0.04, 0.09)
		band_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.start_screen.add_child(band_bg)

	# Runde 40: Inhalt in eine SCALE-Gruppe, damit auf kleinen Hoeken nichts
	# abgeschnitten wird (der Bug: untere Knöpfe lagen unter dem Bildrand)
	# Runde 43: Der Startseiten-Content wird in eine Designflaeche gesetzt und
	# danach in den Viewport SKALIERT. Der Faktor wird aus der GEMESSENEN
	# Inhaltshoehe berechnet, damit unten nichts ueber den Rand ragt.
	var scale_wrap := Control.new()
	scale_wrap.name = "StartScale"
	scale_wrap.custom_minimum_size = Vector2(1240, 830)
	scale_wrap.size = Vector2(1240, 830)
	scale_wrap.pivot_offset = Vector2(0, 0)
	scale_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.start_screen.add_child(scale_wrap)

	# Runde 40: Comic-Panel als Rahmen um den ganzen Inhalt
	var frame := PanelContainer.new()
	frame.name = "StartFrame"
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.05, 0.05, 0.10, 0.74), Color(0.98, 0.80, 0.20), 6))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scale_wrap.add_child(frame)

	# Inhalt (IGNORE: schluckt keine Klicks -> Zahnrad bleibt bedienbar)
	var box = VBoxContainer.new()
	box.name = "StartBox"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(box)

	var title = Label.new()
	title.name = "TitleLabel"
	title.text = "COMIC SHOOTER"
	title.label_settings = host._make_label_settings(96, Color(1.0, 0.86, 0.12), 14)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	title.rotation = -0.03
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title)
	var bounce := title.create_tween()
	bounce.set_loops()
	bounce.tween_property(title, "rotation", -0.03, 0.0)
	bounce.tween_property(title, "rotation", 0.03, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bounce.tween_property(title, "rotation", -0.03, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Versionsanzeige - damit man am Geraet sofort sieht, welcher Build laeuft
	var ver := Label.new()
	# B5: EINE Quelle fuer Menue, Log und Export (game_manager.APP_VERSION).
	# Hier laeuft das ueber die Konstanten-Map des Scripts, weil game_manager
	# beim Bau des Startbildschirms noch nicht zugewiesen ist.
	var _gsc := load("res://scripts/game_manager.gd")
	var _vname := str(SKON.hol(_gsc, "APP_VERSION", "?"))
	var _vbuild := int(SKON.hol(_gsc, "APP_BUILD", 0))
	ver.text = "v%s  ·  Build %d" % [_vname, _vbuild]
	ver.set_meta("loc_fmt", true)   # v1.41 (F5): Versionszeile bleibt so
	ver.label_settings = host._make_label_settings(20, Color(0.75, 0.80, 0.86), 3)
	ver.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	ver.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_child(ver)
	# Geheim: 7x tippen schaltet das Debug-Fenster frei
	ver.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			ver.set_meta("taps", int(ver.get_meta("taps", 0)) + 1)
			var n: int = int(ver.get_meta("taps"))
			print("[DEBUG] Tap %d/7" % n)
			if n >= 7:
				ver.set_meta("taps", 0)
				host.game_manager.call("debug_toggle"))
	print("[BUILD] Versionsanzeige v%s aktiv (Build %d)" % [_vname, _vbuild])

	# Held + Name
	var hero_row = HBoxContainer.new()
	hero_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_row.add_theme_constant_override("separation", 20)
	box.add_child(hero_row)

	host.main_hero_img = TextureRect.new()
	host.main_hero_img.name = "MainHero"
	# v1.81 (A1): 128 = 2x der 64-px-Figurentextur und NEAREST - vorher 116 px
	# ohne Filter, dadurch hat die Engine bilinear hochgerechnet (verschwommen).
	host.main_hero_img.custom_minimum_size = Vector2(128, 128)
	host.main_hero_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	host.main_hero_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.main_hero_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero_row.add_child(host.main_hero_img)

	var hero_info = VBoxContainer.new()
	hero_info.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_info.add_theme_constant_override("separation", 2)
	hero_row.add_child(hero_info)

	host.main_name_chip = Label.new()
	host.main_name_chip.name = "MainNameChip"
	host.main_name_chip.label_settings = host._make_label_settings(44, Color(1, 1, 1), 8)
	host.main_name_chip.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT
	hero_info.add_child(host.main_name_chip)

	var main_sub = Label.new()
	main_sub.text = "Top-Down Monster Shooter"
	main_sub.label_settings = host._make_label_settings(22, Color(0.85, 0.91, 0.86), 5)
	hero_info.add_child(main_sub)

	# Monster-Parade
	var monsters = HBoxContainer.new()
	monsters.alignment = BoxContainer.ALIGNMENT_CENTER
	monsters.add_theme_constant_override("separation", 18)
	for key in ["monster_green", "monster_red", "monster_blue", "monster_purple", "monster_yellow", "monster_pink", "monster_orange", "monster_burrower", "monster_golem", "monster_pyro"]:
		var mr = TextureRect.new()
		mr.texture = TextureManager.get_texture(key)
		mr.custom_minimum_size = Vector2(54, 54)
		mr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		monsters.add_child(mr)
	box.add_child(monsters)

	# SPIELEN
	# Runde 40: Comic-Mitte - Karte, Held und Statistik als drei Karten
	var mid_row := HBoxContainer.new()
	mid_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_row.add_theme_constant_override("separation", 16)
	box.add_child(mid_row)

	# Karte der aktiven Welt
	var map_card := PanelContainer.new()
	# v1.78 (E): Vorschaukarten deutlich groesser (Konzept scratch/vorschau_layout.md,
	# Stufe S): 176x168 -> 360x320, Bild 150 -> 300. Vorher wirkte das Fenster leer.
	map_card.custom_minimum_size = Vector2(360, 320)
	map_card.add_theme_stylebox_override("panel", host._make_pixel_panel_sb(Color(0.08, 0.10, 0.16, 0.90), Color(0.36, 0.78, 0.92), 5, 10))
	mid_row.add_child(map_card)
	var map_col := VBoxContainer.new()
	map_col.alignment = BoxContainer.ALIGNMENT_CENTER
	map_col.add_theme_constant_override("separation", 4)
	map_card.add_child(map_col)
	var mapic := TextureRect.new()
	mapic.name = "MapPreview"
	if host.game_manager != null:
		var mkey: String = str(host.game_manager.map_data().get("icon", "map_meadow"))
		var mtex = TextureManager.get_texture(mkey)
		if mtex == null:
			mtex = TextureManager.get_texture("map_meadow")
		mapic.texture = mtex
	mapic.custom_minimum_size = Vector2(300, 270)
	mapic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mapic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mapic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_col.add_child(mapic)
	var mapl := Label.new()
	mapl.name = "MapName"
	if host.game_manager != null:
		mapl.text = str(host.game_manager.map_data().get("name", "WIESE")).to_upper()
	mapl.label_settings = host._make_label_settings(22, Color(0.72, 0.94, 1.0), 5)
	mapl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	map_col.add_child(mapl)

	# Held (mit equipptem Skin)
	var hero_card := PanelContainer.new()
	hero_card.custom_minimum_size = Vector2(360, 320)
	hero_card.add_theme_stylebox_override("panel", host._make_pixel_panel_sb(Color(0.10, 0.08, 0.16, 0.90), Color(0.98, 0.80, 0.20), 5, 10))
	mid_row.add_child(hero_card)
	var hero_col := VBoxContainer.new()
	hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_col.add_theme_constant_override("separation", 4)
	hero_card.add_child(hero_col)
	var hero := TextureRect.new()
	hero.name = "HeroPreview"
	hero.texture = TextureManager.get_player_texture(0, 0)
	# v1.81 (A1): 256 = 4x der 64-px-Figurentextur, NEAREST. Vorher 300x270 ohne
	# Filter -> bilineare Hochrechnung, das Bild war verschwommen.
	hero.custom_minimum_size = Vector2(256, 256)
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero_col.add_child(hero)
	var herol := Label.new()
	herol.name = "HeroSkinName"
	herol.text = "DEIN HELD"
	herol.label_settings = host._make_label_settings(20, Color(1.0, 0.86, 0.40), 5)
	herol.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	hero_col.add_child(herol)

	# Statistik-Karte
	var stat_card := PanelContainer.new()
	stat_card.custom_minimum_size = Vector2(488, 320)
	stat_card.add_theme_stylebox_override("panel", host._make_pixel_panel_sb(Color(0.06, 0.08, 0.12, 0.90), Color(0.62, 0.68, 0.80), 5, 14))
	mid_row.add_child(stat_card)
	# v1.78 (E, korrigiert): Der Einflug wurde hier per `await process_frame`
	# eingebaut - das machte die Funktion zur Coroutine, `build_ui` lief weiter und
	# das `start_screen.hide()` am Ende versteckte die Startseite im echten Boot
	# (Befund des Pruef-Agenten: kein Harness ruft show_start_screen nach).
	# Der Einflug laeuft jetzt am Ende von _fit_start_content(), wenn das Layout steht.
	host._start_mid_row = mid_row
	var stat_col := VBoxContainer.new()
	stat_col.alignment = BoxContainer.ALIGNMENT_CENTER
	stat_col.add_theme_constant_override("separation", 6)
	stat_card.add_child(stat_col)
	var statl := Label.new()
	statl.name = "StartStats"
	if host.game_manager != null:
		statl.text = "BESTER SCORE\n%d\n\nGOLD\n%d" % [int(host.game_manager.high_score), int(host.game_manager.gold)]
	statl.label_settings = host._make_label_settings(26, Color(0.90, 0.94, 0.99), 5)
	statl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	stat_col.add_child(statl)

	var play_btn = host._make_pixel_button("SPIELEN", Color(0.16, 0.52, 0.95), 48)
	play_btn.custom_minimum_size = Vector2(700, 108)
	play_btn.tooltip_text = "Joystick links + Feuer rechts   ·   Tastatur: WASD + Leertaste"
	play_btn.pressed.connect(_on_play_pressed)
	box.add_child(play_btn)

	# Navigations-Reihe
	var nav = HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 16)
	box.add_child(nav)

	# Runde 44: Navigations-KACHELN - jede Kachel hat ein eigenes
	# Pixel-Art-Icon und fuehrt zu der passenden Seite.
	var nav_defs: Array = [
		{ "id": "lan", "text": "LAN SPIEL", "col": Color(0.18, 0.66, 0.40), "cb": host._open_lan_panel },
		{ "id": "char", "text": "CHARAKTER", "col": Color(0.50, 0.28, 0.82), "cb": _open_char_page },
		{ "id": "shop", "text": "SHOP", "col": Color(0.86, 0.58, 0.12), "cb": host._open_chest_page },
		{ "id": "coll", "text": "SAMMLUNG", "col": Color(0.74, 0.22, 0.46), "cb": func(): host.show_collection() },
		{ "id": "map", "text": "KARTEN", "col": Color(0.18, 0.56, 0.70), "cb": _open_maps_page },
		{ "id": "chal", "text": "CHALLENGES", "col": Color(0.62, 0.46, 0.10), "cb": _open_challenge_page },
		# v1.63 (B1): eigene Level-Seite
		{ "id": "level", "text": "LEVEL", "col": Color(0.30, 0.24, 0.62), "cb": host._open_level_page },
		# v1.72 (A3): Online-Bestenliste (PlayFab M1)
		{ "id": "lb", "text": "BESTENLISTE", "col": Color(0.16, 0.50, 0.62), "cb": host._open_lb_page }
	]
	for nd in nav_defs:
		nav.add_child(_make_nav_tile(str(nd["id"]), str(nd["text"]), nd["col"], nd["cb"]))

	# Modus + Chips
	# v1.41 (F2): feste Mindestbreite + SHRINK_CENTER. Vorher wuchs die Zeile,
	# sobald der GRAD-Knopf sichtbar wurde, und die zentrierte Box wurde
	# breiter als die Panel-Innenbreite -> die Startseite verzog sich.
	var row3 = HBoxContainer.new()
	row3.name = "StartRow3"
	row3.alignment = BoxContainer.ALIGNMENT_CENTER
	row3.add_theme_constant_override("separation", 18)
	row3.custom_minimum_size = Vector2(1180, 74)
	row3.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(row3)

	host.mode_btn = host._make_pixel_button("MODUS: ENDLOS", Color(0.26, 0.38, 0.70), 24)
	host.mode_btn.custom_minimum_size = Vector2(330, 74)
	host.mode_btn.pressed.connect(_on_mode_pressed)
	row3.add_child(host.mode_btn)
	# v1.40 (W6.8): Schwierigkeitsgrad fuer den RUNDEN-Modus
	host.diff_btn = host._make_pixel_button("GRAD: NORMAL", Color(0.32, 0.30, 0.46), 22)
	host.diff_btn.name = "DifficultyBtn"
	host.diff_btn.custom_minimum_size = Vector2(300, 74)
	host.diff_btn.pressed.connect(host._on_difficulty_pressed)
	row3.add_child(host.diff_btn)

	host.main_score_chip = host._make_chip("BEST SCORE: 0", Color(0.20, 0.26, 0.38), 28)
	(host.main_score_chip.get_meta("label") as Label).name = "BestScoreLabel"
	row3.add_child(host.main_score_chip)

	host.main_gold_chip = host._make_chip("GOLD: 0", Color(0.34, 0.27, 0.12), 28)
	(host.main_gold_chip.get_meta("label") as Label).name = "GoldLabel"
	row3.add_child(host.main_gold_chip)

	# v1.62 (C7): Spieler-Level + XP-Balken direkt unter dem Gold
	var row4 = HBoxContainer.new()
	row4.name = "StartRow4"
	row4.alignment = BoxContainer.ALIGNMENT_CENTER
	row4.add_theme_constant_override("separation", 12)
	row4.custom_minimum_size = Vector2(1180, 44)
	row4.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(row4)
	host.level_chip = host._make_chip("LEVEL 1", Color(0.22, 0.18, 0.40), 24)
	# v1.63 (B1): der Chip fuehrt auf die Level-Seite
	host.level_chip.mouse_filter = Control.MOUSE_FILTER_STOP
	host.level_chip.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			host._open_level_page("chip"))
	(host.level_chip.get_meta("label") as Label).name = "LevelLabel"
	row4.add_child(host.level_chip)
	host.level_bar = ProgressBar.new()
	host.level_bar.name = "LevelBar"
	host.level_bar.custom_minimum_size = Vector2(420, 24)
	host.level_bar.show_percentage = false
	host.level_bar.max_value = 6000
	host.level_bar.value = 0
	var lbsb := StyleBoxFlat.new()
	lbsb.bg_color = Color(0.20, 0.22, 0.30, 1.0)
	lbsb.border_color = Color(0.55, 0.48, 0.85, 0.95)
	lbsb.set_border_width_all(2)
	lbsb.set_corner_radius_all(6)
	host.level_bar.add_theme_stylebox_override("background", lbsb)
	var lbsf := StyleBoxFlat.new()
	lbsf.bg_color = Color(0.66, 0.50, 1.0)
	lbsf.set_corner_radius_all(4)
	host.level_bar.add_theme_stylebox_override("fill", lbsf)
	row4.add_child(host.level_bar)

	# v1.71 (D5): Abhol-Knopf fuer pendent Level-Ups. Unsichtbar, bis
	# refresh_levelup_claim() einen pendent Level findet.
	host.levelup_btn = host._make_pixel_button("LEVEL ABHOLEN", Color(0.72, 0.52, 0.06), 24)
	host.levelup_btn.name = "LevelupClaimBtn"
	host.levelup_btn.custom_minimum_size = Vector2(430, 52)
	host.levelup_btn.pressed.connect(_on_levelup_claim_pressed)
	host.levelup_btn.visible = false
	row4.add_child(host.levelup_btn)

	# Zahnrad ZULETZT -> liegt obenauf und ist klickbar
	var gear := Button.new()
	gear.name = "GearButton"
	gear.icon = TextureManager.get_texture("icon_gear")
	gear.expand_icon = true
	gear.custom_minimum_size = Vector2(88, 88)
	gear.add_theme_constant_override("icon_max_width", 58)
	# Runde 40: Icon im Feld MITTIG (Icon-Max + Innenabstand 0, sonst sitzt es oben links)
	gear.alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	gear.add_theme_constant_override("h_separation", 0)
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_left = -128.0
	gear.offset_right = -40.0
	gear.offset_top = 40.0
	gear.offset_bottom = 128.0
	# Runde 48: der Gear muss ueber ALLEN Unterseiten liegen (die Seiten
	# sind Geschwister in start_screen und wuerden ihn sonst verdecken)
	gear.z_index = 200
	gear.tooltip_text = "Einstellungen"
	gear.focus_mode = Control.FOCUS_NONE
	# Runde 40: Comic-Zahnradfeld - schwarze Kontur, gelber Knopf, Icon mittig
	var gear_sb = host._comic_panel_sb(Color(0.98, 0.80, 0.20), Color(0.06, 0.05, 0.10), 6)
	gear.add_theme_stylebox_override("normal", gear_sb)
	gear.add_theme_stylebox_override("hover", host._comic_panel_sb(Color(1.0, 0.88, 0.34), Color(0.06, 0.05, 0.10), 6))
	gear.add_theme_stylebox_override("pressed", host._comic_panel_sb(Color(0.88, 0.70, 0.16), Color(0.06, 0.05, 0.10), 6))
	gear.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	gear.add_theme_color_override("icon_normal_color", Color(0.10, 0.08, 0.14))
	gear.add_theme_color_override("icon_hover_color", Color(0.10, 0.08, 0.14))
	gear.add_theme_color_override("icon_pressed_color", Color(0.10, 0.08, 0.14))
	gear.pressed.connect(func(): host._open_settings_page("menu"))
	# v1.79 (Befund 6 des Pruef-Agenten): Das Zahnrad hing an start_screen (Viewport-
	# Offsets) statt am skalierten Inhalt - es schwebte ausserhalb der Panel-Kontur,
	# bei 20:9 428 px daneben, im Hochkant-Fall ~800 px darueber.
	scale_wrap.add_child(gear)

	_fit_start_content.call_deferred()
	# Runde 46: Icons nachladen (TextureManager koennte noch fertig sein)
	host.call_deferred("_refresh_lazy_icons")
	if not host.get_viewport().size_changed.is_connected(_fit_start_content):
		host.get_viewport().size_changed.connect(_fit_start_content)

	host._create_char_page()
	host._create_settings_page()
	host._build_confirm_page()

	host.start_screen.hide()

func _gear_sichtbar(an: bool, grund: String = "") -> void:
	# v1.80 (C): Das Zahnrad lag ueber jeder offenen Unterseite (Charakterauswahl,
	# Shop, Karten ...). Es war dort nicht klickbar, verdeckte aber Inhalt.
	var g = host.start_screen.find_child("GearButton", true, false) as Control
	if g == null:
		return
	if g.visible != an:
		g.visible = an
		print("[MENU][GEAR] sichtbar=%s grund=%s" % [str(an), grund])

func _fit_start_content() -> void:
	# Runde 43: Startseiten-Inhalt in den Viewport einpassen.
	# Die Inhalts-BOX wird GEMESSEN (nicht der Rahmen), damit die Skalierung
	# stimmt, wenn sich die Kacheln aendern. Nichts ragt mehr ueber den Rand.
	var wrap = host.start_screen.find_child("StartScale", true, false)
	if wrap == null:
		return
	var sbox = host.start_screen.find_child("StartBox", true, false) as Control
	var frame = host.start_screen.find_child("StartFrame", true, false) as Control
	if sbox == null or frame == null:
		return
	var need: Vector2 = sbox.get_combined_minimum_size()
	need.x = maxf(need.x, 900.0)
	need.y = maxf(need.y, 500.0)
	var vp: Vector2 = host.get_viewport().get_visible_rect().size
	var k: float = minf((vp.x - 40.0) / (need.x + 40.0), (vp.y - 28.0) / (need.y + 28.0))
	k = clampf(k, 0.30, 1.0)
	wrap.scale = Vector2(k, k)
	wrap.size = need
	wrap.pivot_offset = Vector2.ZERO
	# Rahmen und Box fuellen die skalierte Flaeche
	frame.size = need
	frame.position = Vector2.ZERO
	frame.custom_minimum_size = Vector2.ZERO
	sbox.size = need
	sbox.position = Vector2.ZERO
	var sz: Vector2 = need * k
	wrap.position = Vector2((vp.x - sz.x) * 0.5, maxf(6.0, (vp.y - sz.y) * 0.5))
	# Zahnrad haengt an scale_wrap und sitzt damit in jeder Aufloesung am Panel-Rand
	var gear = host.start_screen.find_child("GearButton", true, false) as Control
	if gear != null:
		gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		gear.offset_left = -118.0
		gear.offset_right = -30.0
		gear.offset_top = 30.0
		gear.offset_bottom = 118.0
	# v1.41 (F2): Beleg - Inhalt darf die Panel-Innenbreite nicht ueberschreiten
	var row3 = host.start_screen.find_child("StartRow3", true, false) as Control
	var modus: int = int(host.game_manager.game_mode) if host.game_manager != null else -1
	var bx: Vector2 = sbox.get_combined_minimum_size()
	var r3: Vector2 = row3.get_combined_minimum_size() if row3 != null else Vector2.ZERO
	var innen: float = maxf(bx.x, 900.0)
	var ueberlauf: bool = r3.x > innen + 1.0
	print("[MENU][LAYOUT] modus=%d box=(%.0f,%.0f) row3=(%.0f,%.0f) ueberlauf=%s" % [
		modus, bx.x, bx.y, r3.x, r3.y, str(ueberlauf)])
	_einflug_karten.call_deferred()

func _einflug_karten() -> void:
	# v1.78 (E, korrigiert nach Pruefbefund): Karten einfliegen lassen.
	# - modulate:a und scale statt position: eine HBox setzt die Position ihrer
	#   Kinder selbst, ein position-Tween waere wirkungslos gewesen.
	# - Reihenfolge: erst tween_interval, DANN tween_property, erst danach
	#   set_parallel - vorher schaltete set_parallel den Interval mit den
	#   Properties parallel, der Stagger fiel komplett weg.
	if host._start_mid_row == null or not is_instance_valid(host._start_mid_row):
		return
	var n: int = host._start_mid_row.get_child_count()
	if n == 0:
		return
	var laeuft: int = 0
	for ci in range(n):
		var karte = host._start_mid_row.get_child(ci) as Control
		if karte == null:
			continue
		karte.pivot_offset = karte.size * 0.5
		karte.scale = Vector2(0.92, 0.92)
		karte.modulate.a = 0.0
		var tw: Tween = host.create_tween()
		tw.tween_interval(0.06 * float(ci))
		tw.tween_property(karte, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.set_parallel(true)
		tw.tween_property(karte, "modulate:a", 1.0, 0.35)
		laeuft += 1
	print("[VORSCHAU][EINFLUG] karten=%d dauer_ms=350 stagger_ms=60 art=scale+alpha" % laeuft)

func _rar_col(idx: int) -> Color:
	# Rahmenfarbe aus der Seltenheit des Items (Hut/Kosmetik)
	var r: String = ""
	if idx >= 0 and idx < host.game_manager.HAT_RARITY.size():
		r = str(host.game_manager.HAT_RARITY[idx])
	match r:
		"rare":
			return Color(0.35, 0.65, 0.95)
		"epic":
			return Color(0.72, 0.45, 0.95)
		"legendary":
			return Color(0.99, 0.72, 0.20)
	return Color(0.55, 0.60, 0.68)

func _open_char_page() -> void:
	if host.char_page == null:
		return
	# Runde 48: alle anderen Seiten schliessen - sonst stapeln sich
	# Shop/Charakter/Sammlung uebereinander (der Shop blieb sichtbar).
	host._close_pages()
	_gear_sichtbar(false, "char_page")
	host.char_page.show()
	refresh_profile_ui()

func show_start_screen() -> void:
	# Runde 49: Menue-Musik starten (ruhiger Loop)
	SoundManager.play_music("menu")
	if host.start_screen:
		host.start_screen.show()
	host._refresh_lazy_icons()
	if host.chest_overlay:
		host.chest_overlay.visible = false
	if host.hud:
		host.hud.hide()
	if host.death_screen:
		host.death_screen.hide()
	if host.lan_panel:
		host.lan_panel.hide()
	# v1.91 (B188-19): Pause-/Settings-/Confirm-Overlays beim Rueckweg ins Menue
	# sicher schliessen - sonst blieb das Pause-Overlay ueber dem Startbildschirm.
	if host.pause_overlay != null and is_instance_valid(host.pause_overlay):
		host.hide_pause()
	if host.settings_page != null and host.settings_page.visible:
		host.settings_page.hide()
	if host.confirm_page != null and host.confirm_page.visible:
		host.confirm_page.visible = false
	# wieder unsichtbar.
	host._close_pages()
	refresh_profile_ui()
	# v1.71 (D5): pendent Level-Ups sofort beim Menu-Eintritt anbieten
	refresh_levelup_claim()
	# Haengende Joystick-Zustaende loesen (Bugfix nach mehreren Runs)
	if host.move_stick:
		host.move_stick.force_reset()
	if host.move_stick2:
		host.move_stick2.force_reset()

func set_start_score(score: int) -> void:
	var label = host.start_screen.find_child("BestScoreLabel", true, false)
	if label and score > 0:
		label.text = "Best Score: %d" % score

func _on_play_pressed() -> void:
	# Runde 40: erst die Run-Uebersicht zeigen, dann starten
	host.show_confirm_page()

func _on_quality_pressed() -> void:
	if host.game_manager:
		host.game_manager.cycle_quality()

func _on_fps_pressed() -> void:
	if host.game_manager:
		host.game_manager.toggle_fps()

func _on_name_changed(t: String) -> void:
	if host.game_manager:
		host.game_manager.set_player_name(t)
		refresh_profile_ui()

func _on_color_pressed(i: int) -> void:
	if host.game_manager == null:
		return
	if not host.game_manager.is_color_unlocked(i):
		host.show_banner("FARBE GESPERRT — im SHOP freischalten", Color(1.0, 0.6, 0.4))
		return
	host.game_manager.set_profile_color(i)
	refresh_profile_ui()

func _on_skin_pressed(i: int) -> void:
	# Runde 43: Skin im Charakter-Fenster waehlen
	if host.game_manager == null:
		return
	if not host.game_manager.unlocked_rigs.has(i):
		host.show_banner("SKIN GESPERRT — im SHOP freischalten", Color(1.0, 0.6, 0.4))
		return
	host.game_manager.set_profile_rig(i)
	refresh_profile_ui()
	host._refresh_skin_buttons()

func _on_hat_pressed(i: int) -> void:
	if host.game_manager:
		host.game_manager.set_profile_hat(i)
		refresh_profile_ui()

func _current_hero_texture() -> Texture2D:
	# Runde 43/48: EINE Wahrheit fuer die Charakter-Vorschau.
	# Runde 48: jetzt Skin + Farbe + HUT kombiniert (vorher fehlte der Hut).
	if host.game_manager == null:
		return null
	var col: int = int(host.game_manager.p_color)
	var hat: int = int(host.game_manager.p_hat)
	var skin: int = int(host.game_manager.p_rig)
	return TextureManager.get_skin_hat_texture_or_player(col, skin, hat)

func refresh_profile_ui() -> void:
	if host.game_manager == null:
		return
	var col: int = host.game_manager.p_color
	var hat: int = host.game_manager.p_hat
	var nm: String = str(host.game_manager.p_name)
	# Runde 40: ein equippter Skin ersetzt das komplette Charakterbild
	var skin: int = int(host.game_manager.p_rig)
	# Runde 43: zentrale Quelle - damit zeigen Vorschau, Startseite und
	# Sammlung IMMER denselben Charakter
	var tex: Texture2D = _current_hero_texture()
	if tex == null:
		tex = TextureManager.get_player_texture(col, hat)
	if host.name_edit and host.name_edit.text != nm:
		host.name_edit.text = nm
	if host.char_preview:
		host.char_preview.texture = tex
	# v1.81 (A2): Beleg fuer die Vorschau - Groesse, Skalierung und Filter.
	# Nur bei Aenderung, damit das Log nicht bei jedem Klick zulaeuft.
	var _vk: String = "%d_%d_%d_%s" % [col, skin, hat, str(tex.get_width()) if tex != null else "0"]
	if _vk != host._vorschau_log_key:
		host._vorschau_log_key = _vk
		var tw: int = tex.get_width() if tex != null else 0
		var th: int = tex.get_height() if tex != null else 0
		var skala: float = float(host.char_preview.custom_minimum_size.x) / float(maxi(tw, 1)) if host.char_preview != null else 0.0
		print("[UI][VORSCHAU] farbe=%d skin=%d hut=%d tex=%dx%d skala=%.2fx filter=nearest seiten=%d" % [
			col, skin, hat, tw, th, skala,
			(host.char_preview.texture_filter if host.char_preview != null else -1)])
	if host.main_hero_img:
		host.main_hero_img.texture = tex
	# Runde 43: die Skin-Kacheln im Charakter-Fenster mitaktualisieren
	host._refresh_skin_buttons()
	# Runde 136 (D): die drei Felder des neuen Fensters
	host.refresh_char_fields()
	# Runde 40: Startseiten-Held zeigt den equippten Skin
	var herov = host.start_screen.find_child("HeroPreview", true, false)
	if herov != null and herov is TextureRect:
		(herov as TextureRect).texture = tex
	var heron = host.start_screen.find_child("HeroSkinName", true, false)
	if heron != null and heron is Label:
		var sk_name: String = str(TextureManager.RIG_NAMES[clampi(skin, 0, 5)]) if skin > 0 else "DEIN HELD"
		(heron as Label).text = sk_name
	# Runde 40: Karten-Icon + Kartennamen + Statistik der Startseite fuellen.
	# (Beim Aufbau war game_manager noch null -> die Karten blieben leer.)
	var mapv = host.start_screen.find_child("MapPreview", true, false)
	var mapn = host.start_screen.find_child("MapName", true, false)
	if mapv != null and mapv is TextureRect:
		var mkey: String = str(host.game_manager.map_data().get("icon", "map_meadow"))
		var mtex = TextureManager.get_texture(mkey)
		if mtex == null:
			mtex = TextureManager.get_texture("map_meadow")
		if mtex != null:
			(mapv as TextureRect).texture = mtex
	if mapn != null and mapn is Label:
		(mapn as Label).text = str(host.game_manager.map_data().get("name", "ERDE")).to_upper()
	var statv = host.start_screen.find_child("StartStats", true, false)
	if statv != null and statv is Label:
		(statv as Label).text = "BESTER SCORE\n%d\n\nGOLD\n%d" % [int(host.game_manager.high_score), int(host.game_manager.gold)]
	if host.main_name_chip:
		host.main_name_chip.text = nm
	if host.char_name_chip:
		# Runde 43: alle drei Eigenschaften zeigen
		var skin_txt: String = str(TextureManager.RIG_NAMES[clampi(skin, 0, 5)]) if skin > 0 else "STANDARD"
		host.char_name_chip.text = nm
	var open_hats: int = host.game_manager.unlocked_hats.size()
	if host.char_unlock_label:
		host.char_unlock_label.text = "%d/%d Farben   ·   %d/%d Hüte freigeschaltet   ·   Gold: %d" % [host.game_manager.unlocked_colors.size(), TextureManager.COLOR_NAMES.size(), open_hats, TextureManager.HAT_NAMES.size(), host.game_manager.gold]
	# Farbkacheln: gesperrte zeigen "?" (Freischaltung ueber Kisten im Shop)
	for i in range(host.color_buttons.size()):
		var cb = host.color_buttons[i]
		if cb == null:
			continue
		var open: bool = host.game_manager.is_color_unlocked(i)
		cb.disabled = not open
		if open:
			# Runde 48: die Farbkachel zeigt den aktuellen Skin in dieser
			# Farbe (vorher immer das Base-Skin)
			cb.icon = TextureManager.get_skin_hat_texture_or_player(i, skin, hat)
			cb.text = ""
			cb.tooltip_text = str(TextureManager.COLOR_NAMES[i])
		else:
			cb.icon = null
			cb.text = "?"
			cb.tooltip_text = "Gesperrt — im SHOP aus Kisten freischalten"
		cb.modulate = Color(1.45, 1.45, 1.45) if i == col else Color(0.78, 0.78, 0.84)
	refresh_hat_buttons(host.game_manager.unlocked_hats, hat)

func refresh_hat_buttons(unlocked: Array, cur: int) -> void:
	# Runde 48: die Hut-Kacheln zeigen jetzt das BILD des Helden mit diesem
	# Hut (Skin + Farbe + Hut kombiniert). Vorher stand dort nur Text.
	if host.game_manager == null:
		return
	var col: int = int(host.game_manager.p_color)
	var skin: int = int(host.game_manager.p_rig)
	for i in range(host.hat_buttons.size()):
		var b = host.hat_buttons[i]
		if b == null:
			continue
		var open: bool = unlocked.has(i)
		b.disabled = not open
		b.focus_mode = Control.FOCUS_NONE
		b.text = ""
		if open:
			b.icon = TextureManager.get_skin_hat_texture_or_player(col, skin, i)
			b.tooltip_text = str(TextureManager.HAT_NAMES[i]) + ("  (AKTIV)" if i == cur else "")
		else:
			# gesperrt: Silhouette in Grau
			b.icon = TextureManager.get_skin_hat_texture_or_player(col, skin, i)
			b.modulate = Color(0.42, 0.44, 0.52, 0.75)
			b.tooltip_text = str(TextureManager.HAT_NAMES[i]) + "  (gesperrt - im SHOP)"
		if i == cur:
			# aktiv: goldener Rahmen + heller
			b.add_theme_stylebox_override("normal", host._make_pixel_panel_sb(Color(0.34, 0.26, 0.10), Color(1.0, 0.84, 0.24), 5, 6))
			b.add_theme_stylebox_override("hover", host._make_pixel_panel_sb(Color(0.40, 0.31, 0.12), Color(1.0, 0.88, 0.34), 5, 6))
			b.add_theme_stylebox_override("pressed", host._make_pixel_panel_sb(Color(0.28, 0.22, 0.08), Color(1.0, 0.84, 0.24), 5, 6))
			b.modulate = Color(1.20, 1.20, 1.20)
		elif open:
			b.add_theme_stylebox_override("normal", host._make_pixel_panel_sb(Color(0.16, 0.18, 0.26), Color(0.42, 0.50, 0.64), 4, 6))
			b.add_theme_stylebox_override("hover", host._make_pixel_panel_sb(Color(0.22, 0.25, 0.34), Color(0.55, 0.64, 0.78), 4, 6))
			b.add_theme_stylebox_override("pressed", host._make_pixel_panel_sb(Color(0.12, 0.13, 0.18), Color(0.42, 0.50, 0.64), 4, 6))
			b.modulate = Color(1, 1, 1)

func _on_mode_pressed() -> void:
	if host.game_manager:
		host.game_manager.cycle_game_mode()

func set_mode_label(m: int) -> void:
	if host.mode_btn:
		if m == 2:
			host.mode_btn.text = Loc.t("MODUS: RUNDEN")
		elif m == 1:
			host.mode_btn.text = Loc.t("MODUS: WELLEN + SHOP")
		else:
			host.mode_btn.text = Loc.t("MODUS: ENDLOS")
	host.refresh_difficulty_label()

func refresh_mode_labels() -> void:
	# v1.41 (F5): nach dem Sprachwechsel alle v1.40-Etiketten neu bauen.
	if host.game_manager == null:
		return
	set_mode_label(int(host.game_manager.game_mode))
	var h = host.hud
	if h != null and is_instance_valid(h):
		if h.get("wave_shop_btn") != null:
			(h.get("wave_shop_btn") as Button).text = Loc.t("SHOP")
		if h.get("wave_next_btn") != null:
			(h.get("wave_next_btn") as Button).text = Loc.t("WELLE >>")
	# v1.77 (G): kein zweiter Schreibpfad auf die Rundenzahl - sie kommt im
	# Runden-Modus ausschliesslich aus dem animierten Rundenbanner.
	print("[MENU][LOC] etiketten neu gebaut modus=%d sprache=%s" % [int(host.game_manager.game_mode), Loc.lang])

func _on_play_duo_pressed() -> void:
	if host.game_manager:
		host.game_manager.start_game(true)

func animate_gold(from_v: int, to_v: int) -> void:
	if host._gold_tween != null and host._gold_tween.is_valid():
		host._gold_tween.kill()
	set_start_gold(from_v)
	host._gold_tween = host.create_tween()
	host._gold_tween.tween_method(func(v: float): set_start_gold(int(v)), float(from_v), float(to_v), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func set_start_gold(g: int) -> void:
	if host.start_screen == null:
		return
	var l = host.start_screen.find_child("GoldLabel", true, false)
	if l:
		l.text = "GOLD: %d" % g
	if host.shop_gold_chip:
		var l2 = host.shop_gold_chip.get_meta("label")
		if l2:
			l2.text = "GOLD: %d" % g
	if host.maps_gold_chip:
		var l3 = host.maps_gold_chip.get_meta("label")
		if l3:
			l3.text = "GOLD: %d" % g

func refresh_level_ui() -> void:
	# v1.62 (C7): Spieler-Level + XP-Balken. Schreibt die Belegzeile mit dem
	# TEXT, der wirklich im Chip steht (kein zweiter Rechenweg).
	if host.game_manager == null:
		return
	var lvl: int = int(host.game_manager.p_level)
	var xp: int = int(host.game_manager.p_xp)
	var need: int = int(host.game_manager.call("level_need"))
	if need <= 0:
		need = Economy.level_need(lvl)
	var text: String = "LEVEL %d · %s / %s" % [lvl, Economy.fmt(xp), Economy.fmt(need)]
	if host.level_chip != null:
		var lbl = host.level_chip.get_meta("label", null)
		if lbl != null:
			(lbl as Label).text = text
	if host.level_bar != null:
		host.level_bar.max_value = maxi(1, need)
		host.level_bar.value = clampi(xp, 0, need)
	var sichtbar: bool = host.level_chip != null and host.level_chip.is_visible_in_tree()
	print("[UI][LEVEL] text=\"%s\" sichtbar=%s balken=%.0f/%.0f" % [
		text, str(sichtbar), float(host.level_bar.value) if host.level_bar != null else -1.0, float(need)])

func refresh_levelup_claim() -> void:
	# Zeigt/versteckt den Abhol-Knopf je nach pendent-Level-Zahl (Profil).
	if host.levelup_btn == null:
		return
	var pending: int = 0
	if host.game_manager != null:
		pending = maxi(0, int(host.game_manager.get("pending_levelups")))
	if pending <= 0:
		host.levelup_btn.visible = false
		if host._claim_pulse != null and host._claim_pulse.is_valid():
			host._claim_pulse.kill()
			host._claim_pulse = null
		print("[LEVELUP][BTN] pending=0 angezeigt=false")
		return
	host.levelup_btn.visible = true
	# v1.71 (E2/D5): Knopftext über Loc - in englischer Oberfläche erscheint "CLAIM …"
	host.levelup_btn.text = Loc.fmt("LEVEL %s ABHOLEN  ·  +%s GOLD  +%d ◆", [
		str(pending), Economy.fmt(pending * 6000), pending * 12])
	# Pulsieren: Modulate zwischen voll und hell - ein Loop-Tween, der immer
	# wieder startet, wenn der Knopf sichtbar wird und der Lauf lauft.
	if host._claim_pulse != null and host._claim_pulse.is_valid():
		host._claim_pulse.kill()
	host._claim_pulse = host.create_tween()
	host._claim_pulse.set_loops()
	host._claim_pulse.tween_property(host.levelup_btn, "modulate", Color(1.35, 1.22, 0.75), 0.55) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	host._claim_pulse.tween_property(host.levelup_btn, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.55) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var r: Rect2 = host.levelup_btn.get_global_rect()
	print("[LEVELUP][BTN] pending=%d angezeigt=true text=\"%s\" rect=%s sichtbar=%s" % [
		pending, host.levelup_btn.text, str(r), str(host.levelup_btn.is_visible_in_tree())])

func _on_levelup_claim_pressed() -> void:
	# Abholung: Erst BUCHEN (genau einmal, im Profil), dann Animation zeigen.
	# Buchung vor der Animation = der Betrag bleibt auch dann gutgeschrieben,
	# wenn die App mitten im Tween geschlossen wird.
	if host.game_manager == null:
		return
	var res: Dictionary = host.game_manager.call("claim_pending_levelups")
	var ups: int = int(res.get("ups", 0))
	if ups <= 0:
		refresh_levelup_claim()
		print("[LEVELUP][ANIM] uebersprungen=true grund=leer")
		return
	_open_levelup_reward(ups, int(res.get("gold", 0)), int(res.get("gems", 0)))
	ui_manager_self_claim_refresh()

func ui_manager_self_claim_refresh() -> void:
	refresh_levelup_claim()
	refresh_level_ui()
	set_start_gold(int(host.game_manager.get("gold")) if host.game_manager != null else 0)

func _open_levelup_reward(ups: int, gold_aus: int, gems_aus: int) -> void:
	# Overlay-Animation: LEVEL UP! + Aufzaehler fuer Gold und Diamanten.
	# ups/gold_aus/gems_aus kommen aus der Buchung (claim_pending_levelups)
	# und sind damit der echte Betrag, nicht eine Rechnung im UI.
	if host.game_manager == null:
		return
	for c in host.get_children():
		if c != null and c.name.begins_with("LevelReward_"):
			print("[LEVELUP][ANIM] doppelt blockiert vorhanden=%s" % str(c.name))
			return
	var lvl: int = int(host.game_manager.get("p_level"))
	var scr = load("res://scripts/ui/overlays/level_reward.gd")
	if scr == null:
		print("[LEVELUP][ANIM][FEHLER] script nicht gefunden")
		return
	var ov = scr.new()
	host.add_child(ov)
	ov.setup(host, lvl, ups, gold_aus, gems_aus)
	ov.start()

func _open_maps_page() -> void:
	if host.maps_page == null:
		host._create_maps_page()
	host._close_pages()
	_gear_sichtbar(false, "maps_page")
	host.maps_page.show()
	host.refresh_maps_ui()

func _open_challenge_page() -> void:
	if host.challenge_page == null:
		host._create_challenge_page()
	host._close_pages()
	_gear_sichtbar(false, "challenge_page")
	host.challenge_page.show()
	host.refresh_challenges_ui()
	# C4: Layout-Beleg beim echten Oeffnen. Erst ein Frame warten - vorher
	# stehen alle Rect2 noch auf (0,0), weil Godot das Layout erst danach rechnet.
	await host.get_tree().process_frame
	var li: Dictionary = host._challenge_p().layout_info()
	var vp: Vector2 = host.get_viewport().get_visible_rect().size
	var inhalt: Vector2 = li.get("inhalt", Vector2.ZERO)
	var r: Rect2 = li.get("knopf_rect", Rect2())
	var sichtbar: bool = r.size.y > 0.0 and r.end.y <= vp.y + 0.5 and r.position.y >= 0.0
	print("[LAYOUT] seite=aufgaben inhalt=(%.0f,%.0f) canvas=(%.0f,%.0f) ueberlauf=%s max_rechts=%.0f" % [
		inhalt.x, inhalt.y, vp.x, vp.y, str(inhalt.y > vp.y - 40.0), float(li.get("max_rechts", 0.0))])
	print("[TAP] seite=aufgaben knopf=ZURUECK rect=(%.0f,%.0f)-(%.0f,%.0f) sichtbar_im_bild=%s" % [
		r.position.x, r.position.y, r.end.x, r.end.y, str(sichtbar)])

func refresh_ach_ui() -> void:
	# vom Game-Manager nach jeder Erfolgspruefung gerufen
	if host.level_page != null and is_instance_valid(host.level_page) and host.level_page.visible:
		host._lvl_p()._refresh_level_page()
