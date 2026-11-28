class_name GenWorld
extends TexDraw


static func _make_tree() -> ImageTexture:
	# v1.68 (B1/B2): Kantenglaettung an, 3-Ton-Rampe + Rim-Light.
	# Blob-Anzahl, -Lagen und -Radien bleiben wie in v1.67.
	_aa = true
	var img = _new_img(64, 64)
	var leaf := Color(0.3, 0.875, 0.3)
	var leaf_dark := Color(0.188, 0.625, 0.211)
	var leaf_light := Color(0.567, 1.0, 0.513)
	var trunk := Color(0.625, 0.395, 0.222)
	# Schatten
	# Stamm
	_rect(img, 27, 40, 10, 16, OUTLINE)
	_rect(img, 28, 41, 8, 14, trunk)
	_rect(img, 28, 41, 2, 14, trunk.lightened(0.22))
	# Blätter-Busche mit 2-px-Kontur
	for blob in [[22, 30, 11], [42, 30, 11], [32, 22, 14]]:
		_disc(img, blob[0], blob[1], blob[2] + 2, OUTLINE)
	# Ton 1: dunkle Unterseite je Bueschel
	for blob in [[22, 30, 11], [42, 30, 11], [32, 22, 14]]:
		_disc(img, blob[0], blob[1] + 2, blob[2], leaf_dark.darkened(0.25))
	# Ton 2: Mittelton
	_disc(img, 22, 29, 10, leaf_dark)
	_disc(img, 42, 29, 10, leaf_dark)
	_disc(img, 32, 21, 13, leaf)
	# Ton 3: Rim-Light oben links
	_disc(img, 28, 16, 6, leaf_light, true)
	_disc(img, 37, 20, 4, leaf_light, true)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 58, 18, 4, SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_rock() -> ImageTexture:
	# v1.68 (B1/B2): Kantenglaettung an, 3-Ton-Rampe (dunkle Unterseite,
	# Mittelton, Rim-Light oben links). Umriss/Radien unveraendert.
	_aa = true
	var img = _new_img(48, 48)
	var gray := Color(0.727, 0.727, 0.75)
	var gray_dark := Color(0.504, 0.504, 0.55)
	# 2-px-Kontur
	_ellipse(img, 24, 28, 17, 13, OUTLINE)
	# Ton 1: dunkle Unterseite
	_ellipse(img, 24, 30, 15, 11, gray_dark)
	# Ton 2: Mittelton
	_ellipse(img, 24, 27, 13, 9, gray)
	# Ton 3: Rim-Light oben links
	_ellipse(img, 20, 24, 5, 3, Color(0.941, 0.941, 0.975), true)
	# Riss
	_px(img, 26, 30, gray_dark)
	_px(img, 27, 32, gray_dark)
	_px(img, 28, 34, gray_dark)
	_px(img, 29, 35, gray_dark)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 24, 40, 18, 5, SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_rock_col(base: Color, darker: Color) -> ImageTexture:
	# v1.68 (B1/B2): _aa an + 3-Ton-Rampe; Umriss/Radien unveraendert.
	_aa = true
	var img = _new_img(48, 48)
	# 2-px-Kontur
	_ellipse(img, 24, 28, 17, 13, OUTLINE)
	# Ton 1: dunkle Unterseite
	_ellipse(img, 24, 30, 15, 11, darker)
	# Ton 2: Mittelton
	_ellipse(img, 24, 27, 13, 9, base)
	# Ton 3: Rim-Light oben links
	_ellipse(img, 20, 24, 5, 3, base.lightened(0.34), true)
	# Riss
	_px(img, 26, 30, darker)
	_px(img, 27, 32, darker)
	_px(img, 28, 34, darker)
	_px(img, 29, 35, darker)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 24, 40, 18, 5, SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_cactus() -> ImageTexture:
	var img = _new_img(64, 64)
	var body := Color(0.409, 0.8, 0.455)
	var body_dark := Color(0.278, 0.6, 0.347)
	# Hauptkörper
	_rect(img, 27, 18, 11, 40, OUTLINE)
	_rect(img, 29, 20, 7, 36, body)
	# linker Arm
	_rect(img, 13, 32, 16, 8, OUTLINE)
	_rect(img, 15, 33, 13, 6, body)
	_rect(img, 13, 22, 8, 14, OUTLINE)
	_rect(img, 15, 24, 4, 11, body)
	# rechter Arm
	_rect(img, 36, 38, 15, 8, OUTLINE)
	_rect(img, 37, 39, 13, 6, body)
	_rect(img, 43, 26, 8, 16, OUTLINE)
	_rect(img, 45, 28, 4, 13, body)
	# Stacheln
	for i in range(6):
		_px(img, 30, 26 + i * 5, body_dark)
		_px(img, 34, 28 + i * 5, body_dark)
	# Blüte oben
	_disc(img, 32, 15, 5, OUTLINE)
	_disc(img, 32, 15, 3, Color(1.0, 0.494, 0.632))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 58, 14, 4, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_pine() -> ImageTexture:
	var img = _new_img(64, 64)
	var snow := Color(0.945, 0.972, 1.0)
	var green := Color(0.228, 0.55, 0.458)
	var green_light := Color(0.407, 0.775, 0.637)
	var trunk := Color(0.45, 0.312, 0.22)
	_rect(img, 29, 46, 7, 12, OUTLINE)
	_rect(img, 30, 47, 5, 10, trunk)
	# Nadel-Ebenen (nach oben schmaler)
	var i := 0
	while i < 14:
		var w := 44 - i * 3
		var y := 46 - i * 3
		_rect(img, int(32 - w / 2) - 1, y, w + 2, 4, OUTLINE)
		_rect(img, int(32 - w / 2), y + 1, w, 2, green if i % 3 != 0 else green_light)
		i += 1
	# Schneehaube
	_rect(img, 28, 6, 8, 6, snow)
	_disc(img, 32, 6, 4, snow)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 58, 15, 4, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_dead_tree() -> ImageTexture:
	var img = _new_img(64, 64)
	var wood := Color(0.525, 0.41, 0.341)
	var wood_light := Color(0.7, 0.562, 0.47)
	_rect(img, 28, 26, 9, 32, OUTLINE)
	_rect(img, 29, 27, 6, 30, wood)
	# kahle Äste
	_rect(img, 18, 28, 12, 5, OUTLINE)
	_rect(img, 19, 29, 11, 3, wood_light)
	_rect(img, 36, 22, 13, 5, OUTLINE)
	_rect(img, 37, 23, 12, 3, wood_light)
	_rect(img, 22, 16, 5, 14, OUTLINE)
	_rect(img, 23, 17, 3, 12, wood_light)
	_rect(img, 39, 10, 5, 14, OUTLINE)
	_rect(img, 40, 11, 3, 12, wood_light)
	# Glut-Augen (Lava-Biom)
	_disc(img, 30, 34, 2, Color(1.0, 0.494, 0.218))
	_disc(img, 36, 34, 2, Color(1.0, 0.494, 0.218))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 58, 14, 4, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_boulder(body: Color, hl: Color, size: int) -> ImageTexture:
	# v1.68 (B1/B2): _aa an, dunkle Unterseite je Blob, Rim-Light bleibt.
	# Blob-Anzahl, -Lagen und -Radien unveraendert.
	_aa = true
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	var body_d: Color = body.darkened(0.30)
	_outlined_disc(img, int(c - c * 0.26), int(c - c * 0.02), int(c * 0.44), body, 3)
	_outlined_disc(img, int(c + c * 0.30), int(c + c * 0.06), int(c * 0.38), body, 3)
	_outlined_disc(img, int(c + c * 0.04), int(c - c * 0.34), int(c * 0.34), body, 3)
	# Ton 1: dunkle Unterseite (bleibt innerhalb der 3-px-Kontur)
	_disc(img, int(c - c * 0.26), int(c - c * 0.02 + (c * 0.26)), int(c * 0.27), body_d)
	_disc(img, int(c + c * 0.30), int(c + c * 0.06 + (c * 0.22)), int(c * 0.24), body_d)
	_disc(img, int(c + c * 0.04), int(c - c * 0.34 + (c * 0.20)), int(c * 0.21), body_d)
	# Ton 2: Mittelton leicht nach oben
	_disc(img, int(c - c * 0.26), int(c - c * 0.05), int(c * 0.35), body)
	_disc(img, int(c + c * 0.30), int(c + c * 0.02), int(c * 0.30), body)
	_disc(img, int(c + c * 0.04), int(c - c * 0.38), int(c * 0.26), body)
	# Ton 3: Rim-Light oben links
	_disc(img, int(c - c * 0.24), int(c - c * 0.22), int(c * 0.20), hl)
	_disc(img, int(c + c * 0.32), int(c - c * 0.08), int(c * 0.15), hl)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), int(c + c * 0.52), int(c * 0.86), int(c * 0.22), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_crater(size: int) -> ImageTexture:
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	_ellipse(img, int(c), int(c), int(c * 0.94), int(c * 0.80), Color(0.66, 0.32, 0.23), true)
	_ellipse(img, int(c), int(c), int(c * 0.76), int(c * 0.62), Color(0.46, 0.19, 0.15), true)
	_ellipse(img, int(c), int(c), int(c * 0.58), int(c * 0.47), Color(0.30, 0.12, 0.10), true)
	_ellipse(img, int(c), int(c - c * 0.52), int(c * 0.72), int(c * 0.10), Color(0.82, 0.48, 0.35, 0.75), true)
	return ImageTexture.create_from_image(img)


static func _make_jungle_tree(size: int) -> ImageTexture:
	# Bugfix: Krone lag vorher teilweise ausserhalb des Bildes (oben abgeschnitten)
	# v1.68 (B1/B3): _aa an, 3-Ton-Rampe + Rim-Light; Bueschel-Lagen wie v1.67.
	_aa = true
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	var trunk := Color(0.44, 0.31, 0.19)
	var leaf1 := Color(0.14, 0.44, 0.21)
	var leaf2 := Color(0.24, 0.62, 0.30)
	_rect(img, int(c - c * 0.12), int(c * 0.46), int(c * 0.24), int(c * 0.60), OUTLINE)
	_rect(img, int(c - c * 0.08), int(c * 0.48), int(c * 0.16), int(c * 0.58), trunk)
	_rect(img, int(c - c * 0.08), int(c * 0.48), int(c * 0.05), int(c * 0.58), trunk.lightened(0.22))
	# drei Bueschel, alle mit Rand innerhalb der Leinwand
	# Ton 1: dunkle Kontur + dunkle Unterseite
	_outlined_disc(img, int(c - c * 0.40), int(c * 0.58), int(c * 0.28), leaf1.darkened(0.26), 3)
	_outlined_disc(img, int(c + c * 0.42), int(c * 0.56), int(c * 0.26), leaf1.darkened(0.26), 3)
	_outlined_disc(img, int(c), int(c * 0.36), int(c * 0.30), leaf2.darkened(0.26), 3)
	_outlined_disc(img, int(c - c * 0.16), int(c * 0.70), int(c * 0.22), leaf2.darkened(0.26), 2)
	# Ton 2: Mittelton 1 px nach oben, 2 px kleiner -> Kontur oben bleibt voll
	_disc(img, int(c - c * 0.40), int(c * 0.58) - 1, int(c * 0.28) - 2, leaf1)
	_disc(img, int(c + c * 0.42), int(c * 0.56) - 1, int(c * 0.26) - 2, leaf1)
	_disc(img, int(c), int(c * 0.36) - 1, int(c * 0.30) - 2, leaf2)
	_disc(img, int(c - c * 0.16), int(c * 0.70) - 1, int(c * 0.22) - 1, leaf2)
	# Ton 3: Rim-Light oben links auf der Hauptkrone
	_disc(img, int(c - c * 0.12), int(c * 0.26), int(c * 0.11), leaf2.lightened(0.34))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), int(size - c * 0.18), int(c * 0.72), int(c * 0.13), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_bamboo_alt(size: int) -> ImageTexture:
	var img = _new_img(size, size)
	var stalk := Color(0.72, 0.86, 0.36)
	var dark := Color(0.40, 0.58, 0.20)
	var leaf := Color(0.26, 0.68, 0.32)
	var c := float(size) / 2.0
	for i in range(5):
		var x := int(c + (float(i) - 2.0) * c * 0.30)
		var h := int(c * (1.44 + 0.13 * float(i % 3)))
		_rect(img, x - 5, size - h - 3, 11, h, OUTLINE)
		_rect(img, x - 3, size - h - 1, 7, h - 4, stalk)
		for k in range(1, 5):
			_rect(img, x - 4, size - int(float(h) * float(k) / 5.0), 9, 2, dark)
		_tri(img, Vector2(x - 3, size - h - 3), Vector2(x - 18, size - h - 10), Vector2(x - 3, size - h + 4), leaf)
		_tri(img, Vector2(x + 4, size - h - 3), Vector2(x + 19, size - h - 12), Vector2(x + 4, size - h + 2), leaf)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), size - 6, int(c * 0.62), 5, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_grass_tuft() -> ImageTexture:
	# Runde 25: GRUENES Grassbueschel (das weisse wurde im Spiel als weisse
	# Details/Schnee gelesen). Koerper gruen + dunkle Kontur.
	var img = _new_img(16, 22)
	var b1 := Color(0.28, 0.54, 0.22)
	var b2 := Color(0.40, 0.66, 0.29)
	var b3 := Color(0.24, 0.46, 0.19)
	for i in range(3):
		var x: int = 3 + i * 5
		var h: int = 13 + (i % 2) * 6
		_rect(img, x - 1, 22 - h, 4, h, OUTLINE)
		_rect(img, x, 22 - h + 1, 2, h - 2, b1 if i == 0 else (b2 if i == 1 else b3))
		_tri(img, Vector2(float(x - 1), float(22 - h)), Vector2(float(x + 2), float(22 - h - 5)), Vector2(float(x + 3), float(22 - h + 1)), b2)
	return ImageTexture.create_from_image(img)


static func _make_mushroom(size: int) -> ImageTexture:
	var img = _new_img(size, size)
	var stem := Color(0.94, 0.90, 0.80)
	var cap := Color(0.90, 0.28, 0.32)
	_rect(img, int(size * 0.44), int(size * 0.55), int(size * 0.12), int(size * 0.35), OUTLINE)
	_rect(img, int(size * 0.46), int(size * 0.57), int(size * 0.08), int(size * 0.32), stem)
	_ellipse(img, int(size / 2), int(size * 0.50), int(size * 0.30), int(size * 0.22), OUTLINE, true)
	_ellipse(img, int(size / 2), int(size * 0.48), int(size * 0.27), int(size * 0.19), cap, true)
	_disc(img, int(size * 0.40), int(size * 0.44), 3, Color(1, 1, 1, 0.85))
	_disc(img, int(size * 0.60), int(size * 0.50), 2, Color(1, 1, 1, 0.85))
	return ImageTexture.create_from_image(img)


static func _make_bush_dot() -> ImageTexture:
	# Runde 25: echter Busch (drei ueberlappende gruene Kugeln mit Kontur)
	# v1.68 (B1/B2): _aa an, 3-Ton-Rampe + Rim-Light. Kugel-Lagen/-Radien wie v1.67.
	_aa = true
	var img = _new_img(64, 64)
	var c := float(32)
	var side := Color(0.251, 0.55, 0.262)
	var mid := Color(0.305, 0.65, 0.316)
	# Ton 1: 3-px-Kontur + dunkle Fuellung
	_outlined_disc(img, int(c - c * 0.30), int(44.0), 15, side.darkened(0.30), 3)
	_outlined_disc(img, int(c + c * 0.30), int(42.0), 15, side.darkened(0.30), 3)
	_outlined_disc(img, 32, 32, 18, mid.darkened(0.30), 3)
	# Ton 2: Mittelton 1 px nach oben, 2 px kleiner -> Kontur oben bleibt voll
	_disc(img, int(c - c * 0.30), 41, 13, side)
	_disc(img, int(c + c * 0.30), 39, 13, side)
	_disc(img, 32, 31, 16, mid)
	# Ton 3: Rim-Light oben links
	_disc(img, 28, 26, 8, Color(0.455, 0.8, 0.386))
	_disc(img, 40, 30, 6, Color(0.405, 0.75, 0.359))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 58, 20, 5, SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_bush_prop(size: int, variant: int = 0) -> ImageTexture:
	# v1.68 (B1/B2): _aa an - Rampe (Kontur/dunkel/Mittelton/Rim) ist bereits da.
	# Runde 64: Busch im Stil der Baeume - schwarze Kontur, dunkle Unterseite,
	# Hauptfarbe, Lichtkante oben links. Die geladenen busch_*.png hatten
	# keine Kontur und wirkten wie Flammen.
	var img = _new_img(size, size)
	var f := float(size)
	_aa = true
	var leaf := Color(0.3, 0.875, 0.3)
	var leaf_dark := Color(0.188, 0.625, 0.211)
	var leaf_light := Color(0.567, 1.0, 0.513)
	var blobs: Array
	match variant % 4:
		0:
			blobs = [[0.34, 0.60, 0.23], [0.52, 0.55, 0.26], [0.68, 0.61, 0.21]]
		1:
			blobs = [[0.36, 0.58, 0.24], [0.58, 0.60, 0.21], [0.47, 0.45, 0.19]]
		2:
			blobs = [[0.30, 0.62, 0.20], [0.48, 0.58, 0.25], [0.68, 0.65, 0.18], [0.50, 0.44, 0.17]]
		_:
			blobs = [[0.40, 0.56, 0.27], [0.62, 0.62, 0.19]]
	for b in blobs:
		_disc(img, float(b[0]) * f, float(b[1]) * f, float(b[2]) * f + 2.0, OUTLINE)
	for b in blobs:
		_disc(img, float(b[0]) * f, float(b[1]) * f + f * 0.035, float(b[2]) * f * 0.95, leaf_dark)
	for b in blobs:
		_disc(img, float(b[0]) * f, float(b[1]) * f, float(b[2]) * f * 0.86, leaf)
	for b in blobs:
		_disc(img, float(b[0]) * f - float(b[2]) * f * 0.22, float(b[1]) * f - float(b[2]) * f * 0.26,
			float(b[2]) * f * 0.32, leaf_light, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_bridge() -> ImageTexture:
	# Runde 23: klare Bruecke - Planken quer, seitliche Gelaender mit Pfosten,
	# Querbalken. Wird ueber die Kollisions-Insel gekachelt (texture_repeat).
	var img = _new_img(128, 96)
	var wood := Color(0.58, 0.40, 0.21)
	var wood_d := Color(0.45, 0.30, 0.15)
	var plank := Color(0.68, 0.49, 0.26)
	var dark := Color(0.34, 0.22, 0.11)
	# Planken (senkrecht, 8 Stueck)
	for i in range(8):
		var x: int = i * 16
		_rect(img, x, 12, 16, 72, OUTLINE)
		_rect(img, x + 1, 13, 14, 70, plank if i % 2 == 0 else wood_d)
	# seitliche Gelaender
	_rect(img, 0, 4, 128, 9, OUTLINE)
	_rect(img, 0, 6, 128, 5, wood)
	_rect(img, 0, 83, 128, 9, OUTLINE)
	_rect(img, 0, 85, 128, 5, wood)
	# Querbalken unter den Planken (Bruecken-Look)
	_rect(img, 0, 42, 128, 7, dark)
	# Pfosten
	for x in [4, 58, 114]:
		_rect(img, x, 0, 9, 96, OUTLINE)
		_rect(img, x + 1, 2, 7, 92, wood)
	return ImageTexture.create_from_image(img)


static func _make_palm() -> ImageTexture:
	# v1.68 (Runde "Palmen sehen nicht nach Palmen aus"): neu gezeichnet nach der
	# Referenz assets/props/jungle_palm.png - geschlossene Krone statt vier
	# flacher Blattlappen. Baukasten identisch mit _make_jpalm (_palm_body).
	_aa = true
	var img = _new_img(64, 64)
	GenWorldB._palm_body(img, 64.0)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 61, 20, 3, SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_big_flower() -> ImageTexture:
	# v1.68 (B1/B2): _aa an + 3-Ton-Rampe je Blatt (dunkle Unterseite, Mittelton,
	# Rim oben links). Blueten-Zahl und -Lage unveraendert.
	_aa = true
	var img = _new_img(64, 64)
	var petal := Color(1.0, 0.429, 0.719)
	var core := Color(1.0, 0.871, 0.319)
	var stem := Color(0.28, 0.625, 0.303)
	_rect(img, 30, 34, 5, 22, OUTLINE)
	_rect(img, 31, 36, 3, 20, stem)
	for i in range(6):
		var a := TAU * float(i) / 6.0
		var c := Vector2(32, 26) + Vector2(cos(a), sin(a)) * 13.0
		# Ton 1: 2-px-Kontur + dunkle Unterseite
		_outlined_disc(img, int(c.x), int(c.y), 8, petal.darkened(0.30), 2)
		# Ton 2: Mittelton
		_disc(img, int(c.x), int(c.y) - 1, 6, petal)
		# Ton 3: Rim-Light oben links
		_disc(img, int(c.x) - 2, int(c.y) - 2, 3, petal.lightened(0.24))
	_outlined_disc(img, 32, 26, 10, core, 3)
	_outlined_disc(img, 32, 26, 5, Color(0.688, 0.262, 0.458), 2)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 32, 57, 14, 4, SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_banana() -> ImageTexture:
	var img = _new_img(32, 32)
	var peel := Color(0.98, 0.86, 0.26)
	var dark := Color(0.72, 0.56, 0.10)
	for i in range(9):
		var t := float(i) / 8.0
		var a := PI * 0.18 + PI * 0.66 * t
		var c := Vector2(16, 19) + Vector2(cos(a) * 11.0, -sin(a) * 9.0)
		_disc(img, int(c.x), int(c.y), 4, peel)
		_px(img, int(c.x), int(c.y) - 3, dark)
	return ImageTexture.create_from_image(img)


static func _jleaf_shape(img: Image, center: Vector2, angle: float, length: float, width: float, col: Color) -> void:
	# Runde 58: Einzelnes Blatt - zwei Haelften (hell/dunkel) + Mittelrippe
	# + Stiel. Vorher waren es Rauten ohne Rippe, die wie Splitter wirkten.
	var d: Vector2 = Vector2.RIGHT.rotated(angle) * length * 0.5
	var n: Vector2 = Vector2(-d.y, d.x) * width * 0.5
	var tip1: Vector2 = center - d
	var tip2: Vector2 = center + d
	_tri(img, tip1, tip2, center + n, col.lightened(0.10))
	_tri(img, tip1, tip2, center - n, col.darkened(0.14))
	_thick_line(img, tip1, tip2, 1.1, col.darkened(0.38))
	_thick_line(img, tip2, tip2 + d.normalized() * (length * 0.22), 1.4, col.darkened(0.30))


static func _make_jleafpile(size: int) -> ImageTexture:
	# Runde 58b: Runde, gedämpfte Blatthaufen. Die Dreiecks-Blätter lasen im
	# Spiel wie orange Explosionen. Jetzt flache Blattkissen aus ueberlappenden
	# Scheiben mit dunkler Kante und kleinem Glanzpunkt.
	var img = _new_img(size, size)
	var f := float(size)
	var cols := [Color(0.52, 0.36, 0.19), Color(0.62, 0.46, 0.22), Color(0.44, 0.44, 0.20), Color(0.68, 0.52, 0.26)]
	_ellipse(img, int(f * 0.50), int(f * 0.70), int(f * 0.40), int(f * 0.14), Color(0.14, 0.18, 0.10, 0.40), true)
	var spots := [
		Vector2(0.32, 0.62), Vector2(0.50, 0.58), Vector2(0.68, 0.63),
		Vector2(0.40, 0.69), Vector2(0.60, 0.70), Vector2(0.50, 0.66),
		Vector2(0.24, 0.66), Vector2(0.76, 0.67), Vector2(0.46, 0.72),
	]
	for i in range(spots.size()):
		var p: Vector2 = spots[i] * f
		var r: float = f * (0.115 - 0.008 * float(i % 3))
		var c: Color = cols[i % cols.size()]
		_disc(img, p.x, p.y + r * 0.22, r, Color(0.18, 0.16, 0.09, 0.55))   # Schattenkante
		_disc(img, p.x, p.y, r * 0.94, c)                                   # Blatt
		_disc(img, p.x - r * 0.26, p.y - r * 0.28, r * 0.34, c.lightened(0.16))  # Glanz
	print("[JUNGLE][TEX] jleafpile neu gezeichnet (%dpx, 9 runde Blaetter)" % size)
	return ImageTexture.create_from_image(img)


static func _leaf_cluster(img, cx: float, cy: float, r: float) -> void:
	# Busch in 3 Toenen: dunkle Kontur, Mittelton, Highlight oben-links
	_outlined_disc(img, int(cx), int(cy), int(r), Color(0.157, 0.388, 0.204), 3)
	_disc(img, int(cx), int(cy), int(r * 0.88), Color(0.282, 0.65, 0.328))
	_disc(img, int(cx - r * 0.26), int(cy - r * 0.30), int(r * 0.44), Color(0.507, 0.875, 0.415))


static func _trunk(img, cx: float, top: float, bot: float, w: float) -> void:
	_rect(img, int(cx - w / 2.0 - 2.0), int(top), int(w + 4.0), int(bot - top), OUTLINE)
	_rect(img, int(cx - w / 2.0), int(top), int(w), int(bot - top), JT_TRUNK)
	_rect(img, int(cx - w / 2.0), int(top), int(w * 0.34), int(bot - top), JT_TRUNK_D)


static func _leaf(img: Image, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	# Runde 56: Blatt mit dunkler Kontur (Comic-Look) - erst Rand, dann
	# die Fuellung leicht zum Zentrum hin verkleinert.
	var g: Vector2 = (a + b + c) / 3.0
	_tri(img, a, b, c, OUTLINE)
	_tri(img, g.lerp(a, 0.78), g.lerp(b, 0.78), g.lerp(c, 0.78), col)


static func _make_jmushroom(size: int, cap: Color) -> ImageTexture:
	# Runde 56: breiterer Hut, dickere Stielkante, Lamellenband - vorher
	# wirkte der Pilz wie ein kleiner brauner Klecks.
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	_rect(img, int(c - c * 0.16 - 2), int(c * 0.82), int(c * 0.32 + 4), int(c * 0.66), OUTLINE)
	_rect(img, int(c - c * 0.16), int(c * 0.84), int(c * 0.32), int(c * 0.62), Color(1.0, 0.961, 0.883))
	_rect(img, int(c - c * 0.16), int(c * 0.84), int(c * 0.10), int(c * 0.62), Color(1.0, 0.942, 0.839))
	_ellipse(img, int(c), int(c * 0.88), int(c * 0.74), int(c * 0.50), OUTLINE, true)
	_ellipse(img, int(c), int(c * 0.84), int(c * 0.68), int(c * 0.44), cap, true)
	_ellipse(img, int(c), int(c * 1.16), int(c * 0.60), int(c * 0.10), Color(1.0, 0.936, 0.807))
	_disc(img, int(c - c * 0.30), int(c * 0.56), int(c * 0.14), Color(1, 1, 1, 0.35))
	_disc(img, int(c - c * 0.24), int(c * 0.72), int(c * 0.10), Color(1, 1, 1, 0.9))
	_disc(img, int(c + c * 0.22), int(c * 0.80), int(c * 0.08), Color(1, 1, 1, 0.85))
	_disc(img, int(c + c * 0.02), int(c * 0.62), int(c * 0.07), Color(1, 1, 1, 0.7))
	print("[JUNGLE][TEX] jmushroom neu gezeichnet (%dpx)" % size)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), int(size - c * 0.05), int(c * 0.56), int(c * 0.10), SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_jcrystal(size: int) -> ImageTexture:
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	var gem := Color(0.40, 0.80, 0.98)
	var gem_d := Color(0.22, 0.55, 0.85)
	# drei Kristalle
	_tri(img, Vector2(c - c * 0.42, size - c * 0.12), Vector2(c - c * 0.28, c * 0.42), Vector2(c - c * 0.12, size - c * 0.12), OUTLINE)
	_tri(img, Vector2(c - c * 0.38, size - c * 0.16), Vector2(c - c * 0.28, c * 0.48), Vector2(c - c * 0.17, size - c * 0.16), gem_d)
	_tri(img, Vector2(c - c * 0.10, size - c * 0.10), Vector2(c + c * 0.06, c * 0.16), Vector2(c + c * 0.24, size - c * 0.10), OUTLINE)
	_tri(img, Vector2(c - c * 0.05, size - c * 0.15), Vector2(c + c * 0.06, c * 0.24), Vector2(c + c * 0.19, size - c * 0.15), gem)
	_tri(img, Vector2(c + c * 0.28, size - c * 0.14), Vector2(c + c * 0.42, c * 0.52), Vector2(c + c * 0.56, size - c * 0.14), OUTLINE)
	_tri(img, Vector2(c + c * 0.32, size - c * 0.18), Vector2(c + c * 0.42, c * 0.58), Vector2(c + c * 0.52, size - c * 0.18), gem_d)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), int(size - c * 0.05), int(c * 0.62), int(c * 0.12), SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_jrock(size: int) -> ImageTexture:
	# Runde 56: facettierter Fels statt glatter grauer Kiesel
	# v1.68 (B1/B2): _aa an, dunkles Felsbett + Rim-Light; Facetten unveraendert.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	var base := Color(0.604, 0.65, 0.627)
	var light := Color(0.804, 0.85, 0.792)
	var dark := Color(0.417, 0.463, 0.463)
	_outlined_ellipse(img, int(f * 0.50), int(f * 0.62), int(f * 0.38), int(f * 0.28), base, 3)
	# Ton 1: dunkles Felsbett unten (bleibt innerhalb der Kontur)
	_ellipse(img, int(f * 0.50), int(f * 0.70), int(f * 0.34), int(f * 0.18), dark, true)
	# Ton 2: Facetten (hell / Mittel / dunkel)
	_tri(img, Vector2(f * 0.54, f * 0.36), Vector2(f * 0.80, f * 0.60), Vector2(f * 0.46, f * 0.58), light)
	_tri(img, Vector2(f * 0.54, f * 0.36), Vector2(f * 0.46, f * 0.58), Vector2(f * 0.30, f * 0.44), Color(0.692, 0.737, 0.703))
	_tri(img, Vector2(f * 0.26, f * 0.66), Vector2(f * 0.44, f * 0.82), Vector2(f * 0.30, f * 0.82), dark)
	# Ton 3: Rim-Light oben links
	_ellipse(img, int(f * 0.36), int(f * 0.46), int(f * 0.12), int(f * 0.05), Color(0.957, 1.0, 0.936), true)
	_disc(img, int(f * 0.64), int(f * 0.78), int(f * 0.11), Color(0.395, 0.625, 0.36))
	_disc(img, int(f * 0.72), int(f * 0.73), int(f * 0.06), Color(0.472, 0.725, 0.403))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.86), int(f * 0.44), int(f * 0.11), SHADOW, true)
	_aa = false
	print("[JUNGLE][TEX] jrock neu gezeichnet (%dpx, facettiert)" % size)
	return ImageTexture.create_from_image(img)


static func _make_volt_pylon() -> ImageTexture:
	# Teslaspule: Sockel + Wickelringe + leuchtende Kugel
	var img = _new_img(96, 128)
	var steel := Color(0.539, 0.585, 0.7)
	var steel_d := Color(0.287, 0.322, 0.425)
	var glow := Color(1.0, 0.89, 0.356)
	_outlined_ellipse(img, 48, 108, 30, 18, steel_d, 4)
	_rect(img, 40, 44, 16, 70, OUTLINE)
	_rect(img, 42, 46, 12, 66, steel)
	for i in range(4):
		_outlined_ellipse(img, 48, 96 - i * 16, 20 - i * 2, 7, steel_d, 3)
	_outlined_disc(img, 48, 30, 15, glow, 4)
	_disc(img, 48, 30, 7, Color(1.0, 1.0, 0.862))
	_tri(img, Vector2(44.0, 40.0), Vector2(52.0, 20.0), Vector2(56.0, 42.0), Color(1.0, 0.926, 0.54, 0.7))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 48, 120, 34, 10, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_volt_capacitor() -> ImageTexture:
	# Energieblock mit Blitz-Symbol
	var img = _new_img(80, 80)
	var steel := Color(0.593, 0.662, 0.8)
	var steel_d := Color(0.314, 0.36, 0.475)
	var glow := Color(1.0, 0.862, 0.31)
	_outlined_ellipse(img, 40, 40, 26, 30, steel, 4)
	_outlined_ellipse(img, 40, 40, 16, 18, steel_d, 3)
	_tri(img, Vector2(44.0, 20.0), Vector2(26.0, 44.0), Vector2(40.0, 44.0), glow)
	_tri(img, Vector2(40.0, 44.0), Vector2(58.0, 44.0), Vector2(44.0, 64.0), glow)
	_tri(img, Vector2(42.0, 26.0), Vector2(33.0, 42.0), Vector2(40.0, 42.0), Color(1.0, 1.0, 0.816))
	_tri(img, Vector2(42.0, 46.0), Vector2(51.0, 46.0), Vector2(43.0, 58.0), Color(1.0, 1.0, 0.816))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 40, 72, 26, 8, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_volt_spool() -> ImageTexture:
	# Kabeltrommel
	var img = _new_img(88, 88)
	var steel := Color(0.489, 0.535, 0.65)
	var steel_d := Color(0.26, 0.294, 0.375)
	var wire := Color(1.0, 0.835, 0.274)
	_outlined_disc(img, 44, 44, 34, steel_d, 4)
	_outlined_disc(img, 44, 44, 22, wire, 4)
	_outlined_disc(img, 44, 44, 10, steel, 3)
	for i in range(6):
		var a: float = float(i) * TAU / 6.0
		_rect(img, 44 + int(cos(a) * 18.0) - 2, 44 + int(sin(a) * 18.0) - 2, 5, 5, steel_d)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 44, 78, 32, 9, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_volt_wreck() -> ImageTexture:
	# Schrottroboter
	var img = _new_img(96, 96)
	var steel := Color(0.564, 0.61, 0.725)
	var steel_d := Color(0.286, 0.321, 0.413)
	var dead := Color(0.688, 0.285, 0.285)
	_outlined_ellipse(img, 46, 62, 30, 20, steel_d, 4)
	_outlined_disc(img, 68, 38, 16, steel, 4)
	_disc(img, 62, 36, 5, dead)
	_rect(img, 18, 48, 8, 34, steel_d)
	_rect(img, 74, 62, 8, 22, steel_d)
	_tri(img, Vector2(30.0, 34.0), Vector2(38.0, 12.0), Vector2(40.0, 36.0), Color(1.0, 0.862, 0.356, 0.8))
	_disc(img, 26, 24, 4, Color(1.0, 0.908, 0.448))
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 48, 88, 32, 9, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_volt_antenna() -> ImageTexture:
	# Antennenmast mit Parabolschuessel
	var img = _new_img(96, 128)
	var steel := Color(0.514, 0.56, 0.675)
	var steel_d := Color(0.261, 0.295, 0.388)
	var warn := Color(1.0, 0.402, 0.356)
	_rect(img, 44, 40, 8, 80, OUTLINE)
	_rect(img, 46, 42, 4, 76, steel)
	for i in range(3):
		_rect(img, 34, 96 - i * 20, 28, 4, steel_d)
	_outlined_ellipse(img, 48, 30, 28, 12, steel, 4)
	_outlined_ellipse(img, 48, 26, 20, 8, steel_d, 3)
	_disc(img, 48, 18, 6, warn)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, 48, 120, 28, 9, SHADOW, true)
	return ImageTexture.create_from_image(img)


static func _make_bamboo_pixel() -> ImageTexture:
	# Runde 56: Bambus mit echter Kontur. Vorher 2 px breite Striche ohne
	# Rand - auf dem Boden kaum als Pflanze lesbar.
	var W := 44
	var H := 80
	var img = _new_img(W, H)
	var s_l := Color(0.62, 0.82, 0.40)
	var s_m := Color(0.46, 0.68, 0.29)
	var s_d := Color(0.30, 0.48, 0.20)
	var leaf := Color(0.30, 0.58, 0.24)
	var leaf_l := Color(0.50, 0.76, 0.34)
	var xs := [8, 17, 26, 35]
	for i in range(xs.size()):
		var x: int = xs[i]
		var h: int = H - 16 - (i % 3) * 8
		var top: int = H - h
		# Halm: 7 px Kontur, 4 px Fuellung, Lichtkante
		_rect(img, x - 3, top, 7, h, OUTLINE)
		_rect(img, x - 2, top + 1, 4, h - 1, s_m if i % 2 == 0 else s_l)
		_rect(img, x - 2, top + 1, 1, h - 1, s_l)
		var k: int = top + 6
		while k < H - 4:
			# Runde 57: Knoten nur als dunkelgruener Ring, NICHT als voller
			# schwarzer Balken - der liess die Halme wie Leitern aussehen.
			_rect(img, x - 2, k, 5, 2, s_d)
			_rect(img, x - 2, k + 2, 5, 1, s_l)
			k += 9
		# Blattbueschel
		var lb := Vector2(float(x) + 0.5, float(top + 2))
		_leaf(img, lb, lb + Vector2(-13, -9), lb + Vector2(-5, 4), leaf)
		_leaf(img, lb, lb + Vector2(13, -11), lb + Vector2(5, 3), leaf_l)
		_leaf(img, lb, lb + Vector2(1, -15), lb + Vector2(3, 1), leaf)
	print("[JUNGLE][TEX] bamboo neu gezeichnet (%dx%d, 4 Halme)" % [W, H])
	return ImageTexture.create_from_image(img)


static func _frond(img: Image, base: Vector2, ang: float, length: float, droop: float,
		col: Color, col2: Color, leaf_len: float = 12.0) -> void:
	# Runde 56: Palmwedel - geschwungene Spindel mit Fiederblaettern
	var steps: int = 11
	var dir: Vector2 = Vector2.RIGHT.rotated(ang)
	# 1) dunkle Kontur der Spindel
	var prev: Vector2 = base
	for i in range(1, steps + 1):
		var f: float = float(i) / float(steps)
		var p: Vector2 = base + dir * length * f + Vector2(0, droop * f * f)
		_thick_line(img, prev, p, 3.0 - 1.6 * f, OUTLINE)
		prev = p
	# 2) Farbe + Fiederblaetter
	prev = base
	for i in range(1, steps + 1):
		var f: float = float(i) / float(steps)
		var p: Vector2 = base + dir * length * f + Vector2(0, droop * f * f)
		_thick_line(img, prev, p, 2.2 - 1.2 * f, col2)
		var t: Vector2 = (p - prev).normalized()
		var n: Vector2 = Vector2(-t.y, t.x)
		var ll: float = leaf_len * (1.0 - 0.55 * f)
		var c1: Color = col if i % 2 == 0 else col2
		_leaf(img, p, p + n * ll - t * 2.0, p + n * ll * 0.22, c1)
		_leaf(img, p, p - n * ll - t * 2.0, p - n * ll * 0.22, c1)
		prev = p


static func _jtree_trunk(img: Image, f: float, base: Vector2, top: Vector2, wb: float, wt: float,
		aeste: Array) -> void:
	# Stamm als Zeilen-Spans (verjuengt sich nach oben, leichte Kruemmung,
	# Ansatz unten breiter) + Aeste/Wurzeln als dicke Linien. Wie bei der Krone:
	# erst ALLE Konturen, dann ALLE Fuellungen -> Stamm und Aeste haben nur eine
	# gemeinsame Aussenkontur, keine Nahtstellen.
	var h: float = maxf(8.0, absf(top.y - base.y))
	var n: int = int(h) + 1
	var rows: Array = []
	for i in range(n):
		var t: float = float(i) / float(maxi(1, n - 1))
		var y: float = lerpf(base.y, top.y, t)
		var cx: float = lerpf(base.x, top.x, t) + f * 0.014 * sin(TAU * t)
		var hw: float = lerpf(wb, wt, t) + wb * 0.55 * pow(1.0 - t, 5.0)
		rows.append(Vector3(y, cx, hw))
	for r in rows:
		_thick_line(img, Vector2(r.y - r.z - 2.0, r.x), Vector2(r.y + r.z + 2.0, r.x), 0.8, OUTLINE)
	for a in aeste:
		_thick_line(img, Vector2(f * a[0], f * a[1]), Vector2(f * a[2], f * a[3]), f * a[4] + 2.0, OUTLINE)
	for r in rows:
		_thick_line(img, Vector2(r.y - r.z, r.x), Vector2(r.y + r.z, r.x), 0.8, Color(0.6, 0.428, 0.267))
	for a in aeste:
		_thick_line(img, Vector2(f * a[0], f * a[1]), Vector2(f * a[2], f * a[3]), f * a[4], Color(0.6, 0.428, 0.267))
	# Schattenseite rechts, Lichtkante links
	for r in rows:
		_thick_line(img, Vector2(r.y + r.z * 0.15, r.x), Vector2(r.y + r.z, r.x), 0.7, Color(0.375, 0.26, 0.168))
	for r in rows:
		_thick_line(img, Vector2(r.y - r.z + 1.8, r.x),
			Vector2(r.y - r.z + 1.8 + maxf(1.0, f * 0.011), r.x), 0.7, Color(0.6, 0.428, 0.267).lightened(0.30))


static func _jtree_crown(img: Image, f: float, blobs: Array, lichter: Array) -> void:
	# EINE Kronensilhouette: erst alle Cluster in Kontur (die Vereinigung bildet
	# die Aussenkontur), dann eine dunkle Unterseite, dann alle Cluster im
	# Mittelton, zuletzt 2-3 Lichtinseln. Kein Cluster hat eine eigene Kontur -
	# genau das liess die alten Kronen wie gestapelte Blasen aussehen.
	# lichter-Eintrag: [cluster_index, dx, dy, r_faktor] - dx/dy/r in Vielfachen
	# des Cluster-Radius, damit die Insel immer INNERHALB der Silhouette liegt.
	for b in blobs:
		_disc(img, f * b[0], f * b[1], f * b[2] + 3.0, OUTLINE)
	for b in blobs:
		_disc(img, f * b[0], f * b[1] + f * b[2] * 0.22, f * b[2] + 1.0, Color(0.127, 0.3, 0.162))
	for b in blobs:
		_disc(img, f * b[0], f * b[1], f * b[2], Color(0.282, 0.65, 0.328))
	for l in lichter:
		var b: Array = blobs[int(l[0])]
		_disc(img, f * (float(b[0]) + float(l[1]) * float(b[2])),
			f * (float(b[1]) + float(l[2]) * float(b[2])), f * float(b[2]) * float(l[3]), Color(0.507, 0.875, 0.415))


static func _jtree_vorhang(img: Image, f: float) -> void:
	# Haengende Zweigstraenge (Weide): erst ALLE Straenge in Kontur (Vereinigung
	# -> ein Vorhang mit einer Kontur), dann in Farbe, dann Lichtkante je Strang.
	var straenge: Array = []
	for i in range(13):
		var sx: float = f * (0.235 + 0.0435 * float(i))
		var ln: float = f * (0.310 + 0.100 * float((i * 5) % 4) / 3.0)
		var sway: float = f * 0.020 * sin(float(i) * 1.9)
		straenge.append([sx, f * 0.280, ln, sway])
	for s in straenge:
		_thick_line(img, Vector2(s[0], s[1]), Vector2(s[0] + s[3], s[1] + s[2]), f * 0.030, OUTLINE)
	for s in straenge:
		_thick_line(img, Vector2(s[0], s[1]), Vector2(s[0] + s[3], s[1] + s[2]), f * 0.019,
			Color(0.265, 0.587, 0.311))
	for s in straenge:
		_thick_line(img, Vector2(s[0] - f * 0.008, s[1] + f * 0.02),
			Vector2(s[0] + s[3] - f * 0.008, s[1] + s[2] - f * 0.02), f * 0.0045,
			Color(0.48, 0.825, 0.434))
