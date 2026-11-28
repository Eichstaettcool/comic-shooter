class_name GenGebaeude
extends TexDraw

# v1.82 (B): Die drei Mars-Haeuser werden jetzt aus der RECHTECK-TABELLE in
# scripts/systems/orte.gd gezeichnet - Dach und Wand GETRENNT, 1:1 bei
# 160x160 px (kein Strecken mehr, kein 128er-Upscaling).
#
#   geb_<id>_dach -> nur die Dachflaechen (Silhouette des Hauses).
#                    Wird beim Betreten transparent.
#   geb_<id>_wand -> nur der Wandring (Silhouette minus Innenraum, Tuer
#                    ausgeschnitten). Bleibt immer sichtbar.
#
# Die Masken kommen aus derselben Quelle wie Kollision, Boden und Tuer
# (Orte.form_daten) - dadurch kann die Grafik nicht von der Kollision
# abweichen. Das Pruefwerkzeug scripts/tools/haus_form_check.gd misst genau
# das (symmetrische Differenz Zeichenmaske/Kollisionsmaske).
#
# Palette 1:1 aus gen_world.gd (KEINE neuen Fantasiefarben):
#   Rostrot (0.66,0.32,0.24), Sand (0.82,0.48,0.35), Kraterton (0.46,0.19,0.15),
#   Tiefton (0.30,0.12,0.10), Wand (0.62,0.30,0.22), Stahl (0.539,0.585,0.7),
#   Stahl dunkel (0.287,0.322,0.425), Warnrot (1.0,0.402,0.356),
#   Orange (1.0,0.494,0.218), Fenstergelb (1.0,0.835,0.274)
# Abgeleitete Tonwerte sind ausschliesslich .lightened()/.darkened().
# _aa bleibt AUS: dicke Konturen, harte Farbflaechen, kein Antialiasing.

const ORTE := preload("res://scripts/systems/orte.gd")
const PX := 160

# 5x7-Pixelfont, nur die Buchstaben der drei Ortsnamen (plus Bindestrich).
const FONT := {
	"A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
	"C": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
	"D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
	"E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
	"G": ["01111", "10000", "10000", "10111", "10001", "10001", "01111"],
	"I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
	"K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
	"L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
	"M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
	"N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
	"O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
	"R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
	"S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
	"T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
	"V": ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
	"W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
	"-": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
}


static func _schrift_breite(text: String) -> int:
	# 5 px Glyph + 1 px Abstand pro Zeichen, letzter Abstand fehlt
	return 6 * text.length() - 1


static func _schrift(img: Image, x: int, y: int, text: String, col: Color) -> int:
	var cx: int = x
	for i in range(text.length()):
		var ch: String = text.substr(i, 1)
		if ch == " ":
			cx += 6
			continue
		var glyph: Variant = FONT.get(ch, FONT["-"])
		for r in range(7):
			var zeile: String = glyph[r]
			for c in range(5):
				if zeile.substr(c, 1) == "1":
					_px(img, cx + c, y + r, col)
		cx += 6
	return cx - x - 1


static func _schild(img: Image, x: int, y: int, w: int, h: int, zeilen: Array) -> void:
	# Namensschild: dunkle Platte mit dicker Kontur, Text in Fenstergelb
	_rect(img, x, y, w, h, OUTLINE)
	_rect(img, x + 2, y + 2, w - 4, h - 4, Color(0.30, 0.12, 0.10))
	_rect(img, x + 2, y + 2, w - 4, 2, Color(0.46, 0.19, 0.15))
	var n: int = zeilen.size()
	var gesamt: int = n * 7 + (n - 1) * 3
	var y0: int = y + (h - gesamt) / 2
	for i in range(n):
		var t: String = str(zeilen[i])
		var tx: int = x + (w - _schrift_breite(t)) / 2
		_schrift(img, tx, y0 + i * 10, t, Color(1.0, 0.89, 0.356))


# ---------------------------------------------------------------------
# Masken-Hilfen (Masken kommen aus orte.gd - eine Quelle fuer alles)
# ---------------------------------------------------------------------

static func _mask_hat(mask: PackedByteArray, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= PX or y >= PX:
		return false
	return mask[y * PX + x] == 1


static func _dach_basis(img: Image, sil: PackedByteArray, base: Color) -> void:
	# Grundflaeche des Daches: ueberall die Silhouette mit der Hausfarbe,
	# Lichtkante oben/links, Schattenkante unten/rechts (Licht von oben links).
	for y in range(PX):
		for x in range(PX):
			if not _mask_hat(sil, x, y):
				continue
			var hell := (not _mask_hat(sil, x, y - 1)) or (not _mask_hat(sil, x - 1, y))
			var dunkel := (not _mask_hat(sil, x, y + 1)) or (not _mask_hat(sil, x + 1, y))
			var c := base
			if hell and not dunkel:
				c = base.lightened(0.26)
			elif dunkel and not hell:
				c = base.darkened(0.30)
			elif hell and dunkel:
				c = base.lightened(0.10)
			img.set_pixel(x, y, c)


static func _clip_an_silhouette(img: Image, sil: PackedByteArray) -> void:
	# Alles ausserhalb der Silhouette transparent machen - die Textur ist damit
	# exakt der Fussabdruck des Hauses (kein Ueberhang der Grafik).
	for y in range(PX):
		for x in range(PX):
			if not _mask_hat(sil, x, y):
				img.set_pixel(x, y, Color(0, 0, 0, 0))


# ---------------------------------------------------------------------
# DACH-Motive (je Haus, passend zu den Rechtecken der Form-Tabelle)
# ---------------------------------------------------------------------

static func _motiv_sondenstation(img: Image) -> void:
	# HOCH und SCHMAL: stahlblaues Dach, Parabolschuessel oben im Turm,
	# Warnband auf dem Annex, Namensplakette auf dem Hauptblock.
	var stahl := Color(0.539, 0.585, 0.7)
	var stahl_h := stahl.lightened(0.30)
	var stahl_d := Color(0.287, 0.322, 0.425)
	var warn := Color(1.0, 0.402, 0.356)
	var gelb := Color(1.0, 0.835, 0.274)
	# Parabolschuessel (Aufsicht = Kreis) im oberen Turm
	_outlined_ellipse(img, 48, 32, 15, 13, stahl_h, 3)
	_ellipse(img, 48, 33, 11, 9, stahl)
	_ellipse(img, 51, 36, 7, 5, stahl_d)
	_disc(img, 48, 32, 4, OUTLINE)
	_disc(img, 48, 32, 2, gelb)
	# Warnband auf dem Annex (Innenraum des Annes: x88..119, y24..55)
	_rect(img, 88, 26, 32, 12, OUTLINE)
	_rect(img, 90, 28, 28, 8, warn)
	_rect(img, 90, 31, 28, 2, gelb)
	# Antennenmast auf dem Annex
	_rect(img, 112, 40, 3, 14, OUTLINE)
	_rect(img, 113, 41, 1, 12, stahl_h)
	# Namensplakette flach auf dem Hauptblock
	_schild(img, 27, 60, 42, 24, ["SONDEN", "STATION"])
	# Tuersturz-Markierung am Vorbau (Innenraum: x8..87, y120..135)
	for i in range(4):
		_rect(img, 30 + i * 8, 122, 4, 10, OUTLINE)
		_rect(img, 31 + i * 8, 123, 2, 8, gelb)


static func _motiv_rover_wrack(img: Image) -> void:
	# LANGE HALLE mit DACHBRUCH (Hof bei x48..80, y32..64): orange, zwei
	# Warnstreifen im unteren Hallenteil, Werkstatt-Tor als Stahlband,
	# Namensplakette auf dem linken Turm, Lueftung im Seitenfluegel.
	var orange := Color(1.0, 0.494, 0.218)
	var gelb := Color(1.0, 0.835, 0.274)
	var warn := Color(1.0, 0.402, 0.356)
	var stahl := Color(0.539, 0.585, 0.7)
	var stahl_d := Color(0.287, 0.322, 0.425)
	# zwei Warnstreifen quer im unteren Hallenteil (Innenraum x40..87, y72..87)
	for off in [0, 6]:
		var y: int = 74 + int(off)
		_rect(img, 42, y, 44, 4, OUTLINE)
		_rect(img, 43, y + 1, 42, 2, warn)
	# Werkstatt-Tor als Stahlband am rechten Turm (Innenraum x88..119, y40..87)
	_rect(img, 92, 46, 24, 36, OUTLINE)
	_rect(img, 94, 48, 20, 32, stahl)
	for yy in range(50, 78, 6):
		_thick_line(img, Vector2(95, yy), Vector2(112, yy), 1.2, stahl_d)
	_rect(img, 94, 76, 20, 3, OUTLINE)
	_rect(img, 95, 77, 18, 1, gelb)
	# Namensplakette auf dem linken Turm (Innenraum x8..39, y40..87)
	_schild(img, 8, 44, 32, 24, ["ROVER", "WRACK"])
	# Lueftung im Seitenfluegel (Innenraum x120..151, y8..23)
	_rect(img, 122, 10, 26, 12, OUTLINE)
	_rect(img, 124, 12, 22, 8, stahl_d)
	for xx in range(126, 146, 5):
		_rect(img, xx, 12, 2, 8, stahl)
	# Schraubenecken am linken Turm
	_disc(img, 14, 44, 2, OUTLINE)
	_disc(img, 34, 82, 2, OUTLINE)


static func _motiv_mars_lager(img: Image) -> void:
	# L-FORM: rostrotes Flachdach, Kuppel im senkrechten Schenkel, Turm-Kuppel,
	# Dock-Streifen, Namensplakette auf dem waagerechten Schenkel.
	var rostrot := Color(0.66, 0.32, 0.24)
	var warn := Color(1.0, 0.402, 0.356)
	var warn_h := warn.lightened(0.28)
	var dunkel := Color(0.46, 0.19, 0.15)
	var gelb := Color(1.0, 0.835, 0.274)
	var stahl := Color(0.539, 0.585, 0.7)
	# Kuppel im senkrechten Schenkel (Innenraum x8..39, y8..39)
	_outlined_ellipse(img, 24, 24, 15, 14, warn, 4)
	_ellipse(img, 27, 27, 11, 10, rostrot)
	_ellipse(img, 18, 18, 6, 4, warn_h)
	# Zeltnahte vom Kuppelgipfel
	_thick_line(img, Vector2(24, 24), Vector2(24, 38), 1.4, dunkel)
	_thick_line(img, Vector2(24, 24), Vector2(38, 24), 1.4, dunkel)
	# Turm-Kuppel (Innenraum x104..135, y8..87)
	_outlined_ellipse(img, 120, 26, 14, 12, warn, 3)
	_ellipse(img, 120, 27, 10, 8, rostrot)
	_disc(img, 120, 26, 3, gelb)
	# Turm-Flagge
	_rect(img, 104, 52, 3, 30, OUTLINE)
	_rect(img, 105, 53, 1, 28, stahl)
	_tri(img, Vector2(107, 54), Vector2(126, 60), Vector2(107, 66), OUTLINE)
	_tri(img, Vector2(108, 56), Vector2(123, 60), Vector2(108, 64), gelb)
	# Dock-Streifen (Innenraum x136..151, y56..87)
	_rect(img, 136, 58, 16, 28, OUTLINE)
	_rect(img, 138, 60, 12, 24, stahl)
	for yy in range(62, 84, 6):
		_rect(img, 138, yy, 12, 2, dunkel)
	# Namensplakette auf dem waagerechten Schenkel (Innenraum x40..103, y56..103)
	_schild(img, 68, 66, 33, 24, ["MARS-", "LAGER"])
	# Warnmarkierung neben der Plakette
	_rect(img, 46, 66, 14, 12, OUTLINE)
	_rect(img, 48, 68, 10, 8, warn)
	_rect(img, 48, 71, 10, 2, gelb)


# ---------------------------------------------------------------------
# DACH: nur die Dachflaechen (Silhouette des Hauses)
# ---------------------------------------------------------------------

static func _motiv_umspannwerk(img: Image) -> void:
	# Schaltfeld: Porzellan-Isolatoren in einer Reihe, drei gelbe Sammelschienen,
	# Warnplatte am Anbau, Namensschild auf der Halle.
	var stahl := Color(0.52, 0.58, 0.72)
	var stahl_h := stahl.lightened(0.28)
	var gelb := Color(1.0, 0.84, 0.27)
	var warn := Color(1.0, 0.40, 0.34)
	for i in range(4):
		var ix: int = 22 + i * 22
		_disc(img, ix, 54, 6, OUTLINE)
		_disc(img, ix, 53, 4, stahl_h)
		_disc(img, ix, 53, 2, gelb)
	# drei Sammelschienen
	for j in range(3):
		_rect(img, 14, 72 + j * 10, 88, 4, gelb)
		_rect(img, 14, 72 + j * 10, 88, 1, OUTLINE)
	# Warnplatte am Anbau (x112..160, y48..112)
	_rect(img, 118, 58, 34, 14, OUTLINE)
	_rect(img, 120, 60, 30, 10, warn)
	_rect(img, 126, 64, 18, 3, gelb)
	_schild(img, 18, 96, 58, 22, ["UMSPANN", "WERK"])


static func _motiv_relaisstation(img: Image) -> void:
	# Richtfunk: Parabolschuessel auf dem Turm, zwei Warnleuchten am Sockel,
	# gelbes Sperrband vor der Tuer.
	var stahl := Color(0.50, 0.56, 0.70)
	var stahl_h := stahl.lightened(0.30)
	var stahl_d := Color(0.24, 0.28, 0.38)
	var gelb := Color(1.0, 0.84, 0.27)
	var rot := Color(1.0, 0.30, 0.28)
	_outlined_ellipse(img, 80, 40, 17, 13, stahl_h, 3)
	_ellipse(img, 80, 41, 13, 9, stahl)
	_ellipse(img, 84, 44, 7, 5, stahl_d)
	_disc(img, 80, 40, 4, OUTLINE)
	_disc(img, 80, 40, 2, gelb)
	# Mast vom Turm zum Sockel
	_rect(img, 77, 56, 6, 44, OUTLINE)
	_rect(img, 78, 57, 2, 42, stahl_h)
	# zwei Warnleuchten
	_disc(img, 34, 132, 5, OUTLINE)
	_disc(img, 34, 132, 3, rot)
	_disc(img, 126, 132, 5, OUTLINE)
	_disc(img, 126, 132, 3, rot)
	# Sperrband
	_rect(img, 44, 118, 72, 8, OUTLINE)
	for k in range(6):
		_rect(img, 46 + k * 12, 119, 6, 6, gelb)


static func _motiv_werkstatt(img: Image) -> void:
	# Werkstatt: Kranausleger am rechten Block, Werkbank in der Halle,
	# Werkzeugkiste, gelbe Warnkante vor der Tuer.
	var stahl := Color(0.55, 0.50, 0.42)
	var gelb := Color(1.0, 0.84, 0.27)
	var rost := Color(0.55, 0.30, 0.18)
	# Kran: Mast + Ausleger
	_rect(img, 106, 40, 6, 48, OUTLINE)
	_rect(img, 107, 41, 2, 46, stahl)
	_rect(img, 86, 40, 26, 5, OUTLINE)
	_rect(img, 87, 41, 24, 2, gelb)
	# Werkbank in der unteren Halle (y96..144)
	_rect(img, 20, 108, 54, 16, OUTLINE)
	_rect(img, 22, 110, 50, 12, rost)
	_rect(img, 26, 112, 12, 4, stahl)
	# Werkzeugkiste
	_rect(img, 84, 112, 22, 14, OUTLINE)
	_rect(img, 86, 114, 18, 10, Color(0.62, 0.55, 0.34))
	_rect(img, 92, 112, 6, 3, stahl)
	# Warnkante vor der Tuer (untere Kante)
	for i in range(5):
		_rect(img, 22 + i * 10, 136, 6, 6, gelb)


static func _dach_textur(id: String, sil: PackedByteArray) -> ImageTexture:
	_aa = false
	var img = _new_img(PX, PX)
	var base := Color(0.62, 0.30, 0.22)
	match id:
		"sondenstation":
			base = Color(0.539, 0.585, 0.7)
		"rover_wrack":
			base = Color(1.0, 0.494, 0.218)
		"mars_lager":
			base = Color(0.66, 0.32, 0.24)
		# v1.82 (A5): Volt-Orte - dunkles Stahlblau, Werkstatt rostbraun
		"umspannwerk":
			base = Color(0.30, 0.36, 0.50)
		"relaisstation":
			base = Color(0.26, 0.31, 0.44)
		"werkstatt":
			base = Color(0.38, 0.33, 0.26)
	_dach_basis(img, sil, base)
	# Motive auf die volle Flaeche zeichnen, danach auf die Silhouette
	# zuschneiden (Motive, die ueber die Dachkante hinausragen, werden
	# abgeschnitten - so passt die Grafik exakt zum Fussabdruck).
	match id:
		"sondenstation":
			_motiv_sondenstation(img)
		"rover_wrack":
			_motiv_rover_wrack(img)
		"mars_lager":
			_motiv_mars_lager(img)
		"umspannwerk":
			_motiv_umspannwerk(img)
		"relaisstation":
			_motiv_relaisstation(img)
		"werkstatt":
			_motiv_werkstatt(img)
	_clip_an_silhouette(img, sil)
	_aa = false
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------------
# WAND: nur der Wandring (Silhouette minus Innenraum, Tuer ausgeschnitten)
# ---------------------------------------------------------------------

static func _wand_textur(id: String, wand: PackedByteArray, sil: PackedByteArray) -> ImageTexture:
	_aa = false
	var img = _new_img(PX, PX)
	var base := Color(0.30, 0.12, 0.10)
	match id:
		"sondenstation":
			base = Color(0.287, 0.322, 0.425)
		"rover_wrack":
			base = Color(0.46, 0.19, 0.15)
		"mars_lager":
			base = Color(0.30, 0.12, 0.10)
		# v1.82 (A5): Volt-Orte
		"umspannwerk":
			base = Color(0.22, 0.26, 0.36)
		"relaisstation":
			base = Color(0.19, 0.23, 0.32)
		"werkstatt":
			base = Color(0.28, 0.24, 0.19)
	for y in range(PX):
		for x in range(PX):
			if not _mask_hat(wand, x, y):
				continue
			var c := base
			# Aussenkontur: Wandpixel direkt an der Silhouettenkante
			if (not _mask_hat(sil, x, y - 1)) or (not _mask_hat(sil, x + 1, y)) \
					or (not _mask_hat(sil, x, y + 1)) or (not _mask_hat(sil, x - 1, y)):
				c = OUTLINE
			# Schattenseite unten/rechts, Lichtkante oben/links
			elif (not _mask_hat(sil, x, y + 1)) or (not _mask_hat(sil, x + 1, y)):
				c = base.darkened(0.28)
			else:
				c = base.lightened(0.16)
			img.set_pixel(x, y, c)
	_aa = false
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------------
# oeffentliche API
# ---------------------------------------------------------------------

static func haus_texturen(id: String) -> Dictionary:
	# Liefert {"dach": ImageTexture, "wand": ImageTexture} fuer einen Ort.
	var daten: Dictionary = ORTE.form_daten(id)
	var sil: PackedByteArray = daten["silhoutte"]
	var wand: PackedByteArray = daten["wand"]
	return {
		"dach": _dach_textur(id, sil),
		"wand": _wand_textur(id, wand, sil),
	}


static func alle() -> Dictionary:
	# Neue Schluessel: geb_<id>_dach und geb_<id>_wand.
	# Die alten Schluessel geb_<id> zeigen als Alias auf die Dach-Version,
	# damit nichts anderes bricht.
	var out := {}
	for id in ORTE.ort_ids():
		var t: Dictionary = haus_texturen(str(id))
		out["geb_%s_dach" % str(id)] = t["dach"]
		out["geb_%s_wand" % str(id)] = t["wand"]
		out["geb_%s" % str(id)] = t["dach"]
	return out
