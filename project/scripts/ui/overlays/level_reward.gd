class_name LevelRewardOverlay
extends Control

# v1.71 (D2): Abhol-Animation fuer pendent Level-Ups auf der Startseite.
# Ablauf (rund 2,6 s): Schleier dunkel -> Karte "LEVEL UP!" federt auf ->
# Gold/Diamanten zaehlen hoch (tween_method, ~1,4 s) -> Funken -> ABHOLEN-Knopf
# schliesst. Die BUCHUNG ist bereits vor dem Start passiert
# (ui_manager._on_levelup_claim_pressed -> claim_pending_levelups), der Knopf
# bestaetigt nur. Instanz raeumt sich selbst ab.
#
# Belegzeilen:
#   [LEVELUP][ANIM] offen=true ups=… gold=… gems=… dauer=…
#   [LEVELUP][ANIM] ende=true freigabe=true
#   [LEVELUP][ANIM] doppelt blockiert vorhanden=…   (zweiter Klick)

var host: Node = null
var fertig: bool = false
var _scrim: ColorRect = null
var _karte: PanelContainer = null
var _gold_label: Label = null
var _gems_label: Label = null
var _level_label: Label = null
var _btn: Button = null
var _funken: Array = []

const DAUER_ZAEHLEN := 1.4
const DAUER_FADE := 0.4


func setup(p_host: Node, level_neu: int, ups: int, gold_aus: int, gems_aus: int) -> void:
	host = p_host
	name = "LevelReward_%d" % level_neu
	position = Vector2.ZERO
	var vp: Vector2 = Vector2(1920, 1080)
	if host != null and host.get_viewport() != null:
		vp = host.get_viewport().get_visible_rect().size
	size = vp
	custom_minimum_size = vp
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 70

	_scrim = ColorRect.new()
	_scrim.color = Color(0.02, 0.02, 0.04, 0.0)
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scrim)

	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mitte)

	_karte = PanelContainer.new()
	_karte.custom_minimum_size = Vector2(780, 500)
	_karte.pivot_offset = Vector2(390, 250)
	_karte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_karte.add_theme_stylebox_override("panel",
		host._comic_panel_sb(Color(0.12, 0.10, 0.16, 0.98), Color(1.0, 0.82, 0.30), 6, 16))
	mitte.add_child(_karte)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 12)
	_karte.add_child(col)

	var titel := Label.new()
	titel.text = "LEVEL UP!"
	titel.label_settings = host._make_label_settings(46, Color(1.0, 0.86, 0.35), 10)
	titel.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(titel)

	_level_label = Label.new()
	_level_label.label_settings = host._make_label_settings(34, Color(0.86, 0.92, 0.98), 6)
	_level_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_level_label)

	_gold_label = Label.new()
	_gold_label.label_settings = host._make_label_settings(40, Color(1.0, 0.90, 0.5), 8)
	_gold_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_gold_label)

	_gems_label = Label.new()
	_gems_label.label_settings = host._make_label_settings(40, Color(0.55, 0.92, 1.0), 8)
	_gems_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_gems_label)

	var hinweis := Label.new()
	hinweis.text = "AUTOMATISCH GUTGESCHRIEBEN"
	hinweis.label_settings = host._make_label_settings(20, Color(0.62, 0.66, 0.74), 4)
	hinweis.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(hinweis)

	_btn = host._make_pixel_button("ABHOLEN", Color(0.72, 0.52, 0.06), 30)
	_btn.custom_minimum_size = Vector2(420, 84)
	_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_btn.pressed.connect(_schliessen)
	col.add_child(_btn)

	# Funken: zwölf kleine Zeichen, die nach aussen fliegen
	for i in range(12):
		var f := Label.new()
		f.text = "◆" if i % 3 == 0 else ("✦" if i % 3 == 1 else "★")
		f.label_settings = host._make_label_settings(28, Color(1.0, 0.9, 0.55), 6)
		f.set_anchors_preset(Control.PRESET_CENTER)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.modulate = Color(1, 1, 1, 0)
		add_child(f)
		_funken.append(f)

	_level_label.text = "LEVEL %d  →  LEVEL %d" % [level_neu - ups, level_neu]
	_gold_label.text = "+0 GOLD"
	_gems_label.text = "+0 ◆"
	print("[LEVELUP][ANIM] offen=true ups=%d gold=%d gems=%d dauer=%.1f buchung=vorher_erfolgt" % [
		ups, gold_aus, gems_aus, 0.34 + DAUER_ZAEHLEN + DAUER_FADE])
	# Aufzaehler (Buchung ist geschehen - hier steht nur die Anzeige)
	var t := create_tween()
	t.tween_method(func(v: float):
		_gold_label.text = "+%s GOLD" % Economy.fmt(int(round(gold_aus * v)))
		_gems_label.text = "+%d ◆" % int(round(gems_aus * v)),
		0.0, 1.0, DAUER_ZAEHLEN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func start() -> void:
	# Kurze Kette statt Timer (gleiche Struktur wie chal_reward).
	SoundManager.play("levelup")
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(_scrim, "color", Color(0.02, 0.02, 0.04, 0.74), 0.22)
	t.tween_property(_karte, "scale", Vector2(1.0, 1.0), 0.34).from(Vector2(0.55, 0.55)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain()
	var mitte: Vector2 = size * 0.5
	for i in range(_funken.size()):
		var f: Label = _funken[i]
		var a: float = TAU * float(i) / float(_funken.size())
		var ziel: Vector2 = mitte + Vector2(cos(a), sin(a)) * randf_range(240.0, 360.0)
		var t2 := create_tween()
		t2.set_parallel(true)
		t2.tween_property(f, "position", ziel, 0.8).set_delay(0.15 + 0.03 * float(i)) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t2.tween_property(f, "modulate", Color(1, 1, 1, 0.0), 0.8).set_delay(0.15 + 0.03 * float(i))
		f.position = mitte


func _schliessen() -> void:
	if fertig:
		return
	fertig = true
	var t := create_tween()
	t.tween_property(_scrim, "color", Color(0.02, 0.02, 0.04, 0.0), DAUER_FADE)
	var t2 := create_tween()
	t2.tween_property(_karte, "modulate", Color(1, 1, 1, 0.0), DAUER_FADE)
	t2.chain().tween_callback(func() -> void:
		print("[LEVELUP][ANIM] ende=true freigabe=true")
		queue_free())
