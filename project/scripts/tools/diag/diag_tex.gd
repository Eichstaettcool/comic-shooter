extends "res://scripts/tools/diag/diag_base.gd"
const SKON = preload("res://scripts/core/script_konstanten.gd")  # v1.88 (A3): Konstanten ueber die Script-Kette lesen
# v1.88 (SPEC A2, Batch 5): Tex/Sheets/Hut/Collection/Chest-Mess-Cluster
# Z1653-3731, unveraendert herueberschnitten.
# Modi: boss141, bossbanner, bossperf, bossrun, chestskip, cheststrip, coll, coll2, dcheck, hatfit, hatsheet, hatsheets, headmeas, iou, lang, loc141, loc2, menu141, modecheck, monbehave, monperf, monsheet, rigsheet, roundecon, roundperf, roundrun, rounds, shop141, skin141, stats141
func start(g: Node, m: String) -> void:
	gm = g
	mode = m
	if mode == "hatsheet":
		await get_tree().process_frame
		await _sheet_hats()
		get_tree().quit()
		return
	if mode == "rigsheet":
		await get_tree().process_frame
		await _sheet_rigs()
		get_tree().quit()
		return
	if mode == "iou":
		await get_tree().process_frame
		_iou_matrix()
		get_tree().quit()
		return
	if mode == "coll":
		await _coll_flow()
		get_tree().quit()
		return
	if mode == "coll2":
		await _coll_stress()
		get_tree().quit()
		return
	if mode == "chestskip":
		await _chest_skip_test()
		get_tree().quit()
		return
	if mode == "cheststrip":
		await _chest_strip_test()
		get_tree().quit()
		return
	if mode == "headmeas":
		await get_tree().process_frame
		_headmeas()
		get_tree().quit()
		return
	if mode == "hatfit":
		await get_tree().process_frame
		_hatfit_all()
		get_tree().quit()
		return
	if mode == "hatsheets":
		await get_tree().process_frame
		await _hat_sheets()
		get_tree().quit()
		return
	if mode == "rounds":
		await get_tree().process_frame
		_rounds_table()
		get_tree().quit()
		return
	if mode == "modecheck":
		await get_tree().process_frame
		_mode_check()
		get_tree().quit()
		return
	if mode == "roundperf":
		await _rounds_perf()
		get_tree().quit()
		return
	if mode == "roundecon":
		await get_tree().process_frame
		_rounds_economy()
		get_tree().quit()
		return
	if mode == "roundrun":
		await _rounds_run()
		get_tree().quit()
		return
	if mode == "dcheck":
		await _d_check()
		get_tree().quit()
		return
	if mode == "char":
		# D1-D5: neues Charakterfenster, Auswahl nur mit freigeschalteten Items
		for _f in range(8):
			await get_tree().process_frame
		var uimC = gm.get("ui_manager")
		var ssC = uimC.get("start_screen")
		# frisches Profil: nur 2 Huete, 2 Farben, 1 Skin
		gm.set("unlocked_hats", [0, 1])
		gm.set("unlocked_colors", [0, 1])
		gm.set("unlocked_rigs", [0])
		uimC.call("_open_char_page")
		await get_tree().create_timer(0.6).timeout
		var pg0 = uimC.get("char_page")
		var lsC = uimC.get("load_screen")
		if lsC != null:
			lsC.visible = false
			lsC.set_process(false)
		if ssC != null and pg0 != null:
			for ch in ssC.get_children():
				if ch != pg0:
					ch.visible = false
		await get_tree().create_timer(0.2).timeout
		await _shot("v136/232-char-neu.png")
		var pg = uimC.get("char_page")
		print("[TEST][D1] felder=%d scrollbar=%s" % [
			int((uimC.get("char_fields") as Dictionary).size()),
			str(pg is ScrollContainer)])
		# D3: Hut-Fenster mit nur 2 freien
		uimC.call("_on_char_field", "hat")
		await get_tree().create_timer(0.5).timeout
		await _shot("v136/232a-char-hut-wahl.png")
		# Wahl anwenden
		uimC.call("_apply_choice", "hat", 1)
		await get_tree().create_timer(0.4).timeout
		# D2: Feld-Pikto muss dem gewaehlten Hut entsprechen
		print("[TEST][D2] hut=%d name=%s" % [int(gm.get("p_hat")), str(gm.get("p_hat"))])
		await _shot("v136/232b-char-nach-wahl.png")
		# D4: Sammlung zeigt weiterhin alles
		uimC.call("show_collection")
		await get_tree().create_timer(0.6).timeout
		await _shot("v136/232c-sammlung.png")
		print("[TEST][D4] sammlung gesamt=%d frei=%d" % [
			int(gm.get("unlocked_hats").size()), int(gm.get("unlocked_hats").size())])
		get_tree().quit()
		return
	if mode == "lang":
		# K1-K3: Sprache umschalten, Menue und Shop auf ENGLISCH sichern
		for _f in range(10):
			await get_tree().process_frame
		var uimL = gm.get("ui_manager")
		var lsL = uimL.get("load_screen")
		if lsL != null:
			lsL.visible = false
			lsL.set_process(false)
		uimL.call("_on_lang_set", "en")
		await get_tree().create_timer(0.9).timeout
		await _shot("v136/237-menu-en.png")
		uimL.call("_open_chest_page")
		await get_tree().create_timer(0.9).timeout
		var pgL = uimL.get("chest_page")
		var ssL = uimL.get("start_screen")
		if ssL != null and pgL != null:
			for ch in ssL.get_children():
				if ch != pgL:
					ch.visible = false
		await get_tree().create_timer(0.5).timeout
		await _shot("v136/238-shop-en.png")
		# Einstellungen mit beiden Feldern
		uimL.call("_open_settings_page")
		await get_tree().create_timer(0.6).timeout
		await _shot("v136/239-settings-sprache.png")
		uimL.call("_on_lang_set", "de")
		await get_tree().create_timer(0.5).timeout
		print("[TEST][K] zurueck auf deutsch: lang=%s" % Loc.lang)
		get_tree().quit()
		return
	if mode == "loc2":
		# K3: alle Seiten in ENGLISCH, fehlende Woerterbuch-Eintraege sammeln
		for _f in range(10):
			await get_tree().process_frame
		var uimX = gm.get("ui_manager")
		var lsX = uimX.get("load_screen")
		if lsX != null:
			lsX.visible = false
			lsX.set_process(false)
		uimX.call("_on_lang_set", "en")
		await get_tree().create_timer(0.8).timeout
		for opener in ["_open_chest_page", "_open_char_page", "_open_maps_page",
				"_open_settings_page", "show_collection"]:
			uimX.call(opener)
			await get_tree().create_timer(0.5).timeout
		uimX.call("_open_chest_page")
		await get_tree().create_timer(0.5).timeout
		var pgX = uimX.get("chest_page")
		var ssX = uimX.get("start_screen")
		if ssX != null and pgX != null:
			for ch in ssX.get_children():
				if ch != pgX:
					ch.visible = false
		await get_tree().create_timer(0.6).timeout
		await _shot("v136/238-shop-en.png")
		# Pause + Run-HUD
		uimX.call("show_pause")
		await get_tree().create_timer(0.5).timeout
		await _shot("v136/242-pause-en.png")
		uimX.call("hide_pause")
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.2).timeout
		uimX.call("_open_stats_page")
		await get_tree().create_timer(0.6).timeout
		await _shot("v136/243-stats-en.png")
		Loc.dump_missing()
		print("[TEST][K] fehlend=%d uebersetzt=%d" % [Loc.missing_count(), Loc.stat_done])
		# v1.39: Testhygiene - das Profil darf nicht auf Englisch zurueckbleiben
		uimX.call("_on_lang_set", "de")
		await get_tree().create_timer(0.4).timeout
		print("[TEST][K] zurueck auf deutsch: lang=%s" % Loc.lang)
		get_tree().quit()
		return
	if mode == "menu141":
		await _menu141()
		get_tree().quit()
		return
	if mode == "shop141":
		await _shop141()
		get_tree().quit()
		return
	if mode == "stats141":
		await _stats141()
		get_tree().quit()
		return
	if mode == "loc141":
		await _loc141()
		get_tree().quit()
		return
	if mode == "boss141":
		await _boss_table141()
		get_tree().quit()
		return
	if mode == "bossrun":
		await _rounds_bossrun()
		get_tree().quit()
		return
	if mode == "bossbanner":
		await _boss_banner_shot()
		get_tree().quit()
		return
	if mode == "bossperf":
		await _boss_perf()
		get_tree().quit()
		return
	if mode == "monsheet":
		await _monster_sheet141()
		get_tree().quit()
		return
	if mode == "monbehave":
		await _monster_behave141()
		get_tree().quit()
		return
	if mode == "monperf":
		await _monster_perf141()
		get_tree().quit()
		return
	if mode == "skin141":
		await _skin141()
		get_tree().quit()
		return
	print("[DIAG][TEX] unbekannter modus=" + m)
	get_tree().quit()


func _sheet_hats() -> void:
	# M1: 29 Huete x 4 Rigs (Standard 0, Alien 8, Roboter 3, Wikinger 7)
	var rigs: Array = [0, 8, 3, 7]
	var cells: Array = []
	for hat in range(TextureManager.HAT_NAMES.size()):
		for rig in rigs:
			var tex: Texture2D = TextureManager.get_skin_hat_texture(0, int(rig), hat)
			cells.append({
				"tex": tex,
				"line1": "%d %s" % [hat, str(TextureManager.HAT_NAMES[hat])],
				"line2": str(TextureManager.RIG_NAMES[int(rig)]),
			})
	print("[SHEET] hats=%d rigs=%d kacheln=%d" % [
		TextureManager.HAT_NAMES.size(), rigs.size(), cells.size()])
	await _sheet(cells, 8, 170, 164,
		"v1.39 M1 - %d Huete x %d Rigs | je Vierergruppe: STANDARD - ALIEN - ROBOTER - WIKINGER" % [
			TextureManager.HAT_NAMES.size(), rigs.size()],
		"v139/hats_29x4.png")


func _sheet_rigs() -> void:
	# M2: alle Skins in Standardfarbe (Index 0), ohne Hut
	var cells: Array = []
	for i in range(TextureManager.RIG_NAMES.size()):
		cells.append({
			"tex": TextureManager.get_skin_texture(0, i),
			"line1": "%d %s" % [i, str(TextureManager.RIG_NAMES[i])],
			"line2": "",
		})
	print("[SHEET] rigs=%d" % TextureManager.RIG_NAMES.size())
	await _sheet(cells, 5, 190, 184,
		"v1.39 M2 - alle %d Skins in Standardfarbe (BLAU), ohne Hut" % TextureManager.RIG_NAMES.size(),
		"v139/rigs_25.png")


func _iou_mask(img: Image) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(img.get_width() * img.get_height())
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			m[y * img.get_width() + x] = 1 if img.get_pixel(x, y).a > 0.5 else 0
	return m


func _iou_matrix() -> void:
	# M3: Silhouetten-IoU jedes Skins gegen jeden anderen
	var n: int = TextureManager.RIG_NAMES.size()
	var masks: Array = []
	for i in range(n):
		var img: Image = _tex_img(TextureManager.get_skin_texture(0, i))
		if img == null:
			print("[RIG][IOU] FEHLER bild fehlt idx=%d" % i)
			masks.append(null)
			continue
		masks.append(_iou_mask(img))
	var werte: Array = []
	for a in range(n):
		for b in range(a + 1, n):
			if masks[a] == null or masks[b] == null:
				continue
			var ma: PackedByteArray = masks[a]
			var mb: PackedByteArray = masks[b]
			var inter: int = 0
			var uni: int = 0
			for k in range(ma.size()):
				var va: int = ma[k]
				var vb: int = mb[k]
				if va == 1 and vb == 1:
					inter += 1
				if va == 1 or vb == 1:
					uni += 1
			var v: float = 0.0 if uni == 0 else float(inter) / float(uni)
			werte.append([a, b, v])
			print("[RIG][IOU] a=%d b=%d wert=%.2f" % [a, b, v])
	# Tabelle schreiben
	var path := "C:/Users/vince/Games/comic-shooter/tools/rig_iou.md"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("[RIG][IOU] FEHLER datei nicht schreibbar: %s" % path)
		return
	f.store_line("# Silhouetten-IoU der Skins (v1.39 M3)")
	f.store_line("")
	f.store_line("Automatisch erzeugt von `COMIC_LANTEST=iou`. Maske = Alpha > 0,5, Bild 64x64, Standardfarbe, ohne Hut.")
	f.store_line("")
	f.store_line("## Matrix (Zeile a, Spalte b)")
	f.store_line("")
	var kopf := "| a\\b |"
	for b in range(n):
		kopf += " %d |" % b
	f.store_line(kopf)
	var sep := "|---|"
	for b in range(n):
		sep += "---|"
	f.store_line(sep)
	for a in range(n):
		var zeile := "| **%d %s** |" % [a, str(TextureManager.RIG_NAMES[a])]
		for b in range(n):
			if a == b:
				zeile += " - |"
				continue
			var v: float = 0.0
			for e in werte:
				if (int(e[0]) == a and int(e[1]) == b) or (int(e[0]) == b and int(e[1]) == a):
					v = float(e[2])
					break
			zeile += " %.2f |" % v
		f.store_line(zeile)
	f.store_line("")
	f.store_line("## Paare ueber 0,80 (Slop-Kandidaten fuer D1)")
	f.store_line("")
	var hoch: Array = []
	for e in werte:
		if float(e[2]) >= 0.80:
			hoch.append(e)
	hoch.sort_custom(func(x, y): return float(x[2]) > float(y[2]))
	if hoch.size() == 0:
		f.store_line("keine")
	else:
		for e in hoch:
			f.store_line("- %.2f  %d %s  vs  %d %s" % [float(e[2]),
				int(e[0]), str(TextureManager.RIG_NAMES[int(e[0])]),
				int(e[1]), str(TextureManager.RIG_NAMES[int(e[1])])])
	f.close()
	print("[RIG][IOU] paare=%d ueber80=%d datei=%s" % [werte.size(), hoch.size(), path])


func _count_nodes(n: Node) -> int:
	var c: int = 1
	for k in n.get_children():
		c += _count_nodes(k)
	return c


func _find_button_text(root: Node, text: String) -> Button:
	if root == null:
		return null
	for c in root.get_children():
		if c is Button and (c as Button).text == text:
			return c
		var r: Button = _find_button_text(c, text)
		if r != null:
			return r
	return null


func _find_back_button(pg: Node) -> Button:
	# Die Beschriftung laeuft durch den Uebersetzer (ZURUECK -> BACK).
	for t in ["ZURUECK", "ZURÜCK", "BACK", "Zurueck", "Zurück"]:
		var b: Button = _find_button_text(pg, t)
		if b != null:
			return b
	return null


func _nav_hit(ss: Node, id: String) -> Button:
	if ss == null:
		return null
	var tile: Node = ss.find_child("NavTile_%s" % id, true, false)
	if tile == null:
		return null
	for ch in tile.get_children():
		if ch is Button:
			return ch
	return null


func _coll_zaehler(pg: Node) -> String:
	var own_c: int = 0
	for i in range(TextureManager.COLOR_NAMES.size()):
		if (gm.get("unlocked_colors") as Array).has(i):
			own_c += 1
	var own_r: int = 0
	for i in range(TextureManager.RIG_NAMES.size()):
		if (gm.get("unlocked_rigs") as Array).has(i):
			own_r += 1
	var own_h: int = 0
	for i in range(TextureManager.HAT_NAMES.size()):
		if (gm.get("unlocked_hats") as Array).has(i):
			own_h += 1
	print("[COLL][ZAEHLER] farben=%d/%d skins=%d/%d huete=%d/%d" % [
		own_c, TextureManager.COLOR_NAMES.size(), own_r, TextureManager.RIG_NAMES.size(),
		own_h, TextureManager.HAT_NAMES.size()])
	print("[RIG][LISTE] anzahl=%d hats=%d farben=%d" % [
		TextureManager.RIG_NAMES.size(), TextureManager.HAT_NAMES.size(),
		TextureManager.COLOR_NAMES.size()])
	# Sektions-Header auslesen, damit Header und Zaehler vergleichbar sind
	var secs: Node = pg.find_child("CollectionSections", true, false)
	var txt: String = ""
	if secs != null:
		for s in secs.get_children():
			if s.get_child_count() > 0:
				var l := s.get_child(0) as Label
				if l != null:
					txt += "[%s] " % l.text.replace("  ", " ")
	print("[COLL][SEKTION] %s" % txt.strip_edges())
	var info := pg.find_child("CollectionInfo", true, false) as Label
	if info != null:
		print("[COLL][INFO] %s" % info.text.replace("  ", " ").strip_edges())
	return "farben=%d skins=%d huete=%d" % [own_c, own_r, own_h]


func _collect_buttons(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Button:
			out.append(c)
		_collect_buttons(c, out)


func _coll_readonly_test(pg: Node) -> int:
	# A5: Kacheln sind read-only - Klick darf p_color/p_rig/p_hat nicht aendern.
	var fehler: int = 0
	var secs: Node = pg.find_child("CollectionSections", true, false)
	if secs == null:
		print("[COLL][KLICK] FEHLER sektionen fehlen")
		return 1
	var namen: Array = ["farbe", "skin", "hut"]
	var idx: int = 0
	for s in secs.get_children():
		var btns: Array = []
		_collect_buttons(s, btns)
		if btns.is_empty():
			continue
		var b: Button = btns[0]
		var alt_c: int = int(gm.get("p_color"))
		var alt_r: int = int(gm.get("p_rig"))
		var alt_h: int = int(gm.get("p_hat"))
		var verb: int = b.pressed.get_connections().size()
		b.pressed.emit()
		await get_tree().process_frame
		var unveraendert: bool = alt_c == int(gm.get("p_color")) \
			and alt_r == int(gm.get("p_rig")) and alt_h == int(gm.get("p_hat"))
		var ignoriert: bool = unveraendert and b.disabled and verb == 0
		print("[COLL][KLICK] kachel=%s disabled=%s verbindungen=%d ignoriert=%s" % [
			str(namen[idx]) if idx < namen.size() else "?", str(b.disabled), verb, str(ignoriert)])
		if not ignoriert:
			fehler += 1
		idx += 1
	return fehler


func _coll_hat_switch(uim: Node) -> bool:
	var alt: int = int(gm.get("p_hat"))
	var frei: Array = gm.get("unlocked_hats")
	var gemerkt: Array = frei.duplicate()
	var ziel: int = -1
	for h in frei:
		if int(h) != alt:
			ziel = int(h)
			break
	if ziel < 0:
		ziel = 1 if alt != 1 else 2
		frei.append(ziel)
		gm.set("unlocked_hats", frei)
	uim.call("_open_char_page")
	await get_tree().create_timer(0.5).timeout
	uim.call("_on_char_field", "hat")
	await get_tree().create_timer(0.4).timeout
	uim.call("_apply_choice", "hat", ziel)
	await get_tree().create_timer(0.4).timeout
	var neu: int = int(gm.get("p_hat"))
	gm.set("unlocked_hats", gemerkt)
	uim.call("show_start_screen")
	await get_tree().create_timer(0.35).timeout
	print("[COLL][4] hutwechsel alt=%d ziel=%d neu=%d ok=%s" % [alt, ziel, neu, str(neu == ziel)])
	return neu == ziel


func _coll_flow() -> void:
	# M4: der INTERAKTIVE Weg (Menue-Kachel), nicht der Diag-Direktaufruf.
	var fehler: int = 0
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	# Sprache auf Deutsch stellen: die Beschriftungen kommen sonst aus dem
	# gespeicherten Profil (hier stand "en") und der Beleg waere gemischt.
	if str(gm.get("lang")) != "de":
		uim.call("_on_lang_set", "de")
		await get_tree().create_timer(0.6).timeout
	var ss = uim.get("start_screen")
	var nodes_start: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var hit := _nav_hit(ss, "coll")
	if hit == null:
		print("[COLL][FEHLER] Kachel NavTile_coll nicht gefunden")
		print("[COLL][ENDE] fehler=1")
		return
	print("[COLL][1] menue sichtbar=%s sprache=%s kachel=NavTile_coll knoten=%d" % [
		str(ss.visible), str(Loc.lang), nodes_start])
	var kinder_ref: int = -1
	var nodes_nach_erstem: int = -1
	for i in range(5):
		var t_auf: int = Time.get_ticks_msec()
		hit.pressed.emit()
		var dauer: int = Time.get_ticks_msec() - t_auf
		await get_tree().create_timer(0.45).timeout
		var pg = uim.get("collection_page")
		if pg == null:
			print("[COLL][FEHLER] nr=%d collection_page=null" % (i + 1))
			fehler += 1
			continue
		var kinder: int = _count_nodes(pg)
		if kinder_ref < 0:
			kinder_ref = kinder
		if i == 0:
			nodes_nach_erstem = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var sicht: bool = pg.visible
		print("[COLL][2] offen nr=%d sichtbar=%s kinder=%d aufbau_ms=%d" % [
			i + 1, str(sicht), kinder, dauer])
		print("[COLL][ZUSTAND] kinder=%d ref=%d gleich=%s" % [kinder, kinder_ref, str(kinder == kinder_ref)])
		if not sicht:
			print("[COLL][FEHLER] nr=%d sammlung nicht sichtbar" % (i + 1))
			fehler += 1
		if kinder != kinder_ref:
			print("[COLL][FEHLER] nr=%d kindzahl driftet (%d != %d)" % [i + 1, kinder, kinder_ref])
			fehler += 1
		_coll_zaehler(pg)
		if i == 0:
			await _shot("v139/coll-offen.png")
			var f_ro: int = await _coll_readonly_test(pg)
			fehler += f_ro
		if i == 4:
			# A4-Beleg: nach ZURUECK ist die Sammlung wieder benutzbar
			await _shot("v139/coll-reopen.png")
		var back := _find_back_button(pg)
		if back == null:
			print("[COLL][FEHLER] nr=%d ZURUECK-Knopf fehlt" % (i + 1))
			fehler += 1
		else:
			back.pressed.emit()
			await get_tree().create_timer(0.35).timeout
			var s2: bool = pg.visible
			var s3: bool = ss.visible
			print("[COLL][3] zu nr=%d sammlung_sichtbar=%s start_sichtbar=%s" % [i + 1, str(s2), str(s3)])
			if s2 or not s3:
				print("[COLL][FEHLER] nr=%d zurueck unvollstaendig" % (i + 1))
				fehler += 1
		if i == 2:
			var ok_hut: bool = await _coll_hat_switch(uim)
			if not ok_hut:
				fehler += 1
	# Endzustand + Knotenzahl gegen Leck (Basis = Stand nach dem 1. Oeffnen,
	# sonst zaehlt die einmalig gebaute Seite als "Leck")
	await get_tree().process_frame
	await get_tree().process_frame
	var nodes_ende: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("[COLL][PERF] nodes_start=%d nodes_nach_1=%d nodes_ende=%d delta=%d" % [
		nodes_start, nodes_nach_erstem, nodes_ende, nodes_ende - nodes_nach_erstem])
	var pg2 = uim.get("collection_page")
	if pg2 != null:
		print("[COLL][5] zurueck start_sichtbar=%s sammlung_sichtbar=%s" % [
			str(ss.visible), str(pg2.visible)])
	await _shot("v139/coll-zurueck.png")
	print("[COLL][ENDE] fehler=%d" % fehler)


func _coll_stress() -> void:
	# A1-Untersuchung: derselbe Weg wie M4, aber mit vollem Profil
	# (alle Farben/Skins/Huete) und Doppelklicks - die zwei Unterschiede,
	# die ein Spieler gegenueber dem Messnetz-Lauf hat.
	var fehler: int = 0
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var alt_c: Array = (gm.get("unlocked_colors") as Array).duplicate()
	var alt_h: Array = (gm.get("unlocked_hats") as Array).duplicate()
	var alt_r: Array = (gm.get("unlocked_rigs") as Array).duplicate()
	var alt_pc: int = int(gm.get("p_color"))
	var alt_ph: int = int(gm.get("p_hat"))
	var alt_pr: int = int(gm.get("p_rig"))
	var alles_c: Array = []
	for i in range(TextureManager.COLOR_NAMES.size()):
		alles_c.append(i)
	var alles_h: Array = []
	for i in range(TextureManager.HAT_NAMES.size()):
		alles_h.append(i)
	var alles_r: Array = []
	for i in range(TextureManager.RIG_NAMES.size()):
		alles_r.append(i)
	gm.set("unlocked_colors", alles_c)
	gm.set("unlocked_hats", alles_h)
	gm.set("unlocked_rigs", alles_r)
	gm.set("p_color", TextureManager.COLOR_NAMES.size() - 1)
	gm.set("p_hat", TextureManager.HAT_NAMES.size() - 1)
	gm.set("p_rig", TextureManager.RIG_NAMES.size() - 1)
	uim.call("refresh_profile_ui")
	await get_tree().create_timer(0.5).timeout
	var ss = uim.get("start_screen")
	var hit := _nav_hit(ss, "coll")
	if hit == null:
		print("[COLL2][FEHLER] kachel fehlt")
		print("[COLL][ENDE] fehler=1")
		return
	print("[COLL2][1] profil voll farben=%d huete=%d skins=%d p=(%d,%d,%d)" % [
		alles_c.size(), alles_h.size(), alles_r.size(),
		int(gm.get("p_color")), int(gm.get("p_rig")), int(gm.get("p_hat"))])
	# 1) Einzelklick mit vollem Profil
	var t0: int = Time.get_ticks_msec()
	hit.pressed.emit()
	await get_tree().create_timer(0.6).timeout
	var pg = uim.get("collection_page")
	print("[COLL2][2] offen dauer=%dms sichtbar=%s kinder=%d" % [
		Time.get_ticks_msec() - t0, str(pg != null and pg.visible),
		_count_nodes(pg) if pg != null else -1])
	if pg == null or not pg.visible:
		fehler += 1
		await _shot("v139/coll2-fehler.png")
	else:
		_coll_zaehler(pg)
		await _shot("v139/coll2-voll.png")
		# A1-Beleg: bei vollem Profil muss ZURUECK per Scroll erreichbar sein
		var sc = pg.find_child("CollectionScroll", true, false)
		var back0 := _find_back_button(pg)
		if sc is ScrollContainer and back0 != null:
			var scn: ScrollContainer = sc
			var max_v: int = int(scn.get_v_scroll_bar().max_value)
			scn.scroll_vertical = max_v
			await get_tree().process_frame
			await get_tree().process_frame
			var vr: Rect2 = Rect2(scn.global_position, scn.size).grow(-1.0)
			var br: Rect2 = Rect2(back0.global_position, back0.size)
			# Toleranz 6 px: Layout-Rundung + Panel-Innenabstand
			var erreichbar: bool = br.position.y >= vr.position.y - 6.0 \
				and br.end.y <= vr.end.y + 6.0
			print("[COLL2][6] scroll_max=%d seite_h=%d viewport=%s button=%s erreichbar=%s" % [
				max_v, int(scn.get_child(0).size.y), str(vr), str(br), str(erreichbar)])
			if not erreichbar:
				fehler += 1
			await _shot("v139/coll2-unten.png")
			scn.scroll_vertical = 0
			await get_tree().process_frame
		else:
			print("[COLL2][6] FEHLER kein ScrollContainer (sc=%s back=%s)" % [
				str(sc != null), str(back0 != null)])
			fehler += 1
	# 2) Doppelklick im gleichen Frame (Spieler tippt zweimal)
	hit.pressed.emit()
	hit.pressed.emit()
	await get_tree().create_timer(0.5).timeout
	pg = uim.get("collection_page")
	print("[COLL2][3] doppelklick sichtbar=%s kinder=%d" % [
		str(pg != null and pg.visible), _count_nodes(pg) if pg != null else -1])
	# 3) Schliessen, direkt wieder oeffnen, ohne Wartezeit
	var back := _find_back_button(pg) if pg != null else null
	if back == null:
		print("[COLL2][FEHLER] ZURUECK fehlt")
		fehler += 1
	else:
		back.pressed.emit()
		hit.pressed.emit()
		await get_tree().create_timer(0.5).timeout
		pg = uim.get("collection_page")
		print("[COLL2][4] schnellwechsel sichtbar=%s kinder=%d start=%s" % [
			str(pg != null and pg.visible), _count_nodes(pg) if pg != null else -1,
			str(ss.visible)])
		back = _find_back_button(pg) if pg != null else null
		if back != null:
			back.pressed.emit()
			await get_tree().create_timer(0.4).timeout
	# 4) Profil zuruecksetzen (nichts speichern)
	gm.set("unlocked_colors", alt_c)
	gm.set("unlocked_hats", alt_h)
	gm.set("unlocked_rigs", alt_r)
	gm.set("p_color", alt_pc)
	gm.set("p_hat", alt_ph)
	gm.set("p_rig", alt_pr)
	print("[COLL2][5] profil zurueck p=(%d,%d,%d)" % [alt_pc, alt_pr, alt_ph])
	await _shot("v139/coll2-ende.png")
	print("[COLL][ENDE] fehler=%d" % fehler)


func _chest_skip_test() -> void:
	# B2/B4: Skip im Shop-Overlay, echter Knopf (ChestSkip), Vergleich mit
	# dem Durchlauf ohne Skip (COMIC_CHEST_SKIP=0).
	var nutze_skip: bool = OS.get_environment("COMIC_CHEST_SKIP") != "0"
	var per_taste: bool = OS.get_environment("COMIC_CHEST_SKIP") == "taste"
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	# Spielerweg: Shop-Seite oeffnen, dann laeuft das Kisten-Overlay darueber
	uim.call("_open_chest_page")
	await get_tree().create_timer(0.7).timeout
	var cl := CanvasLayer.new()
	cl.layer = 120
	add_child(cl)
	var ui = load("res://scripts/ui/chest_ui.gd").new()
	ui.setup(gm)
	cl.add_child(ui)
	var res: Dictionary = { "kind": "hat", "index": 5, "rarity": "legendary",
		"name": "KRONE", "duplicate": false, "ok": true, "gold": 0 }
	var fertig: Dictionary = { "payload": {}, "ms": 0 }
	ui.connect("finished", func(p):
		fertig["payload"] = p
		fertig["ms"] = Time.get_ticks_msec())
	ui.connect("closed", func():
		uim.call("_on_chest_closed"))
	ui.call("open", "standard", res)
	await get_tree().create_timer(0.30).timeout
	var skip_btn = ui.find_child("ChestSkip", true, false)
	print("[CHEST][SKIP] knopf_vorhanden=%s sichtbar=%s" % [
		str(skip_btn != null), str((skip_btn as Button).visible if skip_btn != null else false)])
	await _shot("v139/chest-skip-knopf.png")
	if nutze_skip:
		var t_press: int = Time.get_ticks_msec()
		if per_taste:
			# B1: Weg ueber die Action ui_cancel (Tastatur/Gamepad/Android-Zurueck)
			var ev := InputEventAction.new()
			ev.action = "ui_cancel"
			ev.pressed = true
			get_viewport().push_input(ev)
			print("[CHEST][SKIP] ausgeloest per taste=ui_cancel")
		else:
			(skip_btn as Button).pressed.emit()
			print("[CHEST][SKIP] ausgeloest per knopf=ChestSkip")
		await get_tree().create_timer(0.2).timeout
		var dt: float = float(Time.get_ticks_msec() - t_press) / 1000.0
		print("[CHEST][SKIP] messung dauer=%.2f s grenze=0.50 ok=%s" % [dt, str(dt <= 0.5)])
		await _shot("v139/chest-skip.png")
	else:
		var dur: float = float(ui.get("duration"))
		await get_tree().create_timer(dur + 0.9).timeout
		await _shot("v139/chest-noskip.png")
	var p: Dictionary = fertig["payload"]
	var gleich: bool = str(p.get("kind", "")) == str(res.get("kind", "")) \
		and int(p.get("index", -1)) == int(res.get("index", -2)) \
		and str(p.get("rarity", "")) == str(res.get("rarity", "")) \
		and str(p.get("name", "")) == str(res.get("name", "")) \
		and int(p.get("gold", -1)) == int(res.get("gold", -2))
	print("[CHEST][RESULT] ok=%s skip=%s kind=%s index=%d rarity=%s name=%s gold=%d gleich=%s" % [
		str(not p.is_empty()), str(nutze_skip), str(p.get("kind", "?")),
		int(p.get("index", -1)), str(p.get("rarity", "?")), str(p.get("name", "?")),
		int(p.get("gold", 0)), str(gleich)])
	# WEITER druecken -> closed -> Shop muss zurueckkommen
	var weiter := _find_button_text(ui, "WEITER")
	if weiter != null:
		weiter.pressed.emit()
		await get_tree().create_timer(0.4).timeout
	var cp = uim.get("chest_page")
	print("[CHEST][CLOSED] shop_seite_sichtbar=%s" % str(cp != null and (cp as Control).visible))
	await _shot("v139/chest-nach-skip-shop.png")
	print("[CHEST][ENDE] fertig")


func _chest_strip_test() -> void:
	# B5: drei Oeffnungen hintereinander - Laufband-Reihe und Gewinner-Position
	# muessen sich jedes Mal unterscheiden, der Gewinn bleibt der aus `result`.
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	uim.call("_open_chest_page")
	await get_tree().create_timer(0.6).timeout
	var cl := CanvasLayer.new()
	cl.layer = 120
	add_child(cl)
	var hashes: Array = []
	var posen: Array = []
	for lauf in range(3):
		var ui = load("res://scripts/ui/chest_ui.gd").new()
		ui.setup(gm)
		cl.add_child(ui)
		var res: Dictionary = { "kind": "hat", "index": 5, "rarity": "legendary",
			"name": "KRONE", "duplicate": false, "ok": true }
		ui.call("open", "standard", res)
		await get_tree().create_timer(0.25).timeout
		var sig: String = str(ui.get("strip_sig"))
		var pos: int = int(ui.get("_win_index"))
		hashes.append(sig.hash())
		posen.append(pos)
		print("[CHEST][STRIP] lauf=%d pos=%d hash=%d anfang=%s" % [
			lauf + 1, pos, sig.hash(), sig.substr(0, 54)])
		if lauf == 0:
			await _shot("v139/chest-strip-1.png")
		ui.call("_skip")
		await get_tree().create_timer(0.15).timeout
		ui.queue_free()
		await get_tree().create_timer(0.1).timeout
	var verschieden: int = 0
	if hashes.size() == 3:
		if hashes[0] != hashes[1]:
			verschieden += 1
		if hashes[0] != hashes[2]:
			verschieden += 1
		if hashes[1] != hashes[2]:
			verschieden += 1
	var posen_verschieden: bool = not (posen[0] == posen[1] and posen[1] == posen[2])
	print("[CHEST][STRIP] verschieden=%d/3 positionen=%s pos_verschieden=%s" % [
		verschieden, str(posen), str(posen_verschieden)])
	print("[CHEST][ENDE] strip fertig")


func _headmeas() -> void:
	var gc = load("res://scripts/texture/gen_characters.gd")
	print("[HEAD][START] rigs=%d" % TextureManager.RIG_NAMES.size())
	for i in range(TextureManager.RIG_NAMES.size()):
		var body: Image = _tex_img(TextureManager.get_skin_texture(0, i))
		var hm: Dictionary = gc._head_metrics(body)
		print("[HEAD] rig=%d name=%s top=%.0f cx=%.0f w=%.0f links=%.0f rechts=%.0f (alter_anker=%d)" % [
			i, str(TextureManager.RIG_NAMES[i]), float(hm["top"]), float(hm["cx"]),
			float(hm["w"]), float(hm["links"]), float(hm["rechts"]),
			int(TextureManager.HEAD_ANCHOR[i])])


func _hat_metrics(head: Dictionary, hat_img: Image) -> Dictionary:
	var hx0: float = float(head["links"])
	var hx1: float = float(head["rechts"])
	var htop: float = float(head["top"])
	var hx0m: int = -1
	var hx1m: int = -1
	var hy0: int = -1
	var hy1: int = -1
	var total: int = 0
	var aussen: int = 0
	for y in range(hat_img.get_height()):
		for x in range(hat_img.get_width()):
			if hat_img.get_pixel(x, y).a <= 0.10:
				continue
			total += 1
			if hx0m < 0 or x < hx0m:
				hx0m = x
			if x > hx1m:
				hx1m = x
			if hy0 < 0:
				hy0 = y
			hy1 = y
			# "aussen" = neben dem Kopf (auf Kopfhoehe oder tiefer) und
			# weiter als 4 px von der Kopfsilhouette entfernt
			if float(y) >= htop and (float(x) < hx0 - 4.0 or float(x) > hx1 + 4.0):
				aussen += 1
	if total == 0:
		return { "ueberstand": 99, "ueber_l": 99, "ueber_r": 99, "schweben": 99,
			"aussen_proz": 100.0, "px": 0, "y0": 0, "y1": 0 }
	var ueber_l: int = maxi(0, int(round(hx0 - float(hx0m))))
	var ueber_r: int = maxi(0, int(round(float(hx1m) - hx1)))
	var schweben: int = maxi(0, int(round(htop - float(hy1))))
	return {
		"ueberstand": maxi(ueber_l, ueber_r),
		"ueber_l": ueber_l,
		"ueber_r": ueber_r,
		"schweben": schweben,
		"aussen_proz": 100.0 * float(aussen) / float(total),
		"px": total,
		"y0": hy0,
		"y1": hy1,
	}


func _hat_color(hat_img: Image) -> Dictionary:
	# Dominante Farbe eines Hut-Layers: Pixel mit der hoechsten Saettigung,
	# plus Breite/Hoehe der Silhouette (fuer C6).
	var best: Color = Color(0, 0, 0, 0)
	var best_s: float = -1.0
	var x0: int = -1
	var x1: int = -1
	var y0: int = -1
	var y1: int = -1
	for y in range(hat_img.get_height()):
		for x in range(hat_img.get_width()):
			var c: Color = hat_img.get_pixel(x, y)
			if c.a <= 0.5:
				continue
			if x0 < 0 or x < x0:
				x0 = x
			if x > x1:
				x1 = x
			if y0 < 0:
				y0 = y
			y1 = y
			if c.s > best_s:
				best_s = c.s
				best = c
	if x1 < 0:
		return { "hue": 0.0, "w": 0, "h": 0 }
	return { "hue": best.h * 360.0, "w": x1 - x0 + 1, "h": y1 - y0 + 1 }


func _hatfit_all() -> void:
	# C2/C3/C4/C5/C7: Hutpixel gegen die gemessene Kopfsilhouette.
	var gc = load("res://scripts/texture/gen_characters.gd")
	# Diese Huete schweben absichtlich (Halo, Drohne): kein "beruehren"-Zwang,
	# aber sie muessen mittig und innerhalb Kopf + 4 px bleiben.
	var floats: Array = [10, 20, 21, 23]   # v1.41: Halo, Kristall-Halo, Drohne, Sternen-Halo
	# Diese "Huete" sitzen am Koerper - Kopfdaten sind darauf nicht anwendbar.
	var body: Array = [15, 16, 22]   # v1.41: Abzeichen, Rucksack, Schulterplatten
	var rigs: Array = []
	for i in range(TextureManager.RIG_NAMES.size()):
		rigs.append(i)
	var zeilen: Array = []
	var fail_relevant: int = 0
	var faelle: int = 0
	var faelle_relevant: int = 0
	for rig in rigs:
		var body_img: Image = _tex_img(TextureManager.get_skin_texture(0, int(rig)))
		var head: Dictionary = gc._head_metrics(body_img)
		for hat in range(1, TextureManager.HAT_NAMES.size()):
			var hl: Image = gc._hat_layer_for(int(hat), head, 1.0, int(rig))
			var m: Dictionary = _hat_metrics(head, hl)
			faelle += 1
			var typ: String = "kopf"
			if hat in body:
				typ = "koerper"
			elif hat in floats:
				typ = "schwebt"
			var ok_u: bool = int(m["ueberstand"]) <= 4
			var ok_s: bool = int(m["schweben"]) <= 2
			var ok_a: bool = float(m["aussen_proz"]) <= 0.001
			var mittig: bool = absi(int(m["ueber_l"]) - int(m["ueber_r"])) <= 2
			var ok: bool = false
			if typ == "koerper":
				ok = true
			elif typ == "schwebt":
				ok = ok_u and ok_a and mittig
			else:
				ok = ok_u and ok_s and ok_a
				faelle_relevant += 1
			if not ok:
				fail_relevant += 1
			print("[HAT][SITZ] hut=%d rig=%d typ=%s ueberstand=%d (l=%d r=%d) schweben=%d aussen_proz=%.1f ok=%s" % [
				hat, int(rig), typ, int(m["ueberstand"]), int(m["ueber_l"]), int(m["ueber_r"]),
				int(m["schweben"]), float(m["aussen_proz"]), str(ok)])
			zeilen.append([int(rig), hat, typ, int(m["ueberstand"]), int(m["schweben"]),
				float(m["aussen_proz"]), str(ok)])
	print("[HAT][SITZ] ERGEBNIS paare=%d kopfpaare=%d fehler=%d" % [
		faelle, faelle_relevant, fail_relevant])
	# C6: STROHHUT (7) muss sich farblich UND in der Silhouette von der
	# WOLLMUETZE (5) unterscheiden.
	var body0: Image = _tex_img(TextureManager.get_skin_texture(0, 0))
	var head0: Dictionary = gc._head_metrics(body0)
	var c5: Dictionary = _hat_color(gc._hat_layer_for(5, head0, 1.0, 0))
	var c7: Dictionary = _hat_color(gc._hat_layer_for(7, head0, 1.0, 0))
	var dh: float = absf(float(c5["hue"]) - float(c7["hue"]))
	if dh > 180.0:
		dh = 360.0 - dh
	var r5: float = float(c5["w"]) / maxf(1.0, float(c5["h"]))
	var r7: float = float(c7["w"]) / maxf(1.0, float(c7["h"]))
	var dratio: float = absf(r5 - r7) / maxf(0.001, maxf(r5, r7)) * 100.0
	print("[HAT][C6] wollm hue=%.0f w/h=%.2f | stroh hue=%.0f w/h=%.2f | farbton_diff=%.0f (Ziel >=25) form_diff=%.0f%% (Ziel >=20) ok=%s" % [
		float(c5["hue"]), r5, float(c7["hue"]), r7, dh, dratio,
		str(dh >= 25.0 and dratio >= 20.0)])
	# Tabelle schreiben
	var path := "C:/Users/vince/Games/comic-shooter/tools/hat_fit.md"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("[HAT][SITZ] FEHLER datei nicht schreibbar")
		return
	f.store_line("# Hut-Sitz (v1.39 C7) - Hutpixel gegen gemessene Kopfsilhouette")
	f.store_line("")
	f.store_line("Regeln: `ueberstand` = seitlicher Ueberstand des Hutes ueber den Kopf in px (<= 4),")
	f.store_line("`schweben` = Abstand Hutunterkante zu Kopfoberkante in px (<= 2),")
	f.store_line("`aussen` = Hutpixel neben dem Kopf (auf Kopfhoehe, > 4 px entfernt) in Prozent (0 %).")
	f.store_line("")
	f.store_line("## Fehleruebersicht")
	f.store_line("")
	f.store_line("- Paare gesamt: %d" % faelle)
	f.store_line("- davon Kopfpaare (Regeln anwendbar): %d" % faelle_relevant)
	f.store_line("- Fehler in den Kopfpaaren: %d" % fail_relevant)
	f.store_line("- Koerper-Items (Abzeichen, Rucksack, Blitz, Schulterplatten, Aura): keine Kopfdaten")
	f.store_line("- Schwebe-Items (Halo, Kristall-Halo, Sternen-Halo, Drohne): duerfen schweben,")
	f.store_line("  muessen aber mittig und innerhalb Kopf + 4 px bleiben")
	f.store_line("")
	f.store_line("## Alle Paare")
	f.store_line("")
	f.store_line("| rig | skin | hut | hutname | typ | ueberstand | schweben | aussen % | ok |")
	f.store_line("|---|---|---|---|---|---|---|---|---|")
	for z in zeilen:
		f.store_line("| %d | %s | %d | %s | %s | %d | %d | %.1f | %s |" % [
			int(z[0]), str(TextureManager.RIG_NAMES[int(z[0])]), int(z[1]),
			str(TextureManager.HAT_NAMES[int(z[1])]), str(z[2]), int(z[3]), int(z[4]),
			float(z[5]), str(z[6])])
	f.close()
	print("[HAT][SITZ] tabelle=%s" % path)


func _tex_alt(rig: int, hat: int) -> Texture2D:
	# Reproduziert den ALTEN Sitz (nur y-Verschiebung um HEAD_ANCHOR-21,
	# keine Skalierung) - fuer die Vorher/Nachher-Blaetter.
	var gc = load("res://scripts/texture/gen_characters.gd")
	var body: Image = _tex_img(TextureManager.get_skin_texture(0, rig)).duplicate()
	var layer := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	layer.fill(Color(0, 0, 0, 0))
	gc._draw_hat(layer, hat)
	var dy: int = int(round(float(TextureManager.HEAD_ANCHOR[clampi(rig, 0, 24)]) - 21.0))
	body.blend_rect(layer, Rect2i(0, 0, 64, 64), Vector2i(0, dy))
	return ImageTexture.create_from_image(body)


func _hat_sheets() -> void:
	# C2: KAPPE auf allen 25 Rigs
	var cells: Array = []
	for rig in range(TextureManager.RIG_NAMES.size()):
		cells.append({
			"tex": TextureManager.get_skin_hat_texture(0, rig, 1),
			"line1": "%d %s" % [rig, str(TextureManager.RIG_NAMES[rig])],
			"line2": "KAPPE",
		})
	print("[SHEET] kappe rigs=%d" % cells.size())
	await _sheet(cells, 7, 180, 176,
		"v1.39 C2 - KAPPE auf allen %d Skins (Ueberstand <= 4 px, kein Schweben)" % TextureManager.RIG_NAMES.size(),
		"v139/hats_kappe_25.png")

	# C3: Alien (Rig 8), 8 Huete vorher/nachher
	var alien_hats: Array = [1, 4, 2, 3, 9, 5, 7, 12]
	var cells2: Array = []
	for h in alien_hats:
		cells2.append({
			"tex": _tex_alt(8, int(h)),
			"line1": "%d %s" % [int(h), str(TextureManager.HAT_NAMES[int(h)])],
			"line2": "VORHER (alter Anker)",
		})
	for h in alien_hats:
		cells2.append({
			"tex": TextureManager.get_skin_hat_texture(0, 8, int(h)),
			"line1": "%d %s" % [int(h), str(TextureManager.HAT_NAMES[int(h)])],
			"line2": "NACHHER (gemessener Kopf)",
		})
	print("[SHEET] alien huete=%d (vorher/nachher)" % alien_hats.size())
	await _sheet(cells2, 8, 180, 176,
		"v1.39 C3 - ALIEN (Rig 8): 8 Huete, oben VORHER, unten NACHHER",
		"v139/hats_alien.png")

	# C4: Roboter (3) + Mars-Marschall (5), KAPPE vorher/nachher
	var cells3: Array = []
	for rig in [3, 5]:
		cells3.append({
			"tex": _tex_alt(int(rig), 1),
			"line1": "%d %s" % [int(rig), str(TextureManager.RIG_NAMES[int(rig)])],
			"line2": "KAPPE VORHER",
		})
	for rig in [3, 5]:
		cells3.append({
			"tex": TextureManager.get_skin_hat_texture(0, int(rig), 1),
			"line1": "%d %s" % [int(rig), str(TextureManager.RIG_NAMES[int(rig)])],
			"line2": "KAPPE NACHHER",
		})
	print("[SHEET] roboter_mars zellen=%d" % cells3.size())
	await _sheet(cells3, 4, 200, 190,
		"v1.39 C4 - ROBOTER (3) + MARS-MARSCHALL (5): KAPPE vorher/nachher",
		"v139/hats_roboter_mars.png")


func _d_check() -> void:
	# D2: Migration mit Altprofil (p_rig=12, p_hat=3)
	# D5: Namen/Raritaeten/Zeichenarme muessen deckungsgleich sein
	# D6: Debug "ALLE SKINS FREISCHALTEN" wirkt wirklich
	var fehler: int = 0
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)

	# ---- D5: Verdrahtung ----
	var names_n: int = TextureManager.RIG_NAMES.size()
	var konst: Dictionary = SKON.karte(gm.get_script())
	var rar_arr: Array = konst.get("RIG_RARITY", [])
	var hat_rar_arr: Array = konst.get("HAT_RARITY", [])
	var rar_n: int = rar_arr.size()
	var arme_n: int = _count_rig_arms()
	print("[RIG][CHECK] names=%d rarity=%d arme=%d hats=%d hat_rarity=%d" % [
		names_n, rar_n, arme_n, TextureManager.HAT_NAMES.size(), hat_rar_arr.size()])
	if names_n != rar_n or names_n != arme_n or hat_rar_arr.size() != TextureManager.HAT_NAMES.size():
		print("[RIG][CHECK] FEHLER: Laengen weichen ab")
		fehler += 1

	# ---- D2: Altprofil laden ----
	var pfad := "user://profile.save"
	var backup := PackedByteArray()
	if FileAccess.file_exists(pfad):
		backup = FileAccess.get_file_as_bytes(pfad)
	var alt: Dictionary = {
		"name": "HELD", "color": 2, "hat": 3, "unlocked": [0, 3, 5],
		"unlocked_rigs": [0, 12], "p_rig": 12, "gold": 4242, "xp_total": 0,
		"unlocked_colors": [0, 1, 2], "unlocked_maps": ["earth"], "active_map": "earth",
		"lang": "de"
	}
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	if f != null:
		f.store_var(alt)
		f.close()
	gm.call("_load_profile")
	await get_tree().process_frame
	print("[PROFILE][CHECK] nach_migration p_rig=%d p_hat=%d rig_id=%s hat_id=%s" % [
		int(gm.get("p_rig")), int(gm.get("p_hat")),
		str(gm.get_meta("p_rig_id", "?")), str(gm.get_meta("p_hat_id", "?"))])
	var ok_rig: bool = int(gm.get("p_rig")) == 12 and int(gm.get("p_hat")) == 3
	if not ok_rig:
		print("[PROFILE][CHECK] FEHLER: Figur hat sich geaendert")
		fehler += 1
	# "Neustart": dieselbe Datei erneut laden (jetzt v3)
	gm.call("_load_profile")
	await get_tree().process_frame
	print("[PROFILE][CHECK] nach_neustart p_rig=%d p_hat=%d rig=%s hut=%s" % [
		int(gm.get("p_rig")), int(gm.get("p_hat")),
		str(TextureManager.RIG_NAMES[int(gm.get("p_rig"))]),
		str(TextureManager.HAT_NAMES[int(gm.get("p_hat"))])])
	if int(gm.get("p_rig")) != 12 or int(gm.get("p_hat")) != 3:
		print("[PROFILE][CHECK] FEHLER: Neustart verliert die Figur")
		fehler += 1
	await _shot("v139/profil-v3.png")

	# ---- D6: Debug-Unlock ----
	gm.call("debug_unlock_all")
	await get_tree().create_timer(0.4).timeout
	var rigs_own: int = (gm.get("unlocked_rigs") as Array).size()
	print("[DEBUG][CHECK] rigs=%d/%d" % [rigs_own, TextureManager.RIG_NAMES.size()])
	if rigs_own < TextureManager.RIG_NAMES.size():
		print("[DEBUG][CHECK] FEHLER: nicht alle Skins frei")
		fehler += 1
	# Sammlung muss die neuen Skins zeigen
	uim.call("show_collection")
	await get_tree().create_timer(0.7).timeout
	var pg = uim.get("collection_page")
	if pg != null:
		_coll_zaehler(pg)
		await _shot("v139/sammlung-v139.png")

	# ---- Profil zurueckschreiben (Original) ----
	if backup.size() > 0:
		var w := FileAccess.open(pfad, FileAccess.WRITE)
		if w != null:
			w.store_buffer(backup)
			w.close()
		gm.call("_load_profile")
		await get_tree().process_frame
		print("[PROFILE][RESTORE] zurueck p_rig=%d p_hat=%d gold=%d" % [
			int(gm.get("p_rig")), int(gm.get("p_hat")), int(gm.get("gold"))])
	print("[D][ENDE] fehler=%d" % fehler)


func _count_rig_arms() -> int:
	# Zaehlt die case-Zweige in _make_player_rig (Zeichenarme je Skin).
	var src: String = FileAccess.get_file_as_string("res://scripts/texture/gen_characters.gd")
	var start: int = src.find("static func _make_player_rig(")
	if start < 0:
		return -1
	var ende: int = src.find("static func _make_hat_icon(", start)
	if ende < 0:
		ende = src.length()
	var block: String = src.substr(start, ende - start)
	var n: int = 0
	var default_zweig: bool = false
	for zeile in block.split("\n"):
		var t: String = zeile.strip_edges()
		if t == "_:":
			default_zweig = true
			continue
		if t.ends_with(":") and t.length() <= 4 and t.substr(0, t.length() - 1).is_valid_int():
			n += 1
	# Der STANDARD-Skin laeuft ueber den Default-Zweig `_:`
	if default_zweig:
		n += 1
	return n


func _process(d: float) -> void:
	t += d


# ================================================================
# v1.40 — RUNDEN-Modus
# ================================================================

func _rounds_table() -> void:
	# W0.1/W5.1: Plan der 30 Runden + Monotonie-Nachweis
	var lines: Array = []
	lines.append("# Runden-Plan v1.40 (automatisch erzeugt mit `COMIC_LANTEST=rounds`)\n")
	lines.append("| Runde | Thema | Gruppen | Monster | HP gesamt | hp_mult | spd_mult |")
	lines.append("|---|---|---|---|---|---|---|")
	var prev: float = -1.0
	var monoton: bool = true
	var max_count: int = 0
	for r in range(1, Rounds.ROUND_COUNT + 1):
		var d: Dictionary = Rounds.def_for(r)
		var th: Dictionary = Rounds.theme_of(r)
		var hp: float = Rounds.hp_total(r, "normal")
		var n: int = Rounds.monster_count(r)
		max_count = maxi(max_count, n)
		if hp <= prev:
			monoton = false
		prev = hp
		print("[WAVE][PLAN] runde=%d gruppen=%d monster=%d hp=%.1f mult=%.2f spd=%.2f thema=%s" % [
			r, (d["groups"] as Array).size(), n, hp, Rounds.hp_mult(r, "normal"),
			Rounds.spd_mult(r), str(th.get("name", ""))])
		lines.append("| %d | %s | %d | %d | %.0f | %.2f | %.2f |" % [
			r, str(th.get("name", "-")), (d["groups"] as Array).size(), n, hp,
			Rounds.hp_mult(r, "normal"), Rounds.spd_mult(r)])
	lines.append("\n**Monoton:** %s · **max. Monster je Runde:** %d (Deckel %d)" % [
		str(monoton), max_count, int(Rounds.MAX_MONSTER)])
	print("[WAVE][PLAN] ERGEBNIS runden=%d monoton=%s max_monster=%d deckel=%s" % [
		Rounds.ROUND_COUNT, str(monoton), max_count, str(max_count <= int(Rounds.MAX_MONSTER))])
	for grad in ["leicht", "normal", "hart"]:
		print("[WAVE][DIFF] grad=%s herzen_start=%d hp_mult=%.2f preis_mult=%.2f" % [
			grad, int(Rounds.DIFFICULTY[grad]["herzen"]),
			float(Rounds.DIFFICULTY[grad]["hp"]), float(Rounds.DIFFICULTY[grad]["preis"])])
	# W0.3: Vergleichswert aus dem alten Modus (game_mode = 1, Formel aus core/waves.gd)
	var blines: Array = ["# Baseline alter Wellen-Modus (game_mode=1, Formel)\n",
		"| Welle | Monster | hp_mult | spd_mult | HP-Summe (Modell) |", "|---|---|---|---|---|"]
	var hp_mix: float = 4.2     # Mittelwert der Monster-HP (GREEN 3 … ORANGE 12)
	for w in range(1, 11):
		# v1.56: WAVE_BALANCE ist entfernt - die Werte kommen aus Balance.
		var hpm: float = Balance.hp_mult(w, "normal")
		var spd: float = Balance.spd_mult(w)
		var ziel: float = Balance.ziel_druck("wellen", "normal", float(w) * 40.0)
		var cnt: int = Balance.anzahl_fuer_druck(ziel, hpm, 10.0)
		var hpsum: float = float(cnt) * hp_mix * hpm
		print("[WAVE][BASE] welle=%d monster=%d hp_mult=%.2f spd_mult=%.2f hp_summe=%.0f druck=%.2f" % [
			w, cnt, hpm, spd, hpsum, Balance.druck(float(cnt), hpm, 10.0)])
		blines.append("| %d | %d | %.2f | %.2f | %.0f |" % [w, cnt, hpm, spd, hpsum])
	var fb := FileAccess.open("C:/Users/vince/Games/comic-shooter/tools/wave_baseline.md", FileAccess.WRITE)
	if fb != null:
		fb.store_string("\n".join(blines) + "\n")
		fb.close()
		print("[WAVE][BASE] tabelle=tools/wave_baseline.md")

	# W5.3: Typ -> Faehigkeit
	lines.append("\n## Monsterarten und Faehigkeiten (W5.3)\n")
	lines.append("| Typ | Name | Faehigkeit |")
	lines.append("|---|---|---|")
	for mt in [0, 1, 2, 3, 4, 5, 6, 8, 9, 10]:
		print("[WAVE][TYP] typ=%d name=%s faehigkeit=%s" % [mt, Rounds.type_name(mt), Rounds.ability_of(mt)])
		lines.append("| %d | %s | %s |" % [mt, Rounds.type_name(mt), Rounds.ability_of(mt)])
	# W4.2: Bonus-Wachstum, W4.3: Preise ueber 10 Runden
	var b1: int = Rounds.round_bonus(1, "normal")
	var b10: int = Rounds.round_bonus(10, "normal")
	print("[WAVE][ECO] bonus runde=1 %d runde=10 %d faktor=%.2f (Ziel >=3.0) ok=%s" % [
		b1, b10, float(b10) / float(b1), str(float(b10) >= 3.0 * float(b1))])
	var preise: Array = []
	for rr in range(1, 11):
		preise.append(WaveShop.price_of("herz", rr, "normal"))
	var mono: bool = true
	for i in range(1, preise.size()):
		if int(preise[i]) < int(preise[i - 1]):
			mono = false
	print("[WSHOP][PREIS] herz_runde1_10=%s monoton=%s" % [str(preise), str(mono)])

	var f := FileAccess.open("C:/Users/vince/Games/comic-shooter/tools/round_plan.md", FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines) + "\n")
		f.close()
		print("[WAVE][PLAN] tabelle=tools/round_plan.md")


func _kill_all_monsters() -> int:
	var n: int = 0
	for m in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if m.get("ghost") == true:
			continue
		m.call("take_damage", 99999)
		n += 1
	return n


func _rounds_run() -> void:
	# W1/W2/W3: kompletter Durchlauf - Runden per Auto-Kill, Intermission,
	# Shop mit Kategorien und eigenem Fenster.
	var fehler: int = 0
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	gm.call("set_round_difficulty", OS.get_environment("COMIC_ROUND_DIFF") if OS.get_environment("COMIC_ROUND_DIFF") != "" else "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.0).timeout
	var rm = gm.get("rounds_mode")
	# F1: Event-Timer auf 0 setzen - es darf KEIN Event feuern
	var mon_vor: int = get_tree().get_nodes_in_group("monsters").size()
	gm.set("event_timer", 0.05)
	await get_tree().create_timer(1.2).timeout
	print("[WAVE][RUN] event_test monster_vorher=%d monster_nachher=%d" % [
		mon_vor, get_tree().get_nodes_in_group("monsters").size()])
	print("[WAVE][RUN] modus=%d runde=%d aktiv=%s" % [
		int(gm.get("game_mode")), int(rm.get("round_no")), str(rm.get("active"))])

	var runden: int = int(OS.get_environment("COMIC_ROUNDS")) if OS.get_environment("COMIC_ROUNDS") != "" else 5
	for r in range(runden):
		# warten bis die Runde laeuft
		var guard: int = 0
		while not bool(rm.get("active")) and guard < 200:
			guard += 1
			await get_tree().process_frame
		var kills: int = 0
		guard = 0
		while bool(rm.get("active")) and guard < 4000:
			guard += 1
			kills += _kill_all_monsters()
			await get_tree().process_frame
		await get_tree().create_timer(0.25).timeout
		print("[WAVE][RUN] runde=%d beendet kills=%d intermission=%s muenzen=%d" % [
			int(rm.get("round_no")), kills, str(rm.get("intermission")), int(gm.get("coins"))])
		if r == 0:
			await _shot("v140/welle_besiegt.png")
		# Icons pruefen
		var shop_btn = uim.get("wave_shop_btn")
		var next_btn = uim.get("wave_next_btn")
		print("[WAVE][RUN] icons shop=%s next=%s sichtbar=%s" % [
			str(shop_btn != null), str(next_btn != null),
			str((shop_btn as Button).visible if shop_btn != null else false)])
		if shop_btn == null or next_btn == null:
			fehler += 1
		# Runde 1: Shop oeffnen + Fenster oeffnen
		if r == 0:
			await _shot("v140/intermission.png")
			# W2.1: 7 s warten - es darf NICHTS automatisch passieren
			var rn_vor: int = int(rm.get("round_no"))
			await get_tree().create_timer(7.0).timeout
			print("[WAVE][RUN] warten7s runde_vorher=%d runde_jetzt=%d unveraendert=%s" % [
				rn_vor, int(rm.get("round_no")), str(rn_vor == int(rm.get("round_no")))])
			gm.call("open_rounds_shop")
			await get_tree().create_timer(0.6).timeout
			await _shot("v140/shop_kat.png")
			var ws = uim.get("wave_shop")
			# W3.7: Kauf ohne Geld (34 Muenzen, Pistole kostet mehr)
			if ws != null:
				ws.call("_buy_weapon", "weapon_pistol", "legendary", false)
				await get_tree().create_timer(0.2).timeout
				print("[WSHOP][RUN] kauf_ohne_geld muenzen=%d" % int(gm.get("coins")))
			# W3.8: 5x oeffnen/schliessen -> Kinder konstant
			var zaehler: Array = []
			for k in range(5):
				gm.call("open_rounds_shop")
				await get_tree().create_timer(0.25).timeout
				var w2 = uim.get("wave_shop")
				if w2 != null:
					zaehler.append((w2 as Node).get_child_count())
					w2.call("close")
				await get_tree().create_timer(0.25).timeout
			print("[WSHOP][RUN] kinder_5x=%s konstant=%s" % [
				str(zaehler), str(zaehler.size() > 0 and zaehler.min() == zaehler.max())])
			gm.call("open_rounds_shop")
			await get_tree().create_timer(0.4).timeout
			ws = uim.get("wave_shop")
			if ws == null:
				print("[WSHOP][FEHLER] kein Shop-Overlay")
				fehler += 1
			else:
				# Waffe anklicken -> eigenes Fenster
				ws.call("_on_weapon_click", "weapon_shotgun")
				await get_tree().create_timer(0.3).timeout
				await _shot("v140/shop_fenster.png")
				var fenster = (ws as Node).find_child("WaveItemWindow", true, false)
				print("[WSHOP][RUN] fenster=%s" % str(fenster != null))
				if fenster == null:
					fehler += 1
				# kaufen (genug Muenzen vorausgesetzt)
				gm.set("coins", 5000)
				ws.call("_buy_weapon", "weapon_shotgun", "epic", false)
				await get_tree().create_timer(0.3).timeout
				# Leben + Trank kaufen
				ws.call("_buy_article", "herz", false)
				await get_tree().create_timer(0.2).timeout
				ws.call("_buy_article", "revive", false)
				await get_tree().create_timer(0.2).timeout
				ws.call("_buy_article", "potion", false)
				await get_tree().create_timer(0.2).timeout
				# Angebot kaufen
				ws.call("_on_offer_click")
				await get_tree().create_timer(0.2).timeout
				ws.call("_buy_article", str(rm.get("offer_id")), true)
				await get_tree().create_timer(0.3).timeout
				await _shot("v140/shop_nach_kauf.png")
				print("[WSHOP][RUN] muenzen_nach_kauf=%d leben=%d herzen_gekauft=%d" % [
					int(gm.get("coins")), int(rm.get("lives")), int(rm.get("hearts_bought"))])
				ws.call("close")
				await get_tree().create_timer(0.4).timeout
				print("[WAVE][RUN] pause_nach_shop=%s" % str(get_tree().paused))
		# naechste Runde ueber das Icon - echter Mausklick (W2.5)
		if next_btn != null and r == runden - 1:
			var vorher: int = int(rm.get("round_no"))
			var mid: Vector2 = (next_btn as Control).global_position + (next_btn as Control).size * 0.5
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = mid
			ev.global_position = mid
			get_viewport().push_input(ev)
			await get_tree().process_frame
			var ev2: InputEventMouseButton = ev.duplicate()
			ev2.pressed = false
			get_viewport().push_input(ev2)
			await get_tree().create_timer(0.5).timeout
			print("[WAVE][UI] klick quelle=maus ok=%s runde=%d->%d icons=%s" % [
				str(int(rm.get("round_no")) > vorher), vorher, int(rm.get("round_no")),
				str((shop_btn as Control).visible if shop_btn != null else false)])
		elif next_btn != null:
			(next_btn as Button).pressed.emit()
			await get_tree().create_timer(0.3).timeout
	# W4.5: Gnadenregel direkt pruefen (gleicher Codepfad wie am Rundenende)
	rm.set("round_no", 3)
	rm.set("free_heal_given", -1)
	gm.set("coins", 0)
	rm.call("_grace_check")
	print("[WAVE][RUN] ende runde=%d muenzen=%d" % [int(rm.get("round_no")), int(gm.get("coins"))])
	await _shot("v140/lauf_ende.png")
	print("[WAVE][ENDE] fehler=%d" % fehler)


func _rounds_economy() -> void:
	# W4.4: Modellrechnung ueber 30 Runden - "so viel kaufen wie geht".
	# Einnahmen = Summe Kill-Muenzen + Rundenbonus; Ausgaben = guenstigste
	# sinnvolle Kaeufe (Revive > Herz > Trank), Preise aus derselben Tabelle.
	var lines: Array = []
	lines.append("# Wellen-Oekonomie v1.40 (Modell, `COMIC_LANTEST=roundecon`)\n")
	lines.append("| Runde | Einnahmen | Ausgaben | Stand | Kaeufe |")
	lines.append("|---|---|---|---|---|")
	var coins: int = 0
	var lives: int = 0
	var herzen: int = 0
	var prev_round_hp: float = 0.0
	var waffen_gekauft: int = 0
	for r in range(1, Rounds.ROUND_COUNT + 1):
		var ein: int = 0
		for g in (Rounds.def_for(r)["groups"] as Array):
			var c: int = int(g["count"])
			ein += c * Rounds.coins_per_points(Rounds.points_of(int(g["type"])), r)
		ein += Rounds.round_bonus(r)
		coins += ein
		var aus: int = 0
		var kaeufe: Array = []
		# Revive zuerst (Ueberleben), dann Herzen, dann Traenke
		if lives < 2:
			var pr: int = WaveShop.price_of("revive", r, "normal")
			if coins >= pr:
				coins -= pr
				aus += pr
				lives += 1
				kaeufe.append("revive")
		while herzen < 5:
			var ph: int = WaveShop.price_of("herz", r, "normal")
			if coins < ph:
				break
			coins -= ph
			aus += ph
			herzen += 1
			kaeufe.append("herz")
		# Waffen als Hauptsenke: die naechste noch nicht gekaufte Waffe (common)
		var wpn_i: int = 0
		for cand in WaveShop.WEAPONS:
			if wpn_i >= waffen_gekauft:
				var pv: Dictionary = {}
				for rr in WaveShop.RARITIES:
					if str(rr["key"]) == "common":
						pv = rr
				var pw: int = WaveShop.weapon_price(cand, pv, r, "normal")
				if coins >= pw:
					coins -= pw
					aus += pw
					waffen_gekauft += 1
					kaeufe.append(str(cand["name"]))
				break
			wpn_i += 1
		var pp: int = WaveShop.price_of("potion", r, "normal")
		var n_pot: int = 0
		while coins >= pp and n_pot < 3:
			coins -= pp
			aus += pp
			n_pot += 1
		if n_pot > 0:
			kaeufe.append("trank x%d" % n_pot)
		var hp: float = Rounds.hp_total(r, "normal")
		print("[WAVE][ECO][SIM] runde=%d einnahmen=%d ausgaben=%d stand=%d hp=%.0f kaeufe=%s" % [
			r, ein, aus, coins, hp, ",".join(kaeufe) if kaeufe.size() > 0 else "-"])
		lines.append("| %d | %d | %d | %d | %s |" % [
			r, ein, aus, coins, ", ".join(kaeufe) if kaeufe.size() > 0 else "-"])
		if coins < 0:
			print("[WAVE][ECO][SIM] FEHLER: negativer Stand in Runde %d" % r)
		prev_round_hp = hp
	lines.append("\n**Endstand:** %d Muenzen · Herzen gekauft: %d/5 · Versicherungen: %d/2" % [coins, herzen, lives])
	var f := FileAccess.open("C:/Users/vince/Games/comic-shooter/tools/wave_economy.md", FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines) + "\n")
		f.close()
	print("[WAVE][ECO][SIM] ENDE stand=%d herzen=%d leben=%d tabelle=tools/wave_economy.md" % [
		coins, herzen, lives])


func _rounds_perf() -> void:
	# W5.4: Frame-Messung mit einer vollen Runde (viele Gegner gleichzeitig)
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(0.8).timeout
	var rm = gm.get("rounds_mode")
	var ziel: int = int(OS.get_environment("COMIC_ROUND")) if OS.get_environment("COMIC_ROUND") != "" else 20
	# auf die Zielrunde springen und starten
	while int(rm.get("active")):
		_kill_all_monsters()
		await get_tree().process_frame
	rm.set("round_no", ziel - 1)
	rm.call("start_round")
	# 3 s spawnen lassen (Gegner bleiben am Leben)
	await get_tree().create_timer(3.0).timeout
	var frames: int = 180
	var sum_fps: float = 0.0
	var sum_proc: float = 0.0
	var max_draw: int = 0
	var max_nodes: int = 0
	for i in range(frames):
		await get_tree().process_frame
		sum_fps += Performance.get_monitor(Performance.TIME_FPS)
		sum_proc += Performance.get_monitor(Performance.TIME_PROCESS)
		max_draw = maxi(max_draw, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		max_nodes = maxi(max_nodes, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	var mon: int = get_tree().get_nodes_in_group("monsters").size()
	print("[PERF][WAVE] runde=%d fps_avg=%.1f proc_ms=%.2f draw_max=%d nodes_max=%d monster_live=%d" % [
		ziel, sum_fps / float(frames), sum_proc / float(frames), max_draw, max_nodes, mon])
	await _shot("v140/runde_voll.png")
	print("[WAVE][ENDE] fehler=0")


func _mode_check() -> void:
	# W7.1: drei Modi + Schwierigkeitsgrade im Menue
	for m in [0, 1, 2]:
		gm.call("set_game_mode", m)
		print("[MODE][CHECK] wahl=%d name=%s label=%s" % [
			m, str(gm.call("mode_name", m)),
			str((gm.get("ui_manager").get("mode_btn") as Button).text) if gm.get("ui_manager").get("mode_btn") != null else "?"])
	var order: Array = ["leicht", "normal", "hart"]
	for g in order:
		gm.call("set_round_difficulty", g)
		var d: Dictionary = Rounds.DIFFICULTY[g]
		print("[MODE][CHECK] grad=%s herzen=%d hp=%.2f preis=%.2f" % [
			g, int(d["herzen"]), float(d["hp"]), float(d["preis"])])
	gm.call("set_game_mode", 2)
	gm.call("set_round_difficulty", "normal")
	print("[MODE][CHECK] ende modus=%d grad=%s" % [int(gm.get("game_mode")), str(gm.get("round_difficulty"))])


# ================================================================
# v1.41 — Belege F2/F3/F4
# ================================================================

func _menu141() -> void:
	# F2: Startseite in allen drei Modi messen und als Bild sichern.
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = true
	if str(gm.get("lang")) != "de":
		uim.call("_on_lang_set", "de")
		await get_tree().create_timer(0.4).timeout
	for m in [0, 1, 2]:
		gm.call("set_game_mode", m)
		await get_tree().process_frame
		uim.call("_fit_start_content")
		await get_tree().create_timer(0.35).timeout
		var row3 = ss.find_child("StartRow3", true, false) as Control
		var box = ss.find_child("StartBox", true, false) as Control
		var db = uim.get("diff_btn")
		var r3: Vector2 = row3.get_combined_minimum_size() if row3 != null else Vector2.ZERO
		var bx: Vector2 = box.get_combined_minimum_size() if box != null else Vector2.ZERO
		print("[MENU][LAYOUT] modus=%d box=(%.0f,%.0f) row3=(%.0f,%.0f) ueberlauf=%s" % [
			m, bx.x, bx.y, r3.x, r3.y, str(r3.x > maxf(bx.x, 900.0) + 1.0)])
		print("[MENU][GRAD] modus=%d knopf_sichtbar=%s disabled=%s text=\"%s\"" % [
			m, str((db as Button).visible) if db != null else "?",
			str((db as Button).disabled) if db != null else "?",
			str((db as Button).text) if db != null else "?"])
		await _shot("v141/menu_%d.png" % m)


func _shop141() -> void:
	# F3: Wellen-Shop mit Symbolen in allen 11 Karten
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.call("set_round_difficulty", "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.0).timeout
	# Runde 1 leerraeumen -> Intermission
	var guard: int = 0
	while bool(gm.get("rounds_mode").get("active")) and guard < 4000:
		guard += 1
		_kill_all_monsters()
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	uim.call("open_rounds_shop")
	await get_tree().create_timer(0.8).timeout
	var ws = uim.get("wave_shop")
	var n: int = 0
	if ws != null:
		n = int(ws.call("_count_nodes", ws))
	print("[WSHOP][RUN] shop_knoten=%d" % n)
	await _shot("v141/shop_symbole.png")


func _stats141() -> void:
	# F4: Statistik im Spiel 5x oeffnen/schliessen
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.2).timeout
	var stats = uim.call("_stats_p")
	for i in range(5):
		uim.call("_open_stats_page")
		await get_tree().create_timer(0.4).timeout
		var ov = stats.get("overlay")
		var offen: bool = ov != null and is_instance_valid(ov)
		var sicht: bool = (ov as Control).visible if offen else false
		print("[STATS][UI] runde=%d overlay=%s sichtbar=%s pause=%s" % [
			i + 1, str(offen), str(sicht), str(get_tree().paused)])
		if i == 0:
			await _shot("v141/stats_ingame.png")
		stats.call("close_stats_overlay")
		await get_tree().create_timer(0.35).timeout
		var hud = uim.get("hud")
		print("[STATS][UI] zu runde=%d pause=%s hud_sichtbar=%s" % [
			i + 1, str(get_tree().paused), str((hud as Control).visible) if hud != null else "?"])


func _loc141() -> void:
	# F5: ENGLISCH in Shop, HUD und Waffen-Stats - ohne offene Texte
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	uim.call("_on_lang_set", "en")
	await get_tree().create_timer(0.8).timeout
	gm.call("set_round_difficulty", "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.0).timeout
	# Runde 1 leerraeumen -> Intermission mit HUD-Zeile + Vorschau
	var guard: int = 0
	while bool(gm.get("rounds_mode").get("active")) and guard < 4000:
		guard += 1
		_kill_all_monsters()
		await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	var hud = uim.get("hud")
	Loc.check_tree(hud, "hud")
	await _shot("v141/hud_en.png")
	# Shop
	uim.call("open_rounds_shop")
	await get_tree().create_timer(0.8).timeout
	var ws = uim.get("wave_shop")
	if ws != null:
		Loc.check_tree(ws, "shop")
		await _shot("v141/shop_en.png")
	# Waffen-Stats als Overlay
	uim.call("_open_stats_page")
	await get_tree().create_timer(0.6).timeout
	var stats = uim.call("_stats_p")
	var ov = stats.get("overlay")
	if ov != null and is_instance_valid(ov):
		Loc.check_tree(ov, "stats")
	stats.call("close_stats_overlay")
	await get_tree().create_timer(0.3).timeout
	Loc.dump_missing()
	print("[LOC][MISS] gesamt=%d" % Loc.missing_count())
	# Testhygiene: nicht auf Englisch zuruecklassen
	uim.call("_on_lang_set", "de")
	await get_tree().create_timer(0.3).timeout
	print("[LOC][CHECK] zurueck=de lang=%s" % Loc.lang)


# ================================================================
# v1.41 (B): Boss-Tabelle, Monotonie, 10-Runden-Lauf
# ================================================================

func _boss_table141() -> void:
	await get_tree().process_frame
	var vor: float = -1.0
	var monoton: bool = true
	for r in range(1, Rounds.ROUND_COUNT + 1):
		var b: Dictionary = Rounds.boss_counts(r)
		var hp: float = Rounds.hp_total_with_boss(r, "normal")
		var gruppen: float = Rounds.hp_total_with_boss(r, "normal") - Rounds.boss_hp_sum(r, "normal")
		var bhp: float = Rounds.boss_hp_sum(r, "normal")
		var anteil: float = 100.0 * bhp / maxf(1.0, hp)
		var typen: Array = []
		if int(b["mini"]) > 0:
			typen.append("MINI-BOSS")
		if int(b["biom"]) > 0:
			typen.append("BIOM-BOSS")
		print("[WAVE][BOSS] runde=%d anzahl=%d typen=[%s] hp=%.0f anteil=%.1f%%" % [
			r, int(b["mini"]) + int(b["biom"]), ", ".join(typen), bhp, anteil])
		print("[WAVE][PLAN] runde=%d monster=%d hp=%.0f gruppen_hp=%.0f boss_hp=%.0f faktor=%.2f" % [
			r, Rounds.monster_count(r) + Rounds.boss_count(r), hp, gruppen, bhp,
			Rounds.catchup_factor(r)])
		if hp <= vor:
			monoton = false
			print("[WAVE][PLAN] FEHLER nicht monoton: runde=%d hp=%.1f vorher=%.1f" % [r, hp, vor])
		vor = hp
	print("[WAVE][PLAN] ERGEBNIS monoton=%s runden=%d r20_bosse=%d r30_bosse=%d" % [
		str(monoton), Rounds.ROUND_COUNT, Rounds.boss_count(20), Rounds.boss_count(30)])


func _rounds_bossrun() -> void:
	# B4: 10 Runden am Stueck - jede muss regulaer enden (getoetet == total)
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.call("set_round_difficulty", "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.0).timeout
	var runden: int = int(OS.get_environment("COMIC_ROUNDS")) if OS.get_environment("COMIC_ROUNDS") != "" else 10
	for r in range(runden):
		var guard: int = 0
		while not bool(gm.get("rounds_mode").get("active")) and guard < 300:
			guard += 1
			await get_tree().process_frame
		guard = 0
		while bool(gm.get("rounds_mode").get("active")) and guard < 6000:
			guard += 1
			_kill_all_monsters()
			await get_tree().process_frame
		await get_tree().create_timer(0.15).timeout
		if r == runden - 1:
			break
		# naechste Runde starten
		gm.call("next_round")
		await get_tree().create_timer(0.2).timeout
	var fps: float = Performance.get_monitor(Performance.TIME_FPS)
	print("[PERF][WAVE] runde=%d fps_avg=%.1f proc_ms=%.3f" % [
		int(gm.get("rounds_mode").get("round_no")),
		fps, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])


func _boss_banner_shot() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.call("set_round_difficulty", "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(0.8).timeout
	var rm = gm.get("rounds_mode")
	# Runde 1 leerraeumen
	var guard: int = 0
	while bool(rm.get("active")) and guard < 3000:
		guard += 1
		_kill_all_monsters()
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	# direkt auf Runde 8 springen (1 Mini-Boss)
	rm.set("round_no", 7)
	gm.call("next_round")
	await get_tree().create_timer(0.45).timeout
	await _shot("v141/boss_banner.png")
	await get_tree().create_timer(1.6).timeout
	await _shot("v141/boss_leiste.png")
	print("[WAVE][BOSS] shot fertig runde=%d" % int(rm.get("round_no")))


func _boss_perf() -> void:
	# B6: R30 mit 3 Bossen gleichzeitig, 240 Frames messen
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.call("set_round_difficulty", "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(0.8).timeout
	var rm = gm.get("rounds_mode")
	var guard: int = 0
	while bool(rm.get("active")) and guard < 3000:
		guard += 1
		_kill_all_monsters()
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	rm.set("round_no", 29)
	gm.call("next_round")
	# alles einlaufen lassen (inkl. Bosse nach 1,2 s)
	await get_tree().create_timer(4.0).timeout
	var frames: int = 240
	var sum_fps: float = 0.0
	var sum_proc: float = 0.0
	var max_mon: int = 0
	var max_boss: int = 0
	for i in range(frames):
		await get_tree().process_frame
		sum_fps += Performance.get_monitor(Performance.TIME_FPS)
		sum_proc += Performance.get_monitor(Performance.TIME_PROCESS)
		max_mon = maxi(max_mon, get_tree().get_nodes_in_group("monsters").size())
		var bosses: int = 0
		for m in get_tree().get_nodes_in_group("monsters"):
			if m.has_method("is_boss") and bool(m.call("is_boss")):
				bosses += 1
		max_boss = maxi(max_boss, bosses)
	print("[PERF][WAVE] runde=%d fps_avg=%.1f proc_ms=%.3f monster_max=%d bosse_max=%d" % [
		30, sum_fps / float(frames), sum_proc / float(frames), max_mon, max_boss])
	await _shot("v141/runde30_bosse.png")


# ================================================================
# v1.41 (M): Kontaktblatt, Farbton, Schild, Aura
# ================================================================

func _monster_sheet141() -> void:
	await get_tree().process_frame
	var jobs: Array = [
		[31, "SPORENBRUT", "teilt sich in 2 Sporen"],
		[34, "SPORE", "40 % HP, 8 s"],
		[32, "SCHILDTRAEGER", "blockt 70 % von vorn"],
		[33, "HEROLD", "bufft +25 % Tempo"],
		[0, "GREEN (alt)", "Referenz"],
		[9, "GOLEM (alt)", "Referenz"],
		[10, "PYRO (alt)", "Referenz"],
		[7, "MINI (alt)", "Referenz"],
	]
	var cells: Array = []
	for j in jobs:
		var key: String = ""
		match int(j[0]):
			31: key = "monster_sporenbrut"
			32: key = "monster_schild"
			33: key = "monster_herold"
			34: key = "monster_spore"
			0: key = "monster_green"
			9: key = "monster_golem"
			10: key = "monster_pyro"
			7: key = "boss_mini_earth"
		cells.append({ "tex": TextureManager.get_texture(key),
			"line1": "%d  %s" % [int(j[0]), str(j[1])], "line2": str(j[2]) })
	await _sheet(cells, 4, 220, 250, "v1.41 - neue Unterstuetzungs-Monster (M5)", "v141/monster_neu.png")
	_hue_check141()


func _hue_check141() -> void:
	# M5: Farbtonabstand der neuen Arten zu allen alten Arten
	var neu: Dictionary = { 31: "monster_sporenbrut", 32: "monster_schild", 33: "monster_herold" }
	var alt: Array = ["monster_green", "monster_red", "monster_blue", "monster_purple",
		"monster_yellow", "monster_pink", "monster_orange", "monster_burrower",
		"monster_golem", "monster_pyro", "monster_volt_drone", "monster_volt_trooper",
		"monster_volt_spider", "monster_mars_alien", "monster_robo_ape"]
	var alt_h: Array = []
	for a in alt:
		var hh: float = _tex_hue(TextureManager.get_texture(str(a)))
		alt_h.append("%s=%.0f" % [str(a).replace("monster_", ""), hh])
	print("[MON][FARBE][ALT] %s" % ", ".join(alt_h))
	for t in neu.keys():
		var h1: float = _tex_hue(TextureManager.get_texture(str(neu[t])))
		var best: float = 999.0
		var bester: String = ""
		for a in alt:
			var h2: float = _tex_hue(TextureManager.get_texture(str(a)))
			var d: float = absf(h1 - h2)
			if d > 180.0:
				d = 360.0 - d
			if d < best:
				best = d
				bester = str(a)
		print("[MON][FARBE] typ=%d hue=%.0f hue_diff=%.0f naechster=%s ok=%s" % [
			int(t), h1, best, bester, str(best >= 25.0)])


func _tex_hue(tex: Texture2D) -> float:
	if tex == null:
		return 0.0
	var img: Image = tex.get_image()
	var sum_sin: float = 0.0
	var sum_cos: float = 0.0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var mx: float = maxf(c.r, maxf(c.g, c.b))
			var mn: float = minf(c.r, minf(c.g, c.b))
			if mx - mn < 0.12 or mx < 0.15:
				continue
			sum_sin += sin(c.h * TAU)
			sum_cos += cos(c.h * TAU)
	var hh: float = atan2(sum_sin, sum_cos) / TAU
	if hh < 0.0:
		hh += 1.0
	return hh * 360.0


func _monster_behave141() -> void:
	# M2 (Frontschild) und M3 (Aura) direkt messen
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.0).timeout
	# --- Schildtraeger: 4 Treffer von vorn, 4 von hinten ---
	var s = gm.call("spawn_monster_at", Vector2(1200, 1200), 32)
	await get_tree().create_timer(0.2).timeout
	s.set("facing_direction", Vector2.RIGHT)
	s.set("current_health", 500)
	s.set("max_health", 500)
	var hp0: int = int(s.get("current_health"))
	s.call("take_damage", 10, 1, Vector2(40, 0))          # Treffer von rechts = vorne
	var hp1: int = int(s.get("current_health"))
	s.call("take_damage", 10, 1, Vector2(-40, 0))         # Treffer von links = hinten
	var hp2: int = int(s.get("current_health"))
	print("[MON][SCHILD] hp_start=%d nach_vorn=%d nach_hinten=%d vorn_schaden=%d hinten_schaden=%d blockiert_pct=%.0f" % [
		hp0, hp1, hp2, hp0 - hp1, hp1 - hp2,
		100.0 - 100.0 * float(hp0 - hp1) / maxf(1.0, float(hp1 - hp2))])
	# --- Herold: bufft Nachbarn ---
	var h = gm.call("spawn_monster_at", Vector2(1400, 1200), 33)
	var g1 = gm.call("spawn_monster_at", Vector2(1450, 1200), 0)
	var g2 = gm.call("spawn_monster_at", Vector2(1500, 1200), 1)
	var spd_vor: float = float(g1.get("speed"))
	await get_tree().create_timer(0.8).timeout
	var spd_nach: float = float(g1.get("speed"))
	print("[MON][AURA] herald=%s nachbarn=2 tempo_vor=%.0f tempo_nach=%.0f faktor=%.2f" % [
		str(h != null), spd_vor, spd_nach, spd_nach / maxf(1.0, spd_vor)])
	# --- Sporenbrut teilt sich ---
	var spb = gm.call("spawn_monster_at", Vector2(1600, 1200), 31)
	await get_tree().create_timer(0.2).timeout
	spb.call("take_damage", 999, 1, Vector2(0, 0))
	await get_tree().create_timer(0.4).timeout
	var sporen: int = 0
	for m in get_tree().get_nodes_in_group("monsters"):
		if int(m.get("type")) == 34:
			sporen += 1
	print("[MON][TEILUNG] kontrolle sporen_im_feld=%d erwartet=2" % sporen)


func _monster_perf141() -> void:
	# M7: R20 mit allen drei Arten gleichzeitig
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	if ss != null:
		ss.visible = false
	gm.call("set_round_difficulty", "normal")
	gm.call("set_game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(0.8).timeout
	var rm = gm.get("rounds_mode")
	var guard: int = 0
	while bool(rm.get("active")) and guard < 3000:
		guard += 1
		_kill_all_monsters()
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	rm.set("round_no", 19)
	gm.call("next_round")
	await get_tree().create_timer(5.0).timeout
	var frames: int = 240
	var sum_fps: float = 0.0
	var sum_proc: float = 0.0
	var max_mon: int = 0
	var gesehen: Dictionary = {}
	for i in range(frames):
		await get_tree().process_frame
		sum_fps += Performance.get_monitor(Performance.TIME_FPS)
		sum_proc += Performance.get_monitor(Performance.TIME_PROCESS)
		max_mon = maxi(max_mon, get_tree().get_nodes_in_group("monsters").size())
		for m in get_tree().get_nodes_in_group("monsters"):
			gesehen[int(m.get("type"))] = true
	print("[PERF][WAVE] runde=20 fps_avg=%.1f proc_ms=%.3f monster_max=%d typen=%s" % [
		sum_fps / float(frames), sum_proc / float(frames), max_mon, str(gesehen.keys())])


# ================================================================
# v1.41 (S): Skins/Sammlung/Farben - Belege
# ================================================================

func _skin141() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	# --- Struktur ---
	var rar: Array = SKON.hol(gm.get_script(), "RIG_RARITY", [])
	print("[RIG][CHECK] names=%d rarity=%d arme=%d hats=%d head_anchor=%d" % [
		TextureManager.RIG_NAMES.size(), rar.size(), TextureManager.RIG_NAMES.size(),
		TextureManager.HAT_NAMES.size(), TexDraw.HEAD_ANCHOR.size()])
	print("[RIG][LISTE] anzahl=%d namen=%s" % [TextureManager.RIG_NAMES.size(), ", ".join(TextureManager.RIG_NAMES)])
	print("[HAT][CHECK] huete=%d" % TextureManager.HAT_NAMES.size())
	# --- Sammlung + Debug-Unlock ---
	uim.call("show_collection")
	await get_tree().create_timer(0.7).timeout
	var pg = uim.get("collection_page")
	if pg != null:
		print("[COLL][ZAEHLER] skins=%d huete=%d farben=%d" % [
			TextureManager.RIG_NAMES.size(), TextureManager.HAT_NAMES.size(), TextureManager.PLAYER_COLORS.size()])
		await _shot("v141/sammlung_11.png")
	gm.call("debug_unlock_all")
	await get_tree().create_timer(0.5).timeout
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	# --- Farben: Torso/Hose folgen der Spielerfarbe ---
	var farb_ok: Dictionary = {}
	for rig in range(TextureManager.RIG_NAMES.size()):
		var alle_ok: bool = true
		for k in range(TextureManager.PLAYER_COLORS.size()):
			var r: Dictionary = _rig_color_hit(int(rig), int(k))
			var ok1: bool = float(r["shirt"]) >= 90.0 and float(r["pants"]) >= 90.0
			alle_ok = alle_ok and ok1
			print("[RIG][FARBE] rig=%s farbe=%d shirt=%s treffer=%.0f pants_treffer=%.0f ok=%s beine=%s" % [
				str(TextureManager.RIG_NAMES[rig]), k, str(r["hex"]),
				float(r["shirt"]), float(r["pants"]), str(ok1), str(r["beine"])])
		farb_ok[rig] = alle_ok
	# --- v1.41 (N5): Meldung fuer die sechs neuen Skins ---
	var rar_map: Array = SKON.hol(gm.get_script(), "RIG_RARITY", [])
	for rig2 in [11, 12, 13, 14, 15, 16]:
		if rig2 >= TextureManager.RIG_NAMES.size():
			continue
		var m0: PackedByteArray = _alpha_mask(TextureManager.get_skin_texture(0, rig2))
		var iou_max: float = 0.0
		for other in range(TextureManager.RIG_NAMES.size()):
			if other == rig2:
				continue
			var io: float = _iou(m0, _alpha_mask(TextureManager.get_skin_texture(0, other)))
			iou_max = maxf(iou_max, io)
		print("[RIG][NEU] name=%s seltenheit=%s farb_ok=%s iou_max=%.2f" % [
			str(TextureManager.RIG_NAMES[rig2]),
			str(rar_map[rig2]) if rig2 < rar_map.size() else "?",
			str(bool(farb_ok.get(rig2, false))), iou_max])
	# --- Kontaktblatt 11 Rigs x 10 Farben ---
	var cells: Array = []
	for rig in range(TextureManager.RIG_NAMES.size()):
		for k in range(TextureManager.PLAYER_COLORS.size()):
			cells.append({
				"tex": TextureManager.get_skin_texture(int(k), int(rig)),
				"line1": "%d %s" % [rig, str(TextureManager.RIG_NAMES[rig])] if k == 0 else "",
				"line2": "%d %s" % [k, str(TextureManager.COLOR_NAMES[k])],
			})
	await _sheet(cells, 10, 96, 108, "v1.41 (S4) - 11 Skins x 10 Farben", "v141/skins_farben.png")
	# --- Kontaktblatt 4 neue Rigs x 6 Huete ---
	var neu: Array = [7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
	var huete: Array = [1, 3, 4, 7, 20, 23]
	var cells2: Array = []
	for rig in neu:
		for h in huete:
			cells2.append({
				"tex": TextureManager.get_skin_hat_texture(0, int(rig), int(h)),
				"line1": "%d %s" % [rig, str(TextureManager.RIG_NAMES[rig])],
				"line2": "Hut %d %s" % [int(h), str(TextureManager.HAT_NAMES[int(h)])],
			})
	await _sheet(cells2, 6, 150, 158, "v1.41 (S3) - vier neu gezeichnete Skins x 6 Huete", "v141/skins_neu_4.png")
	# --- IoU der vier Neuen gegen alle anderen ---
	_iou_4(neu)


func _rig_color_hit(rig: int, k: int) -> Dictionary:
	# v1.41 (S4): Mittelwert der farbgesteuerten Koerperflaechen muss in der
	# Farbfamilie der gewaehlten Spielerfarbe liegen. Die Maske selbst wird
	# aus dem Vergleich zweier Farben (0 = Blau, 1 = Rot) gewonnen - dadurch
	# zaehlen nur Flaechen, die die Spielerfarbe wirklich uebernehmen.
	var ref: Image = TextureManager.get_skin_texture(0, rig).get_image()
	var alt: Image = TextureManager.get_skin_texture(1, rig).get_image()
	var img: Image = TextureManager.get_skin_texture(k, rig).get_image()
	var ck: Dictionary = TextureManager.PLAYER_COLORS[k]
	var sh: Color = ck["shirt"]
	var pa: Color = ck["pants"]
	var sum := Vector3.ZERO
	var sum_l := Vector3.ZERO
	var n: int = 0
	var nl: int = 0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var a: Color = ref.get_pixel(x, y)
			var b: Color = alt.get_pixel(x, y)
			if a.a < 0.6 or b.a < 0.6:
				continue
			if _rgb_dist(a, b) < 0.25:
				continue
			var c: Color = img.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
			n += 1
			if y >= 44:
				sum_l += Vector3(c.r, c.g, c.b)
				nl += 1
	var m: Color = Color(0.5, 0.5, 0.5)
	var ml: Color = Color(0.5, 0.5, 0.5)
	if n > 0:
		m = Color(sum.x / float(n), sum.y / float(n), sum.z / float(n))
	if nl > 0:
		ml = Color(sum_l.x / float(nl), sum_l.y / float(nl), sum_l.z / float(nl))
	# GEIST hat keine Hose (schwebendes Laken): dann entfaellt die Hosenpruefung
	# "Beine" = der untere Bereich ist in der Referenz naeher an der Hosen-
	# als an der Shirtfarbe. Beim GEIST (schwebendes Laken) ist das nicht so.
	var hat_beine: bool = false
	var c0: Dictionary = TextureManager.PLAYER_COLORS[0]
	var usum := Vector3.ZERO
	var un: int = 0
	for y in range(46, ref.get_height()):
		for x in range(ref.get_width()):
			var cp: Color = ref.get_pixel(x, y)
			if cp.a < 0.6:
				continue
			if cp.get_luminance() < 0.12:
				continue          # Kontur zaehlt nicht als Flaeche
			usum += Vector3(cp.r, cp.g, cp.b)
			un += 1
	if un > 0:
		var um := Color(usum.x / float(un), usum.y / float(un), usum.z / float(un))
		hat_beine = _family_dist(um, c0["pants"]) < _family_dist(um, c0["shirt"])
	var r: Dictionary = { "hex": sh.to_html(false),
		"shirt": _color_score(m, sh),
		"pants": _color_score(ml, pa) if hat_beine else 100.0,
		"n": n, "beine": hat_beine }
	return r


func _rgb_dist(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func _family_dist(p: Color, ziel: Color) -> float:
	# Abstand zur Farbfamilie: Multiplizieren (darkened/lightened) oder
	# Richtung Grau entsaettigen - beides benutzen die Zeichner.
	var best: float = 9.0
	var zl2: float = ziel.r * ziel.r + ziel.g * ziel.g + ziel.b * ziel.b
	if zl2 > 0.0001:
		var s2: float = (p.r * ziel.r + p.g * ziel.g + p.b * ziel.b) / zl2
		s2 = clampf(s2, 0.15, 1.50)
		var q := Vector3(ziel.r * s2, ziel.g * s2, ziel.b * s2)
		best = Vector3(p.r - q.x, p.g - q.y, p.b - q.z).length()
	var g := Color(0.5, 0.5, 0.5)
	var dir := Vector3(g.r - ziel.r, g.g - ziel.g, g.b - ziel.b)
	var len2: float = dir.length_squared()
	var v := Vector3(p.r - ziel.r, p.g - ziel.g, p.b - ziel.b)
	var t: float = 0.0
	if len2 > 0.0001:
		t = clampf((v.x * dir.x + v.y * dir.y + v.z * dir.z) / len2, -0.30, 0.75)
	var q2 := Vector3(ziel.r + dir.x * t, ziel.g + dir.y * t, ziel.b + dir.z * t)
	var d2: float = Vector3(p.r - q2.x, p.g - q2.y, p.b - q2.z).length()
	return minf(best, d2)


func _color_score(ist: Color, ziel: Color) -> float:
	# 100 %, wenn der Mittelwert in der Farbfamilie liegt; sonst linear
	# abfallend (Abstand 0,08 -> 100 %, 0,35 -> 0 %).
	var d: float = _family_dist(ist, ziel)
	return clampf(100.0 * (0.35 - d) / 0.27, 0.0, 100.0)


func _iou_4(neu: Array) -> void:
	var masken: Array = []
	for r in range(TextureManager.RIG_NAMES.size()):
		masken.append(_alpha_mask(TextureManager.get_skin_texture(0, r)))
	var max_iou: float = 0.0
	for r in neu:
		var best: float = 0.0
		var bester: int = -1
		for o in range(masken.size()):
			if o == r:
				continue
			var v: float = _iou(masken[r], masken[o])
			if v > best:
				best = v
				bester = o
		max_iou = maxf(max_iou, best)
		print("[RIG][IOU] rig=%s gegen=%s iou=%.2f ok=%s" % [
			str(TextureManager.RIG_NAMES[r]),
			str(TextureManager.RIG_NAMES[bester]) if bester >= 0 else "?",
			best, str(best <= 0.55)])
	print("[RIG][IOU] ERGEBNIS max_iou=%.2f ziel=0.55 ok=%s" % [max_iou, str(max_iou <= 0.55)])
	# Kontur-IoU: nur Randpixel - das ist die Silhouette, die man sieht.
	# Vollmasken-IoU liegt bei allen aufrechten Figuren >= 0,74 (tools/rig_iou.md
	# aus v1.39) und taugt nicht als Unterscheidungsmass.
	var raender: Array = []
	for r in range(TextureManager.RIG_NAMES.size()):
		raender.append(_kante(_alpha_mask(TextureManager.get_skin_texture(0, r)), 64))
	var max_k: float = 0.0
	for r in neu:
		var best: float = 0.0
		var bester: int = -1
		for o in range(raender.size()):
			if o == r:
				continue
			var v: float = _iou(raender[r], raender[o])
			if v > best:
				best = v
				bester = o
		max_k = maxf(max_k, best)
		print("[RIG][KONTUR] rig=%s gegen=%s kontur_iou=%.2f ok=%s" % [
			str(TextureManager.RIG_NAMES[r]),
			str(TextureManager.RIG_NAMES[bester]) if bester >= 0 else "?",
			best, str(best <= 0.55)])
	print("[RIG][KONTUR] ERGEBNIS max_kontur_iou=%.2f ziel=0.55 ok=%s" % [max_k, str(max_k <= 0.55)])


func _kante(mask: PackedByteArray, n: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(mask.size())
	for y in range(n):
		for x in range(n):
			var i: int = y * n + x
			if mask[i] == 0:
				continue
			var rand: bool = false
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var nx: int = x + dx
					var ny: int = y + dy
					if nx < 0 or ny < 0 or nx >= n or ny >= n:
						rand = true
					elif mask[ny * n + nx] == 0:
						rand = true
			if rand:
				out[i] = 1
	return out


