# rolescreen.gd — v1.83 (Couch): "WER SPIELT?" vor dem Menue.
# Zwei Karten, gezeichnet ohne Texturen. Auswahl per Tipp oder ui_accept.
# Design: scratch/couch_ui_v183.md, Abschnitt 1.
extends CanvasLayer

signal gewaehlt(bildschirm: bool)

const KARTE_A := Rect2(230, 300, 700, 420)
const KARTE_B := Rect2(990, 300, 700, 420)
const FOKUS_GELB := Color(0.99, 0.80, 0.22)


class Pikto:
	extends Control
	var art: int = 0

	func _draw() -> void:
		var gelb := Color(0.99, 0.80, 0.22)
		var flaeche := Color(0.12, 0.15, 0.24)
		var rand := Color(0.05, 0.05, 0.10)
		if art == 0:
			# Handy mit Stick und Feuerknopf
			_rect(self, Rect2(72, 10, 96, 180), flaeche, gelb, 5.0)
			_rect(self, Rect2(100, 22, 40, 4), gelb, gelb, 0.0)
			Kreis.draw(self, Vector2(120, 96), 22, flaeche, gelb, 4.0)
			Kreis.draw(self, Vector2(120, 96), 9, gelb, gelb, 0.0)
			Kreis.draw(self, Vector2(120, 152), 18, Color(0.90, 0.35, 0.28), Color(0.90, 0.35, 0.28), 0.0)
		else:
			# Fernseher mit Welt darin
			_rect(self, Rect2(40, 45, 160, 100), flaeche, gelb, 6.0)
			_rect(self, Rect2(110, 145, 20, 13), flaeche, gelb, 2.0)
			_rect(self, Rect2(90, 158, 60, 8), flaeche, gelb, 2.0)
			draw_line(Vector2(52, 125), Vector2(188, 125), gelb, 3.0)
			_rect(self, Rect2(70, 107, 12, 18), Color(0.35, 0.65, 0.98), Color(0.35, 0.65, 0.98), 0.0)
			for i in range(3):
				var x: float = 110.0 + float(i) * 22.0
				var pts := PackedVector2Array([Vector2(x, 125), Vector2(x + 7, 109), Vector2(x + 14, 125)])
				draw_colored_polygon(pts, Color(0.90, 0.35, 0.28))
			Kreis.draw(self, Vector2(176, 70), 8, gelb, gelb, 0.0)

	static func _rect(c: CanvasItem, r: Rect2, fuell: Color, rand: Color, breite: float) -> void:
		c.draw_rect(r, fuell, true)
		if breite > 0.0:
			c.draw_rect(r, rand, false, breite)

	# Kreis-Helfer (draw_circle kann keinen Rand)
	static func kreis_r(c: CanvasItem, m: Vector2, r: float, fuell: Color, rand: Color, breite: float) -> void:
		c.draw_circle(m, r, fuell)
		if breite > 0.0:
			c.draw_arc(m, r, 0.0, TAU, 32, rand, breite, true)


class Kreis:
	# Damit der Aufruf oben lesbar bleibt: Kreis.draw(...)
	static func draw(c: CanvasItem, m: Vector2, r: float, fuell: Color, rand: Color, breite: float) -> void:
		c.draw_circle(m, r, fuell)
		if breite > 0.0:
			c.draw_arc(m, r, 0.0, TAU, 32, rand, breite, true)


var _karten: Array = []
var _world: Control = null   # v1.89: 1920x1080-Designflaeche, auf jede Bildschirmgroesse skaliert


func _ready() -> void:
	layer = 95
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.07, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)
	# v1.89: Inhalt in 1920x1080-Designflaeche -> auf jede Groesse skaliert+zentriert.
	_world = Control.new()
	_world.size = Vector2(1920, 1080)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)

	var titel := _label(Loc.t("WER SPIELT?"), 72, FOKUS_GELB, 12)
	titel.position = Vector2(0, 90)
	titel.size = Vector2(1920, 100)
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var unter := _label(Loc.t("Dieses Gerät ist was?"), 26, Color(0.88, 0.90, 0.88), 6)
	unter.position = Vector2(0, 200)
	unter.size = Vector2(1920, 44)
	unter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var fuss := _label(Loc.t("Tippe auf deine Rolle"), 24, Color(0.75, 0.78, 0.85), 4)
	fuss.position = Vector2(0, 960)
	fuss.size = Vector2(1920, 40)
	fuss.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_karten = [
		_karte(KARTE_A, 0, "SPIELER", "Dein Handy wird zum Controller. Du siehst nur dein HUD."),
		_karte(KARTE_B, 1, "BILDSCHIRM", "Dieses Gerät zeigt die Welt. Es spielt nicht mit."),
	]
	print("[COUCH][ROLLE] angeboten=2 karten=[spieler,bildschirm]")
	_fit()
	if not get_viewport().size_changed.is_connected(_fit):
		get_viewport().size_changed.connect(_fit)


func _label(text: String, groesse: int, farbe: Color, outline: int) -> Label:
	var l := Label.new()
	l.text = Loc.t(text)
	l.label_settings = UiStyle._make_label_settings(groesse, farbe, outline)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(l)
	return l


func _karte(r: Rect2, art: int, titel: String, text: String) -> Button:
	var b := Button.new()
	b.position = r.position
	b.size = r.size
	b.custom_minimum_size = r.size
	b.flat = false
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", _box(Color(0.10, 0.13, 0.23), Color(0.34, 0.41, 0.58)))
	b.add_theme_stylebox_override("hover", _box(Color(0.13, 0.17, 0.28), FOKUS_GELB))
	b.add_theme_stylebox_override("pressed", _box(Color(0.16, 0.21, 0.34), FOKUS_GELB))
	var fokus := StyleBoxFlat.new()
	fokus.bg_color = Color(0, 0, 0, 0)
	fokus.border_color = FOKUS_GELB
	fokus.set_border_width_all(6)
	fokus.set_corner_radius_all(6)
	fokus.set_expand_margin_all(8)
	b.add_theme_stylebox_override("focus", fokus)
	b.pressed.connect(func() -> void: _waehle(art == 1))
	b.mouse_entered.connect(func() -> void: b.grab_focus())
	_world.add_child(b)

	var p := Pikto.new()
	p.art = art
	p.position = Vector2(230, 24)
	p.size = Vector2(240, 200)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(p)

	var t := Label.new()
	t.text = Loc.t(titel)
	t.label_settings = UiStyle._make_label_settings(52, Color(1, 1, 1), 8)
	t.position = Vector2(0, 236)
	t.size = Vector2(r.size.x, 64)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t)

	var d := Label.new()
	d.text = Loc.t(text)
	d.label_settings = UiStyle._make_label_settings(24, Color(0.86, 0.88, 0.92), 4)
	d.position = Vector2(50, 304)
	d.size = Vector2(r.size.x - 100, 92)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(d)
	# Karte A bekommt den Startfokus (TV-Remote: sofort bedienbar)
	if art == 0:
		b.call_deferred("grab_focus")
	return b


func _box(fuell: Color, rand: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fuell
	sb.border_color = rand
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	return sb


func _waehle(bildschirm: bool) -> void:
	print("[COUCH][ROLLE] klick=%s" % ("bildschirm" if bildschirm else "spieler"))
	gewaehlt.emit(bildschirm)

func _fit() -> void:
	# v1.89: 1920x1080-Design uniform in den echten Viewport skalieren + zentrieren.
	# Deckt beliebige Handy-Seitenverhaeltnisse ab (16:9, 19.5:9, 20:9 ...).
	if _world == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var k: float = minf(vp.x / 1920.0, vp.y / 1080.0)
	_world.scale = Vector2(k, k)
	_world.position = Vector2((vp.x - 1920.0 * k) * 0.5, (vp.y - 1080.0 * k) * 0.5)
	print("[COUCH][FIT] vp=(%.0f,%.0f) k=%.3f" % [vp.x, vp.y, k])
