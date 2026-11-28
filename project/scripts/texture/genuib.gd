class_name GenUiB
extends TexDraw
# v1.88 (SPEC A3): 12 statische Erzeuger aus gen_ui.gd uebernommen
# (Zeilenidentisch; quertreffende Helfer werden klassenqualifiziert aufgerufen).

static func _kreuz_messung(img: Image, lock_rect: Rect2i = Rect2i(0, 0, 0, 0)) -> Dictionary:
	# v1.62 (A1/A5): Kreuz über PIXEL nachweisen, nicht über den Code.
	# Gezaehlt werden zusammenhaengende Glieder (Flood-Fill), die NICHT im
	# Schloss-Bereich liegen; jedes Glied wird seinem Diagonal-Arm zugeordnet.
	# Vier Arme mit je n Gliedern = Kreuz.
	var w: int = img.get_width()
	var h: int = img.get_height()
	var mid := Vector2(float(w) * 0.5, float(h) * 0.5)
	var groesse: float = minf(float(w), float(h))
	var maske: Image = _new_img(w, h)
	var deckend: int = 0
	for y in range(h):
		for x in range(w):
			var a: float = img.get_pixel(x, y).a
			if a <= 0.25:
				continue
			if lock_rect.size.x > 0:
				if x >= lock_rect.position.x - 1 and x <= lock_rect.position.x + lock_rect.size.x + 1 \
						and y >= lock_rect.position.y - 1 and y <= lock_rect.position.y + lock_rect.size.y + 1:
					continue
			maske.set_pixel(x, y, Color(1, 1, 1, 1))
			deckend += 1
	var min_flaeche: int = maxi(3, int(groesse / 12.0))
	var arm_lo: int = 0
	var arm_ro: int = 0
	var arm_lu: int = 0
	var arm_ru: int = 0
	var gesehen := {}
	for y in range(h):
		for x in range(w):
			if maske.get_pixel(x, y).a <= 0.0:
				continue
			if gesehen.has(Vector2i(x, y)):
				continue
			# Flood-Fill (Stack statt Rekursion - GDScript-Rekursionsgrenze)
			var stapel: Array = [Vector2i(x, y)]
			gesehen[Vector2i(x, y)] = true
			var flaeche: int = 0
			var sx: float = 0.0
			var sy: float = 0.0
			while stapel.size() > 0:
				var q: Vector2i = stapel.pop_back()
				flaeche += 1
				sx += float(q.x)
				sy += float(q.y)
				for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = q.x + n.x
					var ny: int = q.y + n.y
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					if gesehen.has(Vector2i(nx, ny)):
						continue
					if maske.get_pixel(nx, ny).a <= 0.0:
						continue
					gesehen[Vector2i(nx, ny)] = true
					stapel.append(Vector2i(nx, ny))
			if flaeche < min_flaeche:
				continue
			var cx: float = sx / float(flaeche)
			var cy: float = sy / float(flaeche)
			if cx < mid.x and cy < mid.y:
				arm_lo += 1
			elif cx >= mid.x and cy < mid.y:
				arm_ro += 1
			elif cx < mid.x and cy >= mid.y:
				arm_lu += 1
			else:
				arm_ru += 1
	var arme: int = 0
	var gl_min: int = 99
	for n in [arm_lo, arm_ro, arm_lu, arm_ru]:
		if n > 0:
			arme += 1
		gl_min = mini(gl_min, n)
	if gl_min == 99:
		gl_min = 0
	# Diagonalen: jede der beiden Linien muss auf BEIDEN Seiten decken
	var kette: int = 0
	for richtung in [Vector2(1.0, 1.0), Vector2(1.0, -1.0)]:
		var seiten: int = 0
		for s in [1.0, -1.0]:
			var r: Vector2 = richtung * float(s)
			var treffer: int = 0
			for i in range(200):
				var t: float = float(i) / 199.0
				var p: Vector2 = mid + r * lerpf(groesse * 0.06, groesse * 0.42, t)
				var px: int = clampi(int(round(p.x)), 0, w - 1)
				var py: int = clampi(int(round(p.y)), 0, h - 1)
				if img.get_pixel(px, py).a > 0.25:
					treffer += 1
			if treffer >= 6:
				seiten += 1
		if seiten == 2:
			kette += 1
	return { "kette": kette, "arme": arme, "kreuz": arme == 4, "glieder_je_arm": gl_min,
		"glieder": arm_lo + arm_ro + arm_lu + arm_ru, "deckend": deckend }



static func _lock_verschoben(lock: Image, base: int, shift: Vector2i) -> Image:
	# v1.62 (A2): Schloss-Ebene um `shift` verschieben (Pixelkopie, kein Tween).
	var out := _new_img(base, base)
	for y in range(base):
		for x in range(base):
			var sx: int = x - shift.x
			var sy: int = y - shift.y
			if sx < 0 or sy < 0 or sx >= base or sy >= base:
				continue
			out.set_pixel(x, y, lock.get_pixel(sx, sy))
	return out



static func _make_lock_chain(size: int = 96, col: Color = Color(0.82, 0.84, 0.90)) -> ImageTexture:
	# v1.62 (A1-A5): KREUZ statt einer Diagonale.
	# Zwei Diagonalen von Ecke zu Ecke, je 4 Glieder pro Arm. Das Schloss sitzt
	# in der Kreuzmitte und deckt den Kreuzungspunkt. Gezeichnet wird in 192 px
	# und danach auf die Kachelgroesse gerechnet (48/96/150) - Glieder und
	# Schloss skalieren mit der Kachel.
	const BASE := 192
	const GLIEDER := 4
	const MARGIN := 12.0
	const R_LINK := 6.5
	var edge := Color(0.05, 0.05, 0.07, 0.92)
	var link := Color(col.r, col.g, col.b, 0.90)     # halbtransparent -> Item bleibt lesbar (A3)
	var mid := float(BASE) * 0.5
	var img := _new_img(BASE, BASE)
	var ecken := [Vector2(MARGIN, MARGIN), Vector2(BASE - MARGIN, MARGIN),
		Vector2(BASE - MARGIN, BASE - MARGIN), Vector2(MARGIN, BASE - MARGIN)]
	var t_gl := [0.060, 0.250, 0.440, 0.620]
	for e in ecken:
		var a: Vector2 = e
		for i in range(GLIEDER):
			var p: Vector2 = a.lerp(Vector2(mid, mid), float(t_gl[i]))
			_ring(img, p.x, p.y, R_LINK, 3.0, edge)
			_ring(img, p.x, p.y, R_LINK, 2.0, link)
	# --- Schloss auf eigener Ebene (Buegel, Koerper, Schluesselloch) ---
	var lock := _new_img(BASE, BASE)
	_ring(lock, mid, 88.0, 15.0, 6.0, edge)
	_ring(lock, mid, 88.0, 15.0, 3.0, Color(0.88, 0.90, 0.96, 0.98))
	_rect(lock, int(mid) - 25, 92, 50, 40, edge)
	_rect(lock, int(mid) - 22, 95, 44, 34, Color(0.98, 0.80, 0.22, 0.99))
	_rect(lock, int(mid) - 22, 95, 44, 5, Color(1.0, 0.92, 0.55, 0.99))
	_disc(lock, mid, 110.0, 6.0, Color(0.12, 0.10, 0.08, 0.99))
	_rect(lock, int(mid) - 2, 110, 5, 12, Color(0.12, 0.10, 0.08, 0.99))
	# --- A2: Schloss in die Bildmitte schieben, dann MESSEN ---
	# Verschoben wird in der ZIELGROESSE (1-px-Schritte), nicht im 192er-Raster -
	# damit bleibt der Rest-Fehler bei einem halben Pixel (Raster-Grenze bei
	# ungerader BBox-Breite), statt sich auf 1 px aufzusummieren.
	var chain_final: Image = img
	var lock_final: Image = lock
	if size != BASE:
		chain_final = img.duplicate()
		chain_final.resize(size, size, Image.INTERPOLATE_CUBIC)
		lock_final = lock.duplicate()
		lock_final.resize(size, size, Image.INTERPOLATE_CUBIC)
	var versatz := Vector2i.ZERO
	var fertig: Image = chain_final.duplicate()
	var lb: Rect2i = GenUi._alpha_bbox(lock_final)
	for _i in range(4):
		var lock_shift: Image = _lock_verschoben(lock_final, size, versatz)
		fertig = chain_final.duplicate()
		fertig.blend_rect(lock_shift, Rect2i(0, 0, size, size), Vector2i.ZERO)
		lb = GenUi._alpha_bbox(lock_shift)
		var lcx: float = float(lb.position.x) + float(lb.size.x) * 0.5
		var lcy: float = float(lb.position.y) + float(lb.size.y) * 0.5
		var dx: float = float(size) * 0.5 - lcx
		var dy: float = float(size) * 0.5 - lcy
		if absf(dx) <= 0.5 and absf(dy) <= 0.5:
			break
		versatz += Vector2i(int(round(dx)), int(round(dy)))
	# --- Belege aus dem FERTIGEN Bild (A1/A2/A3/A5) ---
	var km: Dictionary = _kreuz_messung(fertig, lb)
	var dk: Dictionary = GenUi._alpha_deckung(fertig)
	var lcx2: float = float(lb.position.x) + float(lb.size.x) * 0.5
	var lcy2: float = float(lb.position.y) + float(lb.size.y) * 0.5
	var abw: float = Vector2(lcx2 - float(size) * 0.5, lcy2 - float(size) * 0.5).length()
	print("[TEX][LOCK] px=%d kette=%d kreuz=%s glieder_je_arm=%d schloss_mitte=(%.1f,%.1f) abweichung=%.1fpx mitte_ok=%s deckung=%.1f%% hart=%.1f%% rand=%d schloss_breite=%.0f" % [
		size, int(km["kette"]), str(bool(km["kreuz"])), int(km["glieder_je_arm"]),
		lcx2, lcy2, abw, str(abw <= 0.5), float(dk["eff"]), float(dk["hart"]), int(dk["rand"]), float(lb.size.x)])
	return ImageTexture.create_from_image(fertig)



static func _make_shoot_button() -> ImageTexture:
	# v1.48 (C3): In 512 px zeichnen, mit Kantenglaettung, dann auf 256 px
	# herunterrechnen - gleiches Design (roter Knopf, Ring, Zielpunkt), aber
	# ohne Treppchen und ohne einzelne Streupixel.
	var big: int = 512
	var img = _new_img(big, big)
	var c := float(big) * 0.5
	_aa = true
	_aa_n = 4
	# Aussenkontur + Fuellung
	_disc(img, c, c, 248.0, OUTLINE)
	_disc(img, c, c, 240.0, Color(0.72, 0.14, 0.12))
	_disc(img, c, c, 226.0, Color(0.90, 0.22, 0.19))
	# Ring (dicker, geschlossen)
	_ring(img, c, c, 176.0, 26.0, Color(0.99, 0.96, 0.90, 0.95))
	_ring(img, c, c, 176.0, 10.0, Color(1.0, 0.86, 0.36))
	# Zielkreuz
	_disc(img, c, c, 74.0, OUTLINE)
	_disc(img, c, c, 66.0, Color(0.99, 0.97, 0.92))
	_disc(img, c, c, 40.0, Color(0.86, 0.16, 0.14))
	_disc(img, c, c, 20.0, Color(1.0, 0.88, 0.30))
	# Vier Zielstriche (aussen am Ring)
	for ang in [0.0, PI * 0.5, PI, PI * 1.5]:
		var a := Vector2(cos(ang), sin(ang))
		var cv := Vector2(c, c)
		_thick_line(img, cv + a * 196.0, cv + a * 232.0, 9.0, OUTLINE)
		_thick_line(img, cv + a * 198.0, cv + a * 228.0, 5.0, Color(0.99, 0.96, 0.90))
	_aa = false
	_aa_n = 4
	img.resize(256, 256, Image.INTERPOLATE_CUBIC)
	var mess := _isolated_pixels(img)
	print("[BTN][PIXEL] knopf=shoot px=256 einsam=%d anteil=%.2f%%" % [int(mess["einsam"]), float(mess["anteil"])])
	return ImageTexture.create_from_image(img)



static func _isolated_pixels(img: Image) -> Dictionary:
	# v1.48 (C3): Anteil Pixel, deren vier Nachbarn alle (fast) leer sind.
	var w: int = img.get_width()
	var h: int = img.get_height()
	var einsam: int = 0
	var voll: int = 0
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			if img.get_pixel(x, y).a <= 0.35:
				continue
			voll += 1
			var n: int = 0
			if img.get_pixel(x + 1, y).a > 0.10:
				n += 1
			if img.get_pixel(x - 1, y).a > 0.10:
				n += 1
			if img.get_pixel(x, y + 1).a > 0.10:
				n += 1
			if img.get_pixel(x, y - 1).a > 0.10:
				n += 1
			if n == 0:
				einsam += 1
	var anteil: float = 100.0 * float(einsam) / float(maxi(1, voll))
	return { "einsam": einsam, "anteil": anteil, "voll": voll}



static func _make_arrow_marker() -> ImageTexture:
	# Runde 31: Richtungspfeil zum letzten Monster (zeigt nach OBEN, wird gedreht)
	var img = _new_img(64, 64)
	_tri(img, Vector2(32.0, 4.0), Vector2(61.0, 42.0), Vector2(3.0, 42.0), OUTLINE)
	_tri(img, Vector2(32.0, 12.0), Vector2(54.0, 39.0), Vector2(10.0, 39.0), Color(1.0, 0.55, 0.12))
	_tri(img, Vector2(32.0, 20.0), Vector2(46.0, 35.0), Vector2(18.0, 35.0), Color(1.0, 0.86, 0.38))
	_rect(img, 25, 38, 14, 22, OUTLINE)
	_rect(img, 28, 40, 8, 18, Color(1.0, 0.72, 0.22))
	return ImageTexture.create_from_image(img)



static func _make_force_field() -> ImageTexture:
	# Runde 39: sichtbares Hexagon-Kraftfeld
	var img = _new_img(256, 256)
	var line_c := Color(0.45, 0.85, 1.0, 0.85)
	var fill_c := Color(0.30, 0.60, 1.0, 0.16)
	var pts: Array = []
	for i in range(6):
		var a: float = PI / 6.0 + float(i) * TAU / 6.0
		pts.append(Vector2(128.0 + cos(a) * 120.0, 128.0 + sin(a) * 120.0))
	for i in range(6):
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[(i + 1) % 6]
		_tri(img, p1, p2, Vector2(128, 128), fill_c)
	# Hexagon-Ringe + Ecken
	for ring in [1.0, 0.72, 0.44]:
		var rpts: Array = []
		for i in range(6):
			var a2: float = PI / 6.0 + float(i) * TAU / 6.0
			rpts.append(Vector2(128.0 + cos(a2) * 120.0 * ring, 128.0 + sin(a2) * 120.0 * ring))
		for i in range(6):
			var q1: Vector2 = rpts[i]
			var q2: Vector2 = rpts[(i + 1) % 6]
			_tri(img, q1, q2, Vector2(128, 128), Color(0, 0, 0, 0))
		_rect(img, int(rpts[0].x) - 2, int(rpts[0].y) - 2, 4, 4, line_c)
		_rect(img, int(rpts[2].x) - 2, int(rpts[2].y) - 2, 4, 4, line_c)
		_rect(img, int(rpts[4].x) - 2, int(rpts[4].y) - 2, 4, 4, line_c)
	return ImageTexture.create_from_image(img)



static func _make_map_icon_earth(season: String) -> ImageTexture:
	# Runde 43: ERDE - Landschaft mit Himmel, Sonne, Huegel und Baum
	var px: int = 16
	var small := _px_canvas(px)
	var sky := Color(0.42, 0.68, 0.92)
	var ground := Color(0.48, 0.76, 0.36)
	var dark_g := Color(0.30, 0.56, 0.22)
	var sun := Color(1.0, 0.88, 0.30)
	var tree := Color(0.18, 0.48, 0.20)
	match season:
		"desert":
			sky = Color(0.92, 0.72, 0.42)
			ground = Color(0.88, 0.76, 0.44)
			dark_g = Color(0.68, 0.56, 0.28)
			tree = Color(0.42, 0.60, 0.24)
		"ice":
			sky = Color(0.62, 0.78, 0.92)
			ground = Color(0.86, 0.93, 0.98)
			dark_g = Color(0.66, 0.78, 0.88)
			tree = Color(0.40, 0.58, 0.52)
		"lava":
			sky = Color(0.32, 0.14, 0.16)
			ground = Color(0.36, 0.20, 0.20)
			dark_g = Color(0.22, 0.10, 0.10)
			tree = Color(0.55, 0.22, 0.12)
	# Himmel oben
	for y in range(0, 6):
		for x in range(px):
			small.set_pixel(x, y, sky)
	# Sonne
	small.set_pixel(12, 1, sun)
	small.set_pixel(11, 1, sun)
	small.set_pixel(12, 2, sun)
	small.set_pixel(13, 2, sun)
	# Huegel-Linie
	for x in range(px):
		var h: int = 6 + int(round(sin(float(x) * 0.55) * 1.4))
		for y in range(h, px):
			small.set_pixel(x, y, ground)
	# dunkle Kante
	for x in range(px):
		var h2: int = 6 + int(round(sin(float(x) * 0.55) * 1.4))
		small.set_pixel(x, h2, dark_g)
	# Baum links
	for y in range(6, 10):
		small.set_pixel(4, y, tree)
	small.set_pixel(3, 7, tree)
	small.set_pixel(5, 7, tree)
	small.set_pixel(4, 5, tree)
	# Busch rechts
	small.set_pixel(11, 10, dark_g)
	small.set_pixel(12, 10, dark_g)
	small.set_pixel(11, 11, dark_g)
	_px_outline(small, px, Color(0.10, 0.12, 0.16))
	small.resize(px * 4, px * 4, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)



static func _make_map_icon_mars() -> ImageTexture:
	# Runde 43: MARS - roter Boden, Krater, Felsbrocken, Antenne
	var px: int = 16
	var small := _px_canvas(px)
	var sky := Color(0.72, 0.34, 0.26)
	var ground := Color(0.82, 0.44, 0.30)
	var dark := Color(0.52, 0.24, 0.18)
	var rock := Color(0.46, 0.30, 0.26)
	for y in range(0, 5):
		for x in range(px):
			small.set_pixel(x, y, sky)
	for y in range(5, px):
		for x in range(px):
			small.set_pixel(x, y, ground)
	# Horizont-Kante
	for x in range(px):
		small.set_pixel(x, 5, dark)
	# Krater (Ring)
	for i in range(4):
		small.set_pixel(3 + i, 9, dark)
		small.set_pixel(11 - i, 9, dark)
		small.set_pixel(2, 10 + i, dark)
		small.set_pixel(13, 10 + i, dark)
	small.set_pixel(4, 10, ground.darkened(0.10))
	small.set_pixel(5, 10, ground.darkened(0.10))
	small.set_pixel(10, 10, ground.darkened(0.10))
	# Felsen links
	small.set_pixel(2, 12, rock)
	small.set_pixel(3, 11, rock)
	small.set_pixel(3, 12, rock)
	small.set_pixel(2, 13, rock)
	# Antenne rechts (Mars-Rover)
	small.set_pixel(12, 8, Color(0.70, 0.72, 0.78))
	small.set_pixel(12, 9, Color(0.70, 0.72, 0.78))
	small.set_pixel(11, 7, Color(0.94, 0.40, 0.28))
	small.set_pixel(13, 12, Color(0.30, 0.26, 0.24))
	small.set_pixel(14, 12, Color(0.30, 0.26, 0.24))
	_px_outline(small, px, Color(0.16, 0.08, 0.06))
	small.resize(px * 4, px * 4, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)



static func _make_map_icon_jungle() -> ImageTexture:
	# Runde 43: JUNGLE - dichtes Blattdach, Lianen, Vulkan, Banane
	var px: int = 16
	var small := _px_canvas(px)
	var deep := Color(0.12, 0.30, 0.16)
	var leaf := Color(0.24, 0.56, 0.24)
	var leaf2 := Color(0.36, 0.68, 0.28)
	var ground := Color(0.20, 0.40, 0.20)
	for y in range(0, px):
		for x in range(px):
			small.set_pixel(x, y, deep)
	# Blattdach oben (3 Ebenen)
	for y in range(0, 4):
		for x in range(px):
			small.set_pixel(x, y, leaf if (x + y) % 3 == 0 else leaf2)
	for y in range(4, 6):
		for x in range(px):
			small.set_pixel(x, y, leaf.darkened(0.18))
	# Boden
	for y in range(12, px):
		for x in range(px):
			small.set_pixel(x, y, ground)
	# Stamm
	for y in range(5, 13):
		small.set_pixel(7, y, Color(0.34, 0.24, 0.14))
		small.set_pixel(8, y, Color(0.28, 0.19, 0.11))
	# Liane links
	for y in range(3, 10):
		small.set_pixel(2, y, leaf2)
	small.set_pixel(3, 8, leaf2)
	small.set_pixel(3, 9, leaf2)
	# Banane rechts (gelb)
	small.set_pixel(12, 9, Color(0.98, 0.86, 0.20))
	small.set_pixel(13, 9, Color(0.98, 0.86, 0.20))
	small.set_pixel(13, 10, Color(0.90, 0.78, 0.16))
	small.set_pixel(12, 8, Color(0.40, 0.62, 0.20))
	# Vulkan-Rauch
	small.set_pixel(11, 1, Color(0.62, 0.58, 0.60))
	small.set_pixel(12, 0, Color(0.62, 0.58, 0.60))
	_px_outline(small, px, Color(0.06, 0.14, 0.08))
	small.resize(px * 4, px * 4, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)



static func _make_map_icon_volt() -> ImageTexture:
	# Runde 43: ELEKTRO-WELT - Blitz, Spulen, Kabel auf dunklem Stahl
	var px: int = 16
	var small := _px_canvas(px)
	var steel := Color(0.18, 0.20, 0.30)
	var steel2 := Color(0.26, 0.29, 0.42)
	var bolt := Color(1.0, 0.86, 0.22)
	var bolt2 := Color(1.0, 0.97, 0.65)
	for y in range(px):
		for x in range(px):
			small.set_pixel(x, y, steel if (x + y) % 4 == 0 else steel2)
	# Spulen links + rechts
	for y in range(4, 11):
		small.set_pixel(1, y, Color(0.55, 0.40, 0.16))
		small.set_pixel(14, y, Color(0.55, 0.40, 0.16))
	for x in range(1, 4):
		small.set_pixel(x, 4, Color(0.75, 0.56, 0.22))
		small.set_pixel(x, 10, Color(0.75, 0.56, 0.22))
	for x in range(12, 15):
		small.set_pixel(x, 4, Color(0.75, 0.56, 0.22))
		small.set_pixel(x, 10, Color(0.75, 0.56, 0.22))
	# Blitz in der Mitte
	var b := [[8,1],[7,2],[6,3],[5,4],[4,5],[8,5],[9,6],[10,7],[11,8],[12,9],[11,10],[10,11],[9,12],[8,13],[7,12],[6,11],[5,10],[4,9],[5,8],[6,7],[7,6],[8,5]]
	for p in b:
		small.set_pixel(int(p[0]), int(p[1]), bolt)
	small.set_pixel(6, 4, bolt2)
	small.set_pixel(5, 5, bolt2)
	small.set_pixel(9, 6, bolt2)
	_px_outline(small, px, Color(0.06, 0.06, 0.10))
	small.resize(px * 4, px * 4, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)



static func _make_map_icon(base: Color, accent: Color, motif: String) -> ImageTexture:
	# Runde 42: echtes PIXEL-ART-Icon.
	# 16x16 Pixel 4x hochskaliert (NEAREST) -> harte Kanten, keine weichen Verlaeufe.
	var px: int = 16
	var big: int = 4
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	for y in range(px):
		for x in range(px):
			var c := base if (x + y) % 2 == 0 else base.darkened(0.16)
			small.set_pixel(x, y, c)
	var dark := accent.darkened(0.45)
	match motif:
		"tuft":
			for hx in [5, 9, 12]:
				for i in range(4):
					small.set_pixel(hx, 9 - i, accent)
				small.set_pixel(hx - 1, 8, accent.darkened(0.22))
				small.set_pixel(hx + 1, 7, accent.darkened(0.22))
		"cactus":
			for i in range(8):
				small.set_pixel(7, 13 - i, accent)
			for i in range(3):
				small.set_pixel(5, 10 - i, accent)
				small.set_pixel(9, 8 - i, accent)
			small.set_pixel(4, 11, accent)
			small.set_pixel(10, 9, accent)
		"ice":
			# Runde 42: Breite begrenzt (max 8 Pixel je Seite), sonst Out-of-Bounds
			for i in range(9):
				var w: int = mini(8, 9 - i)
				for j in range(w):
					small.set_pixel(8 - j, 12 - i, accent)
					small.set_pixel(8 + j, 12 - i, accent)
			for i in range(3):
				var w2: int = mini(4, 4 - i)
				for j in range(w2):
					small.set_pixel(8 - j, 10 - i, Color(1, 1, 1))
					small.set_pixel(8 + j, 10 - i, Color(1, 1, 1))
		"lava":
			for i in range(4):
				small.set_pixel(5 - i, 11, accent)
				small.set_pixel(5 + i, 11, accent)
				small.set_pixel(5, 11 - i, accent)
				small.set_pixel(5, 11 + i, accent)
			small.set_pixel(4, 10, accent.lightened(0.35))
			small.set_pixel(6, 10, accent.lightened(0.35))
			small.set_pixel(4, 12, accent.lightened(0.35))
			small.set_pixel(6, 12, accent.lightened(0.35))
			small.set_pixel(5, 10, accent.lightened(0.55))
			small.set_pixel(5, 12, accent.lightened(0.55))
	for i in range(px):
		small.set_pixel(i, 0, dark)
		small.set_pixel(i, px - 1, dark)
		small.set_pixel(0, i, dark)
		small.set_pixel(px - 1, i, dark)
	# Runde 42: resize() mutiert in Godot 4 (gibt void zurueck)
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)
