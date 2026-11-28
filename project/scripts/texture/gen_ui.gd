class_name GenUi
extends TexDraw


static func _make_crosshair_icon() -> ImageTexture:
	# Runde 43: Pixel-Art-Fadenkreuz (16x16, 4x NEAREST) - einheitlich mit
	# der Muenze und den uebrigen Item-Icons.
	var px: int = 16
	var big: int = 4
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	var edge := Color(0.32, 0.10, 0.08)
	var mid := Color(1.0, 0.38, 0.28)
	var light := Color(1.0, 0.68, 0.52)
	# Ring (Pixelkreis) + Kreuzstifte
	for y in range(px):
		for x in range(px):
			var dx: float = float(x) - 7.5
			var dy: float = float(y) - 7.5
			var d: float = sqrt(dx * dx + dy * dy)
			if d >= 3.6 and d <= 6.4:
				small.set_pixel(x, y, mid)
	for i in range(4):
		var o: int = 7 - i
		small.set_pixel(7, o, mid)
		small.set_pixel(8, o, mid)
		small.set_pixel(o, 7, mid)
		small.set_pixel(o, 8, mid)
	# Innerer Ring hell
	for y in range(px):
		for x in range(px):
			var dx2: float = float(x) - 7.5
			var dy2: float = float(y) - 7.5
			var d2: float = sqrt(dx2 * dx2 + dy2 * dy2)
			if d2 >= 4.6 and d2 <= 5.4:
				small.set_pixel(x, y, light)
	# Mitte dunkel + Kern
	small.set_pixel(7, 7, edge)
	small.set_pixel(8, 7, edge)
	small.set_pixel(7, 8, edge)
	small.set_pixel(8, 8, edge)
	# Kontur nachziehen
	for y in range(px):
		for x in range(px):
			if small.get_pixel(x, y).a > 0.0:
				var up: bool = y + 1 < px and small.get_pixel(x, y + 1).a > 0.0
				var dn: bool = y - 1 >= 0 and small.get_pixel(x, y - 1).a > 0.0
				var lf: bool = x + 1 < px and small.get_pixel(x + 1, y).a > 0.0
				var rt: bool = x - 1 >= 0 and small.get_pixel(x - 1, y).a > 0.0
				if not (up and dn and lf and rt):
					small.set_pixel(x, y, edge)
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)


static func _make_gear_icon() -> ImageTexture:
	var img = _new_img(96, 96)
	# Zahnrad: 8 Zähne + Ring + Nabe
	for i in range(8):
		var a := TAU * float(i) / 8.0
		var c := Vector2(48, 48) + Vector2(cos(a), sin(a)) * 36.0
		_outlined_disc(img, int(c.x), int(c.y), 12, Color(0.86, 0.89, 0.96), 2)
	_outlined_disc(img, 48, 48, 30, Color(0.86, 0.89, 0.96), 3)
	_disc(img, 48, 48, 13, Color(0.30, 0.34, 0.42))
	_disc(img, 48, 48, 9, Color(0.14, 0.16, 0.22))
	return ImageTexture.create_from_image(img)


static func _make_shield_icon() -> ImageTexture:
	# Runde 43: Pixel-Art-Schild (16x16, 4x NEAREST) - vorher war es ein
	# weiches Dreieck und brach die Einheitlichkeit der Icon-Reihe.
	var px: int = 16
	var big: int = 4
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	var edge := Color(0.12, 0.16, 0.26)
	var body := Color(0.36, 0.62, 0.92)
	var light := Color(0.72, 0.88, 1.0)
	# Schildform in Pixelstufen
	for y in range(3, 12):
		var w: int = 5
		if y > 6:
			w = 5 - (y - 6)
		if y >= 11:
			w = 1
		for x in range(8 - w, 8 + w):
			small.set_pixel(x, y, body)
	# Spitze
	small.set_pixel(7, 12, body)
	small.set_pixel(8, 12, body)
	small.set_pixel(7, 13, body.darkened(0.2))
	small.set_pixel(8, 13, body.darkened(0.2))
	# Innerer Rand + Glanz
	for y in range(4, 11):
		small.set_pixel(6, y, light)
	small.set_pixel(7, 4, light)
	small.set_pixel(8, 4, light)
	# Mittelstreifen
	for y in range(5, 11):
		small.set_pixel(7, y, light.darkened(0.15))
		small.set_pixel(8, y, light.darkened(0.15))
	# Kontur
	_px_outline(small, px, edge)
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)


static func _make_revive_icon() -> ImageTexture:
	# v1.41 (F3): eigenes Icon fuer "LEBEN ZURUECK" - Herz mit Pfeil nach oben.
	# Vorher hatte dieser Artikel gar keine Grafik (nur Text).
	var px: int = 16
	var big: int = 4
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	var edge := Color(0.16, 0.06, 0.10)
	var rot := Color(0.90, 0.24, 0.28)
	var light := Color(1.0, 0.55, 0.55)
	var arr := Color(0.45, 0.95, 0.60)
	# Herz in Pixelstufen (untere 10 Zeilen)
	var rows := [
		".XXX..XXX.",
		"XXXXXXXXX.",
		"XXXXXXXXXX",
		"XXXXXXXXXX",
		".XXXXXXXX.",
		"..XXXXXX..",
		"...XXXX...",
		"....XX...."
	]
	for y in range(rows.size()):
		var r: String = str(rows[y])
		for x in range(10):
			if x < r.length() and str(r[x]) == "X":
				small.set_pixel(3 + x, 6 + y, rot)
	# Glanzkante links oben
	small.set_pixel(5, 7, light)
	small.set_pixel(6, 7, light)
	small.set_pixel(4, 8, light)
	# Pfeil nach oben (Wiederbelebung)
	for y in range(2, 7):
		small.set_pixel(8, y, arr)
	small.set_pixel(7, 3, arr)
	small.set_pixel(9, 3, arr)
	small.set_pixel(6, 4, arr)
	small.set_pixel(10, 4, arr)
	_px_outline(small, px, edge)
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	print("[TEX][NEU] icon_revive gezeichnet (%dx%d)" % [px * big, px * big])
	return ImageTexture.create_from_image(small)


static func _make_nav_icon(kind: String) -> ImageTexture:
	var px: int = 16
	var big: int = 4
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	var dark := Color(0.10, 0.10, 0.16)
	match kind:
		"lan":
			# Zwei Spieler + Verbindung
			_outlined_disc(small, 5, 6, 3, Color(0.95, 0.72, 0.30), 1)
			_outlined_disc(small, 11, 6, 3, Color(0.40, 0.78, 0.95), 1)
			_rect(small, 2, 10, 6, 4, dark)
			_rect(small, 8, 10, 6, 4, dark)
			_rect(small, 6, 5, 4, 1, Color(0.60, 0.95, 0.60))
		"char":
			# Heldenkopf
			_outlined_disc(small, 8, 7, 5, Color(0.95, 0.75, 0.55), 1)
			_ellipse(small, 8, 4, 5, 3, Color(0.45, 0.25, 0.10), true)
			_px(small, 6, 7, dark)
			_px(small, 10, 7, dark)
			_rect(small, 6, 10, 5, 1, dark)
			_rect(small, 4, 12, 8, 3, Color(0.30, 0.55, 0.95))
		"shop":
			# Truhe
			_rect(small, 3, 6, 10, 6, Color(0.72, 0.48, 0.22))
			_rect(small, 2, 4, 12, 3, Color(0.88, 0.62, 0.26))
			_rect(small, 6, 4, 4, 8, Color(0.55, 0.38, 0.16))
			_rect(small, 7, 7, 2, 2, Color(0.98, 0.85, 0.30))
		"level":
			# v1.67: Stufen - drei aufsteigende Balken + Stern
			_rect(small, 3, 10, 3, 4, Color(0.62, 0.52, 0.95))
			_rect(small, 7, 7, 3, 7, Color(0.76, 0.66, 1.00))
			_rect(small, 11, 4, 3, 10, Color(0.92, 0.84, 1.00))
			_disc(small, 8, 2, 1.4, Color(1.0, 0.88, 0.35))
		"lb":
			# v1.72 (A3): Bestenliste - Podest mit Siegerstern
			_rect(small, 2, 11, 4, 4, Color(0.56, 0.62, 0.72))
			_rect(small, 6, 8, 4, 7, Color(0.96, 0.78, 0.24))
			_rect(small, 10, 10, 4, 5, Color(0.72, 0.48, 0.26))
			_rect(small, 1, 15, 14, 1, dark)
			_disc(small, 8, 5, 1.6, Color(1.0, 0.93, 0.45))
		"medal":
			# v1.67: Erfolg - Medaille am Band
			_rect(small, 5, 1, 6, 5, Color(0.86, 0.30, 0.28))
			_rect(small, 6, 6, 4, 2, Color(0.62, 0.20, 0.20))
			_outlined_disc(small, 8, 11, 4, Color(0.98, 0.80, 0.30), 1)
			_disc(small, 8, 11, 2, Color(1.0, 0.93, 0.62))
		"coll":
			# Raster (Sammlung)
			for gy in range(3, 14, 5):
				for gx in range(3, 14, 5):
					_rect(small, gx, gy, 4, 4, Color(0.62, 0.42, 0.85))
					_rect(small, gx + 1, gy + 1, 2, 2, Color(0.85, 0.72, 0.98))
		"chal":
			# Klemmbrett mit Haken (Aufgaben)
			_rect(small, 3, 3, 10, 11, Color(0.98, 0.80, 0.22))
			_rect(small, 4, 4, 8, 9, Color(0.92, 0.92, 0.96))
			_rect(small, 6, 2, 4, 2, dark)
			_rect(small, 5, 6, 2, 2, Color(0.30, 0.78, 0.45))
			_rect(small, 8, 6, 3, 1, dark)
			_rect(small, 5, 9, 2, 2, Color(0.30, 0.78, 0.45))
			_rect(small, 8, 9, 3, 1, dark)
		"map":
			# Weltkarte
			_rect(small, 2, 3, 12, 10, Color(0.20, 0.56, 0.68))
			_rect(small, 4, 5, 3, 2, Color(0.60, 0.85, 0.40))
			_rect(small, 8, 8, 4, 2, Color(0.60, 0.85, 0.40))
			_rect(small, 5, 9, 2, 2, Color(0.95, 0.85, 0.35))
	_px_outline(small, px, dark)
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)


static func _make_chal_icon(kind: String, size: int = 128) -> ImageTexture:
	# v1.44 (C3): sechs Aufgaben-Motive, 128 px, flache Fuellung, 3-px-Kontur,
	# ohne Text. Gleiche Palette wie die uebrigen UI-Icons.
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ink := Color(0.10, 0.10, 0.16)
	var gold := Color(0.98, 0.80, 0.22)
	var steel := Color(0.66, 0.72, 0.82)
	var red := Color(0.86, 0.24, 0.28)
	var green := Color(0.30, 0.78, 0.45)
	var wood := Color(0.72, 0.48, 0.22)
	match kind:
		"revolver":
			# Revolver in Seitenansicht: Lauf nach rechts, Trommel, Griff,
			# Abzugsbuegel, Hahn. Alles zusammenhaengend gezeichnet, damit die
			# Silhouette auf 128 px als Waffe lesbar bleibt.
			# Lauf
			_rect(img, 62, 42, 58, 20, ink)
			_rect(img, 65, 45, 52, 14, steel)
			_rect(img, 65, 45, 52, 5, Color(0.86, 0.90, 0.96))
			_rect(img, 114, 38, 8, 28, ink)
			_rect(img, 116, 41, 4, 22, Color(0.50, 0.55, 0.64))
			# Rahmen ueber der Trommel
			_rect(img, 44, 34, 28, 12, ink)
			_rect(img, 47, 37, 22, 6, steel)
			# Hahn
			_rect(img, 34, 22, 12, 18, ink)
			_rect(img, 37, 25, 6, 12, Color(0.50, 0.55, 0.64))
			# Trommel
			_disc(img, 50, 58, 24, ink, true)
			_disc(img, 50, 58, 19, Color(0.78, 0.83, 0.90), true)
			_disc(img, 50, 58, 6, ink, true)
			for i in range(3):
				var a: float = -0.6 + float(i) * 1.6
				_disc(img, 50 + cos(a) * 11.0, 58 + sin(a) * 11.0, 3.5, Color(0.42, 0.46, 0.54), true)
			# Griff (Holz) mit Kontur
			_tri(img, Vector2(28, 62), Vector2(52, 66), Vector2(30, 116), ink)
			_tri(img, Vector2(32, 66), Vector2(47, 69), Vector2(33, 110), wood)
			_rect(img, 34, 76, 10, 3, Color(0.50, 0.32, 0.14))
			_rect(img, 33, 88, 9, 3, Color(0.50, 0.32, 0.14))
			# Abzugsbuegel
			_ring(img, 58, 74, 12, 5.0, ink)
			_rect(img, 54, 70, 6, 10, gold)
		"shield":
			# Schild mit durchgestrichenem Balken
			_rect(img, 26, 30, 76, 40, ink)
			_tri(img, Vector2(20, 64), Vector2(108, 64), Vector2(64, 114), ink)
			_rect(img, 29, 33, 70, 34, steel)
			_tri(img, Vector2(26, 62), Vector2(102, 62), Vector2(64, 108), steel)
			_thick_line(img, Vector2(36, 96), Vector2(92, 34), 8.0, red)
			_thick_line(img, Vector2(36, 96), Vector2(92, 34), 3.0, Color(1.0, 0.62, 0.55))
		"crown":
			# Boss-Krone
			_tri(img, Vector2(20, 92), Vector2(44, 92), Vector2(30, 26), ink)
			_tri(img, Vector2(52, 92), Vector2(76, 92), Vector2(64, 14), ink)
			_tri(img, Vector2(84, 92), Vector2(108, 92), Vector2(98, 26), ink)
			_tri(img, Vector2(24, 90), Vector2(40, 90), Vector2(30, 30), gold)
			_tri(img, Vector2(56, 90), Vector2(72, 90), Vector2(64, 19), gold)
			_tri(img, Vector2(88, 90), Vector2(104, 90), Vector2(98, 30), gold)
			_rect(img, 18, 84, 92, 26, ink)
			_rect(img, 21, 87, 86, 20, gold)
			_rect(img, 21, 94, 86, 6, Color(0.82, 0.58, 0.12))
			_disc(img, 64, 84, 7, red, true)
		"clock":
			# Stoppuhr
			_rect(img, 54, 12, 20, 16, ink)
			_rect(img, 57, 15, 14, 10, gold)
			_disc(img, 64, 72, 46, ink, true)
			_disc(img, 64, 72, 41, gold, true)
			_disc(img, 64, 72, 32, Color(0.96, 0.97, 0.99), true)
			_thick_line(img, Vector2(64, 72), Vector2(64, 48), 5.0, ink)
			_thick_line(img, Vector2(64, 72), Vector2(84, 82), 5.0, red)
			_disc(img, 64, 72, 6, ink, true)
			_rect(img, 30, 20, 22, 8, ink)
		"heart":
			# Herz auf Schild
			_rect(img, 24, 26, 80, 42, ink)
			_tri(img, Vector2(18, 60), Vector2(110, 60), Vector2(64, 116), ink)
			_rect(img, 27, 29, 74, 36, green)
			_tri(img, Vector2(24, 58), Vector2(104, 58), Vector2(64, 110), green)
			_disc(img, 50, 54, 17, ink, true)
			_disc(img, 78, 54, 17, ink, true)
			_tri(img, Vector2(33, 56), Vector2(95, 56), Vector2(64, 98), ink)
			_disc(img, 50, 54, 13, red, true)
			_disc(img, 78, 54, 13, red, true)
			_tri(img, Vector2(37, 56), Vector2(91, 56), Vector2(64, 93), red)
			_disc(img, 44, 46, 4, Color(1.0, 0.70, 0.68), true)
		"chest":
			# Schatzkiste
			_rect(img, 16, 50, 96, 60, ink)
			_rect(img, 19, 53, 90, 54, wood)
			_rect(img, 12, 36, 104, 22, ink)
			_rect(img, 15, 39, 98, 16, Color(0.86, 0.62, 0.28))
			_rect(img, 56, 36, 16, 74, gold)
			_rect(img, 54, 64, 20, 18, gold)
			_disc(img, 64, 73, 5, ink, true)
			_rect(img, 61, 76, 6, 10, ink)
		"shotgun":
			# Doppellauf-Flinte: Empfaenger, zwei runde Laeufe nach rechts
			_rect(img, 34, 46, 56, 34, ink)
			_rect(img, 37, 49, 50, 28, Color(0.46, 0.50, 0.58))
			_rect(img, 40, 52, 44, 8, Color(0.82, 0.86, 0.92))
			_rect(img, 86, 44, 30, 16, ink)
			_rect(img, 86, 46, 26, 12, steel)
			_rect(img, 86, 66, 30, 16, ink)
			_rect(img, 86, 68, 26, 12, steel)
			_disc(img, 112, 51, 8, ink, true)
			_disc(img, 112, 51, 5, Color(0.16, 0.17, 0.22), true)
			_disc(img, 112, 73, 8, ink, true)
			_disc(img, 112, 73, 5, Color(0.16, 0.17, 0.22), true)
			_ring(img, 62, 78, 14, 6.0, ink)
			_rect(img, 58, 78, 8, 12, gold)
			_tri(img, Vector2(10, 96), Vector2(44, 82), Vector2(40, 112), ink)
			_tri(img, Vector2(14, 96), Vector2(42, 85), Vector2(38, 106), wood)
		"armor":
			# Panzerschild: geschient, mit Nieten und Goldband
			_rect(img, 24, 24, 80, 44, ink)
			_tri(img, Vector2(18, 62), Vector2(110, 62), Vector2(64, 114), ink)
			_rect(img, 27, 27, 74, 38, Color(0.52, 0.58, 0.68))
			_tri(img, Vector2(24, 60), Vector2(104, 60), Vector2(64, 108), Color(0.52, 0.58, 0.68))
			_rect(img, 27, 54, 74, 12, gold)
			_rect(img, 27, 66, 74, 4, Color(0.72, 0.52, 0.14))
			for px in [34, 64, 94]:
				_disc(img, float(px), 36.0, 6, ink, true)
				_disc(img, float(px), 36.0, 3, Color(0.86, 0.90, 0.96), true)
			_disc(img, 64, 84, 8, gold, true)
		"anvil":
			# Amboss (EISERN): massiver Block, Horn links
			_rect(img, 30, 40, 74, 20, ink)
			_rect(img, 33, 43, 68, 14, Color(0.60, 0.66, 0.76))
			_tri(img, Vector2(30, 43), Vector2(8, 52), Vector2(30, 60), ink)
			_tri(img, Vector2(30, 46), Vector2(14, 52), Vector2(30, 57), Color(0.60, 0.66, 0.76))
			_rect(img, 52, 60, 30, 22, ink)
			_rect(img, 55, 62, 24, 18, Color(0.48, 0.53, 0.62))
			_rect(img, 34, 82, 60, 16, ink)
			_rect(img, 37, 85, 54, 10, Color(0.60, 0.66, 0.76))
			_rect(img, 22, 98, 84, 14, ink)
			_rect(img, 25, 101, 78, 8, Color(0.48, 0.53, 0.62))
		"heart_spark":
			# Unberuehrt: Herz mit Funken
			_disc(img, 46, 52, 24, ink, true)
			_disc(img, 82, 52, 24, ink, true)
			_tri(img, Vector2(22, 60), Vector2(106, 60), Vector2(64, 112), ink)
			_disc(img, 46, 52, 20, red, true)
			_disc(img, 82, 52, 20, red, true)
			_tri(img, Vector2(26, 60), Vector2(102, 60), Vector2(64, 106), red)
			_disc(img, 50, 46, 7, Color(1.0, 0.62, 0.58, 1.0), true)
			_thick_line(img, Vector2(100, 26), Vector2(112, 14), 5.0, gold)
			_thick_line(img, Vector2(28, 26), Vector2(16, 14), 5.0, gold)
			_thick_line(img, Vector2(64, 18), Vector2(64, 6), 5.0, gold)
		"target":
			# Kopfgeld: Zielscheibe mit Pfeil
			_disc(img, 60, 66, 48, ink, true)
			_disc(img, 60, 66, 44, gold, true)
			_disc(img, 60, 66, 32, ink, true)
			_disc(img, 60, 66, 29, Color(0.96, 0.97, 0.99), true)
			_disc(img, 60, 66, 18, ink, true)
			_disc(img, 60, 66, 15, red, true)
			_disc(img, 60, 66, 7, ink, true)
			_thick_line(img, Vector2(96, 30), Vector2(64, 62), 6.0, ink)
			_thick_line(img, Vector2(96, 30), Vector2(64, 62), 3.0, gold)
			_tri(img, Vector2(104, 22), Vector2(88, 30), Vector2(96, 38), red)
		"coins":
			# Goldrausch: Muenzstapel + Einzelmuenze
			_ellipse(img, 46, 96, 30, 13, ink)
			_ellipse(img, 46, 88, 30, 13, gold)
			_ellipse(img, 46, 88, 22, 8, Color(0.86, 0.62, 0.18))
			_ellipse(img, 46, 74, 30, 13, gold)
			_ellipse(img, 46, 74, 22, 8, Color(0.86, 0.62, 0.18))
			_ellipse(img, 46, 60, 30, 13, gold)
			_ellipse(img, 46, 60, 22, 8, Color(0.86, 0.62, 0.18))
			_ellipse(img, 92, 82, 22, 10, ink)
			_ellipse(img, 92, 78, 22, 10, gold)
			_ellipse(img, 92, 78, 15, 6, Color(0.86, 0.62, 0.18))
			_rect(img, 88, 74, 8, 8, ink)
		"no_potion":
			# Ohne Vorrat: Flasche mit Verbotsschild
			_rect(img, 40, 52, 48, 56, ink)
			_rect(img, 43, 55, 42, 50, Color(0.34, 0.80, 0.70))
			_rect(img, 56, 30, 16, 24, ink)
			_rect(img, 59, 33, 10, 20, Color(0.34, 0.80, 0.70))
			_rect(img, 50, 18, 28, 14, ink)
			_rect(img, 53, 21, 22, 8, wood)
			_rect(img, 43, 86, 42, 8, Color(0.20, 0.60, 0.52))
			_ring(img, 64, 74, 34, 8.0, Color(0.92, 0.26, 0.26))
			_thick_line(img, Vector2(42, 96), Vector2(86, 52), 7.0, Color(0.92, 0.26, 0.26))
		"fist":
			# Nahkampf: Faust mit vier Knuecheln, Daumen und Manschette
			var haut := Color(0.90, 0.70, 0.52)
			var haut_d := Color(0.74, 0.54, 0.38)
			_disc(img, 40, 48, 22, ink, true)
			_disc(img, 60, 44, 22, ink, true)
			_disc(img, 80, 48, 22, ink, true)
			_rect(img, 38, 46, 64, 44, ink)
			_disc(img, 40, 48, 19, haut, true)
			_disc(img, 60, 44, 19, haut, true)
			_disc(img, 80, 48, 19, haut, true)
			_rect(img, 41, 46, 58, 42, haut)
			for i in range(3):
				var gx: int = 50 + i * 20
				_rect(img, gx, 48, 3, 40, haut_d)
			_ellipse(img, 70, 84, 26, 12, ink)
			_ellipse(img, 70, 82, 23, 10, haut)
			_rect(img, 30, 90, 66, 22, ink)
			_rect(img, 33, 93, 60, 16, Color(0.30, 0.42, 0.62))
			_rect(img, 33, 93, 60, 4, Color(0.44, 0.58, 0.80))
		"wallet":
			# Sparsam: Geldbeutel mit Muenze
			_rect(img, 24, 52, 80, 52, ink)
			_rect(img, 27, 55, 74, 46, Color(0.62, 0.40, 0.22))
			_rect(img, 27, 55, 74, 12, Color(0.48, 0.30, 0.16))
			_rect(img, 24, 74, 80, 6, Color(0.40, 0.26, 0.14))
			_disc(img, 64, 78, 9, gold, true)
			_disc(img, 64, 78, 4, Color(0.72, 0.52, 0.14), true)
			_disc(img, 64, 34, 16, ink, true)
			_disc(img, 64, 34, 13, gold, true)
			_rect(img, 60, 30, 8, 8, ink)
		"dagger":
			# Schattenklinge: breite Klinge, Parierstange, gewickelter Griff
			_thick_line(img, Vector2(28, 100), Vector2(44, 84), 7.0, Color(0.55, 0.35, 0.80))
			_thick_line(img, Vector2(40, 108), Vector2(54, 94), 5.0, Color(0.40, 0.24, 0.62))
			_tri(img, Vector2(48, 10), Vector2(80, 10), Vector2(64, 74), ink)
			_tri(img, Vector2(52, 14), Vector2(76, 14), Vector2(64, 68), Color(0.80, 0.86, 0.94))
			_rect(img, 62, 14, 3, 54, Color(0.96, 0.98, 1.0))
			_rect(img, 52, 14, 24, 4, Color(0.62, 0.68, 0.78))
			_rect(img, 36, 74, 56, 14, ink)
			_rect(img, 39, 77, 50, 8, gold)
			_rect(img, 39, 77, 50, 3, Color(1.0, 0.90, 0.50))
			_rect(img, 56, 88, 18, 28, ink)
			_rect(img, 58, 90, 14, 24, wood)
			for i in range(3):
				_rect(img, 58, 92 + i * 8, 14, 3, Color(0.46, 0.30, 0.16))
			_disc(img, 65, 118, 9, ink, true)
			_disc(img, 65, 118, 6, gold, true)
		_:
			_disc(img, 64, 64, 40, gold, true)
	if size != 128:
		img.resize(size, size, Image.INTERPOLATE_NEAREST)
	print("[TEX][CHAL] kind=%s px=%d kontur=3" % [kind, size])
	return ImageTexture.create_from_image(img)


static func _make_coin_icon() -> ImageTexture:
	# Runde 43: Pixel-Art-Muenze im gleichen Stil wie das Herz-Asset
	# (16x16 Pixel, 4x NEAREST) - vorher war sie ein weicher Vektor-Kreis
	# und damit die hässliche Ausnahme in der Icon-Reihe.
	var px: int = 16
	var big: int = 4
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	var edge := Color(0.42, 0.28, 0.05)
	var mid := Color(0.98, 0.80, 0.18)
	var light := Color(1.0, 0.93, 0.55)
	# runde Muenze in Pixelstufen
	var rows := [
		"....XXXXXX....",
		"..XXXXXXXXXX..",
		".XXXXXXXXXXXX.",
		"XXXXXXXXXXXXXX",
		"XXXXXXXXXXXXXX",
		"XXXXXXXXXXXXXX",
		"XXXXXXXXXXXXXX",
		"XXXXXXXXXXXXXX",
		".XXXXXXXXXXXX.",
		"..XXXXXXXXXX..",
		"....XXXXXX...."
	]
	for y in range(rows.size()):
		var r: String = str(rows[y])
		for x in range(px):
			if x < r.length() and str(r[x]) == "X":
				small.set_pixel(x, 2 + y, mid)
	# Randpixel dunkel
	for y in range(2, 13):
		for x in range(px):
			if small.get_pixel(x, y).a > 0.0:
				var up_ok: bool = y + 1 < px and small.get_pixel(x, y + 1).a > 0.0
				var down_ok: bool = y - 1 >= 0 and small.get_pixel(x, y - 1).a > 0.0
				var left_ok: bool = x + 1 < px and small.get_pixel(x + 1, y).a > 0.0
				var right_ok: bool = x - 1 >= 0 and small.get_pixel(x - 1, y).a > 0.0
				if not (up_ok and down_ok and left_ok and right_ok):
					small.set_pixel(x, y, edge)
	# Praegung: heller Rand + Waehrungszeichen
	for x in range(5, 11):
		small.set_pixel(x, 4, light)
		small.set_pixel(x, 9, light)
	for y in range(5, 9):
		small.set_pixel(5, y, light)
		small.set_pixel(10, y, light)
	# kleines Zeichen in der Mitte
	small.set_pixel(7, 6, edge)
	small.set_pixel(8, 6, edge)
	small.set_pixel(8, 7, edge)
	small.set_pixel(7, 8, edge)
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(small)


static func _make_stick_base() -> ImageTexture:
	var img = _new_img(240, 240)
	_disc(img, 120, 120, 118, OUTLINE)
	_disc(img, 120, 120, 114, Color(0.1, 0.1, 0.12, 0.30))
	_ring(img, 120, 120, 108, 4, Color(1, 1, 1, 0.35))
	return ImageTexture.create_from_image(img)


static func _make_stick_knob() -> ImageTexture:
	var img = _new_img(100, 100)
	_disc(img, 50, 50, 48, OUTLINE)
	_disc(img, 50, 50, 42, Color(0.90, 0.92, 0.95, 0.90))
	_disc(img, 50, 50, 20, Color(0.60, 0.62, 0.68, 0.90))
	_disc(img, 42, 40, 8, Color(1, 1, 1, 0.8), true)
	return ImageTexture.create_from_image(img)


static func _make_wheel_icon(kind: String, size: int = 96) -> ImageTexture:
	# v1.48 (A2): Symbol fuer ein Gluecksrad-Segment (Muenze / Diamant / Niete).
	# Pixel-Art auf 32x32, dann NEAREST hochskaliert - gleiche Technik wie die
	# uebrigen Icons der Reihe.
	var px: int = 32
	var small := Image.create(px, px, false, Image.FORMAT_RGBA8)
	small.fill(Color(0, 0, 0, 0))
	var edge := Color(0.10, 0.08, 0.06)
	if kind == "gold":
		var gold := Color(0.98, 0.80, 0.18)
		var light := Color(1.0, 0.94, 0.60)
		for y in range(px):
			for x in range(px):
				var dx: float = float(x) - 15.5
				var dy: float = float(y) - 15.5
				if sqrt(dx * dx + dy * dy) <= 13.0:
					small.set_pixel(x, y, gold)
		for x in range(8, 25):
			small.set_pixel(x, 9, light)
			small.set_pixel(x, 22, light)
		for y in range(11, 21):
			small.set_pixel(9, y, light)
			small.set_pixel(22, y, light)
		for y in range(13, 19):
			small.set_pixel(15, y, edge)
		small.set_pixel(16, 13, edge)
		small.set_pixel(16, 18, edge)
	elif kind == "gems":
		var blue := Color(0.34, 0.66, 0.98)
		var light := Color(0.72, 0.92, 1.0)
		var dark := Color(0.16, 0.36, 0.72)
		# Diamant: obere Krone + untere Spitze
		for y in range(6, 26):
			var half: int = 0
			if y < 14:
				half = 4 + (y - 6)
			elif y < 19:
				half = 12
			else:
				half = maxi(1, 12 - (y - 19) * 2)
			for x in range(16 - half, 16 + half):
				var c: Color = blue
				if y < 14 and x < 16:
					c = light
				elif y > 18:
					c = dark
				small.set_pixel(x, y, c)
	elif kind == "miss_leer":
		# Zerbrochene Muenze: grauer Teller mit Riss
		var grau2 := Color(0.60, 0.62, 0.68)
		for y in range(px):
			for x in range(px):
				var dx2: float = float(x) - 15.5
				var dy2: float = float(y) - 15.5
				if sqrt(dx2 * dx2 + dy2 * dy2) <= 13.0:
					small.set_pixel(x, y, grau2)
		# Riss (diagonal, transparent)
		var riss := [[28, 8], [27, 9], [24, 10], [23, 12], [20, 13], [19, 15],
			[16, 16], [15, 18], [12, 19], [11, 21], [8, 22], [7, 24]]
		for q in riss:
			for t2 in range(-1, 2):
				small.set_pixel(int(q[0]) + t2, int(q[1]), Color(0, 0, 0, 0))
				small.set_pixel(int(q[0]), int(q[1]) + t2, Color(0, 0, 0, 0))
	elif kind == "miss_pech":
		# Totenkopf: Schaedel mit Augen und Zaehnen
		var bein := Color(0.86, 0.86, 0.80)
		for y in range(px):
			for x in range(px):
				var dx3: float = float(x) - 15.5
				var dy3: float = float(y) - 12.5
				if sqrt(dx3 * dx3 + dy3 * dy3) <= 10.5:
					small.set_pixel(x, y, bein)
		for y in range(20, 26):
			for x in range(10, 22):
				small.set_pixel(x, y, bein)
		for x in range(13, 15):
			for y in range(10, 14):
				small.set_pixel(x, y, Color(0.10, 0.08, 0.10))
		for x in range(17, 19):
			for y in range(10, 14):
				small.set_pixel(x, y, Color(0.10, 0.08, 0.10))
		for x in range(12, 20):
			small.set_pixel(x, 22, Color(0.10, 0.08, 0.10))
		small.set_pixel(15, 23, Color(0.10, 0.08, 0.10))
		small.set_pixel(17, 23, Color(0.10, 0.08, 0.10))
		small.set_pixel(15, 17, Color(0.10, 0.08, 0.10))
	else:
		# miss / miss_x: Kreuz in stumpfem Rot (vorher grau wie alles andere)
		var rot := Color(0.66, 0.30, 0.30)
		for i in range(7, 25):
			for t in range(-1, 2):
				small.set_pixel(i, i + t, rot)
				small.set_pixel(i, 31 - i + t, rot)
	# Kontur
	for y in range(px):
		for x in range(px):
			if small.get_pixel(x, y).a > 0.0:
				var up: bool = y + 1 < px and small.get_pixel(x, y + 1).a > 0.0
				var dn: bool = y - 1 >= 0 and small.get_pixel(x, y - 1).a > 0.0
				var lf: bool = x + 1 < px and small.get_pixel(x + 1, y).a > 0.0
				var rt: bool = x - 1 >= 0 and small.get_pixel(x - 1, y).a > 0.0
				if not (up and dn and lf and rt):
					small.set_pixel(x, y, edge)
	var big: int = maxi(1, int(round(float(size) / float(px))))
	small.resize(px * big, px * big, Image.INTERPOLATE_NEAREST)
	print("[TEX][WHEEL] icon=%s px=%d" % [kind, px * big])
	return ImageTexture.create_from_image(small)


static func _alpha_bbox(img: Image) -> Rect2i:
	# v1.62: gemessene Bounding-Box aller Pixel mit sichtbarer Deckung.
	var w: int = img.get_width()
	var h: int = img.get_height()
	var x0: int = w
	var y0: int = h
	var x1: int = -1
	var y1: int = -1
	for y in range(h):
		for x in range(w):
			if img.get_pixel(x, y).a > 0.05:
				if x < x0:
					x0 = x
				if y < y0:
					y0 = y
				if x > x1:
					x1 = x
				if y > y1:
					y1 = y
	if x1 < 0:
		return Rect2i(0, 0, 0, 0)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


static func _alpha_deckung(img: Image) -> Dictionary:
	# v1.62 (A3): Deckung der Kachel in Prozent - einmal alpha-gewichtet
	# (das, was das Auge vom Item verliert) und einmal hart (a > 0.5).
	var w: int = img.get_width()
	var h: int = img.get_height()
	var summe: float = 0.0
	var hart: int = 0
	var rand: int = 0
	for y in range(h):
		for x in range(w):
			var a: float = img.get_pixel(x, y).a
			if a > 0.05:
				summe += a
				if a > 0.5:
					hart += 1
				if x == 0 or y == 0 or x == w - 1 or y == h - 1:
					rand += 1
	var flaeche: float = float(w * h)
	return { "eff": summe * 100.0 / flaeche, "hart": float(hart) * 100.0 / flaeche, "rand": rand }
