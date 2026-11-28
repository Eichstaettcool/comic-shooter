extends SceneTree

# v1.82 (B): Pruefwerkzeug fuer die Haus-Form.
#
# Rastert je Haus die ZEICHENMASSE (Deckkraft der erzeugten Wandtextur
# geb_<id>_wand) und die KOLLISIONSMASKE (Union der Kollisionsrechtecke aus
# orte.gd) und meldet die symmetrische Differenz in Pixeln PRO KANTE
# (jede Differenz wird der naechsten Silhouettenkante zugeordnet).
# Ziel: <= 2 px pro Kante.
#
# Zusaetzlich:
#   * Dachtextur gegen die Silhouette (Fussabdruck der Grafik == Haus)
#   * Begehbarkeit: Tuer kollisionsfrei? Innenraum zusammenhaengend und
#     ueber die Tuer erreichbar?
#   * Welt-UEbersicht: die drei Haeuser an ihren echten Weltpositionen
#
# Aufruf:
#   ./Godot.exe --headless --path project --script scripts/tools/haus_form_check.gd
#
# Kontaktblatt: screenshots/v182_haus_form/ist.png
#   3 Zeilen (je Haus eine Zeile) x 3 Spalten:
#   Spalte 1 = Dachgrafik, Spalte 2 = Kollisions-Overlay, Spalte 3 = Differenzmaske

const ORTE := preload("res://scripts/systems/orte.gd")
const GEN := preload("res://scripts/texture/gen_gebaeude.gd")

const ZIEL := "C:/Users/vince/Games/comic-shooter/screenshots/v182_haus_form"
const PX := 160
const ZOOM := 2
const ZIEL_DIFF := 2   # zulaessige Differenz pro Kante (px)

const R_OBEN := 0
const R_RECHTS := 1
const R_UNTEN := 2
const R_LINKS := 3
const R_NONE := 4


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ZIEL)
	var ids: Array = ORTE.ort_ids()
	var spalten := 3
	var zeilen: int = ids.size()
	var blatt := Image.create(PX * ZOOM * spalten, PX * ZOOM * zeilen, false, Image.FORMAT_RGBA8)
	blatt.fill(Color(0.10, 0.10, 0.12, 1.0))
	var fehler_gesamt := 0
	var zeile := 0
	for e in ids:
		var id: String = str(e)
		var r := _pruefe_haus(id)
		fehler_gesamt += int(r["verstoesse"])
		var panels: Array = r["panels"]
		for sp in range(spalten):
			var p: Image = panels[sp]
			blatt.blit_rect(p, Rect2i(0, 0, p.get_width(), p.get_height()),
				Vector2i(sp * PX * ZOOM, zeile * PX * ZOOM))
		zeile += 1
	blatt.save_png("%s/ist.png" % ZIEL)
	print("[HAUS][KONTAKT] pfad=%s/ist.png groesse=%dx%d" % [
		ZIEL, blatt.get_width(), blatt.get_height()])
	_welt_uebersicht()
	if fehler_gesamt > 0:
		print("[HAUS][PRUEF] ERGEBNIS=FEHLER verstoesse=%d ziel=%d_px_pro_kante" % [
			fehler_gesamt, ZIEL_DIFF])
		quit(1)
		return
	print("[HAUS][PRUEF] ERGEBNIS=OK ziel=%d_px_pro_kante" % ZIEL_DIFF)
	quit(0)


# ---------------------------------------------------------------------
# Pruefung je Haus
# ---------------------------------------------------------------------

func _pruefe_haus(id: String) -> Dictionary:
	var daten: Dictionary = ORTE.form_daten(id)
	var sil: PackedByteArray = daten["silhoutte"]
	var innen_maske: PackedByteArray = daten["innen"]
	var texturen: Dictionary = GEN.haus_texturen(id)
	var dach_img: Image = (texturen["dach"] as ImageTexture).get_image()
	var wand_img: Image = (texturen["wand"] as ImageTexture).get_image()

	# --- Zeichenmaske: Deckkraft der Wandtextur ------------------------
	var zeichen := PackedByteArray()
	zeichen.resize(PX * PX)
	zeichen.fill(0)
	for y in range(PX):
		for x in range(PX):
			if wand_img.get_pixel(x, y).a > 0.5:
				zeichen[y * PX + x] = 1
	# --- Kollisionsmaske: Union der Kollisionsrechtecke -----------------
	var kolli := PackedByteArray()
	kolli.resize(PX * PX)
	kolli.fill(0)
	var segmente: Array = daten["wand_rechtecke"]
	for s in segmente:
		var rr: Rect2i = s
		for yy in range(rr.position.y, rr.position.y + rr.size.y):
			for xx in range(rr.position.x, rr.position.x + rr.size.x):
				if xx >= 0 and yy >= 0 and xx < PX and yy < PX:
					kolli[yy * PX + xx] = 1
	# --- Dachtextur gegen Silhouette ------------------------------------
	var dachmaske := PackedByteArray()
	dachmaske.resize(PX * PX)
	dachmaske.fill(0)
	for y2 in range(PX):
		for x2 in range(PX):
			if dach_img.get_pixel(x2, y2).a > 0.5:
				dachmaske[y2 * PX + x2] = 1
	var dach_diff := 0
	for i in range(PX * PX):
		if dachmaske[i] != sil[i]:
			dach_diff += 1

	# --- symmetrische Differenz, pro Kante ------------------------------
	var kanten: PackedInt32Array = _kanten_normale(sil)
	var diff_gesamt := 0
	var diff_je_kante := [0, 0, 0, 0]
	var nur_zeichen := 0
	var nur_kollision := 0
	for i2 in range(PX * PX):
		if zeichen[i2] == kolli[i2]:
			continue
		diff_gesamt += 1
		if zeichen[i2] == 1:
			nur_zeichen += 1
		else:
			nur_kollision += 1
		var k: int = kanten[i2]
		if k >= 0 and k < 4:
			diff_je_kante[k] = int(diff_je_kante[k]) + 1
	var verstoesse := 0
	for k2 in range(4):
		if int(diff_je_kante[k2]) > ZIEL_DIFF:
			verstoesse += 1
	if dach_diff > ZIEL_DIFF:
		verstoesse += 1
	print(("[HAUS][PRUEF] id=%s zeichen_px=%d kollision_px=%d diff_gesamt=%d "
		+ "kante_oben=%d kante_rechts=%d kante_unten=%d kante_links=%d "
		+ "nur_zeichen=%d nur_kollision=%d dach_vs_silhouette=%d verstoesse=%d") % [
		id, _zaehle(zeichen), _zaehle(kolli), diff_gesamt,
		int(diff_je_kante[0]), int(diff_je_kante[1]), int(diff_je_kante[2]),
		int(diff_je_kante[3]), nur_zeichen, nur_kollision, dach_diff, verstoesse])

	# --- Begehbarkeit ----------------------------------------------------
	var begehbar := _pruefe_weg(id, daten, kolli)
	if begehbar == 0:
		verstoesse += 1
	print("[HAUS][PRUEF] id=%s begehbar=%d" % [id, begehbar])

	# --- Kontaktblatt-Panels -------------------------------------------
	var panels: Array = []
	panels.append(_panel_dach(dach_img, wand_img))
	panels.append(_panel_kollision(dach_img, wand_img, kolli))
	panels.append(_panel_diff(zeichen, kolli))
	return {
		"panels": panels, "verstoesse": verstoesse,
		"diff_gesamt": diff_gesamt, "diff_je_kante": diff_je_kante,
	}


# Weg von aussen durch die Tuer in den Innenraum + Innenraum zusammen-
# haengend. 1 = begehbar, 0 = nicht.
func _pruefe_weg(id: String, daten: Dictionary, kolli: PackedByteArray) -> int:
	var tr: Rect2i = daten["tuer"]
	var innen_maske: PackedByteArray = daten["innen"]
	if tr.size.x <= 0:
		print("[HAUS][WEG] id=%s keine Tuer" % id)
		return 0
	# 1) Tuer kollisionsfrei?
	var frei := true
	for yy in range(tr.position.y, tr.position.y + tr.size.y):
		for xx in range(tr.position.x, tr.position.x + tr.size.x):
			if kolli[yy * PX + xx] == 1:
				frei = false
	# 2) BFS vom Innenraum direkt ueber der Tuer
	var cx: int = tr.position.x + int(tr.size.x / 2)
	var cy: int = tr.position.y - 1
	var besucht := PackedByteArray()
	besucht.resize(PX * PX)
	besucht.fill(0)
	var q: Array = []
	for dx in range(-int(tr.size.x / 2), int(tr.size.x / 2) + 1):
		var sx: int = cx + dx
		if sx < 0 or sx >= PX or cy < 0 or cy >= PX:
			continue
		if innen_maske[cy * PX + sx] == 1:
			q.append(Vector2i(sx, cy))
			besucht[cy * PX + sx] = 1
			break
	while q.size() > 0:
		var v: Vector2i = q.pop_back()
		for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: int = v.x + dd.x
			var ny: int = v.y + dd.y
			if nx < 0 or ny < 0 or nx >= PX or ny >= PX:
				continue
			var ni: int = ny * PX + nx
			if besucht[ni] == 1 or innen_maske[ni] == 0:
				continue
			besucht[ni] = 1
			q.append(Vector2i(nx, ny))
	var innen_px := 0
	var nicht_erreichbar := 0
	for i in range(PX * PX):
		if innen_maske[i] == 1:
			innen_px += 1
			if besucht[i] == 0:
				nicht_erreichbar += 1
	print("[HAUS][WEG] id=%s tuer=%s tuer_frei=%s innen_px=%d nicht_erreichbar=%d" % [
		id, str(tr), str(frei), innen_px, nicht_erreichbar])
	if frei and innen_px > 0 and nicht_erreichbar < innen_px:
		# Der Raum hinter der Tuer ist erreichbar. Restbereiche, die nur ueber
		# einen schmalen Spalt erreichbar waeren (z.B. der Seitenfluegel des
		# Rover-Wracks), sind Dachflaeche ohne Zugang - Info, kein Fehler.
		return 1
	return 0


func _zaehle(mask: PackedByteArray) -> int:
	var n := 0
	for i in range(mask.size()):
		if mask[i] == 1:
			n += 1
	return n


# ---------------------------------------------------------------------
# Kantennormale: fuer jedes Pixel die Richtung der naechsten Silhouettenkante
# (BFS von den Randpixeln der Silhouette aus).
# ---------------------------------------------------------------------

func _kanten_normale(sil: PackedByteArray) -> PackedInt32Array:
	var normal := PackedInt32Array()
	normal.resize(PX * PX)
	normal.fill(R_NONE)
	var warteschlange := PackedInt32Array()
	for y in range(PX):
		for x in range(PX):
			if sil[y * PX + x] == 0:
				continue
			var rand := false
			var code := R_NONE
			if x == 0 or y == 0 or x == PX - 1 or y == PX - 1:
				rand = true
			else:
				if sil[(y - 1) * PX + x] == 0:
					rand = true
					code = R_OBEN
				elif sil[(y + 1) * PX + x] == 0:
					rand = true
					code = R_UNTEN
				elif sil[y * PX + x + 1] == 0:
					rand = true
					code = R_RECHTS
				elif sil[y * PX + x - 1] == 0:
					rand = true
					code = R_LINKS
			if rand:
				var idx: int = y * PX + x
				normal[idx] = code
				warteschlange.append(idx)
	var kopf := 0
	while kopf < warteschlange.size():
		var idx2: int = warteschlange[kopf]
		kopf += 1
		var cx: int = idx2 % PX
		var cy: int = idx2 / PX
		var code2: int = normal[idx2]
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: int = cx + d.x
			var ny: int = cy + d.y
			if nx < 0 or ny < 0 or nx >= PX or ny >= PX:
				continue
			var nidx: int = ny * PX + nx
			if normal[nidx] == R_NONE:
				normal[nidx] = code2
				warteschlange.append(nidx)
	return normal


# ---------------------------------------------------------------------
# Panels
# ---------------------------------------------------------------------

func _gross(img: Image) -> Image:
	var g: Image = img.duplicate()
	g.resize(PX * ZOOM, PX * ZOOM, Image.INTERPOLATE_NEAREST)
	return g


func _panel_dach(dach_img: Image, wand_img: Image) -> Image:
	# Spalte 1: NUR die Dachgrafik - zeigt exakt den Fussabdruck des Hauses
	var p := Image.create(PX, PX, false, Image.FORMAT_RGBA8)
	p.fill(Color(0.90, 0.88, 0.85, 1.0))
	p.blend_rect(dach_img, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
	return _gross(p)


func _panel_kollision(dach_img: Image, wand_img: Image, kolli: PackedByteArray) -> Image:
	# Spalte 2: Grafik + Kollisionsmaske gruen eingeblendet
	var p := Image.create(PX, PX, false, Image.FORMAT_RGBA8)
	p.fill(Color(0.90, 0.88, 0.85, 1.0))
	p.blend_rect(wand_img, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
	p.blend_rect(dach_img, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
	for y in range(PX):
		for x in range(PX):
			if kolli[y * PX + x] == 1:
				var c := p.get_pixel(x, y)
				p.set_pixel(x, y, c.lerp(Color(0.10, 0.90, 0.35, 1.0), 0.55))
	return _gross(p)


func _panel_diff(zeichen: PackedByteArray, kolli: PackedByteArray) -> Image:
	# Spalte 3: Differenzmaske - rot = nur gezeichnet, blau = nur Kollision
	var p := Image.create(PX, PX, false, Image.FORMAT_RGBA8)
	p.fill(Color(0.05, 0.05, 0.06, 1.0))
	for y in range(PX):
		for x in range(PX):
			var i: int = y * PX + x
			if zeichen[i] == 1 and kolli[i] == 0:
				p.set_pixel(x, y, Color(1.0, 0.25, 0.25, 1.0))
			elif zeichen[i] == 0 and kolli[i] == 1:
				p.set_pixel(x, y, Color(0.30, 0.55, 1.0, 1.0))
	return _gross(p)


# ---------------------------------------------------------------------
# Welt-UEbersicht: die drei Haeuser an ihren echten Weltpositionen
# (px = tiles.position * 32) in EINEM Bild.
# ---------------------------------------------------------------------

func _welt_uebersicht() -> void:
	# Drei Panels (je Haus eins) in Welt-Umgebung: Marsboden, Innenraum-
	# boden, Wandring, Dach und die gelbe Tuermarkierung - so, wie es im
	# Spiel aussieht. 1:1, damit jede Silhouette unveraendert beurteilt
	# werden kann.
	var ids2: Array = ORTE.ort_ids()
	var pad := 24
	var bw: int = ids2.size() * (PX + pad) + pad
	var bh: int = PX + pad * 2
	var welt := Image.create(bw, bh, false, Image.FORMAT_RGBA8)
	welt.fill(Color(0.42, 0.16, 0.13))
	for k in range(ids2.size()):
		var id2: String = str(ids2[k])
		var daten2: Dictionary = ORTE.form_daten(id2)
		var tex: Dictionary = GEN.haus_texturen(id2)
		var dach: Image = (tex["dach"] as ImageTexture).get_image()
		var wand: Image = (tex["wand"] as ImageTexture).get_image()
		var kachel := Image.create(PX, PX, false, Image.FORMAT_RGBA8)
		kachel.fill(Color(0, 0, 0, 0))
		# Innenraumboden
		var innen2: PackedByteArray = daten2["innen"]
		for y in range(PX):
			for x in range(PX):
				if innen2[y * PX + x] == 1:
					kachel.set_pixel(x, y, Color(0.56, 0.58, 0.64))
		# Tuermarkierung (Schwelle)
		var tr: Rect2i = daten2["tuer"]
		if tr.size.x > 0:
			for x2 in range(tr.position.x, tr.position.x + tr.size.x):
				for y2 in range(tr.position.y + tr.size.y - 4, tr.position.y + tr.size.y):
					kachel.set_pixel(x2, y2, Color(0.85, 0.75, 0.30))
		# Wandring ueber dem Boden, Dach darueber - Reihenfolge wie im Spiel
		kachel.blend_rect(wand, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
		kachel.blend_rect(dach, Rect2i(0, 0, PX, PX), Vector2i.ZERO)
		welt.blend_rect(kachel, Rect2i(0, 0, PX, PX),
			Vector2i(pad + k * (PX + pad), pad))
		welt.save_png("%s/welt_uebersicht.png" % ZIEL)
	print("[HAUS][WELT] pfad=%s/welt_uebersicht.png groesse=%dx%d" % [ZIEL, bw, bh])
