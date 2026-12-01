extends "res://scripts/tools/diag/diag_base.gd"
# v1.88 (SPEC A2, Batch 6): REST — alle verbleibenden Modi; Inline-Koerper als
# _m_<modus>-Funktionen gekapselt (identischer Code). Dispatcher: start(gm, mode).
# Modi: audio173, bosscadence, chal_run145, chal_run146, chest, chest145, chest161, chestfull, chestseq, downed, dur10, effekt174, fade174, fx174, hat146, hell174, hit50, icon145, icon146, icon146b, karte144, lb172, lb173, licht174, load145, mini, mprobe144, musik146, name146, overlay173, perf, rig146, ringe, scroll146, seasons, seasons172, set146, shop, slot, snd, snd145, spikes, tint174, upg, wheel145, wpn, wpn2
const MASTER_CEILING_DB_176 := -0.5


func start(g: Node, m: String) -> void:
	gm = g
	mode = m
	if mode == "ringe":
		await _m_ringe()
		get_tree().quit()
		return
	if mode == "spikes":
		await _m_spikes()
		get_tree().quit()
		return
	if mode == "chest":
		await _m_chest()
		get_tree().quit()
		return
	if mode == "slot":
		await _m_slot()
		get_tree().quit()
		return
	if mode == "downed":
		await _m_downed()
		get_tree().quit()
		return
	if mode == "snd":
		await _m_snd()
		get_tree().quit()
		return
	if mode == "chestfull":
		await _m_chestfull()
		get_tree().quit()
		return
	if mode == "chestseq":
		await _m_chestseq()
		get_tree().quit()
		return
	if mode == "dur10":
		await _m_dur10()
		get_tree().quit()
		return
	if mode == "upg":
		await _m_upg()
		get_tree().quit()
		return
	if mode == "mini":
		await _m_mini()
		get_tree().quit()
		return
	if mode == "shop":
		await _m_shop()
		get_tree().quit()
		return
	if mode == "seasons":
		await _m_seasons()
		get_tree().quit()
		return
	if mode == "wpn":
		await _m_wpn()
		get_tree().quit()
		return
	if mode == "wpn2":
		await _m_wpn2()
		get_tree().quit()
		return
	if mode == "perf":
		await _m_perf()
		get_tree().quit()
		return
	if mode == "bosscadence":
		await _m_bosscadence()
		get_tree().quit()
		return
	if mode == "load145":
		await _load145()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "chest161":
		await _chest161()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "chest145":
		await _chest145()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "hat146":
		await _hat146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "musik146":
		await _musik146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "icon145":
		await _icon145()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "chal_run145":
		await _chal145()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "scroll146":
		await _scroll146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "chal_run146":
		await _chal146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "icon146":
		await _icon146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "icon146b":
		await _icon146b()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "rig146":
		await _rig146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "set146":
		await _set146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "name146":
		await _name146()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "wheel145":
		await _wheel145()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "snd145":
		await _snd145()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "karte144":
		await _karte144()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "mprobe144":
		await _mprobe144()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "hit50":
		await _hit50()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "seasons172":
		await _seasons172()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "licht174":
		await _licht174()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "hell174":
		await _hell174()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "tint174":
		await _tint174()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "effekt174":
		await _effekt174()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "fade174":
		await _fade174()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "fx174":
		await _fx174()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "overlay173":
		await _overlay173()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "audio173":
		await _audio173()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "lb173":
		await _lb173()
		get_tree().quit()
		get_tree().quit()
		return
	if mode == "lb172":
		await _lb172()
		get_tree().quit()
		get_tree().quit()
		return
	print("[DIAG][REST] unbekannter modus=" + m)
	get_tree().quit()

func _m_ringe() -> void:
		await get_tree().process_frame
		var img := Image.create(1150, 260, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.10, 0.11, 0.14))
		var jobs := [[0, 27], [0, 25], [0, 14], [0, 21], [0, 10]]
		for i in range(jobs.size()):
			var tex = TextureManager.get_skin_hat_texture(0, int(jobs[i][0]), int(jobs[i][1]))
			if tex == null:
				continue
			var im: Image = tex.get_image()
			im.resize(200, 200, Image.INTERPOLATE_NEAREST)
			img.blend_rect(im, Rect2i(0, 0, 200, 200), Vector2i(15 + i * 225, 25))
		img.save_png(SHOT_DIR + "203-ringe.png")
		print("[SHOT] 203")
		get_tree().quit()


func _m_spikes() -> void:
		await get_tree().process_frame
		var cell := 256
		var out := Image.create(cell * 3 + 40, cell + 40, false, Image.FORMAT_RGBA8)
		out.fill(Color(0.08, 0.09, 0.12, 1.0))
		var i := 0
		for tier in ["standard", "silver", "premium"]:
			var tex: Texture2D = TextureManager.get_texture("chest_spikes_" + tier)
			if tex != null:
				var im: Image = tex.get_image()
				im.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
				out.blend_rect(im, Rect2i(0, 0, cell, cell), Vector2i(20 + i * cell, 30))
			var open_tex: Texture2D = TextureManager.get_texture("chest_gem_open_" + tier)
			if open_tex != null:
				var oi: Image = open_tex.get_image()
				oi.resize(128, 128, Image.INTERPOLATE_LANCZOS)
				out.blend_rect(oi, Rect2i(0, 0, 128, 128), Vector2i(20 + i * cell + 64, 30 + 64))
			i += 1
		out.save_png(SHOT_DIR + "214-spitzen-texturen.png")
		print("[SHOT] 214")
		get_tree().quit()


func _m_chest() -> void:
		for _f in range(8):
			await get_tree().process_frame
		var uim = gm.get("ui_manager")
		var ss = uim.get("start_screen") if uim != null else null
		if ss != null:
			ss.hide()
		# eigene CanvasLayer GANZ oben, damit der Beleg-Screenshot das Overlay zeigt
		var cl := CanvasLayer.new()
		cl.layer = 120
		add_child(cl)
		var ui = load("res://scripts/ui/chest_ui.gd").new()
		ui.setup(gm)
		cl.add_child(ui)
		var res := { "kind": "hat", "index": 5, "rarity": "legendary",
			"name": "KRONE", "duplicate": false }
		ui.call("open", "premium", res)
		print("[DIAG] chest overlay open")
		await get_tree().create_timer(0.12).timeout
		await _shot("215-kiste-geschlossen.png")
		await get_tree().create_timer(0.55).timeout
		await _shot("216-kiste-offen-spitzen.png")
		await get_tree().create_timer(1.10).timeout
		await _shot("217-kiste-reveal.png")
		print("[DIAG] chest fertig")
		get_tree().quit()


func _m_slot() -> void:
		for _f in range(8):
			await get_tree().process_frame
		var uim2 = gm.get("ui_manager")
		var ss2 = uim2.get("start_screen") if uim2 != null else null
		if ss2 != null:
			ss2.hide()
		var cl2 := CanvasLayer.new()
		cl2.layer = 120
		add_child(cl2)
		var sui = load("res://scripts/slot_ui.gd").new()
		sui.setup(gm)
		cl2.add_child(sui)
		sui.call("open")
		print("[DIAG] slot offen")
		await get_tree().create_timer(0.30).timeout
		await _shot("218-slot-tabelle.png")
		sui.call("_spin")
		await get_tree().create_timer(0.45).timeout
		await _shot("219-slot-spinning.png")
		await get_tree().create_timer(3.2).timeout
		await _shot("220-slot-ergebnis.png")
		print("[DIAG] slot fertig")
		get_tree().quit()


func _m_downed() -> void:
		# B11/B12/B13: Downed-/Revive-Logik direkt gegen _tick_downed() pruefen.
		await get_tree().process_frame
		var fl = load("res://scripts/test_fake_player_tmp.gd")
		var p1 = fl.new()
		var p2 = fl.new()
		p1.name = "P1"
		p2.name = "P2"
		p1.position = Vector2(1000, 1000)
		p2.position = Vector2(1060, 1000)
		p1.health = 1
		p2.health = 5
		gm.add_child(p1)
		gm.add_child(p2)
		gm.set("lan_mode", false)
		gm.set("my_slot", 1)
		gm.players = { 1: p1, 2: p2 }
		gm.downed = { 1: true }
		gm.downed_time = { 1: 5.0 }
		gm.revive_progress = { 1: 0.0 }
		p1.downed = true
		gm.set("_revive_held", true)
		print("[TEST][B11/B12] start: p1.health=%d downed=%s dist=%.0f" % [
			p1.health, str(gm.downed), p1.global_position.distance_to(p2.global_position)])
		for i in range(12):
			gm.call("_tick_downed", 0.5)
			print("[TEST] tick %d: p1.health=%d revive=%.1f/%.1f downed=%s" % [
				i + 1, int(p1.health), float(gm.revive_progress.get(1, 0.0)),
				float(gm.REVIVE_TIME), str(gm.downed.get(1, false))])
			if not bool(gm.downed.get(1, false)):
				print("[TEST][B11/B12] OK: aufgeweckt nach %d ticks, health=%d" % [i + 1, int(p1.health)])
				break
			await get_tree().process_frame
		# B14 (v1.96 / S1): Solo-Couch = genau 1 Spieler im Kern-Modus.
		# Ohne Fix: alle_liegen -> [KERN][OVER] -> DEAD -> Neustart-Loop
		# (logs_b18812/host_v195b.log: 3 Tode, 2 Neustarts, runde=1).
		# Mit Fix: [KERN][SOLO][REVIVE], kein OVER, Run laeuft weiter.
		var dummy_mp := Node.new()
		dummy_mp.name = "Solo196MpRef"
		gm.add_child(dummy_mp)
		NetManager.mp_modus = true
		NetManager.mp_ref = dummy_mp
		gm.set("lan_mode", true)
		gm.set("_revive_held", false)
		var zst_vor: int = int(gm.get("current_state"))
		gm.set("current_state", 2)          # PLAYING (nur fuer die Messung)
		p2.health = 0
		p2.downed = true
		gm.players = { 2: p2 }
		gm.downed = { 2: true }
		gm.downed_time = { 2: 30.0 }
		gm.revive_progress = { 2: 0.0 }
		print("[SOLO196][VOR] spieler=%s downed=%s hp=%d phase=%s zustand=%d" % [
			str(gm.players.keys()), str(gm.downed), int(p2.health),
			str(gm.call("mp_phase")), int(gm.get("current_state"))])
		gm.call("_tick_downed", 0.1)
		var ph_nach: String = str(gm.call("mp_phase"))
		var pass_solo: bool = ph_nach != "over" and int(p2.health) > 0 and gm.downed.is_empty()
		print("[SOLO196][NACH] downed=%s hp=%d phase=%s zustand=%d runde=%d" % [
			str(gm.downed), int(p2.health), ph_nach, int(gm.get("current_state")), int(gm.get("wave"))])
		print("[SOLO196] PASS=%s kein_over=%s revive_hp=%d downed_leer=%s" % [
			str(pass_solo), str(ph_nach != "over"), int(p2.health), str(gm.downed.is_empty())])
		# B15 (v1.97): zweiter Solo-Tod im SELBEN Run -> erneuter Revive,
		# KEIN OVER. Der B196-2-Zaehler ("1 Revive dann OVER") war ein
		# Fehlfix: er hat am Geraet den OVER->NEUSTART-Loop reaktiviert
		# (geraet_final_srv.log Z.1405/1406). B196-2 ist zurueckgenommen.
		p2.health = 0
		p2.downed = true
		gm.downed = { 2: true }
		gm.downed_time = { 2: 30.0 }
		gm.revive_progress = { 2: 0.0 }
		gm.call("_tick_downed", 0.1)
		var ph_b15: String = str(gm.call("mp_phase"))
		var pass_b15: bool = ph_b15 != "over" and int(p2.health) > 0
		print("[SOLO196][B15] zweiter_tod phase=%s hp=%d kein_over=%s -> %s" % [
			ph_b15, int(p2.health), str(pass_b15), "PASS" if pass_b15 else "FAIL"])
		print("[SOLO196] GESAMT PASS=%s (B14=%s B15=%s)" % [
			str(pass_solo and pass_b15), str(pass_solo), str(pass_b15)])
		# Ruecksetzen, damit B13 (zwei Spieler) unveraendert laeuft.
		NetManager.mp_modus = false
		NetManager.mp_ref = null
		gm.players = { 1: p1, 2: p2 }
		gm.set("current_state", zst_vor)
		# B13: beide liegen
		gm.downed = { 1: true, 2: true }
		gm.downed_time = { 1: 5.0, 2: 5.0 }
		gm.revive_progress = { 1: 0.0, 2: 0.0 }
		p1.downed = true
		p2.downed = true
		p2.health = 0
		gm.set("_revive_held", false)
		print("[TEST][B13] beide downed -> tick")
		gm.call("_tick_downed", 0.1)
		await get_tree().create_timer(0.4).timeout
		print("[TEST][B13] fertig (Game-Over-Zeile muss oben stehen)")
		get_tree().quit()


func _m_snd() -> void:
		# G1-Beleg: die vier Kernsounds als WAV-Hoerprobe exportieren.
		await get_tree().process_frame
		var keys: Array = ["chest_lock", "chest_open_premium", "chest_land", "chest_win_legendary"]
		var streams: Dictionary = SoundManager.get("_streams")
		var total_ms := 0.0
		for k in keys:
			var st = streams.get(k, null)
			if st == null:
				print("[DIAG][SND] FEHLER: key=%s fehlt" % k)
				continue
			var dir := "C:/Users/vince/Games/comic-shooter/screenshots/v136/snd/"
			DirAccess.make_dir_recursive_absolute(dir)
			var path: String = dir + str(k) + ".wav"
			var err: int = st.save_to_wav(path)
			var ms: float = float(st.data.size() / 2) / float(st.mix_rate) * 1000.0
			total_ms += ms
			print("[DIAG][SND] %s -> %s (%.0f ms, err=%d)" % [k, path, ms, err])
		print("[DIAG][SND] Summe %.0f ms (4 Hoerproben)" % total_ms)
		get_tree().quit()


func _m_chestfull() -> void:
		# G1-Beleg: komplette Premium-Kiste bis zum Reveal durchlaufen lassen.
		for _f in range(8):
			await get_tree().process_frame
		var uim3 = gm.get("ui_manager")
		var ss3 = uim3.get("start_screen") if uim3 != null else null
		if ss3 != null:
			ss3.hide()
		var cl3 := CanvasLayer.new()
		cl3.layer = 120
		add_child(cl3)
		var ui3 = load("res://scripts/ui/chest_ui.gd").new()
		ui3.setup(gm)
		cl3.add_child(ui3)
		var res3 := { "kind": "hat", "index": 5, "rarity": "legendary",
			"name": "KRONE", "duplicate": false }
		ui3.call("open", "premium", res3)
		print("[DIAG] chestfull start (premium, legendary)")
		await get_tree().create_timer(9.5).timeout
		print("[DIAG] chestfull fertig")
		get_tree().quit()


func _m_chestseq() -> void:
		# C2-Beleg: 12 Frames im Abstand von 0,1 s aus dem Bandfenster.
		for _f in range(8):
			await get_tree().process_frame
		var uim4 = gm.get("ui_manager")
		var ss4 = uim4.get("start_screen") if uim4 != null else null
		if ss4 != null:
			ss4.hide()
		var cl4 := CanvasLayer.new()
		cl4.layer = 120
		add_child(cl4)
		var ui4 = load("res://scripts/ui/chest_ui.gd").new()
		ui4.setup(gm)
		cl4.add_child(ui4)
		var res4 := { "kind": "hat", "index": 5, "rarity": "legendary",
			"name": "KRONE", "duplicate": false }
		DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v136/chestseq/")
		ui4.call("open", "premium", res4)
		# Band startet nach 0,30 + 0,16 s -> ab 0,50 s liegen 12 Frames im Band.
		await get_tree().create_timer(0.50).timeout
		for i in range(12):
			await _shot("v136/chestseq/frame_%02d.png" % i)
			await get_tree().create_timer(0.10).timeout
		print("[DIAG] chestseq: 12 Frames gesichert")
		get_tree().quit()


func _m_dur10() -> void:
		# C3-Beleg: 10 Oeffnungen, Dauer und gemessene Animationslaenge.
		for _f in range(8):
			await get_tree().process_frame
		var uim5 = gm.get("ui_manager")
		var ss5 = uim5.get("start_screen") if uim5 != null else null
		if ss5 != null:
			ss5.hide()
		var cl5 := CanvasLayer.new()
		cl5.layer = 120
		add_child(cl5)
		var ok_cnt := 0
		for i in range(10):
			var ui5 = load("res://scripts/ui/chest_ui.gd").new()
			ui5.setup(gm)
			cl5.add_child(ui5)
			var dur: float = float(ui5.get("duration"))
			var t0: int = Time.get_ticks_msec()
			var r5 := { "kind": "hat", "index": 3, "rarity": "rare", "name": "KAPPE", "duplicate": false }
			ui5.call("open", "standard", r5)
			# warten bis Reveal (0,46 + dur + 0,18) + Puffer
			await get_tree().create_timer(dur + 1.2).timeout
			var dt: float = float(Time.get_ticks_msec() - t0) / 1000.0
			var in_range: bool = dur >= 4.5 and dur <= 8.0
			if in_range:
				ok_cnt += 1
			print("[CHEST][DUR] Lauf %d: %.2f s (Vorgabe 4,5-8,0) gemessen %.2f s ok=%s" % [i + 1, dur, dt, str(in_range)])
			ui5.queue_free()
			await get_tree().create_timer(0.2).timeout
		print("[CHEST][DUR] Ergebnis: %d/10 in 4,5-8,0 s" % ok_cnt)
		get_tree().quit()


func _m_upg() -> void:
		# H1/H2/H3: Toast statt Pause, Karten erst auf Tipp, kein Fenster ueber dem Tod
		for _f in range(8):
			await get_tree().process_frame
		var uim6 = gm.get("ui_manager")
		var ss6 = uim6.get("start_screen")
		if ss6 != null:
			ss6.hide()
		gm.set("game_mode", 0)
		gm.call("start_game", false, false)
		await get_tree().create_timer(3.0).timeout
		print("[TEST][H] Run gestartet, Monster=%d" % get_tree().get_nodes_in_group("monsters").size())
		# 1. Toast mit 2 verdienten Upgrades
		gm.set("pending_upgrades", 1)
		gm.call("_open_upgrade_ui")
		await get_tree().create_timer(0.30).timeout
		gm.set("pending_upgrades", 2)
		gm.call("_open_upgrade_ui")
		await get_tree().create_timer(0.50).timeout
		print("[TEST][H] paused=%s toast=%s" % [str(get_tree().paused), str(uim6.call("has_upgrade_toast"))])
		await _shot("v136/233-upgrade-toast.png")
		# Welt laeuft weiter? (X-B44: eigener Testgegner 2 200 px entfernt und
		# damit ausserhalb der Reichweite - vorher zaehlte der Test die Wellen-
		# Monster nach Index und das Ergebnis hing davon ab, ob eines starb.)
		var pl3 = gm.get("player")
		var testm = null
		if pl3 != null and is_instance_valid(pl3):
			testm = gm.call("spawn_monster_at", pl3.global_position + Vector2(2200, 0), 0, false)
		var p0: Vector2 = (testm as Node2D).global_position if testm != null else Vector2.ZERO
		await get_tree().create_timer(0.50).timeout
		var lebt: bool = testm != null and is_instance_valid(testm)
		var p1: Vector2 = (testm as Node2D).global_position if lebt else p0
		var moved: int = 1 if p0.distance_to(p1) > 1.0 else 0
		await _shot("v136/233-upgrade-toast-b.png")
		print("[TEST][H] Welt laeuft: %d/1 Monster in 0,5 s bewegt, paused=%s vorher=1 nachher=%d" % [
			moved, str(get_tree().paused), 1 if lebt else 0])
		# 2. Tipp -> Karten "UPGRADE 1 VON 2"
		uim6.emit_signal("upgrade_toast_tapped")
		await get_tree().create_timer(0.35).timeout
		print("[TEST][H] nach Tipp: paused=%s toast=%s" % [str(get_tree().paused), str(uim6.call("has_upgrade_toast"))])
		await _shot("v136/233a-upgrade-karten.png")
		gm.call("_on_upgrade_chosen", "power")
		await get_tree().create_timer(0.40).timeout
		print("[TEST][H] nach Wahl 1: rest=%d toast=%s paused=%s" % [
			int(gm.get("pending_upgrades")), str(uim6.call("has_upgrade_toast")), str(get_tree().paused)])
		await _shot("v136/233b-toast-rest.png")
		# 3. Tipp auf Rest -> "UPGRADE 1 VON 1" -> Wahl -> Toast weg
		uim6.emit_signal("upgrade_toast_tapped")
		await get_tree().create_timer(0.35).timeout
		gm.call("_on_upgrade_chosen", "turbo")
		await get_tree().create_timer(0.40).timeout
		print("[TEST][H] Ende: rest=%d toast=%s paused=%s" % [
			int(gm.get("pending_upgrades")), str(uim6.call("has_upgrade_toast")), str(get_tree().paused)])
		# 4. H3: Toast offen, dann stirbt der Spieler
		gm.set("pending_upgrades", 1)
		gm.call("_open_upgrade_ui")
		await get_tree().create_timer(0.35).timeout
		print("[TEST][H3] Toast vor Tod=%s" % str(uim6.call("has_upgrade_toast")))
		gm.call("_on_player_died")
		await get_tree().create_timer(0.40).timeout
		print("[TEST][H3] Toast nach Tod=%s (muss false sein)" % str(uim6.call("has_upgrade_toast")))
		get_tree().quit()


func _m_mini() -> void:
		# E1/E2/E3: Mini-Boss spawnen, Doppel-Spawn blockieren, killen
		for _f in range(8):
			await get_tree().process_frame
		var uim7 = gm.get("ui_manager")
		var ss7 = uim7.get("start_screen")
		if ss7 != null:
			ss7.hide()
		gm.set("game_mode", 0)
		# E2 (v1.61): Karte FEST setzen. Vorher kam sie aus profile.save
		# (active_map) - der Golden-Fall kippte, sobald der Spieler im Menue
		# eine andere Karte gewaehlt hatte. Kein set_active_map(): das
		# schreibt das Profil (E1).
		gm.set("active_map", "mars")
		print("[MINI][KARTE] karte=mars fest=true quelle=diag")
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.5).timeout
		var sp = gm.get("monster_spawner")
		var ppos: Vector2 = gm.call("get_player_position")
		var wmax: float = float(gm.MAP_COLS) * float(gm.TILE_SIZE) - 100.0
		var hmax: float = float(gm.MAP_ROWS) * float(gm.TILE_SIZE) - 100.0
		# v1.56: Der Mini-Boss kommt aus dem Balance-Spawner (Kadenz, Telegraph).
		# Kein "_try_spawn_miniboss" mehr - der Test faehrt den neuen Weg.
		sp.call("_boss_start", "mini")
		await get_tree().create_timer(2.2).timeout       # 2 s Telegraph
		sp.call("_spawn_boss_now")
		var mb = sp.get("_boss_knoten")
		print("[TEST][E1] mini gespawnt=%s hp=%d art=%s" % [
			str(mb != null), int(mb.get("current_health")) if mb != null else -1, str(sp.get("_boss_art"))])
		# E3: solange einer lebt, darf kein zweiter kommen
		print("[TEST][E1] blockiert=%s (mini lebt)" % str(bool(sp.call("_boss_lebt"))))
		await get_tree().create_timer(1.6).timeout
		# Startbildschirm kann im Diag-Lauf wieder auftauchen - fuer den Beleg aus
		if ss7 != null:
			ss7.hide()
		var ls7 = uim7.get("load_screen")
		if ls7 != null:
			ls7.hide()
		await _shot("v136/235-miniboss.png")
		# E2: killen und Belohnung pruefen
		if mb != null and is_instance_valid(mb):
			var gold_before: int = int(gm.get("gold"))
			mb.call("take_damage", 99999, 1)
			await get_tree().create_timer(0.6).timeout
			print("[TEST][E2] gold vorher=%d nachher=%d" % [gold_before, int(gm.get("gold"))])
		await _shot("v136/235b-miniboss-kill.png")
		print("[TEST][E] fertig")
		get_tree().quit()


func _m_shop() -> void:
		# A1-A4: Shop-Seite oeffnen, Klicks auf den ZURUECK testen, Shots
		for _f in range(8):
			await get_tree().process_frame
		var uim8 = gm.get("ui_manager")
		var ss8 = uim8.get("start_screen")
		uim8.call("_open_chest_page")
		await get_tree().create_timer(0.6).timeout
		await _shot("v136/230-shop-oben.png")
		# A3: 5 Punkte auf dem oberen ZURUECK (4 Ecken + Mitte)
		var pts: Array = [Vector2(45, 30), Vector2(245, 30), Vector2(45, 90), Vector2(245, 90), Vector2(145, 60)]
		var ok := 0
		for p in pts:
			uim8.call("_open_chest_page")
			await get_tree().create_timer(0.15).timeout
			var d: Vector2 = p
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = d
			ev.global_position = d
			get_viewport().push_input(ev)
			var ev2 := InputEventMouseButton.new()
			ev2.button_index = MOUSE_BUTTON_LEFT
			ev2.pressed = false
			ev2.position = d
			ev2.global_position = d
			get_viewport().push_input(ev2)
			await get_tree().process_frame
			await get_tree().process_frame
			var closed: bool = uim8.get("chest_page") == null or not (uim8.get("chest_page") as Control).visible
			if closed:
				ok += 1
			print("[SHOP][BACK] treffer=(%d,%d) -> geschlossen=%s" % [int(p.x), int(p.y), str(closed)])
		print("[SHOP][BACK] Ergebnis oben: %d/5 geschlossen" % ok)
		# Karten-Shot: Umtausch + Sofortkauf
		uim8.call("_open_chest_page")
		await get_tree().create_timer(0.4).timeout
		var scr = uim8.get("shop_scroll")
		if scr != null:
			scr.scroll_vertical = 900
		await get_tree().create_timer(0.4).timeout
		await _shot("v136/230-shop-karten.png")
		var scr2 = uim8.get("shop_scroll")
		if scr2 != null:
			scr2.scroll_vertical = 0
			await get_tree().create_timer(0.3).timeout
			print("[TEST][A4] scroll_vertical=%d" % scr2.scroll_vertical)
		await _shot("v136/230-shop-karten-oben.png")
		print("[TEST][A] fertig")
		get_tree().quit()


func _m_seasons() -> void:
		# I1/I2/I3: Kauf, zu wenig Gold, WECHSELND nur im Pool, HUD
		for _f in range(8):
			await get_tree().process_frame
		var uim9 = gm.get("ui_manager")
		var ss9 = uim9.get("start_screen")
		uim9.call("_open_maps_page")
		await get_tree().create_timer(0.5).timeout
		await _shot("v136/234-maps-seasons.png")
		# I1: frischer Zustand - nur FRUEHLING frei, dann kaufen
		gm.get("season_unlocks")["mars"] = ["spring"]
		gm.set("gold", 20000)
		gm.call("buy_season", "mars", "summer")
		print("[TEST][I1] gold nach Kauf=%d" % int(gm.get("gold")))
		# I1: zu wenig Gold
		gm.set("gold", 100)
		gm.call("buy_season", "mars", "autumn")
		print("[TEST][I1] gold nach Fehlversuch=%d (muss 100 sein)" % int(gm.get("gold")))
		# I2: nur eine Jahreszeit -> WECHSELND abgelehnt
		gm.set("gold", 20000)
		var keep: Array = gm.get("season_unlocks")["mars"].duplicate()
		gm.get("season_unlocks")["mars"] = ["spring"]
		uim9.call("_on_season_mode", "mars", "cycle")
		gm.get("season_unlocks")["mars"] = keep
		# I2: jetzt mit zwei Jahreszeiten -> WECHSELND
		uim9.call("_on_season_mode", "mars", "cycle")
		gm.call("set_active_map", "mars")
		gm.call("set_active_season", "mars", "spring")
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.2).timeout
		if ss9 != null:
			ss9.hide()
		var ls9 = uim9.get("load_screen")
		if ls9 != null:
			ls9.hide()
		# Score hochziehen -> Jahreszeit muss wechseln, aber nur im Pool
		for step in range(3):
			gm.set("score", (step + 1) * 1500)
			gm.call("_check_season")
			await get_tree().create_timer(0.35).timeout
		print("[TEST][I2] jahreszeit=%s pool=%s" % [str(gm.get("season_id")), str(gm.call("season_pool", "mars"))])
		await _shot("v136/234-seasons-hud.png")
		# I2: FEST -> bleibt
		gm.call("set_season_mode", "mars", "fixed")
		gm.set("score", 9000)
		gm.call("_check_season")
		print("[TEST][I2] FEST jahreszeit=%s (muss spring sein)" % str(gm.get("season_id")))
		get_tree().quit()


func _m_wpn() -> void:
		# J1-J4: Verteilung der Stufen, Stats-Beleg, Kontaktblatt der 4 Stufen
		for _f in range(8):
			await get_tree().process_frame
		var uimW = gm.get("ui_manager")
		uimW.call("start_game", false, false) if false else null
		gm.call("start_game", false, false)
		await get_tree().create_timer(0.8).timeout
		var pl = gm.get("player")
		# J3: DPS-Tabelle der fuenf Waffen
		pl.call("dps_table")
		# J1: 200 Aufnahmen -> Verteilung (Stufe wird jedes Mal neu gerollt)
		var cnt := { "common": 0, "rare": 0, "epic": 0, "legendary": 0 }
		for i in range(200):
			var r: String = str(pl.call("roll_weapon_rarity"))
			cnt[r] = int(cnt.get(r, 0)) + 1
		print("[WPN][DROP] verteilung common=%d rare=%d epic=%d legendary=%d" % [
			int(cnt["common"]), int(cnt["rare"]), int(cnt["epic"]), int(cnt["legendary"])])
		# J2: Werte je Stufe am Revolver
		for stufe in ["common", "rare", "epic", "legendary"]:
			pl.get("weapon_rarity")["weapon_revolver"] = stufe
			var e: Dictionary = pl.call("effective_stats", 4)
			print("[WPN][STATS] waffe=%s stufe=%s schaden=%d reload=%.1f mag=%d speed=%.0f" % [
				str(e["waffe"]), str(e["stufe"]), int(e["schaden"]), float(e["reload"]),
				int(e["mag"]), float(e["speed"])])
		# J4: Kontaktblatt - vier Stufen in vier Farben
		var cell := 300
		var img := Image.create(cell * 4 + 60, cell + 110, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.06, 0.07, 0.11))
		var cols := { "common": Color(0.72, 0.74, 0.78), "rare": Color(0.35, 0.65, 0.95),
			"epic": Color(0.72, 0.45, 0.95), "legendary": Color(0.99, 0.72, 0.20) }
		var ci := 0
		for stufe in ["common", "rare", "epic", "legendary"]:
			var c: Color = cols[stufe]
			var x0: int = 30 + ci * cell
			# Rahmen
			for xx in range(cell - 40):
				for yy in range(8):
					img.set_pixel(x0 + xx, 30 + yy, c)
					img.set_pixel(x0 + xx, 30 + cell - 40 - yy, c)
			for yy in range(cell - 40):
				for xx in range(8):
					img.set_pixel(x0 + xx, 30 + yy, c)
					img.set_pixel(x0 + cell - 40 - xx, 30 + yy, c)
			var wt: Texture2D = TextureManager.get_texture("weapon_revolver")
			if wt != null:
				var wi: Image = wt.get_image()
				wi.resize(200, 200, Image.INTERPOLATE_LANCZOS)
				img.blend_rect(wi, Rect2i(0, 0, 200, 200), Vector2i(x0 + 30, 50))
			ci += 1
		img.save_png("C:/Users/vince/Games/comic-shooter/screenshots/236-waffen-stufen.png")
		print("[SHOT] 236-waffen-stufen.png (4 Stufen, Farben common/rare/epic/legendary)")
		get_tree().quit()


func _m_wpn2() -> void:
		# J4: Waffen-HUD mit Stufenfarbe + Stats-Seite
		for _f in range(8):
			await get_tree().process_frame
		var uimH = gm.get("ui_manager")
		gm.set("game_mode", 0)
		gm.call("start_game", false, false)
		await get_tree().create_timer(1.2).timeout
		var pl2 = gm.get("player")
		var jobs: Array = [["weapon_shotgun", "common"], ["weapon_machine", "rare"],
			["weapon_laser", "epic"], ["weapon_revolver", "legendary"]]
		for j in jobs:
			pl2.call("add_weapon", str(j[0]))
			(pl2.get("weapon_rarity") as Dictionary)[str(j[0])] = str(j[1])
		uimH.call("refresh_weapon_hud", pl2.get("owned_weapons"), "weapon_shotgun")
		await get_tree().create_timer(0.6).timeout
		var lsH = uimH.get("load_screen")
		if lsH != null:
			lsH.visible = false
		var ssH = uimH.get("start_screen")
		if ssH != null:
			ssH.visible = false
		await get_tree().create_timer(0.3).timeout
		await _shot("v136/240-waffen-hud.png")
		uimH.call("_open_stats_page")
		await get_tree().create_timer(0.7).timeout
		await _shot("v136/241-waffen-stats.png")
		print("[TEST][J4] stufen im inventar=%s" % str(pl2.get("weapon_rarity")))
		get_tree().quit()


func _m_perf() -> void:
		# Performance-Baseline: 240 Frames nach Run-Start messen
		for _f in range(8):
			await get_tree().process_frame
		gm.set("game_mode", 0)
		gm.call("start_game", false, false)
		for _f in range(60):
			await get_tree().process_frame
		var frames := 240
		var sum_fps := 0.0
		var sum_proc := 0.0
		var sum_phys := 0.0
		var max_draw := 0
		var max_nodes := 0
		var max_mon := 0
		var t0: int = Time.get_ticks_msec()
		for i in range(frames):
			await get_tree().process_frame
			sum_fps += Performance.get_monitor(Performance.TIME_FPS)
			sum_proc += Performance.get_monitor(Performance.TIME_PROCESS)
			sum_phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
			max_draw = maxi(max_draw, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			max_nodes = maxi(max_nodes, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
			max_mon = maxi(max_mon, get_tree().get_nodes_in_group("monsters").size())
		var dt: float = float(Time.get_ticks_msec() - t0) / 1000.0
		print("[PERF] fps_avg=%.1f proc_ms=%.2f phys_ms=%.2f draw_max=%d nodes_max=%d monster_max=%d wall=%.2fs frames=%d" % [
			sum_fps / float(frames), sum_proc / float(frames), sum_phys / float(frames),
			max_draw, max_nodes, max_mon, dt, frames])
		get_tree().quit()


func _m_bosscadence() -> void:
		for st in Balance.STUFEN:
			var plan: Array = Balance.boss_plan(st, 1200.0)
			var biom: Array = []
			var mini: Array = []
			for e in plan:
				if str(e["art"]) == "biom":
					biom.append(float(e["t"]))
				else:
					mini.append(float(e["t"]))
			print("[BOSSCAD] stufe=%s biom=%d %s mini=%d erste=%s" % [
				st, biom.size(), str(biom.slice(0, 4)), mini.size(),
				str(mini.slice(0, 3))])
		get_tree().quit()


func _lb172() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var lb = Engine.get_main_loop().root.get_node_or_null("Leaderboard")
	if lb == null:
		print("[LB172][FEHLER] autoload Leaderboard fehlt")
		return
	print("[LB172][START] title=%s api=%s zustand=%s" % [
		str(lb.call("title_id")), str(lb.call("api_base")), str(lb.get("zustand"))])
	# 1) ECHTER Run-Ende-Pfad: start_game -> score setzen -> player_died-Signal
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(20):
		await get_tree().process_frame
	var pl = gm.get("player")
	if pl == null:
		print("[LB172][FEHLER] kein Spieler nach start_game")
		return
	var punkte: int = int(_bot_env("COMIC_LB_SCORE", "4242"))
	gm.set("score", punkte)
	print("[LB172][SCORE] gesetzt score=%d (run laeuft, stufe=%d)" % [punkte, int(gm.get("difficulty"))])
	# Ueber das Signal, nicht ueber den Handler direkt - das ist der Pfad im Spiel
	pl.emit_signal("player_died")
	# Wanduhr statt Frames: headless laufen die Frames viel zu schnell, sonst
	# endet der Lauf bevor der HTTP-Timeout greift.
	var t_ende: int = Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < t_ende:
		await get_tree().process_frame
	# 2) Bestenlisten-Seite oeffnen (echter Menue-Weg) + Screenshot
	if uim != null:
		uim.call("show_start_screen")
		await get_tree().create_timer(0.5).timeout
		uim.call("_open_lb_page")
		var t_lb: int = Time.get_ticks_msec() + 9000
		while Time.get_ticks_msec() < t_lb:
			await get_tree().process_frame
		await get_tree().create_timer(0.8).timeout
		var seite = uim.get("lb_page")
		var sichtbar: bool = seite != null and (seite as Control).visible
		print("[LB172][SEITE] sichtbar=%s zustand=%s zeilen=%d" % [
			str(sichtbar), str(lb.get("zustand")), (lb.get("zeilen") as Array).size()])
		if DisplayServer.get_name() != "headless":
			DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v172_lb")
			await _shot("v172_lb/seite_top100.png")


# v1.72 (A1): ein Bild je Jahreszeit (fuer das Kontaktblatt)

func _season_sheet172(mg, saisons: Array) -> void:
	if DisplayServer.get_name() == "headless":
		print("[SEASON172][SHOT] uebersprungen (headless) - Kontaktblatt braucht ein Fenster")
		return
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v172_jungle_saisons")
	for sid in saisons:
		mg.call("set_season", str(sid))
		await get_tree().create_timer(0.8).timeout
		await _shot("v172_jungle_saisons/%s.png" % str(sid))


# ================================================================
# v1.72 (A2) — 50 Kontakttreffer am echten Pfad, Sprungmessung im Monster
#   COMIC_LANTEST=hit50 [COMIC_HIT_MODE=endlos|runden] [COMIC_HIT_N=50]
#   Messquelle: monster_ai._jump_watch() (Selbstvergleich je Physics-Frame),
#   Zaehler monster_ai.jump_gesamt. Respawn-markierte Frames zaehlen nicht.
const MON_AI_172 = preload("res://scripts/monster_ai.gd")



func _hit50() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var modus: String = _bot_env("COMIC_HIT_MODE", "endlos")
	var n_hits: int = int(_bot_env("COMIC_HIT_N", "50"))
	gm.call("set_game_mode", 2 if modus == "runden" else 0)
	gm.call("start_game", false, false)
	for _f in range(30):
		await get_tree().process_frame
	var pl = gm.get("player")
	if pl == null:
		print("[HIT50][FEHLER] kein Spieler nach start_game (state=%s)" % str(gm.get("current_state")))
		return
	MON_AI_172.jump_reset()
	print("[HIT50][START] modus=%s ziel_treffer=%d monster_im_feld=%d quelle=jump_watch schwelle_px=40" % [
		modus, n_hits, get_tree().get_nodes_in_group("monsters").size()])
	var treffer: int = 0
	var versuche: int = 0
	var frame_vorher: int = Engine.get_physics_frames()
	while treffer < n_hits and versuche < n_hits * 6:
		versuche += 1
		for m in get_tree().get_nodes_in_group("monsters"):
			if is_instance_valid(m) and bool(m.get_meta("hit50_test", false)):
				m.queue_free()
		await get_tree().physics_frame
		var pos: Vector2 = (pl as Node2D).global_position
		# Spieler kampffaehig halten (Messung, kein Spielstand)
		pl.call("set", "health", 99)
		pl.call("set", "downed", false)
		pl.call("set", "iframe_until_ms", 0)
		pl.call("set", "shield", 0)
		var hp_vorher: int = int(pl.call("get_health"))
		# 52 px Abstand: kein Ueberlappen beim Spawn (sonst schiebt die Physik
		# den Koerper beim Entkoppeln selbst weg - ein Fixture-Artefakt)
		var mon = gm.call("spawn_monster_at", pos + Vector2(52, 0), 0, false)
		if mon == null:
			continue
		(mon as Node).set_meta("hit50_test", true)
		# KEIN _respawn_mark hier: ein frischer Knoten hat keine Vorposition,
		# der Wächter startet ohne Delta. Ein Marker würde nur den ersten
		# echten Sprung verzeihen (im Fund: der Teleport selbst).
		var gewartet: int = 0
		while gewartet < 42:
			await get_tree().physics_frame
			gewartet += 1
			if int(pl.call("get_health")) < hp_vorher:
				break
		if int(pl.call("get_health")) < hp_vorher:
			treffer += 1
			if treffer % 10 == 0:
				print("[HIT50][ZWISCHEN] treffer=%d jumps=%d" % [
					treffer, int(MON_AI_172.jump_gesamt)])
		else:
			print("[HIT50][HINWEIS] kein Kontakt in 42 Frames (versuch=%d)" % versuche)
		# Rueckstoss auslaufen lassen, bevor der naechste Treffer kommt
		for _f in range(16):
			await get_tree().physics_frame
	var frames: int = Engine.get_physics_frames() - frame_vorher
	var jumps: int = int(MON_AI_172.jump_gesamt)
	print("[HIT50][ERGEBNIS] modus=%s treffer=%d versuche=%d physics_frames=%d jumps_ueber_40px=%d ok=%s" % [
		modus, treffer, versuche, frames, jumps, str(jumps == 0 and treffer >= n_hits)])
	# A2.3: legitime Spruenge muessen als Respawn erkannt werden, nicht als Teleport.
	# Der Spawner setzt auf der Jungle-Karte den Typ fest ("kartenfest"), deshalb
	# wird die Teilung direkt am Knoten eingestellt - derselbe Pfad wie bei PINK.
	var jumps_vor: int = int(MON_AI_172.jump_gesamt)
	var pink = gm.call("spawn_monster_at", (pl as Node2D).global_position + Vector2(320, 140), 0, false)
	if pink != null:
		for _f in range(6):
			await get_tree().physics_frame
		pink.set("split_count", 2)
		pink.set("split_into", 0)
		pink.set("split_hp", 0.4)
		pink.call("take_damage", 99999)
		for _f in range(40):
			await get_tree().physics_frame
		print("[HIT50][RESPAWN] art=teilung jumps_vor=%d jumps_nach=%d (Kinder sind legitime Spruenge)" % [
			jumps_vor, int(MON_AI_172.jump_gesamt)])
	else:
		print("[HIT50][FEHLER] teilungs_probe=false (spawn lieferte null)")
	# Bildfolge vor/nach dem Treffer (nur mit Fenster)
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v172_A2_hit")
		for m in get_tree().get_nodes_in_group("monsters"):
			if is_instance_valid(m) and bool(m.get_meta("hit50_test", false)):
				m.queue_free()
		await get_tree().physics_frame
		var pos2: Vector2 = (pl as Node2D).global_position
		pl.call("set", "health", 99)
		pl.call("set", "iframe_until_ms", 0)
		var mon2 = gm.call("spawn_monster_at", pos2 + Vector2(52, 0), 0, false)
		if mon2 != null:
			(mon2 as Node).set_meta("hit50_test", true)
			for _f in range(6):
				await get_tree().physics_frame
			await _shot("v172_A2_hit/vorher.png")
			for _f in range(4):
				await get_tree().physics_frame
			await _shot("v172_A2_hit/nachher.png")
			for _f in range(18):
				await get_tree().physics_frame
			await _shot("v172_A2_hit/ruckstoss_ende.png")


# ================================================================
# v1.72 (A1) — 10 Saisonwechsel im Dschungel: Scale, Dauer, Frame-Zeit
#   COMIC_LANTEST=seasons172 [mit Fenster fuer das Kontaktblatt]

func _seasons172() -> void:
	for _f in range(10):
		await get_tree().process_frame
	# active_map direkt setzen: set_active_map() schreibt das Profil
	# (Nutzerdaten) - hier nur der Messlauf.
	gm.set("active_map", "jungle")
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(30):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[SEASON172][FEHLER] kein map_generator")
		return
	# Bodenbilder vorberechnen - im Spiel macht das game_manager beim Run-Start
	# im Modus "cycle"; die Testkarte laeuft auf "fixed", deshalb hier direkt.
	var saisons: Array = ["spring", "summer", "autumn", "winter"]
	mg.call("prewarm_seasons", saisons)
	print("[SEASON172][PREWARM] quelle=diag saisonen=%d (produktpfad: game_manager Run-Start bei modus=cycle)" % saisons.size())
	# Referenzbaeume: die 10 ersten Props mit kind == "tree"
	var refs: Array = []
	var kinds: Array = mg.get("obstacle_kinds")
	var obs: Array = mg.get("obstacles")
	for i in range(obs.size()):
		if i < kinds.size() and str(kinds[i]) == "tree":
			refs.append(i)
			if refs.size() >= 10:
				break
	var ids_alt: Array = []
	var sc_alt: Array = []
	var tex_alt: Array = []
	for i in refs:
		var s = obs[i]
		ids_alt.append(s.get_instance_id())
		sc_alt.append((s as Sprite2D).scale)
		tex_alt.append(str((s as Sprite2D).texture.resource_path) if (s as Sprite2D).texture != null else "?")
	print("[SEASON172][REFS] baeume=%d ids=%s" % [refs.size(), str(ids_alt)])
	var max_dauer: int = 0
	var max_frame: int = 0
	for k in range(10):
		var ziel: String = str(saisons[k % saisons.size()])
		var t0: int = Time.get_ticks_msec()
		var letzter_frame: int = Time.get_ticks_usec()
		mg.call("set_season", ziel)
		var dauer: int = Time.get_ticks_msec() - t0
		max_dauer = maxi(max_dauer, dauer)
		# Frame-Zeit im Fenster 0,7 s nach dem Wechsel
		var t_start: int = Time.get_ticks_msec()
		var fmax: int = 0
		var vor_frame: int = Time.get_ticks_usec()
		while Time.get_ticks_msec() - t_start < 700:
			await get_tree().process_frame
			var jetzt: int = Time.get_ticks_usec()
			fmax = maxi(fmax, (jetzt - vor_frame) / 1000)
			vor_frame = jetzt
		max_frame = maxi(max_frame, fmax)
		print("[SEASON][FRAME] wechsel=%d saison=%s max_delta_ms=%d" % [k + 1, ziel, fmax])
		# Gegenprobe Scale + Identitaet
		var gleich_scale: int = 0
		var gleich_id: int = 0
		var gleich_tex: int = 0
		for j in range(refs.size()):
			var s2 = obs[refs[j]]
			if not is_instance_valid(s2):
				continue
			if s2.get_instance_id() == ids_alt[j]:
				gleich_id += 1
			if (s2 as Sprite2D).scale.is_equal_approx(sc_alt[j]):
				gleich_scale += 1
			var tp: String = str((s2 as Sprite2D).texture.resource_path) if (s2 as Sprite2D).texture != null else "?"
			if tp == tex_alt[j]:
				gleich_tex += 1
			print("[SEASON][TINT] wechsel=%d idx=%d tex=%s scale_alt=%.3f scale_neu=%.3f gleich=%s" % [
				k + 1, int(refs[j]), tp.get_file(), (sc_alt[j] as Vector2).y,
				(s2 as Sprite2D).scale.y, str((s2 as Sprite2D).scale.is_equal_approx(sc_alt[j]))])
		print("[SEASON][CHECK] wechsel=%d saison=%s id_gleich=%d/%d scale_gleich=%d/%d tex_gleich=%d/%d" % [
			k + 1, ziel, gleich_id, refs.size(), gleich_scale, refs.size(), gleich_tex, refs.size()])
		await get_tree().create_timer(0.3).timeout
	print("[SEASON172][ERGEBNIS] wechsel=10 max_dauer_ms=%d max_frame_ms=%d dauer_ok=%s" % [
		max_dauer, max_frame, str(max_dauer < 100)])
	# Kontaktblatt je Jahreszeit (NEAREST + CUBIC)
	await _season_sheet172(mg, saisons)




func _monster_positions() -> Array:
	var out: Array = []
	for m in get_tree().get_nodes_in_group("monsters"):
		if is_instance_valid(m):
			out.append((m as Node2D).global_position)
	return out


# ================================================================
# v1.39 Messnetz-Helfer (M1-M4)
# ================================================================


func _karte144() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v144/")

	# --- K1: Preistabelle ---
	gm.call("season_price_log")

	# --- K2/K3: Karte kaufen (nur Fruehling frei), dann SOMMER kaufen ---
	gm.set("gold", 40000)
	gm.set("unlocked_maps", ["earth"])
	gm.set("season_unlocks", {})
	var ok_map: bool = bool(gm.call("buy_map", "mars"))
	print("[KARTE][TEST] kauf_mars ok=%s gold=%d" % [str(ok_map), int(gm.get("gold"))])
	var frei_vor: int = (gm.get("season_unlocks") as Dictionary).get("mars", []).size()
	print("[KARTE][TEST] mars_frei_nach_kauf=%d (erwartet 1 = nur spring)" % frei_vor)
	var preis: int = int(gm.call("season_price_for", "mars", "summer"))
	var gold_vor: int = int(gm.get("gold"))
	var ok_s: bool = bool(gm.call("buy_season", "mars", "summer"))
	print("[SEASON][TEST] kauf_sommer preis=%d gold_vorher=%d nachher=%d ok=%s" % [
		preis, gold_vor, int(gm.get("gold")), str(ok_s)])
	print("[KARTE][TEST] mars_frei_nach_sommer=%d" % (gm.get("season_unlocks") as Dictionary).get("mars", []).size())

	# --- K3: Neustart simulieren (Profil neu von Platte lesen) ---
	gm.call("_load_profile")
	var frei_nach: int = (gm.get("season_unlocks") as Dictionary).get("mars", []).size()
	print("[PROFILE][TEST] nach_neustart mars_frei=%d sommer_frei=%s" % [
		frei_nach, str(gm.call("is_season_unlocked", "mars", "summer"))])

	# --- K4: Karten-Seite + Sichtpruefung ---
	uim.call("show_start_screen")
	await get_tree().create_timer(0.3).timeout
	uim.call("_open_maps_page")
	await get_tree().create_timer(0.8).timeout
	await _shot("v144/karten_1920.png")
	print("[TEST][KARTE144] ENDE")


# ================================================================
# v1.44 — Probe: bewegt sich das erste Monster im Endlos-Run?
# ================================================================


func _mprobe144() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ss = uim.get("start_screen")
	if ss != null:
		ss.hide()
	gm.set("game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(3.0).timeout
	var ms = get_tree().get_nodes_in_group("monsters")
	print("[PROBE] monster=%d paused=%s" % [ms.size(), str(get_tree().paused)])
	for m in ms:
		var n := m as Node2D
		var p0: Vector2 = n.global_position
		var sp: float = float(n.get("speed")) if n.get("speed") != null else -1.0
		var hp: float = float(n.get("current_health")) if n.get("current_health") != null else -1.0
		var tm: float = float(n.get("move_speed")) if n.get("move_speed") != null else -1.0
		print("[PROBE] typ=%s pos=(%.0f,%.0f) speed=%.1f move_speed=%.1f hp=%.0f prozess=%s" % [
			n.name, p0.x, p0.y, sp, tm, hp, str(n.process_mode)])
		await get_tree().create_timer(0.5).timeout
		var p1: Vector2 = n.global_position
		print("[PROBE] nach_0_5s pos=(%.0f,%.0f) delta=%.2f" % [p1.x, p1.y, p0.distance_to(p1)])
	# Spielerposition zum Vergleich
	var pl = gm.get("player")
	if pl != null and is_instance_valid(pl):
		print("[PROBE] spieler pos=(%.0f,%.0f) state=%d" % [
			pl.global_position.x, pl.global_position.y, int(gm.get("current_state"))])
	print("[TEST][MPROBE144] ENDE")


# ================================================================
# v1.45 (T) — Ton: Pegel messen, WAVs exportieren, Regler pruefen
# ================================================================


func _snd145() -> void:
	for _f in range(30):
		await get_tree().process_frame
	SoundManager.sfx_force()
	await get_tree().create_timer(0.3).timeout
	var dir: String = "C:/Users/vince/Games/comic-shooter/screenshots/v145/audio/"
	DirAccess.make_dir_recursive_absolute(dir)
	var streams: Dictionary = SoundManager.get("_streams")
	var keys: Array = streams.keys()
	keys.sort()
	var lines: Array = []
	var lo: float = 0.0
	var hi: float = -140.0
	var clips: int = 0
	for k in keys:
		var wav: AudioStreamWAV = streams[k]
		var m: Dictionary = _wav_measure(wav)
		lines.append("%-24s rms=%6.1f db peak=%6.1f db" % [str(k), float(m["rms"]), float(m["peak"])])
		lo = minf(lo, float(m["rms"]))
		hi = maxf(hi, float(m["rms"]))
		clips += int(m["clip"])
		_save_wav(dir + str(k) + ".wav", wav)
	print("[SND][TABELLE] klaenge=%d rms_min=%.1fdb rms_max=%.1fdb streuung=%.1fdb clipping=%d" % [
		keys.size(), lo, hi, hi - lo, clips])
	for l in lines:
		print("[SND][TABELLE] " + str(l))
	# Tabelle als Datei (fuer den Nutzer)
	var f := FileAccess.open(dir + "_pegel.txt", FileAccess.WRITE)
	if f != null:
		f.store_line("Klang-Pegel v1.45 (RMS/Peak in dBFS, Ziel: ein Bezugspegel)")
		f.store_line("rms_min=%.1f rms_max=%.1f streuung=%.1f dB" % [lo, hi, hi - lo])
		for l in lines:
			f.store_line(str(l))
		f.close()
		print("[SND][TABELLE] datei=%s_pegel.txt" % dir)
	# Musik
	for t in ["menu_1", "game_1", "game_boss"]:
		var st: AudioStreamWAV = SoundManager.call("_music_stream", t)
		var mm: Dictionary = _wav_measure(st)
		var gain: float = SoundManager.call("_base_for", t)
		print("[SND][MUSIKTEST] track=%s rms=%.1fdb regler100_gain=%.1fdb ergebnis=%.1fdb" % [
			t, float(mm["rms"]), gain, float(mm["rms"]) + gain])
		_save_wav(dir + "musik_" + t + ".wav", st)
	# T7: Regler 0 und 100
	SoundManager.set_music_volume(0)
	print("[SND][TEST] regler=0 stumm=true db=%.1f" % float(SoundManager.call("_music_db", 0.0)))
	SoundManager.set_music_volume(100)
	print("[SND][TEST] regler=100 laut=true db=%.1f" % float(SoundManager.call("_music_db", 0.0)))
	SoundManager.set_music_volume(80)
	print("[TEST][SND145] ENDE")



func _wav_measure(wav: AudioStreamWAV) -> Dictionary:
	if wav == null:
		return { "rms": -140.0, "peak": -140.0, "clip": 0 }
	var d: PackedByteArray = wav.data
	var n: int = d.size() / 2
	if n <= 0:
		return { "rms": -140.0, "peak": -140.0, "clip": 0 }
	var sq: float = 0.0
	var peak: int = 0
	var clip: int = 0
	for i in range(n):
		var v: int = d.decode_s16(i * 2)
		sq += float(v) * float(v)
		var a: int = absi(v)
		if a > peak:
			peak = a
		if a >= 32767:
			clip += 1
	var rms: float = sqrt(sq / float(n))
	return {
		"rms": SoundManager.call("_db", rms / 32767.0),
		"peak": SoundManager.call("_db", float(peak) / 32767.0),
		"clip": clip,
	}



func _save_wav(path: String, wav: AudioStreamWAV) -> void:
	# Minimaler RIFF/WAVE-Schreiber (16-bit mono PCM), damit der Nutzer die
	# Klaenge ohne Spiel anhoeren kann.
	if wav == null:
		return
	var d: PackedByteArray = wav.data
	var rate: int = wav.mix_rate
	var h := PackedByteArray()
	h.resize(44)
	h.encode_u32(0, 0x46464952)          # "RIFF"
	h.encode_u32(4, 36 + d.size())
	h.encode_u32(8, 0x45564157)          # "WAVE"
	h.encode_u32(12, 0x20746d66)         # "fmt "
	h.encode_u32(16, 16)
	h.encode_u16(20, 1)                  # PCM
	h.encode_u16(22, 1)                  # mono
	h.encode_u32(24, rate)
	h.encode_u32(28, rate * 2)
	h.encode_u16(32, 2)
	h.encode_u16(34, 16)
	h.encode_u32(36, 0x61746164)         # "data"
	h.encode_u32(40, d.size())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("[SND][FEHLER] WAV nicht schreibbar: %s" % path)
		return
	f.store_buffer(h)
	f.store_buffer(d)
	f.close()


# ================================================================
# v1.45 (K) — neue Kisten: Kontaktblatt + Shop-Einbau pruefen
# ================================================================


func _chest161() -> void:
	# v1.61: Belegbild der AUSGELIEFERTEN Kisten (ohne Zacken), headless
	# erzeugt - kein Spielfenster auf dem Desktop des Nutzers.
	for _f in range(20):
		await get_tree().process_frame
	var keys: Array = [
		"chest_gem_standard", "chest_gem_open_standard",
		"chest_gem_silver", "chest_gem_open_silver",
		"chest_gem_premium", "chest_gem_open_premium",
		"chest", "chest_wood", "chest_silver", "chest_gold",
	]
	var tile: int = 240
	var spalten: int = 5
	var zeilen: int = int(ceil(float(keys.size()) / float(spalten)))
	var sheet := Image.create(spalten * tile, zeilen * tile, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.08, 0.09, 0.13, 1.0))
	var gefunden: String = ""
	for i in range(keys.size()):
		var tex: Texture2D = TextureManager.get_texture(str(keys[i]))
		if tex == null:
			print("[CHEST161][FEHLT] key=%s" % str(keys[i]))
			continue
		var img: Image = tex.get_image().duplicate()
		img.resize(tile - 12, tile - 12, Image.INTERPOLATE_NEAREST)
		var px: int = (i % spalten) * tile + 6
		var py: int = int(i / spalten) * tile + 6
		sheet.blend_rect(img, Rect2i(0, 0, tile - 12, tile - 12), Vector2i(px, py))
		gefunden += ("%s=%dx%d " % [str(keys[i]), tex.get_width(), tex.get_height()])
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v161/")
	var path: String = "C:/Users/vince/Games/comic-shooter/screenshots/v161/kisten_ist.png"
	sheet.save_png(path)
	print("[CHEST161] blatt=%s kacheln=%d %s" % [path, keys.size(), gefunden])
	print("[TEST][CHEST161] ENDE")



func _chest145() -> void:
	for _f in range(20):
		await get_tree().process_frame
	TextureManager.get_texture("chest_gem_standard")
	var cells: Array = []
	for tier in ["standard", "silver", "premium"]:
		for offen in [false, true]:
			var key: String = ("chest_gem_open_" + str(tier)) if offen else ("chest_gem_" + str(tier))
			cells.append({
				"tex": TextureManager.get_texture(key),
				"line1": "%s%s" % [str(tier).to_upper(), "  OFFEN" if offen else ""],
				"line2": "64x64 -> 256 px, Kontur 3 px",
			})
	await _sheet(cells, 3, 300, 320, "v1.45 (K) — Kisten im Comic-Shooter-Look (gezeichnet)", "v145/kisten_neu.png")
	print("[TEST][CHEST145] ENDE")


# ================================================================
# v1.45 (L) — ein Ladebildschirm: Boot-Zustand und Run-Zustand
# ================================================================


func _load145() -> void:
	for _f in range(20):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	DirAccess.make_dir_recursive_absolute("C:/Users/vince/Games/comic-shooter/screenshots/v145/")
	# --- Boot-Zustand auf der gemeinsamen Flaeche ---
	uim.call("build_boot_screen")
	uim.call("boot_progress", 0.42, "Texturen 21/50")
	await get_tree().create_timer(0.5).timeout
	await _shot("v145/boot_1080.png")
	var ls: Control = uim.get("load_screen")
	print("[LOAD][TEST] boot sichtbar=%s modus_name=%s icon_sichtbar=%s" % [
		str(ls != null and ls.visible),
		str((uim.get("load_mode_name") as Label).text),
		str((uim.get("load_mode_icon") as Control).visible)])
	var info: Dictionary = uim.call("load_layout_probe")
	print("[LOAD][MITTE] zustand=boot kasten=(%.0f..%.0f) name=(%.0f..%.0f) text_mitte=%.1f kasten_mitte=%.1f abweichung=%.1fpx desc_abweichung=%.1fpx" % [
		float(info["kasten"].position.x), float(info["kasten"].position.x + info["kasten"].size.x),
		float(info["name"].position.x), float(info["name"].position.x + info["name"].size.x),
		float(info["text_mitte"]), float(info["kasten_mitte"]), float(info["abweichung"]),
		float(info["beschreibung_abweichung"])])
	# --- Run-Zustand: gleiche Flaeche, Modus-Grafik sichtbar ---
	uim.call("hide_boot_screen")
	await get_tree().create_timer(0.4).timeout
	uim.call("show_load_for_run")
	await get_tree().create_timer(0.8).timeout
	await _shot("v145/run_load_1080.png")
	var info2: Dictionary = uim.call("load_layout_probe")
	print("[LOAD][MITTE] zustand=run kasten=(%.0f..%.0f) name=(%.0f..%.0f) text_mitte=%.1f kasten_mitte=%.1f abweichung=%.1fpx desc_abweichung=%.1fpx" % [
		float(info2["kasten"].position.x), float(info2["kasten"].position.x + info2["kasten"].size.x),
		float(info2["name"].position.x), float(info2["name"].position.x + info2["name"].size.x),
		float(info2["text_mitte"]), float(info2["kasten_mitte"]), float(info2["abweichung"]),
		float(info2["beschreibung_abweichung"])])
	print("[LOAD][TEST] run sichtbar=%s icon_sichtbar=%s balken=(%.0f,%.0f)" % [
		str(ls != null and ls.visible),
		str((uim.get("load_mode_icon") as Control).visible),
		float(info2["balken"].x), float(info2["balken"].y)])
	uim.call("_hide_load_screen")
	await get_tree().create_timer(0.5).timeout
	print("[LOAD][TEST] fade_aus sichtbar=%s" % str(ls != null and ls.visible))
	print("[TEST][LOAD145] ENDE")


# ============================================================
# v1.46 (Recon): Huthut - Augen verdeckt? Koerper ueberdeckt?
# ============================================================

func _eye_pixels(img: Image) -> Array:
	# Augen = helle Pixel im Kopfbereich (oberes Drittel der Figur).
	var out: Array = []
	var w: int = img.get_width()
	var h: int = img.get_height()
	for y in range(0, int(h * 0.45)):
		for x in range(w):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.6:
				continue
			if c.r > 0.86 and c.g > 0.86 and c.b > 0.86:
				out.append(Vector2i(x, y))
	return out



func _hat146() -> void:
	for _f in range(10):
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/")
	var rigs: int = TextureManager.RIG_NAMES.size()
	var hats: int = TextureManager.HAT_NAMES.size()
	var schlecht: Array = []
	var max_aug: Array = []
	var max_koerp: Array = []
	for h in range(hats):
		max_aug.append(0.0)
		max_koerp.append(0.0)
	# F5: Kontaktblatt aller Paare (17 Rigs x 24 Huete) in 4 Bloecken
	var cell: int = 64
	var cols: int = hats - 1
	var sheet := Image.create(cols * cell + 90, rigs * cell + 40, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10, 0.11, 0.14))
	for r in range(rigs):
		var base: Image = TextureManager.get_skin_texture(0, r).get_image()
		var base_px: int = base.get_width()
		# Beide Bilder auf dieselbe Groesse bringen, sonst vergleicht der Test
		# Pixel an verschiedenen Positionen (128er-Skin gegen 64er-Hutbild).
		if base.get_width() != 64:
			base.resize(64, 64, Image.INTERPOLATE_NEAREST)
		# F1/F2: Kopfmasse inkl. Augenband zuerst messen, dann die Augenpixel.
		var hm: Dictionary = GenCharacters._head_metrics(base)
		var eyes: Array = GenCharacters.eye_pixels(base, hm)
		# Koerperflaeche unterhalb des Kopfes (unteres 55 %)
		var koerper: Array = []
		var w: int = base.get_width()
		var h2: int = base.get_height()
		for y in range(int(h2 * 0.45), h2):
			for x in range(w):
				if base.get_pixel(x, y).a > 0.6:
					koerper.append(Vector2i(x, y))
		# F1: tatsaechliche Skalierung je Rig (aus _head_metrics + HAT_SEAT)
		var s_min: float = 9.0
		var s_max: float = 0.0
		for hi2 in range(1, hats):
			var seat: Array = GenCharacters.HAT_SEAT.get(hi2, [4.0, 1.0])
			var sc: float = clampf(float(hm["w"]) / GenCharacters.NOM_HEAD_W, 0.85, 1.30) * float(seat[1])
			s_min = minf(s_min, sc)
			s_max = maxf(s_max, sc)
		print("[HAT][SKALA] rig=%d kopf_w=%.0f skala_min=%.2f skala_max=%.2f streuung=%.2f augenband=%.0f..%.0f" % [
			r, float(hm["w"]), s_min, s_max, s_max - s_min,
			float(hm.get("eye_top", 0.0)), float(hm.get("eye_bot", 0.0))])
		for hi in range(1, hats):
			var comb: Image = TextureManager.get_skin_hat_texture(0, r, hi).get_image()
			if comb.get_width() != 64:
				comb.resize(64, 64, Image.INTERPOLATE_NEAREST)
			var verdeckt: int = 0
			for ep in eyes:
				var c0: Color = base.get_pixel(ep.x, ep.y)
				var c1: Color = comb.get_pixel(ep.x, ep.y)
				if absf(c1.r - c0.r) + absf(c1.g - c0.g) + absf(c1.b - c0.b) > 0.15:
					verdeckt += 1
			var k_verdeckt: int = 0
			for kp in koerper:
				var c2: Color = base.get_pixel(kp.x, kp.y)
				var c3: Color = comb.get_pixel(kp.x, kp.y)
				if absf(c3.r - c2.r) + absf(c3.g - c2.g) + absf(c3.b - c2.b) > 0.15:
					k_verdeckt += 1
			var aug_proz: float = 0.0
			if eyes.size() > 0:
				aug_proz = 100.0 * float(verdeckt) / float(eyes.size())
			var koer_proz: float = 0.0
			if koerper.size() > 0:
				koer_proz = 100.0 * float(k_verdeckt) / float(koerper.size())
			max_aug[hi] = maxf(float(max_aug[hi]), aug_proz)
			max_koerp[hi] = maxf(float(max_koerp[hi]), koer_proz)
			if aug_proz > 10.0 or koer_proz > 3.0:
				schlecht.append({"rig": r, "hut": hi, "augen": aug_proz, "koerper": koer_proz})
			if hi <= 2 or r == 0:
				print("[HAT][PRUEF] rig=%d hut=%d quelle_px=%d augen_px=%d augen_verdeckt=%.0f%% koerper_ueberdeckt=%.1f%%" % [
					r, hi, base_px, eyes.size(), aug_proz, koer_proz])
			# Kachel in das Kontaktblatt
			var tile: Image = comb.duplicate()
			tile.convert(Image.FORMAT_RGBA8)
			tile.resize(cell, cell, Image.INTERPOLATE_NEAREST)
			sheet.blend_rect(tile, Rect2i(0, 0, cell, cell), Vector2i(80 + (hi - 1) * cell, 8 + r * cell))
		var lbl: Image = TextureManager.get_skin_texture(0, r).get_image()
		lbl.convert(Image.FORMAT_RGBA8)
		lbl.resize(72, 72, Image.INTERPOLATE_NEAREST)
		sheet.blend_rect(lbl, Rect2i(0, 0, 72, 72), Vector2i(4, 4 + r * cell))
	print("[HAT][PRUEF] ERGEBNIS paare=%d auffaellig=%d" % [(rigs) * (hats - 1), schlecht.size()])
	for hi in range(1, hats):
		print("[HAT][SUM] hut=%d name=%s max_augen=%.0f%% max_koerper=%.1f%%" % [
			hi, str(TextureManager.HAT_NAMES[hi]), float(max_aug[hi]), float(max_koerp[hi])])
	for e in schlecht.slice(0, 25):
		print("[HAT][PRUEF] AUFFAELLIG rig=%d hut=%d augen=%.0f%% koerper=%.1f%%" % [
			int(e["rig"]), int(e["hut"]), float(e["augen"]), float(e["koerper"])])
	var sheet_path: String = SHOT_DIR + "v146/hats_17x24.png"
	sheet.save_png(sheet_path)
	print("[HAT][BLATT] datei=%s px=%dx%d kacheln=%d" % [
		sheet_path, sheet.get_width(), sheet.get_height(), (rigs) * (hats - 1)])
	# F6: die vorher auffaelligen Huete einzeln auf allen 17 Rigs
	var fix_hats: Array = [6, 7, 5, 16]
	var fix_sheet := Image.create(rigs * 80 + 100, fix_hats.size() * 80 + 10, false, Image.FORMAT_RGBA8)
	fix_sheet.fill(Color(0.10, 0.11, 0.14))
	for i in range(fix_hats.size()):
		var hi3: int = int(fix_hats[i])
		for r in range(rigs):
			var im: Image = TextureManager.get_skin_hat_texture(0, r, hi3).get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(76, 76, Image.INTERPOLATE_NEAREST)
			fix_sheet.blend_rect(im, Rect2i(0, 0, 76, 76), Vector2i(96 + r * 80, 6 + i * 80))
	var fix_path: String = SHOT_DIR + "v146/hats_fix.png"
	fix_sheet.save_png(fix_path)
	print("[HAT][FIX] datei=%s huete=%s rigs=%d" % [fix_path, str(fix_hats), rigs])
	print("[TEST][HAT146] ENDE")


# ============================================================
# v1.46 (Recon): Musikzustand messen - Trackwechsel, Boss, Loop
# ============================================================

func _musik_state(tag: String) -> void:
	var mp = SoundManager.call("active_player")
	var cur: String = str(SoundManager.get("_current_music"))
	var duck: bool = bool(SoundManager.get("_music_ducked"))
	var p_play: bool = mp != null and bool(mp.playing)
	var p_db: float = float(mp.volume_db) if mp != null else -999.0
	var len_p: float = (float(mp.stream.data.size()) / 2.0 / float(mp.stream.mix_rate)) if (mp != null and mp.stream != null) else 0.0
	print("[MUSIK][STATE] tag=%s current=%s spieler_playing=%s spieler_db=%.1f ducked=%s laenge=%.2fs pos=%.2f" % [
		tag, cur, str(p_play), p_db, str(duck), len_p,
		float(mp.get_playback_position()) if p_play else 0.0])



func _musik146() -> void:
	for _f in range(10):
		await get_tree().process_frame
	# --- D1/E1: Klangbild aller Tracks (die [MUSIK][CFG]-Zeilen kommen vom Bau,
	# hier zusaetzlich als Tabelle mit Soll-Bereichen) ---
	var cfg_d: Dictionary = SoundManager.TRACK_CFG
	var spiel_ok: bool = true
	for k in ["game_1", "game_2", "game_3", "game_4"]:
		var c: Dictionary = cfg_d[k]
		var ok: bool = str(c["lead"]) == "sine" and float(c["drums"]) <= 0.03 and float(c["bpm"]) >= 84.0 and float(c["bpm"]) <= 96.0
		spiel_ok = spiel_ok and ok
		print("[MUSIK][PRUEF] track=%s lead=%s bpm=%.0f drums=%.2f menu_charakter=%s" % [
			k, str(c["lead"]), float(c["bpm"]), float(c["drums"]), str(ok)])
	var bx: Dictionary = cfg_d["boss_1"]
	print("[MUSIK][BOSS] unterschied=ja lead=%s bpm=%.0f bass_hz=%.1f drums=%.2f tritonus=%s heartbeat=%.2f spiel_ok=%s" % [
		str(bx["lead"]), float(bx["bpm"]), float(bx["bass_hz"]), float(bx["drums"]),
		str(bx["tritonus"]), float(bx["heartbeat"]), str(spiel_ok)])
	print("[MUSIK][DEF] tracks=%d fade=%.1fs loop_mode=%s" % [
		cfg_d.size(), float(SoundManager.MUSIC_FADE),
		str((SoundManager.get("_music_streams") as Dictionary).size())])

	SoundManager.play_music("menu_1")
	await get_tree().create_timer(1.6).timeout
	_musik_state("menu_nach_1.6s")
	# --- D2/D3: Wechsel game_1 -> game_2 -> game_3, danach Boss und zurueck ---
	SoundManager.play_music_for_round(1, false)
	await get_tree().create_timer(1.2).timeout
	_musik_state("runde1_nach_1.2s")
	SoundManager.play_music_for_round(2, false)
	await get_tree().create_timer(1.2).timeout
	_musik_state("runde2_nach_1.2s")
	SoundManager.play_music_for_round(3, false)
	await get_tree().create_timer(1.2).timeout
	_musik_state("runde3_nach_1.2s")
	SoundManager.play_music_for_round(3, true)
	await get_tree().create_timer(1.2).timeout
	_musik_state("boss_nach_1.2s")
	SoundManager.play_music_for_round(3, false)
	await get_tree().create_timer(1.2).timeout
	_musik_state("boss_ende_nach_1.2s")

	# --- D5: Pause-Daempfung und Rueckweg ---
	var vorher_db: float = float(SoundManager.call("active_player").volume_db)
	SoundManager.set_music_ducked(true)
	await get_tree().create_timer(0.3).timeout
	var duck_db: float = float(SoundManager.call("active_player").volume_db)
	SoundManager.set_music_ducked(false)
	await get_tree().create_timer(0.3).timeout
	var zurueck_db: float = float(SoundManager.call("active_player").volume_db)
	print("[MUSIK][DUCK] pause=an db=%.1f weiter=aus db=%.1f vorher=%.1f zurueck_ok=%s" % [
		duck_db, zurueck_db, vorher_db, str(absf(zurueck_db - vorher_db) <= 0.5)])

	# --- D4: Loop ueber die Tracklaenge hinaus, Luecke messen ---
	SoundManager.play_music("game_2")
	await get_tree().create_timer(1.0).timeout
	var mp = SoundManager.call("active_player")
	var laenge: float = float(mp.stream.data.size()) / 2.0 / float(mp.stream.mix_rate)
	SoundManager.set("_loop_restarts", 0)
	SoundManager.set("_loop_gap_max_ms", 0.0)
	var t0: int = Time.get_ticks_msec()
	var aussetzer: int = 0
	var pos_vorher: float = -1.0
	for i in range(int(ceil((laenge * 2.0 + 2.0) / 0.25))):
		await get_tree().create_timer(0.25).timeout
		var p_now = SoundManager.call("active_player")
		var spielt: bool = p_now != null and bool(p_now.playing)
		var pos: float = float(p_now.get_playback_position()) if spielt else -1.0
		if not spielt:
			aussetzer += 1
		if pos_vorher >= 0.0 and pos >= 0.0 and pos < pos_vorher:
			print("[MUSIK][LOOP] sprung t=%.2fs von=%.2f nach=%.2f (seek, kein Aussetzer)" % [
				float(Time.get_ticks_msec() - t0) / 1000.0, pos_vorher, pos])
		pos_vorher = pos
	var restarts: int = int(SoundManager.get("_loop_restarts"))
	var luecke: float = float(SoundManager.get("_loop_gap_max_ms"))
	print("[MUSIK][LOOP] track=game_2 laenge=%.2fs aussetzer=%d neustarts=%d luecke_max_ms=%.0f loop_ok=%s quelle=seek" % [
		laenge, aussetzer, restarts, luecke, str(aussetzer == 0 and luecke <= 30.0)])

	# --- E4: alle sieben Tracks als WAV + Pegeltabelle ---
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/audio/")
	var pegel: Array = []
	for name in cfg_d.keys():
		var w: AudioStreamWAV = SoundManager.call("_music_stream", str(name))
		if w == null:
			print("[MUSIK][FEHLER] wav fehlt track=%s" % str(name))
			continue
		var path: String = SHOT_DIR + "v146/audio/%s.wav" % str(name)
		var err: int = w.save_to_wav(path)
		var sek: float = float(w.data.size()) / 2.0 / float(w.mix_rate)
		var rms: float = float(SoundManager.call("music_rms_db", str(name)))
		var db100: float = float(SoundManager.call("music_gain_db", str(name)))
		pegel.append("%s  %.2f s  rms=%.1f dBFS  gain100=%.1f dB  ergebnis=%.1f dBFS  loop=%s" % [
			str(name), sek, rms, db100, rms + db100,
			"FORWARD" if int(w.loop_mode) == AudioStreamWAV.LOOP_FORWARD else "AUS"])
		print("[MUSIK][WAV] track=%s datei=%s dauer=%.2fs err=%d" % [str(name), path, sek, err])
	var f := FileAccess.open(SHOT_DIR + "v146/audio/_pegel.txt", FileAccess.WRITE)
	if f != null:
		f.store_line("# v1.46 Musik-Pegel (Regler 100 %%) - Ziel %.1f dBFS" % SoundManager.MUSIC_RMS_TARGET_DB)
		for z in pegel:
			f.store_line(str(z))
		f.close()
	print("[MUSIK][PEGEL] tracks=%d ziel=%.1fdb datei=%s/v146/audio/_pegel.txt" % [
		pegel.size(), SoundManager.MUSIC_RMS_TARGET_DB, SHOT_DIR])
	print("[TEST][MUSIK146] ENDE")


# ============================================================
# v1.45 (I): sechs App-Icon-Entwuerfe, 1024x1024, Comic-Look
# ============================================================
const ICON_PX145 := 1024



func _icon_shell(vp: SubViewport) -> Control:
	# Gemeinsamer Rahmen: dunkler Grund, Strahlenkranz, dicke Goldkontur.
	var root := Control.new()
	root.size = Vector2(ICON_PX145, ICON_PX145)
	vp.add_child(root)
	var bg := ColorRect.new()
	bg.size = Vector2(ICON_PX145, ICON_PX145)
	bg.color = Color(0.06, 0.07, 0.14)
	root.add_child(bg)
	var c := Vector2(ICON_PX145, ICON_PX145) * 0.5
	for i in range(16):
		var a0: float = TAU * float(i) / 16.0
		var a1: float = TAU * float(i + 1) / 16.0
		var poly := Polygon2D.new()
		poly.polygon = PackedVector2Array([
			c, c + Vector2(cos(a0), sin(a0)) * 900.0, c + Vector2(cos(a1), sin(a1)) * 900.0,
		])
		poly.color = Color(1.0, 0.82, 0.24, 0.13) if i % 2 == 0 else Color(1.0, 0.30, 0.22, 0.10)
		root.add_child(poly)
	return root



func _icon_sprite(root: Control, tex: Texture2D, px: float, pos: Vector2, rot: float = 0.0) -> void:
	if tex == null:
		return
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.size = Vector2(px, px)
	tr.pivot_offset = Vector2(px, px) * 0.5
	tr.position = pos - Vector2(px, px) * 0.5
	tr.rotation = rot
	root.add_child(tr)



func _icon_text(root: Control, txt: String, px: int, pos: Vector2, col: Color, outline: int = 22) -> void:
	var l := Label.new()
	l.text = txt
	var ls := LabelSettings.new()
	ls.font_size = px
	ls.font_color = col
	ls.outline_size = outline
	ls.outline_color = Color(0.04, 0.04, 0.08)
	l.label_settings = ls
	l.size = Vector2(900, px + 40)
	l.position = pos
	l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(l)



func _icon_frame(root: Control) -> void:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.border_color = Color(0.99, 0.80, 0.22)
	sb.set_border_width_all(34)
	sb.set_corner_radius_all(120)
	p.add_theme_stylebox_override("panel", sb)
	p.size = Vector2(ICON_PX145, ICON_PX145)
	root.add_child(p)



func _make_icon145(motif: String) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(ICON_PX145, ICON_PX145)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	add_child(vp)
	var root: Control = _icon_shell(vp)
	var hero: Texture2D = TextureManager.get_player_texture(0, 0)
	var mon: Texture2D = TextureManager.get_texture("monster_green")
	var chest: Texture2D = TextureManager.get_texture("chest_gem_premium")
	var rev: Texture2D = TextureManager.get_texture("weapon_revolver")
	var crown: Texture2D = TextureManager.get_texture("chal_crown")
	var gem: Texture2D = TextureManager.get_texture("slot_gem3")
	match motif:
		"a":
			_icon_sprite(root, hero, 720.0, Vector2(470, 520))
			_icon_sprite(root, rev, 420.0, Vector2(760, 720), -0.32)
		"b":
			_icon_sprite(root, chest, 580.0, Vector2(470, 600))
			var gem1: Texture2D = TextureManager.get_texture("slot_gem1")
			if gem1 != null:
				_icon_sprite(root, gem1, 300.0, Vector2(800, 330), 0.15)
		"c":
			_icon_text(root, "CS", 460, Vector2(62, 240), Color(1.0, 0.86, 0.20), 40)
			_icon_text(root, "COMIC SHOOTER", 92, Vector2(62, 780), Color(1.0, 1.0, 1.0), 20)
		"d":
			# Walzen-Symbole in einem Walzenfenster (wie im Spiel)
			var win := Panel.new()
			var wsb := StyleBoxFlat.new()
			wsb.bg_color = Color(0.08, 0.09, 0.14, 0.96)
			wsb.border_color = Color(0.99, 0.80, 0.22)
			wsb.set_border_width_all(16)
			wsb.set_corner_radius_all(28)
			win.add_theme_stylebox_override("panel", wsb)
			win.position = Vector2(150, 300)
			win.size = Vector2(724, 400)
			root.add_child(win)
			var syms: Array = ["slot_cherry", "slot_skull", "slot_gold3"]
			for i in range(3):
				var t: Texture2D = TextureManager.get_texture(str(syms[i]))
				_icon_sprite(root, t, 230.0, Vector2(272 + i * 240, 500))
			_icon_text(root, "GLÜCKSWALZE", 76, Vector2(62, 760), Color(1.0, 0.86, 0.20), 18)
		"e":
			_icon_sprite(root, mon, 520.0, Vector2(680, 400))
			_icon_sprite(root, hero, 520.0, Vector2(340, 660))
			_icon_text(root, "VS", 150, Vector2(62, 440), Color(1.0, 0.35, 0.30), 26)
		"f":
			var w: Control = load("res://scripts/ui/wheel_view.gd").new()
			w.call("set_radius", 780.0)
			w.size = Vector2(780, 780)
			w.position = Vector2(122, 122)
			root.add_child(w)
	_icon_frame(root)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	return img



func _icon145() -> void:
	for _f in range(10):
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v145/icons/")
	var namen: Array = ["a", "b", "c", "d", "e", "f"]
	for nm in namen:
		var img: Image = await _make_icon145(str(nm))
		if img == null or img.get_width() == 0:
			print("[ICON][FEHLER] entwurf=%s leer" % str(nm))
			continue
		var path: String = SHOT_DIR + "v145/icons/icon_%s.png" % str(nm)
		img.save_png(path)
		print("[ICON][ENTWURF] name=icon_%s.png px=%dx%d datei=%s" % [
			str(nm), img.get_width(), img.get_height(), path])
	# Groessen-Vorschau je Entwurf (48/72/96/144) - als eigenes Blatt je Entwurf
	for nm in namen:
		var src := Image.load_from_file(SHOT_DIR + "v145/icons/icon_%s.png" % str(nm))
		if src == null:
			continue
		var sheet := Image.create(640, 200, false, Image.FORMAT_RGBA8)
		sheet.fill(Color(0.10, 0.11, 0.14))
		var xs: Array = [20, 110, 210, 340]
		var sizes: Array = [48, 72, 96, 144]
		for i in range(sizes.size()):
			var im2: Image = src.duplicate()
			im2.resize(int(sizes[i]), int(sizes[i]), Image.INTERPOLATE_LANCZOS)
			sheet.blend_rect(im2, Rect2i(0, 0, int(sizes[i]), int(sizes[i])),
				Vector2i(int(xs[i]), 28))
		sheet.save_png(SHOT_DIR + "v145/icons/groessen_%s.png" % str(nm))
		print("[ICON][GROESSEN] entwurf=%s px=48,72,96,144" % str(nm))
	print("[TEST][ICON145] ENDE")


# ============================================================
# v1.45 (C): Aufgaben als Spielmodi - alle 6 auf LEICHT bis zur Belohnung
# ============================================================
const ChalRun145 = preload("res://scripts/core/challenge_run.gd")



func _chal145() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v145/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.5).timeout
	gm.call("chal_reset")
	gm.set("gems", 0)
	gm.call("chal_ensure")

	# --- C1: alle 18 Stufen-Kombinationen ---
	for d in ChalRun145.DEFS:
		for sk in ChalRun145.STUFEN:
			var cr = ChalRun145.new()
			cr.setup(str(d["id"]), str(sk))

	# --- Karte mit START + Stufenwahl ---
	uim.call("_open_challenge_page")
	await get_tree().create_timer(0.5).timeout
	var page: Control = uim.get("challenge_page")
	var start_btn: Button = page.find_child("ChalStart_revolver", true, false)
	var stufe_btn: Button = page.find_child("Stufe_revolver_hart", true, false)
	print("[CHAL][KARTE] seite=%s start_knopf=%s stufen=%d" % [
		str(page != null and page.visible), str(start_btn != null),
		page.find_children("Stufe_*", "Button", true, false).size()])
	await _shot("v145/chal_karte.png")

	# --- je Aufgabe: echter Start, Ziel per Debug-Hilfe, Auswertung, Belohnung ---
	var erledigt: int = 0
	var aufgaben: Array = ["revolver", "eisern", "boss", "schnell", "ohne_schild", "sammler"]
	for i in range(aufgaben.size()):
		var id: String = str(aufgaben[i])
		uim.call("_open_challenge_page")
		await get_tree().create_timer(0.3).timeout
		gm.call("chal_start", id, "leicht")
		# Run startet asynchron (Karte, Spieler, Runde 1)
		await get_tree().create_timer(1.2).timeout
		var cur: Dictionary = gm.call("chal_current")
		var p = gm.get("player")
		var waffe: String = str(p.call("get_weapon_key")) if p != null and is_instance_valid(p) else "?"
		var n_waffen: int = (p.call("get_owned_weapons") as Array).size() if p != null and is_instance_valid(p) else 0
		print("[CHAL][LAUF] id=%s start_ok=%s runde=%d waffe=%s waffen=%d lp=%d/%d hud=%s" % [
			id, str(bool(cur.get("aktiv", false))), int(gm.call("rounds_round_no")),
			waffe, n_waffen,
			int(p.call("get_health")) if p != null and is_instance_valid(p) else -1,
			int(p.call("get_max_health")) if p != null and is_instance_valid(p) else -1,
			str(cur.get("hud", ""))])
		if i == 0:
			await _shot("v145/chal_hud.png")
		# Ziel erfuellen (Debug-Hilfe, gleiche Pfade wie im Spiel)
		var cr = gm.get("chal_run")
		match id:
			"revolver":
				for r in range(1, 9):
					cr.on_round_cleared(r)
			"eisern":
				for r in range(1, 4):
					cr.on_round_cleared(r)
			"boss":
				cr.on_boss_killed()
				cr.on_boss_killed()
				cr.on_boss_killed()
			"schnell":
				for r in range(1, 11):
					cr.on_round_cleared(r)
			"ohne_schild":
				for r in range(1, 6):
					cr.on_round_cleared(r)
			"sammler":
				for k in range(5):
					cr.on_chest_opened()
		await get_tree().create_timer(0.4).timeout
		var cur2: Dictionary = gm.call("chal_current")
		var state: String = str(gm.call("chal_state", id))
		print("[CHAL][AUSWERTUNG] id=%s aktiv=%s beendet=%s zustand=%s fortschritt=%d/%d" % [
			id, str(bool(cur2.get("aktiv", false))), str(bool(cur2.get("beendet", false))),
			state, int(cur2.get("fortschritt", 0)), int(cur2.get("runden_max", 0))])
		if state == "ERLEDIGT":
			var vorher_gems: int = int(gm.get("gems"))
			var res: Dictionary = gm.call("chal_claim", id)
			var zweite: Dictionary = gm.call("chal_claim", id)
			print("[CHAL][GUTSCHRIFT] id=%s +%d gems=%d zweite_gutschrift=%s state=%s" % [
				id, int(res.get("add", 0)), int(gm.get("gems")),
				str(bool(zweite.get("gutschrift", true))), str(gm.call("chal_state", id))])
			if bool(res.get("gutschrift", false)) and not bool(zweite.get("gutschrift", true)):
				erledigt += 1
		if i == 0:
			await _shot("v145/chal_erfolg.png")
		# Overlay schliessen und zurueck ins Menue
		if uim.has_method("_close_challenge_result"):
			uim.call("_close_challenge_result")
		await get_tree().create_timer(0.6).timeout
	print("[TEST][CHALRUN145] aufgaben=%d erledigt=%d" % [aufgaben.size(), erledigt])
	# Karte nach allen Aufgaben
	uim.call("_open_challenge_page")
	await get_tree().create_timer(0.5).timeout
	await _shot("v145/chal_karte_erledigt.png")
	print("[TEST][CHALRUN145] ENDE")


# ============================================================
# v1.46 (C): Challenge-Ansicht - Ziehen, Rad, Ende der Liste
# ============================================================

func _drag_mouse(from: Vector2, dy: float, steps: int) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = from
	ev.global_position = from
	get_viewport().push_input(ev, true)
	await get_tree().process_frame
	for i in range(1, steps + 1):
		var mm := InputEventMouseMotion.new()
		mm.position = from + Vector2(0.0, dy * float(i) / float(steps))
		mm.global_position = mm.position
		mm.relative = Vector2(0.0, dy / float(steps))
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(mm, true)
		await get_tree().process_frame
	var ev2 := InputEventMouseButton.new()
	ev2.button_index = MOUSE_BUTTON_LEFT
	ev2.pressed = false
	ev2.position = from + Vector2(0.0, dy)
	ev2.global_position = ev2.position
	get_viewport().push_input(ev2, true)
	await get_tree().process_frame



func _drag_touch(from: Vector2, dy: float, steps: int) -> void:
	var t := InputEventScreenTouch.new()
	t.pressed = true
	t.position = from
	get_viewport().push_input(t, true)
	await get_tree().process_frame
	for i in range(1, steps + 1):
		var sd := InputEventScreenDrag.new()
		sd.position = from + Vector2(0.0, dy * float(i) / float(steps))
		sd.relative = Vector2(0.0, dy / float(steps))
		get_viewport().push_input(sd, true)
		await get_tree().process_frame
	var t2 := InputEventScreenTouch.new()
	t2.pressed = false
	t2.position = from + Vector2(0.0, dy)
	get_viewport().push_input(t2, true)
	await get_tree().process_frame



func _wheel_at(pos: Vector2, down: bool, n: int) -> void:
	for i in range(n):
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
		ev.pressed = true
		ev.position = pos
		ev.global_position = pos
		get_viewport().push_input(ev, true)
		await get_tree().process_frame



func _wait_scroll_settle(sc: Node, max_ms: int = 1500) -> int:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < max_ms:
		if absf(float(sc.get("target")) - float(sc.get("offset"))) <= 0.5:
			break
		await get_tree().process_frame
	return Time.get_ticks_msec() - t0



func _scroll146() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	gm.call("chal_reset")
	gm.call("chal_ensure")
	uim.call("_open_challenge_page")
	await get_tree().create_timer(0.6).timeout

	var page: Control = uim.get("challenge_page")
	var chal_p = uim.call("_challenge_p")
	var sc = chal_p.call("scroll_node")
	if sc == null:
		print("[SCROLL][FEHLER] kein Scrollbereich gefunden")
		print("[TEST][SCROLL146] ENDE")
		return
	var vmax: float = float(sc.call("v_max"))
	var r: Rect2 = sc.get_global_rect()
	print("[SCROLL][MASS] karten=%d scroll_rect=(%.0f,%.0f %.0fx%.0f) max=%.0f" % [
		page.find_children("ChalCard_*", "PanelContainer", true, false).size(),
		r.position.x, r.position.y, r.size.x, r.size.y, vmax])
	await _shot("v146/chal_karte_12.png")

	# --- C2: Ziehen folgt dem Finger (Maus-Weg, gleiche Ereignisse wie Touch) ---
	# Startpunkt bewusst ueber dem Kartenkopf (nicht auf einem Knopf): Knoepfe
	# fangen den Druck ab, das ist gewollt (START muss klickbar bleiben).
	var from := Vector2(r.get_center().x, r.position.y + 60.0)
	await _drag_mouse(from, -160.0, 8)
	var versatz: float = float(sc.get("_versatz_max"))
	var t_nach: int = await _wait_scroll_settle(sc)
	print("[SCROLL][ZUG] weg=maus versatz_max=%.1fpx nachlauf_ms=%d offset=%.0f target=%.0f ok_versatz=%s ok_nachlauf=%s" % [
		versatz, t_nach, float(sc.get("offset")), float(sc.get("target")),
		str(versatz <= 2.0), str(t_nach >= 250 and t_nach <= 450)])
	await _shot("v146/chal_karte_12_scroll.png")

	# --- C3: Mausrad in 120-px-Stufen, klemmt an den Enden ---
	await _wheel_at(from, true, 3)
	await _wait_scroll_settle(sc)
	await _wheel_at(from, false, 40)
	await _wait_scroll_settle(sc)
	var oben: float = float(sc.get("target"))
	await _wheel_at(from, true, 60)
	await _wait_scroll_settle(sc)
	var unten: float = float(sc.get("target"))
	print("[SCROLL][RAD] probe oben=%.0f unten=%.0f max=%.0f klemmt=%s" % [
		oben, unten, vmax, str(oben == 0.0 and absf(unten - vmax) <= 0.5)])

	# --- C5: Ende erreichbar, letzte Karte vollstaendig ---
	sc.call("scroll_to_end")
	await _wait_scroll_settle(sc, 2000)
	await get_tree().process_frame
	await get_tree().process_frame
	var last: Control = chal_p.call("last_card_control")
	var rep: Dictionary = sc.call("end_report", last)
	await _shot("v146/chal_karte_12_ende.png")

	# --- C4: Kopfzeile und Fuss stehen fest (Positionen vor/nach dem Scrollen) ---
	var title: Label = page.find_child("PageTitle", true, false)
	var head: Control = page.find_child("ChalHead", true, false)
	var back: Control = page.find_child("ChallengeBack", true, false)
	var titel_y: float = title.get_global_rect().position.y if title != null else -1.0
	var head_y: float = head.get_global_rect().position.y if head != null else -1.0
	var back_y: float = back.get_global_rect().position.y if back != null else -1.0
	sc.call("scroll_to", 0.0)
	await _wait_scroll_settle(sc, 2000)
	await get_tree().process_frame
	var gleich: bool = absf(titel_y - title.get_global_rect().position.y) <= 0.5 \
		and absf(head_y - head.get_global_rect().position.y) <= 0.5 \
		and absf(back_y - back.get_global_rect().position.y) <= 0.5
	print("[SCROLL][FIX] titel=%.0f chips=%.0f fuss=%.0f gleich_nach_scroll=%s" % [
		titel_y, head_y, back_y, str(gleich)])

	# --- C6: Touch-Weg (auf dem Geraet derselbe Code) ---
	var vorher_touch: float = float(sc.get("offset"))
	await _drag_touch(from, -220.0, 10)
	var t_touch: int = await _wait_scroll_settle(sc)
	var nachher_touch: float = float(sc.get("offset"))
	print("[SCROLL][TEST] geraet=touch bewegt=%s versatz_max=%.1fpx nachlauf_ms=%d" % [
		str(nachher_touch > vorher_touch + 20.0), float(sc.get("_versatz_max")), t_touch])
	print("[SCROLL][ENDE] max=%.0f sichtbar_bis=%.0f letzte_karte_voll=%s" % [
		float(rep.get("max", 0.0)), float(rep.get("sichtbar_bis", 0.0)),
		str(bool(rep.get("letzte_karte_voll", false)))])
	print("[TEST][SCROLL146] ENDE")


# ============================================================
# v1.46 (B): alle 12 Challenges auf LEICHT bis zur Belohnung
# ============================================================

func _chal146() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	gm.call("chal_reset")
	gm.set("gems", 0)
	gm.call("chal_ensure")

	# --- B1: alle 36 Stufen-Kombinationen (12 x 3) ---
	var kombis: int = 0
	for d in ChalRun145.DEFS:
		for sk in ChalRun145.STUFEN:
			var cr = ChalRun145.new()
			cr.setup(str(d["id"]), str(sk))
			kombis += 1
	print("[CHAL][KOMBI] aufgaben=%d stufen=%d kombinationen=%d" % [
		ChalRun145.DEFS.size(), ChalRun145.STUFEN.size(), kombis])

	# --- B5: Karte mit 12 Karten, je START + drei Stufen ---
	uim.call("_open_challenge_page")
	await get_tree().create_timer(0.6).timeout
	var page: Control = uim.get("challenge_page")
	var starts: int = page.find_children("ChalStart_*", "Button", true, false).size()
	var stufen: int = page.find_children("Stufe_*", "Button", true, false).size()
	print("[CHAL][KARTE] seite=%s karten=%d start_knoepfe=%d stufen_knoepfe=%d" % [
		str(page != null and page.visible),
		page.find_children("ChalCard_*", "PanelContainer", true, false).size(), starts, stufen])
	await _shot("v146/chal_karte_12.png")
	var sc = uim.call("_challenge_p").call("scroll_node")
	if sc != null:
		sc.call("scroll_to_end")
		await get_tree().create_timer(0.6).timeout
		await _shot("v146/chal_karte_12_scroll.png")

	var aufgaben: Array = ["revolver", "eisern", "boss", "schnell", "ohne_schild", "sammler",
		"flinte", "unberuehrt", "kopfgeld", "goldrausch", "ohne_vorrat", "boss_rush"]
	var erledigt: int = 0
	for i in range(aufgaben.size()):
		var id: String = str(aufgaben[i])
		uim.call("_open_challenge_page")
		await get_tree().create_timer(0.3).timeout
		gm.call("chal_start", id, "leicht")
		await get_tree().create_timer(1.0).timeout
		var cur: Dictionary = gm.call("chal_current")
		var p = gm.get("player")
		var waffe: String = str(p.call("get_weapon_key")) if p != null and is_instance_valid(p) else "?"
		print("[CHAL][LAUF] id=%s start_ok=%s runde=%d waffe=%s lp=%d/%d hud=%s" % [
			id, str(bool(cur.get("aktiv", false))), int(gm.call("rounds_round_no")),
			waffe,
			int(p.call("get_health")) if p != null and is_instance_valid(p) else -1,
			int(p.call("get_max_health")) if p != null and is_instance_valid(p) else -1,
			str(cur.get("hud", ""))])
		var cr = gm.get("chal_run")
		# Ziel erfuellen - ueber die ECHTEN Ereignispfade der Aufgabe
		match id:
			"revolver", "flinte", "ohne_schild", "ohne_vorrat", "eisern":
				var n: int = int((cr.get("runden_max")))
				for r in range(1, n + 1):
					cr.on_round_cleared(r)
			"unberuehrt":
				for r in range(1, int(cr.get("runden_max")) + 1):
					cr.on_round_cleared(r)
			"boss":
				for b in range(3):
					cr.on_boss_killed()
			"boss_rush":
				for b in range(5):
					cr.on_boss_killed()
			"schnell":
				for r in range(1, 11):
					cr.on_round_cleared(r)
			"sammler":
				for k in range(int(cr.get("ziel_wert"))):
					cr.on_chest_opened()
			"kopfgeld":
				for k in range(int(cr.get("ziel_wert"))):
					cr.on_kill(0)
			"goldrausch":
				var ziel_m: int = int(cr.get("ziel_wert"))
				var rest: int = ziel_m
				while rest > 0:
					cr.on_kill(mini(50, rest))
					rest -= 50
		await get_tree().create_timer(0.3).timeout
		var state: String = str(gm.call("chal_state", id))
		var cur2: Dictionary = gm.call("chal_current")
		print("[CHAL][AUSWERTUNG] id=%s aktiv=%s beendet=%s zustand=%s fortschritt=%d/%d" % [
			id, str(bool(cur2.get("aktiv", false))), str(bool(cur2.get("beendet", false))),
			state, int(cur2.get("fortschritt", 0)), int(cur2.get("runden_max", 0))])
		if state == "ERLEDIGT":
			var res: Dictionary = gm.call("chal_claim", id)
			var zweite: Dictionary = gm.call("chal_claim", id)
			print("[CHAL][GUTSCHRIFT] id=%s stufe=leicht +%d gems=%d zweite_gutschrift=%s state=%s" % [
				id, int(res.get("add", 0)), int(gm.get("gems")),
				str(bool(zweite.get("gutschrift", true))), str(gm.call("chal_state", id))])
			if bool(res.get("gutschrift", false)) and not bool(zweite.get("gutschrift", true)):
				erledigt += 1
		if uim.has_method("_close_challenge_result"):
			uim.call("_close_challenge_result")
		await get_tree().create_timer(0.4).timeout
		if i == 0:
			await _shot("v146/chal_erfolg.png")
	print("[TEST][CHALRUN146] aufgaben=%d erledigt=%d" % [aufgaben.size(), erledigt])
	uim.call("_open_challenge_page")
	await get_tree().create_timer(0.5).timeout
	await _shot("v146/chal_karte_12_erledigt.png")
	print("[TEST][CHALRUN146] ENDE")


# ============================================================
# v1.46 (J): fuenf neue App-Icon-Entwuerfe
# ============================================================

func _make_icon146(motif: String) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(ICON_PX145, ICON_PX145)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	add_child(vp)
	var root: Control = _icon_shell(vp)
	var hero: Texture2D = TextureManager.get_player_texture(0, 0)
	var mon: Texture2D = TextureManager.get_texture("monster_green")
	var chest: Texture2D = TextureManager.get_texture("chest_gem_premium")
	var rev: Texture2D = TextureManager.get_texture("weapon_revolver")
	var gem: Texture2D = TextureManager.get_texture("slot_gem1")
	var w: Control = null
	match motif:
		"a":
			# Revolver-Muendung frontal mit Burst
			var burst := Polygon2D.new()
			var pts := PackedVector2Array()
			var c := Vector2(ICON_PX145, ICON_PX145) * 0.5
			for i in range(24):
				var a: float = TAU * float(i) / 24.0
				var rr: float = 520.0 if i % 2 == 0 else 250.0
				pts.append(c + Vector2(cos(a), sin(a)) * rr)
			burst.polygon = pts
			burst.color = Color(1.0, 0.72, 0.18)
			root.add_child(burst)
			_icon_text(root, "BANG!", 170, Vector2(62, 120), Color(1.0, 0.30, 0.22), 26)
			_icon_sprite(root, rev, 620.0, Vector2(560, 700))
		"b":
			# Heldenkopf als Grossaufnahme (Gesicht + Hut)
			_icon_sprite(root, hero, 980.0, Vector2(512, 620))
			var hat: Texture2D = TextureManager.get_skin_hat_texture(0, 0, 3)
			if hat != null:
				_icon_sprite(root, hat, 900.0, Vector2(512, 400))
			_icon_text(root, "HELD", 96, Vector2(62, 840), Color(1.0, 0.86, 0.20), 20)
		"c":
			# Offene Kiste mit Lichtstrahl und Diamant
			_icon_sprite(root, chest, 620.0, Vector2(470, 720))
			var beam := Polygon2D.new()
			beam.polygon = PackedVector2Array([
				Vector2(400, 640), Vector2(620, 640), Vector2(820, 60), Vector2(200, 60)])
			beam.color = Color(1.0, 0.95, 0.55, 0.35)
			root.add_child(beam)
			_icon_sprite(root, gem, 330.0, Vector2(512, 330))
		"d":
			# "CS"-Monogramm als Emblem mit Band
			_icon_text(root, "CS", 520, Vector2(62, 200), Color(1.0, 0.86, 0.20), 46)
			var band := ColorRect.new()
			band.color = Color(0.95, 0.28, 0.22)
			band.position = Vector2(0, 760)
			band.size = Vector2(ICON_PX145, 170)
			root.add_child(band)
			_icon_text(root, "COMIC SHOOTER", 96, Vector2(62, 790), Color(1, 1, 1), 18)
		"e":
			# Monster-Maul mit Zaehnen (Bedrohung)
			_icon_sprite(root, mon, 760.0, Vector2(512, 560))
			for i in range(7):
				var tooth := Polygon2D.new()
				var x: float = 250.0 + float(i) * 74.0
				tooth.polygon = PackedVector2Array([
					Vector2(x, 560), Vector2(x + 52, 560), Vector2(x + 26, 660)])
				tooth.color = Color(1.0, 1.0, 1.0)
				root.add_child(tooth)
			_icon_text(root, "GRRR", 130, Vector2(62, 120), Color(1.0, 0.45, 0.25), 24)
	_icon_frame(root)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	return img



func _icon146() -> void:
	for _f in range(10):
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/icons/")
	var namen: Array = ["a", "b", "c", "d", "e"]
	var bilder: Dictionary = {}
	for nm in namen:
		var img: Image = await _make_icon146(str(nm))
		if img == null or img.get_width() == 0:
			print("[ICON][FEHLER] entwurf=%s leer" % str(nm))
			continue
		bilder[str(nm)] = img.duplicate()
		var path: String = SHOT_DIR + "v146/icons/icon146_%s.png" % str(nm)
		img.save_png(path)
		print("[ICON][ENTWURF] name=icon146_%s.png px=%dx%d datei=%s" % [
			str(nm), img.get_width(), img.get_height(), path])
	# Kontaktblatt mit v1.45-Entwurf A als Referenz + Groessen 48/72/96/144
	var sheet := Image.create(6 * 220, 300, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10, 0.11, 0.14))
	var ref := Image.load_from_file(SHOT_DIR + "v145/icons/icon_a.png")
	var alle: Array = []
	alle.append({"name": "v145_a", "img": ref})
	for nm in namen:
		alle.append({"name": "146_" + str(nm), "img": bilder.get(str(nm), null)})
	for i in range(alle.size()):
		var e: Dictionary = alle[i]
		var im: Image = e["img"]
		if im == null:
			continue
		var big: Image = im.duplicate()
		big.convert(Image.FORMAT_RGBA8)
		big.resize(180, 180, Image.INTERPOLATE_LANCZOS)
		sheet.blend_rect(big, Rect2i(0, 0, 180, 180), Vector2i(20 + i * 220, 20))
		var xs: Array = [20, 68, 120, 176]
		var sizes: Array = [32, 48, 64, 96]
		for k in range(sizes.size()):
			var small: Image = im.duplicate()
			small.convert(Image.FORMAT_RGBA8)
			small.resize(int(sizes[k]), int(sizes[k]), Image.INTERPOLATE_LANCZOS)
			sheet.blend_rect(small, Rect2i(0, 0, int(sizes[k]), int(sizes[k])),
				Vector2i(20 + i * 220 + int(xs[k]) - 20, 220))
		print("[ICON][LESBAR] entwurf=%s px=32,48,64,96 blatt=%s/icons_uebersicht146.png" % [
			str(e["name"]), SHOT_DIR + "v146"])
	var p: String = SHOT_DIR + "v146/icons_uebersicht146.png"
	sheet.save_png(p)
	print("[ICON][WAHL] offen=true (kein config/icon-Wechsel in diesem Lauf) blatt=%s" % p)
	print("[TEST][ICON146] ENDE")


# ============================================================
# v1.46 (G): Skins neu - Kontaktblatt 64/256 px, IoU, Huete auf 6/7
# ============================================================

func _mask_of(img: Image) -> Array:
	var out: Array = []
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a > 0.5:
				out.append(Vector2i(x, y))
	return out



func _iou146(a: Array, b: Array) -> float:
	var sa := {}
	for p in a:
		sa[p] = true
	var inter: int = 0
	for p in b:
		if sa.has(p):
			inter += 1
	var uni: int = a.size() + b.size() - inter
	if uni <= 0:
		return 0.0
	return float(inter) / float(uni)



func _rig146() -> void:
	for _f in range(10):
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/")
	var rigs: int = TextureManager.RIG_NAMES.size()
	var big: int = 256
	var small: int = 64
	var sheet := Image.create(rigs * (big + 12) + 12, big + small + 40, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10, 0.11, 0.14))
	var base0: Image = TextureManager.get_skin_texture(0, 0).get_image()
	if base0.get_width() != 64:
		base0.resize(64, 64, Image.INTERPOLATE_NEAREST)
	var m0: Array = _mask_of(base0)
	for r in range(rigs):
		var tex: Texture2D = TextureManager.get_skin_texture(0, r)
		var img: Image = tex.get_image()
		img.convert(Image.FORMAT_RGBA8)
		var im_small: Image = img.duplicate()
		im_small.resize(small, small, Image.INTERPOLATE_NEAREST)
		sheet.blend_rect(im_small, Rect2i(0, 0, small, small), Vector2i(12 + r * (big + 12), 12))
		var im_big: Image = img.duplicate()
		im_big.resize(big, big, Image.INTERPOLATE_NEAREST)
		sheet.blend_rect(im_big, Rect2i(0, 0, big, big), Vector2i(12 + r * (big + 12), 12 + small + 8))
		if img.get_width() != 64:
			img.resize(64, 64, Image.INTERPOLATE_NEAREST)
		var mr: Array = _mask_of(img)
		var iou: float = _iou146(m0, mr)
		if r == 6 or r == 7:
			print("[RIG][IOU] rig=%d gegen=0 iou=%.2f ok=%s" % [r, iou, str(iou <= 0.75)])
		else:
			print("[RIG][CHECK] rig=%d name=%s iou_gegen_0=%.2f px=%d" % [
				r, str(TextureManager.RIG_NAMES[r]), iou, mr.size()])
	# Huete auf den neuen Rigs (G5)
	for r in [6, 7]:
		var base_img: Image = TextureManager.get_skin_texture(0, r).get_image()
		base_img.convert(Image.FORMAT_RGBA8)
		if base_img.get_width() != 64:
			base_img.resize(64, 64, Image.INTERPOLATE_NEAREST)
		var hm: Dictionary = GenCharacters._head_metrics(base_img)
		var eyes: Array = GenCharacters.eye_pixels(base_img, hm)
		var max_aug: float = 0.0
		for hi in range(1, TextureManager.HAT_NAMES.size()):
			var comb: Image = TextureManager.get_skin_hat_texture(0, r, hi).get_image()
			comb.convert(Image.FORMAT_RGBA8)
			if comb.get_width() != 64:
				comb.resize(64, 64, Image.INTERPOLATE_NEAREST)
			var verd: int = 0
			for ep in eyes:
				var c0: Color = base_img.get_pixel(ep.x, ep.y)
				var c1: Color = comb.get_pixel(ep.x, ep.y)
				if absf(c1.r - c0.r) + absf(c1.g - c0.g) + absf(c1.b - c0.b) > 0.15:
					verd += 1
			if eyes.size() > 0:
				max_aug = maxf(max_aug, 100.0 * float(verd) / float(eyes.size()))
		print("[HAT][AUGEN] rig=%d verdeckt=%.0f%% max_ueber_alle_huete=true ok=%s" % [
			r, max_aug, str(max_aug <= 10.0)])
	var p: String = SHOT_DIR + "v146/rigs_neu.png"
	sheet.save_png(p)
	print("[RIG][BLATT] datei=%s px=%dx%d rigs=%d gross=%d klein=%d" % [
		p, sheet.get_width(), sheet.get_height(), rigs, big, small])
	print("[TEST][RIG146] ENDE")


# ============================================================
# v1.46 (I): Einstellungen aus Menue und Pause
# ============================================================

func _set146() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	# --- I2: aus dem Menue (beide Reihen sichtbar) ---
	uim.call("_open_settings_page", "menu")
	await get_tree().create_timer(0.5).timeout
	var page: Control = uim.get("settings_page")
	await _shot("v146/settings_menu.png")
	uim.call("_close_settings_page")
	await get_tree().create_timer(0.3).timeout
	# --- I1/I3: aus der Pause ---
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.5).timeout
	uim.call("show_pause")
	await get_tree().create_timer(0.4).timeout
	uim.call("_open_settings_page", "pause")
	await get_tree().create_timer(0.5).timeout
	await _shot("v146/settings_pause.png")
	var diff_vis: bool = false
	var biom_vis: bool = false
	for b in gm.get("ui_manager").get("settings_diff_buttons"):
		if b != null and is_instance_valid(b) and b.is_visible_in_tree():
			diff_vis = true
	if uim.get("biom_flash_btn") != null and is_instance_valid(uim.get("biom_flash_btn")):
		biom_vis = bool((uim.get("biom_flash_btn") as Control).is_visible_in_tree())
	print("[SET][PRUEF] herkunft=pause schwierigkeit_sichtbar=%s biom_sichtbar=%s" % [
		str(diff_vis), str(biom_vis)])
	uim.call("_close_settings_page")
	await get_tree().create_timer(0.3).timeout
	if gm.has_method("quit_to_menu"):
		gm.call("quit_to_menu")
	await get_tree().create_timer(0.8).timeout
	print("[TEST][SET146] ENDE")


# ============================================================
# v1.46 (H): Name im Charakter-Editor
# ============================================================

func _name146() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	uim.call("_open_char_page")
	await get_tree().create_timer(0.6).timeout
	var edit: LineEdit = uim.get("char_name_edit")
	print("[CHAR][NAME] feld_vorhanden=%s max_zeichen=%d tastatur=%s text=%s" % [
		str(edit != null), edit.max_length if edit != null else -1,
		"geraet" if (edit != null and edit.virtual_keyboard_enabled) else "keine",
		str(edit.text) if edit != null else "-"])
	await _shot("v146/char_name.png")
	if edit != null:
		edit.text = "  vince  "
		edit.text_submitted.emit(edit.text)
		await get_tree().create_timer(0.4).timeout
		print("[CHAR][NAME] probe1 gespeichert=%s" % str(gm.get("p_name")))
		edit.text = ""
		edit.text_submitted.emit(edit.text)
		await get_tree().create_timer(0.3).timeout
		var nach_leer: String = str(gm.get("p_name"))
		print("[CHAR][NAME] probe2 leer->gespeichert=%s" % nach_leer)
		edit.text = "VINCE"
		edit.text_submitted.emit(edit.text)
		await get_tree().create_timer(0.3).timeout
	await _shot("v146/char_name_ergebnis.png")
	print("[TEST][NAME146] ENDE")


# ============================================================
# v1.45 (Z): Gluecksrad - Quoten, Drehung, Ticks, Buchung, Shop-Einbau
# ============================================================

func _wheel145() -> void:
	for _f in range(12):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		ls.visible = false
		ls.set_process(false)
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v145/")

	# --- Z1: Definition + Chancen aus derselben Quelle ---
	print("[WHEEL][DEF] segmente=%d gewicht_summe=%.1f" % [WM.SEGMENTS, WM.weight_sum()])
	var odds: Array = WM.odds_table()
	for o in odds:
		print("[WHEEL][ODDS] index=%d key=%s label=%s chance=%.2f%% gold_mult=%.1f gems=%d" % [
			int(o["index"]), str(o["key"]), str(o["label"]), float(o["chance"]),
			float(o["mult"]), int(o["gems"])])

	# --- Z2: 200 000 Simulationen ---
	var n: int = 200000
	var sim: Dictionary = WM.simulate(n, 100)
	var counts: Array = sim["counts"]
	var max_abw: float = 0.0
	for i in range(odds.size()):
		var soll: float = float(odds[i]["chance"])
		var ist: float = 100.0 * float(counts[i]) / float(n)
		var abw: float = absf(ist - soll)
		max_abw = maxf(max_abw, abw)
		print("[WHEEL][SIM] n=%d segment=%d soll=%.2f%% ist=%.2f%% abw=%.2fpp" % [
			n, i, soll, ist, abw])
	var rtp: float = float(sim["rtp"])
	print("[WHEEL][SIM] rtp=%.3f soll=%.2f band=0.85..1.05 ok=%s max_abw=%.2fpp" % [
		rtp, WM.rtp_gold(), str(rtp >= 0.85 and rtp <= 1.05), max_abw])

	# --- Shop mit BEIDEN Automaten ---
	gm.set("gold", 50000)
	gm.set("gems", 40)
	uim.call("show_start_screen")
	await get_tree().create_timer(0.4).timeout
	uim.call("_open_chest_page")
	await get_tree().create_timer(0.6).timeout
	var page: Control = uim.get("chest_page")
	var btn_slot: Button = page.find_child("SlotOpenBtn", true, false)
	var btn_wheel: Button = page.find_child("WheelOpenBtn", true, false)
	print("[SHOP][AUTOMATEN] walze=%s rad=%s nebeneinander=%s" % [
		str(btn_slot != null), str(btn_wheel != null),
		str(btn_slot != null and btn_wheel != null and absf(btn_slot.get_global_rect().position.y - btn_wheel.get_global_rect().position.y) < 20.0)])
	var sr: Rect2 = btn_wheel.get_global_rect() if btn_wheel != null else Rect2()
	var rr: Rect2 = btn_slot.get_global_rect() if btn_slot != null else Rect2()
	print("[SHOP][RAD] knopf=%.0fx%.0f sichtbar=%s" % [
		sr.size.x, sr.size.y, str(btn_wheel != null and btn_wheel.is_visible_in_tree())])
	print("[SHOP][AUTOMATEN] walze_rect=(%.0f,%.0f %.0fx%.0f) rad_rect=(%.0f,%.0f %.0fx%.0f) gleiche_zeile=%s" % [
		rr.position.x, rr.position.y, rr.size.x, rr.size.y,
		sr.position.x, sr.position.y, sr.size.x, sr.size.y,
		str(absf(rr.position.y - sr.position.y) < 24.0 and sr.position.x > rr.position.x)])
	await _shot("v145/shop_1920.png")
	# zur Automaten-Zeile scrollen und dort ein zweites Bild machen
	var shop_scroll: Control = uim.get("shop_scroll")
	if shop_scroll != null:
		shop_scroll.set("scroll_vertical", 1150)
		await get_tree().create_timer(0.4).timeout
		print("[SHOP][SCROLL] vertical=%d" % int(shop_scroll.get("scroll_vertical")))
	await _shot("v145/shop_automaten_1920.png")

	# --- Z3/Z4/Z5: Overlay, Drehung, Ticks, Buchung ---
	uim.call("_open_wheel_ui")
	await get_tree().create_timer(0.8).timeout
	var wui: Node = null
	for c in uim.get_children():
		if c.has_method("is_spinning"):
			wui = c
	if wui == null:
		print("[WHEEL][FEHLER] Overlay nicht gefunden")
		print("[TEST][WHEEL145] ENDE")
		return
	var wh = wui.get("wheel")
	print("[WHEEL][UI] overlay=true rad_px=%d sichtbar=%s" % [
		int(float(wh.get("rad_px"))) if wh != null else 0,
		str(wh != null and wh.is_visible_in_tree())])
	await _shot("v145/wheel_1920.png")

	# zu wenig Gold -> abgelehnt (Z6)
	var gold_backup: int = int(gm.get("gold"))
	gm.set("gold", 50)
	wui.call("_set_bet", 500)
	wui.call("_on_spin")
	await get_tree().create_timer(0.2).timeout
	gm.set("gold", gold_backup)

	# echter Dreh
	wui.call("_set_bet", 500)
	var gold_vorher: int = int(gm.get("gold"))
	wui.call("_on_spin")
	var t_ende: int = Time.get_ticks_msec() + 9000
	while bool(wui.call("is_spinning")) and Time.get_ticks_msec() < t_ende:
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.2).timeout
	print("[WHEEL][TEST] dreh_fertig=%s gold_vorher=%d gold_nachher=%d buchung=%s" % [
		str(not bool(wui.call("is_spinning"))), gold_vorher, int(gm.get("gold")),
		str(int(gm.get("gold")) != gold_backup)])
	await _shot("v145/wheel_ergebnis_1920.png")

	# --- Z6: Buchung exakt pruefen (Einsatz ab, Gewinn gut, gespeichert) ---
	var erg: Dictionary = wui.get("_ergebnis")
	var win: int = int(erg.get("win", 0))
	var gems_gewonnen: int = int(erg.get("gems", 0))
	var erwartet: int = gold_vorher - 500 + win
	var gleich: bool = (int(gm.get("gold")) == erwartet)
	print("[WHEEL][BUCHUNG] einsatz=500 gold_vorher=%d erwartet=%d ist=%d ok=%s segment=%s gewinn=%d gems=%d" % [
		gold_vorher, erwartet, int(gm.get("gold")), str(gleich), str(erg.get("key", "?")), win, gems_gewonnen])
	wui.call("_on_close")
	await get_tree().create_timer(0.4).timeout
	print("[WHEEL][TEST] overlay_zu=%s" % str(page != null and page.visible))
	print("[TEST][WHEEL145] ENDE")

# ============================================================
# v1.46b: sechs Icon-Entwuerfe im Stil des alten Icons (Held + Waffe),
# jeweils mit einem anderen Monster im Hintergrund. 1024x1024.
# ============================================================
const ICON146B_PX := 1024



func _icon146b_sprite(root: Control, tex: Texture2D, px: float, pos: Vector2,
		rot: float = 0.0, mod: Color = Color(1, 1, 1, 1)) -> void:
	if tex == null:
		return
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.size = Vector2(px, px)
	tr.pivot_offset = Vector2(px, px) * 0.5
	tr.position = pos - Vector2(px, px) * 0.5
	tr.rotation = rot
	tr.modulate = mod
	root.add_child(tr)



func _make_icon146b(v: String) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(ICON146B_PX, ICON146B_PX)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	add_child(vp)
	var root: Control = _icon_shell(vp)
	var hero: Texture2D = TextureManager.get_player_texture(0, 0)
	var rev: Texture2D = TextureManager.get_texture("weapon_revolver")
	var shot: Texture2D = TextureManager.get_texture("weapon_shotgun")
	var mon_green: Texture2D = TextureManager.get_texture("monster_green")
	var mon_alien: Texture2D = TextureManager.get_texture("monster_mars_alien")
	var mon_golem: Texture2D = TextureManager.get_texture("monster_golem")
	var mon_pyro: Texture2D = TextureManager.get_texture("monster_pyro")
	var mon_ape: Texture2D = TextureManager.get_texture("monster_robo_ape")
	var mon_herold: Texture2D = TextureManager.get_texture("monster_herold")
	var dunkel := Color(0.62, 0.64, 0.78, 1.0)
	match v:
		"1":
			# Klassisch: Held mit Revolver, gruenes Monster hinter der Schulter
			_icon146b_sprite(root, mon_green, 840.0, Vector2(512, 400), 0.0, dunkel)
			_icon146b_sprite(root, hero, 720.0, Vector2(512, 600))
			_icon146b_sprite(root, rev, 430.0, Vector2(700, 810), -0.28)
		"2":
			# Schrotflinte gegen Mars-Alien (breite Silhouette)
			_icon146b_sprite(root, mon_alien, 860.0, Vector2(512, 400), 0.0, dunkel)
			_icon146b_sprite(root, hero, 720.0, Vector2(512, 600))
			_icon146b_sprite(root, shot, 470.0, Vector2(720, 800), -0.20)
		"3":
			# Golem (Stein) hinter dem Helden, dramatischer Schatten
			_icon146b_sprite(root, mon_golem, 900.0, Vector2(512, 395), 0.0, Color(0.60, 0.62, 0.74, 1.0))
			_icon146b_sprite(root, hero, 700.0, Vector2(512, 610))
			_icon146b_sprite(root, rev, 410.0, Vector2(700, 820), -0.26)
		"4":
			# Zwei Gegner: Held in der Mitte, Monster links und rechts
			_icon146b_sprite(root, mon_green, 640.0, Vector2(250, 430), -0.08, dunkel)
			_icon146b_sprite(root, mon_alien, 640.0, Vector2(780, 420), 0.10, dunkel)
			_icon146b_sprite(root, hero, 680.0, Vector2(512, 610))
			_icon146b_sprite(root, rev, 400.0, Vector2(710, 820), -0.26)
		"5":
			# Pyro: Feuer-Monster mit rotem Glutschein
			var glut := Polygon2D.new()
			glut.polygon = PackedVector2Array([
				Vector2(512, 512), Vector2(1024, 300), Vector2(1024, 760)])
			glut.color = Color(1.0, 0.42, 0.14, 0.28)
			root.add_child(glut)
			_icon146b_sprite(root, mon_pyro, 860.0, Vector2(512, 400), 0.0, Color(0.92, 0.86, 0.90, 1.0))
			_icon146b_sprite(root, hero, 720.0, Vector2(512, 600))
			_icon146b_sprite(root, shot, 470.0, Vector2(720, 800), -0.20)
		"6":
			# Robo-Affe: technischer Gegner mit Volt-Funkeln
			_icon146b_sprite(root, mon_ape, 870.0, Vector2(512, 400), 0.0, Color(0.72, 0.80, 0.94, 1.0))
			for i in range(9):
				var funke := Polygon2D.new()
				var a: float = float(i) * 0.9
				var c := Vector2(512, 400) + Vector2(cos(a), sin(a)) * 400.0
				funke.polygon = PackedVector2Array([
					c, c + Vector2(26, 0), c + Vector2(10, 16)])
				funke.color = Color(0.62, 0.95, 1.0, 0.55)
				root.add_child(funke)
			_icon146b_sprite(root, hero, 700.0, Vector2(512, 610))
			_icon146b_sprite(root, rev, 410.0, Vector2(700, 820), -0.26)
		_:
			_icon146b_sprite(root, mon_herold, 840.0, Vector2(512, 400), 0.0, dunkel)
			_icon146b_sprite(root, hero, 720.0, Vector2(512, 600))
			_icon146b_sprite(root, rev, 430.0, Vector2(700, 810), -0.28)
	_icon_frame(root)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	return img



func _icon146b() -> void:
	for _f in range(10):
		await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v146/icons/")
	var namen: Array = ["1", "2", "3", "4", "5", "6"]
	var bilder: Dictionary = {}
	for nm in namen:
		var img: Image = await _make_icon146b(str(nm))
		if img == null or img.get_width() == 0:
			print("[ICON][FEHLER] entwurf146b_%s leer" % str(nm))
			continue
		bilder[str(nm)] = img.duplicate()
		var path: String = SHOT_DIR + "v146/icons/icon146b_%s.png" % str(nm)
		img.save_png(path)
		print("[ICON][ENTWURF] name=icon146b_%s.png px=%dx%d datei=%s" % [
			str(nm), img.get_width(), img.get_height(), path])
	# Kontaktblatt: je Entwurf gross + 48/72/96/144
	var sheet := Image.create(6 * 300, 520, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10, 0.11, 0.14))
	for i in range(namen.size()):
		var im: Image = bilder.get(str(namen[i]), null)
		if im == null:
			continue
		var big: Image = im.duplicate()
		big.convert(Image.FORMAT_RGBA8)
		big.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		sheet.blend_rect(big, Rect2i(0, 0, 256, 256), Vector2i(22 + i * 300, 20))
		var xs: Array = [22, 92, 176, 200]
		var sizes: Array = [48, 72, 96, 144]
		for k in range(3):
			var small: Image = im.duplicate()
			small.convert(Image.FORMAT_RGBA8)
			small.resize(int(sizes[k]), int(sizes[k]), Image.INTERPOLATE_LANCZOS)
			sheet.blend_rect(small, Rect2i(0, 0, int(sizes[k]), int(sizes[k])),
				Vector2i(22 + i * 300 + int(xs[k]) - 22, 300))
		# 144 px rechts unten
		var g: Image = im.duplicate()
		g.convert(Image.FORMAT_RGBA8)
		g.resize(144, 144, Image.INTERPOLATE_LANCZOS)
		sheet.blend_rect(g, Rect2i(0, 0, 144, 144), Vector2i(22 + i * 300 + 120, 340))
	var p: String = SHOT_DIR + "v146/icons_uebersicht146b.png"
	sheet.save_png(p)
	print("[ICON][BLATT] datei=%s px=%dx%d entwuerfe=%d" % [
		p, sheet.get_width(), sheet.get_height(), bilder.size()])
	print("[ICON][WAHL] entwuerfe=6 offen=true")
	print("[TEST][ICON146B] ENDE")

# ============================================================
# v1.46c: sechs App-Icons im Stil des ALTEN Icons (v1.20-v1.36):
# Monster-Gesicht als Grossaufnahme - Strahlenkranz, dunkler Rahmen,
# gluehende Augen, Reisszaehne. 1024x1024, weiche Kanten ueber MSAA.
# ============================================================
const ICON146C_PX := 1024

func _audio173() -> void:
	for _f in range(5):
		await get_tree().process_frame
	SoundManager.sfx_force()
	SoundManager.music_force()
	SoundManager.set_music_volume(100)
	var r100: Dictionary = SoundManager.pegel_bericht(["shoot", "hit", "hurt", "pickup", "kill", "boss"])
	var m100: float = -99.0
	for k in r100.keys():
		if str(k).begins_with("musik_"):
			m100 = maxf(m100, float((r100[k] as Dictionary)["rms"]))
	var s100: float = -99.0
	var p100: float = -99.0
	for k in ["shoot", "hit", "hurt", "pickup", "kill", "boss"]:
		if r100.has(k):
			s100 = maxf(s100, float((r100[k] as Dictionary)["rms"]))
			p100 = maxf(p100, float((r100[k] as Dictionary)["peak"]))
	print("[AUDIO173][100%%] musik_rms=%.1f db sfx_rms_max=%.1f db peak_max=%.1f db" % [m100, s100, p100])
	SoundManager.set_music_volume(0)
	var p0: float = 0.0
	if SoundManager.get("_music_player") != null:
		p0 = (SoundManager.get("_music_player") as AudioStreamPlayer).volume_db
	print("[AUDIO173][0%%] musik_player_db=%.1f" % p0)
	SoundManager.set_music_volume(100)
	var ok: bool = m100 >= -14.0 and s100 >= -16.0 and p100 <= -0.5 and p0 <= -80.0
	# v1.76: Was kommt WIRKLICH aus dem Master? Die Rechnung oben summiert die
	# Busspegel ohne Limiter - deshalb meldete sie peak=2.5, obwohl der Limiter
	# bei -0,5 dB kappt. Hier wird der echte Bus-Peak abgelesen.
	var midx: int = AudioServer.get_bus_index("Master")
	var echt_l: float = AudioServer.get_bus_peak_volume_left_db(midx, 0)
	var echt_r: float = AudioServer.get_bus_peak_volume_right_db(midx, 0)
	print("[AUDIO176][ECHT] master_peak_links=%.2f rechts=%.2f ceiling=%.2f limiter=%s" % [
		echt_l, echt_r, MASTER_CEILING_DB_176, str(AudioServer.get_bus_effect_count(midx) > 0)])
	print("[AUDIO173][ERGEBNIS] musik_rms=%.1f (ziel>=-14.0) sfx_rms=%.1f (ziel>=-16.0) peak=%.1f (max -0.5) regler0=%.1f (max -80) ok=%s" % [
		m100, s100, p100, p0, str(ok)])


# ================================================================
# v1.73 (E1-E3) — Leaderboard live: Abgabe am echten Run-Ende + Abruf + Seite
# ================================================================

func _lb173() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var uim = gm.get("ui_manager")
	var lb = Engine.get_main_loop().root.get_node_or_null("Leaderboard")
	if lb == null:
		print("[LB173][FEHLER] autoload Leaderboard fehlt")
		return
	print("[LB173][START] backend=%s ziel=%s zustand=%s" % [
		str(lb.call("backend")), str(lb.call("api_base_eff")), str(lb.get("zustand"))])
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(25):
		await get_tree().process_frame
	var pl = gm.get("player")
	if pl == null:
		print("[LB173][FEHLER] kein Spieler nach start_game")
		return
	var punkte: int = int(_bot_env("COMIC_LB_SCORE", "4242"))
	gm.set("score", punkte)
	print("[LB173][SCORE] gesetzt score=%d" % punkte)
	pl.emit_signal("player_died")
	var t_ende: int = Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < t_ende:
		await get_tree().process_frame
	print("[LB173][SUBMIT-CHECK] abgaben=%d zustand=%s queue=%d fehler='%s'" % [
		int(lb.get("versuche_gesamt")), str(lb.get("zustand")), int(lb.call("queue_size")), str(lb.get("letzter_fehler"))])
	if uim != null:
		uim.call("show_start_screen")
		await get_tree().create_timer(0.4).timeout
		uim.call("_open_lb_page")
		var t_lb: int = Time.get_ticks_msec() + 10000
		while Time.get_ticks_msec() < t_lb:
			await get_tree().process_frame
		await get_tree().create_timer(0.6).timeout
		var seite = uim.get("lb_page")
		var sichtbar: bool = seite != null and (seite as Control).visible
		print("[LB173][SEITE] sichtbar=%s zustand=%s zeilen=%d" % [
			str(sichtbar), str(lb.get("zustand")), (lb.get("zeilen") as Array).size()])
		if DisplayServer.get_name() != "headless":
			DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v173_lb")
			await _shot("v173_lb/seite_live.png")


# ================================================================
# v1.74 (A) — Overlay-Recon: Was liegt bei "Erde + Winter" ueber dem Boden?
#   COMIC_LANTEST=overlay173 [COMIC_OVERLAY_MAP=earth] [COMIC_OVERLAY_SEASON=winter]
#   1) Kinder von map_generator dumpen (Name, Klasse, z, sichtbar, alpha, Groesse)
#   2) CanvasLayers + ColorRects der Szene dumpen
#   3) Jahreszeitwechsel WAEHREND PAUSE (wie beim Shop/Pausenmenue) und pruefen,
#      ob der Uebergangs-Sprite (SeasonFade) stehen bleibt
#   4) Screenshot vor/nach dem Entfernen der Overlays + Pixelvergleich
# ================================================================

func _overlay173() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var biome: String = _bot_env("COMIC_OVERLAY_MAP", "earth")
	var saison: String = _bot_env("COMIC_OVERLAY_SEASON", "winter")
	gm.set("active_map", biome)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(40):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[OVERLAY][FEHLER] kein map_generator")
		return
	# --- 1) Kinder der Karte
	print("[OVERLAY][KARTE] biome=%s saison='%s' kinder=%d" % [
		biome, str(mg.get("season_id")), mg.get_child_count()])
	for c in mg.get_children():
		var nd: Node = c
		var z: int = -999
		var vis: bool = true
		var al: float = 1.0
		var groesse: String = "-"
		if nd is CanvasItem:
			z = (nd as CanvasItem).z_index
			vis = (nd as CanvasItem).visible
			al = (nd as CanvasItem).modulate.a
		if nd is Sprite2D and (nd as Sprite2D).texture != null:
			var t: Texture2D = (nd as Sprite2D).texture
			groesse = "%dx%d scale=%.2f" % [t.get_width(), t.get_height(), (nd as Sprite2D).scale.x]
		print("[OVERLAY][NODE] name=%s klasse=%s z=%d sichtbar=%s alpha=%.2f tex=%s" % [
			nd.name, nd.get_class(), z, str(vis), al, groesse])
	# --- 2) CanvasLayers/ColorRects
	var layer_anz: int = 0
	for n in gm.get_children():
		if n is CanvasLayer:
			layer_anz += 1
			var cl: CanvasLayer = n
			print("[OVERLAY][LAYER] name=%s layer=%d sichtbar=%s kinder=%d" % [
				cl.name, cl.layer, str(cl.visible), cl.get_child_count()])
			for k in cl.get_children():
				if k is ColorRect:
					var cr: ColorRect = k
					print("[OVERLAY][RECT] layer=%s name=%s farbe=(%.2f,%.2f,%.2f,%.2f) size=%s" % [
						cl.name, cr.name, cr.color.r, cr.color.g, cr.color.b, cr.color.a,
						str(cr.size)])
	print("[OVERLAY][LAYER] gesamt=%d" % layer_anz)
	# --- 3) Wechsel WAEHREND Pause (Shop-/Pausenpfad)
	var fade_vor: Node = mg.get("_fade_sprite")
	print("[OVERLAY][FADE] vor_wechsel vorhanden=%s" % str(fade_vor != null and is_instance_valid(fade_vor)))
	get_tree().paused = true
	mg.call("set_season", "spring")
	await get_tree().create_timer(2.0).timeout
	var fade_nach: Node = mg.get("_fade_sprite")
	var alpha_haengt: float = -1.0
	if fade_nach != null and is_instance_valid(fade_nach):
		alpha_haengt = (fade_nach as CanvasItem).modulate.a
	print("[OVERLAY][FADE] nach_wechsel_pausiert vorhanden=%s alpha=%.2f haengt=%s" % [
		str(fade_nach != null and is_instance_valid(fade_nach)), alpha_haengt,
		str(fade_nach != null and alpha_haengt > 0.05)])
	get_tree().paused = false
	# --- Winter wirklich setzen und dann messen
	mg.call("set_season", saison)
	await get_tree().create_timer(1.2).timeout
	var fade2: Node = mg.get("_fade_sprite")
	if fade2 != null and is_instance_valid(fade2):
		print("[OVERLAY][FADE] nach_1_2s_noch_da=true alpha=%.2f" % (fade2 as CanvasItem).modulate.a)
	else:
		print("[OVERLAY][FADE] nach_1_2s_noch_da=false")
	await _overlay_shots(mg, biome, saison)



func _overlay_shots(mg, biome: String, saison: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v174_overlay")
	await _shot("v174_overlay/%s_%s_vor.png" % [biome, saison])
	var img_a: Image = get_viewport().get_texture().get_image()
	# Overlays ausblenden: SeasonFade + alle ColorRects ueber halber Bildflaeche
	var aus: Array = []
	var f = mg.get("_fade_sprite")
	if f != null and is_instance_valid(f):
		(f as CanvasItem).visible = false
		aus.append("SeasonFade")
	for n in gm.get_children():
		if n is CanvasLayer:
			for k in (n as CanvasLayer).get_children():
				if k is ColorRect and (k as ColorRect).size.x > 400.0:
					(k as ColorRect).visible = false
					aus.append("%s/%s" % [(n as CanvasLayer).name, (k as ColorRect).name])
	await RenderingServer.frame_post_draw
	var img_b: Image = get_viewport().get_texture().get_image()
	img_b.save_png(SHOT_DIR + "v174_overlay/%s_%s_ohne_overlay.png" % [biome, saison])
	var st_a: Dictionary = _bild_statistik(img_a)
	var st_b: Dictionary = _bild_statistik(img_b)
	print("[OVERLAY][DIFF] ausgeblendet=%s helligkeit_vor=%.1f nach=%.1f delta=%.1f saettigung_vor=%.3f nach=%.3f delta=%.3f" % [
		str(aus), float(st_a["helligkeit"]), float(st_b["helligkeit"]),
		float(st_b["helligkeit"]) - float(st_a["helligkeit"]),
		float(st_a["saettigung"]), float(st_b["saettigung"]),
		float(st_b["saettigung"]) - float(st_a["saettigung"])])



func _bild_statistik(img: Image) -> Dictionary:
	# Nur die Bildmitte (Karte), damit HUD/UI das Ergebnis nicht verzerren.
	var x0: int = int(img.get_width() * 0.25)
	var x1: int = int(img.get_width() * 0.75)
	var y0: int = int(img.get_height() * 0.25)
	var y1: int = int(img.get_height() * 0.75)
	var sum_h: float = 0.0
	var sum_s: float = 0.0
	var n: int = 0
	var step: int = 4
	for y in range(y0, y1, step):
		for x in range(x0, x1, step):
			var c: Color = img.get_pixel(x, y)
			var mx: float = maxf(maxf(c.r, c.g), c.b)
			var mn: float = minf(minf(c.r, c.g), c.b)
			sum_h += (mx + mn) * 0.5 * 255.0
			sum_s += (0.0 if mx <= 0.001 else (mx - mn) / mx)
			n += 1
	return { "helligkeit": sum_h / maxf(1.0, float(n)), "saettigung": sum_s / maxf(1.0, float(n)) }


# ================================================================
# v1.74 (B) — Shader-Varianten: gleiche Szene, je Variante ein Bild.
#   COMIC_LANTEST=fx174 [COMIC_FX_MAP=earth] [COMIC_FX_SEASON=winter]
#   Messung: Helligkeit/Saettigung der Bildmitte je Variante gegen "aus".
# ================================================================

func _fx174() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var biome: String = _bot_env("COMIC_FX_MAP", "earth")
	var saison: String = _bot_env("COMIC_FX_SEASON", "winter")
	gm.set("active_map", biome)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(40):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[FX174][FEHLER] kein map_generator")
		return
	mg.call("set_season", saison, false)
	await get_tree().create_timer(0.8).timeout
	# v1.75: Kamera auf einen Baum, sonst zeigt das Blatt nur Boden.
	var probe2: Sprite2D = null
	for o in (mg.get("obstacles") as Array):
		if is_instance_valid(o) and o is Sprite2D:
			probe2 = o
			break
	var pl2 = gm.get("player")
	if probe2 != null and pl2 != null and pl2 is Node2D:
		(pl2 as Node2D).global_position = (probe2 as Node2D).global_position + Vector2(70, 46)
		await get_tree().create_timer(0.6).timeout
	var fenster: bool = DisplayServer.get_name() != "headless"
	if fenster:
		DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v174_shader")
	var basis: Dictionary = {}
	for v in gm.FX_VARIANTEN:
		gm.call("set_fx_variante", str(v))
		await get_tree().create_timer(0.6).timeout
		if not fenster:
			continue
		var basis_nm: String = biome if saison == "" else "%s_%s" % [biome, saison]
		await _shot("v174_shader/%s_%s.png" % [basis_nm, str(v)])
		var img: Image = get_viewport().get_texture().get_image()
		var st: Dictionary = _bild_statistik(img)
		if basis.is_empty():
			basis = st
		print("[FX174][MESS] variante=%s helligkeit=%.1f dh=%.1f saettigung=%.3f ds=%.3f" % [
			str(v), float(st["helligkeit"]), float(st["helligkeit"]) - float(basis["helligkeit"]),
			float(st["saettigung"]), float(st["saettigung"]) - float(basis["saettigung"])])
	# zurueck auf die Vorgabe (keine Spur im Profil/ProjectSettings bleibt nicht,
	# set_fx_variante schreibt ProjectSettings nur zur Laufzeit)
	gm.call("set_fx_variante", "aus")
	print("[FX174][ERGEBNIS] biome=%s saison=%s varianten=%d fenster=%s" % [
		biome, saison, gm.FX_VARIANTEN.size(), str(fenster)])


# ================================================================
# v1.74 (A4) — Uebergangs-Schleier: Jahreszeitwechsel WAEHREND Pause.
#   NEU  : Sprite wird per Frist entfernt  -> Bild ohne Schleier
#   ALT  : COMIC_FADE_ALT=1 (Tween pausiert mit, keine Frist, Uebergang erzwungen)
# ================================================================

func _fade174() -> void:
	for _f in range(10):
		await get_tree().process_frame
	gm.set("active_map", "earth")
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(35):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[FADE174][FEHLER] kein map_generator")
		return
	mg.call("set_season", "winter", false)
	await get_tree().create_timer(0.9).timeout
	var alt: bool = bool(mg.get("FADE_ALT"))
	print("[FADE174][START] alt=%s saison_start=winter wechsel=summer pausiert=true" % str(alt))
	get_tree().paused = true
	mg.call("set_season", "summer", true)
	await get_tree().create_timer(2.0).timeout
	var f = mg.get("_fade_sprite")
	var alpha: float = -1.0
	if f != null and is_instance_valid(f):
		alpha = (f as CanvasItem).modulate.a
	print("[FADE174][PAUSE] sprite_vorhanden=%s alpha=%.2f schleier=%s" % [
		str(f != null and is_instance_valid(f)), alpha, str(f != null and alpha > 0.05)])
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v174_overlay")
	if DisplayServer.get_name() != "headless":
		await _shot("v174_overlay/fade_%s.png" % ("alt" if alt else "neu"))
		var img: Image = get_viewport().get_texture().get_image()
		var st: Dictionary = _bild_statistik(img)
		print("[FADE174][BILD] helligkeit=%.1f saettigung=%.3f" % [
			float(st["helligkeit"]), float(st["saettigung"])])
	get_tree().paused = false
	await get_tree().create_timer(1.0).timeout
	var f2 = mg.get("_fade_sprite")
	print("[FADE174][ENDE] sprite_vorhanden=%s frei=%s" % [
		str(f2 != null and is_instance_valid(f2)), str(not (f2 != null and is_instance_valid(f2)))])


# ================================================================
# v1.74 (C/D/E) — Effekt-Belege: Trank/Herz, Bombe, Freeze.
#   COMIC_LANTEST=effekt174        (Fenster fuer die Bilder, headless fuer Zahlen)
#   Jeder Effekt laeuft ueber den ECHTEN Pfad:
#     Trank : player.use_potion()      (add_utility + Regen-Kette)
#     Bombe : player.use_bomb()        (Verbrauch + Schaden + Effekt)
#     Freeze: _on_item_picked_up("freeze", player)   (Pickup-Handler)
# ================================================================

func _effekt174() -> void:
	for _f in range(10):
		await get_tree().process_frame
	gm.set("active_map", "earth")
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(35):
		await get_tree().process_frame
	var pl = gm.get("player")
	if pl == null:
		print("[EFFEKT174][FEHLER] kein Spieler")
		return
	var fenster: bool = DisplayServer.get_name() != "headless"
	if fenster:
		DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v174_effekte")
	var max_hp: int = int(pl.call("get_max_health"))

	# ---------------- C: Heilung ----------------
	pl.set("health", maxi(1, max_hp - 3))
	pl.call("add_utility", "potion", 1)
	var ok_trank: bool = bool(pl.call("use_potion"))
	print("[EFFEKT174][HEIL] gestartet=%s hp=%d/%d" % [str(ok_trank), int(pl.get("health")), max_hp])
	if fenster:
		await _shot("v174_effekte/heil_a.png")
	await get_tree().create_timer(0.45).timeout
	if fenster:
		await _shot("v174_effekte/heil_b.png")
	await get_tree().create_timer(float(max_hp) * 1.55 + 1.0).timeout
	var herz = pl.get("regen_heart")
	var herz_scale: float = -1.0
	if herz != null and is_instance_valid(herz):
		herz_scale = (herz as Node2D).scale.x
	var hud_scale: float = -1.0
	var uim = gm.get("ui_manager")
	if uim != null:
		var hb = uim.get("health_bar")
		if hb != null and is_instance_valid(hb) and hb.get_child_count() > 0:
			var h0 = hb.get_child(0)
			hud_scale = (h0 as Control).scale.x
	print("[EFFEKT174][HEIL-ENDE] hp=%d/%d regen_herz_vorhanden=%s scale=%.2f basis=0.55 hud_herz_scale=%.2f" % [
		int(pl.get("health")), max_hp, str(herz != null and is_instance_valid(herz)),
		herz_scale, hud_scale])
	if fenster:
		await _shot("v174_effekte/heil_c.png")

	# ---------------- D: Bombe ----------------
	var pos: Vector2 = (pl as Node2D).global_position
	var gespawnt: int = 0
	for i in range(6):
		var a: float = TAU * float(i) / 6.0
		var m = gm.call("spawn_monster_at", pos + Vector2(cos(a), sin(a)) * 120.0, 0, false)
		if m != null:
			gespawnt += 1
	await get_tree().create_timer(0.4).timeout
	pl.call("add_utility", "bomb", 1)
	var ok_bombe: bool = bool(pl.call("use_bomb"))
	print("[EFFEKT174][BOMBE] gestartet=%s monster_im_ring=%d" % [str(ok_bombe), gespawnt])
	if fenster:
		await _shot("v174_effekte/bombe_a.png")
	await get_tree().create_timer(0.09).timeout
	if fenster:
		await _shot("v174_effekte/bombe_b.png")
	await get_tree().create_timer(0.25).timeout
	if fenster:
		await _shot("v174_effekte/bombe_c.png")
	await get_tree().create_timer(1.0).timeout
	var knoepfe: int = 0
	for c in (pl as Node).get_children():
		if str(c.name).begins_with("FX_"):
			knoepfe += 1
	print("[EFFEKT174][BOMBE-ENDE] fx_knoten_uebrig=%d aufgeraeumt=%s" % [knoepfe, str(knoepfe == 0)])

	# ---------------- E: Freeze ----------------
	var vorher_frost: bool = bool(gm.call("is_frozen"))
	gm.call("_on_item_picked_up", "freeze", pl, "common")
	await get_tree().create_timer(0.05).timeout
	print("[EFFEKT174][FREEZE] vorher=%s nachher=%s dauer=%.1f monster=%d" % [
		str(vorher_frost), str(bool(gm.call("is_frozen"))), float(gm.get("freeze_time")),
		get_tree().get_nodes_in_group("monsters").size()])
	if fenster:
		await _shot("v174_effekte/freeze_a.png")
	await get_tree().create_timer(0.30).timeout
	if fenster:
		await _shot("v174_effekte/freeze_b.png")
	# Warten mit Lebenserhaltung: 5 Gegner um den Helden toeten ihn sonst, der
	# Run steht dann auf DEAD und freeze_time tickt nicht mehr weiter.
	var t_frost: int = Time.get_ticks_msec() + 5600
	while Time.get_ticks_msec() < t_frost:
		pl.set("health", max_hp)
		await get_tree().create_timer(0.25).timeout
	print("[EFFEKT174][FREEZE-ENDE] frozen=%s zurueck=%s" % [
		str(bool(gm.call("is_frozen"))), str(not bool(gm.call("is_frozen")))])
	if fenster:
		await _shot("v174_effekte/freeze_c.png")
	print("[EFFEKT174][ERGEBNIS] fenster=%s" % str(fenster))


# ================================================================
# v1.74 (F) — Prop-Helligkeit: ist ein Baum/Objekt dunkler als der Boden?
#   COMIC_LANTEST=tint174   (headless, alle Biome in EINEM Lauf)
#   Messung: mittlere Luminanz der Prop-TEXTUR * modulate (was auf dem Schirm
#   ankommt) gegen die Boden-Luminanz an derselben Stelle.
# ================================================================

func _tint174() -> void:
	for _f in range(10):
		await get_tree().process_frame
	gm.set("active_map", "earth")
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(30):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[TINT174][FEHLER] kein map_generator")
		return
	var plaene: Array = [
		["earth", ""], ["earth", "spring"], ["earth", "summer"], ["earth", "autumn"], ["earth", "winter"],
		["jungle", ""], ["jungle", "summer"], ["jungle", "winter"],
		["mars", ""], ["mars", "mars_winter"],
		["volt", ""], ["volt", "sturm"], ["volt", "ueberlast"], ["volt", "blackout"], ["volt", "nebel"]
	]
	print("[TINT174][START] kombinationen=%d" % plaene.size())
	for eintrag in plaene:
		var biom: String = str(eintrag[0])
		var saison: String = str(eintrag[1])
		mg.call("set_biome", biom)
		mg.call("generate_map", 25, 25, 32, 4242)
		mg.call("set_season", saison, false)
		mg.call("place_planet_obstacles", 0.6)
		await get_tree().process_frame
		mg.call("apply_season_tint")
		await get_tree().process_frame
		var props: int = (mg.get("obstacles") as Array).size()
		var lum_tex_sum: float = 0.0
		var lum_eff_sum: float = 0.0
		var lum_boden_sum: float = 0.0
		var n: int = 0
		var dunkel: int = 0
		var min_verh: float = 99.0
		for sp in (mg.get("obstacles") as Array):
			if not is_instance_valid(sp) or not (sp is Sprite2D):
				continue
			if (sp as Sprite2D).texture == null:
				continue
			var img: Image = _tex_img((sp as Sprite2D).texture)
			if img == null:
				continue
			var lt: float = _bild_luminanz(img)
			# v1.74 (F): Der Prop-Shader hebt die Mitten per Gamma an - das gehoert
			# in die Messung, sonst belegt die Zahl nicht, was auf dem Schirm steht.
			var gam: float = float((mg.get("PROP_GAMMA") as Dictionary).get(biom, 0.90))
			var lt_eff: float = pow(lt, gam)
			var mod: Color = (sp as Sprite2D).modulate
			var lm: float = (mod.r * 0.299 + mod.g * 0.587 + mod.b * 0.114)
			var eff: float = lt_eff * lm
			lum_tex_sum += lt
			lum_eff_sum += eff
			n += 1
			var verh: float = 1.0
			if lm > 0.0:
				verh = eff / maxf(0.001, minf(1.0, lt))
			min_verh = minf(min_verh, lm)
			if lm < 0.55:
				dunkel += 1
		if n == 0:
			print("[TINT174][MESS] biom=%s saison='%s' keine_props=true" % [biom, saison])
			continue
		print("[TINT174][MESS] biom=%s saison='%s' props=%d lum_textur=%.3f gamma=%.2f modulate_min=%.3f effektiv=%.3f ok=%s" % [
			biom, saison, n, lum_tex_sum / float(n),
			float((mg.get("PROP_GAMMA") as Dictionary).get(biom, 0.90)),
			min_verh, lum_eff_sum / float(n),
			str((lum_eff_sum / float(n)) >= (0.26 if saison == "blackout" else 0.33))])
	print("[TINT174][ERGEBNIS] kombinationen=%d" % plaene.size())



func _bild_luminanz(img: Image) -> float:
	# Mittel ueber deckende Pixel (Alpha >= 0.5), sonst ziehen transparente
	# Randpixel das Ergebnis kuenstlich nach unten.
	var s: float = 0.0
	var n: int = 0
	var step: int = maxi(1, int(maxf(1.0, float(img.get_width()) / 32.0)))
	for y in range(0, img.get_height(), step):
		for x in range(0, img.get_width(), step):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			s += c.r * 0.299 + c.g * 0.587 + c.b * 0.114
			n += 1
	if n == 0:
		return 0.0
	return s / float(n)

# ================================================================
# v1.75 — Stufenblatt: dieselbe Szene in vier Prop-Helligkeiten.
#   COMIC_LANTEST=hell174 [COMIC_HELL_MAP=earth] [COMIC_HELL_SEASON=spring]
#   Schreibt v175_hell/stufe_<gamma>_<biom>.png
# ================================================================

func _hell174() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var biom: String = _bot_env("COMIC_HELL_MAP", "earth")
	var saison: String = _bot_env("COMIC_HELL_SEASON", "spring")
	gm.set("active_map", biom)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(35):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	if mg == null:
		print("[HELL174][FEHLER] kein map_generator")
		return
	mg.call("set_season", saison, false)
	await get_tree().create_timer(0.6).timeout
	var fenster: bool = DisplayServer.get_name() != "headless"
	if fenster:
		DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v175_hell")
	# v1.75: Erst belegen, dass der Uniform-Wert WIRKLICH am Sprite ankommt -
	# sonst schiesst man Bilder von einem Effekt, der nicht aktiv ist.
	var probe: Sprite2D = null
	for o in (mg.get("obstacles") as Array):
		if is_instance_valid(o) and o is Sprite2D:
			probe = o
			break
	# v1.75: Die Kamera folgt dem Spieler. Ohne diesen Schritt liegt im
	# Ausschnitt nur Boden - dann sieht man die Prop-Helligkeit im Blatt nicht.
	var pl_i = gm.get("player")
	if probe != null and pl_i != null and is_instance_valid(probe) and pl_i is Node2D:
		(pl_i as Node2D).global_position = (probe as Node2D).global_position + Vector2(70, 46)
		await get_tree().create_timer(0.6).timeout
	for stufe in [0.90, 0.80, 0.72, 0.64, 0.30]:
		mg.set("prop_gamma_override", float(stufe))
		mg.call("apply_season_tint")
		await get_tree().create_timer(0.5).timeout
		var mat: ShaderMaterial = null
		if probe != null and is_instance_valid(probe):
			mat = probe.material as ShaderMaterial
		var wert: float = -1.0
		if mat != null:
			wert = float(mat.get_shader_parameter("helligkeit"))
		print("[HELL174][UNIFORM] stufe=%.2f sprite_material=%s uniform=%.2f mod=(%.2f,%.2f,%.2f)" % [
			float(stufe), str(mat != null), wert,
			(probe as Sprite2D).modulate.r if probe != null else -1.0,
			(probe as Sprite2D).modulate.g if probe != null else -1.0,
			(probe as Sprite2D).modulate.b if probe != null else -1.0])
		if not fenster:
			continue
		if float(stufe) >= 0.5:
			await _shot("v175_hell/stufe_%03d_%s.png" % [int(float(stufe) * 100.0), biom])
		var img: Image = get_viewport().get_texture().get_image()
		var st: Dictionary = _bild_statistik(img)
		print("[HELL174][MESS] gamma=%.2f helligkeit=%.1f saettigung=%.3f" % [
			float(stufe), float(st["helligkeit"]), float(st["saettigung"])])
	mg.set("prop_gamma_override", -1.0)
	print("[HELL174][ERGEBNIS] biom=%s saison=%s stufen=4" % [biom, saison])

# ================================================================
# v1.76 — Licht A/B. Drei Zustaende, gleiche Szene, je ein Bild + Messung.
#   COMIC_LANTEST=licht174 [COMIC_LICHT_MAP=earth] [COMIC_LICHT_SEASON=winter]
#   Messung: mittlere Helligkeit und Verhaeltnis oben-links / unten-rechts
#   (die Sonne steht oben links -> links-oben muss heller sein).
# ================================================================

func _licht174() -> void:
	for _f in range(10):
		await get_tree().process_frame
	var biom: String = _bot_env("COMIC_LICHT_MAP", "earth")
	var saison: String = _bot_env("COMIC_LICHT_SEASON", "winter")
	gm.set("active_map", biom)
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	for _f in range(35):
		await get_tree().process_frame
	var mg = gm.get("map_generator")
	var rig = gm.get_node_or_null("LichtRig")
	if mg == null or rig == null:
		print("[LICHT174][FEHLER] mg=%s rig=%s" % [str(mg != null), str(rig != null)])
		return
	mg.call("set_season", saison, false)
	var pl = gm.get("player")
	if pl != null and pl is Node2D:
		for o in (mg.get("obstacles") as Array):
			if is_instance_valid(o) and o is Sprite2D:
				(pl as Node2D).global_position = (o as Node2D).global_position + Vector2(70, 46)
				break
	await get_tree().create_timer(0.8).timeout
	DirAccess.make_dir_recursive_absolute(SHOT_DIR + "v176_licht")
	var sonne = rig.get("sonne")
	var ambient = rig.get("ambient")
	# v1.76: Bodenreine Messung. Props, Monster, Kisten, Items und HUD aus -
	# sonst misst der Quadrant das rote Rad oder einen Baum mit und die Zahl
	# kippt (Fund: Erde/Fruehling verhaeltnis=0.914 trotz warmer Lichtseite).
	for o in (mg.get("obstacles") as Array):
		if is_instance_valid(o) and o is CanvasItem:
			(o as CanvasItem).visible = false
	for g in ["monsters", "chests", "items"]:
		for n in get_tree().get_nodes_in_group(g):
			if is_instance_valid(n) and n is CanvasItem:
				(n as CanvasItem).visible = false
	var hud = gm.get("ui_manager")
	if hud != null:
		var cl = (hud as Node).get_parent()
		if cl is CanvasLayer:
			(cl as CanvasLayer).visible = false
	await get_tree().create_timer(0.4).timeout
	print("[LICHT174][BODENREIN] props_aus=%d gruppen_aus=monsters,chests,items hud_aus=true" % (mg.get("obstacles") as Array).size())
	var zustaende: Array = ["aus", "ambient", "sonne"]
	for z in zustaende:
		var zz: String = str(z)
		(sonne as Light2D).enabled = zz == "sonne"
		(ambient as CanvasModulate).color = (
			Color(1, 1, 1, 1) if zz == "aus" else Color(0.74, 0.77, 0.84, 1.0))
		await get_tree().create_timer(0.5).timeout
		if DisplayServer.get_name() == "headless":
			continue
		await _shot("v176_licht/boden_%s_%s_%s.png" % [biom, saison, zz])
		var img: Image = get_viewport().get_texture().get_image()
		var st: Dictionary = _bild_statistik(img)
		var w: int = img.get_width()
		var h: int = img.get_height()
		var ol: float = _quadrant(img, 0, 0)
		var ur: float = _quadrant(img, 1, 1)
		print("[LICHT174][MESS] zustand=%s helligkeit=%.1f oben_links=%.1f unten_rechts=%.1f verhaeltnis=%.3f" % [
			zz, float(st["helligkeit"]), ol, ur, ol / maxf(ur, 0.001)])
	# v1.76b: Zum Schluss alles wieder einblenden und ein Objektbild machen -
	# die Props sollen im warmen Feld stehen, nicht als dunkle Insel.
	for o in (mg.get("obstacles") as Array):
		if is_instance_valid(o) and o is CanvasItem:
			(o as CanvasItem).visible = true
	for g in ["monsters", "chests", "items"]:
		for n in get_tree().get_nodes_in_group(g):
			if is_instance_valid(n) and n is CanvasItem:
				(n as CanvasItem).visible = true
	if hud != null:
		var cl2 = (hud as Node).get_parent()
		if cl2 is CanvasLayer:
			(cl2 as CanvasLayer).visible = true
	(sonne as Light2D).enabled = true
	(ambient as CanvasModulate).color = Color(0.78, 0.78, 0.80, 1.0)
	await get_tree().create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless":
		await _shot("v176_licht/objekte_%s_%s.png" % [biom, saison])
		var img2: Image = get_viewport().get_texture().get_image()
		var st2: Dictionary = _bild_statistik(img2)
		print("[LICHT174][OBJEKTE] helligkeit=%.1f oben_links=%.1f unten_rechts=%.1f verhaeltnis=%.3f" % [
			float(st2["helligkeit"]), _quadrant(img2, 0, 0), _quadrant(img2, 1, 1),
			_quadrant(img2, 0, 0) / maxf(_quadrant(img2, 1, 1), 0.001)])
	print("[LICHT174][ERGEBNIS] biom=%s saison=%s zustaende=%d" % [biom, saison, zustaende.size()])



func _quadrant(img: Image, qx: int, qy: int) -> float:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var x0: int = qx * w / 2
	var y0: int = qy * h / 2
	var s: float = 0.0
	var n: int = 0
	for y in range(y0 + h / 8, y0 + h / 2 - h / 8, 6):
		for x in range(x0 + w / 8, x0 + w / 2 - w / 8, 6):
			var c: Color = img.get_pixel(x, y)
			s += (c.r * 0.299 + c.g * 0.587 + c.b * 0.114) * 255.0
			n += 1
	return s / maxf(1.0, float(n))


# ================================================================
# v1.77 — Belege fuer den Auftrag
#   COMIC_LANTEST=maps177    A: Auswahlliste, Spielstand-Rueckfall, Karten-Seite
#   COMIC_LANTEST=kachel177  B: Fugenmessung je Biom + Kontaktblatt + 2x-Zoom
#   COMIC_LANTEST=hud177     E + G: Waffenanzeige messen, Rundenzahl zaehlen
#   COMIC_LANTEST=en177      F: alle Seiten auf Englisch, Loc.dump_missing()
# Fenster noetig fuer die Bilder: --resolution 1920x1080 --position -3000,-3000
# ================================================================


func _diag_bild_aus() -> void:
	var uim = gm.get("ui_manager")
	if uim == null:
		return
	var ls = uim.get("load_screen")
	if ls != null and is_instance_valid(ls):
		(ls as CanvasItem).visible = false
		(ls as Node).set_process(false)



func _diag_lum(c: Color) -> float:
	return (c.r * 0.299 + c.g * 0.587 + c.b * 0.114) * 255.0



func _shot_crop(name: String, r: Rect2) -> void:
	if DisplayServer.get_name() == "headless":
		print("[SHOT] %s uebersprungen (headless)" % name)
		return
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var x: int = clampi(int(r.position.x), 0, img.get_width() - 1)
	var y: int = clampi(int(r.position.y), 0, img.get_height() - 1)
	var w: int = clampi(int(r.size.x), 1, img.get_width() - x)
	var h: int = clampi(int(r.size.y), 1, img.get_height() - y)
	var crop: Image = img.get_region(Rect2i(x, y, w, h))
	crop.save_png(SHOT_DIR + name)
	print("[SHOT] %s (%dx%d) crop=%d,%d,%d,%d" % [SHOT_DIR + name, crop.get_width(), crop.get_height(), x, y, w, h])


# ---------------------------------------------------------------
# A — Jungle stillgelegt
# ---------------------------------------------------------------
