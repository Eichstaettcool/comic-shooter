extends RefCounted
# v1.74 (D/E): Kleine, prozedurale Effekt-Bausteine - KEINE Bilddateien.
#
# Alle Helfer erzeugen einen Knoten, animieren ihn und raeumen ihn selbst weg.
# Damit haben Bombe, Frost, Heilung und spaetere Effekte denselben Ablauf
# (Blitz -> Ring -> Partikel -> Shake) statt vier eigener halber Varianten.
#
# Benutzung:
#   const FX = preload("res://scripts/systems/fx_burst.gd")
#   FX.ring(this, global_position, Color(1.0, 0.7, 0.3), 270.0, 0.30)
#   FX.bildblitz(gm, Color(1, 1, 1), 0.35, 0.10)
#   FX.shake(gm, 8.0, 0.18)
#   FX.partikel(this, global_position, Color(1, 0.6, 0.2), 22, 270.0, 0.45)

# ---------------------------------------------------------------- Ring
# Gezeichneter Ring (weicher Rand), skaliert auf den ECHTEN Radius in Pixeln -
# damit deckt sich die Optik mit dem Schadensradius (270 px Bombe).
static func ring(eltern: Node, pos: Vector2, farbe: Color, radius_px: float, dauer: float,
		dicke_px: float = 10.0, z: int = 8) -> Node2D:
	if eltern == null or not is_instance_valid(eltern):
		return null
	var tex: Texture2D = _ring_textur()
	var s := Sprite2D.new()
	s.name = "FX_Ring"
	s.texture = tex
	s.modulate = farbe
	s.z_index = z
	s.position = pos - (eltern as Node2D).global_position if eltern is Node2D else pos
	s.scale = Vector2(0.05, 0.05)
	eltern.add_child(s)
	var ziel: float = maxf(0.05, (radius_px * 2.0) / float(tex.get_width()))
	var tw: Tween = s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "scale", Vector2(ziel, ziel), dauer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "modulate:a", 0.0, dauer * 0.9).set_delay(dauer * 0.35)
	tw.chain().tween_callback(s.queue_free)
	return s


static func _ring_textur() -> Texture2D:
	# 64 px Ring, 6 px Strich, weicher Rand - einmal gebaut, danach geteilt.
	if _ring_tex != null:
		return _ring_tex
	var g: int = 64
	var img := Image.create(g, g, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var mitte: float = float(g) * 0.5 - 0.5
	for y in range(g):
		for x in range(g):
			var d: float = Vector2(float(x) - mitte, float(y) - mitte).length()
			var innen: float = 24.0
			var aussen: float = 30.0
			if d >= innen and d <= aussen:
				var a: float = 1.0 - absf((d - (innen + aussen) * 0.5) / ((aussen - innen) * 0.5))
				img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	_ring_tex = ImageTexture.create_from_image(img)
	return _ring_tex


static var _ring_tex: Texture2D = null
static var _punkt_tex: Texture2D = null


static func _punkt_textur() -> Texture2D:
	if _punkt_tex != null:
		return _punkt_tex
	var g: int = 16
	var img := Image.create(g, g, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var mitte: float = float(g) * 0.5 - 0.5
	for y in range(g):
		for x in range(g):
			var d: float = Vector2(float(x) - mitte, float(y) - mitte).length()
			if d <= 7.0:
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d / 7.0, 0.0, 1.0)))
	_punkt_tex = ImageTexture.create_from_image(img)
	return _punkt_tex


# ---------------------------------------------------------------- Partikel
static func partikel(eltern: Node, pos: Vector2, farbe: Color, anzahl: int,
		radius_px: float, dauer: float, groesse: float = 6.0) -> Node2D:
	if eltern == null or not is_instance_valid(eltern):
		return null
	var p := CPUParticles2D.new()
	p.name = "FX_Partikel"
	p.amount = clampi(anzahl, 1, 48)
	p.one_shot = true
	p.emitting = true
	p.lifetime = dauer
	p.explosiveness = 0.92
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = Vector2(0, 240)
	p.initial_velocity_min = radius_px * 0.9
	p.initial_velocity_max = radius_px * 1.9
	p.scale_amount_min = groesse * 0.6
	p.scale_amount_max = groesse * 1.4
	p.color = farbe
	p.texture = _punkt_textur()
	var ramp := Gradient.new()
	ramp.set_color(0, farbe)
	ramp.set_color(1, Color(farbe.r, farbe.g, farbe.b, 0.0))
	p.color_ramp = ramp
	p.z_index = 9
	p.position = pos - (eltern as Node2D).global_position if eltern is Node2D else pos
	eltern.add_child(p)
	eltern.get_tree().create_timer(dauer + 0.35, true, false, true).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
	return p


# ---------------------------------------------------------------- Bildblitz
# Vollflaechiger Farbblitz ueber der Welt (Layer 120, unter HUD/Overlays).
static func bildblitz(gm: Node, farbe: Color, staerke: float, dauer: float) -> void:
	if gm == null or not is_instance_valid(gm):
		return
	var layer := CanvasLayer.new()
	layer.name = "FX_Blitz"
	layer.layer = 120
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = Color(farbe.r, farbe.g, farbe.b, 0.0)
	layer.add_child(rect)
	gm.add_child(layer)
	var tw: Tween = rect.create_tween()
	tw.tween_property(rect, "color:a", clampf(staerke, 0.0, 0.8), dauer * 0.25)
	tw.tween_property(rect, "color:a", 0.0, dauer * 0.75)
	tw.tween_callback(layer.queue_free)


# ---------------------------------------------------------------- Shake
# Kamera-Ruckeln: offset-Rauschen, faellt in `dauer` auf 0 zurueck.
static func shake(gm: Node, amplitude: float, dauer: float) -> void:
	if gm == null or not is_instance_valid(gm):
		return
	# v1.88 (B188-8): SCREEN EFFECTS AUS heisst auch kein Kamera-Ruckeln.
	# Vorher schuettelte die Bombe trotz ausgeschalteter Effekte (Zittern).
	if not bool(gm.get("bildschirm_effekte")):
		print("[FX][SHAKE] shake=false (einstellung)")
		return
	var cam = gm.get("camera")
	if cam == null or not is_instance_valid(cam):
		return
	var t: float = 0.0
	var schritt: float = 0.035
	while t < dauer:
		var rest: float = 1.0 - (t / maxf(dauer, 0.001))
		(cam as Camera2D).offset = Vector2(
			randf_range(-amplitude, amplitude) * rest,
			randf_range(-amplitude, amplitude) * rest)
		await gm.get_tree().create_timer(schritt, true, false, true).timeout
		t += schritt
	(cam as Camera2D).offset = Vector2.ZERO
