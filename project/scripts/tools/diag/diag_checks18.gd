extends "res://scripts/tools/diag/diag_base.gd"
# v1.88 (SPEC A2, Batch 2): Gruppe der 17x/18x-Prueflaeufe — unveraendert aus
# lan_diag_tmp.gd herueberschnitten. Dispatcher: start(gm, mode).
# Modi: ab180, boden180, boden188, bombe178, boot178, boss182, couch183, couch186, disco188, en177, endlos185, gear180, handyshop184, handyshopbild184, hud177, kachel177, lb185, maps177, monster178, mpfigur183, mpgegner183, mplast183, mptest183, musik182, neustart188, orte178, rolle183, saison180, shop184, shopreg184, shopreg185, uiblatt, veg182, vegi188, vis188, volt180, volt182, wandkarte183
func start(g: Node, m: String) -> void:
	gm = g
	mode = m
	if mode == "maps177":
		await _maps177()
		get_tree().quit()
		return
	if mode == "kachel177":
		await _kachel177()
		get_tree().quit()
		return
	if mode == "veg182":
		await _veg182()
		get_tree().quit()
		return
	if mode == "volt182":
		await _volt182()
		get_tree().quit()
		return
	if mode == "musik182":
		await _musik182()
		get_tree().quit()
		return
	if mode == "boss182":
		await _boss182()
		get_tree().quit()
		return
	if mode == "couch183":
		await _couch183()
		get_tree().quit()
		return
	if mode == "rolle183":
		await _rolle183()
		get_tree().quit()
		return
	if mode == "lobbyui":
		await _lobbyui()
		get_tree().quit()
		return
	if mode == "lobbylogic":
		await _lobbylogic()
		get_tree().quit()
		return
	if mode == "lobbysync":
		await _lobbysync()
		get_tree().quit()
		return
	if mode == "wandkarte183":
		await _wandkarte183()
		get_tree().quit()
		return
	if mode == "mptest183":
		await _mptest183()
		get_tree().quit()
		return
	if mode == "mpfigur183":
		await _mpfigur183()
		get_tree().quit()
		return
	if mode == "mpgegner183":
		await _mpgegner183()
		get_tree().quit()
		return
	if mode == "mplast183":
		await _mplast183()
		get_tree().quit()
		return
	if mode == "shop184":
		await _shop184()
		get_tree().quit()
		return
	if mode == "handyshop184":
		await _handyshop184()
		get_tree().quit()
		return
	if mode == "handyshopbild184":
		await _handyshopbild184()
		get_tree().quit()
		return
	if mode == "shopreg184":
		await _shopreg184()
		get_tree().quit()
		return
	if mode == "shopreg185":
		await _shopreg185()
		get_tree().quit()
		return
	if mode == "endlos185":
		await _endlos185()
		get_tree().quit()
		return
	if mode == "boden188":
		await _boden188()
		get_tree().quit()
		return
	if mode == "vis188":
		await _vis188()
		get_tree().quit()
		return
	if mode == "disco188":
		await _disco188()
		get_tree().quit()
		return
	if mode == "vegi188":
		await _vegi188()
		get_tree().quit()
		return
	if mode == "neustart188":
		await _neustart188()
		get_tree().quit()
		return
	if mode == "solo196":
		await _solo196()
		get_tree().quit()
		return
	if mode == "uiblatt":
		await _uiblatt()
		get_tree().quit()
		return
	if mode == "couch186":
		await _couch186()
		get_tree().quit()
		return
	if mode == "lb185":
		await _lb185()
		get_tree().quit()
		return
	if mode == "hud177":
		await _hud177()
		get_tree().quit()
		return
	if mode == "en177":
		await _en177()
		get_tree().quit()
		return
	if mode == "orte178":
		await _orte178()
		get_tree().quit()
		return
	if mode == "bombe178":
		await _bombe178()
		get_tree().quit()
		return
	if mode == "gear180":
		await _gear180()
		get_tree().quit()
		return
	if mode == "ab180":
		await _ab180()
		get_tree().quit()
		return
	if mode == "volt180":
		await _volt180()
		get_tree().quit()
		return
	if mode == "boden180":
		await _boden180()
		get_tree().quit()
		return
	if mode == "saison180":
		await _saison180()
		get_tree().quit()
		return
	if mode == "boot178":
		await _boot178()
		get_tree().quit()
		return
	if mode == "monster178":
		await _monster178()
		get_tree().quit()
		return


func _maps177() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	var uim = gm.get("ui_manager")
	var ids: Array = []
	for m in gm.get("MAPS"):
		ids.append(str(m["id"]))
	print("[TEST][A] auswahl=%s anzahl=%d" % [str(ids), ids.size()])
	# 1) Alter Spielstand mit aktivem Jungle -> muss auf Erde landen
	var pfad := "user://profile.save"
	var hatte: bool = FileAccess.file_exists(pfad)
	var original: PackedByteArray = PackedByteArray()
	var d: Dictionary = {}
	if hatte:
		var f0 := FileAccess.open(pfad, FileAccess.READ)
		original = f0.get_buffer(f0.get_length())
		f0.close()
		var fr := FileAccess.open(pfad, FileAccess.READ)
		var raw = fr.get_var()
		fr.close()
		if typeof(raw) == TYPE_DICTIONARY:
			d = raw
	d["version"] = 7
	d["active_map"] = "jungle"
	if not d.has("unlocked_maps"):
		d["unlocked_maps"] = ["earth", "mars", "jungle", "volt"]
	if not (d.get("unlocked_maps") as Array).has("jungle"):
		(d.get("unlocked_maps") as Array).append("jungle")
	var fw := FileAccess.open(pfad, FileAccess.WRITE)
	fw.store_var(d)
	fw.close()
	gm.set("active_map", "jungle")
	gm.call("_load_profile")
	print("[TEST][A] spielstand_jungle -> active_map=%s" % str(gm.get("active_map")))
	if hatte:
		var fo := FileAccess.open(pfad, FileAccess.WRITE)
		fo.store_buffer(original)
		fo.close()
		print("[TEST][A] spielstand_wiederhergestellt=true bytes=%d" % original.size())
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
		print("[TEST][A] spielstand_wiederhergestellt=false (es gab keinen)")
	# 2) Wahl und Weltbau weisen die Karte ab
	gm.set("active_map", "earth")
	gm.call("set_active_map", "jungle")
	print("[TEST][A] set_active_map(jungle) -> active_map=%s" % str(gm.get("active_map")))
	var md: Dictionary = gm.call("map_data", "jungle")
	print("[TEST][A] map_data(jungle) -> id=%s biom=%s" % [str(md.get("id", "?")), str(md.get("biome", "?"))])
	# 3) Karten-Seite mit Fenster
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v177_karten")
		uim.call("show_start_screen")
		await get_tree().create_timer(0.5).timeout
		uim.call("_open_maps_page")
		await get_tree().create_timer(0.7).timeout
		await _shot("v177_karten/auswahl.png")
		var cards: Array = uim.get("maps_cards")
		print("[TEST][A] karten_seite_karten=%d" % (cards.size() if cards != null else -1))
	print("[TEST][A] ENDE")


# ---------------------------------------------------------------
# B — Kachelfugen: messen, nicht schaetzen
# ---------------------------------------------------------------
func _kachel_probe(img: Image, kk: int, kf: int, pp: int) -> Dictionary:
	# v1.77 (B): grobe Fuge gegen die KACHELFLÄCHE messen. Achtung: seit der feinen
	# Stufe darf die Bezugsflaeche nicht mehr "kk/2" sein - dort liegt jetzt eine
	# feine Fugenlinie, und der Vergleich misst dann Fuge gegen Fuge (Ergebnis war
	# 5,2 statt 13,7). Bezug = alle Tiles im Block, die auf KEINER Fuge liegen.
	var w: int = img.get_width()
	var h: int = img.get_height()
	var tx_n: int = int(w / pp)
	var ty_n: int = int(h / pp)
	var f_sum := 0.0
	var f_n := 0
	var m_sum := 0.0
	var m_n := 0
	for ty in range(int(ty_n / 4), int(ty_n * 3 / 4)):
		var py: int = ty * pp + int(pp / 2)
		for tx in range(int(tx_n / 4), int(tx_n * 3 / 4)):
			if kf > 0 and tx % kf == 0 and tx % kk != 0:
				continue      # feine Linie zaehlt nicht zur Flaeche
			if kf > 0 and ty % kf == 0 and ty % kk != 0:
				continue
			var px: int = tx * pp + int(pp / 2)
			var l: float = _diag_lum(img.get_pixel(px, py))
			if tx % kk == 0:
				f_sum += l
				f_n += 1
			else:
				m_sum += l
				m_n += 1
	var lf: float = f_sum / maxf(1.0, float(f_n))
	var lm: float = m_sum / maxf(1.0, float(m_n))
	return { "fuge": lf, "mitte": lm, "delta": absf(lf - lm), "n": f_n + m_n }


func _kachel_probe_fein(img: Image, kk: int, kf: int, pp: int) -> Dictionary:
	# v1.77 (B): feine Stufe messen. Positionen, die auf der GROBEN Fuge liegen,
	# werden ausgeklammert - sonst misst man die tiefe Fuge mit und die Zahl luegt.
	var w: int = img.get_width()
	var h: int = img.get_height()
	var tx_n: int = int(w / pp)
	var ty_n: int = int(h / pp)
	var f_sum := 0.0
	var f_n := 0
	var m_sum := 0.0
	var m_n := 0
	for ty in range(int(ty_n / 4), int(ty_n * 3 / 4)):
		if ty % kk == 0 or ty % kf == 0:
			continue
		var py: int = ty * pp + int(pp / 2)
		for tx in range(int(tx_n / 4), int(tx_n * 3 / 4)):
			if tx % kk == 0:
				continue
			var px: int = tx * pp + int(pp / 2)
			var l: float = _diag_lum(img.get_pixel(px, py))
			if tx % kf == 0:
				f_sum += l
				f_n += 1
			else:
				m_sum += l
				m_n += 1
	var lf: float = f_sum / maxf(1.0, float(f_n))
	var lm: float = m_sum / maxf(1.0, float(m_n))
	return { "fuge": lf, "mitte": lm, "delta": absf(lf - lm), "n": f_n + m_n }


func _kachel_varianz(img: Image, kk: int, pp: int) -> Dictionary:
	# Mittlere Helligkeit je Kachelblock im mittleren Bildbereich -> Streuung in %
	var w: int = img.get_width()
	var h: int = img.get_height()
	var tx_n: int = int(w / pp)
	var ty_n: int = int(h / pp)
	var lo := 999.0
	var hi := -1.0
	for by in range(int(ty_n / 4), int(ty_n * 3 / 4) - kk, kk):
		for bx in range(int(tx_n / 4), int(tx_n * 3 / 4) - kk, kk):
			var s := 0.0
			var n := 0
			for yy in range(by + 1, mini(by + kk, ty_n)):
				for xx in range(bx + 1, mini(bx + kk, tx_n)):
					s += _diag_lum(img.get_pixel(xx * pp + int(pp / 2), yy * pp + int(pp / 2)))
					n += 1
			if n <= 0:
				continue
			var a: float = s / float(n)
			lo = minf(lo, a)
			hi = maxf(hi, a)
	if hi < 0.0:
		return { "min": 0.0, "max": 0.0, "prozent": 0.0 }
	var mitte: float = (lo + hi) * 0.5
	return { "min": lo, "max": hi, "prozent": 100.0 * (hi - lo) / maxf(1.0, mitte) }


func _kachel177() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v177_kacheln")
	gm.set("game_mode", 0)
	for mid in ["earth", "mars", "volt"]:
		gm.set("active_map", str(mid))
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.1).timeout
		var mg = gm.get("map_generator")
		if mg == null:
			print("[KACHEL177][FEHLER] biom=%s map_generator fehlt" % str(mid))
			gm.call("quit_to_menu")
			await get_tree().create_timer(0.4).timeout
			continue
		mg.call("set_season", "spring", false)
		await get_tree().create_timer(0.5).timeout
		var info: Dictionary = mg.call("kachel_info")
		var kk: int = int(info.get("kk", 16))
		var pp: int = int(info.get("pp", 9))
		var spr: Sprite2D = mg.get("base_sprite") as Sprite2D
		if spr == null or spr.texture == null:
			print("[KACHEL177][FEHLER] biom=%s kein base_sprite" % str(mid))
		else:
			var img: Image = spr.texture.get_image()
			var kf: int = int(info.get("kf", 0))
			var pr: Dictionary = _kachel_probe(img, kk, kf, pp)
			var prf: Dictionary = _kachel_probe_fein(img, kk, kf, pp) if kf > 0 else {"delta": 0.0, "fuge": 0.0, "mitte": 0.0, "n": 0}
			var va: Dictionary = _kachel_varianz(img, kk, pp)
			var ok: bool = float(pr["delta"]) >= 8.0 and float(pr["delta"]) <= 26.0
			var okf: bool = kf == 0 or (float(prf["delta"]) >= 3.0 and float(prf["delta"]) <= 14.0)
			print("[KACHEL177][PROBE] biom=%s muster=%s kachel=%dpx kk=%d pp=%d fuge=%.1f mitte=%.1f delta=%.1f soll=8..26 ok=%s var_prozent=%.1f messpunkte=%d" % [
				str(mid), str(info.get("muster", "?")), int(info.get("kachel_px", 0)), kk, pp,
				float(pr["fuge"]), float(pr["mitte"]), float(pr["delta"]), str(ok),
				float(va["prozent"]), int(pr["n"])])
			print("[KACHEL177][PROBE][FEIN] biom=%s fein=%dpx delta=%.1f soll=3..14 ok=%s messpunkte=%d" % [
				str(mid), int(info.get("fein_px", 0)), float(prf["delta"]), str(okf), int(prf["n"])])
			# Raster-Knoten darf nicht existieren
			print("[KACHEL177][RASTER] biom=%s grid_sprite=%s" % [
				str(mid), str(mg.get("grid_sprite") != null)])
			img.save_png(SHOT_DIR + "v177_kacheln/%s_tex.png" % str(mid))
			# 2x-Zoom auf einen Ausschnitt in der Bildmitte (480 px Quelle)
			var cw: int = mini(480, img.get_width())
			var chh: int = mini(480, img.get_height())
			var crop: Image = img.get_region(Rect2i(int(img.get_width() / 2) - int(cw / 2), int(img.get_height() / 2) - int(chh / 2), cw, chh))
			crop.resize(cw * 2, chh * 2, Image.INTERPOLATE_NEAREST)
			crop.save_png(SHOT_DIR + "v177_kacheln/%s_zoom2x.png" % str(mid))
			print("[SHOT] %s v177_kacheln/%s_tex.png + _zoom2x.png (%dx%d)" % [
				SHOT_DIR, str(mid), img.get_width(), img.get_height()])
		# Bodenbild ohne HUD/Props: alles unter dem Map-Generator ausser dem Boden aus,
		# HUD direkt am Knoten (die CanvasLayer-Sperre griff nicht, Beleg: erster Versuch
		# zeigte Herzen und Waffenkasten im Bild).
		for o in (mg.get("obstacles") as Array):
			if is_instance_valid(o) and o is CanvasItem:
				(o as CanvasItem).visible = false
		for g in ["monsters", "chests", "items"]:
			for n in get_tree().get_nodes_in_group(g):
				if is_instance_valid(n) and n is CanvasItem:
					(n as CanvasItem).visible = false
		for ch in (mg as Node).get_children():
			if ch is CanvasItem and ch != spr:
				(ch as CanvasItem).visible = false
		# Alles, was in der Spielwelt liegt (Kisten, Zonen, Kraftfelder), auch aus -
		# sonst steht ein Muenzenkasten oder ein lila Kreis im Bodenbeleg.
		var ys = gm.get("ysort")
		if ys != null and is_instance_valid(ys):
			for ch2 in (ys as Node).get_children():
				# Der Map-Generator haengt SELBST im YSort - er darf nicht mit aus,
				# sonst ist der Boden weg und das Bild wird zur grauen Flaeche.
				if ch2 == mg:
					continue
				if ch2 is CanvasItem:
					(ch2 as CanvasItem).visible = false
		var pl0 = gm.get("player")
		if pl0 != null and is_instance_valid(pl0) and pl0 is CanvasItem:
			(pl0 as CanvasItem).visible = false
		var uim2 = gm.get("ui_manager")
		var hud_c = uim2.get("hud") if uim2 != null else null
		if hud_c is CanvasItem:
			(hud_c as CanvasItem).visible = false
		await get_tree().create_timer(0.4).timeout
		if DisplayServer.get_name() != "headless":
			await _shot("v177_kacheln/%s_boden.png" % str(mid))
		gm.call("quit_to_menu")
		await get_tree().create_timer(0.5).timeout
	print("[KACHEL177][ENDE] biome=earth,mars,volt")


# ---------------------------------------------------------------
# E — Waffenanzeige / G — Rundenzahl
# ---------------------------------------------------------------
func _waffen_messung(tag: String) -> void:
	var uim = gm.get("ui_manager")
	var wr: GridContainer = uim.get("weapon_row") as GridContainer
	if wr == null:
		print("[HUD][WAFFEN][FEHLER] tag=%s weapon_row fehlt" % tag)
		return
	var kinder: int = wr.get_child_count()
	var sichtbar: int = 0
	for c in wr.get_children():
		if c is CanvasItem and (c as CanvasItem).is_visible_in_tree():
			sichtbar += 1
	var ms: Vector2 = wr.get_combined_minimum_size()
	var gr: Vector2 = wr.size
	var grr: Rect2 = wr.get_global_rect()
	var draussen: int = 0
	var kleinstes: int = 9999
	var eltern_kleiner: bool = false
	var kn: Node = wr.get_parent()
	while kn != null and kn is Control:
		var pr: Rect2 = (kn as Control).get_global_rect()
		if pr.size.x + 0.5 < grr.size.x:
			eltern_kleiner = true
		kn = kn.get_parent()
	for c in wr.get_children():
		if not (c is Control):
			continue
		var cr: Rect2 = (c as Control).get_global_rect()
		if cr.position.x < grr.position.x - 1.0 or cr.end.x > grr.end.x + 1.0 or cr.end.y > grr.end.y + 1.0:
			draussen += 1
		if cr.size.x < 4.0 or cr.size.y < 4.0:
			kleinstes = mini(kleinstes, int(cr.size.x))
	var abgeschnitten: bool = draussen > 0 or eltern_kleiner or sichtbar < kinder
	# v1.77 (E): Wer liegt UEBER der Waffenzeile? Ein Knoten, der sie halb verdeckt,
	# ist die Ursache fuer "die Haelfte ist nicht sichtbar".
	var ueberlappt: Array = []
	var hudroot: Control = uim.get("hud") as Control
	if hudroot != null:
		for c2 in hudroot.get_children():
			if not (c2 is Control) or c2 == wr:
				continue
			if not (c2 as CanvasItem).visible:
				continue
			var cr2: Rect2 = (c2 as Control).get_global_rect()
			if cr2.intersects(grr):
				var fl: float = cr2.intersection(grr).get_area() / maxf(1.0, grr.get_area()) * 100.0
				ueberlappt.append("%s=%.0f%%" % [str(c2.name), fl])
	print("[HUD][WAFFEN] tag=%s kinder=%d sichtbar=%d min_size=%dx%d groesse=%dx%d rect=%d,%d,%dx%d draussen=%d eltern_kleiner=%s abgeschnitten=%s ueberdeckt_von=%s viewport=%dx%d" % [
		tag, kinder, sichtbar, int(ms.x), int(ms.y), int(gr.x), int(gr.y),
		int(grr.position.x), int(grr.position.y), int(grr.size.x), int(grr.size.y),
		draussen, str(eltern_kleiner), "ja" if abgeschnitten else "nein", str(ueberlappt),
		int(get_viewport().get_visible_rect().size.x), int(get_viewport().get_visible_rect().size.y)])


func _hud177() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	var uim = gm.get("ui_manager")
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v177_waffen")
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v177_runden")
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.6).timeout
	var pl = gm.get("player")
	if pl == null or not is_instance_valid(pl):
		print("[HUD177][FEHLER] kein Spieler")
		return
	var stufen: Array = [
		["1_waffe", []],
		["2_waffen", ["weapon_shotgun"]],
		["3_waffen", ["weapon_machine"]],
		["4_waffen", ["weapon_laser"]],
		["5_waffen", ["weapon_revolver"]],
	]
	for e in stufen:
		for w in (e[1] as Array):
			pl.call("add_weapon", str(w))
		uim.call("refresh_weapon_hud", pl.call("get_owned_weapons"), pl.call("get_weapon_key"))
		await get_tree().create_timer(0.25).timeout
		await get_tree().process_frame
		_waffen_messung(str(e[0]))
		var wr: GridContainer = uim.get("weapon_row") as GridContainer
		if wr != null and DisplayServer.get_name() != "headless":
			var pr: Rect2 = (wr.get_parent().get_parent() as Control).get_global_rect()
			await _shot_crop("v177_waffen/%s.png" % str(e[0]), pr)
	# E: Zustand "halb leeres Magazin" - dabei wird die Nachlade-Zeile eingeblendet.
	# Genau dieser Zustand war in der Meldung genannt ("auch bei halber Munition").
	uim.call("update_reload_indicator", 0.5, "NACHLADEN 1.2s")
	await get_tree().create_timer(0.3).timeout
	var rr: HBoxContainer = uim.get("reload_row") as HBoxContainer
	if rr != null:
		var rrr: Rect2 = rr.get_global_rect()
		var rrms: Vector2 = rr.get_combined_minimum_size()
		print("[HUD][WAFFEN] tag=halb_munition kinder=%d groesse=%dx%d min_size=%dx%d sichtbar=%s" % [
			rr.get_child_count(), int(rrr.size.x), int(rrr.size.y),
			int(rrms.x), int(rrms.y), str(rr.is_visible_in_tree())])
	if DisplayServer.get_name() != "headless":
		var wr2: GridContainer = uim.get("weapon_row") as GridContainer
		if wr2 != null:
			var pr2: Rect2 = (wr2.get_parent().get_parent() as Control).get_global_rect()
			await _shot_crop("v177_waffen/halb_munition.png", Rect2(pr2.position - Vector2(60, 20), pr2.size + Vector2(120, 40)))
	_waffen_messung("halb_munition")
	# G: Rundenzahl - RUNDEN-Modus
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.8).timeout
	_diag_bild_aus()
	gm.set("game_mode", 2)
	gm.call("set_round_difficulty", "normal")
	gm.call("start_game", false, false)
	for i in range(4):
		await get_tree().create_timer(0.45).timeout
		await _shot("v177_runden/banner_%d.png" % i)
	await get_tree().create_timer(0.4).timeout
	var wl: Label = uim.get("wave_label") as Label
	var wp: Label = uim.get("wave_preview") as Label
	var rb: Label = uim.get("round_banner") as Label
	print("[HUD][RUNDE] wave_label=\"%s\" sichtbar=%s | wave_preview=\"%s\" sichtbar=%s | round_banner=\"%s\" sichtbar=%s" % [
		str(wl.text) if wl != null else "-", str(wl != null and wl.visible),
		str(wp.text) if wp != null else "-", str(wp != null and wp.visible),
		str(rb.text) if rb != null else "-", str(rb != null and rb.visible)])
	var rm = gm.get("rounds_mode")
	if rm != null:
		print("[HUD][RUNDE] round_no=%d intermission=%s" % [
			int(rm.get("round_no")), str(rm.get("intermission"))])
	if DisplayServer.get_name() != "headless":
		await _shot("v177_runden/hud_runde_start.png")
		await get_tree().create_timer(2.5).timeout
		await _shot("v177_runden/hud_runde_lauf.png")
	print("[HUD177][ENDE]")


# ---------------------------------------------------------------
# F — Englisch: alle Seiten
# ---------------------------------------------------------------
func _ist_deutsch(t: String) -> bool:
	var s := " " + t.to_lower() + " "
	for w in ["ä", "ö", "ü", "ß"]:
		if s.contains(w):
			return true
	for w in [" und ", " nicht ", " ohne ", " mit ", " der ", " die ", " das ", " den ", " dem ",
			" von ", " ein ", " eine ", " einen ", " unter ", " ueber ",
			"erreichen", "besiegen", " ueberstehen", " sammeln", " erledigen", " legen ",
			" runden", " stufe", " trank", " waffe", " karte", " leben", " schild",
			" muenzen", " zurueck", "volle ", " ohne ", "objekte", "niedrig", "hoch =", "trefferchance", "einsatz",
			"musik", "soundeffekt", "bildschirm", "effekte"]:
		if s.contains(w):
			return true
	if s.strip_edges().ends_with(" an") or s.strip_edges().ends_with(" aus"):
		return true
	return false


func _sammle_deutsch(n: Node, out: Array) -> void:
	var txt := ""
	if n is Label:
		txt = (n as Label).text
	elif n is Button:
		txt = (n as Button).text
	if txt != "" and _ist_deutsch(txt):
		out.append(txt.replace("\n", " / "))
	for c in n.get_children():
		_sammle_deutsch(c, out)


# ---------------------------------------------------------------
# v1.78 — Mars-Orte, Mobil-Shop
#   COMIC_LANTEST=orte178      -> Dach, Tuer, Innenraum, Shop, Screenshots
# ---------------------------------------------------------------
func _orte178() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.set("active_map", "mars")
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.4).timeout
	var os = gm.get("orte")
	if os == null or not is_instance_valid(os):
		print("[ORTE178][FEHLER] kein Orte-Knoten")
		return
	var n: int = (os.get("orte") as Array).size()
	print("[ORTE178][BAU] orte=%d innen=%d" % [n, (os.get("innen_rechtecke") as Array).size()])
	# Shop: nur Verbrauchsgüter
	var off: Array = gm.call("mobile_offers")
	var ids: Array = []
	for e in off:
		ids.append(str(e["id"]))
	var fremd: int = 0
	for e2 in off:
		if not ["potion", "bomb", "freeze_plus"].has(str(e2["id"])):
			fremd += 1
	print("[ORTE178][SHOP] angebote=%d ids=%s fremd=%d" % [off.size(), str(ids), fremd])
	var pl = gm.get("player")
	var alt_gold: int = int(gm.get("coins"))
	gm.set("coins", 9999)
	gm.set("slot_coins", {0: 9999, 1: 9999})
	var k1: Dictionary = gm.call("buy_mobile", "potion")
	var k2: Dictionary = gm.call("buy_mobile", "weapon")
	print("[ORTE178][KAUF] potion_ok=%s weapon_ok=%s grund=%s gold=%d (vorher %d)" % [
		str(k1.get("ok", false)), str(k2.get("ok", false)), str(k2.get("grund", "-")),
		int(gm.get("coins")), alt_gold])
	# Terminal der Sondenstation: Shop oeffnen (Beleg fuer A + B)
	var sonde: Dictionary = {}
	for e3 in (os.get("orte") as Array):
		if bool((e3 as Dictionary).get("shop", false)):
			sonde = e3
			break
	if not sonde.is_empty() and pl != null and is_instance_valid(pl):
		var sr: Rect2 = sonde["innen"]
		(pl as Node2D).global_position = sr.get_center()
		await get_tree().create_timer(0.5).timeout
		var offen: bool = bool(gm.get("ui_manager").get("mobile_shop_open"))
		print("[ORTE178][TERMINAL] ort=%s shop_offen=%s" % [str(sonde["id"]), str(offen)])
		if DisplayServer.get_name() != "headless":
			await _shot("v178_orte/shop_offen.png")
		gm.call("close_mobile_shop")
		await get_tree().create_timer(0.3).timeout
	# Tuer: hinein und wieder heraus
	var erster: Dictionary = (os.get("orte") as Array)[0]
	var innen: Rect2 = erster["innen"]
	if pl != null and is_instance_valid(pl):
		(pl as Node2D).global_position = innen.get_center()
		await get_tree().create_timer(0.4).timeout
		var dach: Sprite2D = erster["dach"]
		print("[ORTE178][DACHDRAUSSEN] ort=%s alpha=%.2f betreten=%s" % [
			str(erster["id"]), dach.modulate.a, str(erster["betreten"])])
		if DisplayServer.get_name() != "headless":
			await _shot("v178_orte/innen_%s.png" % str(erster["id"]))
		(pl as Node2D).global_position = innen.get_center() + Vector2(0, 900)
		await get_tree().create_timer(0.4).timeout
		print("[ORTE178][DACHZU] ort=%s alpha=%.2f betreten=%s" % [
			str(erster["id"]), dach.modulate.a, str(erster["betreten"])])
	# Uebersicht: Dach sichtbar von aussen (Naehe muss in das Sichtfeld passen:
	# bei Kamera-Zoom ~1,6 sind das ~330 px Welt-Hoehe bis zum Bildrand)
	if pl != null and is_instance_valid(pl):
		(pl as Node2D).global_position = (erster["rect"] as Rect2).get_center() + Vector2(0, 170)
	await get_tree().create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v178_orte")
		await _shot("v178_orte/dach_%s.png" % str(erster["id"]))
	print("[ORTE178][ENDE] orte=%d" % n)


func _bombe178() -> void:
	# v1.78 (C1): Granatwerfer im echten Spiel - wirft, Zuender laeuft, Explosion.
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.set("active_map", "mars")
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.2).timeout
	var pl = gm.get("player")
	if pl == null or not is_instance_valid(pl):
		print("[BOMBE178][FEHLER] kein Spieler")
		return
	var m = gm.call("spawn_monster_at", (pl as Node2D).global_position + Vector2(280, 0), 35, false)
	await get_tree().create_timer(0.4).timeout
	if m != null and is_instance_valid(m):
		print("[BOMBE178][SPAWN] typ=%s hp=%d pos=%s" % [
			str(m.call("get", "type")), int(m.get("current_health")), str((m as Node2D).global_position.round())])
	# Warten: Wurf (nach ~1 s), Flug ~1.1 s, Zuendung 1.8 s
	for i in range(5):
		await get_tree().create_timer(0.9).timeout
		if DisplayServer.get_name() != "headless" and i == 2:
			await _shot("v178_monster/bombe_zuender.png")
		if m == null or not is_instance_valid(m):
			print("[BOMBE178][INFO] monster weg nach %.1fs" % (0.9 * float(i + 1)))
			break
	print("[BOMBE178][ENDE]")


func _monster178() -> void:
	# v1.78 (C2): die vier neuen Mars-Monster im echten Spiel - Angriff belegen.
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.set("active_map", "mars")
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.2).timeout
	var pl = gm.get("player")
	if pl == null or not is_instance_valid(pl):
		print("[MONSTER178][FEHLER] kein Spieler")
		return
	var jobs: Array = [
		[36, "wurm"], [37, "polyp"], [38, "zieler"], [39, "titan"],
	]
	for j in jobs:
		var t: int = int(j[0])
		var nm: String = str(j[1])
		# Spieler kann durch den vorherigen Test gestorben sein - neu holen und
		# heilen, sonst laeuft der Test in einen Cast auf ein freies Objekt.
		pl = gm.get("player")
		if pl == null or not is_instance_valid(pl):
			print("[MONSTER178][INFO] spieler weg, run neu")
			gm.call("start_game", false, false)
			await get_tree().create_timer(1.2).timeout
			pl = gm.get("player")
		if pl == null or not is_instance_valid(pl):
			print("[MONSTER178][FEHLER] kein Spieler nach Neustart")
			return
		if pl.has_method("heal"):
			pl.call("heal", 99)
		var nah: bool = (t == 37 or t == 39)   # Polyp-Feld 120 px, Titan-Schlag 150 px
		var pos: Vector2 = (pl as Node2D).global_position + Vector2(90.0 if nah else 210.0, 0)
		var m = gm.call("spawn_monster_at", pos, t, false)
		await get_tree().create_timer(0.3).timeout
		var hp: int = 0
		if m != null and is_instance_valid(m):
			hp = int(m.get("current_health"))
		print("[MONSTER178][SPAWN] name=%s typ=%d hp=%d" % [nm, t, hp])
		# auf den Angriff warten (laengste Ladezeit 4.6 s beim Wurm)
		await get_tree().create_timer(5.0).timeout
		if m != null and is_instance_valid(m):
			(m as Node).queue_free()
		await get_tree().create_timer(0.3).timeout
		if DisplayServer.get_name() != "headless":
			await _shot("v178_monster/%s.png" % nm)
	print("[MONSTER178][ENDE]")


func _en177() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	var uim = gm.get("ui_manager")
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v177_en")
	Loc.set_lang("en")
	gm.set("unlocked_maps", ["earth", "mars", "volt"])
	gm.set("active_map", "earth")
	var seiten: Array = [
		["01_start", "", ""],
		["02_karten", "_open_maps_page", "maps_page"],
		["03_charakter", "_open_char_page", "char_page"],
		["04_shop", "_open_chest_page", "chest_page"],
		["05_sammlung", "show_collection", "collection_page"],
		["06_challenges", "_open_challenge_page", "challenge_page"],
		["07_level", "_open_level_page", "level_page"],
		["08_bestenliste", "_open_lb_page", "lb_page"],
		["09_einstellungen", "_open_settings_page", "settings_page"],
		["10_info", "_open_info_page", "info_page"],
		["11_statistik", "_open_stats_page", "stats_page"],
	]
	for s in seiten:
		var name: String = str(s[0])
		var fn: String = str(s[1])
		uim.call("show_start_screen")
		await get_tree().create_timer(0.25).timeout
		if fn != "" and uim.has_method(fn):
			uim.call(fn)
			await get_tree().create_timer(0.6).timeout
		Loc.apply_tree(uim)
		await get_tree().process_frame
		await get_tree().process_frame
		var fehlt: int = Loc.check_tree(uim, name)
		# v1.77 (F): Reste pruefen. check_tree erkennt nur, was ganz fehlt - ein Text,
		# dessen ANFANG eine Prefix-Regel trifft, gilt als uebersetzt und bleibt
		# halb deutsch ("Wave 10 in unter 6:00 Minuten erreichen"). Das ist die
		# eigentliche Luecke, deshalb wird hier der ganze Baum nach deutschen
		# Woertern abgesucht.
		var reste: Array = []
		_sammle_deutsch(uim, reste)
		print("[EN177][SEITE] name=%s fehlt=%d deutsch_reste=%d" % [name, fehlt, reste.size()])
		for r in reste:
			print("[EN177][DEUTSCH] seite=%s text=\"%s\"" % [name, str(r)])
		if DisplayServer.get_name() != "headless":
			await _shot("v177_en/%s.png" % name)
		uim.call("_close_pages")
		await get_tree().create_timer(0.2).timeout
	print("[EN177][MISSING] gesamt=%d" % Loc.missing_count())
	Loc.dump_missing()
	Loc.set_lang("de")
	uim.call("show_start_screen")
	Loc.apply_tree(uim)
	print("[EN177][ENDE] zurueck auf deutsch lang=%s" % Loc.lang)


func _boot178() -> void:
	# v1.78: Der Pruef-Agent hat gemeldet, dass ein `await` in _create_start_screen
	# die Coroutine dazu brachte, am Ende start_screen.hide() auszufuehren - nachdem
	# build_ui sie schon gezeigt hatte. Dieser Modus prueft den nackten Boot:
	# er ruft NICHTS selbst auf und schaut nur, ob die Startseite von allein steht.
	for i in range(180):
		await get_tree().process_frame
	var uim = gm.get("ui_manager") if gm.get("ui_manager") != null else gm.find_child("UIManager", true, false)
	if uim == null:
		print("[BOOT178][FEHLER] kein UIManager")
		return
	var ss = uim.get("start_screen")
	var sichtbar: bool = false
	var karten: int = 0
	var kinder: int = 0
	if ss != null and is_instance_valid(ss):
		sichtbar = (ss as Control).visible
		kinder = (ss as Node).get_child_count()
	var mr = uim.get("_start_mid_row")
	if mr != null and is_instance_valid(mr):
		karten = (mr as Node).get_child_count()
	print("[BOOT178] start_sichtbar=%s kinder=%d karten=%d" % [str(sichtbar), kinder, karten])
	if DisplayServer.get_name() != "headless":
		await _shot("v179_boot/start_ohne_harness.png")
		print("[BOOT178][BILD] geschrieben")


func _saison180() -> void:
	# v1.80 (A): Beleg, dass die Jahreszeiten nur auf der Erde wirken und Mars
	# eigene Zustaende hat (kein Schnee).
	var plan: Array = [
		["earth", "spring"], ["earth", "summer"], ["earth", "autumn"], ["earth", "winter"],
		["mars", "klar"], ["mars", "sturm"], ["mars", "daemmerung"],
		["volt", "sturm"], ["volt", "blackout"],
	]
	# Alle Jahreszeiten/Zustaende freischalten, sonst verweigert set_active_season
	# den Wechsel (Erde-Sommer/Herbst/Winter kosten Gold).
	var u = gm.get("season_unlocks")
	if u is Dictionary:
		(u as Dictionary)["earth"] = ["spring", "summer", "autumn", "winter"]
		(u as Dictionary)["mars"] = ["klar", "sturm", "daemmerung"]
		(u as Dictionary)["volt"] = ["sturm", "ueberlast", "blackout", "nebel"]
	for e in plan:
		var planet: String = str(e[0])
		var sid: String = str(e[1])
		if gm.has_method("quit_to_menu"):
			gm.call("quit_to_menu")
			await get_tree().create_timer(0.4).timeout
		gm.set("active_map", planet)
		var asn = gm.get("active_season")
		if asn is Dictionary:
			(asn as Dictionary)[planet] = sid
		gm.set("game_mode", 0)
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.4).timeout
		var mg = gm.get("map_generator")
		var biom: String = str(gm.get("biome_id"))
		var lauf: String = ""
		var props: int = 0
		if mg != null and is_instance_valid(mg):
			lauf = str(mg.get("season_id"))
			var obs = mg.get("obstacles")
			if obs != null:
				props = (obs as Array).size()
		# v1.80 (A3/A4): zaehlen, welche Props wirklich auf der Karte stehen
		var kakteen: int = 0
		var kuerbisse: int = 0
		var baeume: int = 0
		if mg != null and is_instance_valid(mg):
			var kakt_tex = TextureManager.get_texture("cactus")
			var kuerb_tex = TextureManager.get_texture("kuerbis")
			for o in (mg.get("obstacles") as Array):
				if not is_instance_valid(o) or not (o is Sprite2D):
					continue
				var tx = (o as Sprite2D).texture
				if tx == kakt_tex:
					kakteen += 1
				elif tx == kuerb_tex:
					kuerbisse += 1
				elif tx != null and kakt_tex != null:
					baeume += 1
		print("[SAISON180] planet=%s saison=%s biom=%s lauf=%s props=%d kakteen=%d kuerbis=%d andere=%d" % [
			planet, sid, biom, lauf, props, kakteen, kuerbisse, baeume])
		if DisplayServer.get_name() != "headless":
			await _shot("v180_saison/%s_%s.png" % [planet, sid])
	print("[SAISON180][ENDE]")


func _gear180() -> void:
	# v1.80 (C): Beleg, dass das Zahnrad auf offenen Seiten verschwindet.
	for _f in range(20):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	if uim == null:
		print("[GEAR180][FEHLER] kein UIManager")
		return
	var ss = uim.get("start_screen")
	var g = (ss as Node).find_child("GearButton", true, false) if ss != null else null
	print("[GEAR180][START] vorhanden=%s sichtbar=%s" % [str(g != null), str((g as Control).visible if g != null else false)])
	uim.call("_open_char_page")
	await get_tree().create_timer(0.3).timeout
	print("[GEAR180][CHAR] sichtbar=%s" % str((g as Control).visible if g != null else false))
	uim.call("_close_pages")
	await get_tree().create_timer(0.3).timeout
	print("[GEAR180][ZURUECK] sichtbar=%s" % str((g as Control).visible if g != null else false))


func _boden180() -> void:
	# v1.80: Warum ist der Mars-Boden grau? Vier Zustaende, vier Bilder.
	for _f in range(10):
		await get_tree().process_frame
	var u = gm.get("season_unlocks")
	if u is Dictionary:
		(u as Dictionary)["mars"] = ["klar", "staub", "daemmerung"]
	# v1.80: Optional nur EIN Zustand je Prozess (COMIC_ZUSTAND=klar) - damit ist
	# ausgeschlossen, dass der erste Aufbau die folgenden verfaelscht.
	var _nur: String = OS.get_environment("COMIC_ZUSTAND")
	var _liste: Array = ["klar", "staub", "daemmerung"]
	if _nur != "":
		_liste = [_nur]
	for sid in _liste:
		if gm.has_method("quit_to_menu"):
			gm.call("quit_to_menu")
			await get_tree().create_timer(0.3).timeout
		gm.set("active_map", "mars")
		var asn = gm.get("active_season")
		if asn is Dictionary:
			(asn as Dictionary)["mars"] = sid
		gm.set("game_mode", 0)
		gm.call("start_game", false, false)
		# v1.80: 2,5 s statt 1,4 - der ERSTE Kartenaufbau (Cache leer) braucht laenger,
		# dadurch war der erste Screenshot grau und die folgenden rot.
		await get_tree().create_timer(2.5).timeout
		var mg = gm.get("map_generator")
		var biom: String = str(gm.get("biome_id"))
		var lauf: String = str(mg.get("season_id")) if mg != null else "?"
		# v1.80: Grauschleier-Test - Lichtschicht aus, Ambient neutral.
		# v1.80: Lichtschicht direkt im Baum suchen - der Variablenname im
		# game_manager ist nicht "licht_rig", deshalb lief der Test vorher ins Leere.
		var lr = null
		var amb_c: String = "?"
		if lr != null and is_instance_valid(lr):
			var amb = lr.get("ambient")
			if amb != null:
				amb_c = "#" + (amb as CanvasModulate).color.to_html(false)
		print("[BODEN180] zustand=%s biom=%s lauf=%s ambient=%s" % [sid, biom, lauf, amb_c])
		# v1.80: Was ist im Bild, was auf dem Schirm? Und was liegt ueber dem Boden?
		if mg != null and is_instance_valid(mg):
			var bs = mg.get("base_sprite")
			if bs != null and is_instance_valid(bs):
				var bt = (bs as Sprite2D).texture
				if bt != null:
					var bim: Image = bt.get_image()
					var px: Color = bim.get_pixel(bim.get_width() / 2, bim.get_height() / 2)
					print("[BODEN180][TEX] groesse=%dx%d mitte=#%s modul=#%s" % [
						bim.get_width(), bim.get_height(), px.to_html(false),
						(bs as Sprite2D).modulate.to_html(false)])
					var sp2 := bs as Sprite2D
					print("[BODEN180][SPRITE] sichtbar=%s z=%d z_rel=%s pos=%s skala=%s material=%s im_baum=%s" % [
						str(sp2.visible), sp2.z_index, str(sp2.z_as_relative),
						str(sp2.position.round()), str(sp2.scale.round()),
						str(sp2.material != null), str(sp2.is_inside_tree())])
					# Test 1: z absolut
					sp2.z_as_relative = false
					sp2.z_index = -10
					# Test 2: ganz nach vorne - wird der Boden dann gezeichnet?
					sp2.z_index = 50
					await get_tree().create_timer(0.2).timeout
					if DisplayServer.get_name() != "headless":
						await _shot("v180_boden/%s_z50.png" % sid)
					sp2.z_index = -10
					# Test 2: Shader-Material abnehmen - verhindert es die Zeichnung?
					sp2.material = null
					await get_tree().create_timer(0.2).timeout
					if DisplayServer.get_name() != "headless":
						await _shot("v180_boden/%s_ohne_shader.png" % sid)
					print("[BODEN180][TEST] ohne_shader geschossen=%s" % sid)
			# Wer zeichnet ueber dem Boden (z > -10) und ist sichtbar?
			var ueber: Array = []
			for kind in (mg as Node).get_children():
				if not (kind is CanvasItem):
					continue
				var ci := kind as CanvasItem
				if ci.z_index > -10 and ci.visible:
					ueber.append("%s(z%d)" % [str(ci.name), ci.z_index])
			print("[BODEN180][EBENEN] ueber_boden=%s modul=#%s" % [str(ueber),
				(mg as CanvasItem).modulate.to_html(false)])
		if DisplayServer.get_name() != "headless":
			await _shot("v180_boden/%s.png" % sid)
			var cms: Array = get_tree().root.find_children("*", "CanvasModulate", true, false)
			if cms.size() > 0:
				for cm in cms:
					print("[BODEN180][AMBIENT] node=%s farbe=#%s" % [
						str(cm.name), (cm as CanvasModulate).color.to_html(false)])
					(cm as CanvasModulate).color = Color(1, 1, 1, 1)
				await get_tree().create_timer(0.25).timeout
				await _shot("v180_boden/%s_ohne_licht.png" % sid)


func _volt180() -> void:
	# v1.80: die fuenf Volt-Monster im echten Spiel - spawnen und Angriff belegen.
	for _f in range(12):
		await get_tree().process_frame
	gm.set("active_map", "volt")
	var asn = gm.get("active_season")
	if asn is Dictionary:
		(asn as Dictionary)["volt"] = "sturm"
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.6).timeout
	var pl = gm.get("player")
	if pl == null or not is_instance_valid(pl):
		print("[VOLT180][FEHLER] kein Spieler")
		return
	var jobs: Array = [[40, "grinder", 150.0], [41, "kondensator", 140.0],
		[42, "waechter", 60.0], [43, "geist", 300.0], [44, "ueberlader", 200.0]]
	for j in jobs:
		pl = gm.get("player")
		if pl == null or not is_instance_valid(pl):
			print("[VOLT180][INFO] Spieler weg, Run neu")
			gm.call("start_game", false, false)
			await get_tree().create_timer(1.6).timeout
			pl = gm.get("player")
			if pl == null:
				return
		if pl.has_method("heal"):
			pl.call("heal", 99)
		var t: int = int(j[0])
		var nm: String = str(j[1])
		var ab: float = float(j[2])
		var pos: Vector2 = (pl as Node2D).global_position + Vector2(ab, 0)
		var m = gm.call("spawn_monster_at", pos, t, false)
		await get_tree().create_timer(0.3).timeout
		var hp: int = 0
		if m != null and is_instance_valid(m):
			hp = int(m.get("current_health"))
		print("[VOLT180][SPAWN] name=%s typ=%d hp=%d abstand=%.0f" % [nm, t, hp, ab])
		if j == jobs[0] and DisplayServer.get_name() != "headless":
			await _shot("v181_volt/volt_karte_objekte.png")
		# waehrend der Beobachtung heilen - sonst stirbt der Spieler am Waechter
		for _k in range(11):
			await get_tree().create_timer(0.5).timeout
			var p2 = gm.get("player")
			if p2 != null and is_instance_valid(p2) and p2.has_method("heal"):
				p2.call("heal", 99)
		if m != null and is_instance_valid(m):
			(m as Node).queue_free()
		await get_tree().create_timer(0.3).timeout
	print("[VOLT180][ENDE]")


func _ab180() -> void:
	# v1.80: A/B-Vergleich der Mars-Zustaende im SELBEN Prozess.
	# Nach jedem Bau wird die Bildschirmfarbe an derselben Stelle gemessen.
	for _f in range(12):
		await get_tree().process_frame
	var u = gm.get("season_unlocks")
	if u is Dictionary:
		(u as Dictionary)["mars"] = ["klar", "staub", "daemmerung"]
	gm.set("active_map", "mars")
	gm.set("game_mode", 0)
	var reihenfolge: Array = ["klar", "staub", "klar", "daemmerung", "klar"]
	var erster: bool = true
	for sid in reihenfolge:
		if erster:
			erster = false
		else:
			gm.call("quit_to_menu")
			await get_tree().create_timer(0.35).timeout
		var asn = gm.get("active_season")
		if asn is Dictionary:
			(asn as Dictionary)["mars"] = sid
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.8).timeout
		var mg = gm.get("map_generator")
		var txt: String = "?"
		if mg != null and is_instance_valid(mg):
			var bs = mg.get("base_sprite")
			if bs != null and is_instance_valid(bs) and (bs as Sprite2D).texture != null:
				var im: Image = (bs as Sprite2D).texture.get_image()
				txt = "#" + im.get_pixel(im.get_width() / 2, im.get_height() / 2).to_html(false)
		if DisplayServer.get_name() != "headless":
			var img: Image = get_viewport().get_texture().get_image()
			var px: Color = img.get_pixel(img.get_width() / 2, img.get_height() - 150)
			print("[AB180] saison=%-12s textur=%s schirm=#%s" % [sid, txt, px.to_html(false)])
			# v1.80: Shader vom Boden nehmen und nochmal messen
			if mg != null and is_instance_valid(mg):
				var bs2 = mg.get("base_sprite")
				if bs2 != null and is_instance_valid(bs2):
					# v1.80: Lage und Groesse des Bodens mitschreiben - ist er bei
					# "klar" verschoben oder kleiner, liegt der Messpunkt ausserhalb.
					var kam = get_viewport().get_camera_2d()
					print("[AB180] saison=%-12s sprite pos=%s skala=%s tex=%s kamera=%s" % [
						sid, str((bs2 as Sprite2D).position.round()), str((bs2 as Sprite2D).scale),
						str((bs2 as Sprite2D).texture.get_size()) if (bs2 as Sprite2D).texture != null else "keine",
						str((kam as Node2D).global_position.round()) if kam != null else "keine"])
					(bs2 as Sprite2D).material = null
					await get_tree().create_timer(0.2).timeout
					var img2: Image = get_viewport().get_texture().get_image()
					var px2: Color = img2.get_pixel(img2.get_width() / 2, img2.get_height() - 150)
					print("[AB180] saison=%-12s OHNE_SHADER schirm=#%s" % [sid, px2.to_html(false)])
		else:
			print("[AB180] saison=%-12s textur=%s" % [sid, txt])
	print("[AB180][ENDE]")


# ============================================================
# v1.82 (C) — Boden-Deko je Biom und Grafikstufe zaehlen
# Erwartung nach dem Fix: Stufe 2 hat Sprenkel + Blumen (Erde), Bueschel im
# Winter, Stufe 0 gar nichts. Vorher war blumen=0 auf jedem Biom.
# ============================================================
func _veg182() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.set("game_mode", 0)
	for mid in ["earth", "mars", "volt"]:
		gm.set("active_map", str(mid))
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.0).timeout
		var mg = gm.get("map_generator")
		if mg == null:
			print("[VEG182][FEHLER] biom=%s map_generator fehlt" % str(mid))
			gm.call("quit_to_menu")
			await get_tree().create_timer(0.4).timeout
			continue
		for st in [0, 1, 2]:
			mg.set("detail_level", st)
			mg.call("rebuild_visuals")
			await get_tree().create_timer(0.35).timeout
			if str(mid) == "earth" and st == 2:
				# Belegbild im SOMMER: dort muessen die Blumen stehen
				mg.call("set_season", "summer", false)
				await get_tree().create_timer(0.5).timeout
				mg.call("rebuild_visuals")
				await get_tree().create_timer(0.4).timeout
				DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v182_boden")
				await _shot("v182_boden/erde_sommer.png")
		# Saisonwechsel: Winter muss Bueschel haben, aber keine Blumen
		mg.set("detail_level", 2)
		mg.call("set_season", "winter", false)
		await get_tree().create_timer(0.6).timeout
		gm.call("quit_to_menu")
		await get_tree().create_timer(0.4).timeout
	print("[VEG182][ENDE] fertig")


# ============================================================
# v1.82 (A) — Volt: Generatoren, Schaltschrank, Blackout
# ============================================================
func _volt182() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.set("game_mode", 0)
	gm.set("active_map", "volt")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.2).timeout
	var vf = gm.get("volt_felder")
	if vf == null:
		print("[VOLT182][FEHLER] volt_felder fehlt")
		gm.call("quit_to_menu")
		await get_tree().create_timer(0.4).timeout
		return
	print("[VOLT182][BERICHT] %s" % str(vf.call("bericht")))
	var gens: Array = vf.get("generatoren")
	print("[VOLT182][ANZAHL] generatoren=%d im_baum=%s" % [
		gens.size(), str((gens.size() > 0 and (gens[0]["body"] as Node).is_inside_tree()))])
	print("[VOLT182][SCHRANK] pos=%s benutzt=%s" % [
		str((vf.get("schrank_pos") as Vector2).round()), str(vf.get("schrank_benutzt"))])
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v182_volt")
	await _shot("v182_volt/generatoren.png")
	# v1.82 (A5): Belegbilder der drei Volt-Orte - VOR dem Blackout, damit das
	# Bild nicht vom Sichtkreis verdunkelt wird.
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v182_volt_orte")
	var pl2 = gm.get("player")
	var orte_liste: Array = [
		["umspannwerk", Vector2(24, 20)],
		["relaisstation", Vector2(88, 24)],
		["werkstatt", Vector2(70, 54)],
	]
	for o in orte_liste:
		var tp: Vector2 = o[1]
		if pl2 != null and is_instance_valid(pl2):
			(pl2 as Node2D).global_position = tp * 32.0 + Vector2(80.0, 230.0)
		await get_tree().create_timer(0.9).timeout
		await _shot("v182_volt_orte/%s.png" % str(o[0]))
	if pl2 != null and is_instance_valid(pl2):
		(pl2 as Node2D).global_position = Vector2(24.0, 20.0) * 32.0 + Vector2(80.0, 96.0)
	await get_tree().create_timer(1.0).timeout
	print("[VOLT182][INNEN] gesperrt=%s pos=%s" % [
		str(gm.call("ort_gesperrt", (pl2 as Node2D).global_position)),
		str((pl2 as Node2D).global_position.round())])
	if pl2 != null and is_instance_valid(pl2):
		(pl2 as Node2D).global_position = Vector2(1920.0, 1280.0)
	await get_tree().create_timer(0.6).timeout
	# Jeder Generator bekommt genau GEN_HP Treffer.
	var treffer: int = 0
	for g in gens:
		var body = g.get("body")
		if body == null or not is_instance_valid(body):
			continue
		for _i in range(6):
			vf.call("generator_treffer", body)
			treffer += 1
			await get_tree().process_frame
		if treffer == 12:
			await get_tree().create_timer(0.3).timeout
			await _shot("v182_volt/zwei_weg.png")
	print("[VOLT182][TREFFER] gesamt=%d" % treffer)
	await get_tree().create_timer(0.3).timeout
	print("[VOLT182][NACHHER] %s ladung=%.2f blackout_bis=%.1f" % [
		str(vf.call("bericht")), float(vf.get("monster_ladung")), float(vf.get("_blackout_bis"))])
	print("[VOLT182][GM] monster_ladung_ueber_gm=%.2f" % float(gm.call("volt_monster_ladung")))
	await _shot("v182_volt/blackout.png")
	vf.call("_schalte_schrank", "aus")
	print("[VOLT182][SCHALTER] benutzt=%s scharf=%s" % [
		str(vf.get("schrank_benutzt")), str(vf.get("_schienen_scharf"))])
	await get_tree().create_timer(0.4).timeout
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.4).timeout
	print("[VOLT182][ENDE]")


# ============================================================
# v1.82 (D) — Musik: Reihe, Boss-Rueckkehr, Zeitgeber-Rueckfall
# ============================================================
func _musik182() -> void:
	for _f in range(20):
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	SoundManager.set_music_sequence(true)
	SoundManager.play_music("game_1", true)
	await get_tree().create_timer(0.4).timeout
	print("[MUSIK182][START] track=%s laenge=%.2fs idx=%d" % [
		str(SoundManager.get("_current_music")), float(SoundManager.get("_track_len_s")),
		int(SoundManager.get("_seq_idx"))])
	for i in range(4):
		SoundManager.call("_seq_weiter")
		await get_tree().create_timer(0.25).timeout
	print("[MUSIK182][REIHE] ende_track=%s idx=%d" % [
		str(SoundManager.get("_current_music")), int(SoundManager.get("_seq_idx"))])
	# Boss dazwischen: danach muss der NAECHSTE Titel kommen, nicht game_1
	SoundManager.play_boss_music(1)
	await get_tree().create_timer(0.4).timeout
	print("[MUSIK182][BOSS] track=%s" % str(SoundManager.get("_current_music")))
	SoundManager.call("resume_after_boss")
	await get_tree().create_timer(0.4).timeout
	print("[MUSIK182][NACHBOSS] track=%s idx=%d" % [
		str(SoundManager.get("_current_music")), int(SoundManager.get("_seq_idx"))])
	# Rueckfall: Zeitstempel kuenstlich altern -> _process muss weiterschalten
	var vorher: String = str(SoundManager.get("_current_music"))
	SoundManager.set("_track_start_ms", Time.get_ticks_msec() - 60000)
	await get_tree().create_timer(0.8).timeout
	print("[MUSIK182][RUECKFALL] vorher=%s nachher=%s" % [
		vorher, str(SoundManager.get("_current_music"))])
	# RUNDEN darf unveraendert bleiben
	SoundManager.set_music_sequence(false)
	SoundManager.play_music_for_round(3, false)
	await get_tree().create_timer(0.4).timeout
	print("[MUSIK182][RUNDEN] track=%s reihe=%s" % [
		str(SoundManager.get("_current_music")), str(SoundManager.get("music_sequence"))])
	print("[MUSIK182][ENDE]")


# ============================================================
# v1.82 (B) — Boss-Phase 2 je Biom
# ============================================================
func _boss182() -> void:
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.set("game_mode", 0)
	for mid in ["earth", "mars", "volt"]:
		gm.set("active_map", str(mid))
		# v1.82: ECHTER Pfad - der Endlos-Boss kommt aus dem Saegezahn-Spawner.
		# COMIC_BAL_BOSS_AB zieht ihn auf 4 s vor (nur Messlauf).
		OS.set_environment("COMIC_BAL_BOSS_AB", "4")
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.2).timeout
		var pl = gm.get("player")
		if pl != null and is_instance_valid(pl):
			pl.set("god_mode", true)
		var b = null
		for _w in range(40):
			b = gm.get("current_boss")
			if b != null and is_instance_valid(b):
				break
			await get_tree().create_timer(0.5).timeout
		if b == null:
			print("[BOSS182][FEHLER] biom=%s kein Boss aus dem Spawner" % str(mid))
			gm.call("quit_to_menu")
			await get_tree().create_timer(0.4).timeout
			continue
		print("[BOSS182][SPAWNER] biom=%s typ=%d hp=%d adds_meta=%s dmg_mult=%.2f speed=%.0f" % [
			str(mid), int(b.get("type")), int(b.get("max_health")),
			str(b.get_meta("biom_adds", -1)), float(b.get("dmg_mult")), float(b.get("speed"))])
		var maxh: int = int(b.get("max_health"))
		# Phase 2 ausloesen: _check_phase2 haengt an take_damage - direktes Setzen
		# von current_health loest sie NICHT aus. Bei gepanzerten Bossen reicht ein
		# Schlag nicht (Erde kam im ersten Lauf nicht unter 60 %), deshalb in Stufen.
		var ziel_hp: int = int(float(maxh) * 0.55)
		for _k in range(12):
			if int(b.get("current_health")) <= ziel_hp:
				break
			b.call("take_damage", int(float(maxh) * 0.12), 0, Vector2.ZERO)
			await get_tree().create_timer(0.15).timeout
		print("[BOSS182][TREFFER] biom=%s hp=%d/%d" % [str(mid), int(b.get("current_health")), maxh])
		await get_tree().create_timer(1.2).timeout
		print("[BOSS182][PHASE2] biom=%s phase=%d state=%d timer=%.2f step=%d" % [
			str(mid), int(b.get("boss_phase")), int(b.get("boss_state")),
			float(b.get("boss_timer")), int(b.get("p2_step"))])
		var staende: Array = []
		for i in range(14):
			await get_tree().create_timer(0.5).timeout
			staende.append("%d/%d" % [int(b.get("boss_state")), int(b.get("p2_step"))])
		print("[BOSS182][VERLAUF] biom=%s staende=%s" % [str(mid), ",".join(staende)])
		gm.call("quit_to_menu")
		await get_tree().create_timer(0.5).timeout
	print("[BOSS182][ENDE]")


# ============================================================
# v1.83 (Couch) — Bildschirm-Rolle ohne lokalen Spieler
# ============================================================
func _couch183() -> void:
	for _f in range(14):
		await get_tree().process_frame
	_diag_bild_aus()
	var f := FileAccess.open("user://role.cfg", FileAccess.WRITE)
	if f != null:
		f.store_string("bildschirm")
		f.close()
	gm.call("_load_role")
	NetManager.host_game(2)
	await get_tree().create_timer(0.8).timeout
	print("[COUCH183][NET] is_host=%s aktiv=%s slots=%s" % [
		str(NetManager.is_host), str(NetManager.active), str(NetManager.occupied_slots())])
	gm.set("active_map", "volt")
	gm.call("start_game", true, true)
	await get_tree().create_timer(2.0).timeout
	var sp: Dictionary = gm.get("players")
	var pl = gm.get("player")
	var kam = gm.get("camera")
	var kp: Vector2 = (kam as Node2D).global_position if kam != null else Vector2.ZERO
	print("[COUCH183] rolle=%s spieler=%d slot1=%s kamera=(%.0f,%.0f) erwartet_mitte=(1920,1280)" % [
		"bildschirm" if bool(gm.get("role_bildschirm")) else "spieler",
		sp.size(), str(sp.has(1)), kp.x, kp.y])
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.6).timeout
	# Gegenprobe: Rolle SPIELER muss wieder einen lokalen Spieler bauen
	gm.call("set_role", false)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.5).timeout
	var sp2: Dictionary = gm.get("players")
	var pl2 = gm.get("player")
	print("[COUCH183][SPIELER] spieler=%d lokal=%s" % [
		sp2.size(), str(pl2 != null and is_instance_valid(pl2))])
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.5).timeout
	print("[COUCH183][ENDE]")


# ============================================================
# v1.83 (Couch) — Rollen-Screen zeigen, Bildschirm waehlen, Lobby
# ============================================================
func _rolle183() -> void:
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var uim = gm.get("ui_manager")
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v183_couch")
	uim.call("show_role_screen")
	await get_tree().create_timer(0.9).timeout
	await _shot("v183_couch/rollen_screen.png")
	uim.call("_on_role_gewaehlt", true)
	await get_tree().create_timer(1.0).timeout
	await _shot("v183_couch/lobby_bildschirm.png")
	print("[ROLLE183] rolle=%s host=%s lobby_sichtbar=%s" % [
		"bildschirm" if bool(gm.get("role_bildschirm")) else "spieler",
		str(NetManager.is_host),
		str(uim.get("lobby_panel") != null and (uim.get("lobby_panel") as CanvasItem).visible)])
	NetManager.leave()
	await get_tree().create_timer(0.3).timeout
	print("[ROLLE183][ENDE]")


# ============================================================
# v1.83 (Couch) — Karte als Kollisionsliste fuer den neuen Kern
# ============================================================
# ============================================================
# v1.83 — MpNet-Messstand: Handshake, Snapshots, Ereignisse, Reconnect
# ============================================================
# ============================================================
# v1.83 — echte Spielfigur auf dem neuen Kern
# ============================================================
# ============================================================
# v1.83 — Gegner-Puppen + Delta: Bildschirm spielt, Handy zeigt an
# ============================================================
# ============================================================
# v1.83 — Lastmessung: 30 bewegte Gegner + 5 Spieler im Snapshot
# ============================================================
func _mplast183() -> void:
	var MpNet = load("res://scripts/net/mp/mp_net.gd")
	var Koll = load("res://scripts/net/mp/map_kollision.gd")
	var Mover = load("res://scripts/net/mp/mp_test_mover.gd")
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.3).timeout
	var cont = gm.get("monster_container")
	var angelegt: int = 0
	for i in range(30):
		var m = Mover.new()
		m.position = Vector2(700.0 + float(i % 6) * 220.0, 700.0 + float(i / 6) * 170.0)
		m.set("richtung", Vector2.RIGHT if i % 2 == 0 else Vector2.DOWN)
		m.set("type", 1 + (i % 6))
		cont.add_child(m)
		angelegt += 1
	var mp = MpNet.new()
	mp.set("gm", gm)
	get_tree().root.add_child(mp)
	mp.call("setze_waende", [])
	mp.starte_server(7850, 5)
	var pl = gm.get("player")
	mp.spieler_anlegen(1, "Bildschirm", (pl as Node2D).global_position if pl != null else Vector2(1920, 1280))
	for k in range(2, 6):
		mp.call("spieler_anlegen", k, "P%d" % k, Vector2(600.0 + float(k) * 80.0, 1200.0))
	print("[MPLAST] gegner_angelegt=%d spieler=%d" % [angelegt, 5])
	for i in range(int(14.0 * 60.0)):
		await get_tree().physics_frame
		var w: float = float(i) * 0.02
		mp.eingabe_setzen(Vector2(cos(w), sin(w)), Vector2.RIGHT, 0)
		if i == int(7.0 * 60.0):
			var kb: float = float(mp.get("_bytes_s")) / 1024.0
			print("[MPLAST] zwischenstand kb/s=%.2f" % kb)
	var kb2: float = float(mp.get("_bytes_s")) / 1024.0
	print("[MPLAST][ENDE] ent/sp=%.1f" % (float(mp.get("_ent_je_snap")) / float(maxi(1, int(mp.get("_snaps_s"))))))
	mp.stoppe()
	mp.queue_free()
	await get_tree().create_timer(0.2).timeout


func _mpgegner183() -> void:
	var MpNet = load("res://scripts/net/mp/mp_net.gd")
	var Koll = load("res://scripts/net/mp/map_kollision.gd")
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "server"
	var port: int = 7845
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	var mp = MpNet.new()
	mp.set("gm", gm)
	get_tree().root.add_child(mp)
	if rolle == "server":
		gm.call("start_game", false, false)
		for _i in range(240):
			await get_tree().process_frame
			if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
				break
		await get_tree().create_timer(0.4).timeout
		mp.call("setze_waende", Koll.aus_karte(gm.get("map_generator")))
		mp.starte_server(port, 4)
		var pl = gm.get("player")
		mp.spieler_anlegen(1, "Bildschirm", (pl as Node2D).global_position if pl != null else Vector2(1920, 1280))
		mp.connect("ereignis_angekommen", Callable(gm, "_on_mp_ereignis"))
		mp.connect("spieler_verbunden", Callable(gm, "_on_mp_spieler_verbunden"))
		NetManager.mp_ref = mp
		NetManager.mp_modus = true
		if pl != null:
			(pl as Node).set_physics_process(false)
		for i in range(int(22.0 * 60.0)):
			await get_tree().physics_frame
			var w: float = float(i) * 0.02
			mp.eingabe_setzen(Vector2(cos(w), sin(w)), Vector2.RIGHT, 0)
		print("[MPGEGNER][SERVER][ENDE] gegner=%d" % int(mp.call("_monster_entities").size()))
	else:
		mp.starte_client("127.0.0.1", port)
		for i in range(int(20.0 * 60.0)):
			await get_tree().physics_frame
			if i == int(10.0 * 60.0):
				mp.ereignis_senden(10, {"ax": 1.0, "ay": 0.0})
				print("[MPGEGNER][CLIENT] schuss gesendet")
			if i == int(12.0 * 60.0):
				var kl: Array = (mp.get("zustand") as Dictionary).get("kisten", [])
				if kl.size() > 0:
					var k: Array = kl[0]
					mp.ereignis_senden(12, {"x": float(k[0]), "y": float(k[1])})
					print("[MPGEGNER][CLIENT] kiste angefordert pos=(%s,%s)" % [str(k[0]), str(k[1])])
				else:
					print("[MPGEGNER][CLIENT] kiste: keine im Zustand")
			if i % 120 == 119:
				var st: Dictionary = mp.call("puppen_stand")
				var zu: Dictionary = mp.get("zustand")
				print("[MPGEGNER][CLIENT] t=%.0fs puppen=%d neu=%d weg=%d kisten=%d shop_slots=%d gold=%d" % [
					float(i + 1) / 60.0, int(st["puppen"]), int(st["neu"]), int(st["weg"]),
					(zu.get("kisten", []) as Array).size(), (zu.get("shop_slots", {}) as Dictionary).size(),
					int(zu.get("gold", 0))])
		print("[MPGEGNER][CLIENT][ENDE] %s" % str(mp.call("puppen_stand")))
	mp.stoppe()
	mp.queue_free()
	await get_tree().create_timer(0.2).timeout


func _mpfigur183() -> void:
	var MpNet = load("res://scripts/net/mp/mp_net.gd")
	var Koll = load("res://scripts/net/mp/map_kollision.gd")
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.4).timeout
	var pl = gm.get("player")
	if pl == null or not is_instance_valid(pl):
		print("[MPFIGUR][FEHLER] kein lokaler Spieler")
		return
	var start: Vector2 = (pl as Node2D).global_position
	var mp = MpNet.new()
	mp.set("gm", gm)
	get_tree().root.add_child(mp)
	mp.setze_waende(Koll.aus_karte(gm.get("map_generator")))
	mp.starte_server(7840, 4)
	mp.spieler_anlegen(1, "Test", start)
	NetManager.mp_ref = mp
	NetManager.mp_modus = true
	# Die Figur selbst darf keine Eingabe mehr setzen - hier fuehrt der Messstand.
	(pl as Node).set_physics_process(false)
	var max_abw: float = 0.0
	# Tempo: 1 s Anlauf, dann 60 Ticks messen -> 160 px/s (Spielgeschwindigkeit).
	for i in range(60):
		await get_tree().physics_frame
		mp.eingabe_setzen(Vector2.RIGHT, Vector2.RIGHT, 0)
	var p_start: Vector2 = (pl as Node2D).global_position
	for i in range(60):
		await get_tree().physics_frame
		mp.eingabe_setzen(Vector2.RIGHT, Vector2.RIGHT, 0)
	var p_nach: Vector2 = (pl as Node2D).global_position
	print("[MPFIGUR][TEMPO] weg_in_1s=%.1fpx erwartet=160.0px abweichung=%.1fpx" % [
		p_nach.distance_to(p_start), absf(p_nach.distance_to(p_start) - 160.0)])
	for i in range(int(9.0 * 60.0)):
		await get_tree().physics_frame
		var w: float = float(i) * 0.05
		mp.eingabe_setzen(Vector2(cos(w), sin(w)), Vector2.RIGHT, 0)
		if i % 60 == 59:
			var s: Dictionary = mp.call("zustand_von", 1)
			var sim_p: Vector2 = Vector2(float(s.get("x", 0.0)), float(s.get("y", 0.0)))
			var node_p: Vector2 = (pl as Node2D).global_position
			var abw: float = sim_p.distance_to(node_p)
			max_abw = maxf(max_abw, abw)
			print("[MPFIGUR] t=%.0fs node=(%.1f,%.1f) sim=(%.1f,%.1f) abweichung=%.3fpx" % [
				float(i + 1) / 60.0, node_p.x, node_p.y, sim_p.x, sim_p.y, abw])
	var ende: Vector2 = (pl as Node2D).global_position
	print("[MPFIGUR][ENDE] strecke=%.1fpx max_abweichung=%.3fpx figur_gesteuert=%s" % [
		start.distance_to(ende), max_abw, str(bool(pl.get("mp_gesteuert")))])
	NetManager.mp_modus = false
	NetManager.mp_ref = null
	mp.stoppe()
	mp.queue_free()
	await get_tree().create_timer(0.2).timeout


func _mptest183() -> void:
	var MpNet = load("res://scripts/net/mp/mp_net.gd")
	var Koll = load("res://scripts/net/mp/map_kollision.gd")
	for _f in range(12):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "server"
	var port: int = 7830
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	var mp = MpNet.new()
	mp.set("gm", gm)
	get_tree().root.add_child(mp)
	mp.setze_waende([])
	var ereignisse: Array = []
	mp.ereignis_angekommen.connect(func(art: int, d: Dictionary) -> void:
		ereignisse.append(art))
	mp.spieler_verbunden.connect(func(slot: int, name: String) -> void:
		print("[MPTEST][SERVER] verbunden slot=%d name=%s" % [slot, name]))
	mp.spieler_getrennt.connect(func(slot: int, grund: int) -> void:
		print("[MPTEST][SERVER] getrennt slot=%d grund=%d spieler_bleibt=%s" % [
			slot, grund, str(mp.get("spieler").has(slot))]))
	if rolle == "server":
		mp.starte_server(port, 4)
		mp.spieler_anlegen(1, "Bildschirm", Vector2(800, 600))
		for i in range(int(26.0 * 60.0)):
			await get_tree().physics_frame
			var w: float = float(int(mp.get("tick"))) * 0.02
			mp.eingabe_setzen(Vector2(cos(w), sin(w)), Vector2.RIGHT, 0)
			if i % 300 == 0:
				mp.sende_ereignis(7, {"t": i})
		var sp: Dictionary = mp.get("spieler")
		print("[MPTEST][SERVER][ENDE] spieler=%d ereignisse_empfangen=%d" % [sp.size(), ereignisse.size()])
	else:
		mp.set("mein_profil", {"name": "Handy-Test", "color": 3, "hat": 2, "rig": 7})
		mp.starte_client("127.0.0.1", port)
		for i in range(int(12.0 * 60.0)):
			await get_tree().physics_frame
			var w2: float = float(int(mp.get("tick"))) * 0.03
			mp.eingabe_setzen(Vector2(cos(w2), sin(w2)), Vector2.RIGHT, 0)
			if i == int(4.0 * 60.0):
				mp.ereignis_senden(8, {"kauf": "bombe"})
				print("[MPTEST][CLIENT] ereignis gesendet art=8")
			if i == int(8.0 * 60.0):
				var jetzt: int = int(mp.get("tick")) + int(mp.get("versatz"))
				var fremd: Dictionary = mp.fremde_positionen(jetzt)
				print("[MPTEST][CLIENT] fremde_slots=%d interp=%s ereignisse=%d felder=%s" % [
					fremd.size(), str(mp.interp_guete()), ereignisse.size(),
					str(mp.get("zustand"))])
		var slot_vorher: int = int(mp.get("mein_slot"))
		mp.stoppe()
		await get_tree().create_timer(2.0).timeout
		mp.starte_client("127.0.0.1", port)
		for _j in range(int(6.0 * 60.0)):
			await get_tree().physics_frame
		print("[MPTEST][CLIENT][RECONNECT] slot_vorher=%d slot_nachher=%d" % [
			slot_vorher, int(mp.get("mein_slot"))])
		print("[MPTEST][CLIENT][ENDE] ereignisse=%d" % ereignisse.size())
	mp.stoppe()
	mp.queue_free()
	await get_tree().create_timer(0.2).timeout


func _wandkarte183() -> void:
	var Sim = load("res://scripts/net/mp/sim.gd")
	var Koll = load("res://scripts/net/mp/map_kollision.gd")
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.4).timeout
	var mg = gm.get("map_generator")
	var obs: Array = mg.get("obstacles")
	var liste: Array = Koll.aus_karte(mg)
	var z: Dictionary = Koll.zaehle(liste)
	var pl = gm.get("player")
	var start: Vector2 = Vector2.ZERO
	if pl != null and is_instance_valid(pl):
		start = (pl as Node2D).global_position
	var mitte: Vector2 = Vector2.ZERO
	if liste.size() > 0:
		mitte = Vector2(liste[0].get("p", Vector2.ZERO))
	print("[WANDKARTE] obstacles=%d rechtecke=%d kreise=%d liste=%d start=(%.0f,%.0f) start_frei=%s mitte_erstes=(%.0f,%.0f) mitte_blockiert=%s" % [
		obs.size(), int(z["rechtecke"]), int(z["kreise"]), liste.size(),
		start.x, start.y, str(bool(Sim.frei(start, liste))),
		mitte.x, mitte.y, str(not bool(Sim.frei(mitte, liste)))])
	# Gegenprobe: 120 Schritte nach rechts gegen das naechste Hindernis
	var p: Dictionary = Sim.leer(1)
	p["x"] = start.x
	p["y"] = start.y
	for _s in range(240):
		p = Sim.schritt_mit_waenden(p, Vector2(1, 0), 1.0 / 60.0, liste)
	print("[WANDKARTE][LAUF] von_x=%.0f nach_x=%.0f strecke=%.0f blockiert=%s" % [
		start.x, float(p["x"]), float(p["x"]) - start.x,
		str(abs(float(p["x"]) - start.x) < 150.0)])
	# Determinismus: dieselbe Karte, derselbe Same-Seed -> dieselbe Liste?
	var seed_wert = gm.get("_net_seed")
	var h1: int = hash(str(liste))
	mg.call("generate_map", int(gm.get("MAP_COLS")), int(gm.get("MAP_ROWS")), int(gm.get("TILE_SIZE")), int(seed_wert))
	for _w in range(30):
		await get_tree().process_frame
	var liste2: Array = Koll.aus_karte(mg)
	var h2: int = hash(str(liste2))
	print("[WANDKARTE][SEED] seed=%d liste1=%d liste2=%d hash_gleich=%s" % [
		int(seed_wert), liste.size(), liste2.size(), str(h1 == h2)])
	print("[WANDKARTE][ENDE]")


# ============================================================
# v1.84 (S1-S5) — Handy-Shop: Kasse, Belegung und Kauf je Sitz
# ============================================================
const SHOP_FIX := [
	{ "id": "maxhp", "label": "MAX-HERZ +1", "price": 30 },
	{ "id": "potion", "label": "HEILTRANK x1", "price": 12 },
	{ "id": "shield", "label": "SCHILD +2", "price": 20 },
]


func _mp_server_aufsetzen(port: int, mit_spiel: bool, sitze: int = 3) -> Node:
	# Gemeinsamer Aufbau: Kern als Server, Figuren fuer die Sitze 1..3.
	var MpNet = load("res://scripts/net/mp/mp_net.gd")
	var Koll = load("res://scripts/net/mp/map_kollision.gd")
	if mit_spiel:
		gm.call("start_game", false, false)
		for _i in range(240):
			await get_tree().process_frame
			if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
				break
		await get_tree().create_timer(0.3).timeout
	var mp = MpNet.new()
	mp.set("gm", gm)
	get_tree().root.add_child(mp)
	mp.connect("ereignis_angekommen", Callable(gm, "_on_mp_ereignis"))
	mp.connect("spieler_verbunden", Callable(gm, "_on_mp_spieler_verbunden"))
	mp.connect("shop_geaendert", Callable(gm, "_on_mp_shop_geaendert"))
	if mit_spiel:
		mp.call("setze_waende", Koll.aus_karte(gm.get("map_generator")))
	else:
		mp.call("setze_waende", [])
	mp.starte_server(port, 4)
	NetManager.mp_ref = mp
	NetManager.mp_modus = true
	var pl = gm.get("player")
	mp.call("spieler_anlegen", 1, "Bildschirm", (pl as Node2D).global_position if pl != null else Vector2(1920, 1280))
	if mit_spiel:
		for k in range(2, sitze + 1):
			gm.call("_spawn_slot_player", k, true, true)
			mp.call("spieler_anlegen", k, "Handy %s" % String.chr(64 + k), Vector2(700.0 + 120.0 * float(k - 2), 700.0))
	return mp


func _shopfix_setzen() -> void:
	# Feste drei Angebote - damit die ids im Beleg lesbar und vergleichbar sind.
	gm.set("shop_offers", SHOP_FIX.duplicate(true))


func _shop184_ids(d: Dictionary) -> Array:
	var out: Array = []
	for a in (d.get("angebote", []) as Array):
		out.append("%s:%d" % [str(a[0]), int(a[1])])
	return out


func _shop184() -> void:
	# S3/S5: Kauf pro Sitz, Deckung, Phase, Belegung, Schutz - im RUNDEN-Modus,
	# weil der Runden-Shop der Shop ist, der im Spiel wirklich aufgeht.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("set_game_mode", 2)
	var mp = await _mp_server_aufsetzen(7860, true)
	var rm = gm.call("_rm")
	rm.set("intermission", true)
	gm.call("mp_shop_phase_starten")
	# Startgeld setzen (im Spiel kommt es aus Kills: mp_kauf schreibt auf den
	# Schuetzen-Sitz - hier vorgegeben, damit die Rechnung nachvollziehbar ist).
	(gm.get("slot_coins") as Dictionary)[2] = 500
	(gm.get("slot_coins") as Dictionary)[3] = 500
	await get_tree().create_timer(0.2).timeout
	var kasse2: int = int((gm.get("slot_coins") as Dictionary).get(2, -1))
	var kasse3: int = int((gm.get("slot_coins") as Dictionary).get(3, -1))
	var d2: Dictionary = gm.call("mp_shop_daten", 2)
	print("[SHOP184][START] offen=%s muenzen2=%d muenzen3=%d angebote=%d ids=%s" % [
		str(bool(d2.get("offen", false))), kasse2, kasse3,
		(d2.get("angebote", []) as Array).size(), str(_shop184_ids(d2))])
	var p1: int = int(d2["angebote"][0][1])
	var p2: int = int(d2["angebote"][1][1])
	var id1: String = str(d2["angebote"][0][0])
	var id2: String = str(d2["angebote"][1][0])
	# Zwei Kaeufe hintereinander (Slot 2)
	var r1: Dictionary = gm.call("mp_kauf", 2, id1)
	var r2: Dictionary = gm.call("mp_kauf", 2, id2)
	var nach2: int = int((gm.get("slot_coins") as Dictionary).get(2, -1))
	print("[SHOP184][ZWEI] items=%s+%s preise=%d+%d kasse_vor=%d erwartet=%d ist=%d stimmt=%s" % [
		id1, id2, p1, p2, kasse2, kasse2 - p1 - p2, nach2, str(nach2 == kasse2 - p1 - p2)])
	var f2 = (gm.get("players") as Dictionary).get(2, null)
	var f3 = (gm.get("players") as Dictionary).get(3, null)
	print("[SHOP184][WIRKUNG] slot2_maxhp=%d slot3_maxhp=%d slot2_waffen=%s slot3_waffen=%s" % [
		int(f2.call("get_max_health")) if f2 != null else -1,
		int(f3.call("get_max_health")) if f3 != null else -1,
		str(f2.call("get_owned_weapons")) if f2 != null else "-",
		str(f3.call("get_owned_weapons")) if f3 != null else "-"])
	# Kauf ohne Deckung
	(gm.get("slot_coins") as Dictionary)[2] = 0
	var r3: Dictionary = gm.call("mp_kauf", 2, str(d2["angebote"][2][0]))
	print("[SHOP184][DECKUNG] ok=%s grund=%s muenzen=%d unveraendert=%s" % [
		str(bool(r3.get("ok", true))), str(r3.get("grund", "-")),
		int((gm.get("slot_coins") as Dictionary).get(2, -1)),
		str(not bool(r3.get("ok", true)) and int((gm.get("slot_coins") as Dictionary).get(2, -1)) == 0)])
	# Kauf ohne offenen Shop (Rundenpause vorbei)
	rm.set("intermission", false)
	var r4: Dictionary = gm.call("mp_kauf", 2, str(d2["angebote"][2][0]))
	print("[SHOP184][PHASE] ok=%s grund=%s" % [str(bool(r4.get("ok", true))), str(r4.get("grund", "-"))])
	# S5: zwei Sitze kaufen dasselbe Item
	rm.set("intermission", true)
	(gm.get("slot_coins") as Dictionary)[2] = 300
	(gm.get("slot_coins") as Dictionary)[3] = 300
	(gm.get("slot_bought") as Dictionary)[2] = {}
	(gm.get("slot_bought") as Dictionary)[3] = {}
	(gm.get("slot_purchases_left") as Dictionary)[2] = 3
	(gm.get("slot_purchases_left") as Dictionary)[3] = 3
	var vor_summe: int = int((gm.get("slot_coins") as Dictionary)[2]) + int((gm.get("slot_coins") as Dictionary)[3])
	var a: Dictionary = gm.call("mp_kauf", 2, id1)
	var b: Dictionary = gm.call("mp_kauf", 3, id1)
	var nach_summe: int = int((gm.get("slot_coins") as Dictionary)[2]) + int((gm.get("slot_coins") as Dictionary)[3])
	print("[SHOP184][KONFLIKT] item=%s slot2=%s slot3=%s summe_vor=%d summe_nach=%d erwartet=%d stimmt=%s" % [
		id1, str(bool(a.get("ok", false))), str(bool(b.get("ok", false))),
		vor_summe, nach_summe, vor_summe - 2 * p1, str(nach_summe == vor_summe - 2 * p1)])
	# S4: unverwundbar im Shop
	var hp_vorher: int = int(f2.call("get_health")) if f2 != null else -1
	for i in range(20):
		if f2 != null and is_instance_valid(f2):
			f2.call("take_damage", 1)
	print("[SHOP184][SCHUTZ] slot=2 treffer_versuche=20 hp_vorher=%d hp_nachher=%d unverwundbar=%s" % [
		hp_vorher, int(f2.call("get_health")) if f2 != null else -1,
		str(f2 != null and int(f2.call("get_health")) == hp_vorher)])
	print("[SHOP184][PAUSE] global=%s intermission=%s wellenuhr=%s" % [
		str(get_tree().paused), str(bool(rm.get("intermission"))),
		"weiter" if not get_tree().paused else "steht"])
	# C3 (v1.85): WEITER wartet auf ALLE Sitze, dann startet die naechste Runde.
	rm.set("intermission", true)
	rm.set("active", false)       # so steht es nach einem echten Rundenende
	gm.call("mp_shop_phase_starten")
	var runde_v: int = int(gm.call("rounds_round_no"))
	gm.call("mp_weiter", 2)
	var offen_nach2: Array = []
	for s in gm.call("_mp_sitze_am_tisch"):
		if not bool((gm.get("shop_ready") as Dictionary).get(s, false)):
			offen_nach2.append(s)
	gm.call("mp_weiter", 3)
	var offen_nach3: Array = []
	for s in gm.call("_mp_sitze_am_tisch"):
		if not bool((gm.get("shop_ready") as Dictionary).get(s, false)):
			offen_nach3.append(s)
	var runde_zwischendrin: int = int(gm.call("rounds_round_no"))
	gm.call("mp_weiter", 1)
	await get_tree().create_timer(0.3).timeout
	print("[SHOP184][WEITER] runde_vorher=%d offen_nach_2=%s offen_nach_3=%s runde_zwischendrin=%d runde_nachher=%d gewartet=%s" % [
		runde_v, str(offen_nach2), str(offen_nach3), runde_zwischendrin,
		int(gm.call("rounds_round_no")),
		str(runde_zwischendrin == runde_v and offen_nach3.size() == 1)])
	# Bildschirm-Rolle zaehlt beim Warten nicht mit
	gm.set("role_bildschirm", true)
	print("[SHOP184][TISCH] bildschirm_rolle=%s sitze=%s" % [
		str(bool(gm.get("role_bildschirm"))), str(gm.call("_mp_sitze_am_tisch"))])
	# C4: Bildschirm-Rolle oeffnet im Runden-Modus kein Panel und pausiert nicht.
	rm.set("intermission", true)
	rm.set("active", false)
	gm.call("open_rounds_shop")
	await get_tree().create_timer(0.2).timeout
	var uim = gm.get("ui_manager")
	print("[SHOP184][BILDSCHIRM] pause=%s panel=%s" % [
		str(get_tree().paused),
		str(uim.get("wave_shop") != null and is_instance_valid(uim.get("wave_shop")))])
	gm.set("role_bildschirm", false)
	mp.call("stoppe")
	mp.queue_free()
	NetManager.mp_modus = false
	NetManager.mp_ref = null
	await get_tree().create_timer(0.2).timeout


func _handyshop184() -> void:
	# S1/S2/S4: Handy sieht denselben Satz, kauft per Ereignis, WEITER beendet den Sitz.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "server"
	var port: int = 7861
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	if rolle == "server":
		gm.call("set_game_mode", 2)
		var mp = await _mp_server_aufsetzen(port, true, 2)
		var rm0 = gm.call("_rm")
		rm0.set("intermission", true)
		# Zustand wie nach einem echten Rundenende (Runde abgeschlossen).
		rm0.set("active", false)
		gm.call("mp_shop_phase_starten")
		# Startgeld fuer das Handy (im Spiel kommt es aus Kills des Schuetzen).
		(gm.get("slot_coins") as Dictionary)[2] = 500
		print("[HANDY184][SERVER] shop_offen modus=runden kassen=%s" % str(gm.get("slot_coins")))
		var weiter_gedrueckt: bool = false
		# 26 s: der Client startet einige Sekunden spaeter und drueckt bei seinen
		# 12 s - der Bildschirm muss so lange offen bleiben.
		for i in range(int(26.0 * 60.0)):
			await get_tree().physics_frame
			# S6: echtes Leben der Handy-Figur aendern -> muss im Snapshot ankommen.
			if i == int(7.0 * 60.0):
				var f = (gm.get("players") as Dictionary).get(2, null)
				if f != null and is_instance_valid(f):
					f.set("health", 2)
					print("[HANDY184][SERVER] leben_gesetzt slot=2 leben=2")
			if i % 300 == 299:
				print("[HANDY184][SERVER] t=%.0fs intermission=%s kasse2=%d gebucht=%s" % [
					float(i + 1) / 60.0, str(bool(rm0.get("intermission"))),
					int((gm.get("slot_coins") as Dictionary).get(2, -1)),
					str(gm.get("slot_bought"))])
			# C3: Der Bildschirm-Sitz drueckt WEITER, sobald das Handy fertig ist.
			# Erst dann startet die naechste Runde (Warten auf alle Sitze).
			if not weiter_gedrueckt and bool((gm.get("shop_ready") as Dictionary).get(2, false)):
				weiter_gedrueckt = true
				var runde_v: int = int(gm.call("rounds_round_no"))
				gm.call("mp_weiter", 1)
				print("[HANDY184][SERVER] weiter_slot1 runde_vorher=%d runde_nachher=%d intermission=%s" % [
					runde_v, int(gm.call("rounds_round_no")), str(bool(rm0.get("intermission")))])

		print("[HANDY184][SERVER] naechste_runde_gestartet=%s" % str(int(gm.call("rounds_round_no")) > 1))

		print("[HANDY184][SERVER][ENDE] kasse2=%d kasse3=%d fertig=%s" % [
			int((gm.get("slot_coins") as Dictionary).get(2, -1)),
			int((gm.get("slot_coins") as Dictionary).get(3, -1)),
			str(gm.get("shop_ready"))])
		mp.call("stoppe")
		mp.queue_free()
	else:
		var MpNet = load("res://scripts/net/mp/mp_net.gd")
		var mp = MpNet.new()
		mp.set("gm", gm)
		get_tree().root.add_child(mp)
		mp.connect("ereignis_angekommen", Callable(gm, "_on_mp_ereignis"))
		mp.connect("shop_geaendert", Callable(gm, "_on_mp_shop_geaendert"))
		NetManager.mp_ref = mp
		NetManager.mp_modus = true
		mp.call("starte_client", "127.0.0.1", port)
		var gekauft: int = 0
		var fertig: bool = false
		var ids_gesehen: Array = []
		for i in range(int(20.0 * 60.0)):
			await get_tree().physics_frame
			var zust: Dictionary = mp.get("zustand")
			var handy: Dictionary = (zust.get("shop", {}) as Dictionary).get("2", {})
			if not fertig and i == int(6.0 * 60.0) and not handy.is_empty():
				for a in (handy.get("angebote", []) as Array):
					ids_gesehen.append(str(a[0]))
				print("[HANDY184][CLIENT] eigener_satz ids=%s muenzen=%d offen=%s" % [
					str(ids_gesehen), int(handy.get("muenzen", -1)), str(bool(handy.get("offen", false)))])
				if ids_gesehen.size() > 0:
					gm.call("_on_handy_kauf", str(ids_gesehen[0]))
					gekauft += 1
			if not fertig and i == int(9.0 * 60.0) and ids_gesehen.size() > 1:
				gm.call("_on_handy_kauf", str(ids_gesehen[1]))
				gekauft += 1
			if not fertig and i == int(12.0 * 60.0):
				gm.call("_on_handy_weiter")
				fertig = true
				print("[HANDY184][CLIENT] weiter gedrueckt=true")
			if i % 240 == 239:
				print("[HANDY184][CLIENT] t=%.0fs muenzen=%d kaeufe=%d offen=%s" % [
					float(i + 1) / 60.0, int(handy.get("muenzen", -1)),
					int(handy.get("kaeufe", -1)), str(bool(handy.get("offen", false)))])
		print("[HANDY184][CLIENT][ENDE] kaeufe_gesendet=%d slot=%d" % [gekauft, int(mp.get("mein_slot"))])
		mp.call("stoppe")
		mp.queue_free()


func _shopreg185() -> void:
	# C1: Der Panel-Kauf laeuft ueber RoundsShop - Verhalten muss gleich bleiben.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.3).timeout
	var rm = gm.call("_rm")
	rm.set("intermission", true)
	gm.set("coins", 500)
	(gm.get("slot_coins") as Dictionary)[1] = 500
	var pl = gm.get("player")
	var herz_v: int = int(pl.call("get_max_health"))
	var schild_v: int = int(pl.call("get_shield"))
	var offen: Dictionary = gm.call("_rounds_shop").kauf_fuer_sitz(1, "artikel", "herz")
	var m_nach_herz: int = int(gm.get("coins"))
	var offen2: Dictionary = gm.call("_rounds_shop").kauf_fuer_sitz(1, "artikel", "schild")
	print("[SHOPREG185][PANEL] herz_ok=%s herz_vorher=%d herz_nachher=%d schild_ok=%s schild_vorher=%d schild_nachher=%d" % [
		str(bool(offen.get("ok", false))), herz_v, int(pl.call("get_max_health")),
		str(bool(offen2.get("ok", false))), schild_v, int(pl.call("get_shield"))])
	print("[SHOPREG185][KASSE] preis_herz=%d muenzen_nach_herz=%d erwartet=%d preis_schild=%d muenzen_ende=%d erwartet=%d" % [
		int(offen.get("preis", 0)), m_nach_herz, 500 - int(offen.get("preis", 0)),
		int(offen2.get("preis", 0)), int(gm.get("coins")),
		500 - int(offen.get("preis", 0)) - int(offen2.get("preis", 0))])
	# Ohne Deckung
	gm.set("coins", 0)
	(gm.get("slot_coins") as Dictionary)[1] = 0
	var zu: Dictionary = gm.call("_rounds_shop").kauf_fuer_sitz(1, "artikel", "potion")
	print("[SHOPREG185][DECKUNG] ok=%s grund=%s muenzen=%d" % [
		str(bool(zu.get("ok", true))), str(zu.get("grund", "-")), int(gm.get("coins"))])
	# Waffe mit Seltenheit (Preis ueber weapon_price)
	gm.set("coins", 900)
	(gm.get("slot_coins") as Dictionary)[1] = 900
	var w: Dictionary = gm.call("_rounds_shop").kauf_fuer_sitz(1, "waffe", "weapon_shotgun", "rare")
	print("[SHOPREG185][WAFFE] ok=%s preis=%d muenzen=%d waffen=%s" % [
		str(bool(w.get("ok", false))), int(w.get("preis", 0)), int(gm.get("coins")),
		str(pl.call("get_owned_weapons"))])
	print("[SHOPREG185][ENDE]")


func _endlos185() -> void:
	# E1/E2: Endlos-Modus muss Muenzen bringen, sonst ist der Karten-Shop toter Code.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.3).timeout
	var kasse_0: int = int(gm.get("coins"))
	# Zehn Kills melden (Punktebereich der echten Monster)
	for i in range(10):
		gm.call("_on_monster_killed", 10 + (i % 3) * 10, 1, Vector2.ZERO)
	print("[E1][KILLS] kills=10 kasse_vorher=%d kasse_nachher=%d mindestens_10=%s" % [
		kasse_0, int(gm.get("coins")), str(int(gm.get("coins")) >= kasse_0 + 10)])
	gm.call("_muenz_bilanz")
	# Preis des billigsten Automaten-Artikels und Kaufbarkeit
	var sl = gm.call("_shop_logic") if gm.has_method("_shop_logic") else null
	var preise: Array = []
	for e in gm.call("mobile_offers", ""):
		preise.append(int(e.get("price", 0)))
	preise.sort()
	var billig: int = int(preise[0]) if preise.size() > 0 else -1
	print("[E2][PREISE] billigster=%d kasse=%d bezahlbar=%s" % [
		billig, int(gm.get("coins")), str(int(gm.get("coins")) >= billig)])
	# Kauf im Automaten
	gm.call("open_mobile_shop", "")
	await get_tree().create_timer(0.2).timeout
	var r: Dictionary = gm.call("buy_mobile", "potion")
	print("[E2][KAUF] ok=%s preis=%s grund=%s kasse_nachher=%d" % [
		str(bool(r.get("ok", false))), str(r.get("preis", "-")), str(r.get("grund", "-")),
		int(gm.get("coins"))])
	gm.call("close_mobile_shop")
	print("[E1][ENDE]")


func _lb185() -> void:
	# L1: Leaderboard ohne Wellen-Modus.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	# Alten Cache mit Wellen-Eintraegen praeparieren, damit die Migration
	# wirklich etwas zu tun hat (0-von-0 beweist nichts).
	var pfad: String = "user://lb_cache.json"
	var alt: Dictionary = {
		"beste": { "WELLEN|normal": { "score": 1234, "name": "Alt" },
			"ENDLOS|normal": { "score": 999, "name": "Ich" } },
		"zeilen": [ { "modus": "WELLEN", "stufe": "normal", "score": 1234 },
			{ "modus": "ENDLOS", "stufe": "normal", "score": 999 } ],
		"stand": 0,
	}
	var f: FileAccess = FileAccess.open(pfad, FileAccess.WRITE)
	f.store_string(JSON.stringify(alt))
	f.close()
	var lb = Leaderboard
	lb.call("_cache_laden")
	var beste: Dictionary = lb.call("cache_beste_laden")
	var zeilen: Array = lb.call("cache_zeilen_laden")
	var modi: Array = load("res://scripts/ui/pages/lb_page.gd").MODI
	print("[LB185][MODI] angeboten=%s wellen=%s" % [str(modi), str(modi.has("WELLEN"))])
	print("[LB185][MIGR] bestwerte=%s zeilen=%d wellen_bestwert_weg=%s" % [
		str(beste.keys()), zeilen.size(), str(not beste.has("WELLEN|normal"))])
	print("[LB185][MODE_NAME] m0=%s m1=%s m2=%s" % [
		str(gm.call("mode_name", 0)), str(gm.call("mode_name", 1)), str(gm.call("mode_name", 2))])
	print("[LB185][ENDE]")


func _shopreg184() -> void:
	# Regression: OHNE neuen Kern muss der Runden-Shop weiter pausieren und
	# das Panel zeigen. Im MP-Modus darf genau das nicht passieren.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.3).timeout
	gm.call("open_rounds_shop")
	await get_tree().create_timer(0.3).timeout
	var uim = gm.get("ui_manager")
	print("[SHOPREG184][SOLO] pause=%s panel=%s intermission=%s mp=%s" % [
		str(get_tree().paused),
		str(uim.get("wave_shop") != null and is_instance_valid(uim.get("wave_shop"))),
		str(bool(gm.call("_rm").get("intermission"))),
		str(bool(gm.call("mp_aktiv")))])
	gm.call("set_rounds_shop_open", false)
	await get_tree().create_timer(0.2).timeout
	print("[SHOPREG184][ZU] pause_nachher=%s" % str(get_tree().paused))
	print("[SHOPREG184][ENDE]")


func _handyshopbild184() -> void:
	# S2: Bildbeleg des Handy-Shops (Querformat, 960x540).
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	gm.call("start_game", false, false)
	for _i in range(240):
		await get_tree().process_frame
		if gm.get("map_generator") != null and (gm.get("map_generator") as Node).get("obstacles").size() > 0:
			break
	await get_tree().create_timer(0.3).timeout
	# Der Rollen-Screen liegt ueber allem - fuer den Bildbeleg weg damit.
	if uim.get("role_screen") != null and is_instance_valid(uim.get("role_screen")):
		(uim.get("role_screen") as CanvasLayer).visible = false
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v184")
	var daten: Dictionary = {
		"offen": true,
		"angebote": [["maxhp", 55, 0, 0], ["potion", 24, 0, 0], ["shield", 38, 0, 1]],
		"muenzen": 250,
		"kaeufe": 2,
	}
	var overlay = gm.call("_handy_shop_p")
	overlay.call("open", daten)
	await get_tree().create_timer(0.6).timeout
	# S2: Layoutbeleg. Querformat ist die Vorgabe (Handy als Controller).
	# Der Aufruf kommt mit --resolution 960x540 (Fallback-Beleg 540x960).
	await _shot("v184/shop_handy_%s.png" % ("quer" if get_viewport().get_visible_rect().size.x >= get_viewport().get_visible_rect().size.y else "hoch"))
	print("[HANDY184][BILD] karten=%d muenzen=%d overlay_offen=%s groesse=%s" % [
		(overlay.get("_karten") as Array).size(), int(daten["muenzen"]),
		str(bool(overlay.call("ist_offen"))), str(get_viewport().get_visible_rect().size)])
	var got: Array = []
	overlay.kauf_gewuenscht.connect(func(id: String) -> void: got.append(id))
	var karten: Array = overlay.get("_karten")
	if karten.size() > 1:
		overlay.call("_on_karte", str(karten[1]["id"]))
	await get_tree().create_timer(0.3).timeout
	print("[HANDY184][TIPP] angefordert=%s" % str(got))
	overlay.call("schliessen")

func _couch186() -> void:
	# v1.86: der ECHTE Startpfad - start_lan_host / start_lan_join ohne alten
	# NetManager, nur ueber den Kern.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "server"
	var port: int = 7777
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	if rolle == "server":
		gm.call("set_game_mode", 2)
		gm.set("role_bildschirm", true)
		NetManager.ENET_PORT = port
		gm.call("start_lan_host", 2)
		print("[COUCH186][SERVER] host gestartet lobby=%s kern=%s" % [
			str(int(gm.get("current_state"))), str(bool(gm.call("_kern_aktiv")))])
		var gestartet: bool = false
		for i in range(int(70.0 * 60.0)):
			await get_tree().physics_frame
			var handys_da: int = 0
			if NetManager.mp_ref != null:
				for s2 in (NetManager.mp_ref.get("spieler") as Dictionary).keys():
					if int(s2) != 1:
						handys_da += 1
			if not gestartet and handys_da >= 1:
				gestartet = true
				gm.call("start_lan_run_as_host")
				print("[COUCH186][SERVER] start_gedrueckt=true zustand=%d spieler=%s" % [
					int(gm.get("current_state")), str((gm.get("players") as Dictionary).keys())])
			if i % 300 == 299:
				var mp = NetManager.mp_ref
				print("[COUCH186][SERVER] t=%.0fs zustand=%d sitze=%s figuren=%s pausiert=%s" % [
					float(i + 1) / 60.0, int(gm.get("current_state")),
					str((mp.get("spieler") as Dictionary).keys()) if mp != null else "-",
					str((gm.get("players") as Dictionary).keys()), str(get_tree().paused)])
		print("[COUCH186][SERVER][ENDE]")
	else:
		NetManager.ENET_PORT = port
		gm.call("start_lan_join", "127.0.0.1")
		print("[COUCH186][CLIENT] join gestartet ip=127.0.0.1 port=%d" % port)
		for i in range(int(22.0 * 60.0)):
			await get_tree().physics_frame
			# TEST: Client steht + feuert im Kreis (Aim rotiert) -> Schaden beidseitig messen
			var mpx = NetManager.mp_ref
			if mpx != null and int(gm.get("current_state")) == 2:
				var dirv := Vector2.RIGHT.rotated(float(i) * 0.12)
				mpx.call("eingabe_setzen", dirv, dirv, 1)
			if i % 300 == 299:
				var mp = NetManager.mp_ref
				print("[COUCH186][CLIENT] t=%.0fs zustand=%d slot=%d welt_sichtbar=%s touch_sichtbar=%s" % [
					float(i + 1) / 60.0, int(gm.get("current_state")),
					int(mp.get("mein_slot")) if mp != null else -1,
					str(bool((gm.get("ysort") as CanvasItem).visible)) if gm.get("ysort") != null else "?",
					str(bool((gm.get("ui_manager").get("touch_layer") as CanvasItem).visible))])
		print("[COUCH186][CLIENT][ENDE]")

func _solo196() -> void:
	# v1.96 (S1): ECHTER Solo-Couch-Run (2 Prozesse, Kern-ENet). Der Bildschirm
	# hostet ohne eigene Figur, genau 1 Handy verbindet sich, dann wird der
	# Handy-Spieler per take_damage getoetet. Erwartung nach dem Fix:
	# KEIN [KERN][OVER], KEIN [KERN][NEUSTART], phase bleibt "fight",
	# [KERN][SOLO][REVIVE] erscheint, Runde laeuft weiter.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "server"
	var port: int = 7811
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	NetManager.ENET_PORT = port
	if rolle == "server":
		gm.call("set_game_mode", 2)
		gm.set("role_bildschirm", true)
		gm.call("start_lan_host", 2)
		print("[SOLO196][SERVER] host_gestartet port=%d" % port)
		var gestartet: bool = false
		var getoetet: bool = false
		var start_frame: int = 0
		for i in range(int(100.0 * 60.0)):
			await get_tree().physics_frame
			var mp = NetManager.mp_ref
			if mp == null:
				continue
			if not gestartet and (mp.get("spieler") as Dictionary).size() >= 1:
				gestartet = true
				start_frame = i
				gm.call("start_lan_run_as_host")
				print("[SOLO196][SERVER] run_gestartet frame=%d figuren=%s" % [
					i, str((gm.get("players") as Dictionary).keys())])
			if gestartet and not getoetet and i - start_frame >= int(4.0 * 60.0):
				getoetet = true
				var fig = (gm.get("players") as Dictionary).get(2, null)
				if fig != null and is_instance_valid(fig):
					fig.call("take_damage", 999)
					print("[SOLO196][SERVER] tod_ausgeloest slot=2 hp=%d" % int(fig.call("get_health")))
				else:
					print("[SOLO196][SERVER][FEHLER] keine_figur slot=2 figuren=%s" % [
						str((gm.get("players") as Dictionary).keys())])
			if getoetet and (i - start_frame) % 120 == 0:
				print("[SOLO196][SERVER] t=%.1fs phase=%s zustand=%d downed=%s runde=%d" % [
					float(i - start_frame) / 60.0, str(gm.call("mp_phase")),
					int(gm.get("current_state")), str(gm.get("downed")), int(gm.get("wave"))])
		print("[SOLO196][SERVER][ENDE]")
	else:
		gm.call("start_lan_join", "127.0.0.1")
		print("[SOLO196][CLIENT] join 127.0.0.1 port=%d" % port)
		for i in range(int(90.0 * 60.0)):
			await get_tree().physics_frame
			var mpx = NetManager.mp_ref
			if mpx != null and int(gm.get("current_state")) == 2:
				var dirv := Vector2.RIGHT.rotated(float(i) * 0.12)
				mpx.call("eingabe_setzen", dirv, dirv, 1)
			if i % 300 == 299:
				print("[SOLO196][CLIENT] t=%.0fs zustand=%d slot=%d" % [
					float(i + 1) / 60.0, int(gm.get("current_state")),
					int(mpx.get("mein_slot")) if mpx != null else -1])
		print("[SOLO196][CLIENT][ENDE]")


func _uiblatt() -> void:
	# v1.88 (P0): Kontaktblatt - alle Controller-HUD-Zustaende in Folge abbilden.
	# Aufruf: COMIC_LANTEST=uiblatt ./Godot.exe --path project --resolution 1280x576
	for _f in range(14):
		await get_tree().process_frame
	_diag_bild_aus()
	# Der Rollen-Screen ("WER SPIELT?") liegt ueber allem - sonst verdeckt er die
	# Kopfleiste im Kontaktblatt.
	var uim0 = gm.get("ui_manager")
	if uim0 != null and uim0.get("role_screen") != null and is_instance_valid(uim0.get("role_screen")):
		(uim0.get("role_screen") as CanvasLayer).visible = false
		print("[UIBLATT][ROLLE] ausgeblendet")
	var sk = load("res://scripts/ui/overlays/handy_hud.gd")
	if sk == null:
		print("[UIBLATT][FEHLER] handy_hud.gd nicht ladbar")
		return
	var hud = sk.new()
	add_child(hud)
	hud.call("zeigen", true)
	# Andeutung der echten Bedienung (nur fuer das Kontaktblatt, nicht im Spiel):
	# ohne Joystick/Feuerknopf ist das Bild nicht beurteilbar.
	var jr: Rect2 = hud.call("joystick_rechteck")
	var fr: Rect2 = hud.call("feuer_rechteck")
	for m in [[jr, "JOYSTICK", Color(0.75, 0.78, 0.85, 0.22)], [fr, "FEUER", Color(0.92, 0.23, 0.30, 0.55)]]:
		var r: Rect2 = m[0]
		var pl := PanelContainer.new()
		pl.position = r.position
		pl.size = r.size
		var sb := StyleBoxFlat.new()
		sb.bg_color = m[2]
		sb.border_color = Color(0.06, 0.05, 0.10)
		sb.set_border_width_all(6)
		sb.set_corner_radius_all(int(r.size.x * 0.5))
		pl.add_theme_stylebox_override("panel", sb)
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lb := Label.new()
		lb.text = str(m[1])
		lb.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		lb.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
		lb.add_theme_font_size_override("font_size", 28)
		pl.add_child(lb)
		hud.add_child(pl)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v188")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var faelle: Array = [
		{"id": "01_voll", "name": "VINCE", "slot": 2, "hp": 10, "max": 10, "runde": 1,
			"score": 0, "muenzen": 0, "waffe": "PISTOLE"},
		{"id": "02_halb", "name": "VINCE", "slot": 2, "hp": 5, "max": 10, "runde": 4,
			"score": 1240, "muenzen": 37, "waffe": "SCHROTFLINTE"},
		{"id": "03_kritisch", "name": "MIA", "slot": 3, "hp": 1, "max": 10, "runde": 7,
			"score": 8930, "muenzen": 212, "waffe": "LASER"},
		{"id": "04_ohne_waffe", "name": "HELD", "slot": 4, "hp": 3, "max": 5, "runde": 12,
			"score": 21500, "muenzen": 640, "waffe": ""},
	]
	for f in faelle:
		hud.call("setze_spieler", str(f["name"]), int(f["slot"]))
		hud.call("setze_hp", int(f["hp"]), int(f["max"]))
		hud.call("setze_runde", int(f["runde"]))
		hud.call("setze_score", int(f["score"]))
		hud.call("setze_muenzen", int(f["muenzen"]))
		hud.call("setze_waffe", str(f["waffe"]))
		await get_tree().create_timer(0.25).timeout
		await _shot("v188/ui/%s.png" % str(f["id"]))
	print("[UIBLATT][ENDE] faelle=%d viewport=%s k=%.2f" % [faelle.size(), str(vp), UiStyle.k(vp)])

func _neustart188() -> void:
	# v1.88 (P1): Tod -> phase=over -> NEUE RUNDE -> Runde 1. Zwei Prozesse.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "server"
	var port: int = 7791
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	NetManager.ENET_PORT = port
	if rolle == "server":
		gm.call("set_game_mode", 2)
		gm.set("role_bildschirm", true)
		gm.call("start_lan_host", 2)
		var gestartet: bool = false
		for i in range(int(30.0 * 60.0)):
			await get_tree().physics_frame
			if NetManager.mp_ref == null:
				continue
			var sitze: int = (NetManager.mp_ref.get("spieler") as Dictionary).size()
			# Der Bildschirm hat keinen eigenen Sitz - ein Handy reicht.
			if not gestartet and sitze >= 1:
				gestartet = true
				gm.call("start_lan_run_as_host")
				print("[NEU188][SERVER] runde_gestartet=true sitze=%d" % sitze)
				# Alle Sitze umlegen: der Bildschirm hat keine Figur, also den
				# Over-Zustand direkt ausloesen.
				await get_tree().create_timer(1.5).timeout
				gm.call("_game_over_multiplayer")
				print("[NEU188][SERVER] over_gesetzt=true phase=%s" % str(
					(NetManager.mp_ref.get("zustand") as Dictionary).get("phase", "?")))
			if i % 120 == 119:
				var z: Dictionary = NetManager.mp_ref.get("zustand")
				print("[NEU188][SERVER] t=%.0fs phase_echt=%s runde=%d zustand=%d" % [
					float(i + 1) / 60.0, str(gm.call("mp_phase")), int(gm.get("wave")),
					int(gm.get("current_state"))])
		print("[NEU188][SERVER][ENDE]")
	else:
		gm.call("start_lan_join", "127.0.0.1")
		var geschickt: bool = false
		for i in range(int(26.0 * 60.0)):
			await get_tree().physics_frame
			if NetManager.mp_ref == null:
				continue
			var z: Dictionary = NetManager.mp_ref.get("zustand")
			if not geschickt and str(z.get("phase", "")) == "over":
				geschickt = true
				print("[NEU188][CLIENT] phase=over erkannt -> NEUE RUNDE senden")
				gm.call("_on_handy_neustart")
			if i % 120 == 119:
				print("[NEU188][CLIENT] t=%.0fs phase=%s runde=%d" % [
					float(i + 1) / 60.0, str(z.get("phase", "?")), int(gm.get("wave"))])
		print("[NEU188][CLIENT][ENDE]")

func _vegi188() -> void:
	# v1.88: Boden-Deko je Biom zaehlen (Bueschel/Blumen/Specks) - Beleg ohne Screenshot.
	for _f in range(14):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[VEGI188][FEHLER] map_generator=null")
		return
	var biomes: Array = ["earth", "mars", "desert", "volt", "jungle"]
	var saisons: Array = ["klar", "winter"]
	for b in biomes:
		for sa in saisons:
			mg.call("set_biome", str(b))
			mg.call("set_season", str(sa), false)
			mg.call("generate_map", int(gm.get("MAP_COLS")), int(gm.get("MAP_ROWS")), 32, 4711)
			await get_tree().process_frame
	print("[VEGI188][ENDE] biomes=%d saisons=%d" % [biomes.size(), saisons.size()])

func _disco188() -> void:
	# v1.88 (P2): Anzeige ohne IP. Server broadcastet, Client findet ihn in der Liste.
	for _f in range(14):
		await get_tree().process_frame
	_diag_bild_aus()
	var rolle: String = OS.get_environment("COMIC_MPROLLE")
	if rolle == "":
		rolle = "client"
	if rolle == "server":
		gm.set("role_bildschirm", true)
		gm.call("start_lan_host", 2)
		for i in range(int(14.0 * 60.0)):
			await get_tree().physics_frame
			if i == int(3.0 * 60.0):
				print("[DISCO188][SERVER] broadcast_laeuft=true")
		print("[DISCO188][SERVER][ENDE]")
	else:
		NetManager.disco_start()
		for i in range(int(12.0 * 60.0)):
			await get_tree().physics_frame
			if i % 120 == 119:
				print("[DISCO188][CLIENT] t=%.0fs eintraege=%d liste=%s" % [
					float(i + 1) / 60.0, NetManager.anzeigen.size(),
					str(NetManager.anzeigen.keys())])
		print("[DISCO188][CLIENT][ENDE]")

func _boden188() -> void:
	# v1.88: Bodenbild je Biom - zeigt, ob die eingebackenen Bodenpixel da sind.
	for _f in range(14):
		await get_tree().process_frame
	_diag_bild_aus()
	var uim0 = gm.get("ui_manager")
	if uim0 != null and uim0.get("role_screen") != null and is_instance_valid(uim0.get("role_screen")):
		(uim0.get("role_screen") as CanvasLayer).visible = false
	# Welt VOR dem Start festlegen - die Saison wird beim Bodenbacken
	# eingerechnet, nachtraegliches Umschalten aendert den Boden nicht mehr.
	var welt: String = OS.get_environment("COMIC_WELT")
	if welt == "":
		welt = "earth"
	gm.set("active_map", welt)
	gm.call("start_game", false, false)
	for _i in range(180):
		await get_tree().process_frame
		if gm.get("map_generator") != null:
			break
	var mg = gm.get("map_generator")
	var cam = gm.get("camera")
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v188/boden")
	var biomes: Array = [welt]
	for b in biomes:
		# Welt UND Saison umschalten, sonst bleibt die Blackout-Palette aktiv.
		gm.set("active_map", str(b))
		gm.set("season_id", "klar")
		mg.call("set_biome", str(b))
		mg.call("set_season", "klar", false)
		mg.call("generate_map", int(gm.get("MAP_COLS")), int(gm.get("MAP_ROWS")), 32, 9001)
		await get_tree().process_frame
		if cam != null and is_instance_valid(cam):
			(cam as Camera2D).make_current()
			(cam as Camera2D).global_position = Vector2(1200.0, 1000.0)
		await get_tree().create_timer(0.5).timeout
		# TEMP B180-MARS: erster Build im frischen Prozess — wird der Boden
		# ueberhaupt in den Viewport gezeichnet? Rect/Position/Viewport loggen.
		var bs = mg.get("base_sprite")
		if bs != null and is_instance_valid(bs):
			var vp: Rect2 = get_viewport().get_visible_rect()
			var tex: Texture2D = bs.get("texture")
			print("[BODEN188][KNOT] pos=%s global=%s rect=%s tex=%s sichtbar=%s z=%d viewport=%s" % [
				str(bs.position), str(bs.global_position), str(bs.get_rect()),
				str(tex.get_size()) if tex != null else "null", str(bs.visible),
				int(bs.z_index), str(vp)])
			if tex != null:
				var im: Image = tex.get_image()
				if im != null and not im.is_empty():
					print("[BODEN188][TEXPIX] c0=%s c1=%s center=%s" % [
						str(im.get_pixel(16, 16).to_html()), str(im.get_pixel(200, 200).to_html()),
						str(im.get_pixel(int(im.get_width() / 2), int(im.get_height() / 2)).to_html())])
		await _shot("v188/boden/%s_boden.png" % str(b))
		print("[BODEN188] biom=%s bild=true" % str(b))
	print("[BODEN188][ENDE]")

# v1.88 (A2): verbliebene Modi nutzen _bot_env weiterhin lokal.

func _vis188() -> void:
	# v1.88 (B188-7/8/9): Visueller In-Game-Nachweis der drei Nutzer-Fixes.
	# Fensterlauf fuer GPU-Shots; headless ueberspringt _shot automatisch.
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	var ui: Node = gm.get("ui_manager")
	var FXB = preload("res://scripts/systems/fx_burst.gd")
	# --- 1) Rollen-Schalter in den Einstellungen (B188-9) ---
	ui.call("_open_settings_page", "")
	await get_tree().create_timer(0.6).timeout
	await _shot("v188/vis/settings_rolle.png")
	var rolle_btn: Button = null
	var stapel: Array = [ui.get("settings_page")]
	while not stapel.is_empty() and rolle_btn == null:
		var n: Node = stapel.pop_back()
		if n == null or not is_instance_valid(n):
			continue
		if n is Button and str((n as Button).text).begins_with("ROLLE:"):
			rolle_btn = n as Button
		for c in n.get_children():
			stapel.append(c)
	if rolle_btn == null:
		print("[VIS188][ROLLE][FEHLER] knopf nicht gefunden")
	else:
		var vorher: bool = bool(gm.get("role_bildschirm"))
		rolle_btn.emit_signal("pressed")
		await get_tree().process_frame
		var nachher: bool = bool(gm.get("role_bildschirm"))
		print("[VIS188][ROLLE] vorher=%s nachher=%s text=%s" % [str(vorher), str(nachher), rolle_btn.text])
		await _shot("v188/vis/settings_rolle_gewechselt.png")
		rolle_btn.emit_signal("pressed")
		await get_tree().process_frame
		print("[VIS188][ROLLE] zurueck=%s" % str(bool(gm.get("role_bildschirm"))))
	ui.call("_close_settings_page")
	await get_tree().create_timer(0.3).timeout
	# --- 2) Herbst/Winter auf MITTEL und HOCH (B188-7) ---
	gm.set("active_map", "earth")
	gm.set("biome_id", "meadow")
	gm.call("start_game")
	await get_tree().create_timer(1.0).timeout
	for v in [["autumn", 1], ["autumn", 2], ["winter", 1], ["winter", 2]]:
		var s: String = str(v[0])
		var q: int = int(v[1])
		gm.set("season_id", s)
		gm.call("set_quality", q)
		gm.map_generator.set_season(s, false)
		var _lbl = gm.ui_manager.get("season_hud_label")
		if _lbl != null:
			_lbl.text = {"spring": "FRUEHLING", "summer": "SOMMER", "autumn": "HERBST", "winter": "WINTER"}.get(s, s.to_upper())
		gm.map_generator.generate_map(gm.MAP_COLS, gm.MAP_ROWS, gm.TILE_SIZE)
		await get_tree().create_timer(0.5).timeout
		var blumen: int = 0
		var fmm = gm.map_generator.get("flowers_mm")
		if fmm != null and fmm.multimesh != null:
			blumen = fmm.multimesh.instance_count
		print("[VIS188][VEG] saison=%s stufe=%d blumen=%d" % [s, q, blumen])
		await _shot("v188/vis/%s_stufe%d.png" % [s, q])
	# --- 3) Screen-Effects-Gate fuer Kamera-Shake (B188-8) ---
	var cam = gm.get("camera")
	if cam != null:
		gm.set("bildschirm_effekte", false)
		cam.offset = Vector2.ZERO
		FXB.shake(gm, 25.0, 0.6)
		await get_tree().create_timer(0.2).timeout
		var aus_len: float = cam.offset.length()
		gm.set("bildschirm_effekte", true)
		FXB.shake(gm, 25.0, 0.6)
		await get_tree().create_timer(0.2).timeout
		var an_len: float = cam.offset.length()
		print("[VIS188][FX] shake_aus=%.2f shake_an=%.2f (aus muss 0 sein)" % [aus_len, an_len])
		gm.set("bildschirm_effekte", false)
	# --- 4) Kampf im Winter: Monster erreichen den Spieler (Kontakt) ---
	for i in range(3):
		await get_tree().create_timer(4.0).timeout
		var hp = gm.get("player_health")
		var mc = gm.get("monster_container")
		var mz: int = mc.get_child_count() if mc != null else -1
		print("[VIS188][KAMPF] t=%ds hp=%s monster=%d" % [(i + 1) * 4, str(hp), mz])
		await _shot("v188/vis/kampf_winter_%d.png" % i)
	print("[VIS188][ENDE]")

func _lobbyui() -> void:
	for _f in range(16):
		await get_tree().process_frame
	_diag_bild_aus()
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v189")
	var ls = load("res://scripts/ui/overlays/lobby_screen.gd").new()
	get_tree().root.add_child(ls)
	ls.call("zeigen", true)
	await get_tree().create_timer(0.7).timeout
	await _shot("v189/lobby_screen.png")
	print("[LOBBYUI][ENDE] sichtbar=%s" % str(ls.visible))
	ls.queue_free()
	await get_tree().process_frame
	var lh = load("res://scripts/ui/overlays/lobby_handy.gd").new()
	get_tree().root.add_child(lh)
	lh.call("zeigen", true)
	await get_tree().create_timer(0.6).timeout
	await _shot("v189/lobby_handy.png")
	print("[LOBBYUI][HANDY] sichtbar=%s" % str(lh.visible))
	lh.queue_free()

func _lobbylogic() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var gl = load("res://scripts/core/gm/gm_lobby.gd").new()
	gl.host = gm if gm != null else self
	add_child(gl)
	gl.call("init_lobby", true)
	gl.call("beitritt", 2, "TOM", 1)
	gl.call("set_bereit", true)
	print("[LOBBYLOGIC] vor_set modus=%s seq=%d" % [str(gl.get("zustand").get("modus")), int(gl.get("zustand").get("seq"))])
	gl.call("request_set", 0, 1)
	await get_tree().process_frame
	print("[LOBBYLOGIC] nach_set modus=%s grad=%s seq=%d" % [str(gl.get("zustand").get("modus")), str(gl.get("zustand").get("grad")), int(gl.get("zustand").get("seq"))])
	gl.call("request_start")
	await get_tree().create_timer(2.8).timeout
	print("[LOBBYLOGIC][ENDE] phase=%s countdown=%d seq=%d game_mode=%d difficulty=%d runden=%s" % [str(gl.get("zustand").get("phase")), int(gl.get("zustand").get("countdown")), int(gl.get("zustand").get("seq")), int((gm if gm != null else self).get("game_mode")), int((gm if gm != null else self).get("difficulty")), str((gm if gm != null else self).get("round_difficulty"))])
	gl.queue_free()

func _lobbysync() -> void:
	var rolle := OS.get_environment("COMIC_MPROLLE")
	for _f in range(20):
		await get_tree().process_frame
	if rolle == "server":
		gm.call("start_lan_host", 2)
		print("[LOBBYSYNC][SRV] start lobby_ok=%s" % str(gm.get("lobby") != null))
		var _gestartet := false
		for _s in range(240):
			await get_tree().create_timer(1.0).timeout
			var lbA = gm.get("lobby")
			if lbA == null:
				continue
			if not _gestartet and _s > 10:
				var z0 = lbA.get("zustand")
				var sl = z0.get("slots", {})
				var _r := false
				for k in sl.keys():
					if bool(sl[k].get("verbunden", false)):
						_r = true
				if _r:
					print("[LOBBYSYNC][SRV] Handy verbunden -> request_start (auto)")
					lbA.call("request_start")
					_gestartet = true
		var lb = gm.get("lobby")
		var z = lb.get("zustand") if lb != null else {}
		print("[LOBBYSYNC][SRV-END] modus=%s grad=%s bereit=%s seq=%d slots=%s" % [str(z.get("modus")),str(z.get("grad")),str(z.get("bereit")),int(z.get("seq")),str(z.get("slots"))])
	else:
		gm.call("start_lan_join", "127.0.0.1")
		for _w in range(120):
			await get_tree().process_frame
			var mp = NetManager.mp_ref
			if mp != null and int(mp.get("mein_slot")) > 0:
				break
		await get_tree().create_timer(1.0).timeout
		for _k in range(6):
			var lb2 = gm.get("lobby")
			if lb2 != null:
				lb2.call("request_set", 0, 1)
				lb2.call("set_bereit", true)
				lb2.call("request_set", 1, 2)
				print("[LOBBYSYNC][CLI] gesendet k=%d" % _k)
			await get_tree().create_timer(2.0).timeout
		var z2 = gm.get("lobby").get("zustand") if gm.get("lobby") != null else {}
		print("[LOBBYSYNC][CLI-END] modus=%s grad=%s bereit=%s seq=%d" % [str(z2.get("modus")),str(z2.get("grad")),str(z2.get("bereit")),int(z2.get("seq"))])

