# handy_shop.gd — v1.84 (S2): Der Shop auf dem HANDY.
# Eigenes Overlay, gespeist aus dem Snapshot (`shop[slot] = {offen, angebote, muenzen}`).
# Kein Weltbild dahinter: der Hintergrund ist deckend.
#
# ORIENTIERUNG: Das Spiel laeuft ausschliesslich im QUERFORMAT
# (project.godot: display/window/handheld/orientation = 4 = Sensor Landscape).
# Deshalb: drei Karten NEBENEINANDER, Kopfzeile (Titel, Muenzstand, Kaeufe) oben,
# WEITER unten ueber die volle Breite. Es gibt keinen Hochformat-Zweig.
extends Control

signal kauf_gewuenscht(id: String)
signal weiter_gedrueckt()

const UiStyle = preload("res://scripts/ui/ui_style.gd")

const GRUEN := Color(0.18, 0.55, 0.36)
const GRAU := Color(0.22, 0.23, 0.27)
const ROT := Color(0.55, 0.20, 0.20)

var host: Node = null              # game_manager (labels, icons, log)
var daten: Dictionary = {}         # letzter Snapshot-Stand fuer diesen Sitz
var _muenzen_label: Label = null
var _kaeufe_label: Label = null
var _karten_box: HBoxContainer = null
var _weiter_knopf: Button = null
var _sig: String = ""
var _karten: Array = []
var _offen: bool = false


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_offsets_preset(Control.PRESET_FULL_RECT)


func _k() -> float:
	# Querformat: Skalierung an der kurzen Kante (1080-Hoehe = Faktor 1.2).
	var vp: Vector2 = get_viewport().get_visible_rect().size
	return clampf(minf(vp.y / 900.0, vp.x / 1600.0), 0.45, 1.60)


func ist_offen() -> bool:
	return _offen and visible


func open(d: Dictionary) -> void:
	if not is_inside_tree():
		return
	# Deckender Hintergrund: kein Weltbild dahinter (S2).
	if get_node_or_null("Hintergrund") == null:
		var bg: ColorRect = ColorRect.new()
		bg.name = "Hintergrund"
		bg.color = Color(0.03, 0.04, 0.07, 1.0)
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	if _karten_box == null or not is_instance_valid(_karten_box):
		_bauen()
	_offen = true
	visible = true
	aktualisieren(d)
	var ids: Array = []
	for a in (d.get("angebote", []) as Array):
		ids.append(str(a[0]))
	print("[HANDYSHOP][OFFEN] angebote=%d muenzen=%d ids=%s format=quer k=%.2f" % [
		ids.size(), int(d.get("muenzen", 0)), str(ids), _k()])


func schliessen() -> void:
	if not _offen:
		return
	_offen = false
	visible = false
	print("[HANDYSHOP][ZU] grund=snapshot offen=false")


func aktualisieren(d: Dictionary) -> void:
	daten = d
	if _muenzen_label == null:
		return
	_muenzen_label.text = "%d" % int(d.get("muenzen", 0))
	_kaeufe_label.text = "KAEUFE: %d" % int(d.get("kaeufe", 0))
	# Angebote: nur neu bauen, wenn sich etwas Gezeigtes aendert (sonst flackert
	# es bei 20 Snapshots/s und verschluckt Tipps).
	var sig: String = "%d|%d|" % [int(d.get("muenzen", 0)), int(d.get("kaeufe", 0))]
	for a in (d.get("angebote", []) as Array):
		sig += "%s:%d:%d;" % [str(a[0]), int(a[1]), int(a[3]) if a.size() > 3 else 0]
	if sig == _sig:
		_muenz_farben()
		return
	_sig = sig
	_karten_bauen(d)
	_muenz_farben()


func _muenz_farben() -> void:
	# Bezahlbarkeit faerbt die Preiszeilen - ohne Neuaufbau.
	var geld: int = int(daten.get("muenzen", 0))
	for i in range(_karten.size()):
		var k: Dictionary = _karten[i]
		var preis: int = int(k["preis"])
		var lbl: Label = k["preis_label"]
		if lbl == null or not is_instance_valid(lbl):
			continue
		if bool(k["gekauft"]):
			lbl.text = "GEKAUFT"
			lbl.label_settings = UiStyle._make_label_settings(int(30.0 * _k()), Color(0.62, 0.65, 0.70), 4)
		elif geld < preis:
			lbl.text = "%d MUENZEN  (zu wenig)" % preis
			lbl.label_settings = UiStyle._make_label_settings(int(30.0 * _k()), Color(0.98, 0.55, 0.48), 4)
		else:
			lbl.text = "%d MUENZEN" % preis
			lbl.label_settings = UiStyle._make_label_settings(int(30.0 * _k()), Color(1.0, 0.90, 0.55), 4)


func _bauen() -> void:
	var k: float = _k()
	var rand: MarginContainer = MarginContainer.new()
	rand.name = "Rand"
	rand.set_anchors_preset(Control.PRESET_FULL_RECT)
	rand.add_theme_constant_override("margin_left", int(30.0 * k))
	rand.add_theme_constant_override("margin_right", int(30.0 * k))
	rand.add_theme_constant_override("margin_top", int(18.0 * k))
	rand.add_theme_constant_override("margin_bottom", int(18.0 * k))
	add_child(rand)

	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.name = "Spalte"
	spalte.add_theme_constant_override("separation", int(14.0 * k))
	rand.add_child(spalte)

	# Kopfzeile: Titel, Muenzstand, Kaeufe in EINER Zeile (Querformat).
	var kopf: HBoxContainer = HBoxContainer.new()
	kopf.name = "Kopf"
	kopf.alignment = BoxContainer.ALIGNMENT_CENTER
	kopf.add_theme_constant_override("separation", int(22.0 * k))
	spalte.add_child(kopf)

	var titel: Label = Label.new()
	titel.text = "SHOP"
	titel.label_settings = UiStyle._make_label_settings(int(64.0 * k), Color(0.55, 0.95, 1.0), int(9.0 * k))
	kopf.add_child(titel)

	var muenz_bild: TextureRect = TextureRect.new()
	muenz_bild.texture = TextureManager.get_texture("icon_coin")
	muenz_bild.custom_minimum_size = Vector2(46.0 * k, 46.0 * k)
	muenz_bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	muenz_bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kopf.add_child(muenz_bild)

	_muenzen_label = Label.new()
	_muenzen_label.text = "0"
	_muenzen_label.label_settings = UiStyle._make_label_settings(int(50.0 * k), Color(1.0, 0.85, 0.25), int(8.0 * k))
	kopf.add_child(_muenzen_label)

	_kaeufe_label = Label.new()
	_kaeufe_label.text = "KAEUFE: 3"
	_kaeufe_label.label_settings = UiStyle._make_label_settings(int(34.0 * k), Color(0.82, 0.86, 0.90), 4)
	kopf.add_child(_kaeufe_label)

	# Drei Karten nebeneinander.
	_karten_box = HBoxContainer.new()
	_karten_box.name = "Karten"
	_karten_box.add_theme_constant_override("separation", int(16.0 * k))
	_karten_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_karten_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spalte.add_child(_karten_box)

	_weiter_knopf = UiStyle._make_styled_button("WEITER", Color(0.26, 0.48, 0.92), int(40.0 * k))
	_weiter_knopf.custom_minimum_size = Vector2(0.0, 88.0 * k)
	_weiter_knopf.pressed.connect(_on_weiter)
	spalte.add_child(_weiter_knopf)


func _karten_bauen(d: Dictionary) -> void:
	if _karten_box == null or not is_instance_valid(_karten_box):
		return
	var k: float = _k()
	for kind in _karten_box.get_children():
		_karten_box.remove_child(kind)
		kind.queue_free()
	_karten.clear()
	var angebote: Array = d.get("angebote", [])
	if angebote.is_empty():
		var leer: Label = Label.new()
		leer.text = "KEIN ANGEBOT"
		leer.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		leer.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
		leer.label_settings = UiStyle._make_label_settings(int(34.0 * k), Color(0.75, 0.78, 0.82), 4)
		_karten_box.add_child(leer)
		return
	for a in angebote:
		var id: String = str(a[0])
		var preis: int = int(a[1])
		var rabatt: int = int(a[2]) if a.size() > 2 else 0
		var gekauft: bool = a.size() > 3 and int(a[3]) == 1
		var farbe: Color = GRAU
		if not gekauft:
			farbe = GRUEN if int(d.get("muenzen", 0)) >= preis else ROT
		var knopf: Button = UiStyle._make_styled_button("", farbe, int(36.0 * k))
		knopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		knopf.size_flags_vertical = Control.SIZE_EXPAND_FILL
		knopf.custom_minimum_size = Vector2(0.0, 190.0 * k)
		knopf.disabled = gekauft
		if gekauft:
			# Gekauft muss man SEHEN: grauer Rahmen, kein Gruen.
			var sb: StyleBoxFlat = UiStyle._hud_comic_sb(0.55, Color(0.42, 0.44, 0.48), int(18.0 * k), int(14.0 * k))
			for st in ["normal", "disabled", "hover", "pressed"]:
				knopf.add_theme_stylebox_override(st, sb)
		knopf.pressed.connect(_on_karte.bind(id))
		_karten_box.add_child(knopf)

		var innen: VBoxContainer = VBoxContainer.new()
		innen.set_anchors_preset(Control.PRESET_FULL_RECT)
		innen.offset_left = 14.0 * k
		innen.offset_right = -14.0 * k
		innen.offset_top = 10.0 * k
		innen.offset_bottom = -10.0 * k
		innen.alignment = BoxContainer.ALIGNMENT_CENTER
		innen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		knopf.add_child(innen)

		# Icon: dasselbe Bild wie der Bildschirm, damit man die Ware erkennt.
		var icon_key: String = ""
		if host != null and host.has_method("shop_icon_key"):
			icon_key = str(host.call("shop_icon_key", id))
		if icon_key != "":
			var ic: TextureRect = TextureRect.new()
			ic.texture = TextureManager.textures.get(icon_key, TextureManager.textures.get("chest"))
			ic.custom_minimum_size = Vector2(96.0 * k, 96.0 * k)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			innen.add_child(ic)

		var nm: Label = Label.new()
		nm.text = _label_fuer(id) + ("\n-%d%%" % rabatt if rabatt > 0 else "")
		nm.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.label_settings = UiStyle._make_label_settings(int(40.0 * k), Color(1, 1, 1), 5)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		innen.add_child(nm)

		var pr: Label = Label.new()
		pr.text = "%d MUENZEN" % preis
		pr.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		pr.label_settings = UiStyle._make_label_settings(int(30.0 * k), Color(1.0, 0.90, 0.55), 4)
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		innen.add_child(pr)

		_karten.append({"id": id, "preis": preis, "gekauft": gekauft, "preis_label": pr})


func _label_fuer(id: String) -> String:
	if host != null and host.has_method("shop_item_label"):
		var t: String = str(host.call("shop_item_label", id))
		if t != "":
			return t
	return id.to_upper()


func _on_karte(id: String) -> void:
	print("[HANDYSHOP][TIPP] item=%s muenzen=%d" % [id, int(daten.get("muenzen", 0))])
	kauf_gewuenscht.emit(id)


func _on_weiter() -> void:
	print("[HANDYSHOP][WEITER] gedrueckt=true")
	weiter_gedrueckt.emit()
