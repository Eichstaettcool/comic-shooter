class_name GenVoltObjekte
extends TexDraw

# v1.81: Grafik-Paket fuer die drei Karten-Interaktionen der Elektro-Welt.
# project/scripts/systems/volt_felder.gd zeichnet sie bisher als einfarbige
# Rechtecke - hier liegen sechs Comic-Texturen dafuer:
#   Kraftwerk-Generator (Aufsicht), Schaltschrank, Stromschiene (nahtlos),
#   Schienen-Abschluss, Blitzableiter, rundes Energie-Feld.
# Stil wie alle anderen gen_*-Module: _aa AUS, dicke OUTLINE, wenige harte
# Farbflaechen, kein Farbverlauf, kein Antialiasing, kein Blur.
#
# Palette 1:1 aus map_generator.gd BIOMES["volt"] (plus OUTLINE/SHADOW):
#   light (0.27,0.30,0.45)           dark    (0.17,0.19,0.30)
#   grid  (0.45,0.50,0.70,0.22)      speck_a (0.55,0.60,0.80,0.50)
#   speck_b (0.98,0.86,0.30,0.45)    plant   (0.60,0.66,0.85,0.80)
#   flower_a (1.0,0.85,0.25)         flower_b (0.55,0.90,1.0)
# Dazu zwei sparsame Energie-Akzente (Leucht-Gelb, Cyan) und ausschliesslich
# .lightened()/.darkened() abgeleitete Tonwerte fuer Licht-/Schattenkanten
# (gleiche Regel wie in gen_gebaeude.gd).
# EINZIGE bewusste Abweichung: die Statuslampe des Schaltschranks ist GRUEN -
# die Vorgabe verlangt ausdruecklich eine gruene Lampe, die Palette hat keinen
# Gruenton. Sie sitzt in einem einzigen 12-px-Kreis.

const STUHL := Color(0.27, 0.30, 0.45)              # volt light
const TIEFEN := Color(0.17, 0.19, 0.30)              # volt dark
const GITTER := Color(0.45, 0.50, 0.70, 0.22)        # volt grid
const SPECK_A := Color(0.55, 0.60, 0.80, 0.50)       # volt speck_a
const SPECK_B := Color(0.98, 0.86, 0.30, 0.45)       # volt speck_b
const PFLANZE := Color(0.60, 0.66, 0.85, 0.80)       # volt plant
const BLUME_A := Color(1.0, 0.85, 0.25)              # volt flower_a (Gelb)
const BLUME_B := Color(0.55, 0.90, 1.0)              # volt flower_b (Cyan)
const HELL := Color(0.49, 0.51, 0.62)                # light.lightened(0.30)
const HELL2 := Color(0.67, 0.685, 0.75)              # light.lightened(0.55)
const SCHATT := Color(0.12, 0.13, 0.21)              # dark.darkened(0.30)
const LEUCHT_GELB := Color(1.0, 0.96, 0.55)           # Akzent Leucht-Gelb
const LEUCHT_CYAN := Color(0.70, 0.98, 1.0)           # Akzent Cyan
const LAMPE := Color(0.35, 0.92, 0.45)               # Statuslampe Gruen
const LAMPE_HELL := Color(0.71, 0.96, 0.75)           # LAMPE.lightened(0.55)


# Halbtransparente Palette (grid/speck) UEBER schon gemalte Flaeche. _rect/_px
# wuerden das Alpha direkt in den Kanal schreiben und die Figur undurchsichtig
# machen - geblendet bleibt die Flaeche deckend und bekommt nur einen Ton.
static func _blend_rect(img: Image, x0: int, y0: int, w: int, h: int, c: Color) -> void:
	for x in range(x0, x0 + w):
		for y in range(y0, y0 + h):
			_px_blend(img, x, y, c)


static func _fleck(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	# Geblickter Punkt (Alpha-Funk/Spark ohne Loch in der Figur)
	for x in range(int(floor(cx - r)) - 1, int(ceil(cx + r)) + 2):
		for y in range(int(floor(cy - r)) - 1, int(ceil(cy + r)) + 2):
			if Vector2(float(x) - cx, float(y) - cy).length() <= r:
				_px_blend(img, x, y, c)


static func _poly_fill(img: Image, pts: Array, c: Color,
		clip: Rect2 = Rect2(-4096, -4096, 8192, 8192)) -> void:
	# Even-odd-Fuellung fuer konkave Polygone (Blitz). _flaeche()/_tri() sind
	# nur fuer konvexe Vierecke gueltig und wuerden den Blitz zerfaechern.
	var n: int = pts.size()
	if n < 3:
		return
	var oben: float = (pts[0] as Vector2).y
	var unten: float = oben
	for i in range(n):
		var p: Vector2 = pts[i]
		oben = minf(oben, p.y)
		unten = maxf(unten, p.y)
	var y_a: int = maxi(int(ceil(oben)), int(clip.position.y))
	var y_b: int = mini(int(floor(unten)), int(clip.position.y + clip.size.y) - 1)
	for y in range(y_a, y_b + 1):
		var fy: float = float(y)
		var xs: Array = []
		for i in range(n):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % n]
			if (a.y <= fy and b.y > fy) or (b.y <= fy and a.y > fy):
				var t: float = (fy - a.y) / (b.y - a.y)
				xs.append(a.x + t * (b.x - a.x))
		xs.sort()
		var k: int = 0
		while k + 1 < xs.size():
			var xa: int = maxi(int(ceil(float(xs[k]))), int(clip.position.x))
			var xb: int = mini(int(floor(float(xs[k + 1]))),
				int(clip.position.x + clip.size.x) - 1)
			for x in range(xa, xb + 1):
				_px(img, x, y, c)
			k += 2


static func _poly_kontur(img: Image, pts: Array, r: float, c: Color) -> void:
	# Kontur als dicke Disc-Kette. VOR der Fuellung aufrufen - dann bleibt der
	# aussen liegende Teil des Strichs als Kontur stehen.
	for i in range(pts.size()):
		_thick_line(img, pts[i], pts[(i + 1) % pts.size()], r, c)


static func _warnband(img: Image, x: int, y: int, w: int, h: int, schritt: int) -> void:
	# Warnstreifen: gelbe Grundflaeche + dunkle Schraegbalken, auf die innere
	# Flaeche begrenzt. Danach der Rahmen frisch aufgesetzt.
	_rect(img, x, y, w, h, BLUME_A)
	var s := h - 4
	var dx := x - h
	while dx < x + w:
		var p := [
			Vector2(dx, y), Vector2(dx + schritt * 0.5, y),
			Vector2(dx + schritt * 0.5 - s, y + h), Vector2(dx - s, y + h),
		]
		_poly_fill(img, p, TIEFEN, Rect2(x + 2, y + 2, w - 4, h - 4))
		dx += schritt
	_rect(img, x, y, w, 2, OUTLINE)
	_rect(img, x, y + h - 2, w, 2, OUTLINE)
	_rect(img, x, y, 2, h, OUTLINE)
	_rect(img, x + w - 2, y, 2, h, OUTLINE)


static func _spule(img: Image, cx: float, cy: float, r: float) -> void:
	# Leuchtspule von oben: dicke Kontur, gelber Wickelring, dunkle Nuten,
	# dunkler Kern, heller Energiekern - harter Wechsel, kein Verlauf.
	_outlined_disc(img, cx, cy, r, BLUME_A, 3)
	for i in range(6):
		var a: float = TAU * float(i) / 6.0
		_disc(img, cx + cos(a) * (r - 3.2), cy + sin(a) * (r - 3.2), 1.9, TIEFEN)
	_disc(img, cx, cy, r * 0.42, TIEFEN)
	_disc(img, cx, cy, r * 0.28, LEUCHT_GELB)


static func _make_generator() -> ImageTexture:
	# Kraftwerk-Block von oben, 128x128. Der Kopf legt die Textur auf einen
	# 52x68-Kasten: Gehaeuse deshalb zentriert (x 22..106, y 18..110) und mit
	# Rand, nicht bis an die Canvas-Kante.
	# Motiv: Stahlgehaeuse, vier Ecken-Winkelpuffer, zwei leuchtende Spulen,
	# Lueftungsschlitze, Warnstreifen an der Oberkante, Kabelabgang rechts.
	_aa = false
	var img := _new_img(128, 128)
	if PAINTED_SHADOW:
		_ellipse(img, 64, 114, 44, 9, SHADOW, true)
	# Gehaeuse
	_rect(img, 22, 18, 84, 92, OUTLINE)
	_rect(img, 26, 22, 76, 84, STUHL)
	_rect(img, 26, 22, 76, 5, HELL)                 # Lichtkante oben
	_rect(img, 26, 22, 5, 84, HELL)                 # Lichtkante links
	_rect(img, 26, 101, 76, 5, SCHATT)              # Schattenkante unten
	_rect(img, 97, 22, 5, 84, SCHATT)               # Schattenkante rechts
	# Plattenfugen (geblendet, damit die Flaeche deckend bleibt)
	_blend_rect(img, 31, 38, 66, 1, GITTER)
	_blend_rect(img, 31, 88, 66, 1, GITTER)
	# vier Ecken-Winkelpuffer mit Niete
	for eck in [Vector2(26, 22), Vector2(88, 22), Vector2(26, 92), Vector2(88, 92)]:
		_rect(img, int(eck.x), int(eck.y), 14, 14, OUTLINE)
		_rect(img, int(eck.x) + 2, int(eck.y) + 2, 10, 10, TIEFEN)
		_disc(img, eck.x + 7.0, eck.y + 7.0, 2.6, HELL2)
	# Warnstreifen an der Oberkante (zwischen den oberen Eckenwinkeln)
	_warnband(img, 40, 24, 48, 12, 10)
	# Innenraum mit den zwei Spulen
	_rect(img, 32, 42, 64, 38, OUTLINE)
	_rect(img, 35, 45, 58, 32, TIEFEN)
	_spule(img, 51.0, 59.0, 10.0)
	_spule(img, 77.0, 59.0, 10.0)
	# Lueftungsschlitze unter dem Innenraum
	for vy in [82, 89, 96]:
		_rect(img, 44, vy, 40, 4, OUTLINE)
		_rect(img, 46, vy + 1, 36, 2, SCHATT)
	# Kabelabgang rechts
	_thick_line(img, Vector2(98, 60), Vector2(112, 60), 5.0, OUTLINE)
	_thick_line(img, Vector2(98, 60), Vector2(112, 60), 2.5, TIEFEN)
	_outlined_disc(img, 114, 60, 3.5, HELL2, 2)
	_disc(img, 114, 60, 1.5, BLUME_A)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_schaltschrank() -> ImageTexture:
	# Schaltschrank von oben, 96x96, breites Gehaeuse. Motiv: grosser Hebel im
	# Schlitz mit ZWEI erkennbaren Stellungen (Knopf links, leere Buchse
	# rechts, gelber Stellungsstrich ueber jedem Feld), gruene Statuslampe
	# oben rechts, Warnschild rechts unten, zwei Knebel unter dem Hebel.
	_aa = false
	var img := _new_img(96, 96)
	if PAINTED_SHADOW:
		_ellipse(img, 48, 90, 40, 8, SHADOW, true)
	# Gehaeuse
	_rect(img, 6, 10, 84, 76, OUTLINE)
	_rect(img, 10, 14, 76, 68, STUHL)
	_rect(img, 10, 14, 76, 4, HELL)
	_rect(img, 10, 14, 4, 68, HELL)
	_rect(img, 10, 78, 76, 4, SCHATT)
	_rect(img, 82, 14, 4, 68, SCHATT)
	_blend_rect(img, 14, 22, 68, 1, GITTER)
	# Bedienpanel (dunkle Flaeche links)
	_rect(img, 14, 26, 46, 52, OUTLINE)
	_rect(img, 17, 29, 40, 46, TIEFEN)
	# Stellungsstriche ueber dem Hebelschlitz
	_rect(img, 26, 36, 5, 4, BLUME_A)
	_rect(img, 45, 36, 5, 4, BLUME_A)
	# Hebelschlitz: Stellung I (Knopf) und Stellung II (leere Buchse)
	_rect(img, 22, 44, 32, 14, OUTLINE)
	_rect(img, 24, 46, 28, 10, SCHATT)
	_outlined_disc(img, 31, 51, 5, HELL2, 2)
	_disc(img, 31, 51, 2.0, BLUME_A)
	_ring(img, 47, 51, 5, 2.0, OUTLINE)
	# zwei Knebel unter dem Hebel
	for kx in [27, 47]:
		_outlined_disc(img, float(kx), 67.0, 4.0, STUHL, 2)
		_disc(img, float(kx), 66.0, 1.5, HELL2)
	# Statuslampe (gruen) oben rechts
	_outlined_disc(img, 71, 34, 6, LAMPE, 2)
	_disc(img, 71, 34, 2.5, LAMPE_HELL)
	# Warnschild rechts unten: gelbes Dreieck mit Ausrufezeichen
	var schild := [Vector2(62, 76), Vector2(80, 76), Vector2(71, 55)]
	_poly_kontur(img, schild, 2.5, OUTLINE)
	_poly_fill(img, schild, BLUME_A)
	_thick_line(img, Vector2(71, 62), Vector2(71, 69), 2.0, OUTLINE)
	_disc(img, 71.0, 72.5, 1.6, OUTLINE)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _schiene_basis(img: Image, breite: int) -> void:
	# Gemeinsamer Aufbau von Segment und Abschluss: alle Baender laufen volle
	# Breite (bündig), Nieten/Energiepunkte nie am Rand - dadurch kachelbar.
	_rect(img, 0, 0, 64, 3, OUTLINE)
	_rect(img, 0, 29, 64, 3, OUTLINE)
	_rect(img, 0, 3, 64, 26, STUHL)
	_rect(img, 0, 3, 64, 3, HELL)
	_rect(img, 0, 26, 64, 3, SCHATT)
	_blend_rect(img, 0, 16, 64, 1, GITTER)
	# zwei Stromleiter: dunkles Band mit gelbem Kern
	_rect(img, 0, 7, breite, 7, OUTLINE)
	_rect(img, 0, 9, breite, 3, BLUME_A)
	_rect(img, 0, 18, breite, 7, OUTLINE)
	_rect(img, 0, 20, breite, 3, BLUME_A)


static func _energiepunkte(img: Image, xs: Array) -> void:
	for ix in xs:
		_disc(img, float(ix), 10.5, 2.6, BLUME_A)
		_disc(img, float(ix), 10.5, 1.5, LEUCHT_GELB)
		_disc(img, float(ix), 21.5, 2.6, BLUME_A)
		_disc(img, float(ix), 21.5, 1.5, LEUCHT_GELB)


static func _make_schiene_segment() -> ImageTexture:
	# Stromschiene, 64x32, NAHTLOS: alles querverlaufende ist randbündig,
	# Isolatoren bei x=16/48, Energiepunkte bei x=8/24/40/56 - die Perioden
	# (32 und 16) teilen 64, kein Element sitzt auf x=0 oder x=63.
	_aa = false
	var img := _new_img(64, 32)
	_schiene_basis(img, 64)
	# Isolatoren ueber beiden Leitern
	for ix in [16, 48]:
		_rect(img, ix - 4, 5, 8, 22, OUTLINE)
		_rect(img, ix - 2, 7, 4, 18, HELL2)
		_rect(img, ix - 2, 11, 4, 2, SCHATT)
		_rect(img, ix - 2, 19, 4, 2, SCHATT)
	# gelbe Energiepunkte auf beiden Leitern
	_energiepunkte(img, [8, 24, 40, 56])
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_schiene_ende() -> ImageTexture:
	# Abschlussstueck, 64x32: links identische Baenderhoehe wie das Segment
	# (nahtlos anschliessbar), rechts Endplatte mit Bolzen und Cyan-Funken.
	_aa = false
	var img := _new_img(64, 32)
	_schiene_basis(img, 44)
	_energiepunkte(img, [8, 24, 38])
	# Endplatte
	_rect(img, 42, 1, 16, 30, OUTLINE)
	_rect(img, 45, 4, 10, 24, STUHL)
	_rect(img, 45, 4, 10, 3, HELL)
	_rect(img, 45, 4, 3, 24, HELL)
	_rect(img, 45, 25, 10, 3, SCHATT)
	_rect(img, 52, 4, 3, 24, SCHATT)
	_disc(img, 50.0, 10.0, 2.0, TIEFEN)
	_disc(img, 50.0, 22.0, 2.0, TIEFEN)
	# Funke am Ende: Zacken aus Cyan mit dunkler Kontur
	var funke := [Vector2(56, 6), Vector2(61, 11), Vector2(55, 16),
		Vector2(61, 21), Vector2(57, 26)]
	for i in range(funke.size() - 1):
		_thick_line(img, funke[i], funke[i + 1], 2.4, OUTLINE)
	for i in range(funke.size() - 1):
		_thick_line(img, funke[i], funke[i + 1], 1.2, LEUCHT_CYAN)
	_disc(img, 62.0, 8.0, 1.2, LEUCHT_CYAN)
	_disc(img, 62.0, 25.0, 1.2, LEUCHT_CYAN)
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_blitzableiter() -> ImageTexture:
	# Blitzableiter, 64x96: Fussplatte, hoher Metallstab, zwei Querstreben,
	# Spitze in Cyan. Aufsicht/Schruegblick wie die anderen Volt-Props.
	_aa = false
	var img := _new_img(64, 96)
	if PAINTED_SHADOW:
		_ellipse(img, 34, 92, 26, 7, SHADOW, true)
	# Fussplatte (zuerst, der Stab faellt darauf)
	_outlined_ellipse(img, 32, 80, 21, 9, STUHL, 3)
	_ellipse(img, 32, 82, 13, 4, SCHATT)
	_disc(img, 15.0, 80.0, 2.5, TIEFEN)
	_disc(img, 49.0, 80.0, 2.5, TIEFEN)
	# Metallstab
	_rect(img, 26, 22, 12, 56, OUTLINE)
	_rect(img, 29, 25, 6, 50, STUHL)
	_rect(img, 29, 25, 2, 50, HELL)
	_rect(img, 33, 25, 2, 50, SCHATT)
	# zwei Querstreben
	for by in [38, 56]:
		_rect(img, 12, by, 40, 9, OUTLINE)
		_rect(img, 15, by + 3, 34, 4, STUHL)
		_rect(img, 15, by + 3, 34, 1, HELL)
		_rect(img, 15, by + 6, 34, 1, SCHATT)
	# Spitze (Cyan) mit dunkler Kontur
	var spitze := [Vector2(32, 6), Vector2(42, 28), Vector2(22, 28)]
	_poly_kontur(img, spitze, 2.5, OUTLINE)
	_poly_fill(img, spitze, BLUME_B)
	var kern := [Vector2(32, 11), Vector2(38, 25), Vector2(26, 25)]
	_poly_fill(img, kern, LEUCHT_CYAN)
	# Muffe zwischen Spitze und Stab
	_rect(img, 24, 26, 16, 5, OUTLINE)
	_rect(img, 26, 28, 12, 2, HELL2)
	# sparsame Funken an der Spitze
	_fleck(img, 41.0, 15.0, 1.6, SPECK_B)
	_fleck(img, 23.0, 17.0, 1.4, Color(0.70, 0.98, 1.0, 0.75))
	_aa = false
	return ImageTexture.create_from_image(img)


static func _make_energie_feld() -> ImageTexture:
	# Rundes Energie-Feld fuer die scharfe Schiene, 128x128: konzentrische
	# Ringe mit HART gestufter Alpha (kein Verlauf), nach aussen ausblendend,
	# in der Mitte ein Blitz. Der Grund bleibt durchsichtiger Boden.
	_aa = false
	var img := _new_img(128, 128)
	var cx := 64.0
	var cy := 64.0
	_ring(img, cx, cy, 60.0, 7.0, Color(1.0, 0.85, 0.25, 0.12))
	_ring(img, cx, cy, 50.0, 6.0, Color(1.0, 0.85, 0.25, 0.20))
	_ring(img, cx, cy, 40.0, 6.0, Color(0.98, 0.86, 0.30, 0.30))
	_ring(img, cx, cy, 31.0, 5.0, Color(1.0, 0.85, 0.25, 0.42))
	_ring(img, cx, cy, 23.0, 4.0, Color(1.0, 0.92, 0.40, 0.55))
	_disc(img, cx, cy, 19.0, Color(0.98, 0.86, 0.30, 0.35))
	# acht Energiestriche zwischen den Ringen (harte Formen, keine Weichzeichnung)
	for i in range(8):
		var a: float = TAU * float(i) / 8.0 + 0.39
		_thick_line(img,
			Vector2(cx + cos(a) * 44.0, cy + sin(a) * 44.0),
			Vector2(cx + cos(a) * 50.0, cy + sin(a) * 50.0),
			2.0, Color(1.0, 0.85, 0.25, 0.40))
	# Blitz in der Mitte: Kontur zuerst, dann Fuellung (deckt die Innenhaelfte
	# des Strichs) - dadurch 3 px dicke dunkle Comic-Kontur
	var blitz := [Vector2(68, 34), Vector2(49, 66), Vector2(59, 66),
		Vector2(52, 96), Vector2(79, 61), Vector2(67, 61), Vector2(75, 34)]
	_poly_kontur(img, blitz, 3.0, Color(0.08, 0.08, 0.1, 0.85))
	_poly_fill(img, blitz, Color(1.0, 0.96, 0.55, 0.92))
	# Cyan-Streifen im oberen Schenkel (zwei Tonwerte statt Verlauf)
	_thick_line(img, Vector2(70, 40), Vector2(60, 62), 2.0,
		Color(0.70, 0.98, 1.0, 0.90))
	# zwei sparsame Funken neben dem Blitz
	_fleck(img, 44.0, 46.0, 2.0, Color(0.70, 0.98, 1.0, 0.70))
	_fleck(img, 86.0, 82.0, 2.0, Color(1.0, 0.96, 0.55, 0.70))
	_aa = false
	return ImageTexture.create_from_image(img)


static func alle() -> Dictionary:
	# Schluessel wie in der Vorgabe - der Kopf (gen_registry/volt_felder)
	# verdrahtet sie.
	return {
		"volt_generator": _make_generator(),
		"volt_schaltschrank": _make_schaltschrank(),
		"volt_schiene": _make_schiene_segment(),
		"volt_schiene_ende": _make_schiene_ende(),
		"volt_blitzableiter": _make_blitzableiter(),
		"volt_energie_feld": _make_energie_feld(),
	}
