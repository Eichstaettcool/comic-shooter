class_name ChalRewardOverlay
extends Control

# v1.70 (A3): Belohnungs-Animation, wenn eine Aufgabe nach ERLEDIGT springt.
# Ablauf (rund 2,2 s): Schleier dunkel -> Karte mit Motiv und "+N DIAMANTEN"
# federt auf -> Funken fliegen nach aussen -> alles blendet aus und gibt den
# Tipp wieder frei. Kein Timer im Spiel, nur Tween-Ketten; die Instanz raeumt
# sich selbst ab (queue_free nach dem letzten Tween).
#
# Belegzeilen:
#   [CHAL][ANIM] id=... grund=erledigt einmal=true
#   [CHAL][ANIM] id=... uebersprungen=true grund=schon_gezeigt

var host: Node = null
var id: String = ""
var fertig: bool = false
var _scrim: ColorRect = null
var _karte: PanelContainer = null
var _funken: Array = []

const DAUER_HOLD := 1.05
const DAUER_FADE := 0.35


func setup(p_host: Node, p_id: String, titel: String, gems: int, icon: Texture2D) -> void:
	host = p_host
	id = p_id
	name = "ChalReward_" + p_id
	# WICHTIG: Die Instanz haengt NICHT in einem Container (sonst legt der
	# Container Groesse und Position fest und der Schleier deckt nur eine Ecke).
	# Sie wird direkt unter ui_manager gehaengt und hier auf die Canvas-Groesse
	# gesetzt.
	position = Vector2.ZERO
	var vp: Vector2 = Vector2(1920, 1080)
	if host != null and host.get_viewport() != null:
		vp = host.get_viewport().get_visible_rect().size
	size = vp
	custom_minimum_size = vp
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 60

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
	_karte.custom_minimum_size = Vector2(720, 420)
	_karte.pivot_offset = Vector2(360, 210)
	_karte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_karte.add_theme_stylebox_override("panel",
		host._comic_panel_sb(Color(0.10, 0.13, 0.18, 0.98), Color(0.55, 0.95, 0.65), 6, 16))
	mitte.add_child(_karte)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 10)
	_karte.add_child(col)

	var oben := Label.new()
	oben.text = "AUFGABE GESCHAFFT"
	oben.label_settings = host._make_label_settings(30, Color(0.62, 1.0, 0.72), 8)
	oben.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(oben)

	var icon_wrap := HBoxContainer.new()
	icon_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(icon_wrap)
	var tr := TextureRect.new()
	tr.texture = icon
	tr.custom_minimum_size = Vector2(160, 160)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_wrap.add_child(tr)

	var tname := Label.new()
	tname.text = titel
	tname.label_settings = host._make_label_settings(34, Color(1.0, 0.88, 0.45), 8)
	tname.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(tname)

	var belohnung := Label.new()
	belohnung.text = "+%d  ◆  DIAMANTEN" % gems
	belohnung.label_settings = host._make_label_settings(44, Color(0.55, 0.92, 1.0), 10)
	belohnung.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(belohnung)

	# Funken: acht kleine Rauten, die nach aussen fliegen
	for i in range(10):
		var f := Label.new()
		f.text = "◆" if i % 2 == 0 else "✦"
		f.label_settings = host._make_label_settings(26, Color(1.0, 0.92, 0.55), 6)
		f.set_anchors_preset(Control.PRESET_CENTER)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.modulate = Color(1, 1, 1, 0)
		add_child(f)
		_funken.append(f)

	print("[CHAL][ANIM] id=%s grund=erledigt einmal=true dauer=%.1f" % [id, 0.6 + DAUER_HOLD + DAUER_FADE])


func start() -> void:
	# Wird nach dem Einhaengen gerufen (ui_manager). Kurze Kette statt Timer.
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(_scrim, "color", Color(0.02, 0.02, 0.04, 0.72), 0.22)
	t.tween_property(_karte, "scale", Vector2(1.0, 1.0), 0.34).from(Vector2(0.55, 0.55)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain()
	# Funken nach aussen
	var mitte: Vector2 = size * 0.5
	for i in range(_funken.size()):
		var f: Label = _funken[i]
		var a: float = TAU * float(i) / float(_funken.size())
		var ziel: Vector2 = mitte + Vector2(cos(a), sin(a)) * randf_range(220.0, 330.0)
		var t2 := create_tween()
		t2.set_parallel(true)
		t2.tween_property(f, "position", ziel, 0.75).set_delay(0.12 + 0.02 * float(i)) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t2.tween_property(f, "modulate", Color(1, 1, 1, 0.0), 0.75).set_delay(0.12 + 0.02 * float(i))
		f.position = mitte
	# Ausblenden
	var t3 := create_tween()
	t3.set_parallel(true)
	t3.tween_property(_scrim, "color", Color(0.02, 0.02, 0.04, 0.0), DAUER_FADE).set_delay(0.5 + DAUER_HOLD)
	t3.tween_property(_karte, "modulate", Color(1, 1, 1, 0.0), DAUER_FADE).set_delay(0.5 + DAUER_HOLD)
	t3.chain().tween_callback(_fertig_melden)


func _fertig_melden() -> void:
	fertig = true
	print("[CHAL][ANIM] id=%s ende=true freigabe=true" % id)
	queue_free()
