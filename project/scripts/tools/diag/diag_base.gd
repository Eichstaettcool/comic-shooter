extends Node

# v1.88 (SPEC A2): gemeinsame Basis der Gruppen-Module (scripts/tools/diag/).

# Kopien der Universal-Helfer; der Monolith behaelt seine identischen Originale.



var gm: Node = null

var mode: String = ""
var t: float = 0.0
var done: bool = false


func _process(d: float) -> void:
	t += d



const SHOT_DIR := "C:/Users/vince/Games/comic-shooter/screenshots/"

const WM = preload("res://scripts/wheel_machine.gd")



func _bot_env(name: String, standard: String) -> String:

	var v: String = OS.get_environment(name)

	return v if v != "" else standard







func _shot(name: String) -> void:

	if DisplayServer.get_name() == "headless":

		print("[SHOT] %s uebersprungen (headless)" % name)

		return

	await RenderingServer.frame_post_draw

	var img: Image = get_viewport().get_texture().get_image()

	var p: String = SHOT_DIR + name

	var ordner: String = p.get_base_dir()

	if not DirAccess.dir_exists_absolute(ordner):

		DirAccess.make_dir_recursive_absolute(ordner)

	var err: int = img.save_png(p)

	if err != OK:

		print("[SHOT][FEHLER] %s err=%d" % [p, err])

		return

	print("[SHOT] %s (%dx%d)" % [p, img.get_width(), img.get_height()])







func _tex_img(tex: Texture2D) -> Image:

	if tex == null:

		return null

	var img: Image = tex.get_image()

	if img == null:

		return null

	if img.is_compressed():

		img.decompress()

	return img







func _sheet(cells: Array, cols: int, cw: int, ch: int, header: String, out_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("[SHEET][FEHLER] %s uebersprungen (headless: frame_post_draw feuert nie, Kontaktblatt braucht ein Fenster)" % out_name)
		return

	# Kontaktblatt aus echten Control-Knoten (SubViewport) - so sind die

	# Beschriftungen echte Schrift und nicht in die Pixel gemalt.

	var rows: int = int(ceil(float(cells.size()) / float(cols)))

	var head_h: int = 34 if header != "" else 0

	var w: int = cols * cw + 24

	var h: int = head_h + rows * ch + 24

	var vp := SubViewport.new()

	vp.size = Vector2i(w, h)

	vp.transparent_bg = false

	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	add_child(vp)

	var bg := ColorRect.new()

	bg.color = Color(0.05, 0.06, 0.09)

	bg.position = Vector2(0, 0)

	bg.size = Vector2(w, h)

	vp.add_child(bg)

	if header != "":

		var hl := Label.new()

		hl.text = header

		hl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))

		hl.add_theme_font_size_override("font_size", 16)

		hl.position = Vector2(12, 8)

		hl.size = Vector2(w - 24, 20)

		vp.add_child(hl)

	var grid := GridContainer.new()

	grid.columns = cols

	grid.position = Vector2(12, head_h)

	grid.add_theme_constant_override("h_separation", 2)

	grid.add_theme_constant_override("v_separation", 2)

	vp.add_child(grid)

	for c in cells:

		var cell := VBoxContainer.new()

		cell.custom_minimum_size = Vector2(cw, ch)

		cell.add_theme_constant_override("separation", 0)

		grid.add_child(cell)

		var tr := TextureRect.new()

		tr.texture = c["tex"]

		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		tr.custom_minimum_size = Vector2(cw, ch - 40)

		cell.add_child(tr)

		var l1 := Label.new()

		l1.text = str(c["line1"])

		l1.clip_text = true

		l1.add_theme_font_size_override("font_size", 13)

		l1.add_theme_color_override("font_color", Color(0.96, 0.96, 1.0))

		cell.add_child(l1)

		var l2 := Label.new()

		l2.text = str(c.get("line2", ""))

		l2.clip_text = true

		l2.add_theme_font_size_override("font_size", 11)

		l2.add_theme_color_override("font_color", Color(0.62, 0.70, 0.86))

		cell.add_child(l2)

	for _f in range(5):

		await get_tree().process_frame

	await RenderingServer.frame_post_draw

	var img: Image = vp.get_texture().get_image()

	var path: String = SHOT_DIR + out_name

	var err: int = img.save_png(path)

	print("[SHOT] %s (%dx%d) err=%d zellen=%d" % [path, img.get_width(), img.get_height(), err, cells.size()])

	vp.queue_free()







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






func _diag_bild_aus() -> void:
	var uim = gm.get("ui_manager")
	if uim == null:
		return
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		(ls as CanvasItem).visible = false
		(ls as Node).set_process(false)



func _diag_lum(c: Color) -> float:
	return (c.r * 0.299 + c.g * 0.587 + c.b * 0.114) * 255.0



func _shot_crop(name: String, r: Rect2) -> void:
	if DisplayServer.get_name() == "headless":
		print("[SHOT] %s uebersprungen (headless)" % name)
		return
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var x: int = clampi(int(r.position.x), 0, img.get_width() - 1)
	var y: int = clampi(int(r.position.y), 0, img.get_height() - 1)
	var w: int = clampi(int(r.size.x), 1, img.get_width() - x)
	var h: int = clampi(int(r.size.y), 1, img.get_height() - y)
	var crop: Image = img.get_region(Rect2i(x, y, w, h))
	crop.save_png(SHOT_DIR + name)
	print("[SHOT] %s (%dx%d) crop=%d,%d,%d,%d" % [SHOT_DIR + name, crop.get_width(), crop.get_height(), x, y, w, h])


# ---------------------------------------------------------------
# A — Jungle stillgelegt
# ---------------------------------------------------------------

func _alpha_mask(tex: Texture2D) -> PackedByteArray:
	var img: Image = tex.get_image()
	var out := PackedByteArray()
	out.resize(img.get_width() * img.get_height())
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			out[y * img.get_width() + x] = 1 if img.get_pixel(x, y).a > 0.4 else 0
	return out



func _iou(a: PackedByteArray, b: PackedByteArray) -> float:
	var inter: int = 0
	var uni: int = 0
	for i in range(a.size()):
		if a[i] == 1 or b[i] == 1:
			uni += 1
			if a[i] == 1 and b[i] == 1:
				inter += 1
	if uni == 0:
		return 0.0
	return float(inter) / float(uni)


# ================================================================
# v1.41 (S5): Profil-Migration v3 -> v4
# ================================================================


func _rgb_dist(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()



func _hat_metrics(head: Dictionary, hat_img: Image) -> Dictionary:
	var hx0: float = float(head["links"])
	var hx1: float = float(head["rechts"])
	var htop: float = float(head["top"])
	var hx0m: int = -1
	var hx1m: int = -1
	var hy0: int = -1
	var hy1: int = -1
	var total: int = 0
	var aussen: int = 0
	for y in range(hat_img.get_height()):
		for x in range(hat_img.get_width()):
			if hat_img.get_pixel(x, y).a <= 0.10:
				continue
			total += 1
			if hx0m < 0 or x < hx0m:
				hx0m = x
			if x > hx1m:
				hx1m = x
			if hy0 < 0:
				hy0 = y
			hy1 = y
			# "aussen" = neben dem Kopf (auf Kopfhoehe oder tiefer) und
			# weiter als 4 px von der Kopfsilhouette entfernt
			if float(y) >= htop and (float(x) < hx0 - 4.0 or float(x) > hx1 + 4.0):
				aussen += 1
	if total == 0:
		return { "ueberstand": 99, "ueber_l": 99, "ueber_r": 99, "schweben": 99,
			"aussen_proz": 100.0, "px": 0, "y0": 0, "y1": 0 }
	var ueber_l: int = maxi(0, int(round(hx0 - float(hx0m))))
	var ueber_r: int = maxi(0, int(round(float(hx1m) - hx1)))
	var schweben: int = maxi(0, int(round(htop - float(hy1))))
	return {
		"ueberstand": maxi(ueber_l, ueber_r),
		"ueber_l": ueber_l,
		"ueber_r": ueber_r,
		"schweben": schweben,
		"aussen_proz": 100.0 * float(aussen) / float(total),
		"px": total,
		"y0": hy0,
		"y1": hy1,
	}



func _nav_hit(ss: Node, id: String) -> Button:
	if ss == null:
		return null
	var tile: Node = ss.find_child("NavTile_%s" % id, true, false)
	if tile == null:
		return null
	for ch in tile.get_children():
		if ch is Button:
			return ch
	return null


