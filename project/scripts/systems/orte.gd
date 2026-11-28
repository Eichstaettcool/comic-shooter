extends Node2D

# v1.78 (B): Mars-Orte - angedeutete Gebaeude, in die man hineinlaufen kann.
# Konzept: scratch/mars_kampagne.md, Empfehlung Variante (b) - das Dach bleibt
# stehen und wird per modulate.a-Tween durchsichtig (1.0 -> 0.12). Kein
# Szenenwechsel, kein Overlay-Raster, keine zweite Lichtquelle (v1.76 bleibt).
#
# v1.82 (B): Die drei Haeuser sind jetzt EINE RECHTECK-TABELLE.
# Jeder Ort traegt in ORTE unter "form" eine Liste von Rechtecken auf einem
# 16-px-Raster (Koordinaten 0..160 px = 5x5 Tiles x 32 px). Aus dieser EINEN
# Tabelle entstehen - ohne jede weitere Geometrie im Code:
#   * Silhouette  -> Union der Rechtecke (Fussabdruck des Hauses)
#   * Wandring    -> Silhouette minus Innenraum (Box-Erosion, 8 px)
#   * Dachflaeche -> Silhouette (Textur geb_<id>_dach, wird transparent)
#   * Wandgrafik  -> Wandring (Textur geb_<id>_wand, bleibt immer sichtbar)
#   * Kollision   -> StaticBody2D aus den Rechtecken des Wandrings
#   * Innenboden  -> Rechtecke des Innenraums
#   * Tuerluecke  -> 48 px breit in der unteren Kante jedes Hauses
# Die Masken werden statisch berechnet, damit gen_gebaeude.gd (Texturen) und
# scripts/tools/haus_form_check.gd (Pruefung) dieselbe Quelle benutzen -
# die Grafik kann nicht von der Kollision abweichen.
#
# Aufbau je Ort (Kinder in dieser Reihenfolge, damit die Zeichenreihenfolge stimmt):
#   InnenBoden (z -2)  ->  Dach (z 5)  ->  Wand (z 6)
#
# Die Tuer ist eine Area2D mit mask=1: nur der Spieler loest sie aus. Monster
# (Layer 2) kommen nicht durch, weil der Wandring geschlossen ist und Monster-KI
# reines move_and_slide ohne Pathfinding ist - sonst stauen sie sich am Rahmen.

const LAYER_WAND := 16
const LAYER_SPIELER := 1
const LAYER_MONSTER := 2

# --- Form-Raster ----------------------------------------------------------
# FORM_PIXEL:  Kantenlaenge des Formbereichs in px (5 Tiles x 32 px).
# FORM_RASTER: Rasterweite - alle Rechtecke der Tabelle liegen darauf.
# WAND_DICKE:  Wandstaerke in px (halbe Rasterzelle). Daraus folgen
#              Wandring, Innenraum und Tuerluecke.
# TUER_BREITE: Tuerbreite in px (3 Rasterzellen).
const FORM_PIXEL := 160
const FORM_RASTER := 16
const WAND_DICKE := 8
const TUER_BREITE := 48
# SPIELER_BREITE: Durchmesser des Spieler-Kreises (Radius 16 px). Ein
# Durchgang zwischen zwei Bauteilen muss mindestens so breit sein, sonst
# steckt der Spieler fest - dann bleibt die Wand geschlossen.
const SPIELER_BREITE := 32

# Dachfarbe je Biom (Palette aus BIOMES in map_generator.gd abgeleitet, keine neue Farbe)
const DACH_FARBE := {
	"mars": Color(0.34, 0.15, 0.12),
	"meadow": Color(0.16, 0.26, 0.15),
	"volt": Color(0.13, 0.15, 0.24),
}
const DACH_KANTE := {
	"mars": Color(0.78, 0.40, 0.24),
	"meadow": Color(0.38, 0.56, 0.28),
	"volt": Color(0.42, 0.48, 0.68),
}
const INNEN_BODEN := Color(0.56, 0.58, 0.64)

# Tabelle der Orte. tiles = Rect2i in Tacheln, form = RECHTECK-TABELLE des
# Hauses in px im 160x160-Formbereich (16-px-Raster), loot = Anzahl Kisten im
# Innenraum, shop = Mobil-Shop.
# v1.81: Alle drei Flaechen sind 5x5 Tiles (160x160 px).
# v1.82: Die Gebaeude-Texturen sind 160x160 (1:1, kein Strecken mehr).
# Die Tuer ist NICHT mehr listed - sie entsteht aus der Form (untere Kante).
const ORTE := [
	{
		"id": "rover_wrack", "name": "ROVER-WRACK",
		"tiles": Rect2i(84, 26, 5, 5),
		# LANGE HALLE (x0..128, y32..96) mit DACHBRUCH: in der oberen Haelfte
		# (y32..64) liegt bei x48..80 kein Rechteck - dort ist der offene Hof.
		# Dazu der Seitenfluegel oben rechts (x112..160, y0..32).
		"form": [
			{"r": Rect2(0, 32, 48, 32), "art": "voll"},
			{"r": Rect2(80, 32, 48, 32), "art": "voll"},
			{"r": Rect2(0, 64, 128, 32), "art": "voll"},
			{"r": Rect2(112, 0, 48, 32), "art": "fluegel"},
		],
		"loot": 2, "shop": true, "abkuerzung": false,
	},
	{
		"id": "sondenstation", "name": "SONDENSTATION",
		"tiles": Rect2i(26, 22, 5, 5),
		# HOCH: Hauptblock (x16..80, y0..112), runder Annex rechts
		# (x80..128, y16..64), Vorbau unten (x16..96, y112..144).
		# Der Vorbau ist 80 px breit (statt 32) - nur so passt die 48-px-Tuer
		# in die untere Kante (Vorgabe: Tuerbreite 48 px, 3 Rasterzellen).
		"form": [
			{"r": Rect2(16, 0, 64, 112), "art": "voll"},
			{"r": Rect2(80, 16, 48, 48), "art": "annex"},
			{"r": Rect2(16, 112, 80, 32), "art": "vorbau"},
		],
		"loot": 0, "shop": true, "abkuerzung": false,
	},
	{
		# v1.78: NICHT in die Kartenmitte (60,40) - dort spawnt der Spieler.
		"id": "mars_lager", "name": "MARS-LAGER",
		"tiles": Rect2i(72, 52, 5, 5),
		# L-FORM: waagerechter Schenkel (x0..112, y48..112) plus senkrechter
		# Schenkel (x0..48, y0..48), dazu Turm (x96..144, y0..48) und
		# Dock (x112..160, y48..96).
		"form": [
			{"r": Rect2(0, 48, 112, 64), "art": "schenkel"},
			{"r": Rect2(0, 0, 48, 48), "art": "schenkel"},
			{"r": Rect2(96, 0, 48, 48), "art": "turm"},
			{"r": Rect2(112, 48, 48, 48), "art": "dock"},
		],
		"loot": 1, "shop": true, "abkuerzung": true,
	},
	# ---- v1.82 (A5): Volt-Orte -------------------------------------------
	# Gleiches Schema wie die Mars-Orte: 5x5 Tiles Formbereich, Rechtecke auf
	# dem 16-px-Raster. Die Tuer entsteht aus der unteren Kante der Form.
	{
		"id": "umspannwerk", "name": "UMSPANNWERK", "biome": "volt",
		"tiles": Rect2i(24, 20, 5, 5),
		# HALLE mit Schaltfeld: breiter Block (x0..112, y32..128), Anbau rechts
		# (x112..160, y48..112), Vorbau unten (x24..88, y128..160) mit der Tuer.
		"form": [
			{"r": Rect2(0, 32, 112, 96), "art": "voll"},
			{"r": Rect2(112, 48, 48, 64), "art": "annex"},
			{"r": Rect2(24, 128, 64, 32), "art": "vorbau"},
		],
		"loot": 1, "shop": true, "abkuerzung": false,
	},
	{
		"id": "relaisstation", "name": "RELAISSTATION", "biome": "volt",
		"tiles": Rect2i(88, 24, 5, 5),
		# TURM auf Sockel: schmaler Turm (x56..104, y0..96), breiter Sockel
		# (x24..136, y96..152). Die Tuer sitzt in der Sockelkante.
		"form": [
			{"r": Rect2(56, 0, 48, 96), "art": "turm"},
			{"r": Rect2(24, 96, 112, 56), "art": "sockel"},
		],
		"loot": 0, "shop": true, "abkuerzung": false,
	},
	{
		"id": "werkstatt", "name": "WERKSTATT", "biome": "volt",
		"tiles": Rect2i(70, 54, 5, 5),
		# U-FORM mit offenem Hof oben: linker Fluegel (x0..48, y16..96),
		# untere Halle (x0..128, y96..144), rechter Block (x96..128, y32..96).
		"form": [
			{"r": Rect2(0, 16, 48, 80), "art": "fluegel"},
			{"r": Rect2(0, 96, 128, 48), "art": "voll"},
			{"r": Rect2(96, 32, 32, 64), "art": "werkstatt"},
		],
		"loot": 2, "shop": false, "abkuerzung": false,
	},
]

# v1.80 (E2): Dachbild je Ort, damit der Tween beide Ebenen erwischt
var DACH_TWEEN_ZIELE: Dictionary = {}

var karte: Node2D = null
var gm_ref: Node = null
var tile_size: int = 32
var biome: String = "mars"
var orte: Array = []            # je Ort ein Dictionary mit Knoten + Rect
var innen_rechtecke: Array = []  # Weltkoordinaten, fuer die Spawn-Sperre

var _weiss: ImageTexture = null


func _weiss_textur() -> ImageTexture:
	if _weiss == null:
		var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		img.fill(Color(1, 1, 1, 1))
		_weiss = ImageTexture.create_from_image(img)
	return _weiss


func _sprite(eltern: Node, farbe: Color, groesse: Vector2, pos: Vector2, z: int, name2: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = name2
	s.texture = _weiss_textur()
	s.centered = false
	s.modulate = farbe
	s.scale = groesse
	s.position = pos
	s.z_index = z
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	eltern.add_child(s)
	return s


# =====================================================================
# v1.82: Statische Geometrie aus der Form-Tabelle.
# Diese Funktionen sind die EINZIGE Quelle fuer Silhouette, Wandring,
# Dachflaeche, Kollision, Boden und Tuer. gen_gebaeude.gd und
# scripts/tools/haus_form_check.gd rufen sie ebenfalls auf - dadurch kann
# die Grafik nicht von der Kollision abweichen.
# =====================================================================

static func ort_ids() -> Array:
	var ids: Array = []
	for e in ORTE:
		ids.append(str(e["id"]))
	return ids


static func form_rechtecke(id: String) -> Array:
	for e in ORTE:
		if str(e["id"]) == id:
			return e.get("form", [])
	return []


static func _silhouette(form: Array) -> PackedByteArray:
	# Union der Rechtecke der Form-Tabelle -> Fussabdruck des Hauses.
	var n := FORM_PIXEL
	var m := PackedByteArray()
	m.resize(n * n)
	m.fill(0)
	for e in form:
		var rr: Rect2 = e["r"]
		var x0 := int(round(rr.position.x))
		var y0 := int(round(rr.position.y))
		var x1 := int(round(rr.position.x + rr.size.x))
		var y1 := int(round(rr.position.y + rr.size.y))
		for y in range(maxi(0, y0), mini(n, y1)):
			for x in range(maxi(0, x0), mini(n, x1)):
				m[y * n + x] = 1
	return m


static func _erode_box(mask: PackedByteArray, r: int) -> PackedByteArray:
	# Box-Erosion (separierbar, Prefixsummen): ein Pixel bleibt, wenn sein
	# (2r+1)x(2r+1)-Quadrat vollstaendig in der Maske liegt. Damit ist der
	# Innenraum exakt die Silhouette minus einem Rand von r px - ohne
	# Treppenartefakte (anders als eine Chamfer-Distanz).
	var n := FORM_PIXEL
	var h := PackedByteArray()
	h.resize(n * n)
	h.fill(0)
	for y in range(n):
		var pre := PackedInt32Array()
		pre.resize(n + 1)
		pre[0] = 0
		for x in range(n):
			pre[x + 1] = pre[x] + (1 if mask[y * n + x] == 0 else 0)
		for x in range(n):
			# das (2r+1)-Quadrat muss vollstaendig in der Maske liegen -
			# am Bildrand wird deshalb NICHT geclippt (sonst entstuenden
			# 1-px-Randlinien am Formbereich).
			if x - r < 0 or x + r >= n:
				continue
			var lo: int = x - r
			var hi: int = x + r
			if pre[hi + 1] - pre[lo] == 0:
				h[y * n + x] = 1
	var v := PackedByteArray()
	v.resize(n * n)
	v.fill(0)
	for x in range(n):
		var pre := PackedInt32Array()
		pre.resize(n + 1)
		pre[0] = 0
		for y in range(n):
			pre[y + 1] = pre[y] + (1 if h[y * n + x] == 0 else 0)
		for y in range(n):
			if y - r < 0 or y + r >= n:
				continue
			var lo: int = y - r
			var hi: int = y + r
			if pre[hi + 1] - pre[lo] == 0:
				v[y * n + x] = 1
	return v


static func _korridore(form: Array, sil: PackedByteArray, innen: PackedByteArray) -> PackedByteArray:
	# Durchgaenge zwischen benachbarten Bauteilen der Form-Tabelle.
	# Zwei Rechtecke, die sich ueber eine Kante beruehren, gehoeren zu einem
	# Haus - ohne Durchgang waeren die Innenraeume getrennt. Der Durchgang
	# wird mindestens SPIELER_BREITE (32 px) breit geschnitten, damit der
	# Spieler (Kreis, Radius 16 px) hindurchpasst. Schmalere Beruehrungen
	# bleiben geschlossen - dort entsteht eine unerreichbare Tasche, die als
	# Dachflaeche ohne Raum behandelt wird.
	var n := FORM_PIXEL
	for i in range(form.size()):
		for j in range(i + 1, form.size()):
			var a: Rect2 = form[i]["r"]
			var b: Rect2 = form[j]["r"]
			var ax0: int = int(a.position.x)
			var ay0: int = int(a.position.y)
			var ax1: int = int(a.position.x + a.size.x)
			var ay1: int = int(a.position.y + a.size.y)
			var bx0: int = int(b.position.x)
			var by0: int = int(b.position.y)
			var bx1: int = int(b.position.x + b.size.x)
			var by1: int = int(b.position.y + b.size.y)
			# senkrecht gestapelt (a oben, b unten)
			if ay1 == by0:
				var x0: int = maxi(ax0, bx0)
				var x1: int = mini(ax1, bx1)
				if x1 - x0 >= SPIELER_BREITE:
					_korridor(n, sil, innen, x0, x1, ay1 - SPIELER_BREITE / 2, by0 + SPIELER_BREITE / 2)
			elif by1 == ay0:
				var x2: int = maxi(ax0, bx0)
				var x3: int = mini(ax1, bx1)
				if x3 - x2 >= SPIELER_BREITE:
					_korridor(n, sil, innen, x2, x3, by1 - SPIELER_BREITE / 2, ay0 + SPIELER_BREITE / 2)
			# waagerecht nebeneinander (a links, b rechts)
			if ax1 == bx0:
				var y0: int = maxi(ay0, by0)
				var y1: int = mini(ay1, by1)
				if y1 - y0 >= SPIELER_BREITE:
					_korridor(n, sil, innen, ax1 - SPIELER_BREITE / 2, bx0 + SPIELER_BREITE / 2, y0, y1)
			elif bx1 == ax0:
				var y2: int = maxi(ay0, by0)
				var y3: int = mini(ay1, by1)
				if y3 - y2 >= SPIELER_BREITE:
					_korridor(n, sil, innen, bx1 - SPIELER_BREITE / 2, ax0 + SPIELER_BREITE / 2, y2, y3)
	return innen


static func _korridor(n: int, sil: PackedByteArray, innen: PackedByteArray,
		x0: int, x1: int, y0: int, y1: int) -> void:
	# Rechteck als Durchgang freistellen - nur innerhalb der Silhouette,
	# damit kein Loch neben dem Haus entsteht.
	for yy in range(maxi(0, y0), mini(n, y1)):
		for xx in range(maxi(0, x0), mini(n, x1)):
			if sil[yy * n + xx] == 1:
				innen[yy * n + xx] = 1


static func _zerlege(mask: PackedByteArray) -> Array:
	# Zerlegt eine Maske in maximal grosse Rechtecke (gierig). Die Rechtecke
	# decken die Maske EXAKT ab - damit sind Zeichenmaske und
	# Kollisionsmaske per Konstruktion identisch.
	var n := FORM_PIXEL
	var belegt := PackedByteArray()
	belegt.resize(n * n)
	belegt.fill(0)
	var out: Array = []
	for y in range(n):
		for x in range(n):
			var i := y * n + x
			if mask[i] == 0 or belegt[i] == 1:
				continue
			var w := 1
			while x + w < n and mask[y * n + x + w] == 1 and belegt[y * n + x + w] == 0:
				w += 1
			var h := 1
			while y + h < n:
				var ok := true
				for k in range(w):
					if mask[(y + h) * n + x + k] == 0 or belegt[(y + h) * n + x + k] == 1:
						ok = false
						break
				if not ok:
					break
				h += 1
			for yy in range(y, y + h):
				for xx in range(x, x + w):
					belegt[yy * n + xx] = 1
			out.append(Rect2i(x, y, w, h))
	return out


static func form_daten(id: String) -> Dictionary:
	# Liefert alle Masken eines Ortes aus der Form-Tabelle:
	#   form            - die Rechtecktabelle
	#   silhoutte       - Silhouette (Fussabdruck des Hauses)
	#   innen           - Innenraum (Silhouette minus Wandring)
	#   wand            - Wandring (Silhouette minus Innenraum), Tuer ausgeschnitten
	#   tuer            - Rect2i der Tuerluecke in der unteren Kante
	#   wand_rechtecke  - Rechtecke des Wandrings (= Kollisionssegmente)
	#   innen_rechtecke - Rechtecke des Innenraums (= Boden + Trigger)
	#   flaeche         - Flaeche der Silhouette in px2
	var n := FORM_PIXEL
	var form: Array = form_rechtecke(id)
	var m := _silhouette(form)
	var innen := _erode_box(m, WAND_DICKE)
	# Durchgaenge zwischen den Bauteilen der Form-Tabelle freistellen, damit
	# der Innenraum zusammenhaengend bleibt und der Spieler von einem
	# Bauteil ins andere gelangen kann.
	innen = _korridore(form, m, innen)
	var wand := PackedByteArray()
	wand.resize(n * n)
	wand.fill(0)
	for i in range(n * n):
		if m[i] == 1 and innen[i] == 0:
			wand[i] = 1
	# --- Tuer: 48 px breit in der unteren Kante --------------------------
	var tuer := Rect2i(0, 0, 0, 0)
	var ymax := -1
	for y in range(n):
		for x in range(n):
			if m[y * n + x] == 1:
				ymax = y
				break
	if ymax >= 0:
		# breitester Lauf in der untersten Zeile
		var runs: Array = []
		var lauf := -1
		for x in range(n):
			if m[ymax * n + x] == 1:
				if lauf < 0:
					lauf = x
			else:
				if lauf >= 0:
					runs.append([lauf, x - 1])
					lauf = -1
		if lauf >= 0:
			runs.append([lauf, n - 1])
		var best_run: Array = []
		for rr in runs:
			if best_run.is_empty() or (rr[1] - rr[0]) > (best_run[1] - best_run[0]):
				best_run = rr
		# breiteste Innenraum-Spanne direkt ueber dem Wandband
		var yi := ymax - WAND_DICKE
		if yi < 0:
			yi = 0
		var sp: Array = []
		var lauf2 := -1
		for x in range(n):
			if innen[yi * n + x] == 1:
				if lauf2 < 0:
					lauf2 = x
			else:
				if lauf2 >= 0:
					sp.append([lauf2, x - 1])
					lauf2 = -1
		if lauf2 >= 0:
			sp.append([lauf2, n - 1])
		var best: Array = []
		for s2 in sp:
			if best.is_empty() or (s2[1] - s2[0]) > (best[1] - best[0]):
				best = s2
		if not best.is_empty():
			var b0: int = int(best[0])
			var b1: int = int(best[1])
			var breite: int = mini(TUER_BREITE, b1 - b0 + 1)
			var start: int = int(round((b0 + b1) * 0.5 - breite * 0.5))
			start = clampi(start, b0, b1 - breite + 1)
			start = clampi(start, int(best_run[0]), int(best_run[1]) - breite + 1)
			tuer = Rect2i(start, maxi(0, ymax - WAND_DICKE + 1), breite, WAND_DICKE)
			# Tuer aus dem Wandring schneiden - Zeichen- und Kollisionsmaske
			# bleiben dadurch identisch.
			for yy in range(tuer.position.y, tuer.position.y + tuer.size.y):
				for xx in range(tuer.position.x, tuer.position.x + tuer.size.x):
					if xx >= 0 and yy >= 0 and xx < n and yy < n:
						wand[yy * n + xx] = 0
	var flaeche := 0
	for i in range(n * n):
		if m[i] == 1:
			flaeche += 1
	var zugang := _zugang(innen, tuer)
	return {
		"form": form, "silhoutte": m, "innen": innen, "wand": wand,
		"tuer": tuer,
		"wand_rechtecke": _zerlege(wand), "innen_rechtecke": _zerlege(innen),
		"innen_zugang": zugang,
		"flaeche": flaeche,
	}


static func _zugang(innen: PackedByteArray, tuer: Rect2i) -> PackedByteArray:
	# Der von der Tuer aus erreichbare Teil des Innenraums (BFS). Bauteile,
	# die nur ueber einen schmalen Spalt erreichbar waeren (schmaler als der
	# Spieler, Radius 16 px), bleiben unerreichbar - sie sind Dachflaeche
	# ohne Zugang, kein begehbarer Raum.
	var n := FORM_PIXEL
	var besucht := PackedByteArray()
	besucht.resize(n * n)
	besucht.fill(0)
	if tuer.size.x <= 0:
		return besucht
	var cx: int = tuer.position.x + int(tuer.size.x / 2)
	var cy: int = tuer.position.y - 1
	var q: Array = []
	for dx in range(-int(tuer.size.x / 2), int(tuer.size.x / 2) + 1):
		var sx: int = cx + dx
		if sx < 0 or sx >= n or cy < 0 or cy >= n:
			continue
		if innen[cy * n + sx] == 1:
			q.append(Vector2i(sx, cy))
			besucht[cy * n + sx] = 1
			break
	while q.size() > 0:
		var v: Vector2i = q.pop_back()
		for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: int = v.x + dd.x
			var ny: int = v.y + dd.y
			if nx < 0 or ny < 0 or nx >= n or ny >= n:
				continue
			var ni: int = ny * n + nx
			if besucht[ni] == 1 or innen[ni] == 0:
				continue
			besucht[ni] = 1
			q.append(Vector2i(nx, ny))
	return besucht


static func form_wand_rechtecke(id: String) -> Array:
	# Kollisionssegmente = Rechtecke des Wandrings (Tuer bereits ausgeschnitten)
	return form_daten(id)["wand_rechtecke"]


static func form_innen_rechtecke(id: String) -> Array:
	# Innenraum-Rechtecke (Boden + Triggerflaechen)
	return form_daten(id)["innen_rechtecke"]


static func form_tuer(id: String) -> Rect2i:
	return form_daten(id)["tuer"]


static func flaeche(id: String) -> int:
	# Flaeche der Silhouette in px2
	return int(form_daten(id)["flaeche"])


# =====================================================================
# Aufbau
# =====================================================================

func bauen(k: Node2D, biom: String, ts: int, gm_node: Node = null) -> void:
	# Baut alle Orte auf die Karte. Wird vom game_manager nach dem Kartenaufbau
	# gerufen. v1.82 (A5): Jeder Ort traegt sein Biom; es werden nur die Orte
	# des aktuellen Bioms gebaut (vorher: nur Mars).
	karte = k
	gm_ref = gm_node
	biome = biom
	tile_size = ts
	orte.clear()
	innen_rechtecke.clear()
	var gebaut: int = 0
	for e in ORTE:
		var b_ort: String = str(e.get("biome", "mars"))
		if b_ort != biome:
			continue
		_einen_ort_bauen(e)
		gebaut += 1
	if gebaut == 0:
		print("[ORT][BAU] biome=%s orte=0 grund=keine_orte_fuer_biom" % biome)
		return
	print("[ORT][BAU] karte=%s orte=%d innen_rechtecke=%d tile=%d" % [
		biome, orte.size(), innen_rechtecke.size(), tile_size])


func _einen_ort_bauen(e: Dictionary) -> void:
	var r: Rect2i = e["tiles"]
	var px := Vector2(r.position.x * tile_size, r.position.y * tile_size)
	var groesse := Vector2(r.size.x * tile_size, r.size.y * tile_size)
	var ort := Node2D.new()
	ort.name = "Ort_" + str(e["id"])
	ort.position = px
	ort.y_sort_enabled = false
	add_child(ort)

	var id2: String = str(e["id"])
	var daten: Dictionary = form_daten(id2)
	var innen_recs: Array = daten["innen_rechtecke"]
	var wand_recs: Array = daten["wand_rechtecke"]
	var tuer_rect: Rect2i = daten["tuer"]
	var skal: float = groesse.x / float(FORM_PIXEL)

	# 1) Innenraum-Boden: Rechtecke aus der Innenmaske der Form-Tabelle (z -2).
	var boden := Node2D.new()
	boden.name = "InnenBoden"
	ort.add_child(boden)
	for i in range(innen_recs.size()):
		var ir: Rect2i = innen_recs[i]
		# 1 px Ueberlappung: verhindert Haarlinien zwischen den Bodenkacheln
		_sprite(boden, INNEN_BODEN,
			Vector2(ir.size.x + 2, ir.size.y + 2) * skal,
			Vector2(ir.position.x - 1, ir.position.y - 1) * skal, -2, "Boden%d" % i)
	if tuer_rect.size.x > 0:
		# Die Tuerluecke gehoert zum Boden (kein Loch im Fussabdruck)
		_sprite(boden, INNEN_BODEN,
			Vector2(tuer_rect.size.x, tuer_rect.size.y) * skal,
			Vector2(tuer_rect.position) * skal, -2, "Bodentuer")

	# 2) Waende als StaticBody2D (Layer 16) aus den Rechtecken des Wandrings.
	#    Die Tuerluecke ist in der Maske bereits ausgeschnitten.
	var waende := StaticBody2D.new()
	waende.name = "Waende"
	waende.collision_layer = LAYER_WAND
	waende.collision_mask = 0
	ort.add_child(waende)
	for s in wand_recs:
		var wr: Rect2i = s
		var cs := CollisionShape2D.new()
		var bs := RectangleShape2D.new()
		bs.size = Vector2(wr.size.x, wr.size.y) * skal
		cs.shape = bs
		cs.position = (Vector2(wr.position) + Vector2(wr.size) * 0.5) * skal
		waende.add_child(cs)

	# 3) Dach (wird beim Betreten transparent) und Wandring (bleibt sichtbar).
	#    Beide Texturen sind 160x160 und liegen 1:1 auf dem Formbereich.
	var dach := _bild(ort, "geb_%s_dach" % id2, 5, "Dach")
	if dach == null:
		# Rueckfall: flache Dachflaeche aus der Silhouette (nur fuer Notfall)
		var fb := _bbox(daten["silhoutte"])
		dach = _sprite(ort, DACH_FARBE.get(biome, Color(0.4, 0.4, 0.4)),
			Vector2(fb.size) * skal, Vector2(fb.position) * skal, 5, "Dach")
	var wand := _bild(ort, "geb_%s_wand" % id2, 6, "Wand")
	if wand == null:
		for s2 in wand_recs:
			var wr2: Rect2i = s2
			_sprite(ort, DACH_KANTE.get(biome, Color(0.6, 0.6, 0.6)),
				Vector2(wr2.size) * skal, Vector2(wr2.position) * skal, 6, "Wandteil")
	DACH_TWEEN_ZIELE[id2] = dach

	# 4) Betreten-Trigger: Area2D ueber den GANZEN Innenraum (nur Spieler-Layer).
	#    Warum nicht nur die Schwelle: die Schwelle feuert beim Durchlaufen und gleich
	#    wieder "verlassen", sobald der Spieler zwei Tiles weiter steht - das Dach
	#    waere im Raum wieder zu. Der Trigger deckt deshalb den Innenraum; die
	#    Schwelle bleibt als sichtbare Markierung.
	var tuer := Area2D.new()
	tuer.name = "Tuer"
	tuer.collision_layer = 0
	tuer.collision_mask = LAYER_SPIELER
	# Nur der von der Tuer aus ERREICHBARE Innenraum loest den Trigger aus.
	# Bauteile ohne Zugang (z.B. der Seitenfluegel des Rover-Wracks, dessen
	# Spalt zu schmal fuer den Spieler ist) sind Dachflaeche ohne Raum.
	var zug_recs: Array = _zerlege(daten["innen_zugang"])
	for i2 in range(zug_recs.size()):
		var ir2: Rect2i = zug_recs[i2]
		var tcs := CollisionShape2D.new()
		var tbs := RectangleShape2D.new()
		tbs.size = Vector2(ir2.size.x, ir2.size.y) * skal
		tcs.shape = tbs
		tcs.position = (Vector2(ir2.position) + Vector2(ir2.size) * 0.5) * skal
		tuer.add_child(tcs)
	ort.add_child(tuer)
	# Tuermarkierung (Schwelle) - sichtbar, wenn das Dach weg ist
	if tuer_rect.size.x > 0:
		_sprite(ort, Color(0.85, 0.75, 0.30),
			Vector2(tuer_rect.size.x, 4) * skal,
			Vector2(tuer_rect.position.x, tuer_rect.position.y + tuer_rect.size.y - 4) * skal,
			7, "Schwelle")

	var eintrag: Dictionary = {
		"id": id2, "name": str(e["name"]), "knoten": ort,
		"dach": dach, "wand": wand, "boden": boden, "tuer": tuer,
		"rect": Rect2(px, groesse),
		# "innen" = groesstes Innenraum-Rechteck (Weltkoordinaten). Die Mitte
		# liegt garantiert im begehbaren Bereich (game_manager und
		# lan_diag_tmp setzen den Spieler dorthin).
		"innen": _groesstes_welt(zug_recs, skal, px),
		"innen_rechtecke": _welt_rects(innen_recs, skal, px),
		"shop": bool(e.get("shop", false)), "loot": int(e.get("loot", 0)),
		"betreten": false,
	}
	orte.append(eintrag)
	for w in _welt_rects(innen_recs, skal, px):
		innen_rechtecke.append(w)
	tuer.body_entered.connect(_on_tuer.bind(eintrag, true))
	tuer.body_exited.connect(_on_tuer.bind(eintrag, false))
	# 5) Verbrauchsgüter-Automat: Terminal-Area in der Mitte des Raums. Bewusst
	#    getrennt von der Betreten-Area - so oeffnet der Shop nur am Terminal, nicht
	#    beim Durchlaufen des Raums.
	if bool(e.get("shop", false)):
		var mittelpunkt := _mitte(zug_recs) * skal
		var term := Area2D.new()
		term.name = "Terminal"
		term.collision_layer = 0
		term.collision_mask = LAYER_SPIELER
		term.position = mittelpunkt
		var tcs2 := CollisionShape2D.new()
		var tbs2 := RectangleShape2D.new()
		tbs2.size = Vector2(tile_size * 2.0, tile_size * 2.0)
		tcs2.shape = tbs2
		term.add_child(tcs2)
		_sprite(ort, Color(0.85, 0.85, 0.30), Vector2(tile_size * 1.6, tile_size * 0.9),
			mittelpunkt - Vector2(tile_size * 0.8, tile_size * 0.45), 0, "TerminalPanel")
		ort.add_child(term)
		term.body_entered.connect(_on_terminal.bind(eintrag))
		print("[ORT][SHOP] id=%s terminal=%s" % [id2, str(term.position)])
	print("[ORT][FORM] id=%s rechtecke=%d kollision_segmente=%d flaeche=%d" % [
		id2, (daten["form"] as Array).size(), wand_recs.size(), int(daten["flaeche"])])
	print("[ORT][BAU] id=%s tiles=%s dach=%dx%d tuer=%s" % [
		id2, str(r), int(groesse.x), int(groesse.y), str(tuer_rect)])


func _bild(eltern: Node, key: String, z: int, name2: String) -> Sprite2D:
	# Texturbild 1:1 auf den Formbereich (160x160 = 5x5 Tiles).
	# Der Autoload wird bewusst dynamisch geholt: so laesst sich orte.gd auch
	# aus einem --script-Lauf (Pruefwerkzeug) laden, wo der Autoload-Namen
	# beim Kompilieren noch nicht aufgeloest ist.
	var tm := get_node_or_null("/root/TextureManager")
	if tm == null:
		print("[ORT][BILD][FEHLER] TextureManager fehlt")
		return null
	var tex: Texture2D = tm.call("get_texture", key)
	if tex == null or tex.get_width() <= 0:
		print("[ORT][BILD][FEHLER] key=%s fehlt" % key)
		return null
	var s := Sprite2D.new()
	s.name = name2
	s.texture = tex
	s.centered = false
	s.scale = Vector2(FORM_PIXEL / float(tex.get_width()), FORM_PIXEL / float(tex.get_height()))
	s.position = Vector2.ZERO
	s.z_index = z
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	eltern.add_child(s)
	print("[ORT][BILD] key=%s skala=%.2fx%.2f" % [key, s.scale.x, s.scale.y])
	return s


static func _bbox(mask: PackedByteArray) -> Rect2i:
	# Huelle der Maske (Formbereich)
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in range(FORM_PIXEL):
		for x in range(FORM_PIXEL):
			if mask[y * FORM_PIXEL + x] == 1:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	if x1 < 0:
		return Rect2i(0, 0, 0, 0)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)


static func _welt_rects(recs: Array, skal: float, px: Vector2) -> Array:
	var out: Array = []
	for x in recs:
		var rr: Rect2i = x
		out.append(Rect2(px + Vector2(rr.position) * skal, Vector2(rr.size) * skal))
	return out


static func _groesstes_welt(recs: Array, skal: float, px: Vector2) -> Rect2:
	# Groesstes Innenraum-Rechteck in Weltkoordinaten (Kompatibilitaet:
	# game_manager und lan_diag_tmp nutzen eintrag["innen"]).
	var best := _groesstes(recs)
	return Rect2(px + Vector2(best.position) * skal, Vector2(best.size) * skal)


static func _groesstes(recs: Array) -> Rect2i:
	var best := Rect2i(0, 0, 0, 0)
	for r in recs:
		var rr: Rect2i = r
		if rr.size.x * rr.size.y > best.size.x * best.size.y:
			best = rr
	return best


static func _mitte(recs: Array) -> Vector2:
	# Mittelpunkt des groessten Innenraum-Rechtecks (Terminalplatz)
	var best := _groesstes(recs)
	return Vector2(best.position) + Vector2(best.size) * 0.5


func _on_tuer(body: Node, eintrag: Dictionary, rein: bool) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var dach: Sprite2D = eintrag.get("dach")
	if dach == null or not is_instance_valid(dach):
		return
	if rein == bool(eintrag.get("betreten", false)):
		return
	eintrag["betreten"] = rein
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(dach, "modulate:a", 0.12 if rein else 1.0, 0.25)
	# v1.80 (E2): die Gebaeude-Ansicht blendet mit, sonst verdeckt sie den Innenraum
	var bild2 = DACH_TWEEN_ZIELE.get(str(eintrag.get("id", "")), null)
	if bild2 != null and is_instance_valid(bild2) and bild2 != dach:
		tw.tween_property(bild2, "modulate:a", 0.12 if rein else 1.0, 0.25)
	if rein:
		print("[ORT][TUER] id=%s betreten=true alpha=0.12" % str(eintrag.get("id")))
	else:
		print("[ORT][TUER] id=%s betreten=false alpha=1.00" % str(eintrag.get("id")))


func _on_terminal(body: Node, eintrag: Dictionary) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var gm = gm_ref
	if gm == null or not is_instance_valid(gm) or not gm.has_method("open_mobile_shop"):
		gm = get_parent().get_parent() if get_parent() != null else null
	if gm == null:
		print("[ORT][SHOP][FEHLER] kein game_manager erreichbar")
		return
	print("[ORT][SHOP] terminal_beruehrt id=%s" % str(eintrag.get("id")))
	gm.call("open_mobile_shop", str(eintrag.get("id")))


func ist_gesperrt(welt_pos: Vector2) -> bool:
	# Fuer den Monster-Spawner: Positionen in Innenraeumen sind tabu, sonst
	# steht ein Monster in der Wand.
	for r in innen_rechtecke:
		if (r as Rect2).has_point(welt_pos):
			return true
	return false


func ort_an(welt_pos: Vector2) -> Dictionary:
	for e in orte:
		for r in e["innen_rechtecke"]:
			if (r as Rect2).has_point(welt_pos):
				return e
	return {}


func ort_nach_id(id2: String) -> Dictionary:
	for e in orte:
		if str(e["id"]) == id2:
			return e
	return {}


func bericht() -> void:
	# Belegzeile fuer die Pruefung
	var teile: Array = []
	for e in orte:
		teile.append("%s@%s" % [str(e["id"]), str((e["rect"] as Rect2).position)])
	print("[ORT][BERICHT] karte=%s orte=%d innen_gesperrt=%d %s" % [
		biome, orte.size(), innen_rechtecke.size(), str(teile)])
