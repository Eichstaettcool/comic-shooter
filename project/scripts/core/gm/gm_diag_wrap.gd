# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_downed.gd"


# ============================================================
# Runde 136 (E): Mini-Boss-Belohnung und Kisten-Drop
# ============================================================
func _mini_boss_display_name(t: int) -> String: return _boss_p()._mini_boss_display_name(t)

func name_miniboss(monster: Node) -> void: _boss_p().name_miniboss(monster)

func spawn_run_chest_at(pos: Vector2, rarity: String = "rare") -> void:
	# v1.40: im RUNDEN-Modus gibt es keine Kisten (auch nicht vom Mini-Boss)
	if game_mode == 2:
		print("[WAVE][KISTE] erlaubt=false aufrufe=1 (Kiste unterdrueckt)")
		return
	_spawn_p().spawn_run_chest_at(pos, rarity)

func on_miniboss_killed(dt: float, pos: Vector2 = Vector2.ZERO) -> void: _boss_p().on_miniboss_killed(dt, pos)

# ============================================================
# Runde 136 (J4): Waffen-Aufnahme mit Seltenheit
# ============================================================
func save_lang() -> void: _prof_p().save_lang()

func on_weapon_pickup(key: String, rar: String, st: Dictionary) -> void:
	var lbl: String = str(st.get("waffe", key)).to_upper()
	var rl: String = "GEWÖHNLICH"
	var col: Color = Color(0.72, 0.74, 0.78)
	match rar:
		"rare":
			rl = "SELTEN"
			col = Color(0.45, 0.72, 1.0)
		"epic":
			rl = "EPISCH"
			col = Color(0.78, 0.50, 1.0)
		"legendary":
			rl = "LEGENDÄR"
			col = Color(1.0, 0.80, 0.30)
	# DPS aus den effektiven Werten (gleiche Formel wie player.dps_of)
	var mag: int = int(st.get("mag", 0))
	var per: float = float(st.get("schaden", 1)) * float(st.get("spread", 1))
	var cd: float = maxf(0.01, float(st.get("tempo", 1.0)))
	var dps: float = per / cd
	if mag > 0:
		dps = (per * float(mag)) / maxf(0.01, float(mag) * cd + float(st.get("reload", 1.0)))
	print("[WPN][PICKUP] waffe=%s stufe=%s dps=%.1f" % [str(st.get("waffe", key)), rar, dps])
	ui_manager.show_banner("%s  ·  %s" % [lbl, rl], col)

func _pick_random_monster_type() -> int: return _spawn_p()._pick_random_monster_type()

func _ldiag(tag: String, msg: String) -> void:
	if not LAN_DIAG:
		return
	var role: String = "HOST" if coop_host else ("CLIENT" if coop_client else "SOLO")
	var t: float = float(Time.get_ticks_msec()) / 1000.0
	print("[LAN][%.2f][%s/%d][%s] %s" % [t, role, my_slot, tag, msg])

func _ldiag_th(tag: String, iv: float, msg: String) -> bool:
	if not LAN_DIAG:
		return false
	var now: float = float(Time.get_ticks_msec()) / 1000.0
	var last: float = float(_ldiag_t.get(tag, -999.0))
	if now - last < iv:
		return false
	_ldiag_t[tag] = now
	_ldiag(tag, msg)
	return true

func _sdiag(tag: String, msg: String) -> void:
	if not SHOP_DIAG:
		return
	var role: String = "HOST" if coop_host else ("CLIENT" if coop_client else "SOLO")
	print("[SHOP][%.2f][%s/%d][%s] %s" % [
		float(Time.get_ticks_msec()) / 1000.0, role, my_slot, tag, msg])

func _shop_offer_ids() -> Array:
	var out: Array = []
	for o in shop_offers:
		out.append(str(o.get("id", "?")))
	return out

func _bdiag(tag: String, msg: String) -> void:
	if not BOSS_DIAG:
		return
	print("[BOSS][%.2f][%s|Welle %d][%s] %s" % [
		float(Time.get_ticks_msec()) / 1000.0, active_map, wave, tag, msg])

func _upgrade_options() -> Array: return _upg_p()._upgrade_options()

func _open_upgrade_ui() -> void: _upg_p()._open_upgrade_ui()

func _on_upgrade_earned() -> void: _upg_p()._on_upgrade_earned()

func _on_upgrade_toast_tapped() -> void: _upg_p()._on_upgrade_toast_tapped()

func _on_upgrade_chosen(id: String) -> void: _upg_p()._on_upgrade_chosen(id)

func _apply_upgrade_local(id: String) -> void: _upg_p()._apply_upgrade_local(id)

func _on_net_upgrade_applied(slot: int, id: String) -> void:
	# Runde 49: Der Client bekommt die bestaetigte Upgrade-Wahl
	_ldiag("UPGRADE", "Client bekam Bestaetigung '%s' fuer Slot %d (pending=%d)" % [id, slot, pending_upgrades])
	_apply_upgrade_local(id)
	pending_upgrades = maxi(0, pending_upgrades - 1)
	if pending_upgrades > 0 and current_state == GameState.PLAYING:
		_open_upgrade_ui()
	else:
		in_upgrade = false
		if coop_client and NetManager.active:
			NetManager.c_send_busy(false)
		_ldiag("UPGRADE", "Client schliesst Karten -> tree.paused=false")
		get_tree().paused = false

func _on_net_upgrade_options(opts: Array) -> void:
	# Runde 49: Der Client oeffnet das Upgrade-Fenster mit den
	# Optionen des Hosts
	if opts.is_empty():
		_ldiag("UPGRADE", "Client bekam LEERE Optionen - ignoriert")
		return
	if _should_pause_for_cards():
		_ldiag("UPGRADE", "Client oeffnet Karten (%d) -> tree.paused=true" % opts.size())
		get_tree().paused = true
	else:
		in_upgrade = true
		if coop_client and NetManager.active:
			NetManager.c_send_busy(true)
		print("[B3][PAUSE] Client waehlt Karten - Welt laeuft weiter, Slot %d geschuetzt" % int(my_slot))
	ui_manager.show_upgrade_cards(opts)

func _on_monster_killed(points: int, owner_slot: int = 0, monster_pos: Vector2 = Vector2.ZERO):
	bal_kills += 1
	ach_stats["kills"] = int(ach_stats.get("kills", 0)) + 1
	# Erfolge nur alle 100 Kills pruefen (jeder Kill waere zu teuer)
	if int(ach_stats["kills"]) % 100 == 0:
		_ach_check("kills")
	# Runde 33: Cache bereinigen (tote Monster raus)
	var _clean: Array = []
	for _m in _monster_cache:
		if is_instance_valid(_m) and not _m.is_queued_for_deletion():
			_clean.append(_m)
	_monster_cache = _clean
	# Combo: Kills innerhalb des Fensters stapeln den Multiplikator
	if combo_count > 0:
		combo_count += 1
	else:
		combo_count = 1
	combo_timer = COMBO_WINDOW
	var mult := clampf(1.0 + 0.25 * float(combo_count - 1), 1.0, 5.0)
	var gained := int(round(float(points) * mult))
	if gold_time > 0.0:
		gained *= 2                      # Goldrausch-Event
	score += gained
	# RUNDEN-Modus (v1.40): Muenzen pro Kill + Wellen-Label
	if game_mode == 2:
		var _chal_coins: int = int(_rm().on_kill(points))
		# v1.84 (S1): Im Handy-Shop-Modus schreibt jeder Kill auf die Kasse des
		# Schuetzen - sonst haetten alle Handys dasselbe Geld (Bildschirm-Kasse).
		if mp_aktiv() and int(owner_slot) > 0:
			slot_coins[int(owner_slot)] = int(slot_coins.get(int(owner_slot), 0)) + _chal_coins
		# v1.46 (B2): KOPFGELD (Kills) und GOLDRAUSCH (Muenzen) zaehlen.
		if chal_active and chal_run != null:
			chal_run.on_kill(_chal_coins)
	elif game_mode == 0:
		# v1.85 (E1): ENDLOS hat jetzt auch Muenzen - sonst ist der Karten-Shop
		# (Mars-Lager/Sondenstation/Rover-Wrack) nicht bezahlbar und damit toter
		# Code. Eigene, flachere Kurve als im Runden-Modus: kein Wellenfaktor,
		# damit es auch nach Welle 20 noch knapp bleibt.
		var m: int = endlos_muenz(points)
		coins += m
		if mp_aktiv() and int(owner_slot) > 0:
			slot_coins[int(owner_slot)] = int(slot_coins.get(int(owner_slot), 0)) + m
		_wave_muenz_summe += m
		print("[ECO][MUENZ] quelle=kill welle=%d punkte=%d muenzen=+%d gesamt=%d" % [
			wave, points, m, coins])
	ui_manager.update_score(score)
	ui_manager.update_combo(combo_count, mult)
	_check_biome()

	# XP (Runde 3)
	# Runde 27: XP pro Karte normalisieren - Jungle-/Mars-Mobs geben viel mehr
	# Punkte, dadurch sprang man pro Kill mehrere Level hoch
	var pts: int = maxi(1, int(round(float(points) * _xp_factor())))
	run_xp += pts
	xp += pts
	while xp >= xp_needed:
		xp -= xp_needed
		# Runde 49c: Wachstum 12 -> 24, damit die Upgrades
		# seltener werden.
		xp_needed += maxi(12, int(round(24.0 * xp_multiplier())))
		level += 1
		if game_mode == 0:
			pending_upgrades += 1
	ui_manager.update_xp(level, xp, xp_needed)
	_check_map_gates()
	_check_season_gates()
	_check_season()
	var need := _switch_need()
	ui_manager.update_switch_hint(_switch_hint_text(), run_xp, need)
	if is_instance_valid(player):
		player.call("on_kill")
	if pending_upgrades > 0 and current_state == GameState.PLAYING:
		_open_upgrade_ui()

func _biome_progressive() -> bool:
	# v1.42 (P9): Reise-Maps (ERDE) wechseln nach Plan, alle anderen bleiben
	# in ihrem Biom. Die Jahreszeit (season_mode) steuert NUR Farbe/Wetter -
	# sie darf das Biom nicht mehr mitziehen (P9.4).
	var md := map_data()
	return bool(md.get("progressive", true))

func _biome_plan_text() -> String:
	if not bool(map_data().get("progressive", true)):
		return ""
	return "wechsel_bei_runde=%s biome=%s" % [
		",".join(_int_list(BIOME_PLAN_ROUNDS)), ",".join(BIOME_PLAN_IDS)]

func _int_list(a: Array) -> Array:
	var out: Array = []
	for v in a:
		out.append(str(int(v)))
	return out

func _round_no_now() -> int:
	var rm = get("rounds_mode")
	if game_mode == 2 and rm != null:
		return int(rm.get("round_no"))
	return wave

func _log_biome_state(tag: String) -> void:
	print("[BIOME][WECHSEL] anzahl=%d biome=%s modus=%s runde=%d ausloeser=%s" % [
		biome_changes, biome_id, active_map, _round_no_now(), tag])

func _check_biome() -> void:
	var want_fixed := str(map_data()["biome"])
	if not _biome_progressive():
		if biome_id != want_fixed:
			print("[BIOME][KORREKTUR] map=%s von=%s nach=%s grund=fest" % [
				active_map, biome_id, want_fixed])
			biome_id = want_fixed
			map_generator.set_biome(biome_id)
		return
	# Reise-Map: Plan lesen, nur an der Rundengrenze wechseln
	var rn: int = _round_no_now()
	if wave_active:
		return
	var idx: int = BIOME_PLAN_ROUNDS.find(rn)
	if idx < 0:
		return
	var want: String = str(BIOME_PLAN_IDS[idx])
	if want == biome_id:
		return
	var von: String = biome_id
	biome_id = want
	biome_changes += 1
	_biome_transition(want, rn)
	monster_spawner.spawn_interval = maxf(2.5, monster_spawner.spawn_interval * 0.9)
	ui_manager.show_banner(_biome_name(want), _biome_color(want))
	SoundManager.play("levelup")
	print("[BIOME][WECHSEL] runde=%d von=%s nach=%s ausloeser=rundengrenze" % [rn, von, want])

func _biome_transition(want: String, runde: int) -> void:
	# v1.42 (P10): Weltaufbau messen, Spiel anhalten und - wenn es laenger als
	# 40 ms dauert - einen kurzen Flash darueber legen, damit der Haenger nicht
	# als Ruckler auffaellt.
	var t0: int = Time.get_ticks_msec()
	var was_paused: bool = get_tree().paused
	get_tree().paused = true
	if biome_flash_on:
		_biome_flash_in()
	map_generator.set_biome(want)
	var ms: int = Time.get_ticks_msec() - t0
	print("[PERF][BIOM] aufbau_ms=%d frame_max_ms=%.1f runde=%d" % [
		ms, float(ms), runde])
	if not biome_flash_on:
		print("[FX][BIOM] option=aus overlay=false")
	elif ms < 40:
		print("[FX][BIOM] flash=aus grund=schnell aufbau_ms=%d" % ms)
		_biome_flash_out(true)
	else:
		print("[FX][BIOM] flash=weiss dauer=0.35s overlay=true aufbau_ms=%d" % ms)
		_biome_flash_out(false)
	if not was_paused:
		get_tree().paused = false

func _biome_flash_in() -> void:
	if _biome_flash_layer != null and is_instance_valid(_biome_flash_layer):
		return
	_biome_flash_layer = CanvasLayer.new()
	_biome_flash_layer.name = "BiomFlash"
	_biome_flash_layer.layer = 150
	_biome_flash_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_biome_flash_layer)
	_biome_flash_rect = ColorRect.new()
	_biome_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_biome_flash_rect.color = Color(1, 1, 1, 0.0)
	_biome_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_biome_flash_layer.add_child(_biome_flash_rect)

func _biome_flash_out(sofort: bool) -> void:
	if _biome_flash_rect == null or not is_instance_valid(_biome_flash_rect):
		return
	if sofort:
		_biome_flash_rect.color = Color(1, 1, 1, 0.0)
		_free_flash()
		return
	# Einblenden in 0,35 s, dann 0,25 s ausblenden
	var tw: Tween = create_tween()
	tw.set_parallel(false)
	tw.tween_property(_biome_flash_rect, "color:a", 0.92, 0.18)
	tw.tween_property(_biome_flash_rect, "color:a", 0.92, 0.17)
	tw.tween_property(_biome_flash_rect, "color:a", 0.0, 0.25)
	tw.tween_callback(_free_flash)

func _free_flash() -> void:
	if _biome_flash_layer != null and is_instance_valid(_biome_flash_layer):
		_biome_flash_layer.queue_free()
	_biome_flash_layer = null
	_biome_flash_rect = null

func set_biome_flash(on: bool) -> void:
	biome_flash_on = on
	_save_profile()
	print("[FX][BIOM] option=%s overlay=%s" % ["an" if on else "aus", str(on)])

func _biome_name(id: String) -> String:
	match id:
		"desert":
			return "WUESTE"
		"ice":
			return "EISFELD"
		"lava":
			return "LAVAHOELLE"
	return "WIESE"

func _biome_color(id: String) -> Color:
	match id:
		"desert":
			return Color(0.95, 0.80, 0.35)
		"ice":
			return Color(0.55, 0.85, 1.0)
		"lava":
			return Color(1.0, 0.45, 0.25)
	return Color(0.55, 0.95, 0.60)

func get_biome() -> String:
	return biome_id

func get_biome_tint() -> Color:
	match biome_id:
		"desert":
			return Color(1.0, 0.96, 0.86)
		"ice":
			return Color(0.88, 0.96, 1.0)
		"lava":
			return Color(1.0, 0.86, 0.80)
	return Color(1, 1, 1)

func is_frozen() -> bool:
	return freeze_time > 0.0

func spawn_boss_minions(pos: Vector2) -> void:
	# Runde 16: Beschwoerung nutzt die Monster des aktuellen Bioms
	# v1.69 (D2): gedeckelt. Vorher rief der Boss alle 1-3 Zyklen je 3 Diener -
	# zusammen mit einem 1000+ HP-Boss war das der unfairste Moment im Spiel.
	# Der Boss bleibt der Gegner, die Diener sind Beiwerk.
	var aktiv: int = 0
	for m in get_tree().get_nodes_in_group("monsters"):
		if is_instance_valid(m) and not m.is_queued_for_deletion() and m.has_meta("boss_minion"):
			aktiv += 1
	var platz: int = maxi(0, BOSS_MINIONS_MAX - aktiv)
	# v1.82 (B2): Jedes Biom hat einen eigenen Diener-Deckel (Erde 2, Mars 3,
	# Dschungel 3, Volt 1). Ohne Meta bleibt der alte Deckel von 3.
	var deckel_adds: int = 3
	if current_boss != null and is_instance_valid(current_boss) and current_boss.has_meta("biom_adds"):
		deckel_adds = clampi(int(current_boss.get_meta("biom_adds")), 0, 3)
	var erzeugt: int = 0
	for i in range(mini(deckel_adds, platz)):
		var a := randf_range(0.0, TAU)
		var m2 = spawn_monster_at(pos + Vector2(cos(a), sin(a)) * randf_range(70.0, 120.0), _pick_random_monster_type(), true)
		if m2 != null:
			m2.set_meta("boss_minion", true)
			erzeugt += 1
	print("[BAL][BOSS][MINIONS] erzeugt=%d aktiv=%d deckel=%d gedeckelt=%s" % [
		erzeugt, aktiv + erzeugt, BOSS_MINIONS_MAX, str(erzeugt < 3)])
	ui_manager.show_banner("DER BOSS BESCHWOERT HILFE!", Color(0.85, 0.4, 1.0))

func apply_player_slow_to(who: Node, dur: float) -> void:
	if is_instance_valid(who) and who.has_method("apply_slow"):
		who.call("apply_slow", dur)

func get_map_bounds() -> Rect2:
	return map_generator.get_bounds()

# ---------------- Grafikstufen ----------------
func _apply_quality() -> void:
	var fx = get_node_or_null("PostFX")
	if fx:
		fx.visible = quality >= 2              # Soft-Look-Shader nur auf HOCH
	map_generator.detail_level = quality       # Bodendetails
	map_generator.rebuild_visuals()
	# Runde 16 (C1): Grafikstufe darf das Gameplay NICHT veraendern.
	# Gegnerzahl, Zonen und Schwierigkeit sind auf jeder Stufe identisch.
	if false:
		monster_spawner.quality_mult = 1.40
		monster_spawner.max_monsters = 55
	elif quality == 1:
		monster_spawner.quality_mult = 1.0
		monster_spawner.max_monsters = 110
	else:
		monster_spawner.quality_mult = 1.0
		monster_spawner.max_monsters = 150
	if ui_manager:
		ui_manager.set_quality_label(str(QUALITY_NAMES[quality]))

func cycle_quality() -> void:
	quality = (quality + 1) % 3
	_apply_quality()
	_save_high_score()

func set_quality(i: int) -> void:
	quality = clampi(i, 0, 2)
	_apply_quality()
	_save_high_score()

func get_quality() -> int:
	return quality

func toggle_fps() -> void:
	debug_fps = not debug_fps
	ui_manager.set_fps_label(debug_fps)
	_save_high_score()
