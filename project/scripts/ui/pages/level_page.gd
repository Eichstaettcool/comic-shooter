class_name LevelPage
extends RefCounted

# v1.67 (Nutzer-Feedback): Die Level-Seite zeigte alles gleichzeitig und der
# Zurueck-Knopf lag unter dem Bildrand. Neu:
#   - drei Reiter (UEBERSICHT / MEILENSTEINE / ERFOLGE) - es ist immer nur EIN
#     Bereich sichtbar
#   - Icons (Stufe, Medaille, Gold, Diamant) und Fortschrittsbalken
#   - ZURUECK haengt an der SEITE (Anker unten mittig), nicht im Inhalts-Block -
#     damit liegt es unabhaengig von der Inhaltshoehe immer im Bild
var host: Node = null

const ACH = preload("res://scripts/core/achievements.gd")
const TAB_HOEHE: int = 620

var _tab: String = "uebersicht"
var _tab_buttons: Dictionary = {}
var _inhalt: Control = null
var _seiten: Dictionary = {}
var _ach_balken: Array = []
var _ach_werte: Array = []
var _kopf_label: Label = null
var _xp_bar: ProgressBar = null
var _xp_text: Label = null
var _gold_label: Label = null
var _gems_label: Label = null
var _meilenstein_liste: VBoxContainer = null


func _open_level_page(quelle: String = "nav") -> void:
	if host.level_page == null:
		_build_level_page()
	host._close_pages()
	host.level_page.show()
	_set_tab(_tab)
	_refresh_level_page()
	host.set_meta("level_quelle", quelle)
	print("[LEVELSEITE][KLICK] quelle=%s ziel=level offen=true" % quelle)


# ---------------------------------------------------------------- Aufbau
func _build_level_page() -> void:
	host.level_page = host._make_page("LEVEL")
	var box: VBoxContainer = host._page_box(host.level_page)
	box.alignment = BoxContainer.ALIGNMENT_BEGIN
	box.add_theme_constant_override("separation", 8)

	# Reiter: immer nur ein Bereich
	var tabs := HBoxContainer.new()
	tabs.name = "LevelTabs"
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 14)
	var defs: Array = [["uebersicht", "ÜBERSICHT"], ["meilensteine", "MEILENSTEINE"], ["erfolge", "ERFOLGE"]]
	for d in defs:
		var b: Button = host._make_pixel_button(str(d[1]), Color(0.20, 0.22, 0.32), 24)
		b.custom_minimum_size = Vector2(360, 60)
		b.pressed.connect(_set_tab.bind(str(d[0])))
		tabs.add_child(b)
		_tab_buttons[str(d[0])] = b
	box.add_child(tabs)

	# Inhalt (feste Hoehe, damit die Seite nie ueber den Bildrand waechst)
	_inhalt = Control.new()
	_inhalt.name = "LevelInhalt"
	_inhalt.custom_minimum_size = Vector2(1560, TAB_HOEHE)
	_inhalt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_inhalt)
	_seiten["uebersicht"] = _build_uebersicht()
	_seiten["meilensteine"] = _build_meilensteine()
	_seiten["erfolge"] = _build_erfolge()
	for k in _seiten.keys():
		var s: Control = _seiten[k]
		s.visible = false
		_inhalt.add_child(s)

	# ZURUECK an der Seite selbst, unten mittig verankert - immer im Bild
	var back: Button = host._make_pixel_button("ZURUECK", Color(0.30, 0.34, 0.44), 26)
	back.name = "LevelZurueck"
	back.custom_minimum_size = Vector2(320, 62)
	host.level_page.add_child(back)
	# Anker unten mittig mit festen Offsets - unabhaengig von der Groesse der Seite
	back.anchor_left = 0.5
	back.anchor_right = 0.5
	back.anchor_top = 1.0
	back.anchor_bottom = 1.0
	back.offset_left = -160.0
	back.offset_right = 160.0
	back.offset_top = -104.0
	back.offset_bottom = -36.0
	back.pressed.connect(_on_zurueck)
	host.level_page.hide()


func _build_uebersicht() -> Control:
	var seite := VBoxContainer.new()
	seite.name = "SeiteUebersicht"
	seite.set_anchors_preset(Control.PRESET_FULL_RECT)
	seite.alignment = BoxContainer.ALIGNMENT_CENTER
	seite.add_theme_constant_override("separation", 18)

	_kopf_label = Label.new()
	_kopf_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_kopf_label.label_settings = host._make_label_settings(64, Color(1.0, 0.92, 0.55), 12)
	seite.add_child(_kopf_label)

	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size = Vector2(1100, 44)
	_xp_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_xp_bar.show_percentage = false
	_xp_bar.add_theme_stylebox_override("background", host._comic_panel_sb(Color(0.10, 0.10, 0.16, 1.0), Color(0.30, 0.32, 0.42), 3, 14))
	_xp_bar.add_theme_stylebox_override("fill", host._comic_panel_sb(Color(0.34, 0.78, 0.98, 1.0), Color(0.70, 0.92, 1.0), 2, 14))
	seite.add_child(_xp_bar)

	_xp_text = Label.new()
	_xp_text.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_xp_text.label_settings = host._make_label_settings(28, Color(0.86, 0.92, 0.98), 5)
	seite.add_child(_xp_text)

	var tiles := HBoxContainer.new()
	tiles.alignment = BoxContainer.ALIGNMENT_CENTER
	tiles.add_theme_constant_override("separation", 26)
	tiles.add_child(_konto_tile("wheel_icon_gold", "gold"))
	tiles.add_child(_konto_tile("wheel_icon_gems", "gems"))
	seite.add_child(tiles)

	var hinweis := Label.new()
	# v1.80 (B): sinnloser Navigations-Hinweis entfernt
	hinweis.text = ""
	hinweis.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	hinweis.label_settings = host._make_label_settings(20, Color(0.70, 0.76, 0.86), 4)
	seite.add_child(hinweis)
	return seite


func _konto_tile(icon_key: String, art: String) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(430, 100)
	p.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.10, 0.10, 0.16, 1.0), Color(0.98, 0.80, 0.20), 3, 16))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(h)
	var ico := TextureRect.new()
	ico.texture = TextureManager.get_texture(icon_key)
	ico.custom_minimum_size = Vector2(66, 66)
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.add_child(ico)
	var l := Label.new()
	l.label_settings = host._make_label_settings(36, Color(1.0, 0.94, 0.80), 6)
	h.add_child(l)
	if art == "gold":
		_gold_label = l
	else:
		_gems_label = l
	return p


func _build_meilensteine() -> Control:
	var seite := VBoxContainer.new()
	seite.name = "SeiteMeilensteine"
	seite.set_anchors_preset(Control.PRESET_FULL_RECT)
	seite.alignment = BoxContainer.ALIGNMENT_CENTER
	seite.add_theme_constant_override("separation", 10)
	var titel := Label.new()
	titel.text = "DIE NAECHSTEN FUENF STUFEN"
	titel.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	titel.label_settings = host._make_label_settings(32, Color(0.99, 0.86, 0.35), 6)
	seite.add_child(titel)
	_meilenstein_liste = VBoxContainer.new()
	_meilenstein_liste.add_theme_constant_override("separation", 10)
	_meilenstein_liste.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for i in range(5):
		var zeile := PanelContainer.new()
		zeile.custom_minimum_size = Vector2(1180, 82)
		zeile.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.09, 0.09, 0.15, 1.0), Color(0.32, 0.34, 0.46), 3, 14))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		zeile.add_child(h)
		var ico := TextureRect.new()
		ico.texture = TextureManager.get_texture("nav_level")
		ico.custom_minimum_size = Vector2(52, 52)
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		h.add_child(ico)
		var nr := Label.new()
		nr.custom_minimum_size = Vector2(130, 0)
		nr.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		nr.label_settings = host._make_label_settings(38, Color(1.0, 0.90, 0.45), 7)
		h.add_child(nr)
		var xp := Label.new()
		xp.custom_minimum_size = Vector2(360, 0)
		xp.label_settings = host._make_label_settings(28, Color(0.88, 0.94, 0.99), 5)
		h.add_child(xp)
		var lohn := Label.new()
		lohn.label_settings = host._make_label_settings(28, Color(0.96, 0.86, 0.55), 5)
		h.add_child(lohn)
		_meilenstein_liste.add_child(zeile)
	seite.add_child(_meilenstein_liste)
	return seite


func _build_erfolge() -> Control:
	var seite := VBoxContainer.new()
	seite.name = "SeiteErfolge"
	seite.set_anchors_preset(Control.PRESET_FULL_RECT)
	seite.alignment = BoxContainer.ALIGNMENT_CENTER
	seite.add_theme_constant_override("separation", 10)
	var titel := Label.new()
	titel.text = "ERFOLGE"
	titel.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	titel.label_settings = host._make_label_settings(32, Color(0.99, 0.86, 0.35), 6)
	seite.add_child(titel)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for i in range(ACH.DEFS.size()):
		grid.add_child(_erfolg_karte(i))
	seite.add_child(grid)
	return seite


func _erfolg_karte(i: int) -> Control:
	var d: Dictionary = ACH.DEFS[i]
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(370, 126)
	p.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.09, 0.09, 0.15, 1.0), Color(0.30, 0.32, 0.44), 3, 14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	var ico := TextureRect.new()
	ico.texture = TextureManager.get_texture("ach_medal")
	ico.custom_minimum_size = Vector2(34, 34)
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.add_child(ico)
	var name_l := Label.new()
	name_l.text = str(d["name"])
	name_l.label_settings = host._make_label_settings(21, Color(0.94, 0.96, 1.0), 4)
	h.add_child(name_l)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(330, 16)
	bar.show_percentage = false
	bar.max_value = float(d["ziel"])
	bar.add_theme_stylebox_override("background", host._comic_panel_sb(Color(0.14, 0.14, 0.20, 1.0), Color(0.26, 0.28, 0.38), 2, 8))
	bar.add_theme_stylebox_override("fill", host._comic_panel_sb(Color(0.55, 0.86, 0.45, 1.0), Color(0.80, 1.0, 0.70), 2, 8))
	v.add_child(bar)
	var wert := Label.new()
	wert.label_settings = host._make_label_settings(19, Color(0.80, 0.84, 0.90), 4)
	v.add_child(wert)
	_ach_balken.append(bar)
	_ach_werte.append(wert)
	return p


# ---------------------------------------------------------------- Logik
func _set_tab(t: String) -> void:
	_tab = t
	for k in _seiten.keys():
		(_seiten[k] as Control).visible = str(k) == t
	for k in _tab_buttons.keys():
		var b: Button = _tab_buttons[k]
		var an: bool = str(k) == t
		b.modulate = Color(1.35, 1.30, 0.80) if an else Color(0.72, 0.74, 0.82)
	print("[LEVELSEITE][TAB] aktiv=%s vorhanden=%s" % [t, str(_seiten.has(t))])


func _on_zurueck() -> void:
	host._close_pages()
	host.show_start_screen()
	print("[LEVELSEITE][ZURUECK] ok=true seite_sichtbar=false")


func _refresh_level_page() -> void:
	if host.level_page == null or not is_instance_valid(host.level_page):
		return
	var gm = host.game_manager
	var lvl: int = int(gm.p_level)
	var xp: int = int(gm.p_xp)
	var need: int = int(gm.call("level_need"))
	var gold: int = int(gm.gold)
	var gems: int = int(gm.get("gems"))
	if _kopf_label != null:
		_kopf_label.text = "LEVEL %d" % lvl
	if _xp_bar != null:
		_xp_bar.max_value = float(maxi(1, need))
		_xp_bar.value = float(clampi(xp, 0, need))
	if _xp_text != null:
		# v1.77 (F): Vorlage ueber Loc.fmt, damit die Zeile auch englisch kommt
		# (vorher hart deutsch: "%s / %s XP · noch %s bis Level %d").
		_xp_text.text = Loc.fmt("%s / %s XP   ·   noch %s bis Level %d", [
			Economy.fmt(xp), Economy.fmt(need), Economy.fmt(maxi(0, need - xp)), lvl + 1])
		_xp_text.set_meta("loc_fmt", true)
	if _gold_label != null:
		_gold_label.text = Economy.fmt(gold)
	if _gems_label != null:
		_gems_label.text = str(gems)
	print("[LEVELSEITE][KOPF] level=%d xp=%d need=%d gold=%d gems=%d" % [lvl, xp, need, gold, gems])

	if _meilenstein_liste != null:
		for i in range(_meilenstein_liste.get_child_count()):
			var zeile: PanelContainer = _meilenstein_liste.get_child(i)
			var h: HBoxContainer = zeile.get_child(0)
			var n: int = lvl + i
			(h.get_child(1) as Label).text = "LV %d" % n
			(h.get_child(2) as Label).text = "%s XP" % Economy.fmt(int(gm.call("level_need", n)))
			(h.get_child(3) as Label).text = "6 000 Gold + 12 ◆"
	print("[LEVELSEITE][LISTE] eintraege=5 naechstes=level%d need=%d" % [
		lvl + 1, int(gm.call("level_need", lvl + 1))])

	var frei_n: int = 0
	for i in range(ACH.DEFS.size()):
		var d: Dictionary = ACH.DEFS[i]
		var id: String = str(d["id"])
		var eintrag: Dictionary = (gm.ach as Dictionary).get(id, { "wert": 0, "frei": false })
		var wert: int = int(eintrag.get("wert", 0))
		var frei: bool = bool(eintrag.get("frei", false))
		if frei:
			frei_n += 1
		if i < _ach_balken.size():
			(_ach_balken[i] as ProgressBar).value = float(mini(wert, int(d["ziel"])))
			(_ach_werte[i] as Label).text = ("GESCHAFFT  ·  +%d Gold" % int(d["gold"])) if frei else \
				("%s  ·  +%d Gold" % [ACH.fortschritt_text(d, wert), int(d["gold"])])
			(_ach_werte[i] as Label).add_theme_color_override("font_color",
				Color(0.70, 0.98, 0.62) if frei else Color(0.80, 0.84, 0.90))
	print("[ACHIEVEMENT][CHECK] frei=%d gesamt=%d" % [frei_n, ACH.DEFS.size()])
