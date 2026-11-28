class_name GenCharacters
extends TexDraw

# v1.44 (X1): Grundkoerper-Cache. Das Debug-Raster braucht 425 Bilder
# (17 Rigs x 25 Huete). Vorher wurde fuer JEDE Kachel der komplette Koerper
# neu gezeichnet (gemessen 21-26 ms je Bild -> 11-19 s Blockade).
# Jetzt wird der Koerper einmal je (Rig, Farbe) gezeichnet und kopiert; nur
# die Hut-Ebene (ca. 5 ms) entsteht pro Kombination neu.
static var _base_body_cache: Dictionary = {}
static var _head_cache: Dictionary = {}        # Kopfform je (Rig, Farbe)
static var _hat_layer_cache: Dictionary = {}   # Hut-Ebene je (Hut, Rig, Kopfform)


static func _draw_hat(img, hat: int) -> void:
	# Eigene Motive zuerst (kein Durchlauf durch die match-Zweige)
	if hat == 10:
		# HALO
		_draw_ring(img, 32.0, 6.0, 9.5, 4.0, Color(1.0, 0.88, 0.35), 2.2)
		_draw_ring(img, 32.0, 6.0, 9.5, 4.0, Color(1.0, 0.97, 0.70), 1.2)
		return
	if hat == 11:
		# ANTENNE
		_thick_line(img, Vector2(28, 20), Vector2(26, 7), 2.0, OUTLINE)
		_thick_line(img, Vector2(36, 20), Vector2(38, 7), 2.0, OUTLINE)
		_disc(img, 26, 6, 2.4, OUTLINE, true)
		_disc(img, 38, 6, 2.4, OUTLINE, true)
		_disc(img, 26, 6, 1.6, Color(1.0, 0.45, 0.35), true)
		_disc(img, 38, 6, 1.6, Color(0.45, 1.0, 0.55), true)
		return
	if hat == 12:
		# KROENCHEN: klein, drei Zacken
		_rect(img, 27, 9, 13, 6, OUTLINE)
		_rect(img, 28, 10, 11, 4, Color(0.99, 0.84, 0.26))
		_tri(img, Vector2(28, 10), Vector2(30, 4), Vector2(32, 10), OUTLINE)
		_tri(img, Vector2(33, 10), Vector2(35, 3), Vector2(37, 10), OUTLINE)
		_tri(img, Vector2(29, 10), Vector2(30, 5), Vector2(31, 10), Color(1.0, 0.92, 0.45))
		_tri(img, Vector2(34, 10), Vector2(35, 4), Vector2(36, 10), Color(1.0, 0.92, 0.45))
		_disc(img, 30, 8, 1.2, Color(0.98, 0.55, 0.75), true)
		return

	# Hut-Overlay - fuer Base-Skin UND alle Skins. Koordinaten gelten fuer den
	# Standardkopf (Mitte x=32, Oberkante y=13); _hat_layer_for() verschiebt
	# und skaliert sie auf die Kopfform des jeweiligen Skins.
	match hat:
		1:
			# KAPPE (v1.55 flacher): die alte Kuppel war 17 px hoch und bedeckte
			# auf jedem Skin die Augen. Jetzt 10 px - passt auf die Stirn.
			_outlined_ellipse(img, 32, 13.5, 8.2, 4.8, Color(0.88, 0.22, 0.20), 2)
			_rect(img, 31, 9, 1, 5, Color(0.64, 0.12, 0.11))
			_outlined_ellipse(img, 37.5, 16.4, 5.0, 1.9, Color(0.72, 0.14, 0.12), 2)
			_disc(img, 32, 8.6, 1.5, Color(0.99, 0.62, 0.55))
		2:
			# COWBOY: Krempe + Krone + Band
			_ellipse(img, 32, 17, 14, 4.0, OUTLINE)
			_ellipse(img, 32, 17, 12, 2.4, Color(0.55, 0.38, 0.18))
			_ellipse(img, 32, 11, 8, 5.5, OUTLINE)
			_ellipse(img, 32, 11, 6, 3.8, Color(0.70, 0.50, 0.25))
			_rect(img, 26, 13, 12, 2, Color(0.35, 0.22, 0.10))
		3:
			# KRONE: Goldreif + drei Zacken + Rubin
			_rect(img, 24, 11, 16, 7, OUTLINE)
			_rect(img, 25, 12, 14, 5, Color(0.98, 0.82, 0.20))
			_tri(img, Vector2(25, 12), Vector2(28, 4), Vector2(31, 12), Color(0.98, 0.82, 0.20))
			_tri(img, Vector2(31, 12), Vector2(34, 3), Vector2(37, 12), Color(0.98, 0.82, 0.20))
			_tri(img, Vector2(36, 12), Vector2(39, 5), Vector2(40, 12), Color(0.98, 0.82, 0.20))
			_disc(img, 34, 14, 1, Color(0.85, 0.20, 0.30))
		4:
			# ZYLINDER: Roehre + rote Binde + Krempe
			_ellipse(img, 32, 17, 11, 3.2, OUTLINE)
			_ellipse(img, 32, 17, 9, 2.0, Color(0.12, 0.12, 0.16))
			_rect(img, 26, 5, 12, 12, OUTLINE)
			_rect(img, 27, 6, 10, 11, Color(0.12, 0.12, 0.16))
			_rect(img, 27, 14, 10, 3, Color(0.85, 0.15, 0.20))
		5:
			# WOLLMUETZE: Kuppel + Rippen + Bommel
			_disc(img, 32, 14, 8.5, OUTLINE)
			_disc(img, 32, 14, 6.5, Color(0.30, 0.62, 0.95))
			_rect(img, 28, 8, 1, 11, Color(0.22, 0.50, 0.80))
			_rect(img, 32, 7, 1, 12, Color(0.22, 0.50, 0.80))
			_rect(img, 36, 9, 1, 10, Color(0.22, 0.50, 0.80))
			_disc(img, 32, 5, 3.4, OUTLINE)
			_disc(img, 32, 5, 2.6, Color(0.96, 0.96, 0.99))
		6:
			# PIRAT: Dreispitz + Knoepfe
			_tri(img, Vector2(32.0, 4.0), Vector2(48.0, 16.0), Vector2(32.0, 12.0), OUTLINE)
			_tri(img, Vector2(32.0, 6.0), Vector2(45.0, 15.0), Vector2(32.0, 13.0), Color(0.18, 0.18, 0.22))
			_tri(img, Vector2(32.0, 4.0), Vector2(16.0, 16.0), Vector2(32.0, 12.0), OUTLINE)
			_tri(img, Vector2(32.0, 6.0), Vector2(19.0, 15.0), Vector2(32.0, 13.0), Color(0.18, 0.18, 0.22))
			_disc(img, 32, 8, 1.8, Color(0.95, 0.95, 0.98))
		7:
			# STROHHUT (v1.39 C6 neu): breite helle Krempe + flache Krone +
			# dunkles Band. Vorher rot wie die Wollmuetze.
			_outlined_ellipse(img, 32, 18, 12.0, 3.0, Color(0.92, 0.80, 0.42), 2)
			_outlined_ellipse(img, 32, 12, 6.0, 4.2, Color(0.86, 0.72, 0.34), 2)
			_rect(img, 27, 14, 11, 2, Color(0.42, 0.26, 0.12))
			for i in range(5):
				_rect(img, 24 + i * 4, 19, 1, 2, Color(0.74, 0.62, 0.28))
		8:
			# WIKINGER-HELM: Kuppe + Hoerner + Nasenschutz
			_ellipse(img, 32, 9, 8, 6, OUTLINE)
			_ellipse(img, 32, 9, 6, 4, Color(0.62, 0.66, 0.74))
			_tri(img, Vector2(25.0, 7.0), Vector2(17.0, 2.0), Vector2(26.0, 3.0), Color(0.92, 0.90, 0.82))
			_tri(img, Vector2(39.0, 7.0), Vector2(47.0, 2.0), Vector2(38.0, 3.0), Color(0.92, 0.90, 0.82))
			_rect(img, 30, 7, 5, 7, Color(0.46, 0.49, 0.56))
		9:
			# STERN: freier Stern mit Glanzpunkt
			_tri(img, Vector2(32, 1), Vector2(38, 13), Vector2(26, 13), Color(1.0, 0.86, 0.28))
			_tri(img, Vector2(32, 17), Vector2(38, 6), Vector2(26, 6), Color(1.0, 0.86, 0.28))
			_rect(img, 29, 4, 6, 10, Color(1.0, 0.86, 0.28))
			_disc(img, 32, 9, 2.2, Color(1.0, 0.98, 0.70), true)
		13:
			# STIRNBAND (v1.55: 2 px tiefer, Knoten statt Pfeil - lag vorher
			# wie ein loser Streifen ueber dem Kopf)
			_rect(img, 22, 17, 20, 5, Color(0.85, 0.20, 0.22))
			_rect(img, 22, 21, 20, 1, Color(0.55, 0.10, 0.12))
			_rect(img, 22, 17, 20, 1, Color(0.98, 0.52, 0.48))
			_tri(img, Vector2(42, 17), Vector2(48, 20), Vector2(42, 23), Color(0.72, 0.14, 0.16))
		14:
			# BRILLE: runde Schutzbrille
			_draw_ring(img, 27.0, 22.0, 4.2, 4.2, OUTLINE, 1.4)
			_draw_ring(img, 37.0, 22.0, 4.2, 4.2, OUTLINE, 1.4)
			_rect(img, 31, 21, 3, 1, OUTLINE)
			_disc(img, 27, 22, 3.0, Color(0.60, 0.85, 1.0, 0.55), true)
			_disc(img, 37, 22, 3.0, Color(0.60, 0.85, 1.0, 0.55), true)
		15:
			# ABZEICHEN: Anstecker am Kragen
			_disc(img, 40, 39, 6.0, Color(0.95, 0.78, 0.20), true)
			_disc(img, 40, 39, 4.4, Color(0.75, 0.15, 0.15), true)
			_tri(img, Vector2(40, 35), Vector2(42, 39), Vector2(38, 39), Color(1.0, 0.88, 0.35))
			_tri(img, Vector2(40, 43), Vector2(42, 39), Vector2(38, 39), Color(1.0, 0.88, 0.35))
		16:
			# RUCKSACK (v1.54: weiter links und breiter - lag hinter dem Koerper
			# und war auf 10 Skins komplett unsichtbar)
			_rect(img, 10, 28, 12, 17, OUTLINE)
			_rect(img, 11, 29, 10, 15, Color(0.38, 0.30, 0.22))
			_rect(img, 12, 32, 8, 2, Color(0.62, 0.52, 0.36))
			_rect(img, 12, 38, 8, 2, Color(0.62, 0.52, 0.36))
		17:
			# HOERNER: zwei Hoerner ohne Helm
			_tri(img, Vector2(26, 12), Vector2(18, 3), Vector2(27, 6), Color(0.94, 0.92, 0.86))
			_tri(img, Vector2(38, 12), Vector2(46, 3), Vector2(37, 6), Color(0.94, 0.92, 0.86))
		18:
			# BLATTKRANZ
			for i in range(7):
				var ang: float = PI * (0.15 + 0.7 * float(i) / 6.0)
				_disc(img, 32.0 + cos(ang) * 11.0, 16.0 - sin(ang) * 4.0, 3.0, [Color(0.30, 0.62, 0.28), Color(0.42, 0.75, 0.34)][i % 2], true)
		19:
			# ELEKTRO-ANTENNE
			_thick_line(img, Vector2(32, 14), Vector2(32, 3), 2.0, OUTLINE)
			_disc(img, 32, 2, 2.6, Color(0.45, 0.90, 1.0), true)
			_disc(img, 32, 2, 1.2, Color(1, 1, 1), true)
		20:
			# KRISTALL-HALO
			for i in range(5):
				var a2: float = TAU * float(i) / 5.0 - PI * 0.5
				_tri(img, Vector2(32.0 + cos(a2) * 10.0, 7.0 + sin(a2) * 5.0),
					Vector2(32.0 + cos(a2 + 0.3) * 10.0, 7.0 + sin(a2 + 0.3) * 5.0),
					Vector2(32.0, 7.0), Color(0.72, 0.55, 1.0))
		21:
			# DROHNE
			_rect(img, 24, 2, 16, 6, OUTLINE)
			_rect(img, 25, 3, 14, 4, Color(0.45, 0.50, 0.58))
			_thick_line(img, Vector2(24, 2), Vector2(30, 2), 1.6, Color(0.85, 0.90, 0.96))
			_thick_line(img, Vector2(34, 2), Vector2(40, 2), 1.6, Color(0.85, 0.90, 0.96))
			_disc(img, 32, 5, 1.8, Color(1.0, 0.35, 0.30), true)
		22:
			# SCHULTERPLATTEN
			_rect(img, 15, 36, 11, 7, OUTLINE)
			_rect(img, 16, 37, 9, 5, Color(0.55, 0.60, 0.70))
			_rect(img, 38, 36, 11, 7, OUTLINE)
			_rect(img, 39, 37, 9, 5, Color(0.55, 0.60, 0.70))
		23:
			# STERNEN-HALO
			_draw_ring(img, 32.0, 6.0, 9.5, 4.0, Color(1.0, 0.90, 0.55), 1.8)
			for i in range(6):
				var a3: float = TAU * float(i) / 6.0
				_disc(img, 32.0 + cos(a3) * 9.5, 6.0 + sin(a3) * 3.2, 1.4, Color(1, 1, 1), true)
		24:
			# STERNCHEN
			for i in range(3):
				var px: float = 20.0 + float(i) * 12.0
				var py: float = 4.0 + float(i % 2) * 6.0
				_tri(img, Vector2(px, py), Vector2(px + 2, py + 6), Vector2(px - 2, py + 6), Color(1.0, 0.92, 0.45))
				_tri(img, Vector2(px, py + 12), Vector2(px + 2, py + 6), Vector2(px - 2, py + 6), Color(1.0, 0.92, 0.45))


static func _make_player(shirt := Color(0.20, 0.60, 1.0), pants := Color(0.15, 0.25, 0.55), hat: int = 0) -> ImageTexture:
	_aa = true
	var img: Image = _base_body(shirt, pants)
	_draw_hat(img, hat)
	_aa = false
	return ImageTexture.create_from_image(img)


# v1.44 (X1): Grundkoerper des Standardskins ohne Hut - einmal je Farbpaar.
static func _base_body(shirt: Color, pants: Color) -> Image:
	var key := "%d_%d" % [shirt.to_rgba32(), pants.to_rgba32()]
	if _base_body_cache.has(key):
		return (_base_body_cache[key] as Image).duplicate()
	_aa = true
	var img = _new_img(64, 64)
	var skin := Color(0.95, 0.75, 0.55)
	var hair := Color(0.45, 0.25, 0.10)
	var gun := Color(0.25, 0.25, 0.30)

	# Schatten
	_ellipse(img, 32, 54, 18, 5, SHADOW, true)
	# Beine
	_outlined_ellipse(img, 26, 46, 4, 8, pants, 2)
	_outlined_ellipse(img, 38, 46, 4, 8, pants, 2)
	# Gewehrlauf nach rechts
	_rect(img, 40, 28, 20, 8, OUTLINE)
	_rect(img, 41, 29, 18, 6, gun)
	_rect(img, 55, 27, 5, 10, OUTLINE)
	_rect(img, 56, 28, 3, 8, gun)
	# Oberkörper
	_outlined_ellipse(img, 32, 36, 12, 14, shirt, 3)
	# Gürtel
	_rect(img, 21, 44, 22, 3, Color(0.35, 0.22, 0.10))
	# Arme
	_outlined_disc(img, 20, 34, 5, skin, 2)
	_outlined_disc(img, 44, 32, 5, skin, 2)
	# Kopf: Haut + Haar-Deckel (Top-Down), Gesicht nach rechts
	_outlined_disc(img, 32, 22, 9, skin, 2)
	_disc(img, 32, 20, 9, hair)
	_ellipse(img, 36, 25, 5, 4, skin)
	# Augenpunkte
	_px(img, 37, 24, OUTLINE)
	_px(img, 40, 24, OUTLINE)
	_base_body_cache[key] = img.duplicate()
	return img


static func _center_run(img: Image, y: int, cx_guess: int) -> Vector3:
	# Zusammenhaengender Alpha-Lauf, der der Mittelachse am naechsten liegt.
	if y < 0 or y >= img.get_height():
		return Vector3(0, 0, 0)
	var best := Vector3(0, 0, 0)
	var best_d: int = 9999
	var x0: int = -1
	var x: int = 0
	while x <= img.get_width():
		var solid: bool = x < img.get_width() and img.get_pixel(x, y).a > 0.5
		if solid and x0 < 0:
			x0 = x
		elif not solid and x0 >= 0:
			var x1: int = x - 1
			var mitte: int = int((x0 + x1) / 2)
			var d: int = absi(mitte - cx_guess)
			if d < best_d:
				best_d = d
				best = Vector3(float(x0), float(x1), float(x1 - x0 + 1))
			x0 = -1
		x += 1
	return best


static func _head_metrics(img: Image, rig: int = -1) -> Dictionary:
	# v1.39 C7: Kopflogik aus dem GEZEICHNETEN Bild ableiten. Gesucht wird der
	# zusammenhaengende Lauf um die Mittelachse, der mindestens 12 px breit ist
	# und es auch in den zwei Zeilen darunter bleibt - damit fallen Antennen,
	# Hoernerspitzen und Drohnen oben nicht als "Kopf" durch.
	var w: int = img.get_width()
	var h: int = img.get_height()
	var cx_guess: int = int(w / 2)
	var top: int = -1
	for y in range(h - 2):
		var r: Vector3 = _center_run(img, y, cx_guess)
		if int(r.z) < 12:
			continue
		var r1: Vector3 = _center_run(img, y + 1, cx_guess)
		var r2: Vector3 = _center_run(img, y + 2, cx_guess)
		if int(r1.z) >= 12 and int(r2.z) >= 12:
			top = y
			break
	if top < 0:
		return { "top": 21.0, "cx": 32.0, "w": 18.0, "links": 23.0, "rechts": 41.0 }
	# Kopfbreite = breitester Mittellauf in den ersten 9 Zeilen unter der Oberkante
	var best: Vector3 = Vector3(23, 41, 19)
	for y in range(top, mini(h, top + 9)):
		var r: Vector3 = _center_run(img, y, cx_guess)
		if int(r.z) > int(best.z):
			best = r
	# v1.46 (F2): Augenband aus dem GEZEICHNETEN Bild messen (weisse Augapfel-
	# Pixel im Kopfbereich, mindestens 2 px breit - damit fallen einzelne
	# Glanzpunkte und Helmdetails heraus). Der Hut wird daran gehindert, es
	# zu ueberdecken.
	var eyes: Array = []
	var registriert: Array = EYE_REG.get(rig, []) if rig >= 0 else []
	if registriert.size() == 2:
		# v1.61: exakte Augenmitte aus dem Zeichenweg. 3x3 je Auge = Pupille
		# plus ein Ring Augapfel/Maske; nur diese Pixel werden vom Hut
		# freigehalten und als Augenband gemeldet.
		for z in registriert:
			var zc: Vector2 = z as Vector2
			for yy in range(int(round(zc.y)) - 1, int(round(zc.y)) + 2):
				for xx in range(int(round(zc.x)) - 1, int(round(zc.x)) + 2):
					if xx >= 0 and xx < w and yy >= 0 and yy < h:
						eyes.append(Vector2i(xx, yy))
	else:
		eyes = eye_pixels(img, { "top": float(top), "links": best.x, "rechts": best.y })
	var eye_top: int = -1
	var eye_bot: int = -1
	for ep in eyes:
		var ey: int = int((ep as Vector2i).y)
		if eye_top < 0:
			eye_top = ey
		eye_bot = maxi(eye_bot, ey)
	return {
		"top": float(top),
		"cx": (best.x + best.y) * 0.5,
		"w": float(best.z),
		"links": best.x,
		"rechts": best.y,
		"eye_top": float(eye_top if eye_top >= 0 else top + 8),
		"eye_bot": float(eye_bot if eye_bot >= 0 else top + 8),
		"eye_n": eyes.size(),
		"eye_px": eyes,
	}


# v1.46 (F2): Augenpixel (weisse Augapfel) im Kopfbereich. Zusammenhängende
# Laeufe ab 2 px zaehlen - ein einzelner Glanzpunkt oder ein weisses
# Helm-Detail ist kein Auge.
static func eye_pixels(img: Image, head: Dictionary) -> Array:
	# v1.61: PUPILLEN statt weisser Augaepfel. Die alte Regel machte bei
	# GRINSER (weisse Joker-Maske) jede Gesichtszeile zum "Auge": das Augenband
	# reichte von 12..24, der Hut konnte nirgends sitzen (300 Gate-Fehler).
	# Jetzt: dunkle Pupille (2-5 px breit) mit hellem Umfeld (Augapfel oder
	# weisse Maske) und ein spiegelbildliches Paar um die Kopfmitte.
	var top: int = int(head.get("top", 13.0))
	var cx: float = float(head.get("cx", 32.0))
	var l: int = int(head.get("links", 20)) + 1
	var r: int = int(head.get("rechts", 44))
	var w: int = img.get_width()
	var h: int = img.get_height()
	var kand: Array = []
	for y in range(top + 1, mini(h, top + 18)):
		var x: int = l
		while x < r:
			if not _dunkel(img, x, y):
				x += 1
				continue
			var x0: int = x
			while x < r and _dunkel(img, x, y):
				x += 1
			var breite: int = x - x0
			if breite < 2 or breite > 5:
				continue
			# v1.61: helles Umfeld LINKS und RECHTS in derselben Zeile. Damit
			# fallen Konturlinien der Kopfsilhouette heraus (dort ist der
			# Nachbar ebenfalls dunkel) - sonst wurde bei GRINSER die oberste
			# Maskenzeile als Auge gelesen.
			var hell_l: bool = x0 - 1 >= 0 and _hell(img, x0 - 1, y)
			var hell_r: bool = x < w and _hell(img, x, y)
			if hell_l and hell_r:
				kand.append({"y": y, "x0": x0, "x1": x - 1, "m": (float(x0) + float(x - 1)) * 0.5})
	var paar: Array = []
	for i in range(kand.size()):
		var a: Dictionary = kand[i]
		if float(a["m"]) >= cx:
			continue
		for j in range(kand.size()):
			var b: Dictionary = kand[j]
			if float(b["m"]) <= cx:
				continue
			if absi(int(a["y"]) - int(b["y"])) > 1:
				continue
			if absf((cx - float(a["m"])) - (float(b["m"]) - cx)) > 1.5:
				continue
			if paar.is_empty() or maxi(int(a["y"]), int(b["y"])) < int((paar[0] as Dictionary)["y"]):
				paar = [a, b]
	if paar.is_empty():
		return []
	var out: Array = []
	for d in paar:
		var y2: int = int((d as Dictionary)["y"])
		for xx in range(int((d as Dictionary)["x0"]), int((d as Dictionary)["x1"]) + 1):
			out.append(Vector2i(xx, y2))
	return out


static func _dunkel(img: Image, x: int, y: int) -> bool:
	var c: Color = img.get_pixel(x, y)
	if c.a <= 0.6:
		return false
	return maxf(maxf(c.r, c.g), c.b) < 0.35


static func _hell(img: Image, x: int, y: int) -> bool:
	var c: Color = img.get_pixel(x, y)
	return c.a > 0.6 and c.r > 0.82 and c.g > 0.82 and c.b > 0.78



static func _draw_hat_on(img, hat: int, anchor_y: float) -> void:
	var layer := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	layer.fill(Color(0, 0, 0, 0))
	_draw_hat(layer, hat)
	var dy: int = int(round(anchor_y - 21.0))
	if dy == 0:
		img.blend_rect(layer, Rect2i(0, 0, 64, 64), Vector2i(0, 0))
	else:
		print("[HAT][ANCHOR] Hut %d verschoben um %+d px (Kopf bei y=%.0f)" % [hat, dy, anchor_y])
		img.blend_rect(layer, Rect2i(0, 0, 64, 64), Vector2i(0, dy))


# v1.39 C: Der Hut wird an die GEMESSENE Kopfform angepasst (Breite, Mitte,
# Oberkante) statt nur um einen festen y-Wert verschoben.
const NOM_CX := 32.0        # Kopfmitte der Standardfigur
const NOM_TOP := 13.0       # Kopfoberkante der Standardfigur
const NOM_CONTACT := 21.0   # Auflagepunkt des Hutes (Kopf oben + 8)
const NOM_HEAD_W := 25.0    # Kopfbreite der Standardfigur (gemessen, C7)

# v1.39 C3: eigener Sitz je Hut. [Absenkung unter die Kopfoberkante in px,
# Skalierungsfaktor]. Positiv = tiefer auf den Kopf, negativ = schwebt
# absichtlich (Halo, Stern, Drohne).
const HAT_SEAT := {
	1: [9.0, 1.00],    # KAPPE: Schirm auf Stirnhoehe, Haaransatz bedeckt
	2: [8.0, 1.02],    # COWBOY
	3: [6.5, 1.00],    # KRONE
	4: [7.0, 1.00],    # ZYLINDER
	5: [9.5, 1.00],    # WOLLMUETZE: sitzt tief
	6: [6.0, 1.03],    # PIRAT
	7: [7.0, 1.03],    # STROHHUT
	8: [6.0, 1.03],    # WIKINGER-HELM
	9: [4.0, 0.90],    # STERN (schwebt absichtlich)
	10: [0.0, 0.95],   # HALO (schwebt absichtlich)
	11: [8.0, 0.90],   # ANTENNE
	12: [6.5, 0.90],   # KROENCHEN
	13: [12.0, 1.00],  # STIRNBAND (Stirn)
	14: [12.0, 1.00],  # BRILLE (Augenhoehe)
	17: [9.0, 1.03],   # HOERNER (Basis am Kopf)
	18: [8.0, 1.00],   # BLATTKRANZ
	19: [8.0, 1.00],   # ELEKTRO-ANTENNE
	20: [2.0, 1.00],   # KRISTALL-HALO (schwebt)
	21: [1.0, 1.00],   # DROHNE (schwebt)
	23: [2.0, 1.00],   # STERNEN-HALO (schwebt)
	24: [5.0, 1.05],   # STERNCHEN
}
# Diese "Huete" liegen am KOERPER, nicht am Kopf - sie duerfen nicht mitskalieren.
# v1.54: Anstecker (15) und Schulterplatten (22) liegen VOR dem Koerper -
# dahinter waren sie auf breiten Skins komplett unsichtbar. Rucksack (16) bleibt hinten.
const HAT_BODY_ITEMS := [16]

# v1.54: Schwebende Huete bekommen einen FESTEN Sitz (keine Kopf-Skalierung).
const FLOAT_HATS := [9, 10, 20, 21, 23, 24]

# v1.80 (D): Sitzkorrektur je Rig in Pixeln, gemessen mit
# scripts/tools/hut_messung.gd (Hut-Auflagekante gegen Kopfoberkante, 371 Kombis).
# Positive Werte heben den Hut an. Nur Rigs mit Ausreissern stehen drin.
const RIG_HAT_FIX := {
	# v1.80 (D): Sitzkorrektur je Rig in Pixeln, gemessen mit
	# scripts/tools/hut_messung.gd. Dieser Wertesatz ergab die wenigsten
	# Ausreisser (10 von 312 Kombis, vorher 30). Ein hoeherer Wert liess die
	# Zahl wieder steigen (6 px -> 22, 9 px -> 29): die Haelse schaukeln sich
	# gegenseitig hoch, weil ein pauschaler Rig-Wert nicht zu jedem Hut passt.
	# Nur Rigs MIT Messfehler stehen drin, Rigs ohne Fehler bleiben bei 0.
	3: 3.0,   # ROBOTER
	5: 3.0,   # MARS-MARSCHALL
	7: 3.0,   # WIKINGER
	8: 3.0,   # ALIEN  (war der schlimmste Fall: 9 von 25 Hueten)
	11: 3.0,  # EISENKARDINAL
	13: 3.0,  # EWIGER HERRSCHER
	14: 3.0,
	15: 3.0,  # FROSTBEIL
	17: 3.0,
	19: 3.0,  # NINJA-STURMPANZER
}

const RIG_HUT_FIX := {
	# v1.80 (D, 25.11.): Paar-Korrektur je Rig UND Hut in Pixeln nach OBEN,
	# gemessen mit hut_messung.gd (10 Ausreisser, alle zu tief). Ein pauschaler
	# Rig-Wert traf die Hute nicht gleichzeitig (6px->22, 9px->29 Ausreisser).
	# Werte = diff zum Mittel (4.02) auf null gezogen.
	3: {13: 9.0, 18: 3.0, 24: 3.0},
	7: {13: 12.0},
	8: {2: 9.0, 6: 10.0, 7: 8.0, 17: 8.0,
		  1: 3.0, 5: 3.0, 8: 3.0, 9: 3.0, 24: 3.0},
	13: {13: 8.0},
	5: {13: 9.0, 18: 3.0, 24: 3.0},
	12: {7: 3.0, 24: 3.0},
	17: {13: 6.0},
}

# v1.54: Koerperteile (Anstecker, Rucksack, Schulterplatten) werden NICHT auf
# den Kopf gesetzt - sie benutzen ihre absoluten Koordinaten im 64x64-Raster.
# Vorher landeten sie per Kopf-Metrik im Gesicht.
const FIXED_HATS := [15, 16, 22]
# v1.41 (S3): Sitz je Skin nachgemessen - die vier neu gezeichneten Skins
# haben einen kleineren Kopf als der Standard (18-22 statt 25 px), dadurch
# sass der Hut 3-5 px zu hoch. Positiv = tiefer auf den Kopf.
# v1.42 (P13): die sechs neuen Skins (11-16) wurden NACHGEMESSEN (Median-Luecke
# Hutunterkante -> Kopfoberkante ueber alle 21 Kopf-Huete = 0 px). Sie brauchen
# deshalb keine Verschiebung; der Eintrag haelt das Messergebnis fest, damit die
# Tabelle vollstaendig ist und ein spaeterer Kopf-Umbau nicht still durchfaellt.
# v1.61: Augenmitte je Rig, beim ZEICHNEN registriert (exakt, keine Pixel-
# Heuristik). Grund: das alte Verfahren suchte weisse Augaepfel und scheiterte
# auf der weissen Joker-Maske (ganzes Gesicht = "Auge") und auf blauen Iris.
# _eye_pair() und GenConcepts._face() tragen ihre Zentren hier ein.
static var EYE_REG: Dictionary = {}
static var _eye_last: Array = []

# v1.80 (D): Sitzhoehe des Hutes je Rig, in Pixeln (positiv = Hut tiefer).
# Quelle: Messung mit scripts/tools/hut_messung.gd (371 Kombis, Hut-Auflagekante
# gegen Kopfoberkante). Die Tabelle deckte vorher nur die Rigs 7-16 ab, die
# Rigs 0-6 und 17-19 fielen auf 0.0 - dort sassen die Huete zu hoch.
# Nachjustiert wurden ausschliesslich die Rigs, die die Messung als Ausreisser
# gemeldet hat (mittlerer Fehler je Rig in Klammern). Rigs ohne Messfehler
# bleiben unveraendert, damit intakte Kombinationen nicht kaputtgehen.
const RIG_HAT_ADJ := {
	3: 4.0 + 7.40,    # ROBOTER        (+7,40)
	5: 4.0 + 7.65,    # MARS-MARSCHALL (+7,65)
	7: 4.0 + 11.10,   # WIKINGER       (+11,10)
	# ALIEN: 9 von 25 Hueten sassen im Schnitt 12,12 px zu hoch. Der Alien hat
	# einen runden Kopf ohne Ohren - die Kopfoberkante liegt hoeher als bei den
	# anderen Rigs, deshalb rutschte der Hut nach oben.
	8: 3.0 + 12.12,   # ALIEN          (+12,12)
	9: 4.0,
	10: 4.0,
	11: 0.0 + 6.90,   # EISENKARDINAL  (+6,90)
	12: 0.0 + 7.65,   # ONI-FELDHERR   (+7,65)
	13: 0.0 + 8.90,   # EWIGER HERRSCHER (+8,90)
	14: 0.0,
	15: 0.0 + 6.90,   # FROSTBEIL      (+6,90)
	16: 0.0,
	19: 0.0 + 27.90,  # NINJA-STURMPANZER (+27,90)
}


static func _img_top(img: Image) -> int:
	# Oberste Zeile mit deckendem Pixel (ganzes Bild)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a > 0.4:
				return y
	return 0


static func _img_top_head(img: Image, cx: float, w: float) -> int:
	# v1.55: Oberkante NUR in der Kopfspalte. Ueber das ganze Bild gemessen
	# lieferten Schwertspitze, Sax oder Stab einen zu hohen Wert - der Hut
	# schwebte dann ueber dem Kopf.
	var x0: int = clampi(int(cx - w * 0.6), 0, 63)
	var x1: int = clampi(int(cx + w * 0.6), 0, 63)
	for y in range(img.get_height()):
		for x in range(x0, x1 + 1):
			if img.get_pixel(x, y).a > 0.4:
				return y
	return _img_top(img)


static func _sample_bilinear(img: Image, u: float, v: float) -> Color:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var x0: int = clampi(int(floor(u)), 0, w - 1)
	var y0: int = clampi(int(floor(v)), 0, h - 1)
	var x1: int = mini(x0 + 1, w - 1)
	var y1: int = mini(y0 + 1, h - 1)
	var fx: float = u - float(x0)
	var fy: float = v - float(y0)
	var c00: Color = img.get_pixel(x0, y0)
	var c10: Color = img.get_pixel(x1, y0)
	var c01: Color = img.get_pixel(x0, y1)
	var c11: Color = img.get_pixel(x1, y1)
	var top: Color = c00.lerp(c10, fx)
	var bot: Color = c01.lerp(c11, fx)
	return top.lerp(bot, fy)


static func _hat_place(hat: int, head: Dictionary, scale_mul: float, rig: int, sy0: int, sy1: int) -> Dictionary:
	# v1.61: EINE Platzierungsformel fuer schnelle und langsame Fassung.
	# Zielunterkante = Kopfoberkante + Sitz (HAT_SEAT), hart begrenzt auf
	# 2 px ueber der gemessenen Augenoberkante. Damit sitzt der Hut auf dem
	# Kopf (Ueberlappung mit dem Schaedel) und die Augen bleiben frei.
	# Die alte Regel "Hutoberkante nicht ueber der Silhouette" schob den Hut
	# wieder nach unten ins Gesicht - sie ist ersatzlos entfallen.
	var seat: Array = HAT_SEAT.get(hat, [4.0, 1.0])
	var s: float = clampf(float(head.get("w", NOM_HEAD_W)) / NOM_HEAD_W, 0.60, 1.30) * float(seat[1]) * scale_mul
	var dx: float = float(head.get("cx", 32.0)) - NOM_CX
	var top_ref: float = float(head.get("top", 13.0))
	var eye_top: float = float(head.get("eye_top", top_ref + 8.0))
	var hh: float = float(sy1 - sy0 + 1)
	if hat in FLOAT_HATS:
		# v1.80 (D): Paar-Korrektur gilt auch fuer Schwimm-Huete (Anstecker).
		var dy_f: float = -2.0 - float(RIG_HUT_FIX.get(rig, {}).get(hat, 0.0))
		if float(sy0) + dy_f < 1.0:
			dy_f = 1.0 - float(sy0)
		return {"s": 1.0, "dx": dx, "dy": dy_f, "ziel": dy_f}
	# v1.80 (D, Nutzerbefund "Alien mit Wollmuetze verbuggt"): Vorher wurde der
	# Hut hart auf "2 px ueber der Augenoberkante" gezogen. Bei Skins mit sehr
	# grossen, weit oben sitzenden Augen (ALIEN, WIKINGER, ROBOTER, ONI) liegt
	# diese Grenze hoeher als der Wuenschentz, der Hut schwebte also ueber dem
	# Kopf. Jetzt gilt: Wunschsitz gewinnt. Reicht der Platz bis zu den Augen
	# nicht, wird der Hut KLEINER statt nach oben geschoben - so bleibt er auf
	# dem Schaedel und verdeckt die Augen nicht.
	# v1.80 (D): gemessene Sitzkorrektur je Rig (scripts/tools/hut_messung.gd).
	# Positiver Wert = der Hut sass im Schnitt so viele Pixel zu TIEF, wird also
	# angehoben. Nur Rigs mit Messausreissern stehen drin - alle anderen bleiben
	# unangetastet, damit intakte Kombinationen nicht kaputtgehen.
	# v1.80 (D): ENTSCHEIDENDER FIX. Die Hutgroesse haengt bisher nur an der
	# KopfBREITE (s oben). Der ALIEN hat aber einen sehr flachen Kopf: top=14,
	# Augen bei 23 - nur 9 px hoch, waehrend die Standardfigur ~13 px hat. Die
	# Huete wurden deshalb jedes Mal von der Augenkante (eye_top - 2) gekappt und
	# sassen schief bzw. schnitten die Augen an. Jetzt geht die KopfHOEHE in die
	# Skalierung ein. Beleg: [HAT][SONDE] rig=8 hut=1 top=14.0 eye=23.0 ziel=21.0
	var kopf_hoehe: float = eye_top - top_ref
	if kopf_hoehe > 2.0:
		s *= clampf(kopf_hoehe / 13.0, 0.55, 1.0)
	# v1.80 (D): gemessene PAAR-Korrektur je Rig UND Hut (hut_messung 25.11.:
	# 10 Ausreisser, alle positiv = Hut sitzt zu tief).positiver Wert = Pixel
	# nach OBEN. Schlaegt RIG_HAT_FIX (nur je Rig), wenn das Paar drinsteht.
	var fix: float = float(RIG_HUT_FIX.get(rig, {}).get(hat, RIG_HAT_FIX.get(rig, 0.0)))
	var ziel_wunsch: float = top_ref + float(seat[0]) - fix
	var ziel_max: float = eye_top - 2.0
	var ziel: float = ziel_wunsch
	if ziel_wunsch > ziel_max and ziel_max > top_ref:
		var platz: float = ziel_max - top_ref
		var noetig: float = ziel_wunsch - top_ref
		s = clampf(s * (platz / maxf(0.01, noetig)), 0.55, s)
		ziel = ziel_max
		print("[HAT][KOPF] hut=%d rig=%d verkleinert=true skala=%.2f grund=augen_zu_hoch" % [
			hat, rig, s])
	if ziel <= 0.0:
		ziel = 1.0
	if ziel - hh * s < 1.0:
		s = clampf((ziel - 1.0) / hh, 0.40, s)
		print("[HAT][SCHRUMPF] hut=%d rig=%d ziel=%.1f hoehe=%.0f skala=%.2f grund=bildrand" % [
			hat, rig, ziel, hh, s])
	var dy: float = ziel - ((float(sy1) - NOM_CONTACT) * s + NOM_CONTACT)
	# v1.80: Beweis-Log - kommt der Aufruf mit dem richtigen Rig an, und was
	# macht die Formel daraus?
	if rig == 8 and hat in [1, 5]:
		print("[HAT][SONDE] rig=%d hut=%d top=%.1f eye=%.1f seat=%.1f ziel=%.1f dy=%.1f sy0=%d sy1=%d" % [
			rig, hat, top_ref, eye_top, float(seat[0]), ziel, dy, sy0, sy1])
	return {"s": s, "dx": dx, "dy": dy, "ziel": ziel}


static func _hat_layer_for(hat: int, head: Dictionary, scale_mul: float = 1.0, rig: int = -1) -> Image:
	return _hat_layer_fast(hat, head, scale_mul, rig)


# v1.44 (X1): gleiche Rechnung wie _hat_layer_for_slow, aber ohne get_pixel/
# set_pixel je Bildpunkt. Gemessen: 2,65 ms -> Ziel unter 0,7 ms je Hut-Ebene,
# weil das Debug-Raster 425 Ebenen braucht. Beleg: COMIC_LANTEST=hatcmp144
# vergleicht beide Fassungen Bildpunkt fuer Bildpunkt.
static func _hat_layer_fast(hat: int, head: Dictionary, scale_mul: float = 1.0, rig: int = -1) -> Image:
	var layer := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	layer.fill(Color(0, 0, 0, 0))
	if hat <= 0:
		return layer
	_draw_hat(layer, hat)
	if hat in FIXED_HATS or hat in HAT_BODY_ITEMS:
		# Koerperteile: absolute Position, keine Kopf-Skalierung
		return layer
	var src: PackedByteArray = layer.get_data()
	var sy0: int = 64
	var sy1: int = -1
	for y in range(64):
		var base: int = y * 64 * 4
		for x in range(64):
			if src[base + x * 4 + 3] > 1:
				if y < sy0:
					sy0 = y
				if y > sy1:
					sy1 = y
				break
	if sy1 < 0:
		return layer
	var p: Dictionary = _hat_place(hat, head, scale_mul, rig, sy0, sy1)
	var s: float = float(p["s"])
	var dx: float = float(p["dx"])
	var dy: float = float(p["dy"])
	var y_top: float = (float(sy0) - NOM_CONTACT) * s + NOM_CONTACT + dy
	var y_bot: float = (float(sy1) - NOM_CONTACT) * s + NOM_CONTACT + dy
	print("[HAT][PLATZ] hut=%d rig=%d oben=%.1f unten=%.1f kopf=%.0f augen=%.0f skala=%.2f" % [
		hat, rig, y_top, y_bot, float(head.get("top", 13.0)), float(head.get("eye_top", 0.0)), s])
	if absf(s - 1.0) < 0.01 and absf(dx) < 0.4 and absf(dy) < 0.4:
		# v1.61: auch unveraendert darf kein Hutpixel auf einer Pupille liegen
		for ep in (head.get("eye_px", []) as Array):
			var ex0: int = int((ep as Vector2i).x)
			var ey0: int = int((ep as Vector2i).y)
			if ex0 >= 0 and ex0 <= 63 and ey0 >= 0 and ey0 <= 63:
				layer.set_pixel(ex0, ey0, Color(0, 0, 0, 0))
		return layer
	var out := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var dst: PackedByteArray = out.get_data()
	for y in range(64):
		var v: float = NOM_CONTACT + (float(y) - NOM_CONTACT - dy) / s
		if v < 0.0 or v > 63.0:
			continue
		var y0: int = clampi(int(floor(v)), 0, 63)
		var y1: int = mini(y0 + 1, 63)
		var fy: float = v - float(y0)
		var r0: int = y0 * 64 * 4
		var r1: int = y1 * 64 * 4
		for x in range(64):
			var u: float = NOM_CX + (float(x) - NOM_CX - dx) / s
			if u < 0.0 or u > 63.0:
				continue
			var x0: int = clampi(int(floor(u)), 0, 63)
			var x1: int = mini(x0 + 1, 63)
			var i00: int = r0 + x0 * 4
			var i10: int = r0 + x1 * 4
			var i01: int = r1 + x0 * 4
			var i11: int = r1 + x1 * 4
			# leere Nachbarschaft ueberspringen (Hut deckt nur ~20 % der Flaeche)
			if src[i00 + 3] == 0 and src[i10 + 3] == 0 and src[i01 + 3] == 0 and src[i11 + 3] == 0:
				continue
			var fx: float = u - float(x0)
			var o: int = (y * 64 + x) * 4
			for ch in range(4):
				var oben: float = lerpf(float(src[i00 + ch]), float(src[i10 + ch]), fx)
				var unten: float = lerpf(float(src[i01 + ch]), float(src[i11 + ch]), fx)
				dst[o + ch] = int(clampf(lerpf(oben, unten, fy), 0.0, 255.0))
	out.set_data(64, 64, false, Image.FORMAT_RGBA8, dst)
	# v1.46 (F2): Augen bleiben frei - kein Hutpixel ueber einem Augenpixel.
	var frei: PackedByteArray = out.get_data()
	var geloescht: int = 0
	for ep in (head.get("eye_px", []) as Array):
		var ex: int = int((ep as Vector2i).x)
		var ey: int = int((ep as Vector2i).y)
		if ex < 0 or ex > 63 or ey < 0 or ey > 63:
			continue
		var oi: int = (ey * 64 + ex) * 4
		if frei[oi + 3] > 0:
			geloescht += 1
		frei[oi] = 0
		frei[oi + 1] = 0
		frei[oi + 2] = 0
		frei[oi + 3] = 0
	if geloescht > 0:
		out.set_data(64, 64, false, Image.FORMAT_RGBA8, frei)
	return out



static func _hat_layer_for_slow(hat: int, head: Dictionary, scale_mul: float = 1.0, rig: int = -1) -> Image:
	# v1.61: gleiche Platzierung wie _hat_layer_fast (_hat_place), nur mit
	# get_pixel/set_pixel je Bildpunkt - Referenzfassung fuer hatcmp144.
	var layer := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	layer.fill(Color(0, 0, 0, 0))
	if hat <= 0:
		return layer
	_draw_hat(layer, hat)
	if hat in FIXED_HATS or hat in HAT_BODY_ITEMS:
		return layer
	var sy0: int = 64
	var sy1: int = -1
	for y in range(64):
		for x in range(64):
			if layer.get_pixel(x, y).a > 0.004:
				if y < sy0:
					sy0 = y
				if y > sy1:
					sy1 = y
	if sy1 < 0:
		return layer
	var p: Dictionary = _hat_place(hat, head, scale_mul, rig, sy0, sy1)
	var s: float = float(p["s"])
	var dx: float = float(p["dx"])
	var dy: float = float(p["dy"])
	if absf(s - 1.0) < 0.01 and absf(dx) < 0.4 and absf(dy) < 0.4:
		return layer
	var out := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for y in range(64):
		for x in range(64):
			var u: float = NOM_CX + (float(x) - NOM_CX - dx) / s
			var v: float = NOM_CONTACT + (float(y) - NOM_CONTACT - dy) / s
			if u < 0.0 or v < 0.0 or u > 63.0 or v > 63.0:
				continue
			var c: Color = _sample_bilinear(layer, u, v)
			if c.a <= 0.004:
				continue
			out.set_pixel(x, y, c)
	for ep in (head.get("eye_px", []) as Array):
		var ex: int = int((ep as Vector2i).x)
		var ey: int = int((ep as Vector2i).y)
		if ex >= 0 and ex <= 63 and ey >= 0 and ey <= 63:
			out.set_pixel(ex, ey, Color(0, 0, 0, 0))
	return out



static func _eye_pair(img: Image, cxa: float, cxb: float, cy: float, style: String, iris: Color = Color(0.10, 0.10, 0.16)) -> void:
	# v1.41 (S3b): echte Augen statt einzelner Pixel - Augapfel, Pupille,
	# Glanzpunkt. Ohne das wirken die Figuren auf dem Sammelbild gesichtslos.
	_eye_last = [Vector2(cxa, cy), Vector2(cxb, cy)]
	for i in range(2):
		var ex: float = cxa if i == 0 else cxb
		match style:
			"narrow":
				_ellipse(img, ex, cy, 2.4, 1.6, Color(0.96, 0.96, 1.0))
				_disc(img, ex, cy + 0.2, 1.2, iris)
			"sunken":
				_ellipse(img, ex, cy, 2.6, 2.2, Color(0.86, 0.84, 0.72))
				_disc(img, ex, cy + 0.3, 1.3, iris)
				_px(img, int(ex) - 1, int(cy) - 2, Color(0.20, 0.22, 0.16))
			_:
				_ellipse(img, ex, cy, 2.6, 2.8, Color(0.98, 0.98, 1.0))
				_disc(img, ex, cy + 0.2, 1.5, iris)
				_px(img, int(ex) - 1, int(cy) - 1, Color(1, 1, 1, 0.95))


static func _mouth(img: Image, cx: float, cy: float, style: String, col: Color = Color(0.42, 0.18, 0.18)) -> void:
	match style:
		"smile":
			_thick_line(img, Vector2(cx - 2.5, cy), Vector2(cx + 2.5, cy), 1.0, col)
			_px(img, int(cx) - 3, int(cy) - 1, col)
			_px(img, int(cx) + 3, int(cy) - 1, col)
		"grim":
			_thick_line(img, Vector2(cx - 2.0, cy), Vector2(cx + 2.0, cy), 1.0, col)
		"stitch":
			_thick_line(img, Vector2(cx - 3.0, cy), Vector2(cx + 3.0, cy), 1.0, col)
			for k in range(4):
				_px(img, int(cx) - 3 + k * 2, int(cy) - 1, col)
		_:
			pass


static func _shade_body(img: Image, shirt: Color, pants: Color) -> void:
	# v1.41 (S3b): Koerperflaechen bekommen Licht/Schatten, damit sie nicht als
	# flache Farbflaeche wirken. Nur Pixel, die zur Stoff- oder Hosenfarbe
	# gehoeren, werden moduliert - Konturen, Haut, Metall bleiben unberuehrt.
	# Der Farbton bleibt erhalten (multiplikativ), die Farbpruefung (S4) misst
	# weiterhin dieselbe Farbfamilie.
	var cols := [shirt, pants, shirt.darkened(0.22), shirt.lightened(0.10)]
	for y in range(64):
		for x in range(64):
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var treffer := false
			for base in cols:
				if Vector3(c.r - base.r, c.g - base.g, c.b - base.b).length() < 0.16:
					treffer = true
					break
			if not treffer:
				continue
			# Licht von links oben, Schatten rechts unten
			var f: float = 1.0 - 0.24 * (float(x) - 32.0) / 32.0 - 0.18 * (float(y) - 34.0) / 34.0
			f = clampf(f, 0.66, 1.20)
			img.set_pixel(x, y, Color(clampf(c.r * f, 0.0, 1.0), clampf(c.g * f, 0.0, 1.0), clampf(c.b * f, 0.0, 1.0), c.a))


static func _face_pass(img: Image, rig: int) -> void:
	# v1.41 (S3b): pro Skin ein eigenes Gesicht - Position immer auf dem Kopf.
	match rig:
		0:
			_eye_pair(img, 28.0, 36.0, 22.0, "normal", Color(0.16, 0.24, 0.40))
			_mouth(img, 32.0, 27.0, "smile")
		2:
			# Ninja: schmale Augen IM hellen Maskenstreifen
			_eye_pair(img, 28.0, 36.0, 23.0, "narrow", Color(0.10, 0.10, 0.16))
		4:
			_eye_pair(img, 27.0, 37.0, 22.5, "normal", Color(0.14, 0.30, 0.55))
			_mouth(img, 32.0, 27.0, "smile", Color(0.48, 0.20, 0.18))
		7:
			_eye_pair(img, 28.0, 36.0, 23.0, "normal", Color(0.20, 0.34, 0.52))
			_mouth(img, 32.0, 25.0, "grim", Color(0.38, 0.16, 0.14))
		10:
			_eye_pair(img, 28.0, 36.0, 22.0, "sunken", Color(0.28, 0.35, 0.22))
			_mouth(img, 32.0, 27.0, "stitch", Color(0.26, 0.20, 0.14))
		_:
			pass


# v1.46 (F3): Anteil der Koerperpixel (unteres 55 %), der sich durch eine
# weitere Ebene veraendert - Mass fuer "liegt der Gegenstand auf der Brust?".
static func _cover_percent(base: Image, out: Image, head: Dictionary = {}) -> float:
	var w: int = base.get_width()
	var h: int = base.get_height()
	var n: int = 0
	var diff: int = 0
	for y in range(int(h * 0.45), h):
		for x in range(w):
			var c0: Color = base.get_pixel(x, y)
			if c0.a <= 0.6:
				continue
			n += 1
			var c1: Color = out.get_pixel(x, y)
			if absf(c1.r - c0.r) + absf(c1.g - c0.g) + absf(c1.b - c0.b) > 0.15:
				diff += 1
	if n == 0:
		return 0.0
	return 100.0 * float(diff) / float(n)


static func _make_player_rig(idx: int, shirt: Color = Color(0.20, 0.60, 1.0), pants: Color = Color(0.15, 0.25, 0.55), hat: int = -1, noweapon: bool = false) -> ImageTexture:
	_aa = true
	var body_key := "%d_%d_%d_%s" % [idx, shirt.to_rgba32(), pants.to_rgba32(), str(noweapon)]
	# v1.54: Mit Hut legt der Skin sein eigenes Kopfstueck ab (Helm, Hoerner,
	# Dreispitz, Kapuze) - sonst sitzt der neue Hut auf dem alten.
	# v1.55: PANZERHELD behaelt seinen Helm - bei ihm wird nichts entfernt,
	# die Huete werden stattdessen auf den Helm gesetzt.
	var bare: bool = hat > 0 and idx != 1
	var img: Image = GenCharactersB._rig_body(idx, shirt, pants, noweapon, bare)
	# v1.39 C: Hut auf die GEMESSENE Kopfform dieses Skins setzen.
	# v1.44 (X1): Kopfform und Hut-Ebene werden zwischengespeichert - die
	# Messung (get_pixel-Schleifen) und das bilineare Umrechnen kosteten je
	# Kachel ~8 ms, mit Cache ~0 ms.
	if hat >= 0:
		var head: Dictionary
		if _head_cache.has(body_key):
			head = _head_cache[body_key]
		else:
			head = _head_metrics(img, idx)
			_head_cache[body_key] = head
		# v1.55: Oberkante der SILHOUETTE - auf Kapuzen-/Helm-Skins liegt die
		# gemessene Kopfform tiefer als die sichtbare Figur, dadurch schwebten
		# Huete (Stirnband, Dreispitz) ueber dem Kopf.
		head["sil_top"] = float(_img_top_head(img, float(head.get("cx", 32.0)), float(head.get("w", 25.0))))
		var sig: String = "%.1f_%.1f_%.1f" % [float(head["top"]), float(head["cx"]), float(head["w"])]
		var lkey := "%d_%d_%s" % [hat, idx, sig]
		var hl: Image
		if _hat_layer_cache.has(lkey):
			hl = _hat_layer_cache[lkey]
		else:
			hl = _hat_layer_for(hat, head, 1.0, idx)
			_hat_layer_cache[lkey] = hl
		if hat in HAT_BODY_ITEMS:
			# v1.46 (F3): Rucksack/Schulterplatten liegen HINTER dem Koerper.
			var back := Image.create(64, 64, false, Image.FORMAT_RGBA8)
			back.fill(Color(0, 0, 0, 0))
			back.blend_rect(hl, Rect2i(0, 0, 64, 64), Vector2i(0, 0))
			back.blend_rect(img, Rect2i(0, 0, 64, 64), Vector2i(0, 0))
			var ueber: float = _cover_percent(img, back, head)
			print("[HAT][EBENE] hut=%d rig=%d ebene=hinten koerper_ueberdeckt=%.1f%%" % [hat, idx, ueber])
			img = back
		else:
			img.blend_rect(hl, Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		# v1.46 (F1): den TATSAECHLICH benutzten Faktor ausgeben (vorher stand
		# hier eine andere Formel - die Recon-Zahl "s=1.39 konstant" war falsch).
		var seat: Array = HAT_SEAT.get(hat, [4.0, 1.0])
		var s_echt: float = clampf(float(head["w"]) / NOM_HEAD_W, 0.85, 1.30) * float(seat[1])
		var dy_echt: float = (float(head["top"]) + float(seat[0]) + float(RIG_HAT_ADJ.get(idx, 0.0))) - NOM_CONTACT
		print("[HAT][FIT] hut=%d rig=%d kopf_w=%.0f skala=%.2f dx=%.1f dy=%.1f augenband=%.0f..%.0f" % [
			hat, idx, float(head["w"]), s_echt, float(head["cx"]) - 32.0, dy_echt,
			float(head.get("eye_top", 0.0)), float(head.get("eye_bot", 0.0))])
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_hat_icon(idx: int, size: int) -> ImageTexture:
	# Runde 106: NICHT mehr separat zeichnen. Vorher gab es eine eigene
	# map-Tabelle, die nicht zu _draw_hat() passte -> in der Kiste war ein
	# anderer Hut zu sehen als man bekam. Jetzt wird der Kopfbereich der
	# ECHTEN Figur ausgeschnitten: Icon = das, was man auch traegt.
	var hi: int = clampi(idx, 0, HAT_NAMES.size() - 1)
	var c: Dictionary = PLAYER_COLORS[0]
	var full: Image = _make_player(c["shirt"], c["pants"], hi).get_image()
	var crop: Image = full.get_region(Rect2i(4, 0, 56, 38))
	var target_h: int = int(float(size) * 38.0 / 56.0)
	crop.resize(size, target_h, Image.INTERPOLATE_NEAREST)
	var out_img := _new_img(size, size)
	var oy: int = int((size - target_h) * 0.5)
	out_img.blit_rect(crop, Rect2i(0, 0, size, target_h), Vector2i(0, oy))
	return ImageTexture.create_from_image(out_img)
