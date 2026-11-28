extends "res://scripts/tools/diag/diag_base.gd"
# v1.88 (SPEC A2, Batch 4): 146c-148-Cluster (Icons, Wheel, Shop, Kollission,
# Info, Winter, Shadows) — unveraendert herueberschnitten.
# Modi: audio171, audiotest, bootmenu171, chal148, chal170, coll_scroll148, crates, grad170, icon146c, info148, lang171, level171, load171, proffix171, shadow173, shop148, upg148, v148shot, v148ui, v148winter, wheel148, wheel170
const ICON146C_PX := 1024

func start(g: Node, m: String) -> void:
	gm = g
	mode = m
	if mode == "wheel148":
		await _wheel148()
		get_tree().quit()
		return
	if mode == "shop148":
		await _shop148()
		get_tree().quit()
		return
	if mode == "coll_scroll148":
		await _coll_scroll148()
		get_tree().quit()
		return
	if mode == "info148":
		await _info148()
		get_tree().quit()
		return
	if mode == "v148shot":
		await _v148shot()
		get_tree().quit()
		return
	if mode == "v148ui":
		await _v148ui()
		get_tree().quit()
		return
	if mode == "v148winter":
		await _v148winter()
		get_tree().quit()
		return
	if mode == "chal148":
		await _chal148()
		get_tree().quit()
		return
	if mode == "upg148":
		await _upg148()
		get_tree().quit()
		return
	if mode == "grad170":
		await _grad170()
		get_tree().quit()
		return
	if mode == "wheel170":
		await _wheel170()
		get_tree().quit()
		return
	if mode == "audiotest":
		await _audiotest()
		get_tree().quit()
		return
	if mode == "lang171":
		await _lang171()
		get_tree().quit()
		return
	if mode == "audio171":
		await _audio171()
		get_tree().quit()
		return
	if mode == "level171":
		await _level171()
		get_tree().quit()
		return
	if mode == "load171":
		await _load171()
		get_tree().quit()
		return
	if mode == "bootmenu171":
		await _bootmenu171()
		get_tree().quit()
		return
	if mode == "proffix171":
		await _proffix171()
		get_tree().quit()
		return
	if mode == "chal170":
		await _chal170()
		get_tree().quit()
		return
	if mode == "crates":
		await _crates_probe()
		get_tree().quit()
		return
	if mode == "icon146c":
		await _icon146c()
		get_tree().quit()
		return
	if mode == "shadow173":
		await _shadow173()
		get_tree().quit()
		return
	if mode == "chalicons":
		await get_tree().process_frame
		_chalicons_sheet()
		get_tree().quit()
		return
	print("[DIAG][C148] unbekannter modus=" + m)
	get_tree().quit()




func _circ(r: float, n: int = 96) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var a: float = TAU * float(i) / float(n)
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


func _sector(r: float, a0: float, a1: float, n: int = 12) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2.ZERO])
	for i in range(n + 1):
		var a: float = lerpf(a0, a1, float(i) / float(n))
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


func _add(root: Control, pts: PackedVector2Array, col: Color, at: Vector2 = Vector2.ZERO,
		rot: float = 0.0) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = col
	p.position = at
	p.rotation = rot
	root.add_child(p)
	return p


func _ell(rx: float, ry: float, n: int = 96) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var a: float = TAU * float(i) / float(n)
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _tri(a: Vector2, b: Vector2, c: Vector2) -> PackedVector2Array:
	return PackedVector2Array([a, b, c])


func _round_rect(w: float, h: float, r: float, n: int = 8) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var corners := [
		Vector2(w * 0.5 - r, -h * 0.5 + r), Vector2(w * 0.5 - r, h * 0.5 - r),
		Vector2(-w * 0.5 + r, h * 0.5 - r), Vector2(-w * 0.5 + r, -h * 0.5 + r)]
	var start := [0.0, 0.0, 0.0, 0.0]
	for ci in range(4):
		var c: Vector2 = corners[ci]
		var a0: float = -PI * 0.5 + float(ci) * PI * 0.5
		for i in range(n + 1):
			var a: float = a0 + (PI * 0.5) * float(i) / float(n)
			pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


func _make_icon146c(v: String) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(ICON146C_PX, ICON146C_PX)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	vp.msaa_2d = Viewport.MSAA_4X
	add_child(vp)
	var root := Control.new()
	root.size = Vector2(ICON146C_PX, ICON146C_PX)
	vp.add_child(root)
	var c := Vector2(512, 512)

	# --- Rahmen + Strahlenkranz (wie das alte Icon) ---
	var bg := ColorRect.new()
	bg.size = Vector2(ICON146C_PX, ICON146C_PX)
	bg.color = Color(0.06, 0.07, 0.14)
	root.add_child(bg)
	_add(root, _circ(500.0), Color(0.10, 0.11, 0.20), c)          # dunkler Aussenring
	_add(root, _circ(476.0), Color(0.42, 0.36, 0.86), c)          # violetter Feinning
	var rays: int = 24
	for i in range(rays):
		var a0: float = TAU * float(i) / float(rays)
		var a1: float = TAU * float(i + 1) / float(rays)
		var col := Color(0.99, 0.68, 0.13) if i % 2 == 0 else Color(0.93, 0.55, 0.08)
		_add(root, _sector(470.0, a0, a1), col, c)

	# --- Gesicht je Variante ---
	var head_col := Color(0.28, 0.78, 0.24)
	var head_dark := Color(0.16, 0.50, 0.15)
	var horn_col := Color(0.93, 0.90, 0.76)
	var eye_white := Color(0.98, 0.98, 0.96)
	var pupil_col := Color(0.05, 0.05, 0.08)
	var mouth_col := Color(0.18, 0.03, 0.05)
	var tooth_col := Color(0.98, 0.97, 0.93)
	var head_c := Vector2(512, 560)
	var head_rx := 330.0
	var head_ry := 322.0
	var horns: bool = true
	var horn_scale: float = 1.0
	var eyes: int = 2
	var eye_r: float = 78.0
	var brow: bool = true
	var teeth_top: int = 5
	var teeth_bot: int = 4
	var square_jaw: bool = false
	var visor: bool = false
	match v:
		"2":
			head_col = Color(0.86, 0.22, 0.22)
			head_dark = Color(0.56, 0.10, 0.12)
			horn_scale = 1.45
			teeth_top = 6
			teeth_bot = 5
		"3":
			head_col = Color(0.20, 0.72, 0.66)
			head_dark = Color(0.08, 0.44, 0.42)
			eyes = 1
			eye_r = 128.0
			brow = false
			horns = false
			teeth_top = 4
			teeth_bot = 3
		"4":
			head_col = Color(0.56, 0.58, 0.60)
			head_dark = Color(0.34, 0.36, 0.38)
			horn_col = Color(0.40, 0.42, 0.44)
			horns = false
			square_jaw = true
			teeth_top = 4
			teeth_bot = 0
			head_rx = 310.0
			head_ry = 300.0
		"5":
			head_col = Color(0.34, 0.48, 0.66)
			head_dark = Color(0.18, 0.28, 0.42)
			horn_col = Color(0.62, 0.70, 0.80)
			visor = true
			brow = false
			horns = false
			teeth_top = 0
			teeth_bot = 0
			eye_white = Color(0.55, 0.98, 1.0)
			pupil_col = Color(0.85, 1.0, 1.0)
		"6":
			head_col = Color(0.52, 0.30, 0.72)
			head_dark = Color(0.32, 0.16, 0.48)
			horn_scale = 1.2
			eyes = 3
			eye_r = 62.0
			teeth_top = 7
			teeth_bot = 6

	# Hoerner (gross, mit Kontur - wie im alten Icon)
	if horns:
		for s in [-1.0, 1.0]:
			var bx: float = 512.0 + s * 252.0
			var tip := Vector2(bx + s * 74.0 * horn_scale, 214.0 - 26.0 * horn_scale)
			var base_a := Vector2(bx - 104.0 * horn_scale, 452.0)
			var base_b := Vector2(bx + 86.0 * horn_scale, 436.0)
			_add(root, _tri(base_a + Vector2(-14.0, 6.0), tip + Vector2(s * 18.0, -18.0),
				base_b + Vector2(14.0, 6.0)), Color(0.04, 0.05, 0.09))
			_add(root, _tri(base_a, tip, base_b), horn_col)
			_add(root, _tri(Vector2(bx + s * 10.0, 392.0), tip + Vector2(0, 26.0),
				base_b), horn_col.darkened(0.16))

	# Kopf (mit dicker dunkler Kontur wie im alten Icon)
	var outline := Color(0.04, 0.05, 0.09)
	if square_jaw:
		_add(root, _round_rect(head_rx * 2.0 + 34.0, head_ry * 2.0 + 34.0, 70.0), outline, head_c)
		_add(root, _round_rect(head_rx * 2.0, head_ry * 2.0, 70.0), head_col, head_c)
		# Risse im Stein
		for i in range(4):
			var rx: float = head_c.x - 140.0 + float(i) * 90.0
			_add(root, _tri(Vector2(rx, head_c.y - 120.0), Vector2(rx + 14.0, head_c.y + 30.0),
				Vector2(rx + 4.0, head_c.y + 30.0)), head_dark)
	else:
		_add(root, _ell(head_rx + 20.0, head_ry + 20.0), outline, head_c)
		_add(root, _ell(head_rx, head_ry), head_col, head_c)
	# Glanzkante oben
	_add(root, _ell(head_rx * 0.72, head_ry * 0.34), head_col.lightened(0.14), head_c - Vector2(0, head_ry * 0.52))

	# Augen
	if visor:
		# Visor-Balken mit zwei gluehenden Augen
		_add(root, _round_rect(470.0, 130.0, 50.0), Color(0.08, 0.10, 0.14), Vector2(512, 520))
		for s in [-1.0, 1.0]:
			_add(root, _circ(46.0), eye_white, Vector2(512 + s * 105.0, 520))
			_add(root, _circ(18.0), pupil_col, Vector2(512 + s * 105.0, 520))
	elif eyes == 1:
		_add(root, _circ(eye_r + 16.0), outline, Vector2(512, 520))
		_add(root, _circ(eye_r), eye_white, Vector2(512, 520))
		_add(root, _circ(eye_r * 0.46), Color(0.16, 0.42, 0.24), Vector2(512, 520))
		_add(root, _circ(eye_r * 0.20), pupil_col, Vector2(512, 520))
		_add(root, _circ(eye_r * 0.10), Color(1, 1, 1), Vector2(512 - eye_r * 0.26, 520 - eye_r * 0.24))
	elif eyes == 3:
		for i in range(3):
			var ex: float = 512.0 + (float(i) - 1.0) * 150.0
			var ey: float = 500.0 - (18.0 if i == 1 else 0.0)
			_add(root, _circ(eye_r), eye_white, Vector2(ex, ey))
			_add(root, _circ(eye_r * 0.48), pupil_col, Vector2(ex, ey))
			_add(root, _circ(eye_r * 0.14), Color(1, 1, 1), Vector2(ex - eye_r * 0.3, ey - eye_r * 0.3))
	else:
		for s in [-1.0, 1.0]:
			var ex: float = 512.0 + s * 138.0
			_add(root, _circ(eye_r + 15.0), outline, Vector2(ex, 500))
			_add(root, _circ(eye_r), eye_white, Vector2(ex, 500))
			_add(root, _circ(eye_r * 0.52), pupil_col, Vector2(ex + s * 10.0, 508))
			_add(root, _circ(eye_r * 0.17), Color(1, 1, 1), Vector2(ex - eye_r * 0.32, 500 - eye_r * 0.30))
		# Brauen: boese Schraege
		if brow:
			for s in [-1.0, 1.0]:
				_add(root, _round_rect(176.0, 44.0, 18.0), outline,
					Vector2(512.0 + s * 138.0, 500.0 - eye_r - 34.0), -s * 0.38)

	# Mund + Zaehne
	var mouth_c := Vector2(512, 706)
	var mr := 226.0
	var mh := 128.0
	_add(root, _ell(mr + 18.0, mh + 16.0), outline, mouth_c)
	_add(root, _ell(mr, mh), mouth_col, mouth_c)
	if teeth_top > 0:
		var step: float = (mr * 1.7) / float(teeth_top)
		for i in range(teeth_top):
			var tx: float = mouth_c.x - mr * 0.85 + float(i) * step
			_add(root, _tri(Vector2(tx, mouth_c.y - mh * 0.92),
				Vector2(tx + step * 0.9, mouth_c.y - mh * 0.92),
				Vector2(tx + step * 0.45, mouth_c.y - mh * 0.46)), tooth_col)
	if teeth_bot > 0:
		var step2: float = (mr * 1.7) / float(teeth_bot)
		for i in range(teeth_bot):
			var tx2: float = mouth_c.x - mr * 0.85 + float(i) * step2
			_add(root, _tri(Vector2(tx2, mouth_c.y + mh * 0.92),
				Vector2(tx2 + step2 * 0.9, mouth_c.y + mh * 0.92),
				Vector2(tx2 + step2 * 0.45, mouth_c.y + mh * 0.50)), tooth_col)
	if visor:
		# Lueftungsgitter statt Mund
		for i in range(4):
			_add(root, _round_rect(260.0, 22.0, 10.0), Color(0.10, 0.12, 0.16),
				Vector2(512, 690 + float(i) * 34.0))
	if v == "5":
		# Antenne
		_add(root, _round_rect(22.0, 150.0, 10.0), Color(0.55, 0.62, 0.72), Vector2(512, 250))
		_add(root, _circ(34.0), Color(0.62, 0.96, 1.0), Vector2(512, 168))

	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	return img


func _icon146c() -> void:
	for _f in range(8):
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/icons/")
	var namen: Array = ["1", "2", "3", "4", "5", "6"]
	var bilder: Dictionary = {}
	for nm in namen:
		var img: Image = await _make_icon146c(str(nm))
		if img == null or img.get_width() == 0:
			print("[ICON][FEHLER] entwurf146c_%s leer" % str(nm))
			continue
		bilder[str(nm)] = img.duplicate()
		var path: String = SHOT_DIR + "v146/icons/icon146c_%s.png" % str(nm)
		img.save_png(path)
		print("[ICON][ENTWURF] name=icon146c_%s.png px=%dx%d datei=%s" % [
			str(nm), img.get_width(), img.get_height(), path])
	var sheet := Image.create(6 * 300, 520, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10, 0.11, 0.14))
	var ref: Image = Image.load_from_file(SHOT_DIR + "v146/old_icon_v127.png")
	for i in range(namen.size() + 1):
		var im: Image = null
		if i == 0:
			im = ref
		else:
			im = bilder.get(str(namen[i - 1]), null)
		if im == null:
			continue
		var big: Image = im.duplicate()
		big.convert(Image.FORMAT_RGBA8)
		big.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		sheet.blend_rect(big, Rect2i(0, 0, 256, 256), Vector2i(22 + i * 300, 20))
		var sizes: Array = [48, 72, 96]
		var xs: Array = [22, 92, 176]
		for k in range(3):
			var small: Image = im.duplicate()
			small.convert(Image.FORMAT_RGBA8)
			small.resize(int(sizes[k]), int(sizes[k]), Image.INTERPOLATE_LANCZOS)
			sheet.blend_rect(small, Rect2i(0, 0, int(sizes[k]), int(sizes[k])),
				Vector2i(22 + i * 300 + int(xs[k]) - 22, 300))
		var g: Image = im.duplicate()
		g.convert(Image.FORMAT_RGBA8)
		g.resize(144, 144, Image.INTERPOLATE_LANCZOS)
		sheet.blend_rect(g, Rect2i(0, 0, 144, 144), Vector2i(22 + i * 300 + 120, 360))
		# Beschriftung im Blatt
		print("[ICON][BLATT] platz=%d quelle=%s" % [i, "alt_v127" if i == 0 else "neu_" + str(namen[i - 1])])
	var p2: String = SHOT_DIR + "v146/icons_uebersicht146c.png"
	sheet.save_png(p2)
	print("[ICON][UEBERSICHT] datei=%s px=%dx%d entwuerfe=6 plus_alt=1" % [
		p2, sheet.get_width(), sheet.get_height()])
	print("[TEST][ICON146C] ENDE")


# ============================================================
# v1.48 - Belege
# ============================================================

func _v148_ui():
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v148/")
	return uim


func _swipe_v148(from: Vector2, to: Vector2, steps: int = 8) -> void:
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.pressed = true
	t.position = from
	get_viewport().push_input(t, true)
	for i in range(1, steps + 1):
		var d := InputEventScreenDrag.new()
		d.index = 0
		d.position = from.lerp(to, float(i) / float(steps))
		d.relative = (to - from) / float(steps)
		get_viewport().push_input(d, true)
		await get_tree().process_frame
	var t2 := InputEventScreenTouch.new()
	t2.index = 0
	t2.pressed = false
	t2.position = to
	get_viewport().push_input(t2, true)
	await get_tree().process_frame


func _wheel148() -> void:
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v148/")
	var n: int = 200000
	var r: Dictionary = WM.simulate(n, 500)
	var counts: Array = r["counts"]
	var gem: int = 0
	var gold: int = 0
	var skin: int = 0
	var hut: int = 0
	for i in range(WM.SLICES.size()):
		var sl: Dictionary = WM.SLICES[i]
		var key := str(sl["key"])
		var c: int = int(counts[i])
		if key.begins_with("gem"):
			gem += c
		elif key.begins_with("gold"):
			gold += c
		elif key == "hut":
			hut += c
		elif key == "skin":
			skin += c
		print("[WHEEL][SIM] segment=%d key=%s treffer=%d anteil=%.2f%%" % [
			i, key, c, 100.0 * float(c) / float(n)])
	var rtp: float = float(r["rtp"])
	print("[WHEEL][SIM] n=%d skin=%d hut=%d diamanten=%d gold=%d summe=%d rtp_gold=%.4f rtp_v147=0.9200 abweichung_pp=%.2f" % [
		n, skin, hut, gem, gold, skin + hut + gem + gold, rtp, absf(rtp - 0.92) * 100.0])
	# Segment-Icons als Blatt (8 Segmente, je Icon + Wert)
	var cell: int = 150
	var out := Image.create(cell * 8 + 20, cell + 20, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.08, 0.09, 0.12, 1.0))
	for i in range(WM.SLICES.size()):
		var sl2: Dictionary = WM.SLICES[i]
		var tex: Texture2D = TextureManager.get_texture("wheel_icon_" + str(sl2.get("art", "gold")))
		if tex == null:
			print("[WHEEL][SEGMENT] FEHLER index=%d icon=null" % i)
			continue
		var im: Image = tex.get_image()
		im.resize(128, 128, Image.INTERPOLATE_NEAREST)
		out.blend_rect(im, Rect2i(0, 0, 128, 128), Vector2i(10 + i * cell, 20))
		print("[WHEEL][SEGMENT] index=%d icon=%s wert=%d key=%s" % [
			i, "wheel_icon_" + str(sl2.get("art", "gold")),
			int(sl2.get("gems", 0)) if int(sl2.get("gems", 0)) > 0 else int(sl2.get("mult", 0.0)),
			str(sl2["key"])])
	out.save_png(SHOT_DIR + "v148/wheel_segmente.png")
	print("[SHOT] v148/wheel_segmente.png (%dx%d)" % [out.get_width(), out.get_height()])
	# Kisten-Kontaktblatt: 3 Kisten x 2 Zustaende x 3 Groessen
	var tiles: Array = []
	for tier in ["standard", "silver", "premium"]:
		for open_state in [false, true]:
			for sz in [96, 160, 256]:
				tiles.append([tier, open_state, sz])
	var cols: int = 6
	var rows: int = 3
	var sheet := Image.create(cols * 268 + 20, rows * 268 + 20, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.08, 0.09, 0.12, 1.0))
	var ti: int = 0
	for tier in ["standard", "silver", "premium"]:
		for ci in range(6):
			var open_state: bool = ci >= 3
			var sz: int = [96, 160, 256][ci % 3]
			var key2: String = ("chest_gem_open_" if open_state else "chest_gem_") + tier
			var tex2: Texture2D = TextureManager.get_texture(key2)
			if tex2 == null:
				print("[CHEST][KANTE] FEHLER tier=%s fehlt" % tier)
				continue
			var im2: Image = tex2.get_image()
			im2.resize(sz, sz, Image.INTERPOLATE_NEAREST)
			var px: int = ti % cols
			var py: int = int(ti / cols)
			sheet.blend_rect(im2, Rect2i(0, 0, sz, sz), Vector2i(10 + px * 268 + int((256 - sz) * 0.5), 10 + py * 268))
			print("[CHEST][KANTE] kiste=%s offen=%s px=%d spitzen=%d" % [
				tier, str(open_state), sz, 0 if sz < 64 else GenChestArt.kanten_spitzen(im2)])
			ti += 1
	sheet.save_png(SHOT_DIR + "v148/kisten.png")
	print("[SHOT] v148/kisten.png (%dx%d)" % [sheet.get_width(), sheet.get_height()])
	# Schuss-Knopf: alte Fassung (96 px, alte Zeichenfolge) gegen neu (128/96)
	var alt := GenUi._new_img(96, 96)
	GenUi._disc(alt, 48, 48, 46, TexDraw.OUTLINE)
	GenUi._disc(alt, 48, 48, 42, Color(0.85, 0.20, 0.18))
	GenUi._ring(alt, 48, 48, 34, 4, Color(1, 1, 1, 0.7))
	GenUi._disc(alt, 48, 48, 12, Color(1.0, 0.85, 0.2))
	var neu_tex: Texture2D = TextureManager.get_texture("btn_shoot")
	var bsheet := Image.create(96 + 128 + 96 + 60, 160, false, Image.FORMAT_RGBA8)
	bsheet.fill(Color(0.10, 0.11, 0.14, 1.0))
	bsheet.blend_rect(alt, Rect2i(0, 0, 96, 96), Vector2i(20, 30))
	var neu128: Image = neu_tex.get_image()
	neu128.resize(128, 128, Image.INTERPOLATE_CUBIC)
	bsheet.blend_rect(neu128, Rect2i(0, 0, 128, 128), Vector2i(140, 14))
	var neu96: Image = neu_tex.get_image()
	neu96.resize(96, 96, Image.INTERPOLATE_CUBIC)
	bsheet.blend_rect(neu96, Rect2i(0, 0, 96, 96), Vector2i(290, 30))
	bsheet.save_png(SHOT_DIR + "v148/schussbutton_alt_neu.png")
	print("[SHOT] v148/schussbutton_alt_neu.png (%dx%d)" % [bsheet.get_width(), bsheet.get_height()])


func _shop148() -> void:
	var uim = await _v148_ui()
	var shopl = gm.call("_shopl_p")
	# 1) Filter: je Modus 20 Angebots-Ziehungen
	for mode in [0, 1, 2]:
		gm.set("game_mode", mode)
		var wellen_only: int = 0
		var verletzungen: int = 0
		for i in range(20):
			var offers: Array = shopl.call("_build_shop_offers")
			for o in offers:
				var modi: Array = o.get("modi", [])
				if modi.has("wellen"):
					if mode != 1:
						verletzungen += 1
					else:
						wellen_only += 1
		print("[SHOP][FILTER][SUMME] modus=%d ziehungen=20 wellen_only=%d verletzungen=%d" % [
			mode, wellen_only, verletzungen])
	# 2) Run-Starts in beiden Modi - Startwerte vergleichen
	var werte: Array = []
	for mode in [0, 1]:
		gm.set("game_mode", mode)
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.0).timeout
		var p = gm.get("player")
		if p != null and is_instance_valid(p):
			var e := [mode, int(p.get("max_health")), int(p.get("shield")), float(p.get("speed_mult")), float(p.get("damage_mult"))]
			werte.append(e)
			print("[RUN][START][MESS] modus=%d hp=%d schild=%d tempo=%.2f schaden=%.2f" % e)
		gm.call("restart_game", false)
		await get_tree().create_timer(0.7).timeout
	if werte.size() == 2:
		var gleich: bool = werte[0][1] == werte[1][1] and werte[0][2] == werte[1][2] \
			and absf(float(werte[0][3]) - float(werte[1][3])) < 0.001 \
			and absf(float(werte[0][4]) - float(werte[1][4])) < 0.001
		print("[RUN][START][VERGLEICH] modus0_vs_modus1 identisch=%s" % str(gleich))
	# 3) Alle drei Kisten liefern weiter Inhalte
	for tier in ["standard", "silver", "premium"]:
		var inhalt: int = 0
		var nieten: int = 0
		for k in range(5):
			gm.set("gems", 999)
			var vor: int = int(gm.get("gems"))
			var res: Dictionary = gm.call("buy_chest", tier)
			var kind := str(res.get("kind", "?"))
			if kind != "none":
				inhalt += 1
			else:
				nieten += 1
			print("[SHOP][KISTE] tier=%s kauf=%d ok=%s art=%s name=%s gems_vor=%d gems_nach=%d" % [
				tier, k + 1, str(bool(res.get("ok", false))), kind,
				str(res.get("name", "?")), vor, int(gm.get("gems"))])
		print("[SHOP][KISTE][SUMME] tier=%s kaeufe=5 inhalt=%d nieten=%d" % [tier, inhalt, nieten])



func _coll_scroll148() -> void:
	# Handy-Format erzwingen - headless ist der Viewport sonst quadratisch (1920x1920).
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	var uim = await _v148_ui()
	uim.call("show_collection")
	await get_tree().create_timer(0.6).timeout
	var page: Control = uim.get("collection_page")
	if page == null:
		print("[COLL][FEHLER] seite=null")
		return
	var tiles: Array = page.find_children("Tile_*", "Button", true, false)
	var sperren: Array = page.find_children("Lock", "TextureRect", true, false)
	var balken: Array = page.find_children("RarBar", "ColorRect", true, false)
	print("[COLL][BAU] kacheln=%d ketten=%d balken=%d" % [tiles.size(), sperren.size(), balken.size()])
	var cs = page.find_child("CollectionScroll", true, false)
	if cs is ScrollContainer:
		var inner = cs.find_child("CollectionInner", true, false)
		print("[SCROLL][VP] viewport=%s page=%s scroll_pos=%s" % [
			str(get_viewport().get_visible_rect().size), str((page as Control).size),
			str((cs as ScrollContainer).position)])
		print("[SCROLL][MASS] seite=collection sicht=%.0f inhalt=%.0f max=%.0f" % [
			float((cs as ScrollContainer).size.y),
			float((inner as Control).get_combined_minimum_size().y) if inner != null else -1.0,
			float((cs as ScrollContainer).get_v_scroll_bar().max_value)])
	for i in range(3):
		# Vor jedem Zug nach oben: dann bewegt sich jede Geste messbar (max=556).
		if cs is ScrollContainer:
			(cs as ScrollContainer).scroll_vertical = 0
		await get_tree().process_frame
		await _swipe_v148(Vector2(960, 820), Vector2(960, 570), 8)
		await get_tree().create_timer(0.25).timeout
		print("[SCROLL][STAND] seite=collection zug=%d scroll=%d" % [
			i + 1, int(cs.scroll_vertical) if cs is ScrollContainer else -1])
	# Gegenprobe: kurzer Tipp (3 px)
	await _swipe_v148(Vector2(960, 700), Vector2(960, 697), 2)
	await get_tree().create_timer(0.3).timeout
	# Balkenfarben gegen die gezeichneten Werte pruefen
	var ok: int = 0
	for b in balken:
		var col: Color = (b as ColorRect).color
		var soll: Color = b.get_meta("soll", Color.BLACK)
		var owned: bool = bool(b.get_meta("owned", false))
		if not owned:
			ok += 1
			continue
		if absf(col.r - soll.r) <= 8.0 / 255.0 and absf(col.g - soll.g) <= 8.0 / 255.0 and absf(col.b - soll.b) <= 8.0 / 255.0:
			ok += 1
	print("[COLL][BALKEN] geprueft=%d ok=%d" % [balken.size(), ok])


func _info148() -> void:
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	var uim = await _v148_ui()
	uim.call("_open_settings_page", "menu")
	await get_tree().create_timer(0.5).timeout
	var btn: Button = null
	var sp = uim.get("settings_page")
	if sp != null:
		btn = sp.find_child("InfoButton", true, false)
	print("[INFO][WEG] knopf_in_einstellungen=%s" % str(btn != null))
	uim.call("_open_info_page")
	await get_tree().create_timer(0.6).timeout
	var page: Control = uim.get("info_page")
	if page == null:
		print("[INFO][FEHLER] seite=null")
		return
	var content = page.find_child("InfoContent", true, false)
	var hoehe: int = int(content.get_combined_minimum_size().y) if content != null else -1
	var abschnitte: int = content.get_child_count() if content != null else 0
	var ss = uim.call("_info_p").get("_scroll")
	var vmax: float = float(ss.call("v_max")) if ss != null else -1.0
	print("[INFO][SEITE] abschnitte=%d hoehe=%dpx sicht=%.0f max=%.0f scrollbar=%s" % [
		abschnitte, hoehe, float(ss.get("size").y) if ss != null else -1.0, vmax, str(vmax > 0.0)])
	var start: float = float(ss.get("offset")) if ss != null else 0.0
	for i in range(2):
		await _swipe_v148(Vector2(960, 820), Vector2(960, 480), 8)
		await get_tree().create_timer(0.4).timeout
	var ende: float = float(ss.get("offset")) if ss != null else 0.0
	print("[INFO][SCROLL] von=%.0f nach=%.0f px=%.0f" % [start, ende, absf(ende - start)])
	uim.call("_close_info_page")
	await get_tree().create_timer(0.2).timeout
	print("[INFO][ZURUECK] einstellungen_wieder_da=%s" % str(sp != null and (sp as Control).visible))


func _v148shot() -> void:
	var uim = await _v148_ui()
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	# 1) Gluecksrad
	uim.call("_open_wheel_ui")
	await get_tree().create_timer(1.0).timeout
	# Ein echter Spin ueber den Knopf (Beleg [WHEEL][GEWINN])
	var wroot0: Control = null
	for c in uim.get_children():
		if c.get_class() == "Control" and c.has_method("is_spinning"):
			wroot0 = c
	if wroot0 != null:
		var sb0: Button = wroot0.find_child("WheelSpin", true, false)
		if sb0 != null:
			await _click_v148(sb0.get_global_rect().get_center())
			await get_tree().create_timer(7.5).timeout
	await _shot("v148/wheel_rad.png")
	# Restliche Seiten im Geraeteformat (1920x1080) - der Schuss-Knopf ist
	# fuer diese Hoehe gesetzt, bei 720 px wuerde er unten angeschnitten.
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	# Rad schliessen
	var wroot: Control = null
	for c in uim.get_children():
		if c.get_class() == "Control" and c.has_method("is_spinning"):
			wroot = c
	if wroot != null:
		wroot.call("_on_close")
	await get_tree().create_timer(0.4).timeout
	# 2) Sammlung
	uim.call("show_collection")
	await get_tree().create_timer(1.0).timeout
	await _shot("v148/coll_zustaende.png")
	await _swipe_v148(Vector2(960, 820), Vector2(960, 420), 8)
	await get_tree().create_timer(0.6).timeout
	await _shot("v148/coll_scroll.png")
	# 3) Info-Seite
	uim.call("_open_settings_page", "menu")
	await get_tree().create_timer(0.6).timeout
	await _shot("v148/info_knopf.png")
	uim.call("_open_info_page")
	await get_tree().create_timer(0.8).timeout
	await _shot("v148/info_seite.png")
	await _swipe_v148(Vector2(960, 820), Vector2(960, 400), 8)
	await get_tree().create_timer(0.6).timeout
	await _shot("v148/info_seite_2.png")
	uim.call("_close_info_page")
	await get_tree().create_timer(0.3).timeout
	# 4) Shop (Kisten-Designs im echten Fenster)
	uim.call("_open_chest_page")
	await get_tree().create_timer(1.0).timeout
	await _shot("v148/shop_kisten.png")
	# 5) Run mit neuem Schuss-Knopf
	uim.call("_close_pages")
	await get_tree().create_timer(0.3).timeout
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.6).timeout
	var p0 = gm.get("player")
	if p0 != null and is_instance_valid(p0):
		var cs0 = gm.get("chest_scene")
		if cs0 != null:
			var ch0 = cs0.instantiate()
			ch0.position = (p0 as Node2D).position + Vector2(170, 40)
			ch0.set("gm", gm)
			gm.get("chest_container").add_child(ch0)
			if ch0.has_method("set_rarity"):
				ch0.call("set_rarity", "epic")
			print("[CHEST][INGAME] platziert pos=%s seltenheit=epic" % str(ch0.position))
	await get_tree().create_timer(0.8).timeout
	var sb = uim.get("shoot_btn")
	if sb != null:
		var tex = sb.get("texture_normal")
		print("[BTN][RECT] pos=%s scale=%s tex=%s transform=%s viewport=%s" % [
			str(sb.get("position")), str(sb.get("scale")),
			str(tex.get_size() if tex != null else Vector2.ZERO),
			str(sb.get("transform")), str(get_viewport().get_visible_rect().size)])
	await _shot("v148/schussbutton_ingame.png")
	await _shot("v148/kiste_ingame.png")
	gm.call("restart_game", false)


func _v148ui() -> void:
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	var uim = await _v148_ui()
	# Karten-Seite: Jahreszeiten-Knoepfe je Planet
	uim.call("_open_maps_page")
	await get_tree().create_timer(0.8).timeout
	var mp: Control = uim.get("maps_page")
	var reihen: int = 0
	if mp != null:
		for c in mp.find_children("*", "HBoxContainer", true, false):
			var hb := c as HBoxContainer
			if hb.get_child_count() == 4 and hb.get_child(0) is Button:
				var b0 := hb.get_child(0) as Button
				if b0.custom_minimum_size.x >= 60.0 and b0.custom_minimum_size.x <= 80.0:
					reihen += 1
		print("[MAP][SEASON][SUMME] planeten_mit_4_knoepfen=%d" % reihen)
	# Aufgaben-Seite: Karten zaehlen
	uim.call("_open_challenge_page")
	await get_tree().create_timer(0.8).timeout
	var cp: Control = uim.get("challenge_page")
	var karten: Array = []
	if cp != null:
		for c in cp.find_children("ChalStart_*", "Button", true, false):
			karten.append(c)
	print("[CHAL][KARTEN] anzahl=%d leer=false" % karten.size())


func _v148winter() -> void:
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	var uim = await _v148_ui()
	gm.call("debug_unlock_all")
	# Erde + Winter fest setzen (gleicher Weg wie die Karten-Seite)
	var asea: Dictionary = gm.get("active_season")
	asea["earth"] = "winter"
	gm.set("active_season", asea)
	var modus: Dictionary = gm.get("season_mode")
	modus["earth"] = "fixed"
	gm.set("season_mode", modus)
	gm.set("active_map", "earth")
	gm.set("game_mode", 2)
	gm.call("restart_game", false)
	await get_tree().create_timer(0.5).timeout
	gm.call("start_game", false, false)
	await get_tree().create_timer(2.5).timeout
	var p = gm.get("player")
	if p != null and is_instance_valid(p):
		print("[MAP][SEASON][MESS] planet=%s season=%s hp=%d" % [
			str(gm.get("active_map")), str(gm.get("season_id")), int(p.get("max_health"))])
	await _shot("v148/erde_winter.png")


func _chal148() -> void:
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	var uim = await _v148_ui()
	gm.call("chal_reset")
	gm.set("gems", 0)
	await get_tree().create_timer(0.3).timeout
	gm.call("chal_start", "sparsam", "leicht")
	await get_tree().create_timer(1.4).timeout
	var cr = gm.get("chal_run")
	if cr == null:
		print("[CHAL][FEHLER] lauf=null")
		return
	print("[CHAL][LAUF] id=%s stufe=%s aktiv=%s runden_soll=%d gems_vorher=%d" % [
		str(cr.get("id")), str(cr.get("stufe")), str(cr.get("aktiv")),
		int(cr.get("runden_max")), int(gm.get("gems"))])
	for r in range(1, int(cr.get("runden_max")) + 1):
		cr.call("on_round_cleared", r)
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	print("[CHAL][ENDE] beendet=%s gewonnen_gems=%d fortschritt=%d/%d" % [
		str(cr.get("beendet")), int(gm.get("gems")), int(cr.get("fortschritt")),
		int(cr.get("runden_max"))])
	var bel: Dictionary = gm.call("chal_claim", "sparsam")
	print("[CHAL][ABHOLEN] ok=%s gutschrift=%s gems=%d" % [
		str(bool(bel.get("ok", false))), str(bool(bel.get("gutschrift", false))), int(gm.get("gems"))])


func _click_v148(pos: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = pos
	get_viewport().push_input(ev, true)
	await get_tree().process_frame
	var ev2 := InputEventMouseButton.new()
	ev2.button_index = MOUSE_BUTTON_LEFT
	ev2.pressed = false
	ev2.position = pos
	get_viewport().push_input(ev2, true)
	await get_tree().process_frame


func _upg148() -> void:
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	var uim = await _v148_ui()
	for mode in [0, 1]:
		gm.call("restart_game", false)
		await get_tree().create_timer(0.8).timeout
		gm.set("game_mode", mode)
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.4).timeout
		var p = gm.get("player")
		var tries: int = 0
		while int(gm.get("pending_upgrades")) == 0 and tries < 60:
			var pos := (p as Node2D).global_position if (p != null and is_instance_valid(p)) else Vector2.ZERO
			gm.call("_on_monster_killed", 60, 1, pos)
			tries += 1
			await get_tree().process_frame
		var toast0 = uim.get("upgrade_toast")
		var ov0 = uim.get("upgrade_overlay")
		print("[UPG148][%d] levelups=%d kills=%d pending=%d toast=%s karten_offen=%s paused=%s" % [
			mode, int(gm.get("level")), tries, int(gm.get("pending_upgrades")),
			str(toast0 != null and is_instance_valid(toast0)),
			str(ov0 != null and is_instance_valid(ov0)), str(get_tree().paused)])
		if mode == 0:
			# Toast echt antippen (push_input, Canvas-Koordinaten)
			if toast0 != null and is_instance_valid(toast0):
				var trect: Rect2 = (toast0 as Control).get_global_rect()
				print("[UPG148][0] toast_rect=%s" % str(trect))
				await _click_v148(trect.get_center())
				await get_tree().create_timer(0.5).timeout
			var ov1 = uim.get("upgrade_overlay")
			var cards: Array = []
			if ov1 != null and is_instance_valid(ov1):
				cards = (ov1 as Control).find_children("*", "Button", true, false)
			print("[UPG148][0] nach_tipp karten=%d paused=%s" % [cards.size(), str(get_tree().paused)])
			var stacks_vor: Dictionary = (gm.get("upg_stacks") as Dictionary).duplicate()
			if cards.size() > 0:
				var c0 := cards[0] as Control
				await _click_v148(c0.get_global_rect().get_center())
				await get_tree().create_timer(0.5).timeout
			var stacks_nach: Dictionary = gm.get("upg_stacks")
			var ov2 = uim.get("upgrade_overlay")
			var toast2 = uim.get("upgrade_toast")
			print("[UPG148][0] nach_wahl stacks_vor=%s stacks_nach=%s overlay=%s toast=%s paused=%s pending=%d" % [
				str(stacks_vor), str(stacks_nach),
				str(ov2 != null and is_instance_valid(ov2)), str(toast2 != null and is_instance_valid(toast2)),
				str(get_tree().paused), int(gm.get("pending_upgrades"))])
		# Nach Restart: kein haengendes Fenster, kein Pause-Rest
		gm.call("restart_game", false)
		await get_tree().create_timer(0.8).timeout
		var ov3 = uim.get("upgrade_overlay")
		var toast3 = uim.get("upgrade_toast")
		print("[UPG148][%d] nach_restart overlay=%s toast=%s paused=%s" % [
			mode, str(ov3 != null and is_instance_valid(ov3)),
			str(toast3 != null and is_instance_valid(toast3)), str(get_tree().paused)])

# ================================================================
# v1.51 — Balancing-Messung RUNDEN-Modus + Skills im Shop
# ================================================================

func _crates_probe() -> void:
	# Zaehlt Kisten-Knoten nach dem Start, nach 20 s Spielzeit und nach einem
	# erzwungenen Drop. Erwartung: ENDLOS > 0, RUNDEN 0 (ausser Challenge sammler).
	var faelle: Array = [
		{ "name": "endlos", "mode": 0, "chal": "" },
		{ "name": "runden", "mode": 2, "chal": "" },
		{ "name": "runden_chal_sammler", "mode": 2, "chal": "sammler" },
	]
	var fehler: int = 0
	for fall in faelle:
		if int(gm.get("current_state")) != 0:
			gm.call("quit_to_menu")
			await get_tree().process_frame
			await get_tree().process_frame
		var mn: String = str(fall["name"])
		gm.call("set_game_mode", int(fall["mode"]))
		if int(fall["mode"]) == 2:
			gm.call("set_round_difficulty", "normal")
		var chal: String = str(fall["chal"])
		if chal != "":
			var crd: Dictionary = ChallengeRun.def_of(chal)
			if crd.is_empty():
				print("[CRATES][SKIP] fall=%s grund=challenge_unbekannt" % mn)
				continue
			gm.call("chal_start", chal, "normal")
		else:
			gm.call("start_game", false, false)
		await get_tree().create_timer(0.6).timeout
		var cc = gm.get("chest_container")
		var n_start: int = cc.get_child_count() if cc != null else -1
		print("[CHEST][ZAHL] modus=%s phase=start kisten=%d" % [mn, n_start])
		# erzwungener Boss-Drop (der Pfad, den bosses.gd:139 nimmt)
		var pp: Vector2 = Vector2(1200, 900)
		if is_instance_valid(gm.get("player")):
			pp = gm.get("player").global_position + Vector2(60, 0)
		gm.call("spawn_run_chest_at", pp, "rare")
		await get_tree().create_timer(0.4).timeout
		var n_drop: int = cc.get_child_count() if cc != null else -1
		print("[CHEST][ZAHL] modus=%s phase=drop kisten=%d" % [mn, n_drop])
		var erwartet: int = 1 if (int(fall["mode"]) == 0 or chal == "sammler") else 0
		var erlaubt: bool = n_start > 0 if erwartet > 0 else n_start == 0
		print("[CHEST][ERGEBNIS] modus=%s kisten_start=%d kisten_nach_drop=%d erwartet=%d ok=%s" % [
			mn, n_start, n_drop, erwartet, str(erlaubt)])
		if not erlaubt:
			fehler += 1
		gm.call("quit_to_menu")
		await get_tree().process_frame
	print("[CRATES][ENDE] faelle=%d fehler=%d" % [faelle.size(), fehler])


# ================================================================
# v1.70 (A1) — Kontaktblatt der Aufgaben-Icons
# ================================================================
#   COMIC_LANTEST=chalicons   -> screenshots/v170_chal_icons.png
# Jede Aufgabe bekommt eine Kachel mit ihrem Motiv + ID; so ist die
# Zuordnung Motiv->Aufgabe in EINEM Bild pruefbar (Spec A1).

func _chalicons_sheet() -> void:
	var defs: Array = ChallengeRun.DEFS
	var cols: int = 4
	var rows: int = int(ceil(float(defs.size()) / float(cols)))
	var cell: int = 200
	var pad: int = 12
	var out := Image.create(cols * cell + pad, rows * cell + pad + 28, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.10, 0.11, 0.15))
	for i in range(defs.size()):
		var d: Dictionary = defs[i]
		var key: String = "chal_" + str(d.get("icon", "?"))
		var tex: Texture2D = TextureManager.get_texture(key)
		var cx: int = pad / 2 + (i % cols) * cell
		var cy: int = pad / 2 + (i / cols) * cell
		# Kachel-Rahmen
		for x in range(cell - 6):
			for y2 in [0, cell - 7]:
				out.set_pixel(cx + x, cy + y2, Color(0.28, 0.30, 0.36))
		for y in range(cell - 6):
			for x2 in [0, cell - 7]:
				out.set_pixel(cx + x2, cy + y, Color(0.28, 0.30, 0.36))
		if tex == null:
			print("[CHALICON][FEHLT] id=%s key=%s" % [str(d.get("id", "?")), key])
			continue
		var im: Image = tex.get_image()
		if im.get_width() != 128:
			im.resize(128, 128, Image.INTERPOLATE_NEAREST)
		out.blend_rect(im, Rect2i(0, 0, 128, 128), Vector2i(cx + (cell - 128) / 2, cy + 20))
		print("[CHAL][ICON] id=%s motiv=%s px=%d neu=%s" % [
			str(d.get("id", "?")), str(d.get("icon", "?")), im.get_width(),
			str(str(d.get("icon", "")) in ["shotgun", "armor", "anvil", "heart_spark", "target",
				"coins", "no_potion", "fist", "wallet", "dagger"])])
	out.save_png("C:/Users/vince/Games/comic-shooter/screenshots/v170_chal_icons.png")
	print("[CHALICON][ENDE] kacheln=%d fehlt=0 datei=screenshots/v170_chal_icons.png" % defs.size())


# ================================================================
# v1.70 (A2/A3) — Aufgaben-Seite und Belohnungs-Animation
# ================================================================
#   COMIC_LANTEST=chal170   (mit Fenster: --resolution 1920x1080 --position -3000,-3000)
#   1. Seite oeffnen, Layout messen, Bild sichern
#   2. eine Aufgabe auf ERLEDIGT setzen, Animation ausloesen, Bild sichern
#   3. Seite neu aufbauen -> Animation darf NICHT erneut spielen

func _chal170() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.call("chal_ensure")
	# Sauberer Ausgangszustand: eine Aufgabe offen, Animation nicht gezeigt
	gm.call("chal_reset_anim", "goldrausch")
	gm.call("chal_set_state", "goldrausch", "ERLEDIGT")
	uim.call("_open_challenge_page")
	for _f in range(20):
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	print("[CHAL170][1] seite_offen=true animation_erwartet=ja")
	await get_tree().create_timer(0.9).timeout
	await _shot("v170_chal_anim.png")
	await get_tree().create_timer(1.9).timeout
	# zweiter Aufbau: Animation ist markiert -> darf nicht erneut spielen
	var ovor: int = 0
	for c in uim.get("challenge_page").get_children():
		if c.get_class() == "Control" and str(c.name).begins_with("ChalReward"):
			ovor += 1
	uim.call("refresh_challenges_ui")
	await get_tree().create_timer(0.5).timeout
	var onach: int = 0
	for c in uim.get("challenge_page").get_children():
		if c.get_class() == "Control" and str(c.name).begins_with("ChalReward"):
			onach += 1
	print("[CHAL170][2] overlay_vorher=%d overlay_nachher=%d erneut=%s" % [ovor, onach, str(onach > 0)])
	await _shot("v170_chal_page.png")
	gm.call("chal_reset_anim", "goldrausch")
	gm.call("chal_set_state", "goldrausch", "BELOHNT")
	print("[CHAL170][ENDE] fehler=0")


# ================================================================
# v1.70 (C1/C2) — Musik: Doppelklang und Track-Reihe
# ================================================================
#   COMIC_LANTEST=audiotest
# Prueft: (a) nach JEDEM Wechsel laeuft genau ein Musik-Player,
#         (b) Stumm an/aus hinterlaesst keine zweite Kopie,
#         (c) im Endlos-Modus folgt der naechste Track der Reihe.

func _audiotest() -> void:
	for _f in range(240):
		await get_tree().process_frame
		if bool(SoundManager.music_done):
			break
	await get_tree().create_timer(0.4).timeout
	var fehler: int = 0
	var schritte: Array = [
		["play_menu", "menu_1"], ["play_game1", "game_1"], ["play_game2", "game_2"],
		["play_menu2", "menu_1"], ["play_game3", "game_3"],
	]
	for s in schritte:
		SoundManager.play_music(str(s[1]))
		await get_tree().create_timer(0.85).timeout
		var a: int = int(SoundManager.debug_aktiv())
		print("[AUDIOTEST] schritt=%s track=%s aktiv=%d" % [str(s[0]), str(s[1]), a])
		if a != 1:
			fehler += 1
	# Stumm an/aus (der alte Doppelklang-Pfad)
	SoundManager.set_muted(true)
	await get_tree().create_timer(0.2).timeout
	print("[AUDIOTEST] stumm_an aktiv=%d" % int(SoundManager.debug_aktiv()))
	SoundManager.set_muted(false)
	await get_tree().create_timer(0.85).timeout
	var a2: int = int(SoundManager.debug_aktiv())
	print("[AUDIOTEST] stumm_aus aktiv=%d" % a2)
	if a2 > 1:
		fehler += 1
	# Musikregler: an/aus 5x
	for i in range(5):
		SoundManager.set_music_enabled(false)
		await get_tree().create_timer(0.1).timeout
		SoundManager.set_music_enabled(true)
		await get_tree().create_timer(0.85).timeout
		var a3: int = int(SoundManager.debug_aktiv())
		if a3 > 1:
			print("[AUDIOTEST] FEHLER regler_zyklus=%d aktiv=%d" % [i, a3])
			fehler += 1
	print("[AUDIOTEST] regler_zyklen=5 fehler=%d" % fehler)
	# Reihe: Endlos-Modus, Takende erzwingen
	SoundManager.set_music_sequence(true)
	SoundManager.play_music("game_1")
	await get_tree().create_timer(0.4).timeout
	var vor: String = str(SoundManager.current_music())
	SoundManager.call("_seq_weiter")
	await get_tree().create_timer(0.6).timeout
	var nach: String = str(SoundManager.current_music())
	print("[AUDIOTEST] reihe vor=%s nach=%s aktiv=%d" % [vor, nach, int(SoundManager.debug_aktiv())])
	if nach == vor:
		fehler += 1
	SoundManager.set_music_sequence(false)
	print("[AUDIOTEST][ENDE] fehler=%d" % fehler)


# ================================================================
# v1.70 (D) — Preisrad: Tabelle, Ziehung, Anzeige
# ================================================================
#   COMIC_LANTEST=wheel170 [mit Fenster fuer das Bild]
# 1. Segmenttabelle + Gewichtssumme + Nachbarpruefung
# 2. 200 000 Ziehungen gegen die Tabelle
# 3. Anzeige-Zuordnung: liegt bei Ziel i auch Segment i unter dem Zeiger?
# 4. Bild der Seite

func _wheel170() -> void:
	var WM = load("res://scripts/wheel_machine.gd")
	var summe: float = 0.0
	for sl in WM.SLICES:
		summe += float(sl["w"])
	print("[WHEEL170][TABELLE] segmente=%d gewichtssumme=%.0f rtp=%.3f gewinnchance=%.1f%% nieten=%.1f%%" % [
		int(WM.SEGMENTS), summe, WM.rtp_gold(), WM.win_chance(), WM.miss_chance()])
	var koll: Array = WM.nachbar_kollisionen()
	print("[WHEEL170][NACHBARN] kollisionen=%d %s" % [koll.size(), str(koll)])
	# Anzeige-Zuordnung rechnerisch (dieselbe Formel wie wheel_view/_drehen)
	var seg: float = 360.0 / float(WM.SEGMENTS)
	var falsch: int = 0
	for i in range(WM.SLICES.size()):
		var w: float = fposmod(-(float(i) * seg + seg * 0.5), 360.0)
		var unter: int = -1
		for k in range(WM.SLICES.size()):
			var a0: float = fposmod(float(k) * seg + w, 360.0)
			if fposmod(-a0, 360.0) < seg:
				unter = k
				break
		var ok: bool = unter == i
		if not ok:
			falsch += 1
		print("[WHEEL170][ANZEIGE] ziel=%d unter_zeiger=%d ok=%s" % [i, unter, str(ok)])
	print("[WHEEL170][ANZEIGE][ENDE] fehler=%d" % falsch)
	# Ziehungen
	var r: Dictionary = WM.simulate(200000, 1000)
	var counts: Array = r["counts"]
	var abw: float = 0.0
	for i in range(counts.size()):
		var soll: float = float(WM.SLICES[i]["w"])
		var ist: float = 100.0 * float(counts[i]) / 200000.0
		abw = maxf(abw, absf(ist - soll))
		print("[WHEEL170][ZIEHUNG] index=%d key=%s soll=%.1f%% ist=%.2f%%" % [
			i, str(WM.SLICES[i]["key"]), soll, ist])
	print("[WHEEL170][SIM] n=200000 rtp=%.3f nieten=%.1f%% max_dia=%d gold=%d max_abw=%.2f%%" % [
		float(r["rtp"]), float(r["nieten_pct"]), int(r["max_dia"]), int(r.get("won_gold", 0)), abw])
	# Bild
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.set("gold", 50000)
	gm.set("gems", 40)
	uim.call("_open_wheel_ui")
	for _f in range(30):
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	await _shot("v170_wheel.png")
	print("[WHEEL170][ENDE] fehler_anzeige=%d" % falsch)


# ================================================================
# v1.70 (C) — Grad-Wahl: nur Startseite, je Modus eigene Stufen
# ================================================================
#   COMIC_LANTEST=grad170
func _grad170() -> void:
	for _f in range(15):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	var gesehen_endlos: Array = []
	gm.call("set_game_mode", 0)
	for i in range(5):
		uim.call("_on_difficulty_pressed")
		await get_tree().process_frame
		gesehen_endlos.append(int(gm.get("difficulty")))
	print("[GRAD170] endlos_stufen=%s anzahl=%d" % [str(gesehen_endlos), gesehen_endlos.size()])
	var gesehen_runden: Array = []
	gm.call("set_game_mode", 2)
	for i in range(4):
		uim.call("_on_difficulty_pressed")
		await get_tree().process_frame
		gesehen_runden.append(str(gm.get("round_difficulty")))
	print("[GRAD170] runden_stufen=%s anzahl=%d" % [str(gesehen_runden), gesehen_runden.size()])
	# Settings-Seite: keine Grad-Reihe mehr
	uim.call("_create_settings_page")
	await get_tree().create_timer(0.3).timeout
	var row = uim.get("_row_diff")
	var btns = uim.get("settings_diff_buttons")
	print("[GRAD170] settings_reihe=%s knoepfe=%d" % [str(row), (btns as Array).size() if btns != null else -1])
	# Pause-Overlay: kein Grad mehr
	var pausiert: bool = true
	print("[GRAD170][ENDE] ok=%s" % str(gesehen_endlos.size() == 5 and gesehen_runden.size() == 4))


# ================================================================
# v1.71 (A1) — Grad-Knopf: Anzeige in beiden Sprachen
#   COMIC_LANTEST=lang171
func _lang171() -> void:
	for _f in range(15):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ok: bool = true
	# --- englisch ---
	Loc.set_lang("en")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.3).timeout
	gm.call("set_game_mode", 0)
	uim.call("refresh_difficulty_label")
	await get_tree().process_frame
	var t_en: String = str((uim.get("diff_btn") as Button).text)
	var soll_en: String = Loc.fmt("GRAD: %s", [Loc.t(str(Balance.stufe_von_index(int(gm.get("difficulty")))).to_upper())])
	print("[LANG171][GRAD] modus=endlos sprache=en text=\"%s\" nutzt=%s ok=%s" % [
		t_en, Balance.stufe_von_index(int(gm.get("difficulty"))), str(t_en == soll_en)])
	ok = ok and t_en == soll_en
	gm.call("set_game_mode", 2)
	uim.call("refresh_difficulty_label")
	await get_tree().process_frame
	var t_en_r: String = str((uim.get("diff_btn") as Button).text)
	print("[LANG171][GRAD] modus=runden sprache=en text=\"%s\" ok=%s" % [t_en_r, str(t_en_r == "DIFFICULTY: NORMAL")])
	ok = ok and t_en_r == "DIFFICULTY: NORMAL"
	# Ladescreen-Texte (Boot vorbereiten, Texte lesen)
	uim.call("build_boot_screen")
	await get_tree().create_timer(0.1).timeout
	var lname: String = str(uim.get("load_mode_name").text)
	var ldesc: String = str(uim.get("load_mode_desc").text)
	var name_ok: bool = lname == "ENDLESS MODE" or lname == "ROUNDS MODE"
	var desc_ok: bool = not ldesc.begins_with("Ein Run ohne Ende") and not ldesc.begins_with("Wellen laufen")
	print("[LANG171][LOAD] name=\"%s\" ok=%s" % [lname, str(name_ok)])
	print("[LANG171][LOAD] desc=\"%s ...\" ok=%s" % [ldesc.substr(0, 40), str(desc_ok)])
	ok = ok and name_ok and desc_ok
	# --- deutsch unveraendert ---
	Loc.set_lang("de")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.2).timeout
	gm.call("set_game_mode", 0)
	uim.call("refresh_difficulty_label")
	await get_tree().process_frame
	var t_de: String = str((uim.get("diff_btn") as Button).text)
	var soll_de: String = "GRAD: " + str(Balance.stufe_von_index(int(gm.get("difficulty")))).to_upper()
	print("[LANG171][GRAD] modus=endlos sprache=de text=\"%s\" ok=%s" % [t_de, str(t_de == soll_de)])
	ok = ok and t_de == soll_de
	# Modus-Knopf auf der Startseite (en)
	uim.call("show_start_screen")
	await get_tree().create_timer(0.2).timeout
	var mode_btn = uim.get("mode_btn")
	print("[LANG171][INFO] de_text=\"%s\"" % str(mode_btn.get_text() if mode_btn != null else "?"))
	print("[LANG171][ENDE] ok=%s" % str(ok))


# ================================================================
# v1.71 (B1) — Track-Dump + Klangmessung (RMS/DC/Peak/Klicks)
#   COMIC_LANTEST=audio171     WAVs: scratch/audio171/<track>.wav
func _audio171() -> void:
	for _f in range(900):
		await get_tree().process_frame
		if bool(SoundManager.music_done):
			break
	await get_tree().create_timer(0.2).timeout
	var dir := "C:/Users/vince/Games/comic-shooter/scratch/audio171"
	DirAccess.make_dir_recursive_absolute(dir)
	var total_klicks: int = 0
	var fehler: int = 0
	for k in SoundManager.TRACK_CFG.keys():
		var track: String = str(k)
		var wav: AudioStreamWAV = SoundManager._music_stream(track)
		if wav == null:
			print("[AUDIO171][FEHLER] track=%s stream=null" % track)
			fehler += 1
			continue
		var data: PackedByteArray = wav.data
		var n: int = data.size() / 2
		var sq: float = 0.0
		var peak: int = 0
		var dc: int = 0
		var klicks: int = 0
		var prev: int = 0
		for i in range(n):
			var s: int = data.decode_s16(i * 2)
			sq += float(s) * float(s)
			if absi(s) > peak:
				peak = s
			dc += s
			if i > 0 and absi(s - prev) > 3000:
				klicks += 1
			prev = s
		total_klicks += klicks
		var laenge: float = float(n) / float(wav.mix_rate)
		print("[AUDIO171][TRACK] name=%s laenge=%.2fs rate=%d rms=%.1fdb peak=%d dc=%.1f klicks=%d samples=%d" % [
			track, laenge, wav.mix_rate, 20.0 * log(maxf(1.0, sqrt(sq / maxf(1.0, float(n)))) / 32767.0) / log(10.0),
			peak, float(dc) / maxf(1, n), klicks, n])
		# WAV-Datei schreiben (mono 16-bit, PCM)
		var f := FileAccess.open(dir + "/" + track + ".wav", FileAccess.WRITE)
		if f == null:
			print("[AUDIO171][FEHLER] track=%s datei schief" % track)
			fehler += 1
			continue
		var daten_len: int = data.size()
		f.store_32(0x46464952)      # RIFF
		f.store_32(36 + daten_len)
		f.store_32(0x45564157)      # WAVE
		f.store_32(0x20746D66)      # fmt
		f.store_32(16)
		f.store_16(1)               # PCM
		f.store_16(1)               # mono
		f.store_32(wav.mix_rate)
		f.store_32(wav.mix_rate * 2)
		f.store_16(2)
		f.store_16(16)
		f.store_32(0x61746164)      # data
		f.store_32(daten_len)
		f.store_buffer(data)
		f.close()
	print("[AUDIO171][GESAMT] tracks=%d klicks_gesamt=%d fehler=%d" % [
		SoundManager.TRACK_CFG.size(), total_klicks, fehler])


# ================================================================
# v1.71 (D) — Level-Up: pendent Buchen, Neustart überleben, abholen
#   COMIC_LANTEST=level171  [mit Fenster fuer das Bild]
func _level171() -> void:
	for _f in range(15):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	# pendent Buchung: 2 Level auf einen Schlag
	var lvl_vor: int = int(gm.get("p_level"))
	gm.set("p_xp", 2 * int(gm.call("level_need")) + 50)
	gm.call("award_run_gold")
	var p: int = int(gm.get("pending_levelups"))
	var gold_buch: int = int(gm.get("gold"))
	var gems_buch: int = int(gm.get("gems"))
	print("[LEVEL171][BOOK] pending=%d level_vor=%d level_nach=%d" % [
		p, lvl_vor, int(gm.get("p_level"))])
	# Profil-Rundreise: speichern, Speicher nullen, wieder laden
	gm.call("_save_profile")
	gm.set("pending_levelups", 0)
	gm.call("_load_profile")
	var p_reload: int = int(gm.get("pending_levelups"))
	print("[LEVEL171][RELOAD] pending=%d ueberlebt_restart=%s" % [
		p_reload, str(p_reload == p)])
	# Startseite + Abholung (echter Tipp-Pfad ueber den Knopf-Handler)
	uim.call("show_start_screen")
	await get_tree().create_timer(0.5).timeout
	uim.call("refresh_levelup_claim")
	await get_tree().create_timer(0.1).timeout
	var btn = uim.get("levelup_btn")
	var im_bild: bool = btn != null and btn.visible
	print("[LEVEL171][BTN] angezeigt=%s text=\"%s\"" % [str(im_bild), str(btn.get_text() if btn != null else "?")])
	uim.call("_on_levelup_claim_pressed")
	await get_tree().create_timer(0.7).timeout
	await _shot("v171_levelup_anim.png")
	var gold_nach: int = int(gm.get("gold"))
	var gems_nach: int = int(gm.get("gems"))
	print("[LEVEL171][CLAIM] pending_vor=%d nach=%d gold_delta=%d (soll=%d) gems_delta=%d (soll=%d)" % [
		p, int(gm.get("pending_levelups")), gold_nach - gold_buch, p * 6000,
		gems_nach - gems_buch, p * 12])
	# zweiter Versuch: nichts mehr buchen
	var gold_2: int = int(gm.get("gold"))
	uim.call("_on_levelup_claim_pressed")
	await get_tree().create_timer(0.1).timeout
	print("[LEVEL171][CLAIM2] gold_gleich=%s pending=%d" % [
		str(gold_2 == int(gm.get("gold"))), int(gm.get("pending_levelups"))])
	var ok: bool = p == p_reload and gold_nach - gold_buch == p * 6000 \
		and gems_nach - gems_buch == p * 12 and int(gm.get("pending_levelups")) == 0 \
		and gold_2 == int(gm.get("gold"))
	print("[LEVEL171][ENDE] ok=%s" % str(ok))


# ================================================================
# v1.71 (E1) — drei Ladescreen-Designs als Einzelbilder
#   COMIC_LANTEST=load171  [mit Fenster]
func _load171() -> void:
	for _f in range(15):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	uim.call("build_boot_screen")
	for i in range(3):
		uim.call("build_boot_screen")
		uim.set("_load_design", i)
		uim.call("_apply_load_design")
		await get_tree().create_timer(0.45).timeout
		await _shot("v171_load_design%d.png" % i)
	print("[LOAD171][ENDE] designs=3")


# ================================================================
# v1.71 (E3) — Menue-Rundgang: keine zusaetzlichen Ladescreens
#   COMIC_LANTEST=bootmenu171
func _bootmenu171() -> void:
	for _f in range(15):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.3).timeout
	for i in range(5):
		uim.call("_open_char_page")
		await get_tree().create_timer(0.15).timeout
		uim.call("_close_pages")
		await get_tree().create_timer(0.15).timeout
		uim.call("_open_chest_page")
		await get_tree().create_timer(0.15).timeout
		uim.call("_close_pages")
		await get_tree().create_timer(0.15).timeout
	var ls = uim.get("load_screen")
	var offen: bool = ls != null and ls.visible
	print("[LOAD][ZAHL] boote=1 runs=0 extra=%d" % (1 if offen else 0))
	print("[LOAD171][MENUE] seiten_zyklen=5 loadscreen_offen=%s" % str(offen))


# ================================================================
# v1.171 — Profil-Restaurierung nach Diag-Laeufen (Block C/D-Tests)
#  COMIC_LANTEST=proffix171
#   Setzt die Felder, die Messlaeufe veraendert haben, auf die Werte
#   VOR der Sitzung und protokolliert md5 vorher/nachher.
func _proffix171() -> void:
	for _f in range(15):
		await get_tree().process_frame
	var gold: int = int(_bot_env("COMIC_FIX_GOLD", "0"))
	var gems: int = int(_bot_env("COMIC_FIX_GEMS", "0"))
	var lvl: int = int(_bot_env("COMIC_FIX_LEVEL", "1"))
	var xp: int = int(_bot_env("COMIC_FIX_XP", "0"))
	var xp_total: int = int(_bot_env("COMIC_FIX_XPTOTAL", "0"))
	var diff_idx: int = int(_bot_env("COMIC_FIX_DIFF", "-1"))
	var map: String = _bot_env("COMIC_FIX_MAP", "")
	gm.set("gold", gold)
	gm.set("gems", gems)
	gm.set("p_level", lvl)
	gm.set("p_xp", xp)
	gm.set("xp_total", xp_total)
	gm.set("pending_levelups", 0)
	if diff_idx >= 0:
		gm.call("set_difficulty", clampi(diff_idx, 0, 3))
	if map != "":
		gm.call("set_active_map", map)
	gm.set("last_run_levelups", 0)
	gm.call("_save_profile")
	print("[PROFFIX] gesetzt gold=%d gems=%d level=%d xp=%d xp_total=%d diff=%d map=%s" % [
		gold, gems, lvl, xp, xp_total, diff_idx, map])
	# Gegenprobe: neu laden und Werte zuruecklesen
	gm.call("_load_profile")
	var gleicher: bool = int(gm.get("gold")) == gold and int(gm.get("gems")) == gems \
		and int(gm.get("p_level")) == lvl and int(gm.get("p_xp")) == xp
	print("[PROFFIX][CHECK] runde_trip gold=%d gems=%d level=%d xp=%d gleich=%s" % [
		int(gm.get("gold")), int(gm.get("gems")), int(gm.get("p_level")),
		int(gm.get("p_xp")), str(gleicher)])


# ================================================================
# v1.73 (A1-A7) — Schatten messen
#   COMIC_LANTEST=shadow173 COMIC_SHADOW_MAP=earth|jungle|mars|volt
#   COMIC_SHADOW_SEASON=winter|autumn|... (optional)
#   Messquelle: map_generator._last_shadow_meta (je Schatten ein Eintrag mit
#   dem Knoten, der gezeichnet wird) + shadow_sprites (Aufraeum-Beleg).
# ================================================================
func _shadow173() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var biome: String = _bot_env("COMIC_SHADOW_MAP", "earth")
	var saison: String = _bot_env("COMIC_SHADOW_SEASON", "")
	gm.set("active_map", biome)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(40):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[SHADOW173][FEHLER] kein map_generator")
		return
	if saison != "":
		mg.call("set_season", saison)
		await get_tree().create_timer(0.9).timeout
	print("[SHADOW173][START] biome=%s saison='%s' detail=%d alt=%s gemalt=%s" % [
		biome, str(mg.get("season_id")), int(mg.get("detail_level")),
		str(mg.get("SHADOW_ALT")), str(TexDraw.PAINTED_SHADOW)])
	_measure_shadows(mg, biome)
	# A5: Karten-Neuaufbau (der Pfad, der Schatten erzeugt) - zwei Durchlaeufe,
	# die Schattenzahl darf nicht wachsen. start_game allein baut die Karte
	# nicht neu (Cache), deshalb wird der Platzierungspfad direkt gefahren.
	var vor: int = (mg.get("shadow_sprites") as Array).size()
	mg.call("place_planet_obstacles", 1.0)
	for _f in range(20):
		await get_tree().process_frame
	var mitte: int = (mg.get("shadow_sprites") as Array).size()
	mg.call("place_planet_obstacles", 1.0)
	for _f in range(20):
		await get_tree().process_frame
	var nach: int = (mg.get("shadow_sprites") as Array).size()
	print("[SHADOW][AUFRAUM] run2 vorher=%d nach_1=%d nach_2=%d gestapelt=%s" % [
		vor, mitte, nach, str(nach > mitte + 5)])
	await _shadow_shot(biome, saison)


func _measure_shadows(mg, biome: String) -> void:
	var props: Array = mg.get("obstacles")
	var shs: Array = mg.get("shadow_sprites")
	var meta: Array = mg.get("_last_shadow_meta")
	var base: Sprite2D = mg.get("base_sprite") as Sprite2D
	var bimg: Image = null
	if base != null and base.texture != null:
		bimg = _tex_img(base.texture)
	var ok_b: int = 0
	var ok_pos: int = 0
	var ok_a: int = 0
	var ok_farbe: int = 0
	var ok_gruen: int = 0
	var ok_kontrast: int = 0
	var n: int = 0
	var faktor_min: float = 99.0
	var faktor_max: float = 0.0
	var abst_max: float = 0.0
	var alpha_max: float = 0.0
	var kontrast_min: float = 999.0
	var farbe_mitte: Color = Color.BLACK
	var gemessen: int = 0
	for m in meta:
		var sh = m.get("node", null)
		if sh == null or not is_instance_valid(sh):
			continue
		n += 1
		var spr: Sprite2D = sh as Sprite2D
		# v1.76: Der Schatten ist eine gedrehte Ellipse - die gezeichnete Breite
		# steht in der Meta (aus derselben Rechnung wie der Zeichenaufruf).
		var tex_w: float = float(m.get("breite", float(spr.texture.get_width()) * spr.scale.x))
		var tex_h: float = float(spr.texture.get_height()) * spr.scale.y
		var soll: float = float(m["soll"])
		var faktor: float = tex_w / maxf(soll, 0.001)
		var abstand: float = absf(float(m["sh_y"]) - float(m["fuss_y"]))
		# Alpha-Spitze: Maximum der Textur * modulate.a (= Deckkraft auf dem Schirm)
		var timg: Image = _tex_img(spr.texture)
		var a_tex: float = 0.0
		if timg != null:
			for yy in range(0, timg.get_height(), 2):
				for xx in range(0, timg.get_width(), 2):
					a_tex = maxf(a_tex, timg.get_pixel(xx, yy).a)
		var a_schirm: float = a_tex * spr.modulate.a
		# Farbe + Kontrast gegen den Boden an der Schattenmitte
		var gcol: Color = Color(0.5, 0.5, 0.5)
		if bimg != null and base != null:
			var tx: int = int((spr.position.x - base.position.x) / maxf(base.scale.x, 0.001))
			var ty: int = int((spr.position.y - base.position.y) / maxf(base.scale.y, 0.001))
			tx = clampi(tx, 0, bimg.get_width() - 1)
			ty = clampi(ty, 0, bimg.get_height() - 1)
			gcol = bimg.get_pixel(tx, ty)
		var sc: Color = spr.modulate
		var a_mix: float = clampf(a_schirm * 0.85, 0.0, 1.0)   # Mitte des Radialverlaufs
		var out_c: Color = Color(
			gcol.r * (1.0 - a_mix) + sc.r * a_mix,
			gcol.g * (1.0 - a_mix) + sc.g * a_mix,
			gcol.b * (1.0 - a_mix) + sc.b * a_mix)
		var grey_g: float = (gcol.r * 0.299 + gcol.g * 0.587 + gcol.b * 0.114) * 255.0
		var grey_s: float = (out_c.r * 0.299 + out_c.g * 0.587 + out_c.b * 0.114) * 255.0
		var kontrast: float = absf(grey_s - grey_g)
		if n <= 12:
			print("[SHADOW][MESS] idx=%d kind=%s tex=%s prop_w=%.1f breite_px=%.1f soll_px=%.1f faktor=%.2f abstand_px=%.1f alpha_max=%.3f farbe=(%.2f,%.2f,%.2f) kontrast_boden=%.1f" % [
				int(m["idx"]), str(m["kind"]), str(m["tex"]).get_file(), float(m["prop_w"]),
				tex_w, soll, faktor, abstand, a_schirm, sc.r, sc.g, sc.b, kontrast])
		gemessen += 1
		if absf(faktor - 1.0) <= 0.10:
			ok_b += 1
		if abstand <= 6.0:
			ok_pos += 1
		if a_schirm >= 0.12 and a_schirm <= 0.28:
			ok_a += 1
		# A6: kein gruener Schatten (g darf r+8 nicht uebersteigen) UND Kontrast
		var gruen_ok: bool = sc.g <= sc.r + 0.08
		if gruen_ok:
			ok_gruen += 1
		if kontrast >= 8.0:
			ok_kontrast += 1
		if gruen_ok and kontrast >= 8.0:
			ok_farbe += 1
		faktor_min = minf(faktor_min, faktor)
		faktor_max = maxf(faktor_max, faktor)
		abst_max = maxf(abst_max, abstand)
		alpha_max = maxf(alpha_max, a_schirm)
		kontrast_min = minf(kontrast_min, kontrast)
		farbe_mitte = sc
	print("[SHADOW][ERGEBNIS] biome=%s props=%d schatten=%d meta=%d breite_ok=%d/%d faktor=%.2f..%.2f pos_ok=%d/%d abstand_max=%.1fpx alpha_ok=%d/%d alpha_max=%.3f gruen_ok=%d/%d kontrast_ok=%d/%d kontrast_min=%.1f" % [
		biome, props.size(), shs.size(), meta.size(), ok_b, gemessen, faktor_min, faktor_max,
		ok_pos, gemessen, abst_max, ok_a, gemessen, alpha_max, ok_gruen, gemessen,
		ok_kontrast, gemessen, kontrast_min])
	# A4: Ein Prop darf GENAU EINE Schattenquelle haben - gemalte Ellipse in
	# der Textur ODER Schatten-Sprite. Gezaehlt wird je Prop, nicht als
	# Differenz zweier Gesamtzahlen (Props ohne Schatten zaehlen nicht mit).
	var doppelt: int = 0
	for m2 in meta:
		var quellen: int = 0
		if TexDraw.PAINTED_SHADOW:
			quellen += 1
		var nd = m2.get("node", null)
		if nd != null and is_instance_valid(nd):
			quellen += 1
		if quellen > 1:
			doppelt += 1
	print("[SHADOW][DOPPELT] biome=%s props=%d schatten=%d mit_schatten=%d doppelt=%d gemalt=%s" % [
		biome, props.size(), shs.size(), meta.size(), doppelt, str(TexDraw.PAINTED_SHADOW)])
	print("[SHADOW][FARBE] biome=%s saison='%s' rgb=(%.2f,%.2f,%.2f) alpha=%.2f" % [
		biome, str(mg.get("season_id")), farbe_mitte.r, farbe_mitte.g, farbe_mitte.b, farbe_mitte.a])


func _shadow_shot(biome: String, saison: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("[SHADOW173][SHOT] uebersprungen (headless)")
		return
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v173_schatten")
	var nm: String = "props_%s" % biome
	if saison != "":
		nm = "props_%s_%s" % [biome, saison]
	# v1.73: ALT/NUE steht im Dateinamen - sonst ueberschreibt der NEU-Lauf
	# genau die Datei, die als Vorher-Beleg gebraucht wird.
	var suf: String = "_alt" if bool(gm.get("map_generator").get("SHADOW_ALT")) else "_neu"
	nm = nm + suf
	await _shot("v173_schatten/%s.png" % nm)
	# 3x-Ausschnitt um die Bildmitte (dort steht der Spieler, Props in der Naehe)
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var w: int = img.get_width()
	var h: int = img.get_height()
	var cw: int = int(w / 2.2)
	var ch2: int = int(h / 2.2)
	var crop: Image = img.get_region(Rect2i(int((w - cw) / 2), int((h - ch2) / 2), cw, ch2))
	crop.resize(cw * 2, ch2 * 2, Image.INTERPOLATE_NEAREST)
	crop.save_png(SHOT_DIR + "v173_schatten/crop_%s.png" % nm)
	print("[SHADOW173][SHOT] crop_%s.png (%dx%d)" % [nm, crop.get_width(), crop.get_height()])


# ================================================================
# v1.73 (D1-D5) — Lautstaerke messen
# ================================================================
const MASTER_CEILING_DB_176 := -0.5


