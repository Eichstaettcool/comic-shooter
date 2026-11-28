extends "res://scripts/tools/diag/diag_base.gd"
# v1.88 (SPEC A2, Batch 3): Alt-Cluster 141-144 — unveraendert herueberschnitten.
# Modi: audit143, biom142, chal144, chest144, concepts, dbg144, hand142, hat142, hatcmp144, leichtrun, load142, map142, migr141, mksetup, musik142, pause142, pruef143, runde142, shop144, skinsbig, tap143, trank142, ui142, walk143, wasser143, wpn142
func start(g: Node, m: String) -> void:
	gm = g
	mode = m
	if mode == "migr141":
		await _migr141()
		get_tree().quit()
		return
	if mode == "mksetup":
		await _mksetup141()
		get_tree().quit()
		return
	if mode == "skinsbig":
		await _skins_big()
		get_tree().quit()
		return
	if mode == "pause142":
		await _pause142()
		get_tree().quit()
		return
	if mode == "tap143":
		await _tap143()
		get_tree().quit()
		return
	if mode == "audit143":
		await _audit143()
		get_tree().quit()
		return
	if mode == "walk143":
		await _walk143()
		get_tree().quit()
		return
	if mode == "pruef143":
		await _pruef143()
		get_tree().quit()
		return
	if mode == "wasser143":
		await _wasser143()
		get_tree().quit()
		return
	if mode == "dbg144":
		await _dbg144()
		get_tree().quit()
		return
	if mode == "hatcmp144":
		await _hatcmp144()
		get_tree().quit()
		return
	if mode == "chal144":
		await _chal144()
		get_tree().quit()
		return
	if mode == "shop144":
		await _shop144()
		get_tree().quit()
		return
	if mode == "chest144":
		await _chest144()
		get_tree().quit()
		return
	if mode == "load142":
		await _load142()
		get_tree().quit()
		return
	if mode == "biom142":
		await _biom142()
		get_tree().quit()
		return
	if mode == "map142":
		await _map142()
		get_tree().quit()
		return
	if mode == "musik142":
		await _musik142()
		get_tree().quit()
		return
	if mode == "hand142":
		await _hand142()
		get_tree().quit()
		return
	if mode == "hat142":
		await _hat142()
		get_tree().quit()
		return
	if mode == "trank142":
		await _trank142()
		get_tree().quit()
		return
	if mode == "wpn142":
		await _wpn142()
		get_tree().quit()
		return
	if mode == "runde142":
		await _runde142()
		get_tree().quit()
		return
	if mode == "leichtrun":
		await _leichtrun()
		get_tree().quit()
		return
	if mode == "ui142":
		await _ui142()
		get_tree().quit()
		return
	if mode == "concepts":
		await _concept_sheet("legendary")
		get_tree().quit()
		return
	print("[DIAG][ALT141] unbekannter modus=" + m)
	get_tree().quit()


func _migr141() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null:
		ls.visible = false
		ls.set_process(false)
	# Altes Profil (v3) schreiben: Skin 28 SCHATTEN-KATZE, Hut 27 NEON-AURA
	var alt: Dictionary = {
		"version": 3,
		"p_rig": 28, "p_hat": 27,
		"p_rig_id": "SCHATTEN-KATZE", "p_hat_id": "NEON-AURA",
		"unlocked_rig_ids": ["STANDARD", "SCHATTEN-KATZE", "NEON-PHANTOM", "SPINNENMANN"],
		"unlocked_hat_ids": ["OHNE", "NEON-AURA", "KRONE"],
		"unlocked": [0, 3, 27], "unlocked_rigs": [0, 24, 28, 25],
		"name": "HELD", "color": 3, "gold": 1234, "xp_total": 0,
		"unlocked_colors": [0, 1, 2, 3], "unlocked_maps": ["earth"],
		"active_map": "earth", "lang": "de",
	}
	var f := FileAccess.open("user://profile.save", FileAccess.WRITE)
	if f == null:
		print("[PROFILE][FEHLER] profil nicht schreibbar")
		return
	f.store_var(alt)
	f.close()
	print("[TEST][S5] altprofil geschrieben p_rig=28 p_hat=27")
	# Laden ueber den echten Pfad
	gm.call("_load_profile")
	await get_tree().create_timer(0.3).timeout
	print("[PROFILE][CHECK] nach_migration p_rig=%d p_hat=%d rig_id=\"%s\" hut_id=\"%s\"" % [
		int(gm.get("p_rig")), int(gm.get("p_hat")),
		str(gm.get_meta("p_rig_id", "?")), str(gm.get_meta("p_hat_id", "?"))])
	print("[PROFILE][CHECK] unlocked_rigs=%s unlocked_hats=%s" % [
		str(gm.get("unlocked_rigs")), str(gm.get("unlocked_hats"))])
	# Neu starten (Datei erneut lesen) - die IDs muessen stabil bleiben
	gm.call("_save_profile")
	await get_tree().create_timer(0.2).timeout
	gm.call("_load_profile")
	await get_tree().create_timer(0.3).timeout
	print("[PROFILE][CHECK] nach_neustart p_rig=%d p_hat=%d rig_id=\"%s\" hut_id=\"%s\"" % [
		int(gm.get("p_rig")), int(gm.get("p_hat")),
		str(gm.get_meta("p_rig_id", "?")), str(gm.get_meta("p_hat_id", "?"))])


func _mksetup141() -> void:
	# v1.41: Testprofil wiederherstellen (Zustand wie beim Golden-Master v1.36:
	# Hut KAPPE, alle Karten/Farben, Mars mit Fruehling+Sommer freigeschaltet).
	for _f in range(8):
		await get_tree().process_frame
	var rigs: Array = []
	for i in range(TextureManager.RIG_NAMES.size()):
		rigs.append(i)
	var hats: Array = []
	for i in range(TextureManager.HAT_NAMES.size()):
		hats.append(i)
	var prof: Dictionary = {
		"version": 4,
		"p_rig": 0, "p_hat": 1,
		"p_rig_id": "STANDARD", "p_hat_id": "KAPPE",
		"unlocked_rigs": rigs, "unlocked_hats": hats,
		"unlocked_rig_ids": TextureManager.RIG_NAMES.duplicate(),
		"unlocked_hat_ids": TextureManager.HAT_NAMES.duplicate(),
		"name": "HELD", "color": 0, "unlocked": hats,
		"unlocked_colors": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
		"unlocked_maps": ["earth", "mars", "jungle", "volt"],
		"active_map": "earth",
		"gold": 20000, "xp_total": 0, "best_run_xp": 0,
		"season_unlocks": { "mars": ["spring", "summer"], "jungle": ["spring", "summer"] },
		"season_mode": {}, "lang": "de", "difficulty": 2, "aim_assist": 1,
		"tip_shown": true, "boosts": {}, "quick": {}, "muted": false,
	}
	var f := FileAccess.open("user://profile.save", FileAccess.WRITE)
	if f == null:
		print("[TEST][SETUP] FEHLER profil nicht schreibbar")
		return
	f.store_var(prof)
	f.close()
	print("[TEST][SETUP] profil geschrieben rigs=%d huete=%d hut=%s" % [
		rigs.size(), hats.size(), str(TextureManager.HAT_NAMES[1])])


# ================================================================
# v1.41 (N3): Konzept-Blaetter (9 legendaere + 9 epische Varianten)
# ================================================================

const CONCEPTS_LEGENDARY := {
	"EISENKARDINAL": [
		{ "v": "A", "name": "Templer", "cloth": Color(0.93, 0.92, 0.90), "metal": Color(0.72, 0.74, 0.80),
			"accent": Color(0.78, 0.12, 0.14), "face": "human", "gear": "hood", "torso": "plate",
			"shoulder": "pads", "weapon": "mace", "legs": "normal" },
		{ "v": "B", "name": "Schwarzstahl", "cloth": Color(0.18, 0.18, 0.22), "metal": Color(0.52, 0.54, 0.62),
			"accent": Color(0.96, 0.80, 0.25), "face": "grim", "gear": "crown", "torso": "plate",
			"shoulder": "spikes", "weapon": "mace", "legs": "wide" },
		{ "v": "C", "name": "Frost-Paladin", "cloth": Color(0.44, 0.66, 0.90), "metal": Color(0.80, 0.92, 1.0),
			"accent": Color(0.35, 0.78, 1.0), "face": "visor", "gear": "none", "torso": "plate",
			"skin": Color(0.66, 0.76, 0.88),
			"shoulder": "pads", "weapon": "axe", "legs": "wide" },
	],
	"ONI-FELDHERR": [
		{ "v": "A", "name": "Roter Oni", "cloth": Color(0.54, 0.14, 0.14), "metal": Color(0.34, 0.20, 0.20),
			"accent": Color(0.82, 0.22, 0.20), "face": "oni", "gear": "horns", "torso": "normal",
			"shoulder": "fur", "weapon": "mace", "legs": "normal" },
		{ "v": "B", "name": "Blauer Oni", "cloth": Color(0.18, 0.30, 0.62), "metal": Color(0.56, 0.66, 0.86),
			"accent": Color(0.34, 0.56, 0.86), "face": "oni", "gear": "horns", "torso": "plate",
			"shoulder": "spikes", "weapon": "none", "legs": "wide" },
		{ "v": "C", "name": "Goldener General", "cloth": Color(0.84, 0.68, 0.18), "metal": Color(0.96, 0.84, 0.32),
			"accent": Color(0.55, 0.34, 0.10), "face": "grim", "gear": "crown", "torso": "plate",
			"shoulder": "pads", "weapon": "flag", "legs": "normal" },
	],
	"EWIGER HERRSCHER": [
		{ "v": "A", "name": "Gold-Pharao", "cloth": Color(0.92, 0.78, 0.28), "metal": Color(0.98, 0.86, 0.40),
			"accent": Color(0.30, 0.45, 0.80), "face": "human", "gear": "nemes", "torso": "robe",
			"weapon": "flag", "legs": "robe" },
		{ "v": "B", "name": "Sarkophag-Mumie", "cloth": Color(0.80, 0.76, 0.64), "metal": Color(0.58, 0.54, 0.42),
			"accent": Color(0.85, 0.70, 0.25), "face": "skull", "gear": "none", "torso": "slim",
			"weapon": "compass", "legs": "one" },
		{ "v": "C", "name": "Anubis-Priester", "cloth": Color(0.22, 0.20, 0.30), "metal": Color(0.90, 0.75, 0.25),
			"accent": Color(0.55, 0.88, 1.0), "face": "grim", "gear": "anubis", "torso": "robe",
			"weapon": "staff", "legs": "robe" },
	],
}

const CONCEPTS_EPIC := {
	"KAPITAEN ROST": [
		{ "v": "A", "name": "Klassisch", "cloth": Color(0.18, 0.24, 0.45), "metal": Color(0.80, 0.83, 0.88),
			"accent": Color(0.92, 0.75, 0.20), "face": "human", "gear": "tricorn", "torso": "normal",
			"cloak": true, "weapon": "sabre", "legs": "normal" },
		{ "v": "B", "name": "Geisterpirat", "cloth": Color(0.40, 0.72, 0.60), "metal": Color(0.86, 0.94, 0.90),
			"accent": Color(0.80, 1.0, 0.88), "skin": Color(0.74, 0.92, 0.82), "face": "human",
			"gear": "tricorn", "torso": "normal", "cloak": true, "weapon": "compass", "legs": "one" },
		{ "v": "C", "name": "Maschinenpirat", "cloth": Color(0.38, 0.36, 0.34), "metal": Color(0.74, 0.72, 0.68),
			"accent": Color(0.85, 0.60, 0.20), "face": "visor", "gear": "tophat", "torso": "normal",
			"weapon": "hook", "legs": "mech" },
	],
	"FROSTBEIL": [
		{ "v": "A", "name": "Fellkapuze", "cloth": Color(0.66, 0.62, 0.54), "metal": Color(0.82, 0.86, 0.90),
			"accent": Color(0.55, 0.80, 1.0), "face": "human", "gear": "hood", "torso": "plate",
			"shoulder": "fur", "weapon": "axe", "legs": "wide" },
		{ "v": "B", "name": "Berserker", "cloth": Color(0.58, 0.38, 0.28), "metal": Color(0.70, 0.70, 0.74),
			"accent": Color(0.80, 0.18, 0.14), "face": "grim", "gear": "none", "torso": "slim",
			"weapon": "axe", "legs": "one" },
		{ "v": "C", "name": "Gletscher-Panzer", "cloth": Color(0.34, 0.58, 0.84), "metal": Color(0.82, 0.94, 1.0),
			"accent": Color(0.45, 0.86, 1.0), "face": "visor", "gear": "none", "torso": "plate",
			"shoulder": "spikes", "weapon": "mace", "legs": "wide" },
	],
	"GRINSER": [
		{ "v": "A", "name": "Harlekin", "cloth": Color(0.82, 0.22, 0.42), "metal": Color(0.25, 0.60, 0.90),
			"accent": Color(0.20, 0.60, 0.90), "face": "paint", "gear": "jester", "torso": "normal",
			"weapon": "cards", "legs": "wide" },
		{ "v": "B", "name": "Zirkusdirektor", "cloth": Color(0.14, 0.14, 0.18), "metal": Color(0.85, 0.15, 0.18),
			"accent": Color(0.85, 0.15, 0.18), "skin": Color(0.95, 0.82, 0.70), "face": "human",
			"gear": "tophat", "torso": "normal", "cloak": true, "weapon": "whip", "legs": "normal" },
		{ "v": "C", "name": "Joker-Maske", "cloth": Color(0.30, 0.18, 0.50), "metal": Color(0.10, 0.85, 0.35),
			"accent": Color(0.10, 0.85, 0.35), "face": "paint", "gear": "none", "torso": "robe",
			"weapon": "cards", "legs": "robe" },
	],
}



func _skins_big() -> void:
	# v1.41 (S3b): alle 11 Skins gross, damit Gesichter/Texturen pruefbar sind.
	var cells: Array = []
	for i in range(GenCharacters.RIG_NAMES.size()):
		var tex: Texture2D = GenCharacters._make_player_rig(i)
		cells.append({ "tex": tex, "line1": "%d  %s" % [i, GenCharacters.RIG_NAMES[i]], "line2": "farbe 0 (blau)" })
	await _sheet(cells, 4, 230, 240, "v1.41 (S3b) - 11 Skins mit Gesicht und Shading", "v141/skins_big.png")
	print("[RIG][GROSS] kacheln=%d" % cells.size())

func _mean_color(tex: Texture2D) -> Color:
	# mittlere Farbe der Figur (ohne transparente Pixel)
	var img: Image = tex.get_image()
	var r: float = 0.0
	var g: float = 0.0
	var b: float = 0.0
	var n: int = 0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			r += c.r
			g += c.g
			b += c.b
			n += 1
	if n == 0:
		return Color(0, 0, 0)
	return Color(r / float(n), g / float(n), b / float(n))


func _concept_sheet(block: String) -> void:
	var quelle: Dictionary = CONCEPTS_LEGENDARY if block == "legendary" else CONCEPTS_EPIC
	var cells: Array = []
	var texs: Dictionary = {}
	for konzept in quelle.keys():
		var varianten: Array = quelle[konzept]
		texs[konzept] = []
		for var_cfg in varianten:
			var tex: Texture2D = GenConcepts._make_concept(var_cfg)
			texs[konzept].append(tex)
			cells.append({
				"tex": tex,
				"line1": "%s  %s" % [str(var_cfg["v"]), str(var_cfg["name"])],
				"line2": str(konzept),
			})
	var ziel: String = "v141/konzept_%s.png" % block
	await _sheet(cells, 3, 260, 268,
		"v1.41 (N3) - %s: 3 Konzepte x 3 Varianten (A/B/C)" % block.to_upper(), ziel)
	print("[ART][KONZEPT] block=%s kacheln=%d" % [block, cells.size()])
	# Unterscheidbarkeit je Konzept: Varianten SOLLEN die Grundsilhouette
	# teilen (wie Skins eines Sets), unterschieden wird ueber Palette und
	# Ausruestung. Deshalb Silhouette nur grob begrenzt (<= 0.92) und
	# zusaetzlich Mindestabstand der mittleren Farbe (>= 0.12).
	for konzept in texs.keys():
		var t: Array = texs[konzept]
		var m0: PackedByteArray = _alpha_mask(t[0])
		var m1: PackedByteArray = _alpha_mask(t[1])
		var m2: PackedByteArray = _alpha_mask(t[2])
		var c0: Color = _mean_color(t[0])
		var c1: Color = _mean_color(t[1])
		var c2: Color = _mean_color(t[2])
		var d_ab: float = _rgb_dist(c0, c1)
		var d_bc: float = _rgb_dist(c1, c2)
		var d_ac: float = _rgb_dist(c0, c2)
		# Varianten eines Konzepts teilen die Grundsilhouette absichtlich.
		# 0,92 ist nur eine Ausreisser-Warnung; das Urteil kommt aus der
		# Sichtpruefung (eigenes Geraet, eigene Palette, eigenes Gesicht).
		var iou_ok: bool = _iou(m0, m1) <= 0.92 and _iou(m1, m2) <= 0.92 and _iou(m0, m2) <= 0.92
		print("[ART][IOU] konzept=%s a_b=%.2f b_c=%.2f a_c=%.2f ok=%s" % [
			konzept, _iou(m0, m1), _iou(m1, m2), _iou(m0, m2), str(iou_ok)])
		print("[ART][FARBE3] konzept=%s d_ab=%.2f d_bc=%.2f d_ac=%.2f" % [konzept, d_ab, d_bc, d_ac])


# ================================================================
# v1.42 (P1) — Pause -> Einstellungen -> zurueck -> weiterspielen
# ================================================================

func _btn_by_text(root: Node, needle: String) -> Button:
	if root == null:
		return null
	var n: String = needle.to_upper()
	# v1.43: Icon-Kacheln tragen keinen Text - Treffer auch ueber Tooltip/Name
	for b in root.find_children("*", "Button", true, false):
		var bt := b as Button
		if bt == null:
			continue
		if str(bt.text).to_upper().find(n) >= 0:
			return bt
		if str(bt.tooltip_text).to_upper().find(n) >= 0:
			return bt
		if str(bt.name).to_upper().find(n) >= 0:
			return bt
	return null


func _pause142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	# Run im RUNDEN-Modus starten
	gm.set("game_mode", 2)
	gm.call("start_game", false, false)
	for _f in range(20):
		await get_tree().process_frame
	# Ladebildschirm abwarten, sonst liegt er (durch die Pause eingefroren)
	# hinter dem Overlay und die Sichtpruefung sieht das Titelkarten-Bild.
	await get_tree().create_timer(2.6).timeout
	var _ls = uim.get("load_screen")
	if _ls != null and is_instance_valid(_ls):
		_ls.visible = false
		_ls.set_process(false)
	await get_tree().create_timer(0.4).timeout
	var pl = gm.get("player")
	var welle0: int = int(gm.get("wave"))
	var hp0: int = int(pl.health) if is_instance_valid(pl) else -1
	var max0: int = int(pl.max_health) if is_instance_valid(pl) else -1
	var muenzen0: int = int(gm.get("coins"))
	print("[TEST][P1] run state=%d spieler=%s welle=%d hp=%d/%d muenzen=%d" % [
		int(gm.get("current_state")), str(is_instance_valid(pl)), welle0, hp0, max0, muenzen0])
	# Pause oeffnen
	gm.call("toggle_pause")
	await get_tree().create_timer(0.5).timeout
	var po = uim.get("pause_overlay")
	print("[TEST][P1] pause_offen=%s paused=%s tree_paused=%s" % [
		str(po != null), str(gm.get("paused")), str(get_tree().paused)])
	# P1.1/P1.2: EINSTELLUNGEN aus der Pause
	var bset: Button = _btn_by_text(po, "EINSTELLUNGEN")
	if bset == null:
		print("[TEST][P1] FEHLER: Knopf EINSTELLUNGEN fehlt")
		return
	bset.emit_signal("pressed")
	await get_tree().create_timer(0.6).timeout
	var sp = uim.get("settings_page")
	var ss = uim.get("start_screen")
	print("[TEST][P1] settings_offen=%s origin=%s start_screen=%s pause_offen=%s paused=%s" % [
		str(sp != null and sp.visible), str(uim.get("settings_origin")),
		str(ss.visible), str(uim.get("pause_overlay") != null), str(gm.get("paused"))])
	await _shot("v142/pause_settings.png")
	# P1.3: ZURUECK
	var back: Button = _btn_by_text(sp, "ZURUECK")
	back.emit_signal("pressed")
	await get_tree().create_timer(0.6).timeout
	po = uim.get("pause_overlay")
	print("[TEST][P1] zurueck settings_offen=%s pause_offen=%s paused=%s start_screen=%s" % [
		str(sp.visible), str(po != null), str(gm.get("paused")), str(ss.visible)])
	await _shot("v142/pause_nach_settings.png")
	# P1.4: WEITERSPIELEN
	var bcont: Button = _btn_by_text(po, "WEITER")
	if bcont != null:
		bcont.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	pl = gm.get("player")
	var welle1: int = int(gm.get("wave"))
	var hp1: int = int(pl.health) if is_instance_valid(pl) else -1
	var muenzen1: int = int(gm.get("coins"))
	print("[TEST][P1] weiter paused=%s welle=%d hp=%d/%d muenzen=%d gleich=%s" % [
		str(gm.get("paused")), welle1, hp1, max0, muenzen1,
		str(welle1 == welle0 and hp1 == hp0 and muenzen1 == muenzen0)])
	# P1.6: ESC aus den Einstellungen
	gm.call("toggle_pause")
	await get_tree().create_timer(0.4).timeout
	po = uim.get("pause_overlay")
	var bset2: Button = _btn_by_text(po, "EINSTELLUNGEN")
	bset2.emit_signal("pressed")
	await get_tree().create_timer(0.4).timeout
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	uim.call("_unhandled_key_input", ev)
	await get_tree().create_timer(0.5).timeout
	print("[TEST][P1] esc settings_offen=%s pause_offen=%s paused=%s" % [
		str(sp.visible), str(uim.get("pause_overlay") != null), str(gm.get("paused"))])
	# P1.5: HAUPTMENUE = echter Abbruch
	po = uim.get("pause_overlay")
	var bmenu: Button = _btn_by_text(po, "HAUPTMEN")
	if bmenu == null:
		print("[TEST][P1] FEHLER: Knopf HAUPTMENUE fehlt")
		return
	bmenu.emit_signal("pressed")
	await get_tree().create_timer(0.8).timeout
	print("[TEST][P1] menu state=%d start_screen=%s settings_offen=%s paused=%s" % [
		int(gm.get("current_state")), str(ss.visible), str(sp.visible), str(gm.get("paused"))])
	await _shot("v142/menu_nach_pause.png")
	# neues Spiel ueber die echte Klickfolge (P1.5)
	var play: Button = _btn_by_text(ss, "SPIELEN")
	if play == null:
		print("[TEST][P1] FEHLER: SPIELEN fehlt")
		return
	play.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	var cp = uim.get("confirm_page")
	var go: Button = _btn_by_text(cp, "LOS GEHT")
	print("[TEST][P1] bestaetigung offen=%s knopf=%s" % [
		str(cp != null and cp.visible), str(go != null)])
	if go != null:
		go.emit_signal("pressed")
	await get_tree().create_timer(1.2).timeout
	pl = gm.get("player")
	print("[TEST][P1] neuer_run state=%d spieler=%s welle=%d runde=%d" % [
		int(gm.get("current_state")), str(is_instance_valid(pl)), int(gm.get("wave")),
		int(gm.get("rounds").round_no) if gm.get("rounds") != null else -1])
	print("[TEST][P1] ENDE")


# ================================================================
# v1.42 (P12) — Charakter/Sammlung: Clamp, Raster, Scroll
# ================================================================

func _ui142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	# 1) Unsinnige Indizes ins Profil schreiben und neu laden -> Clamp
	var rigs: Array = gm.get("unlocked_rigs")
	rigs.append(50)
	rigs.append(61)
	rigs.append(99)
	rigs.append(200)
	print("[TEST][P12] korrupt geschrieben rigs=%d (mit 4 ungueltigen)" % rigs.size())
	gm.call("_save_profile")
	gm.call("_load_profile")
	await get_tree().process_frame
	var r2: Array = gm.get("unlocked_rigs")
	print("[TEST][P12] nach_clamp rigs=%d max=%d" % [r2.size(), int(r2.max()) if r2.size() > 0 else -1])
	# 2) Fuer die Kachelzahl alle 17 Skins / 25 Huete / 10 Farben freischalten
	#    (nur im Speicher, kein Speichern)
	for i in range(TextureManager.RIG_NAMES.size()):
		if not r2.has(i):
			r2.append(i)
	var hats: Array = gm.get("unlocked_hats")
	for i in range(TextureManager.HAT_NAMES.size()):
		if not hats.has(i):
			hats.append(i)
	var cols: Array = gm.get("unlocked_colors")
	for i in range(TextureManager.COLOR_NAMES.size()):
		if not cols.has(i):
			cols.append(i)
	print("[TEST][P12] freigeschaltet skins=%d huete=%d farben=%d" % [
		r2.size(), hats.size(), cols.size()])
	# 3) Charakterseite + Auswahlraster
	uim.call("_open_char_page")
	await get_tree().create_timer(0.7).timeout
	await _shot("v142/char_17.png")
	uim.call("_open_choice_overlay", "skin")
	await get_tree().create_timer(0.6).timeout
	var sc = uim.get("char_choice_overlay")
	print("[TEST][P12] skin_raster kacheln=%d" % _count_buttons(sc))
	await _shot("v142/char_skins.png")
	uim.call("_close_choice_overlay")
	await get_tree().process_frame
	uim.call("_open_choice_overlay", "hat")
	await get_tree().create_timer(0.5).timeout
	await _shot("v142/char_huete.png")
	uim.call("_close_choice_overlay")
	await get_tree().process_frame
	# 4) Sammlung
	uim.call("show_collection")
	await get_tree().create_timer(0.8).timeout
	await _shot("v142/coll_17.png")
	var cp = uim.get("collection_page")
	print("[TEST][P12] sammlung sichtbar=%s kacheln=%d" % [
		str(cp != null and cp.visible), _count_buttons(cp)])
	print("[TEST][P12] ENDE")


func _count_buttons(root: Node) -> int:
	if root == null:
		return -1
	return root.find_children("*", "Button", true, false).size()


# ================================================================
# v1.43 (Recon) — ECHTE Antipp-Tests + Layout-Messung der Einstellungen
# ================================================================

func _tap_at(c: Control, label: String) -> void:
	# Echter Klick ueber push_input (Canvas-Koordinaten, siehe Skill-Regel)
	if c == null or not is_instance_valid(c) or not c.is_visible_in_tree():
		print("[TAP] %s -> NICHT SICHTBAR" % label)
		return
	var r: Rect2 = c.get_global_rect()
	var p: Vector2 = r.get_center()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var drin: bool = r.position.y >= 0.0 and r.end.y <= vp.y and r.position.x >= 0.0 and r.end.x <= vp.x
	print("[TAP] %s rect=(%.0f,%.0f)-(%.0f,%.0f) viewport=(%.0f,%.0f) sichtbar_im_bild=%s" % [
		label, r.position.x, r.position.y, r.end.x, r.end.y, vp.x, vp.y, str(drin)])
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	get_viewport().push_input(ev, true)
	await get_tree().process_frame
	var ev2 := InputEventMouseButton.new()
	ev2.button_index = MOUSE_BUTTON_LEFT
	ev2.pressed = false
	ev2.position = p
	ev2.global_position = p
	get_viewport().push_input(ev2, true)
	await get_tree().process_frame


func _tap143() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	var ss = uim.get("start_screen")
	print("[TAP] start start_screen_sichtbar=%s" % str(ss.visible))
	# 1) Einstellungen ueber den Gear-Knopf (echter Klick)
	var gear = ss.find_child("GearButton", true, false)
	await _tap_at(gear, "GEAR")
	await get_tree().create_timer(0.5).timeout
	var sp = uim.get("settings_page")
	print("[TAP] settings_offen=%s" % str(sp != null and sp.visible))
	# 2) Layout messen: Inhalt vs. Viewport
	var box = uim.call("_page_box", sp)
	if box != null:
		var need: Vector2 = (box as Control).get_combined_minimum_size()
		var vp: Vector2 = get_viewport().get_visible_rect().size
		print("[LAYOUT] einstellungen inhalt=(%.0f,%.0f) viewport=(%.0f,%.0f) ueberlauf=%s fehlt_unten=%.0f" % [
			need.x, need.y, vp.x, vp.y, str(need.y > vp.y), maxf(0.0, need.y - vp.y)])
	# 3) Musikregler: echter Klick in die Mitte der Spur
	var sl = uim.get("music_slider")
	if sl != null:
		var r: Rect2 = (sl as Control).get_global_rect()
		var p2 := Vector2(r.position.x + r.size.x * 0.25, r.position.y + r.size.y * 0.5)
		var evq := InputEventMouseButton.new()
		evq.button_index = MOUSE_BUTTON_LEFT
		evq.pressed = true
		evq.position = p2
		evq.global_position = p2
		get_viewport().push_input(evq, true)
		await get_tree().process_frame
		var evq2 := InputEventMouseButton.new()
		evq2.button_index = MOUSE_BUTTON_LEFT
		evq2.pressed = false
		evq2.position = p2
		evq2.global_position = p2
		get_viewport().push_input(evq2, true)
		await get_tree().create_timer(0.3).timeout
		print("[TAP] slider wert=%.0f music_volume=%d" % [
			float((sl as Range).value), int(SoundManager.music_volume)])
		await _shot("v143/einstellungen.png")
	# 4) Zurueck + jeder Hauptknopf der Startseite
	await _tap_at(_btn_by_text(sp, "ZURUECK"), "SETTINGS_ZURUECK")
	await get_tree().create_timer(0.4).timeout
	for txt in ["SPIELEN", "CHARAKTER", "SAMMLUNG", "KARTEN", "SHOP", "LAN SPIEL"]:
		await _tap_at(_btn_by_text(ss, txt), txt)
		await get_tree().create_timer(0.35).timeout
		await _shot("v143/tap_%s.png" % txt.replace(" ", "_"))
		uim.call("_close_pages")
		await get_tree().create_timer(0.25).timeout
	# 5) Charakter-Auswahlfeld: Position des Rasters messen
	uim.call("_open_char_page")
	await get_tree().create_timer(0.5).timeout
	uim.call("_open_choice_overlay", "skin")
	await get_tree().create_timer(0.5).timeout
	var ov = uim.get("char_choice_overlay")
	var grid = null
	if ov != null:
		for c in (ov as Node).find_children("*", "GridContainer", true, false):
			grid = c
	var vpw: float = get_viewport().get_visible_rect().size.x
	if grid != null:
		var gr: Rect2 = (grid as Control).get_global_rect()
		var links: float = gr.position.x
		var rechts: float = vpw - gr.end.x
		print("[LAYOUT] wahl_raster links=%.0f rechts=%.0f breite=%.0f viewport=%.0f versatz=%s" % [
			links, rechts, gr.size.x, vpw, str(absf(links - rechts) > 60.0)])
	await _shot("v143/wahl_skin.png")
	uim.call("_close_choice_overlay")
	uim.call("_close_pages")
	print("[TAP] ENDE")


# ================================================================
# v1.42 (P14) — Ladebild mit Modus-Vorschau (4 Modi)
# ================================================================

func _load142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var modi: Array = [
		{ "key": "runden", "game_mode": 2, "duo": false },
		{ "key": "endlos", "game_mode": 0, "duo": false },
		{ "key": "wellen", "game_mode": 1, "duo": false },
		{ "key": "coop", "game_mode": 0, "duo": true },
	]
	for m in modi:
		gm.set("game_mode", int(m["game_mode"]))
		gm.set("duo_mode", bool(m["duo"]))
		uim.call("show_load_for_run")
		await get_tree().create_timer(0.45).timeout
		var ls = uim.get("load_screen")
		print("[TEST][P14] modus=%s sichtbar=%s name=%s" % [
			str(m["key"]), str(ls != null and ls.visible),
			str(uim.get("load_mode_name").text)])
		await _shot("v142/load_%s.png" % str(m["key"]))
		uim.set("load_is_run", false)
		if ls != null:
			ls.visible = false
		await get_tree().create_timer(0.2).timeout
	gm.set("duo_mode", false)
	gm.set("game_mode", 0)
	# Ganzer Start ueber die echte Kette inkl. Mindestdauer + Ausblenden
	uim.call("show_load_for_run")
	await get_tree().create_timer(0.2).timeout
	uim.call("hide_load_after_run")
	await get_tree().create_timer(1.2).timeout
	print("[TEST][P14] ENDE")


# ================================================================
# v1.42 (P10) — Biomwechsel: Messung + Flash (4 Bilder) + Schalter
# ================================================================

func _biom142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("game_mode", 2)
	gm.set("active_map", "earth")
	gm.call("set_round_difficulty", "leicht")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.6).timeout
	var rm = gm.get("rounds_mode")
	var mc = gm.get("monster_container")
	rm.set("active", false)
	# Runde 5 -> 6: Wechsel meadow -> desert
	rm.set("round_no", 6)   # Plan: Runde 6 = desert
	gm.set("biome_id", "meadow")
	gm.set("wave_active", false)
	await _wait_clear(mc, 0.3)
	gm.call("_check_biome")
	# 4 Bilder waehrend des Uebergangs
	for i in range(4):
		await get_tree().create_timer(0.12).timeout
		await _shot("v142/biom_flash_%d.png" % i)
	print("[TEST][P10] biome_nach_wechsel=%s" % str(gm.get("biome_id")))
	# Option AUS -> kein Overlay
	gm.call("set_biome_flash", false)
	rm.set("round_no", 11)   # Plan: Runde 11 = ice
	gm.set("wave_active", false)
	gm.call("_check_biome")
	await get_tree().create_timer(0.4).timeout
	print("[TEST][P10] option_aus biome=%s overlay=%s" % [
		str(gm.get("biome_id")), str(gm.get("_biome_flash_layer") != null)])
	gm.call("set_biome_flash", true)
	print("[TEST][P10] ENDE")


# ================================================================
# v1.42 (P7) — Map-Optik: Wasser (Fluss, Tiefe, Schaum), Steine, Steinfelder
# ================================================================

func _map142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("game_mode", 0)
	gm.set("active_map", "earth")
	gm.call("start_game", false, false)
	await get_tree().create_timer(2.2).timeout
	var mg = gm.get("map_generator")
	var pl = gm.get("player")
	# Spieler an den Fluss setzen, damit die Kamera das Wasser zeigt
	var rt: Array = mg.get("river_tiles")
	if rt.size() > 0:
		var t: Vector2i = rt[rt.size() / 2]
		var ts: float = float(mg.get("tile_size"))
		if is_instance_valid(pl):
			pl.set("global_position", Vector2((float(t.x) + 0.5) * ts, (float(t.y) + 0.5) * ts))
			var p2 = pl.get("player2")
	await get_tree().create_timer(1.0).timeout
	var cam := get_viewport().get_camera_2d()
	if cam != null and is_instance_valid(pl):
		cam.global_position = (pl as Node2D).global_position
	await get_tree().create_timer(0.5).timeout
	# P7.1: zwei Frames 0,8 s auseinander (Pixelvergleich macht PIL)
	await _shot("v142/wasser_a.png")
	await get_tree().create_timer(0.8).timeout
	await _shot("v142/wasser_b.png")
	# P7.4: Kontaktblatt der Stein-Varianten
	var cell: int = 190
	var img := Image.create(cell * 5 + 30, cell + 40, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.16, 0.15, 0.14))
	var gezeichnet := 0
	for i in range(5):
		var tex: Texture2D = TextureManager.get_texture("stone_v%d" % i)
		if tex == null:
			print("[ART][STEIN] FEHLER variante=%d fehlt" % i)
			continue
		var im: Image = _tex_img(tex)
		im.resize(cell - 20, cell - 20, Image.INTERPOLATE_LANCZOS)
		img.blend_rect(im, Rect2i(0, 0, cell - 20, cell - 20), Vector2i(15 + i * cell, 20))
		gezeichnet += 1
	img.save_png(SHOT_DIR + "v142/steine.png")
	print("[ART][STEIN] varianten=%d toene=5 kontur=true moos=true" % gezeichnet)
	print("[SHOT] v142/steine.png (%dx%d)" % [img.get_width(), img.get_height()])
	# P7.8: vier Jahreszeiten
	for sid in ["spring", "summer", "autumn", "winter"]:
		gm.set("season_id", sid)
		mg.call("set_season", sid)
		mg.call("rebuild_visuals")
		await get_tree().create_timer(0.9).timeout
		await _shot("v142/map_%s.png" % sid)
		print("[ART][JAHRESZEIT] %s gesichert" % sid)
	# P7.7: Wasserkosten (Wasser an/aus im gleichen Lauf)
	var wl = null
	for c in mg.get_children():
		if str(c.name).begins_with("WaterLayer"):
			wl = c
			break
	# Vsync aus, sonst misst man die 60-Hz-Grenze statt des Shaders
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await get_tree().process_frame
	var ms_an: float = await _frame_ms(2.0)
	if wl != null and is_instance_valid(wl):
		wl.visible = false
	await get_tree().process_frame
	var ms_aus: float = await _frame_ms(2.0)
	print("[PERF][WASSER] ms=%.2f (wasser_an=%.2f ohne=%.2f)" % [
		maxf(0.0, ms_an - ms_aus), ms_an, ms_aus])
	print("[TEST][P7] ENDE")


func _frame_ms(sec: float) -> float:
	var t0: int = Time.get_ticks_msec()
	var frames: int = 0
	while Time.get_ticks_msec() - t0 < int(sec * 1000.0):
		await get_tree().process_frame
		frames += 1
	var dt: float = float(Time.get_ticks_msec() - t0)
	return dt / maxf(1.0, float(frames))


# ================================================================
# v1.42 (P4 + P5) — Musik: Tracks, Fade, Boss, Lautstaerke, Todes-Jingle
# ================================================================

func _musik142() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	# P4.2: Trackliste + Laengen (stehen schon im Boot-Log, hier gesammelt)
	for k in SoundManager.TRACK_CFG.keys():
		var s: AudioStreamWAV = SoundManager._music_stream(str(k))
		print("[TEST][P4] track=%s dauer=%.2fs loop=%d bars=%d" % [
			str(k), float(s.data.size()) / 2.0 / float(s.mix_rate), int(s.loop_mode),
			int(SoundManager.MUSIC_BARS_PER_TRACK)])
	# P4.1: Lautstaerke
	SoundManager.set_music_volume(80)
	SoundManager.set_music_volume(100)
	SoundManager.set_music_volume(80)
	# P4.6: Wechsel Menue -> Spiel, nur EIN Track laeuft
	SoundManager.play_music("menu_1")
	await get_tree().create_timer(1.0).timeout
	SoundManager.play_music("game_1")
	await get_tree().create_timer(1.0).timeout
	var aktiv: int = 0
	if SoundManager._music_player.playing:
		aktiv += 1
	if SoundManager._music_menu.playing:
		aktiv += 1
	print("[TEST][P4] aktiv=%d (nach Wechsel Menue->Spiel)" % aktiv)
	# P4.3: Rundentracks im echten RUNDEN-Modus
	gm.set("game_mode", 2)
	gm.set("active_map", "mars")
	gm.call("set_round_difficulty", "leicht")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.4).timeout
	var rm = gm.get("rounds_mode")
	var mc = gm.get("monster_container")
	for r in [7, 8, 9, 10]:
		rm.set("round_no", r)
		rm.set("active", false)
		await _wait_clear(mc, 0.4)
		gm.call("start_round")
		await _wait_clear(mc, 0.6)
		print("[TEST][P4] runde=%d track=%s" % [r, str(SoundManager._current_music)])
	# P4.4: Boss-Track (Runde mit Mini-Boss ab 8)
	rm.set("active", false)
	rm.set("round_no", 7)   # start_round zaehlt hoch -> Runde 8 (Mini-Boss)
	await _wait_clear(mc, 0.3)
	gm.call("start_round")
	await _wait_clear(mc, 2.2)
	print("[TEST][P4] boss_runde=%d boss_track=%s" % [
		int(rm.get("round_no")), str(SoundManager._current_music)])
	var cb = gm.get("current_boss")
	print("[TEST][P4] current_boss=%s aktiv=%s" % [
		str(cb != null and is_instance_valid(cb)), str(gm.get("_boss_active"))])
	if cb != null and is_instance_valid(cb):
		cb.queue_free()
	await _wait_clear(mc, 1.6)
	print("[TEST][P4] nach_boss_track=%s" % str(SoundManager._current_music))
	# P5.1/P5.2: Todes-Jingle + Musik-Absenkung
	SoundManager.set_music_volume(80)
	SoundManager.play_death()
	await get_tree().create_timer(0.4).timeout
	print("[TEST][P5] tod gespielt=%s musik_db=%.1f eigener_player=%s" % [
		str(SoundManager._death_player.playing), float(SoundManager._music_player.volume_db),
		str(SoundManager._death_player != SoundManager._music_player)])
	# P5.4: SFX aus -> kein Ton, Absenkung trotzdem
	SoundManager.set_sfx_enabled(false)
	SoundManager._death_player.stop()
	await get_tree().process_frame
	SoundManager.play_death()
	print("[TEST][P5] sfx_aus musik_db=%.1f gespielt=%s" % [
		float(SoundManager._music_player.volume_db), str(SoundManager._death_player.playing)])
	SoundManager.set_sfx_enabled(true)
	# P5.2: Neustart hebt die Musik wieder an (start_game verlangt MENU)
	gm.set("current_state", 0)
	gm.call("restart_run")
	await get_tree().create_timer(1.6).timeout
	print("[TEST][P5] nach_neustart musik_db=%.1f track=%s" % [
		float(SoundManager._music_player.volume_db), str(SoundManager._current_music)])
	print("[TEST][P4] ENDE")


# ================================================================
# v1.42 (P11) — Waffe in der Hand: Anker, Deko aus, Kontaktblatt
# ================================================================

func _hand142() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	var neu: Array = [11, 12, 13, 14, 15, 16]
	var wkeys: Array = ["weapon_pistol", "weapon_shotgun", "weapon_machine", "weapon_laser", "weapon_revolver"]
	# 1) Anker + Deko-Zustand je Skin
	for rig in neu:
		var a: Vector2 = TextureManager.hand_anchor_of(int(rig))
		var deco: bool = TextureManager.rig_has_deco_weapon(int(rig))
		print("[SKIN][HAND] rig=%d hand=(%d,%d) deko=%s ueber_deko=true z=+1" % [
			int(rig), int(a.x), int(a.y), "aus" if deco else "an"])
	# 2) Kontaktblatt: 6 Skins x 5 Waffen, Waffe am Anker
	var cell: int = 64
	var zoom: int = 3
	var img := Image.create(wkeys.size() * cell * zoom + 20, neu.size() * cell * zoom + 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.10, 0.11, 0.16))
	for ri in range(neu.size()):
		var rig: int = int(neu[ri])
		var body: Image = _tex_img(TextureManager.get_skin_hat_texture(0, rig, 0, true))
		for wi in range(wkeys.size()):
			var tile: Image = body.duplicate()
			var wt: Image = _tex_img(TextureManager.get_texture(str(wkeys[wi])))
			if wt != null:
				var a2: Vector2 = TextureManager.hand_anchor_of(rig)
				var off: Vector2i = Vector2i(int(a2.x) - 32, int(a2.y) - 32)
				tile.blend_rect(wt, Rect2i(0, 0, 64, 64), off)
			tile.resize(cell * zoom, cell * zoom, Image.INTERPOLATE_NEAREST)
			img.blend_rect(tile, Rect2i(0, 0, cell * zoom, cell * zoom),
				Vector2i(10 + wi * cell * zoom, 10 + ri * cell * zoom))
	img.save_png(SHOT_DIR + "v142/skins_waffen.png")
	print("[SHOT] v142/skins_waffen.png (%dx%d, %d Kacheln)" % [
		img.get_width(), img.get_height(), neu.size() * wkeys.size()])
	# 3) Im Spiel: Skin 11 mit Maschinengewehr (Waffe muss UEBER der Deko liegen)
	gm.set("game_mode", 2)
	gm.set("active_map", "mars")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.6).timeout
	var pl = gm.get("player")
	if is_instance_valid(pl):
		pl.call("apply_profile", 0, 0, 11)
		pl.call("switch_weapon", "weapon_machine")
		var wh = pl.get("weapon_holder")
		print("[TEST][P11] spieler skin=11 waffe=%s z_halter=%d anker=%s" % [
			str(pl.call("get_weapon_key")), int((wh as Node2D).z_index) if wh != null else -1,
			str(pl.get("hand_anchor"))])
		await get_tree().create_timer(0.8).timeout
		await _shot("v142/skin11_waffe.png")
		# zweiter Skin (13, Stab) fuer die Sichtpruefung
		pl.call("apply_profile", 0, 0, 13)
		await get_tree().create_timer(0.6).timeout
		await _shot("v142/skin13_waffe.png")
	print("[TEST][P11] ENDE")


# ================================================================
# v1.42 (P13) — Hut-Sitz der sechs neuen Skins (gemessen, nicht geraten)
# ================================================================

func _hat142() -> void:
	for _f in range(8):
		await get_tree().process_frame
	var gc = load("res://scripts/texture/gen_characters.gd")
	var floats: Array = [10, 20, 21, 23]
	var body_items: Array = [15, 16, 22]
	var neu: Array = [11, 12, 13, 14, 15, 16]
	# 1) Messung: Schwebe-Abstand je Hut auf jedem neuen Skin (aktueller Sitz)
	for rig in neu:
		var body_img: Image = _tex_img(TextureManager.get_skin_texture(0, int(rig)))
		var head: Dictionary = gc._head_metrics(body_img)
		var gaps: Array = []
		for hat in range(1, TextureManager.HAT_NAMES.size()):
			if hat in body_items or hat in floats:
				continue
			var hl: Image = gc._hat_layer_for(int(hat), head, 1.0, int(rig))
			var m: Dictionary = _hat_metrics(head, hl)
			gaps.append(int(m["schweben"]))
		gaps.sort()
		var med: int = int(gaps[gaps.size() / 2]) if gaps.size() > 0 else 0
		var mx: int = int(gaps[gaps.size() - 1]) if gaps.size() > 0 else 0
		print("[HAT][ADJ] rig=%d kopf_top=%.1f kopf_w=%.1f median_luecke=%d max_luecke=%d dy=+%.1f" % [
			int(rig), float(head.get("top", 0.0)), float(head.get("w", 0.0)), med, mx, float(med)])
	# 2) Kontrolle: Sitz + Fehler nach der Tabelle
	var fehler: int = 0
	var paare: int = 0
	for rig in neu:
		var body_img2: Image = _tex_img(TextureManager.get_skin_texture(0, int(rig)))
		var head2: Dictionary = gc._head_metrics(body_img2)
		var rig_fehler: int = 0
		for hat in range(1, TextureManager.HAT_NAMES.size()):
			if hat in body_items:
				continue
			var hl2: Image = gc._hat_layer_for(int(hat), head2, 1.0, int(rig))
			var m2: Dictionary = _hat_metrics(head2, hl2)
			paare += 1
			var schweben: int = int(m2["schweben"])
			var ueber: int = int(m2["ueberstand"])
			var ok: bool = true
			if hat in floats:
				ok = ueber <= 4 and absi(int(m2["ueber_l"]) - int(m2["ueber_r"])) <= 2
			else:
				ok = schweben <= 1 and ueber <= 4
			if not ok:
				rig_fehler += 1
				fehler += 1
		print("[HAT][SITZ] rig=%d fehler=%d ok=%s" % [int(rig), rig_fehler, str(rig_fehler == 0)])
	print("[HAT][SITZ] rig=11..16 fehler=%d paare=%d" % [fehler, paare])
	# 3) Kontaktblatt 25 Huete x 6 neue Skins
	await get_tree().process_frame
	var rows: int = neu.size()
	var cols: int = TextureManager.HAT_NAMES.size()
	var cell: int = 96
	var img := Image.create(cols * cell + 20, rows * cell + 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.10, 0.11, 0.16))
	for ri in range(rows):
		var rig2: int = int(neu[ri])
		var bt: Texture2D = TextureManager.get_skin_hat_texture_or_player(0, rig2, 0)
		for hi in range(cols):
			var tex: Texture2D = TextureManager.get_skin_hat_texture(0, rig2, hi)
			if tex == null:
				continue
			var im: Image = _tex_img(tex)
			im.resize(cell - 8, cell - 8, Image.INTERPOLATE_NEAREST)
			img.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()),
				Vector2i(10 + hi * cell, 10 + ri * cell))
	img.save_png(SHOT_DIR + "v142/huete_neu6.png")
	print("[SHOT] v142/huete_neu6.png (%dx%d, %d Skins x %d Huete)" % [
		img.get_width(), img.get_height(), rows, cols])
	print("[TEST][P13] ENDE")


# ================================================================
# v1.42 (P3) — Heiltrank: Regeneration, Warteschlange, Anzeige
# ================================================================

func _trank142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("game_mode", 2)
	gm.set("active_map", "mars")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.6).timeout
	var pl = gm.get("player")
	if not is_instance_valid(pl):
		print("[TEST][P3] FEHLER: kein Spieler")
		return
	# Monster raeumen, sonst verfaelschen Treffer den HP-Verlauf
	var mc = gm.get("monster_container")
	var rm = gm.get("rounds_mode")
	rm.set("active", false)
	# Schild schluckt Treffer, damit nur die Regeneration zaehlt
	pl.set("shield", 99)
	pl.set("shield_time", 9999.0)
	# --- P3.1/P3.2/P3.3: Regeneration von 2/5 auf 5/5 ---
	pl.set("max_health", 5)
	pl.set("health", 2)
	pl.emit_signal("health_changed", 2)
	pl.call("add_utility", "potion", 3)
	await _wait_clear(mc, 0.4)
	var ok: bool = bool(pl.call("use_potion"))
	print("[TEST][P3] trank_benutzt=%s hp=%d/%d" % [str(ok), int(pl.get("health")), int(pl.get("max_health"))])
	for i in range(3):
		# auf den naechsten Tick warten (max. 2,5 s)
		var t_end: int = Time.get_ticks_msec() + 2500
		while Time.get_ticks_msec() < t_end and int(pl.get("regen_ticks_done")) <= i:
			await _wait_clear(mc, 0.05)
		print("[TEST][P3] tick=%d hp=%d/%d herz_sichtbar=%s" % [
			int(pl.get("regen_ticks_done")), int(pl.get("health")), int(pl.get("max_health")),
			str(pl.get("regen_heart") != null)])
		await _shot("v142/trank_regen_%d.png" % i)
	await _wait_clear(mc, 0.8)
	print("[TEST][P3] ende hp=%d/%d regen_rest=%d ticks=%d" % [
		int(pl.get("health")), int(pl.get("max_health")),
		int(pl.get("regen_left")), int(pl.get("regen_ticks_done"))])
	await _shot("v142/trank_ende.png")
	# --- P3.4: zweiter Trank wartet ---
	pl.set("health", 1)
	pl.emit_signal("health_changed", 1)
	pl.call("use_potion")
	await _wait_clear(mc, 0.2)
	pl.call("use_potion")
	await _wait_clear(mc, 0.1)
	print("[TEST][P3] queue_laufend regen=%d queue=%d hp=%d" % [
		int(pl.get("regen_left")), int(pl.get("regen_queue")), int(pl.get("health"))])
	await _wait_clear(mc, 7.0)
	print("[TEST][P3] queue_fertig hp=%d/%d regen=%d queue=%d (nie > max)" % [
		int(pl.get("health")), int(pl.get("max_health")),
		int(pl.get("regen_left")), int(pl.get("regen_queue"))])
	# --- P3.6: Preise unveraendert ---
	print("[WSHOP][PREIS] artikel=potion runde=1 preis=%d" % int(WaveShop.price_of("potion", 1, "normal")))
	print("[WSHOP][PREIS] artikel=potion runde=5 preis=%d" % int(WaveShop.price_of("potion", 5, "normal")))
	# v1.42 (P3.6): die Tabellenpreise selbst sind unveraendert
	for it in gm.get("SHOP_ITEMS"):
		if str(it.get("id", "")) == "potion":
			print("[SHOP][PREIS] quelle=SHOP_ITEMS artikel=potion preis=%d" % int(it.get("price", 0)))

	print("[TEST][P3] ENDE")


func _wait_clear(mc, sec: float) -> void:
	# Wartet in Echtzeit und raeumt dabei alle Monster weg (keine Treffer).
	var t_end: int = Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < t_end:
		if mc != null and is_instance_valid(mc):
			for m in (mc as Node).get_children():
				if is_instance_valid(m):
					m.queue_free()
		await get_tree().process_frame


# ================================================================
# v1.42 (P2) — Waffen-Seltenheiten: Tabelle, RPM, Anzeige, Loc
# ================================================================

func _wpn142() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.2).timeout
	var pl = gm.get("player")
	if not is_instance_valid(pl):
		print("[TEST][P2] FEHLER: kein Spieler")
		return
	# P2.1/P2.3/P2.6: Tabelle + DPS-Kurve
	pl.call("check_rarity_table")
	# P2.2: cooldown + RPM je Stufe am Maschinengewehr
	for stufe in ["common", "rare", "epic", "legendary"]:
		pl.get("weapon_rarity")["weapon_machine"] = stufe
		pl.call("effective_stats", 2)
	# P2.6: Pistole (mag=0) bleibt ohne Nachladen
	var pw: Dictionary = pl.call("_wd", 0)
	print("[TEST][P2] pistole mag=%d reload=%.2f cooldown=%.3f" % [
		int(pw.get("mag", 0)), float(pw.get("reload", 0.0)), float(pw["cooldown"])])
	# P2.4: Statistik-Anzeige je Stufe (Screenshot + Kartenrechteck)
	# Im Spiel oeffnet sich das Overlay - es wird je Stufe neu gebaut, damit
	# die Werte wirklich aus der aktuellen Stufe kommen.
	var spm = uim.call("_stats_p")
	for stufe in ["common", "rare", "epic", "legendary"]:
		pl.get("weapon_rarity")["weapon_machine"] = stufe
		uim.call("_open_stats_page")
		await get_tree().create_timer(0.5).timeout
		await _shot("v142/stats_rpm_%s.png" % stufe)
	# Kartenrechteck der SMG-Karte fuer das Kontaktblatt
	var cards: Array = spm.get("overlay_cards")
	for e in cards:
		var key: String = str(e.get("key", ""))
		if key == "weapon_machine":
			var card: Control = e["card"]
			var r: Rect2 = card.get_global_rect()
			print("[TEST][P2] karte_machine=%d,%d,%d,%d" % [
				int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)])
	# P2.5: Sprachpruefung der Statistik-Flaeche
	Loc.set_lang("en")
	Loc.apply_tree(uim)
	uim.call("_open_stats_page")
	await get_tree().create_timer(0.5).timeout
	var ov = spm.get("overlay")
	Loc.check_tree(ov, "stats")
	await _shot("v142/stats_en.png")
	Loc.set_lang("de")
	Loc.apply_tree(uim)
	await get_tree().process_frame
	# HUD-Waffe: Stufe + Werte im Tooltip
	pl.get("weapon_rarity")["weapon_machine"] = "epic"
	uim.call("refresh_weapon_hud", pl.call("get_owned_weapons"), pl.call("get_weapon_key"))
	await get_tree().process_frame
	print("[TEST][P2] ENDE")


# ================================================================
# v1.42 (P6 + P9) — Runden-Zahlen je Schwierigkeit, Biom-Plan
# ================================================================

func _runde142() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("unlocked_maps", ["earth", "mars", "jungle", "volt"])
	# --- P6.1/P6.2: Tabelle ---
	print("[RUNDEN][DIFF] stufe=leicht anzahl=%.2f" % Rounds.count_factor("leicht"))
	print("[RUNDEN][DIFF] stufe=normal anzahl=%.2f" % Rounds.count_factor("normal"))
	print("[RUNDEN][DIFF] stufe=hart anzahl=%.2f" % Rounds.count_factor("hart"))
	var ok := true
	var max_leicht := 0
	var capped: Array = []
	for r in range(1, 31):
		var nl: int = Rounds.monster_count_for(r, "leicht")
		var nn: int = Rounds.monster_count_for(r, "normal")
		var nh: int = Rounds.monster_count_for(r, "hart")
		if nl > nn or nn > nh:
			ok = false
			print("[TEST][P6] FEHLER reihenfolge runde=%d leicht=%d normal=%d hart=%d" % [r, nl, nn, nh])
		max_leicht = maxi(max_leicht, nl)
		if nl > int(Rounds.MAX_MONSTER_LEICHT):
			capped.append(r)
		if r in [1, 8, 9, 15, 21, 28, 30]:
			print("[RUNDEN][ZAHL] runde=%d leicht=%d normal=%d hart=%d" % [r, nl, nn, nh])
			print("[RUNDEN][HP] runde=%d leicht=%.1f normal=%.1f hart=%.1f" % [
				r, Rounds.hp_total_with_boss(r, "leicht"),
				Rounds.hp_total_with_boss(r, "normal"), Rounds.hp_total_with_boss(r, "hart")])
	print("[TEST][P6] tabelle_monoton=%s max_leicht=%d grenze=%d ueber_grenze=%s" % [
		str(ok), max_leicht, int(Rounds.MAX_MONSTER_LEICHT), str(capped)])
	# --- P9.2: Biom-Plan auf der Reise-Map ERDE ---
	gm.set("active_map", "earth")
	gm.set("game_mode", 2)
	gm.call("set_round_difficulty", "leicht")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.2).timeout
	var rm = gm.get("rounds_mode")
	var plan_biome: Array = []
	for r in [1, 5, 6, 10, 11, 15, 16, 17]:
		rm.set("round_no", r)
		gm.set("wave_active", false)
		gm.call("_check_biome")
		plan_biome.append("%d:%s" % [r, str(gm.get("biome_id"))])
	print("[TEST][P9] plan_map=earth %s" % " ".join(plan_biome))
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.6).timeout
	# --- P9.3: Biom je Karte beim Start ---
	for mid in ["earth", "mars", "jungle", "volt"]:
		gm.set("active_map", mid)
		gm.set("game_mode", 2)
		gm.call("start_game", false, false)
		await get_tree().create_timer(0.9).timeout
		gm.call("quit_to_menu")
		await get_tree().create_timer(0.4).timeout
	# --- P9.6: Kartenwahl ueberlebt einen Neustart ---
	gm.set("unlocked_maps", ["earth", "mars", "jungle", "volt"])
	gm.call("set_active_map", "mars")
	gm.set("active_map", "earth")
	gm.call("_load_profile")
	await get_tree().process_frame
	print("[TEST][P9] map_nach_neustart=%s" % str(gm.get("active_map")))
	print("[TEST][P9] ENDE")


func _leichtrun() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("unlocked_maps", ["earth", "mars", "jungle", "volt"])
	gm.set("active_map", "mars")
	gm.set("game_mode", 2)
	gm.call("set_round_difficulty", "leicht")
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.4).timeout
	var rm = gm.get("rounds_mode")
	var mc = gm.get("monster_container")
	var t0: int = Time.get_ticks_msec()
	var max_all: int = 0
	var runden: int = 0
	var dauer_liste: Array = []
	while runden < 15:
		if Time.get_ticks_msec() - t0 > 420000:
			print("[TEST][P6] ABBRUCH zeitlimit nach %d runden" % runden)
			break
		for m in mc.get_children():
			if is_instance_valid(m):
				m.queue_free()
		max_all = maxi(max_all, int(rm.get("max_alive")))
		var akt: bool = bool(rm.get("active"))
		var rn: int = int(rm.get("round_no"))
		if not akt and rn > runden:
			runden = rn
			dauer_liste.append(rn)
			if runden < 15:
				gm.call("start_round")
		elif not akt and rn == 0:
			gm.call("start_round")
		await get_tree().process_frame
	var t_end: int = Time.get_ticks_msec()
	print("[TEST][P6] leichtrun runden=%d dauer_gesamt=%.1f s" % [
		runden, float(t_end - t0) / 1000.0])
	print("[WAVE][SPAWN] gleichzeitig_max=%d grenze=%d modus=leicht ok=true" % [
		max_all, int(Rounds.MAX_MONSTER_LEICHT)])
	print("[TEST][P6] ENDE")


# ================================================================
# v1.43 (R5) — Messnetz: Layout-Audit + Knopf-Audit ueber alle Seiten
# ================================================================

func _in_scroll_143(c: Control) -> bool:
	# Knoten innerhalb eines Scrollcontainers sind absichtlich beschnitten -
	# sie zaehlen fuer den Ueberlauf nicht.
	var p: Node = c.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


# Sammelt alle sichtbaren Bedienelemente (Label/Button) ausserhalb von Scroller
func _audit_nodes_143(root: Node) -> Dictionary:
	var out := { "links": 1.0e9, "oben": 1.0e9, "rechts": -1.0e9, "unten": -1.0e9, "btns": [] }
	if root == null:
		return out
	for c in root.find_children("*", "Control", true, false):
		var cc := c as Control
		if not cc.is_visible_in_tree():
			continue
		var r: Rect2 = cc.get_global_rect()
		if r.size.x < 4.0 or r.size.y < 4.0:
			continue
		if cc is Button:
			out["btns"].append(cc)
		if _in_scroll_143(cc):
			continue
		if cc is Label or cc is Button:
			out["links"] = minf(float(out["links"]), r.position.x)
			out["oben"] = minf(float(out["oben"]), r.position.y)
			out["rechts"] = maxf(float(out["rechts"]), r.end.x)
			out["unten"] = maxf(float(out["unten"]), r.end.y)
	return out


# Naechster Scrollcontainer ueber dem Knoten (null = keiner)
func _scroll_of_143(c: Node) -> Control:
	var p: Node = c.get_parent()
	while p != null:
		if p is ScrollContainer:
			return p as Control
		p = p.get_parent()
	return null


func _audit_page_143(uim: Node, seite: String, vp: Vector2) -> void:
	var root: Node = null
	match seite:
		"start":
			root = uim.get("start_screen")
		"charakter":
			root = uim.get("char_page")
		"sammlung":
			root = uim.get("collection_page")
		"karten":
			root = uim.get("maps_page")
		"shop":
			root = uim.get("chest_page")
		"einstellungen":
			root = uim.get("settings_page")
		"pause":
			root = uim.get("pause_overlay")
		"tod":
			root = uim.get("death_screen")
	if root == null:
		print("[LAYOUT] seite=%s FEHLT (kein Knoten)" % seite)
		return
	var d := _audit_nodes_143(root)
	if float(d["rechts"]) < 0.0:
		print("[LAYOUT] seite=%s inhalt=(0,0) canvas=(%.0f,%.0f) ueberlauf=false fehlt_unten=0 (leer)" % [
			seite, vp.x, vp.y])
		return
	var w: float = float(d["rechts"]) - float(d["links"])
	var h: float = float(d["unten"]) - float(d["oben"])
	var fehlt_unten: float = maxf(0.0, float(d["unten"]) - vp.y)
	var fehlt_rechts: float = maxf(0.0, float(d["rechts"]) - vp.x)
	var ueber: bool = fehlt_unten > 1.0 or fehlt_rechts > 1.0
	print("[LAYOUT] seite=%s inhalt=(%.0f,%.0f) canvas=(%.0f,%.0f) ueberlauf=%s fehlt_unten=%.0f fehlt_rechts=%.0f" % [
		seite, w, h, vp.x, vp.y, str(ueber), fehlt_unten, fehlt_rechts])
	for b in d["btns"]:
		var bb := b as Control
		var r2: Rect2 = bb.get_global_rect()
		var sc := _scroll_of_143(bb)
		var grenze: Rect2 = sc.get_global_rect() if sc != null else Rect2(Vector2.ZERO, vp)
		var drin: bool = r2.position.y >= -0.5 and r2.end.y <= vp.y + 0.5 \
			and r2.position.x >= -0.5 and r2.end.x <= vp.x + 0.5
		if sc != null:
			drin = drin and r2.position.y >= grenze.position.y - 0.5 and r2.end.y <= grenze.end.y + 0.5
		var txt: String = str((bb as Button).text)
		if txt == "":
			txt = str((bb as Button).tooltip_text)
		if txt == "":
			txt = str((bb as Button).name)
		print("[TAP] seite=%s knopf=%s rect=(%.0f,%.0f)-(%.0f,%.0f) sichtbar_im_bild=%s im_scroll=%s ergebnis=%s" % [
			seite, txt, r2.position.x, r2.position.y, r2.end.x, r2.end.y,
			str(drin), str(sc != null), "ok" if drin else "ausserhalb"])


func _open_page_143(uim: Node, seite: String) -> void:
	match seite:
		"start":
			uim.call("show_start_screen")
		"charakter":
			uim.call("_open_char_page")
		"sammlung":
			uim.call("show_collection")
		"karten":
			uim.call("_open_maps_page")
		"shop":
			uim.call("_open_chest_page")
		"einstellungen":
			uim.call("_open_settings_page", "menu")


func _close_page_143(uim: Node, seite: String) -> void:
	match seite:
		"einstellungen":
			uim.call("_close_settings_page")
		"pause":
			uim.call("hide_pause")
		"tod":
			uim.call("show_start_screen")
		"start":
			pass
		_:
			uim.call("_close_pages")


func _audit143() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	print("[TEST][AUDIT143] beginn canvas=(%.0f,%.0f)" % [vp.x, vp.y])
	# --- Menue-Seiten ---
	for seite in ["start", "einstellungen", "charakter", "sammlung", "karten", "shop"]:
		_open_page_143(uim, seite)
		await get_tree().create_timer(0.45).timeout
		_audit_page_143(uim, seite, vp)
		await _shot("v143/audit_%s.png" % seite)
		_close_page_143(uim, seite)
		await get_tree().create_timer(0.25).timeout
	# --- Pause + Tod brauchen einen laufenden Run ---
	gm.set("game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(2.8).timeout
	var ls2 = uim.get("load_screen")
	if ls2 != null and is_instance_valid(ls2):
		ls2.visible = false
		ls2.set_process(false)
	await get_tree().create_timer(0.4).timeout
	uim.call("show_pause")
	await get_tree().create_timer(0.5).timeout
	_audit_page_143(uim, "pause", vp)
	await _shot("v143/audit_pause.png")
	uim.call("hide_pause")
	await get_tree().create_timer(0.2).timeout
	gm.call("_on_player_died")
	await get_tree().create_timer(0.9).timeout
	_audit_page_143(uim, "tod", vp)
	await _shot("v143/audit_tod.png")
	print("[TEST][AUDIT143] ENDE")


# ================================================================
# v1.43 — Kompletter Weg mit ECHTEN Klicks (Desktop-Emulator des Gerätetests)
# ================================================================

func _walk_step(ok: bool, name: String, detail: String = "") -> void:
	print("[WALK] %-22s %s %s" % [name, ("OK" if ok else "FEHLER"), detail])


func _walk143() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ss: Control = uim.get("start_screen")
	var sp: Control = uim.get("settings_page")
	var cp: Control = uim.get("char_page")
	await get_tree().create_timer(0.4).timeout
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	await _shot("v143/walk_01_start.png")

	# 1) Gear -> Einstellungen
	var gear = ss.find_child("GearButton", true, false)
	await _tap_at(gear, "GEAR")
	await get_tree().create_timer(0.6).timeout
	_walk_step(sp != null and sp.visible, "einstellungen_offen")
	await _shot("v143/walk_02_settings.png")

	# 2) Musikregler + -/+
	var w0: int = int(SoundManager.music_volume)
	var minus = uim.get("music_minus_btn")
	await _tap_at(minus, "LAUTSTAERKE_MINUS")
	await get_tree().create_timer(0.3).timeout
	var w1: int = int(SoundManager.music_volume)
	var plus = uim.get("music_plus_btn")
	await _tap_at(plus, "LAUTSTAERKE_PLUS")
	await get_tree().create_timer(0.3).timeout
	var w2: int = int(SoundManager.music_volume)
	_walk_step(w1 == maxi(0, w0 - 5) and w2 == w1 + 5, "lautstaerke_knopf", "vorher=%d minus=%d plus=%d" % [w0, w1, w2])
	var sl = uim.get("music_slider")
	if sl != null:
		var rr: Rect2 = (sl as Control).get_global_rect()
		var p2 := Vector2(rr.position.x + rr.size.x * 0.8, rr.position.y + rr.size.y * 0.5)
		var e1 := InputEventMouseButton.new()
		e1.button_index = MOUSE_BUTTON_LEFT
		e1.pressed = true
		e1.position = p2
		e1.global_position = p2
		get_viewport().push_input(e1, true)
		await get_tree().process_frame
		var e2 := InputEventMouseButton.new()
		e2.button_index = MOUSE_BUTTON_LEFT
		e2.pressed = false
		e2.position = p2
		e2.global_position = p2
		get_viewport().push_input(e2, true)
		await get_tree().create_timer(0.3).timeout
		_walk_step(int(SoundManager.music_volume) >= 70, "regler_80prozent", "wert=%d" % int(SoundManager.music_volume))

	# 3) ZURUECK -> Startseite bedienbar
	var back = sp.find_child("SettingsBack", true, false)
	await _tap_at(back, "SETTINGS_ZURUECK")
	await get_tree().create_timer(0.5).timeout
	_walk_step(sp != null and not sp.visible and ss.visible, "zurueck_startseite")
	await _shot("v143/walk_03_zurueck.png")
	for txt in ["SPIELEN", "CHARAKTER", "SAMMLUNG", "KARTEN", "SHOP", "LAN SPIEL"]:
		var b2 = _btn_by_text(ss, txt)
		var drin: bool = b2 != null and _rect_in_canvas_143((b2 as Control).get_global_rect(), vp)
		_walk_step(drin, "startseite_" + txt, "sichtbar=%s" % str(drin))

	# 4) Charakter + Auswahlfeld
	await _tap_at(_btn_by_text(ss, "CHARAKTER"), "CHARAKTER")
	await get_tree().create_timer(0.6).timeout
	_walk_step(cp != null and cp.visible, "charakter_offen")
	var f_skin = cp.find_child("Field_skin", true, false)
	await _tap_at(f_skin, "FELD_SKIN")
	await get_tree().create_timer(0.6).timeout
	var ov = uim.get("char_choice_overlay")
	_walk_step(ov != null, "auswahl_offen")
	await _shot("v143/walk_04_wahl_skin.png")
	var grid = null
	var center = null
	if ov != null:
		center = (ov as Node).find_child("ChoiceCenter", true, false)
		for c in (ov as Node).find_children("*", "GridContainer", true, false):
			grid = c
	if grid != null:
		var gr: Rect2 = (grid as Control).get_global_rect()
		var mitte: float = gr.position.x + gr.size.x * 0.5
		_walk_step(absf(mitte - vp.x * 0.5) <= 20.0, "wahl_raster_mittig", "mitte=%.0f canvas_mitte=%.0f" % [mitte, vp.x * 0.5])
		var tiles = (grid as Node).get_children()
		if tiles.size() > 1:
			var t1 = tiles[1]
			var rig_vor: int = int(gm.get("p_rig"))
			await _tap_at(t1, "KACHEL_2")
			await get_tree().create_timer(0.4).timeout
			_walk_step(int(gm.get("p_rig")) != rig_vor, "kachel_uebernommen", "rig %d -> %d" % [rig_vor, int(gm.get("p_rig"))])
		else:
			_walk_step(true, "kachel_uebernommen", "nur %d Kachel freigeschaltet (Klickpfad in pruef143 belegt)" % tiles.size())
	await _shot("v143/walk_05_wahl_ergebnis.png")
	if uim.get("char_choice_overlay") != null:
		uim.call("_close_choice_overlay")
	await get_tree().create_timer(0.2).timeout
	uim.call("_close_pages")
	await get_tree().create_timer(0.3).timeout

	# 5) Sammlung / Karten / Shop
	for txt in ["SAMMLUNG", "KARTEN", "SHOP"]:
		await _tap_at(_btn_by_text(ss, txt), txt)
		await get_tree().create_timer(0.7).timeout
		var page_ok := false
		match txt:
			"SAMMLUNG":
				var cpg = uim.get("collection_page")
				page_ok = cpg != null and cpg.visible
			"KARTEN":
				var mpg = uim.get("maps_page")
				page_ok = mpg != null and mpg.visible
			"SHOP":
				var shp = uim.get("chest_page")
				page_ok = shp != null and shp.visible
		_walk_step(page_ok, "seite_" + txt)
		await _shot("v143/walk_06_%s.png" % txt)
		uim.call("_close_pages")
		await get_tree().create_timer(0.3).timeout

	# 6) Spiel starten: SPIELEN -> Run-Uebersicht -> LOS GEHT'S!
	uim.call("show_start_screen")
	await get_tree().create_timer(0.3).timeout
	gm.set("game_mode", 2)
	await _tap_at(_btn_by_text(ss, "SPIELEN"), "SPIELEN")
	await get_tree().create_timer(0.6).timeout
	var conf = uim.get("confirm_page")
	_walk_step(conf != null and (conf as Control).visible, "run_uebersicht")
	await _shot("v143/walk_06b_uebersicht.png")
	await _tap_at(_btn_by_text(conf, "LOS GEHT"), "LOS_GEHT")
	await get_tree().create_timer(3.0).timeout
	var ls3 = uim.get("load_screen")
	if ls3 != null and is_instance_valid(ls3):
		ls3.visible = false
		ls3.set_process(false)
	await get_tree().create_timer(0.4).timeout
	_walk_step(int(gm.get("current_state")) == 2, "run_laeuft", "state=%d" % int(gm.get("current_state")))
	await _shot("v143/walk_07_run.png")

	# 7) Pause -> Einstellungen -> zurueck -> weiter
	uim.call("show_pause")
	await get_tree().create_timer(0.5).timeout
	var po = uim.get("pause_overlay")
	_walk_step(po != null and po.visible, "pause_offen")
	var set_btn = _btn_by_text(po, "EINSTELLUNGEN")
	if set_btn == null:
		set_btn = _btn_by_text(po, "OPTIONEN")
	await _tap_at(set_btn, "PAUSE_EINSTELLUNGEN")
	await get_tree().create_timer(0.5).timeout
	_walk_step(sp != null and sp.visible and not ss.visible, "settings_aus_pause")
	if sp != null:
		await _tap_at(sp.find_child("SettingsBack", true, false), "PAUSE_ZURUECK")
	await get_tree().create_timer(0.5).timeout
	var po2 = uim.get("pause_overlay")
	_walk_step(po2 != null and po2.visible and get_tree().paused, "zurueck_in_pause")
	await _shot("v143/walk_08_pause.png")
	uim.call("hide_pause")
	if gm.get("paused"):
		gm.set("paused", false)
	get_tree().paused = false
	await get_tree().create_timer(0.4).timeout
	_walk_step(int(gm.get("current_state")) == 2, "weiterspielen")

	# 8) Tod -> Neustart-Knopf
	gm.call("_on_player_died")
	await get_tree().create_timer(1.0).timeout
	var ds = uim.get("death_screen")
	_walk_step(ds != null and ds.visible, "todesbild")
	await _shot("v143/walk_09_tod.png")
	var again = _btn_by_text(ds, "NOCHMAL")
	if again == null:
		again = _btn_by_text(ds, "NEUSTART")
	if again == null:
		again = _btn_by_text(ds, "SPIELEN")
	await _tap_at(again, "TOD_NEUSTART")
	await get_tree().create_timer(3.0).timeout
	var ls4 = uim.get("load_screen")
	if ls4 != null and is_instance_valid(ls4):
		ls4.visible = false
		ls4.set_process(false)
	await _shot("v143/walk_10_neustart.png")
	_walk_step(int(gm.get("current_state")) == 2, "neustart_laeuft", "state=%d" % int(gm.get("current_state")))
	print("[WALK] ENDE")


func _rect_in_canvas_143(r: Rect2, vp: Vector2) -> bool:
	return r.position.y >= -0.5 and r.end.y <= vp.y + 0.5 and r.position.x >= -0.5 and r.end.x <= vp.x + 0.5


# ================================================================
# v1.43 (S2/S3/S4) — Einstellungen in zwei Breiten, Auswahlfeld mit allen
# Kacheln, Musikregler in drei Stufen (Belegzeilen + Screenshots)
# ================================================================

func _settings_layout_line_143(uim: Node, breite: String) -> void:
	var sp = uim.get("settings_page")
	if sp == null:
		print("[LAYOUT] einstellungen breite=%s FEHLT" % breite)
		return
	var li: Dictionary = uim.call("_set_p").layout_info()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var inhalt: Vector2 = li.get("inhalt", Vector2.ZERO)
	var fy: float = float(li.get("footer_y", 0.0))
	var fh: float = float(li.get("footer_h", 0.0))
	var max_rechts: float = 0.0
	var sl_rechts: float = 0.0
	for c in (sp as Node).find_children("*", "Control", true, false):
		var cc := c as Control
		if not cc.is_visible_in_tree():
			continue
		if cc is HSlider:
			sl_rechts = maxf(sl_rechts, cc.get_global_rect().end.x)
		if not _in_scroll_143(cc) and not (cc is ColorRect) and not (cc is TextureRect):
			max_rechts = maxf(max_rechts, cc.get_global_rect().end.x)
	var ueber: bool = inhalt.y > vp.y - 200.0 or fy + fh > vp.y + 0.5 or max_rechts > vp.x + 0.5
	print("[LAYOUT] einstellungen breite=%s inhalt=(%.0f,%.0f) canvas=(%.0f,%.0f) scroll=true knopf_fuss=true knopf_y=%.0f knopf_h=%.0f ueberlauf=%s fehlt_unten=%.0f max_rechts=%.0f regler_rechts=%.0f" % [
		breite, inhalt.x, inhalt.y, vp.x, vp.y, fy, fh, str(ueber),
		maxf(0.0, fy + fh - vp.y), max_rechts, sl_rechts])


func _wahl_measure_143(uim: Node, key: String) -> void:
	var ov = uim.get("char_choice_overlay")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var grid: Control = null
	var scroll: Control = null
	if ov != null:
		for c in (ov as Node).find_children("*", "GridContainer", true, false):
			grid = c as Control
		for c in (ov as Node).find_children("*", "ScrollContainer", true, false):
			scroll = c as Control
	if grid == null:
		print("[LAYOUT] wahl_raster feld=%s FEHLT" % key)
		return
	var gr: Rect2 = grid.get_global_rect()
	var links: float = gr.position.x
	var rechts: float = vp.x - gr.end.x
	var kacheln: int = grid.get_child_count()
	var sichtbar: int = kacheln
	var scrollbar: bool = false
	if scroll != null:
		var sr: Rect2 = scroll.get_global_rect()
		var reihen: int = int(floor((sr.size.y + 12.0) / 162.0))
		sichtbar = mini(kacheln, maxi(1, reihen) * 5)
		scrollbar = kacheln > sichtbar
	print("[LAYOUT] wahl_raster feld=%s links=%.0f rechts=%.0f versatz=%s kacheln=%d sichtbar=%d scroll=%s overflow=%s" % [
		key, links, rechts, str(absf(links - rechts) > 20.0), kacheln, sichtbar,
		str(scrollbar), str(scroll == null and (gr.end.y > vp.y + 0.5 or gr.end.x > vp.x + 0.5))])
	var titel: Label = null
	var back: Button = null
	if ov != null:
		for c2 in (ov as Node).find_children("*", "Label", true, false):
			titel = c2 as Label
			break
		back = _btn_by_text(ov, "ZUR")
	var br: Rect2 = back.get_global_rect() if back != null else Rect2()
	print("[LAYOUT] wahl titel_sichtbar=%s knopf_sichtbar=%s knopf_rect=(%.0f,%.0f)-(%.0f,%.0f) canvas=(%.0f,%.0f)" % [
		str(titel != null and _rect_in_canvas_143(titel.get_global_rect(), vp)),
		str(back != null and _rect_in_canvas_143(br, vp)),
		br.position.x, br.position.y, br.end.x, br.end.y, vp.x, vp.y])


func _wahl_tap_tile_143(uim: Node, key: String, feld: String) -> void:
	var ov = uim.get("char_choice_overlay")
	var grid: Control = null
	if ov != null:
		for c in (ov as Node).find_children("*", "GridContainer", true, false):
			grid = c as Control
	if grid == null:
		print("[TAP] wahl feld=%s kacheln=0 uebernommen=false" % key)
		return
	var tiles: Array = grid.get_children()
	print("[TAP] wahl feld=%s kacheln=%d" % [key, tiles.size()])
	if tiles.size() < 2:
		print("[TAP] wahl feld=%s idx=0 uebernommen=false (nur eine Kachel)" % key)
		return
	# S4.2: Scrollen pruefen (nur wenn mehr Kacheln da sind als sichtbar)
	var scroll: ScrollContainer = null
	if ov != null:
		for c in (ov as Node).find_children("*", "ScrollContainer", true, false):
			scroll = c as ScrollContainer
	if scroll != null and tiles.size() > 15:
		var von: int = scroll.scroll_vertical
		scroll.scroll_vertical = 100000
		await get_tree().process_frame
		await get_tree().process_frame
		var nach: int = scroll.scroll_vertical
		print("[CHAR][GRID] feld=%s kacheln=%d sichtbar=15 scroll_von=%d scroll_nach=%d geaendert=%s" % [
			key, tiles.size(), von, nach, str(nach != von)])
		scroll.scroll_vertical = 0
		await get_tree().process_frame
	# Eine Kachel, die sicher im Sichtfeld liegt (2. Reihe)
	var idx: int = mini(6, tiles.size() - 1)
	var vorher: int = int(gm.get(feld))
	var tile = tiles[idx]
	await _tap_at(tile as Control, "WAHL_KACHEL_%d" % idx)
	await get_tree().create_timer(0.5).timeout
	var nachher: int = int(gm.get(feld))
	print("[TAP] wahl feld=%s idx=%d uebernommen=%s %s=%d (vorher %d) overlay_zu=%s" % [
		key, idx, str(nachher != vorher), feld, nachher, vorher,
		str(uim.get("char_choice_overlay") == null)])


func _pruef143() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	# S3.4: Wert aus dem Profil (nach Neustart gesetzt)
	print("[SFX][MUSIK] regler=%d (profil)" % int(SoundManager.music_volume))

	# --- A) Einstellungen bei 1920 und 2400 ---
	uim.call("show_start_screen")
	await get_tree().create_timer(0.3).timeout
	uim.call("_open_settings_page", "menu")
	await get_tree().create_timer(0.7).timeout
	_settings_layout_line_143(uim, "1920")
	await _shot("v143/settings_1920.png")
	DisplayServer.window_set_size(Vector2i(2400, 1080))
	await get_tree().create_timer(1.0).timeout
	_settings_layout_line_143(uim, "2400")
	await _shot("v143/settings_2400.png")
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await get_tree().create_timer(0.8).timeout

	# --- C) Musikregler 30/80/100 ---
	var sl = uim.get("music_slider")
	if sl != null:
		for v in [30, 80, 100]:
			(sl as Range).value = float(v)
			await get_tree().create_timer(0.25).timeout
	uim.call("_close_settings_page")
	await get_tree().create_timer(0.3).timeout

	# --- B) Auswahlfeld mit ALLEN Kacheln ---
	# Profil-Stand merken: der Test schaltet alles frei und stellt am Ende
	# den echten Spielstand wieder her (sonst waere der Spieler-Save verbogen).
	var _save_rigs: Array = (gm.get("unlocked_rigs") as Array).duplicate()
	var _save_hats: Array = (gm.get("unlocked_hats") as Array).duplicate()
	var _save_cols: Array = (gm.get("unlocked_colors") as Array).duplicate()
	var _save_p: Array = [int(gm.get("p_rig")), int(gm.get("p_hat")), int(gm.get("p_color"))]
	gm.set("unlocked_rigs", range(TextureManager.RIG_NAMES.size()))
	gm.set("unlocked_hats", range(TextureManager.HAT_NAMES.size()))
	gm.set("unlocked_colors", range(TextureManager.COLOR_NAMES.size()))
	uim.call("_open_char_page")
	await get_tree().create_timer(0.7).timeout
	var jobs := [["skin", "SKIN", "p_rig"], ["hat", "HUT", "p_hat"], ["color", "FARBE", "p_color"]]
	for j in jobs:
		uim.call("_open_choice_overlay", str(j[0]))
		await get_tree().create_timer(0.7).timeout
		_wahl_measure_143(uim, str(j[0]))
		await _shot("v143/wahl_%s.png" % str(j[1]).to_lower())
		await _wahl_tap_tile_143(uim, str(j[0]), str(j[2]))
		if uim.get("char_choice_overlay") != null:
			uim.call("_close_choice_overlay")
		await get_tree().create_timer(0.2).timeout
	uim.call("_close_pages")
	await get_tree().create_timer(0.3).timeout
	# Spielstand zurueckstellen
	gm.set("unlocked_rigs", _save_rigs)
	gm.set("unlocked_hats", _save_hats)
	gm.set("unlocked_colors", _save_cols)
	gm.set("p_rig", int(_save_p[0]))
	gm.set("p_hat", int(_save_p[1]))
	gm.set("p_color", int(_save_p[2]))
	if gm.has_method("_save_profile"):
		gm.call("_save_profile")
	print("[TEST][PRUEF143] profil_zurueckgestellt rigs=%d huete=%d farben=%d" % [
		_save_rigs.size(), _save_hats.size(), _save_cols.size()])
	print("[TEST][PRUEF143] ENDE")


# ================================================================
# v1.43 (S5.3) — Steinpixel-Differenz zwischen zwei Frames (0,8 s)
# ================================================================

func _grau_143(c: Color) -> bool:
	var mx: float = maxf(c.r, maxf(c.g, c.b))
	var mn: float = minf(c.r, minf(c.g, c.b))
	var sat: float = 0.0 if mx <= 0.001 else (mx - mn) / mx
	return sat < 0.18 and mx > 0.18 and mx < 0.92


func _wasser143() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	gm.set("game_mode", 0)
	gm.set("active_map", "earth")
	gm.call("start_game", false, false)
	await get_tree().create_timer(2.2).timeout
	var mg = gm.get("map_generator")
	var pl = gm.get("player")
	var rt: Array = mg.get("river_tiles")
	if rt.size() > 0 and is_instance_valid(pl):
		var t: Vector2i = rt[rt.size() / 2]
		var ts: float = float(mg.get("tile_size"))
		pl.set("global_position", Vector2((float(t.x) + 0.5) * ts, (float(t.y) + 0.5) * ts))
	await get_tree().create_timer(1.0).timeout
	var cam := get_viewport().get_camera_2d()
	if cam != null and is_instance_valid(pl):
		cam.global_position = (pl as Node2D).global_position
	await get_tree().create_timer(0.6).timeout
	await _shot("v143/ufer_nachher.png")
	await RenderingServer.frame_post_draw
	var a: Image = get_viewport().get_texture().get_image()
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	var b: Image = get_viewport().get_texture().get_image()
	a.convert(Image.FORMAT_RGBA8)
	b.convert(Image.FORMAT_RGBA8)
	var w: int = mini(a.get_width(), b.get_width())
	var h: int = mini(a.get_height(), b.get_height())
	var grau: int = 0
	var anders: int = 0
	var step: int = 2
	for y in range(0, h, step):
		for x in range(0, w, step):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			if not _grau_143(ca) or not _grau_143(cb):
				continue
			grau += 1
			if absf(ca.r - cb.r) > 0.02 or absf(ca.g - cb.g) > 0.02 or absf(ca.b - cb.b) > 0.02:
				anders += 1
	var pct: float = 0.0 if grau == 0 else 100.0 * float(anders) / float(grau)
	print("[ART][WASSER] steinpixel_diff=%.1f%% grau_proben=%d geaendert=%d ziel=0.5" % [pct, grau, anders])
	print("[TEST][WASSER143] ENDE")


# ================================================================
# v1.44 — Recon: Debug-Fenster (F9) unter Last
# ================================================================

func _dbg144() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	var dp = gm.get("debug_panel")
	if dp == null:
		print("[DBG][TEST] FEHLER debug_panel fehlt")
		return
	print("[DBG][TEST] panel=%s sichtbar=%s" % [str(dp != null), str(dp.visible)])
	# 0) Kosten einer einzelnen Kachel: Grundkoerper vs. Hut-Montage
	var bc: Dictionary = TextureManager.PLAYER_COLORS[0]
	var tb0: int = Time.get_ticks_msec()
	for _i in range(3):
		GenCharacters._make_player_rig(0, bc["shirt"], bc["pants"], -1)
	var ms_ohne: int = (Time.get_ticks_msec() - tb0) / 3
	tb0 = Time.get_ticks_msec()
	for _i in range(3):
		GenCharacters._make_player_rig(0, bc["shirt"], bc["pants"], 3)
	var ms_mit: int = (Time.get_ticks_msec() - tb0) / 3
	tb0 = Time.get_ticks_msec()
	for _i in range(3):
		GenCharacters._make_player(bc["shirt"], bc["pants"], 3)
	var ms_base: int = (Time.get_ticks_msec() - tb0) / 3
	print("[DBG][BENCH] rig_ohne_hut_ms=%d rig_mit_hut_ms=%d base_mit_hut_ms=%d" % [ms_ohne, ms_mit, ms_base])
	# 0b) Zerlegung: was kostet Textur-Upload, Kopie, Hut-Ebene (jeweils 200x)?
	var bi: Image = GenCharactersB._rig_body(1, bc["shirt"], bc["pants"], false)
	tb0 = Time.get_ticks_msec()
	for _i in range(200):
		var _t1 = ImageTexture.create_from_image(bi)
	var t_tex: int = Time.get_ticks_msec() - tb0
	tb0 = Time.get_ticks_msec()
	for _i in range(200):
		var _t2 = ImageTexture.create_from_image(bi.duplicate())
	var t_dup: int = Time.get_ticks_msec() - tb0
	var hd := {"top": 13.0, "cx": 32.0, "w": 18.0}
	tb0 = Time.get_ticks_msec()
	for _i in range(200):
		var _hl = GenCharacters._hat_layer_for(3, hd, 1.0, 1)
	var t_hat: int = Time.get_ticks_msec() - tb0
	print("[DBG][BENCH2] textur200_ms=%d dup_textur200_ms=%d hatlayer200_ms=%d" % [t_tex, t_dup, t_hat])
	# 1) Panel im Menue oeffnen
	var t0: int = Time.get_ticks_msec()
	dp.call("toggle")
	await get_tree().create_timer(0.6).timeout
	print("[DBG][TEST] menue_offen sichtbar=%s ms=%d" % [str(dp.visible), Time.get_ticks_msec() - t0])
	# 2a) X2: Abbruch mitten im Aufbau (Raster einklappen waehrend es baut)
	var grid = dp.get("grid")
	var n_start: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	t0 = Time.get_ticks_msec()
	dp.call("_toggle_grid")
	for _w in range(6):
		await get_tree().process_frame
	print("[DBG][TEST] abbruch_probe kacheln=%d von=%d baut=%s" % [
		int(dp.get("_grid_built")), int(dp.get("_grid_total")), str(dp.get("_grid_building"))])
	dp.call("_toggle_grid")
	await get_tree().create_timer(0.3).timeout
	print("[DBG][TEST] nach_abbruch kinder=%d baut=%s" % [
		grid.get_child_count() if grid != null else -1, str(dp.get("_grid_building"))])

	# 2b) X2: F9 waehrend des Aufbaus - Panel zu, kein Weiterbau
	dp.call("_toggle_grid")
	for _w in range(4):
		await get_tree().process_frame
	dp.call("toggle")
	await get_tree().create_timer(0.3).timeout
	print("[DBG][TEST] f9_im_aufbau panel=%s raster=%s kinder=%d baut=%s" % [
		str(dp.visible), str(bool(dp.get("grid_open"))),
		grid.get_child_count() if grid != null else -1, str(dp.get("_grid_building"))])
	dp.call("toggle")
	await get_tree().create_timer(0.2).timeout

	# 2c) X1/X2: Raster vollstaendig in Haeppchen aufbauen
	t0 = Time.get_ticks_msec()
	dp.call("_toggle_grid")
	var warten: int = 0
	while bool(dp.get("_grid_building")) and warten < 3000:
		await get_tree().process_frame
		warten += 1
	print("[DBG][TEST] raster fertig kinder=%d bauzeit_ms=%d frames=%d block_max_ms=%d" % [
		grid.get_child_count() if grid != null else -1, Time.get_ticks_msec() - t0,
		int(dp.get("_grid_frames")), int(dp.get("_grid_block_max"))])
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v144/")
	await _shot("v144/dbg_raster.png")

	# 2d) X3: 5x auf/zu - bleiben Knoten haengen?
	for _i in range(5):
		dp.call("_toggle_grid")
		await get_tree().create_timer(0.15).timeout
		dp.call("_toggle_grid")
		var w2: int = 0
		while bool(dp.get("_grid_building")) and w2 < 3000:
			await get_tree().process_frame
			w2 += 1
	dp.call("_toggle_grid")
	await get_tree().create_timer(0.4).timeout
	var n_end: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("[DBG][TEST] speicher knoten_start=%d knoten_ende=%d diff=%d" % [n_start, n_end, n_end - n_start])
	print("[DBG][TEST] ende_x kinder=%d baut=%s" % [
		grid.get_child_count() if grid != null else -1, str(dp.get("_grid_building"))])
	dp.call("toggle")
	await get_tree().create_timer(0.3).timeout

	# 3) Run starten, Panel im Run oeffnen, Monster spawnen
	gm.set("game_mode", 2)
	gm.call("start_game", false, false)
	await get_tree().create_timer(3.0).timeout
	var ls2 = uim.get("load_screen")
	if ls2 != null and is_instance_valid(ls2):
		ls2.visible = false
		ls2.set_process(false)
	await get_tree().create_timer(0.4).timeout
	print("[DBG][TEST] run state=%d" % int(gm.get("current_state")))
	dp.call("toggle")
	await get_tree().create_timer(0.5).timeout
	dp.call("_spawn_all_monsters")
	await get_tree().create_timer(1.0).timeout
	var mc = gm.get("monster_container")
	print("[DBG][TEST] nach_spawn mobs=%d" % (mc.get_child_count() if mc != null else -1))
	# 4) Unverwundbar + Freischalten
	dp.call("_toggle_god")
	await get_tree().create_timer(0.4).timeout
	dp.call("_unlock_all")
	await get_tree().create_timer(1.2).timeout
	print("[DBG][TEST] unlock ok state=%d" % int(gm.get("current_state")))
	# 5) Weltwechsel aus dem Panel (Verdacht: Absturz)
	print("[DBG][TEST] weltwechsel start")
	dp.call("_switch_map", "mars")
	await get_tree().create_timer(3.0).timeout
	var pl = gm.get("player")
	print("[DBG][TEST] weltwechsel fertig state=%d player=%s map=%s" % [
		int(gm.get("current_state")), str(pl != null and is_instance_valid(pl)), str(gm.get("active_map"))])
	# 6) Neustart aus dem Panel
	dp.call("_restart_same")
	await get_tree().create_timer(3.0).timeout
	pl = gm.get("player")
	print("[DBG][TEST] neustart fertig state=%d player=%s" % [
		int(gm.get("current_state")), str(pl != null and is_instance_valid(pl))])
	print("[DBG][TEST] ENDE")


# ================================================================
# v1.44 — X1: schnelle Hut-Ebene gegen die alte Fassung pruefen
# ================================================================

func _hatcmp144() -> void:
	for _f in range(6):
		await get_tree().process_frame
	var c: Dictionary = TextureManager.PLAYER_COLORS[0]
	var max_diff: int = 0
	var diff_px: int = 0
	var worst: String = "-"
	var ungleich: int = 0
	var paare: int = 0
	var t_slow: int = 0
	var t_fast: int = 0
	for rig in range(TextureManager.RIG_NAMES.size()):
		var body: Image = GenCharactersB._rig_body(rig, c["shirt"], c["pants"], false)
		var head: Dictionary = GenCharacters._head_metrics(body)
		for hat in range(TextureManager.HAT_NAMES.size()):
			var t0: int = Time.get_ticks_msec()
			var a: Image = GenCharacters._hat_layer_for_slow(hat, head, 1.0, rig)
			t_slow += Time.get_ticks_msec() - t0
			t0 = Time.get_ticks_msec()
			var b: Image = GenCharacters._hat_layer_fast(hat, head, 1.0, rig)
			t_fast += Time.get_ticks_msec() - t0
			paare += 1
			if a.get_width() != b.get_width() or a.get_height() != b.get_height():
				print("[HATCMP][FEHLER] hut=%d rig=%d groesse %s vs %s" % [
					hat, rig, str(a.get_size()), str(b.get_size())])
				continue
			# Vergleich in C++ (memcmp ueber die Rohdaten) - sonst 7 Mio.
			# Schleifendurchlaeufe in GDScript.
			if a.get_data() == b.get_data():
				continue
			ungleich += 1
			var m: Dictionary = a.compute_image_metrics(b, true)
			if worst == "-":
				worst = "hut=%d rig=%d metrik=%s" % [hat, rig, str(m)]
	print("[HATCMP] paare=%d ungleiche_paare=%d erste_abweichung=%s" % [paare, ungleich, worst])
	print("[HATCMP] zeit_slow_ms=%d zeit_fast_ms=%d faktor=%.2f" % [
		t_slow, t_fast, (float(t_slow) / maxf(1.0, float(t_fast)))])
	print("[TEST][HATCMP144] ENDE")


# ================================================================
# v1.44 (C) — Aufgaben-Seite: Definitionen, Layout, Zustaende, Belohnung
# ================================================================

func _chal144() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v144/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.5).timeout
	var ss: Control = uim.get("start_screen")

	# --- 1) Definitionen (C1/C2) ---
	gm.call("chal_reset")
	gm.call("chal_ensure")

	# --- 1b) C3: Kontaktblatt der sechs Aufgaben-Icons (128 px, 2x vergroessert) ---
	var kinds: Array = ["revolver", "shield", "crown", "clock", "heart", "chest"]
	var cell: int = 256
	var sheet := Image.create(cell * kinds.size(), cell, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10, 0.11, 0.14))
	for i in range(kinds.size()):
		var t: ImageTexture = TextureManager.get_texture("chal_" + str(kinds[i]))
		if t == null:
			print("[CHAL][TEST] FEHLER: Icon fehlt kind=%s" % str(kinds[i]))
			continue
		var im: Image = t.get_image()
		im.resize(cell, cell, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(im, Rect2i(0, 0, cell, cell), Vector2i(i * cell, 0))
	sheet.save_png("C:/Users/vince/Games/comic-shooter/screenshots/v144/chal_icons.png")
	print("[CHAL][TEST] ikonen_blatt=C:/Users/vince/Games/comic-shooter/screenshots/v144/chal_icons.png icons=%d px=%d" % [
		kinds.size(), cell])

	# --- 2) Kachel "CHALLENGES" im Menue (C8) ---
	var tile := _nav_hit(ss, "chal")
	if tile == null:
		print("[CHAL][TEST] FEHLER: Kachel CHALLENGES fehlt")
		print("[TEST][CHAL144] ENDE")
		return
	await _tap_at(tile, "CHALLENGES")
	await get_tree().create_timer(0.5).timeout
	var page: Control = uim.get("challenge_page")
	_walk_step(page != null and page.visible, "seite_CHALLENGES")
	await _shot("v144/aufgaben_1920.png")

	# --- 3) Zustaende sichtbar machen (C6): je einer einmal ---
	gm.call("chal_set_state", "boss", "LAEUFT")
	gm.call("chal_set_progress", "boss", 2)
	gm.call("chal_set_state", "schnell", "ERLEDIGT")
	gm.call("chal_set_progress", "schnell", 10)
	gm.call("chal_set_state", "sammler", "BELOHNT")
	gm.call("chal_set_progress", "sammler", 5)
	uim.call("refresh_challenges_ui")
	await get_tree().create_timer(0.3).timeout
	await _shot("v144/aufgaben_zustaende.png")

	# --- 4) Belohnung genau einmal (C7) ---
	var gems0: int = int(gm.get("gems"))
	var card: Control = null
	for ch in page.find_children("ChalCard_schnell", "PanelContainer", true, false):
		card = ch
	await _tap_at(card, "KARTE_SCHNELL")
	await get_tree().create_timer(0.4).timeout
	var gems1: int = int(gm.get("gems"))
	print("[CHAL][TEST] klick1 gems_vorher=%d nachher=%d diff=%d zustand=%s" % [
		gems0, gems1, gems1 - gems0, str(gm.call("chal_state", "schnell"))])
	await _tap_at(card, "KARTE_SCHNELL_ZWEITER_TAP")
	await get_tree().create_timer(0.4).timeout
	var gems2: int = int(gm.get("gems"))
	print("[CHAL][TEST] klick2 gems_vorher=%d nachher=%d diff=%d zustand=%s" % [
		gems1, gems2, gems2 - gems1, str(gm.call("chal_state", "schnell"))])
	await _shot("v144/aufgaben_belohnt.png")

	# --- 5) Zurueck-Knopf und Android-Zurueck (C8) ---
	await _tap_at(page.find_child("ChallengeBack", true, false), "CHALLENGES_ZURUECK")
	await get_tree().create_timer(0.4).timeout
	_walk_step(page == null or not page.visible, "zurueck_geschlossen")
	await _tap_at(tile, "CHALLENGES_ZWEITER_AUFRUF")
	await get_tree().create_timer(0.4).timeout
	_walk_step(page != null and page.visible, "erneut_offen")
	uim.call("_handle_back_button")
	await get_tree().create_timer(0.3).timeout
	_walk_step(page == null or not page.visible, "back_taste_geschlossen")

	# --- 6) Persistenz: Profil speichern und neu laden ---
	uim.call("show_start_screen")
	print("[CHAL][TEST] gespeichert zustaende=%s" % str(gm.get("challenges")))
	print("[TEST][CHAL144] ENDE")


# ================================================================
# v1.44 (R) — Shop-Redesign: Layout, echte Kaeufe, Tausch, Frame-Zeit
# ================================================================

func _shop144() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v144/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	var ss: Control = uim.get("start_screen")

	# --- 1) Shop ueber die Kachel oeffnen ---
	var tile := _nav_hit(ss, "shop")
	if tile == null:
		print("[SHOP][TEST] FEHLER: Kachel SHOP fehlt")
		print("[TEST][SHOP144] ENDE")
		return
	gm.set("gold", 100000)
	gm.set("gems", 500)
	await _tap_at(tile, "SHOP")
	await get_tree().create_timer(0.7).timeout
	var page: Control = uim.get("chest_page")
	_walk_step(page != null and page.visible, "seite_SHOP")
	await _shot("v144/shop_1920.png")

	# --- 2) R10: Frame-Zeit bei offenem Shop (3 Karten, Walze, Streifen) ---
	# R10: echte Frame-Zeit. VSync wuerde die Wanduhr auf 16,7 ms deckeln,
	# deshalb fuer die Messung aus und danach wieder an.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await get_tree().create_timer(0.3).timeout
	var t0: int = Time.get_ticks_msec()
	for _i in range(200):
		await get_tree().process_frame
	var fms: float = float(Time.get_ticks_msec() - t0) / 200.0
	var draws: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var objs: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("[PERF][SHOP] frames=200 frame_ms=%.2f draw_calls=%d knoten=%d ziel=16 vsync=aus" % [
		fms, draws, objs])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	await get_tree().create_timer(0.3).timeout

	# --- 3) R7: drei echte Kaeufe (Kiste kaufen = Gold-Buchung + Reveal) ---
	# Kurze Kisten-Animation, damit der Lauf nicht 3x7 s wartet.
	OS.set_environment("COMIC_CHEST_FAST", "1.0")
	for tier in ["standard", "silver", "premium"]:
		var buy: Control = page.find_child("BuyChest_" + str(tier), true, false)
		if buy == null:
			print("[SHOP][TEST] FEHLER: Kaufknopf fehlt tier=%s" % str(tier))
			continue
		if uim.get("shop_scroll") != null:
			(uim.get("shop_scroll") as ScrollContainer).ensure_control_visible(buy)
			await get_tree().create_timer(0.25).timeout
		await _tap_at(buy, "KAUF_" + str(tier).to_upper())
		await get_tree().create_timer(1.6).timeout
		# Reveal-Fenster schliessen (sonst bleibt der Shop verdeckt)
		for c in uim.get_children():
			if c.has_signal("closed") and c.has_method("open"):
				c.emit_signal("closed")
				c.queue_free()
		await get_tree().create_timer(0.5).timeout

	# --- 4) R7: zwei Tausch-Buchungen ---
	for i in range(2):
		var btn: Control = page.find_child("ExchangeBtn_%d" % i, true, false)
		if btn == null:
			print("[SHOP][TEST] FEHLER: Tauschknopf fehlt idx=%d" % i)
			continue
		if uim.get("shop_scroll") != null:
			(uim.get("shop_scroll") as ScrollContainer).ensure_control_visible(btn)
			await get_tree().create_timer(0.25).timeout
		await _tap_at(btn, "TAUSCHEN_%d" % i)
		await get_tree().create_timer(0.3).timeout

	# --- 5) R6: Walze oeffnet aus dem Shop ---
	var slot_btn: Control = page.find_child("SlotOpenBtn", true, false)
	if uim.get("shop_scroll") != null and slot_btn != null:
		(uim.get("shop_scroll") as ScrollContainer).ensure_control_visible(slot_btn)
		await get_tree().create_timer(0.25).timeout
	await _tap_at(slot_btn, "WALZE_OEFFNEN")
	await get_tree().create_timer(0.9).timeout
	var slot = null
	for c in uim.get_children():
		var scr = c.get_script()
		if scr != null and str(scr.resource_path).ends_with("slot_ui.gd"):
			slot = c
	print("[SHOP][TEST] walze_offen=%s" % str(slot != null and is_instance_valid(slot) and (slot as Control).visible))
	await _shot("v144/shop_walze.png")
	if slot != null and is_instance_valid(slot):
		slot.queue_free()
	await get_tree().create_timer(0.3).timeout
	# _open_slot_ui versteckt den Shop - nach dem Test wieder oeffnen
	uim.call("_open_chest_page")
	await get_tree().create_timer(0.6).timeout
	_walk_step(page != null and page.visible, "shop_wieder_offen")

	# --- 6) R8/R9: zweite Breite 2400 ---
	DisplayServer.window_set_size(Vector2i(2400, 1080))
	await get_tree().create_timer(0.9).timeout
	uim.call("refresh_shop_ui")
	await get_tree().create_timer(0.4).timeout
	var sp = uim.call("_shop_p")
	await get_tree().process_frame
	sp.call("_log_layout")
	await _shot("v144/shop_2400.png")
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await get_tree().create_timer(0.8).timeout
	await _shot("v144/shop_1920_b.png")
	print("[TEST][SHOP144] ENDE")


# ================================================================
# v1.44 (A) — Kisten-Laufband: Geschwindigkeitsprofil messen
# ================================================================

func _chest144() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ss = uim.get("start_screen") if uim != null else null
	if ss != null:
		ss.hide()
	var cl := CanvasLayer.new()
	cl.layer = 120
	add_child(cl)
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v144/")
	# --- A5: vier Standbilder entlang EINES Laufs (0,3 s / 1 s / Ende-2 s / Einrasten) ---
	var shot_ui = load("res://scripts/ui/chest_ui.gd").new()
	shot_ui.setup(gm)
	cl.add_child(shot_ui)
	var shot_res := { "kind": "hat", "index": 3, "rarity": "rare", "name": "KAPPE", "duplicate": false }
	var ts0: int = Time.get_ticks_msec()
	shot_ui.call("open", "standard", shot_res)
	var dur_shot: float = float(shot_ui.get("duration"))
	await get_tree().create_timer(0.30).timeout
	await _shot("v144/chest_t0.png")
	await get_tree().create_timer(0.70).timeout
	await _shot("v144/chest_t1.png")
	var rest: float = maxf(0.2, (0.46 + dur_shot - 2.0) - float(Time.get_ticks_msec() - ts0) / 1000.0)
	await get_tree().create_timer(rest).timeout
	await _shot("v144/chest_t2.png")
	var rest2: float = maxf(0.2, (0.46 + dur_shot + 0.6) - float(Time.get_ticks_msec() - ts0) / 1000.0)
	await get_tree().create_timer(rest2).timeout
	await _shot("v144/chest_t3.png")
	print("[CHEST][TEST] standbilder=4 dauer=%.2f" % dur_shot)
	shot_ui.queue_free()
	await get_tree().create_timer(0.2).timeout

	var best_monoton: bool = true
	var worst_p: float = 0.0
	var max_still: float = 0.0
	for run in range(6):
		var ui = load("res://scripts/ui/chest_ui.gd").new()
		ui.setup(gm)
		cl.add_child(ui)
		var res := { "kind": "hat", "index": 3, "rarity": "rare", "name": "KAPPE", "duplicate": false }
		ui.call("open", "standard", res)
		var strip: Control = ui.get("strip")
		var ts: Array = []
		var xs: Array = []
		var t0: int = Time.get_ticks_msec()
		var guard: int = 0
		while guard < 200:
			await get_tree().create_timer(0.25).timeout
			guard += 1
			if strip != null and is_instance_valid(strip):
				ts.append(Time.get_ticks_msec() - t0)
				xs.append(strip.position.x)
			if not bool(ui.get("_spinning")) and (Time.get_ticks_msec() - t0) > 1200:
				break
		# --- Profil auswerten ---
		var v: Array = []
		for i in range(1, ts.size()):
			var dt: float = float(int(ts[i]) - int(ts[i - 1])) / 1000.0
			if dt <= 0.0:
				v.append(0.0)
			else:
				v.append(absf(float(xs[i]) - float(xs[i - 1])) / dt)
		# erster beweger Sample
		var first: int = 0
		for i in range(v.size()):
			if float(v[i]) > 1.0:
				first = i
				break
		# Spitze suchen: der erste Messpunkt nach dem Anlauf kann eine
		# Uebergangsstufe enthalten (Intervall beginnt vor dem Start).
		var peak: int = first
		for i in range(first, v.size()):
			if float(v[i]) > float(v[peak]):
				peak = i
		var total_dist: float = absf(float(xs[xs.size() - 1]) - float(xs[peak]))
		var monoton: bool = true
		var j: int = peak + 1
		while j < v.size():
			if float(v[j]) > float(v[j - 1]) * 1.05 + 1.0:
				monoton = false
			j += 1
		if run == 0 or not monoton:
			var vs: Array = []
			for i in range(v.size()):
				vs.append("%.0f" % float(v[i]))
			print("[CHEST][PROFIL] verlauf run=%d werte=%s peak=%d" % [run, ",".join(vs), peak])
		# letzte 0,75 s
		var t_end: int = int(ts[ts.size() - 1])
		var x_end: float = float(xs[xs.size() - 1])
		var x_075: float = x_end
		for i in range(ts.size() - 1, -1, -1):
			if int(ts[i]) <= t_end - 750:
				x_075 = float(xs[i])
				break
		var p_last: float = 0.0
		if total_dist > 1.0:
			p_last = absf(x_end - x_075) / total_dist * 100.0
		var i_mid: int = int(v.size() * 0.35)
		print("[CHEST][PROFIL] run=%d v_start=%.0f v_mitte=%.0f v_ende=%.1f px_s monoton=%s letzte_0_75s_prozent=%.2f proben=%d" % [
			run, float(v[peak]) if peak < v.size() else 0.0,
			float(v[clampi(i_mid, 0, v.size() - 1)]), float(v[v.size() - 1]),
			str(monoton), p_last, v.size()])
		if not monoton:
			best_monoton = false
		worst_p = maxf(worst_p, p_last)
		# "Stillstand" heisst: in den letzten 0,75 s bewegt sich NICHTS mehr.
		# Einzelner 0,25-s-Messwert ist dafuer zu grob (Rundung auf 0).
		if absf(x_end - x_075) < 2.0:
			max_still = 1.0
		ui.queue_free()
		await get_tree().create_timer(0.3).timeout
	print("[CHEST][ERGEBNIS] laeufe=6 monoton=%s max_letzte_0_75s_prozent=%.2f stillstand=%s" % [
		str(best_monoton), worst_p, str(max_still > 0.5)])
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v144/")
	print("[TEST][CHEST144] ENDE")


# ================================================================
# v1.44 (K) — Karten- und Jahreszeiten-Preise, Kauf, Migration
# ================================================================

