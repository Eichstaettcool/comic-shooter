class_name GenWorldB
extends TexDraw
# v1.88 (SPEC A3): 18 statische Erzeuger aus gen_world.gd uebernommen
# (Zeilenidentisch; quertreffende Helfer werden klassenqualifiziert aufgerufen).

static func _make_jtree_round(size: int) -> ImageTexture:
	# v1.68 (Runde "Dschungelbaeume sehen wie Blasen aus"): Krone ist EINE
	# Silhouette (Union aller Cluster, Kontur nur aussen), Stamm verjuengt sich
	# nach oben, zwei Aeste laufen in die Krone. Variante: breite runde Krone.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	GenWorld._jtree_trunk(img, f, Vector2(f * 0.500, f * 0.955), Vector2(f * 0.492, f * 0.500),
		f * 0.078, f * 0.042,
		[[0.50, 0.560, 0.360, 0.410, 0.021], [0.50, 0.580, 0.660, 0.420, 0.021],
		 [0.50, 0.520, 0.520, 0.360, 0.018]])
	GenWorld._jtree_crown(img, f, [
		[0.500, 0.355, 0.215],
		[0.305, 0.425, 0.150],
		[0.700, 0.435, 0.145],
		[0.520, 0.245, 0.150],
		[0.390, 0.270, 0.115],
	], [[3, -0.26, -0.30, 0.40], [0, -0.30, -0.26, 0.34], [1, -0.32, -0.20, 0.30]])
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.945), int(f * 0.33), int(f * 0.055), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)



static func _make_jtree_tall(size: int) -> ImageTexture:
	# v1.68 (Runde "Dschungelbaeume sehen wie Blasen aus"): hohe, schmale Krone
	# als eine Silhouette; Stamm laeuft weit hinauf.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	GenWorld._jtree_trunk(img, f, Vector2(f * 0.500, f * 0.955), Vector2(f * 0.515, f * 0.330),
		f * 0.064, f * 0.036,
		[[0.51, 0.430, 0.400, 0.300, 0.017], [0.51, 0.460, 0.620, 0.310, 0.017]])
	GenWorld._jtree_crown(img, f, [
		[0.500, 0.225, 0.170],
		[0.395, 0.300, 0.125],
		[0.605, 0.305, 0.120],
		[0.500, 0.370, 0.130],
	], [[0, -0.28, -0.26, 0.42], [1, -0.30, -0.22, 0.30]])
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.945), int(f * 0.28), int(f * 0.050), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)



static func _make_jtree_willow(size: int) -> ImageTexture:
	# v1.68 (Runde "Dschungelbaeume sehen wie Blasen aus"): Kronensilhouette wie
	# bei den anderen Varianten + ein zusammenhaengender Straengvorhang.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	GenWorld._jtree_trunk(img, f, Vector2(f * 0.500, f * 0.955), Vector2(f * 0.500, f * 0.400),
		f * 0.072, f * 0.045,
		[[0.50, 0.440, 0.355, 0.360, 0.018], [0.50, 0.450, 0.648, 0.360, 0.018]])
	GenWorld._jtree_vorhang(img, f)
	GenWorld._jtree_crown(img, f, [
		[0.500, 0.300, 0.215],
		[0.345, 0.350, 0.145],
		[0.655, 0.355, 0.145],
	], [[0, -0.28, -0.30, 0.40], [1, -0.30, -0.22, 0.30]])
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.945), int(f * 0.31), int(f * 0.050), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)



static func _make_jtree_ancient(size: int) -> ImageTexture:
	# v1.68 (Runde "Dschungelbaeume sehen wie Blasen aus"): breite Krone als EINE
	# Silhouette, dicker Stamm mit Wurzeln und Gesicht. Die blauen Kristalle sind
	# entfernt, an ihrer Stelle sitzen dunkelgruene Flechten + Blattbueschel.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	GenWorld._jtree_trunk(img, f, Vector2(f * 0.500, f * 0.965), Vector2(f * 0.480, f * 0.460),
		f * 0.105, f * 0.055,
		[[0.50, 0.880, 0.215, 0.965, 0.030], [0.50, 0.880, 0.790, 0.965, 0.030],
		 [0.48, 0.600, 0.300, 0.440, 0.021], [0.49, 0.620, 0.700, 0.455, 0.021]])
	GenWorld._jtree_crown(img, f, [
		[0.500, 0.300, 0.235],
		[0.265, 0.330, 0.160],
		[0.735, 0.335, 0.160],
		[0.385, 0.205, 0.145],
		[0.620, 0.215, 0.140],
	], [[3, -0.24, -0.28, 0.40], [0, -0.30, -0.24, 0.34], [4, -0.26, -0.24, 0.30]])
	# Augen im Stamm (Gesicht, wie bisher)
	_disc(img, f * 0.450, f * 0.850, f * 0.025, Color(0.08, 0.08, 0.10))
	_disc(img, f * 0.530, f * 0.850, f * 0.025, Color(0.08, 0.08, 0.10))
	# v1.68 (Runde "blaues Zeug"): dunkelgruene Flechte am rechten Stammrand
	# (Union aus 4 Scheiben -> ein Fleck mit einer Kontur) + kleines
	# Blattbueschel darauf. Kein Blau mehr im Dschungelbaum.
	var moss_d := Color(0.191, 0.375, 0.203)
	var moss := Color(0.307, 0.537, 0.296)
	var moss_l := Color(0.46, 0.725, 0.392)
	var flecken := [
		[0.440, 0.700, 0.030], [0.478, 0.694, 0.034], [0.514, 0.702, 0.032],
		[0.546, 0.694, 0.026], [0.500, 0.726, 0.024], [0.470, 0.672, 0.020],
	]
	for b in flecken:
		_disc(img, f * float(b[0]), f * float(b[1]), f * float(b[2]) + 1.5, OUTLINE)
	for b in flecken:
		_disc(img, f * float(b[0]), f * float(b[1]), f * float(b[2]), moss_d)
	for b in flecken:
		_disc(img, f * (float(b[0]) - float(b[2]) * 0.28), f * (float(b[1]) - float(b[2]) * 0.32),
			f * float(b[2]) * 0.55, moss)
	_disc(img, f * 0.470, f * 0.684, f * 0.013, moss_l)
	var tuft := Vector2(f * 0.552, f * 0.678)
	GenWorld._leaf(img, tuft, tuft + Vector2(f * 0.106, -f * 0.132), tuft + Vector2(f * 0.070, -f * 0.039), moss)
	GenWorld._leaf(img, tuft, tuft + Vector2(-f * 0.094, -f * 0.118), tuft + Vector2(-f * 0.060, -f * 0.033), moss_l)
	GenWorld._leaf(img, tuft, tuft + Vector2(f * 0.018, -f * 0.166), tuft + Vector2(f * 0.033, -f * 0.078), moss)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.955), int(f * 0.36), int(f * 0.050), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)



static func _make_jbush_leaf(size: int) -> ImageTexture:
	# v1.68 (B1/B3): _aa an; grosse Blaetter laufen jetzt ueber _leaf und
	# bekommen damit die 2-px-Kontur - Aussenkanten der Dreiecke unveraendert.
	_aa = true
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	GenWorld._leaf_cluster(img, c, c * 0.72, c * 0.44)
	GenWorld._leaf_cluster(img, c - c * 0.36, c * 0.94, c * 0.28)
	GenWorld._leaf_cluster(img, c + c * 0.38, c * 0.90, c * 0.28)
	# grosse Blaetter
	var lf := Color(0.334, 0.725, 0.357)
	for i in range(5):
		var bx := c - c * 0.50 + float(i) * c * 0.26
		GenWorld._leaf(img, Vector2(bx, c * 1.34), Vector2(bx + c * 0.13, c * 0.52), Vector2(bx + c * 0.26, c * 1.34), lf)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), int(size - c * 0.04), int(c * 0.62), int(c * 0.10), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)



static func _make_jvine(size: int) -> ImageTexture:
	# Runde 56: Lianen mit Kontur und Blattpaaren entlang des Halms -
	# vorher waren es 2-px-Faeden mit lose schwebenden Dreiecken.
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	var v := Color(0.22, 0.54, 0.26)
	var vl := Color(0.36, 0.70, 0.32)
	for i in range(5):
		var px0: float = c - c * 0.44 + float(i) * c * 0.22
		var hh: float = c * (0.86 + 0.28 * float((i * 3) % 4) / 3.0)
		var sway: float = 3.5 if i % 2 == 0 else -3.5
		var steps: int = 7
		var prev := Vector2(px0, 0)
		for j in range(1, steps + 1):
			var f: float = float(j) / float(steps)
			var p := Vector2(px0 + sway * f, hh * f)
			_thick_line(img, prev, p, 2.2, OUTLINE)
			prev = p
		prev = Vector2(px0, 0)
		for j in range(1, steps + 1):
			var f: float = float(j) / float(steps)
			var p := Vector2(px0 + sway * f, hh * f)
			_thick_line(img, prev, p, 1.2, v if i % 2 == 0 else vl)
			prev = p
		for k in range(4):
			var f2: float = 0.18 + 0.20 * float(k)
			var bp := Vector2(px0 + sway * f2, hh * f2)
			var ll: float = c * (0.26 - 0.03 * float(k))
			GenWorld._leaf(img, bp, bp + Vector2(-ll, -ll * 0.42), bp + Vector2(-ll * 0.18, ll * 0.30), v)
			GenWorld._leaf(img, bp, bp + Vector2(ll, -ll * 0.30), bp + Vector2(ll * 0.18, ll * 0.42), vl)
	print("[JUNGLE][TEX] jvine neu gezeichnet (%dpx, 5 Ranken)" % size)
	return ImageTexture.create_from_image(img)



static func _make_jflower(size: int, petal := Color(0.98, 0.96, 0.92), petal_d := Color(0.86, 0.84, 0.80),
		center := Color(0.98, 0.72, 0.24)) -> ImageTexture:
	# Runde 56: Blume mit Kontur, Stiel und Blatt - vorher nur fünf weisse
	# Kreise ohne Rand, bei Spielgroesse nicht als Bluete lesbar.
	# Runde 58: Farbvarianten (weiss/pink/gelb) fuer Farbakzente in der Karte.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	var stem := Color(0.26, 0.56, 0.26)
	var cx: float = f * 0.50
	var cy: float = f * 0.40
	_rect(img, int(cx) - 2, int(cy), 5, int(f * 0.52), OUTLINE)
	_rect(img, int(cx) - 1, int(cy), 3, int(f * 0.50), stem)
	_rect(img, int(cx) - 1, int(cy), 1, int(f * 0.50), stem.lightened(0.28))
	GenWorld._leaf(img, Vector2(cx + 1.0, cy + f * 0.30), Vector2(cx + f * 0.26, cy + f * 0.14), Vector2(cx + f * 0.04, cy + f * 0.36), stem)
	for i in range(5):
		var a: float = TAU * float(i) / 5.0 - PI * 0.5
		var px: float = cx + cos(a) * f * 0.20
		var py: float = cy + sin(a) * f * 0.20
		var pc: Color = petal if i % 2 == 0 else petal_d
		# Ton 1: 2-px-Kontur + dunkle Unterseite
		_disc(img, px, py, f * 0.16, OUTLINE)
		_disc(img, px, py + f * 0.02, f * 0.135, pc.darkened(0.22))
		# Ton 2: Mittelton
		_disc(img, px, py - f * 0.01, f * 0.115, pc)
		# Ton 3: Rim-Light oben links
		_disc(img, px - f * 0.045, py - f * 0.055, f * 0.042, petal.lightened(0.30))
	_disc(img, cx, cy, f * 0.105, OUTLINE)
	_disc(img, cx, cy, f * 0.085, center)
	_aa = false
	print("[JUNGLE][TEX] jflower neu gezeichnet (%dpx, %s)" % [size, str(petal)])
	return ImageTexture.create_from_image(img)



static func _make_jreed(size: int) -> ImageTexture:
	# Runde 56: Schilf mit geschwungenen Halmen und Fahne - vorher waren es
	# fuenf gerade Striche ohne Kontur, die wie ein Strichcode wirkten.
	var img = _new_img(size, size)
	var c := float(size) / 2.0
	var st := Color(0.474, 0.75, 0.359)
	var st_l := Color(0.709, 0.95, 0.467)
	for i in range(6):
		var bx: float = c - c * 0.34 + float(i) * c * 0.14
		var hh: float = c * (1.10 + 0.35 * float((i * 3) % 4) / 3.0)
		var topy: float = float(size) - hh - 4.0
		var sway: float = 7.0 if i % 2 == 0 else -7.0
		var steps: int = 8
		var prev := Vector2(bx, float(size) - 5.0)
		for j in range(1, steps + 1):
			var f: float = float(j) / float(steps)
			var p := Vector2(bx + sway * f * f, float(size) - 5.0 - hh * f)
			_thick_line(img, prev, p, 2.6, OUTLINE)
			prev = p
		prev = Vector2(bx, float(size) - 5.0)
		for j in range(1, steps + 1):
			var f: float = float(j) / float(steps)
			var p := Vector2(bx + sway * f * f, float(size) - 5.0 - hh * f)
			_thick_line(img, prev, p, 1.6, st if i % 2 == 0 else st_l)
			prev = p
		var tip := Vector2(bx + sway, topy)
		GenWorld._leaf(img, tip, tip + Vector2(-7, -10), tip + Vector2(-2, 2), st)
		GenWorld._leaf(img, tip, tip + Vector2(7, -12), tip + Vector2(2, 1), st_l)
		GenWorld._leaf(img, tip, tip + Vector2(0, -14), tip + Vector2(2, 0), st)
	print("[JUNGLE][TEX] jreed neu gezeichnet (%dpx, 6 Halme)" % size)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(c), int(size - 5), int(c * 0.46), int(c * 0.08), SHADOW, true)
	return ImageTexture.create_from_image(img)



static func _make_fern(size: int) -> ImageTexture:
	# Runde 56: Echter Farn. Vorher ein Stern aus sieben graden Dreiecken
	# ("Grasbueschel"). Jetzt sechs geschwungene Wedel mit Fiederblaettern.
	var img = _new_img(size, size)
	var leaf := Color(0.271, 0.65, 0.328)
	var leaf2 := Color(0.426, 0.875, 0.438)
	var s: float = float(size)
	var base := Vector2(s * 0.50, s * 0.86)
	for i in range(6):
		var ang: float = deg_to_rad(-152.0 + 24.0 * float(i))
		var ln: float = s * (0.52 + 0.06 * float(i % 3))
		GenWorld._frond(img, base, ang, ln, s * 0.10, leaf if i % 2 == 0 else leaf2, leaf2, s * 0.10)
	_disc(img, base.x, base.y - 2.0, s * 0.07, Color(0.222, 0.475, 0.268))
	print("[JUNGLE][TEX] fern neu gezeichnet (%dpx, 6 Wedel)" % size)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(s * 0.50), int(s * 0.88), int(s * 0.26), int(s * 0.06), SHADOW, true)
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------
# v1.68 (Runde "Palmen sehen nicht nach Palmen aus"): Palmen-Baukasten,
# gemeinsam fuer jpalm (176 px) und palm (64 px). Referenz und Stilvorgabe:
# assets/props/jungle_palm.png - schlanker, leicht S-gebogener Stamm mit
# Ringsegmenten, breite gefiederte Wedel, 3 Toene Gruen, kraeftige Kontur.
# ---------------------------------------------------------------


static func _palm_trunk(img: Image, top: Vector2, bot: Vector2, wb: float, wt: float, ow: float) -> void:
	# Stamm als Zeilen-Spans: erst Kontur (breiter), dann Fuellung. Ringe sind
	# dunkle QUERLINIEN (keine Ovale - die lasen sich wie Loecher im Stamm).
	var t_dk: Color = Color(0.375, 0.26, 0.168)
	var t_lt: Color = Color(0.6, 0.428, 0.267).lightened(0.30)
	var h: float = maxf(6.0, bot.y - top.y)
	var amp: float = h * 0.035
	var n: int = int(h) + 1
	var rows: Array = []
	for i in range(n):
		var t: float = float(i) / float(maxi(1, n - 1))
		var y: float = bot.y - h * t
		var cx: float = lerpf(bot.x, top.x, t) + amp * sin(TAU * t)
		var hw: float = lerpf(wb, wt, t) + wb * 0.34 * pow(1.0 - t, 6.0)
		rows.append(Vector3(y, cx, hw))
	for r in rows:
		_thick_line(img, Vector2(r.y - r.z - ow, r.x), Vector2(r.y + r.z + ow, r.x), 0.75, OUTLINE)
	for r in rows:
		_thick_line(img, Vector2(r.y - r.z, r.x), Vector2(r.y + r.z, r.x), 0.75, Color(0.6, 0.428, 0.267))
	for r in rows:
		_thick_line(img, Vector2(r.y - r.z + ow * 0.7, r.x), Vector2(r.y - r.z + ow * 0.7 + 1.4, r.x), 0.7, t_lt)
	var seg: int = 7
	for k in range(1, seg):
		var r: Vector3 = rows[int(float(k) / float(seg) * float(rows.size() - 1))]
		_thick_line(img, Vector2(r.y - r.z + 1.5, r.x), Vector2(r.y + r.z - 1.5, r.x), 0.7, t_dk)



static func _palm_frond(img: Image, base: Vector2, ang: float, length: float, leaf_len: float,
		droop: float, c_d: Color, c_m: Color, c_l: Color, rim: bool) -> void:
	# Gefiederter Wedel: gebogene Spindel, breite Fiedern beidseitig (Basis
	# breiter als der Abstand -> die Fiedern schliessen sich zu einer Blattflaeche
	# mit gezacktem Rand), Laenge nach aussen kuerzer, Spitzen haengen nach unten,
	# je Fieder 2-px-Kontur; Unterseite dunkel, Oberseite Mittelton, Rim-Light.
	var steps: int = clampi(int(length / 4.5), 6, 15)
	var dir: Vector2 = Vector2.RIGHT.rotated(ang)
	var pts: Array = []
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		pts.append(base + dir * (length * t) + Vector2(0.0, droop * t * t))
	var seg: float = length / float(steps)
	for i in range(steps, 0, -1):
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[i - 1]
		var tn: Vector2 = (p - q).normalized()
		var nrm: Vector2 = Vector2(-tn.y, tn.x)
		var t: float = float(i) / float(steps)
		var ll: float = leaf_len * (1.0 - 0.52 * t) * (0.78 + 0.22 * minf(1.0, t * 3.0))
		if ll < 1.6:
			continue
		for s in [-1.0, 1.0]:
			var outv: Vector2 = (nrm * s + tn * 0.32 + Vector2(0.0, 0.22)).normalized()
			var tip: Vector2 = p + outv * ll
			var a: Vector2 = p - tn * (seg * 0.70) + nrm * s * 0.8
			var b: Vector2 = p + tn * (seg * 0.70) + nrm * s * 0.8
			var col: Color = c_m
			if s > 0.0:
				col = c_d
			elif rim:
				col = c_l
			# Kontur: Dreieck mit runder Spitze (Blatt, keine Nadel)
			_tri(img, a, b, tip, OUTLINE)
			# Fuellung fast bis an die Kontur: die Fiedern schliessen sich zu einer
			# Blattflaeche, die Kontur bleibt nur als feine Fiedernaht stehen.
			var g: Vector2 = (a + b + tip) / 3.0
			_tri(img, g.lerp(a, 0.94), g.lerp(b, 0.94), g.lerp(tip, 0.965), col)
			_disc(img, tip.x, tip.y, ll * 0.13, col)
	var prev: Vector2 = pts[0]
	for i in range(1, steps + 1):
		_thick_line(img, prev, pts[i], 1.3 - 0.6 * (float(i) / float(steps)), OUTLINE)
		prev = pts[i]
	prev = pts[0]
	for i in range(1, steps + 1):
		_thick_line(img, prev, pts[i], maxf(0.55, 0.95 - 0.4 * (float(i) / float(steps))), c_m)
		prev = pts[i]



static func _palm_crown(img: Image, base: Vector2, f: float) -> void:
	# 11 Wedel. Zeilen = Zeichenreihenfolge: die weit haengenden aussen zuerst,
	# die kurzen inneren zuletzt, damit sich die Krone schliesst (kein Stern).
	# Kleine Leinwand (palm, 64 px): Krone etwas kleiner, Wedel haengen staerker,
	# Fiedern relativ laenger - sonst verschmilzt alles zu einem gruenen Ball.
	var klein: bool = f < 120.0
	var u: float = f * (0.355 if klein else 0.40)
	var wf: float = 1.30 if klein else 1.0
	var lf: float = 0.38 if klein else 0.33
	var wedel := [
		[-172.0, 0.78, 0.46],
		[-8.0, 0.76, 0.48],
		[-152.0, 0.94, 0.34],
		[-28.0, 0.92, 0.34],
		[-128.0, 1.00, 0.18],
		[-52.0, 0.98, 0.20],
		[-100.0, 0.86, 0.06],
		[-78.0, 0.84, 0.08],
		[-116.0, 0.66, 0.14],
		[-62.0, 0.64, 0.16],
		[-96.0, 0.52, 0.04],
	]
	for w in wedel:
		var ang: float = deg_to_rad(float(w[0]))
		var rim: bool = float(w[0]) > -140.0 and float(w[0]) < -46.0
		_palm_frond(img, base, ang, u * float(w[1]), u * lf, u * float(w[2]) * wf,
			Color(0.157, 0.388, 0.204), Color(0.282, 0.65, 0.328), Color(0.507, 0.875, 0.415), rim)



static func _palm_coconuts(img: Image, base: Vector2, f: float) -> void:
	# 3 Kokosnuesse, haengen unter der Krone (nach den Wedeln gezeichnet, damit
	# sie nicht komplett hinter den Wedelbasen verschwinden). Auf der kleinen
	# 64-px-Leinwand waeren sie nur 1-2 px gross und wuerden wie Ohren wirken.
	if f < 120.0:
		return
	var r: float = f * 0.027
	var nuesse := [
		[-0.078, 0.042, 1.00],
		[-0.010, 0.066, 0.92],
		[0.066, 0.040, 0.84],
	]
	for n in nuesse:
		var cx: float = base.x + f * float(n[0])
		var cy: float = base.y + f * float(n[1])
		var rr: float = r * float(n[2])
		_disc(img, cx, cy, rr + maxf(1.0, f * 0.008), OUTLINE)
		_disc(img, cx, cy, rr, Color(0.55, 0.378, 0.228))
		_disc(img, cx - rr * 0.34, cy - rr * 0.34, rr * 0.34, Color(0.762, 0.578, 0.348))



static func _palm_body(img: Image, f: float) -> void:
	# Ein Ort fuer die Palmen-Geometrie: beide Keys (palm 64 px, jpalm 176 px)
	# laufen hier durch. Krone oben (0.435 f), Stammfuss unten (0.968 f) ->
	# Gesamthoehe ~88-91 % der Leinwand (Vorgabe 85-97 %).
	var crown := Vector2(f * 0.485, f * 0.435)
	var boden := Vector2(f * 0.545, f * 0.968)
	var wb: float = f * 0.056
	var ow: float = 2.0 if f >= 120.0 else 1.2
	_palm_trunk(img, crown + Vector2(-f * 0.004, f * 0.018), boden, wb, wb * 0.42, ow)
	_palm_crown(img, crown, f)
	_palm_coconuts(img, crown, f)



static func _make_jpalm(size: int) -> ImageTexture:
	# v1.68 (Runde "Palmen sehen nicht nach Palmen aus"): komplett neu gezeichnet.
	# Vorher: Stamm aus 24 Scheiben mit dunklen Ovalen (las sich wie Loecher) und
	# 8 duenne Strahlen -> "verbuggter Baum", kein Palmen-Eindruck. Jetzt der
	# Baukasten aus _palm_body: schlanker S-Stamm (max ~1/6 der Breite) mit
	# Ringsegmenten, Krone aus 9 breiten gefiederten Wedeln, Kokosnuesse.
	_aa = true
	var img = _new_img(size, size)
	var f: float = float(size)
	_palm_body(img, f)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.955), int(f * 0.31), int(f * 0.036), SHADOW, true)
	_aa = false
	return ImageTexture.create_from_image(img)



# ============================================================
# v1.42 (P7.4): Steine mit echter Textur - funf Silhouetten,
# dunkler Umriss, 4-5 Grautoene, Moos an der Unterseite.
# ============================================================


static func _make_stone_variant(idx: int, size: int) -> ImageTexture:
	# v1.68 (B1/B2): _aa an. Rampe (5 Toene) + Kontur + Moos sind bereits da.
	_aa = true
	var img = _new_img(size, size)
	var f := float(size)
	var bases: Array = [
		Color(0.653, 0.676, 0.688), Color(0.592, 0.615, 0.65), Color(0.725, 0.714, 0.679),
		Color(0.556, 0.591, 0.625), Color(0.627, 0.65, 0.639),
	]
	var base: Color = bases[idx % bases.size()]
	var light: Color = base.lightened(0.26)
	var light2: Color = base.lightened(0.12)
	var mid: Color = base
	var dark: Color = base.darkened(0.20)
	var deep: Color = base.darkened(0.40)
	var moss: Color = Color(0.395, 0.625, 0.349)
	var moss_d: Color = Color(0.293, 0.5, 0.27)
	match idx % 5:
		0:
			# runder Findling
			_outlined_ellipse(img, int(f * 0.50), int(f * 0.62), int(f * 0.40), int(f * 0.29), mid, 3)
			_tri(img, Vector2(f * 0.34, f * 0.40), Vector2(f * 0.66, f * 0.40), Vector2(f * 0.50, f * 0.58), light)
			_tri(img, Vector2(f * 0.24, f * 0.62), Vector2(f * 0.46, f * 0.62), Vector2(f * 0.34, f * 0.84), dark)
			_rect(img, int(f * 0.60), int(f * 0.52), int(f * 0.14), int(f * 0.05), light2)
			_tri(img, Vector2(f * 0.62, f * 0.72), Vector2(f * 0.80, f * 0.78), Vector2(f * 0.68, f * 0.88), deep)
		1:
			# flacher Brocken
			_outlined_ellipse(img, int(f * 0.50), int(f * 0.70), int(f * 0.46), int(f * 0.19), mid, 3)
			_rect(img, int(f * 0.22), int(f * 0.62), int(f * 0.30), int(f * 0.04), light)
			_rect(img, int(f * 0.56), int(f * 0.66), int(f * 0.22), int(f * 0.04), light2)
			_tri(img, Vector2(f * 0.30, f * 0.74), Vector2(f * 0.54, f * 0.74), Vector2(f * 0.42, f * 0.88), dark)
		2:
			# hoher Fels (Umriss + Fuellung, keine freie Dreiecksform - die
			# wirkte im Spiel wie ein heller Kegel)
			_outlined_ellipse(img, int(f * 0.50), int(f * 0.70), int(f * 0.30), int(f * 0.13), deep, 2)
			_outlined_ellipse(img, int(f * 0.50), int(f * 0.56), int(f * 0.34), int(f * 0.26), mid, 3)
			_outlined_ellipse(img, int(f * 0.50), int(f * 0.40), int(f * 0.24), int(f * 0.16), mid, 3)
			_ellipse(img, int(f * 0.42), int(f * 0.34), int(f * 0.10), int(f * 0.05), light, true)
			_ellipse(img, int(f * 0.60), int(f * 0.52), int(f * 0.08), int(f * 0.04), light2, true)
			_rect(img, int(f * 0.30), int(f * 0.62), int(f * 0.16), int(f * 0.04), dark)
			_thick_line(img, Vector2(f * 0.50, f * 0.34), Vector2(f * 0.50, f * 0.70), 1.0, deep)
		3:
			# gespalten (zwei Huegel)
			_outlined_ellipse(img, int(f * 0.38), int(f * 0.64), int(f * 0.28), int(f * 0.24), mid, 3)
			_outlined_ellipse(img, int(f * 0.66), int(f * 0.70), int(f * 0.24), int(f * 0.18), base.darkened(0.10), 3)
			_tri(img, Vector2(f * 0.30, f * 0.46), Vector2(f * 0.46, f * 0.48), Vector2(f * 0.38, f * 0.62), light)
			_rect(img, int(f * 0.30), int(f * 0.72), int(f * 0.24), int(f * 0.04), dark)
			_thick_line(img, Vector2(f * 0.54, f * 0.56), Vector2(f * 0.50, f * 0.80), 2.0, deep)
		4:
			# eckiger Block
			_outlined_ellipse(img, int(f * 0.50), int(f * 0.66), int(f * 0.36), int(f * 0.24), mid, 3)
			_tri(img, Vector2(f * 0.30, f * 0.56), Vector2(f * 0.70, f * 0.56), Vector2(f * 0.58, f * 0.42), light)
			_rect(img, int(f * 0.26), int(f * 0.66), int(f * 0.48), int(f * 0.05), dark)
			_rect(img, int(f * 0.42), int(f * 0.46), int(f * 0.16), int(f * 0.22), light2)
			_tri(img, Vector2(f * 0.62, f * 0.72), Vector2(f * 0.82, f * 0.74), Vector2(f * 0.70, f * 0.86), deep)
	# Moos/Gras an der Unterseite (bei jedem Varianten-Typ)
	var mx: int = int(f * 0.22)
	while mx < int(f * 0.78):
		var h: int = 2 + int(abs(sin(float(mx) * 0.7)) * 4.0)
		_rect(img, mx, int(f * 0.86) - h, 2, h, moss if (mx / 2) % 2 == 0 else moss_d)
		mx += 2
	_disc(img, int(f * 0.30), int(f * 0.82), int(f * 0.05), moss, true)
	_disc(img, int(f * 0.68), int(f * 0.84), int(f * 0.04), moss_d, true)
	# v1.73 (A4): gemalter Schatten NUR mit PAINTED_SHADOW (Beleg Vorher-Stand)
	if PAINTED_SHADOW:
		_ellipse(img, int(f * 0.50), int(f * 0.90), int(f * 0.40), int(f * 0.08), SHADOW, true)
	_aa = false
	print("[ART][STEIN] variante=%d basis=(%.2f,%.2f,%.2f) toene=5 moss=true" % [
		idx % 5, base.r, base.g, base.b])
	return ImageTexture.create_from_image(img)



static func _make_tree_winter() -> ImageTexture:
	# v1.75: Kahler Winterbaum. Gleiche Leinwand (64x64) und gleicher Fuss wie
	# _make_tree, damit der Texturtausch im Winter Scale/Position NICHT anfasst
	# (der alte Fehler aus v1.72: neuer Baum -> kleinerer Baum).
	# Massiver gezeichnet als der erste Versuch: der wirkte auf Spielfeldgroesse
	# wie ein Strauch, nicht wie ein Baum.
	_aa = true
	var img = _new_img(64, 64)
	var rinde := Color(0.44, 0.32, 0.24)
	var rinde_d := Color(0.26, 0.18, 0.13)
	var rinde_l := Color(0.60, 0.47, 0.36)
	var schnee := Color(0.96, 0.98, 1.00)
	# Stamm (9 px) mit Wurzelansatz
	_rect(img, 27, 30, 11, 28, OUTLINE)
	_rect(img, 28, 31, 9, 27, rinde)
	_rect(img, 29, 31, 3, 27, rinde_l)
	_rect(img, 34, 31, 3, 27, rinde_d)
	_tri(img, Vector2(23, 59), Vector2(32, 48), Vector2(41, 59), OUTLINE)
	_tri(img, Vector2(25, 58), Vector2(32, 50), Vector2(39, 58), rinde)
	# Hauptaeste: weit ausladend, damit die Silhouette als Baum lesbar ist
	var aeste := [
		[Vector2(30, 40), Vector2(11, 24), 4.0],
		[Vector2(34, 36), Vector2(53, 21), 4.0],
		[Vector2(30, 30), Vector2(21, 13), 3.2],
		[Vector2(34, 28), Vector2(44, 11), 3.2],
	]
	for a in aeste:
		_thick_line(img, a[0], a[1], a[2] + 2.2, OUTLINE)
	for a in aeste:
		_thick_line(img, a[0], a[1], a[2], rinde)
	# Feinzweige an den Astenden
	var zweige := [
		[Vector2(11, 24), Vector2(5, 17)], [Vector2(11, 24), Vector2(15, 15)],
		[Vector2(53, 21), Vector2(59, 15)], [Vector2(53, 21), Vector2(48, 13)],
		[Vector2(21, 13), Vector2(15, 7)], [Vector2(21, 13), Vector2(26, 6)],
		[Vector2(44, 11), Vector2(39, 5)], [Vector2(44, 11), Vector2(50, 4)],
	]
	for z in zweige:
		_thick_line(img, z[0], z[1], 3.4, OUTLINE)
	for z in zweige:
		_thick_line(img, z[0], z[1], 1.8, rinde_d)
	# Schneehauben: eine Kappe OBEN auf jedem Hauptast und den Feinzweigen
	var kappen := [
		[Vector2(30, 40), Vector2(12, 25)], [Vector2(34, 36), Vector2(52, 22)],
		[Vector2(30, 30), Vector2(22, 14)], [Vector2(34, 28), Vector2(43, 12)],
		[Vector2(11, 24), Vector2(6, 18)], [Vector2(53, 21), Vector2(58, 16)],
	]
	for k in kappen:
		var oben: Vector2 = k[0] + Vector2(0, -2.2)
		_thick_line(img, oben, k[1] + Vector2(0, -2.2), 2.2, schnee)
	# Fussschnee
	_ellipse(img, 32, 59, 17, 4, Color(0.93, 0.97, 1.0, 0.85), true)
	_aa = false
	print("[WINTER][TEX] kahler_baum neu=true px=64 fuss=59 aeste=4 zweige=8")
	return ImageTexture.create_from_image(img)



static func _make_kuerbis() -> ImageTexture:
	# v1.80 (A3): Herbst-Deko der Erde - statt Blumen liegen Kuerbisse im Gras.
	var img = _new_img(48, 48)
	var orange := Color(0.93, 0.45, 0.11)
	var orange_d := Color(0.72, 0.30, 0.06)
	var stiel := Color(0.35, 0.45, 0.20)
	if PAINTED_SHADOW:
		_ellipse(img, 24, 42, 15, 4, SHADOW, true)
	# Kuerbiskorper: drei Rippen, leicht breiter als hoch
	_ellipse(img, 24, 30, 17, 13, OUTLINE, true)
	_ellipse(img, 24, 30, 15, 11, orange, true)
	# Rippen als dunkle Boegen
	_thick_line(img, Vector2(17, 21), Vector2(14, 40), 2.0, orange_d)
	_thick_line(img, Vector2(24, 19), Vector2(24, 41), 2.0, orange_d)
	_thick_line(img, Vector2(31, 21), Vector2(34, 40), 2.0, orange_d)
	# Stiel
	_rect(img, 22, 12, 5, 8, OUTLINE)
	_rect(img, 23, 13, 3, 6, stiel)
	# Kerben (Comic-Gesicht waere zu viel - nur zwei Glanzpunkte)
	_px(img, 20, 26, Color(1.0, 0.80, 0.55))
	_px(img, 21, 27, Color(1.0, 0.80, 0.55))
	return ImageTexture.create_from_image(img)
