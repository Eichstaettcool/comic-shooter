# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_meta.gd"


func seasons_enabled(planet: String = "") -> bool:
	# v1.48 (A3): Die ERDE bekommt die Jahreszeiten-Auswahl wie alle Planeten.
	# Die Klimazonen-Reise bleibt das BIOM (progressive=true) und ist davon
	# getrennt: Jahreszeit = Optik/Gegnerwerte, Biom = Kartengrund.
	var pid := planet if planet != "" else active_map
	return pid != ""

func season_ids() -> Array: return _seas_p().season_ids()

func season_data(sid: String = "") -> Dictionary: return _seas_p().season_data(sid)

func season_name(sid: String) -> String: return _seas_p().season_name(sid)

func planet_season(planet: String) -> String:
	# v1.80 (A1): Spielstaende aus v1.81 haben fuer Mars noch Erd-Jahreszeiten
	# gespeichert (z. B. "winter" -> Schnee auf dem roten Sand). Beim Laden
	# ersetzen wir alles, was fuer den Planeten nicht vorgesehen ist.
	if planet == "mars" and active_season.has(planet):
		var alt_m: String = str(active_season[planet])
		if not ["klar", "staub", "daemmerung"].has(alt_m):
			active_season[planet] = "klar"
			print("[MARS][MIGRATION] alte_saison=%s neu=klar grund=keine_jahreszeiten" % alt_m)
	elif planet == "volt" and active_season.has(planet):
		var alt_v: String = str(active_season[planet])
		if not volt_seasons().has(alt_v):
			active_season[planet] = "sturm"
			print("[VOLT][MIGRATION] alte_saison=%s neu=sturm grund=kein_erd_wechsel" % alt_v)
	if not active_season.has(planet):
		# Runde 38: die Elektro-Welt startet mit "sturm"
		# v1.80 (A2): Volt startet im Sturm, Mars bei klarer Sicht, Erde im Fruehling
		if planet == "volt":
			active_season[planet] = "sturm"
		elif planet == "mars":
			active_season[planet] = "klar"
		else:
			active_season[planet] = "spring"
	return str(active_season[planet])

func volt_seasons() -> Array:
	# Runde 38: die vier kreativen Jahreszeiten der Elektro-Welt
	return ["sturm", "ueberlast", "blackout", "nebel"]

func season_biome(planet: String, sid: String) -> String:
	# v1.80 (A3/A4): Die Jahreszeit der Erde wechselt das Biom.
	# Sommer = Wueste mit Kakteen (Biom "desert" existiert samt cactus-Props),
	# Fruehling/Herbst/Winter bleiben auf der Wiese.
	if planet != "earth":
		return planet
	if sid == "summer":
		return "desert"
	return "meadow"

func mars_states() -> Array:
	# v1.80 (A2): Mars hat drei eigene Zustaende statt Jahreszeiten.
	return ["klar", "staub", "daemmerung"]

func season_display_name(planet: String, sid: String) -> String: return _seas_p().season_display_name(planet, sid)

func is_season_unlocked(planet: String, sid: String) -> bool:
	# v1.80: Die drei Mars-Zustaende und die Volt-Zustaende sind keine Ware - sie
	# gehoeren zur Karte und sind immer frei. Vorher standen sie als gesperrt da.
	if planet == "mars" and ["klar", "staub", "daemmerung"].has(str(sid)):
		return true
	if planet == "volt" and volt_seasons().has(str(sid)):
		return true
	if not season_unlocks.has(planet):
		# v1.80 (A2): Volt und Mars haben eigene Zustandslisten
		if planet == "volt":
			season_unlocks[planet] = ["sturm"]
		elif planet == "mars":
			season_unlocks[planet] = ["klar", "staub", "daemmerung"]
		else:
			season_unlocks[planet] = ["spring"]
	return (season_unlocks[planet] as Array).has(sid)

func set_active_season(planet: String, sid: String) -> void:
	if not is_season_unlocked(planet, sid):
		return
	if planet == "volt" and not volt_seasons().has(sid):
		return
	active_season[planet] = sid
	_save_profile()
	ui_manager.refresh_maps_ui()

func season_gate_need(planet: String, sid: String) -> int: return _seas_p().season_gate_need(planet, sid)

func season_price(sid: String) -> int: return _seas_p().season_price(sid)

func season_price_for(planet: String, sid: String) -> int: return _seas_p().season_price_for(planet, sid)

func season_price_log() -> void: _seas_p().price_log()

func season_migrate() -> void: _seas_p().migrate_unlocks()

func buy_season(planet: String, sid: String) -> bool: return _seas_p().buy_season(planet, sid)

func _num_dots_local(v: int) -> String:
	# 2500 -> "2.500"
	var s := str(absi(v))
	var out := ""
	var c := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = "." + out
	return ("-" if v < 0 else "") + out

func season_mode_of(planet: String) -> String: return _seas_p().season_mode_of(planet)

func set_season_mode(planet: String, mode: String) -> void:
	if mode != "fixed" and mode != "cycle":
		return
	season_mode[planet] = mode
	_save_profile()
	print("[SEASON][MODE] planet=%s modus=%s gespeichert" % [planet, mode])
	ui_manager.refresh_maps_ui()

func season_pool(planet: String) -> Array: return _seas_p().season_pool(planet)

func season_entries(planet: String) -> Array: return _seas_p().entries_for(planet)

func season_progress_text(planet: String) -> String: return _seas_p().season_progress_text(planet)

func _check_season_gates() -> void: _seas_p()._check_season_gates()

func _season_label(sid: String) -> String: return _seas_p()._season_label(sid)

func _update_season_hud() -> void:
	# v1.63 (C5/I2): nur der aktuelle Name. Die Zeile "SOMMER · als Naechstes:
	# HERBST" wirkte wie ein zufaelliger Spruch im Runden-HUD.
	if ui_manager != null and ui_manager.has_method("update_season_hud"):
		var col: Color = season_data(season_id).get("color", Color(1, 1, 1))
		ui_manager.update_season_hud(_season_label(season_id), "", col)

func _check_season() -> void: _seas_p()._check_season()

func get_loot_mult() -> float:
	return float(season_data().get("loot", 1.0))

func season_summary() -> String: return _seas_p().season_summary()

# ---------------- Karten- und Boost-Wirkung im Run ----------------
func get_monster_speed_mult() -> float:
	return float(map_data().get("speed", 1.0)) * float(season_data().get("speed", 1.0))

func get_monster_damage_mult() -> float:
	return float(map_data().get("damage", 1.0)) * float(season_data().get("damage", 1.0))

func get_ground_slow() -> float:
	return float(map_data().get("ground_slow", 1.0)) * float(season_data().get("ground_slow", 1.0))

func get_drift() -> float:
	return maxf(float(map_data().get("drift", 0.0)), float(season_data().get("drift", 0.0)))

func get_vegetation() -> float:
	var q: float = [0.60, 0.85, 1.0][clampi(quality, 0, 2)]
	return float(map_data().get("vegetation", 1.0)) * float(season_data().get("veg", 1.0)) * q

# ---------------- Kartenschalter (Runde 12): Meilenstein im Run ----------------
func _check_map_gates() -> void:
	for m in MAPS:
		var g: Dictionary = m.get("gate", {})
		if g.is_empty():
			continue
		var mid := str(m["id"])
		if is_map_unlocked(mid):
			continue
		var pre := str(g.get("prereq", ""))
		if pre != "" and not is_map_unlocked(pre):
			continue
		if str(g.get("type", "xp")) != "xp":
			continue
		if run_xp >= int(g.get("need", 0)):
			_unlock_map(mid)
			_save_profile()
			SoundManager.play("levelup")
			ui_manager.show_banner("NEUE KARTE: " + str(m["name"]), Color(0.60, 1.0, 0.80))
			ui_manager.refresh_maps_ui()

func _switch_need() -> int:
	# Naechster offener Schalter (Karte oder Jahreszeit) fuer den HUD-Balken
	for m in MAPS:
		var g: Dictionary = m.get("gate", {})
		if g.is_empty() or is_map_unlocked(str(m["id"])):
			continue
		var pre := str(g.get("prereq", ""))
		if pre != "" and not is_map_unlocked(pre):
			continue
		return int(g.get("need", 0))
	if seasons_enabled():
		for se in SEASONS:
			var sid := str(se["id"])
			if is_season_unlocked(active_map, sid):
				continue
			var n := season_gate_need(active_map, sid)
			if n > 0:
				return n
	return -1

func _switch_hint_text() -> String:
	var a := gate_progress_text()
	var b := season_progress_text(active_map) if seasons_enabled() else ""
	if a != "" and b != "":
		return a + "   ·   " + b
	return a if a != "" else b

func gate_progress_text() -> String:
	# Naechster noch gesperrter Schalter (fuer HUD/Karten-Seite)
	for m in MAPS:
		var g: Dictionary = m.get("gate", {})
		if g.is_empty() or is_map_unlocked(str(m["id"])):
			continue
		var pre := str(g.get("prereq", ""))
		if pre != "" and not is_map_unlocked(pre):
			continue
		return "%s: %d/%d XP" % [str(m["name"]), run_xp, int(g.get("need", 0))]
	return ""

func _load_profile() -> void: _prof_p()._load_profile()

func is_protected(slot: int) -> bool:
	# B3: Im Co-op wird NICHT mehr die ganze Welt pausiert, wenn jemand Karten
	# waehlt. Stattdessen ist der Waehlende unverwundbar, bis er gewaehlt hat -
	# sonst stirbt er blind hinter dem Kartenfenster.
	# v1.84 (S4): dasselbe fuer den Handy-Shop - wer einkauft, steht still und
	# nimmt keinen Schaden, waehrend die Welt weiterlaeuft.
	if mp_aktiv() and mp_slot_im_shop(int(slot)):
		return true
	if not (coop_host or coop_client):
		return false
	if int(slot) == int(my_slot) and in_upgrade:
		return true
	return bool(coop_busy.get(int(slot), false))

func _should_pause_for_cards() -> bool:
	# Einzelspieler pausiert weiter (alte UX). Im Co-op laeuft die Welt auf
	# beiden Geraeten weiter - der Host ist die Simulation, ein Pause dort
	# friert auch den Client ein (BUGLISTE B3).
	if NetManager.active and (coop_host or coop_client):
		return false
	return true

func _on_busy_received(slot: int, busy: bool) -> void:
	# B3: Client meldet "ich waehle gerade Karten" -> Host schuetzt ihn
	coop_busy[int(slot)] = busy
	print("[B3][BUSY] Slot %d busy=%s (Tabelle=%s)" % [slot, str(busy), str(coop_busy)])

func slot_odds() -> Array:
	# E3: Tabelle fuer die Walzen-UI (Symbol, 3x-Auszahlung, Chance)
	return SlotMachine.odds_table()

func slot_hit_rate() -> float:
	return SlotMachine.odds_hit_rate()

func slot_spin(bet: int) -> Dictionary:
	if not slot_rng_ready:
		slot_rng.randomize()
		slot_rng_ready = true
	var r: Dictionary = SlotMachine.spin(bet, gold, slot_rng)
	if bool(r.get("ok", false)):
		gold = int(r["gold_after"])
		slot_spins_total += 1
		slot_gold_won_total += int(r["win"])
		_save_profile()
	return r

func _save_profile() -> void: _prof_p()._save_profile()

func _chal_p() -> Challenges:
	if _chal == null:
		_chal = Challenges.new()
		_chal.host = self
	return _chal

func chal_defs() -> Array: return _chal_p().defs()

func chal_ensure() -> void: _chal_p().ensure()

func chal_state(id: String) -> String: return _chal_p().state_of(id)

func chal_progress(id: String) -> int: return _chal_p().progress_of(id)

func chal_set_state(id: String, state: String) -> void: _chal_p().set_state(id, state)

func chal_set_progress(id: String, n: int) -> void: _chal_p().set_progress(id, n)

func chal_claim(id: String) -> Dictionary: return _chal_p().claim(id)

func chal_counts() -> Dictionary: return _chal_p().counts()

func chal_reset() -> void: _chal_p().reset_all()

# v1.70 (A3): Animation-Marker der Aufgaben (liegt im Profil-Zustand)
func chal_anim_seen(id: String) -> bool: return _chal_p().anim_seen(id)

func chal_mark_anim(id: String) -> void: _chal_p().mark_anim(id)

func chal_reset_anim(id: String) -> void: _chal_p().reset_anim(id)

func chal_start(id: String, stufe: String) -> void:
	# Startet eine Aufgabe als eigenen Run (RUNDEN-Modus, eigene Regel).
	if current_state != GameState.MENU and current_state != GameState.LOBBY:
		print("[CHAL][FEHLER] start_unmoeglich zustand=%d" % int(current_state))
		return
	if chal_run == null:
		chal_run = ChallengeRunScript.new()
	if not bool(chal_run.setup(id, stufe)):
		chal_run = null
		print("[CHAL][FEHLER] setup_fehlgeschlagen id=%s stufe=%s" % [id, stufe])
		return
	chal_active = true
	chal_id = id
	chal_stufe = stufe
	set_round_difficulty(stufe)
	set_game_mode(2)
	if ui_manager != null and ui_manager.has_method("_close_pages"):
		ui_manager.call("_close_pages")
	start_game(false, false)

func chal_stop() -> void:
	if chal_active and chal_run != null and not bool(chal_run.beendet):
		print("[CHAL][ABBRUCH] id=%s zustand=LAEUFT fortschritt=%d" % [chal_id, int(chal_run.fortschritt)])
		_chal_save_progress(int(chal_run.fortschritt), false, 0)
	chal_active = false
	chal_run = null

func chal_run_finished(gewonnen: bool, gems: int, fortschritt: int, runden_max: int, grund: String, id: String, stufe: String) -> void:
# Wird von ChallengeRun gerufen, wenn das Ziel erreicht oder der Run vorbei ist.
	var fortschritt_anzeige: int = mini(fortschritt, runden_max)
	if chal_run != null:
		fortschritt_anzeige = mini(int(chal_run.anzeige_wert()), int(chal_run.runden_max))
	print("[CHAL][ENDE] id=%s stufe=%s ziel=%s fortschritt=%d/%d diamanten=%d grund=%s" % [
		id, stufe, ("ja" if gewonnen else "nein"), fortschritt_anzeige, runden_max,
		(gems if gewonnen else 0), grund])
	chal_active = false
	if gewonnen:
		# v1.63 (G6): Die drei neuen Aufgaben geben einen SKIN statt Diamanten.
		var cd: Dictionary = ChallengeRun.def_of(id)
		var skin_name: String = str(cd.get("skin_reward", ""))
		if skin_name != "":
			var rig: int = TextureManager.RIG_NAMES.find(skin_name)
			if rig >= 0:
				if not (unlocked_rigs as Array).has(rig):
					unlocked_rigs.append(rig)
				print("[CHAL][GEWINN] id=%s skin=%s freigeschaltet=true index=%d" % [id, skin_name.to_lower(), rig])
				ach_stats["chals"] = int(ach_stats.get("chals", 0)) + 1
				_ach_check("challenge")
			else:
				print("[CHAL][FEHLER] skin_reward=%s nicht in RIG_NAMES" % skin_name)
		else:
			ach_stats["chals"] = int(ach_stats.get("chals", 0)) + 1
		_chal_save_progress(fortschritt_anzeige, true, gems)
	else:
		_chal_save_progress(fortschritt_anzeige, false, 0)
	if ui_manager != null and ui_manager.has_method("show_challenge_result"):
		ui_manager.call("show_challenge_result", id, stufe, gewonnen, gems, fortschritt_anzeige, runden_max, grund)

func _chal_save_progress(fortschritt: int, gewonnen: bool, gems: int) -> void:
	# Zustand + Belohnung im Profil sichern. Die Belohnung gehoert zur STUFE,
	# in der gewonnen wurde (HART gibt mehr als LEICHT).
	if challenges == null or typeof(challenges) != TYPE_DICTIONARY:
		challenges = {}
	var e: Dictionary = challenges.get(chal_id, { "state": Challenges.LAEUFT, "progress": 0 })
	var vorher_state: String = str(e.get("state", Challenges.OFFEN))
	if gewonnen:
		# Schon belohnt -> bleibt BELOHNT (keine zweite Auszahlung), Regel C10.
		e["state"] = Challenges.BELOHNT if vorher_state == Challenges.BELOHNT else Challenges.ERLEDIGT
		if vorher_state != Challenges.BELOHNT:
			e["reward"] = gems
			e["stufe"] = chal_stufe
		e["progress"] = fortschritt
	elif str(e.get("state", Challenges.OFFEN)) != Challenges.ERLEDIGT and str(e.get("state", Challenges.OFFEN)) != Challenges.BELOHNT:
		e["state"] = Challenges.LAEUFT
		e["progress"] = maxi(int(e.get("progress", 0)), fortschritt)
	challenges[chal_id] = e
	_save_profile()
	if gewonnen:
		print("[CHAL][BELOHNUNG] id=%s stufe=%s +%d gems=%d erneut=false bereit=true" % [
			chal_id, chal_stufe, gems, int(gems)])

func chal_current() -> Dictionary:
	# Bequemer Zugriff fuer UI/Diag.
	if chal_run == null:
		return {}
	return {
		"id": chal_id, "stufe": chal_stufe, "aktiv": chal_active,
		"runden_max": int(chal_run.runden_max), "fortschritt": int(chal_run.fortschritt),
		"ziel_wert": int(chal_run.ziel_wert), "gems": int(chal_run.gems_reward),
		"boss": int(chal_run.boss_gezaehlt), "kisten": int(chal_run.kisten),
		"hud": str(chal_run.hud_text()), "beendet": bool(chal_run.beendet),
	}

func chal_regel(sperre: String) -> bool:
	if not chal_active or chal_run == null:
		return false
	return bool(chal_run.hat(sperre))

func chal_damage_taken(amount: int) -> void:
	# v1.46 (B2): Treffer-Zaehler fuer UNBERUEHRT.
	if not chal_active or chal_run == null or not is_instance_valid(chal_run):
		return
	chal_run.on_damage_taken(amount)

func set_muted(m: bool) -> void:
	SoundManager.set_muted(m)
	_save_profile()

func set_player_name(n: String) -> void:
	var clean := n.strip_edges().substr(0, 10)
	p_name = clean if clean != "" else "HELD"
	_save_profile()
	# v1.46 (H3): Name sofort im Menue und im Coop (Host/Client) bekannt.
	notify_profile_changed()
	print("[PROFILE][NAME] name=%s gespeichert=true coop_host=%s coop_client=%s" % [
		p_name, str(coop_host), str(coop_client)])

func set_profile_color(i: int) -> void:
	p_color = clampi(i, 0, 9)   # Runde 37: 10 Farben
	_apply_profile()
	_save_profile()

func unlock_rig(i: int) -> void: _prof_p().unlock_rig(i)

func set_profile_rig(i: int) -> void:
	if not unlocked_rigs.has(i):
		return
	p_rig = i
	_apply_profile()
	_save_profile()
	notify_profile_changed()

func set_profile_hat(i: int) -> void:
	if not unlocked_hats.has(i):
		return
	p_hat = i
	_apply_profile()
	_save_profile()

func _apply_profile() -> void:
	if is_instance_valid(player):
		player.call("apply_profile", p_color, p_hat, p_rig)

func skin_preview_texture(skin_idx: int, color_idx: int = -1) -> Texture2D:
	# Runde 42: Vorschau eines Skins in der gerade gewaehlten Farbe
	# Runde 47: der Coop-Block war toter Code NACH dem return
	var ci: int = p_color if color_idx < 0 else color_idx
	return TextureManager.get_skin_texture(ci, clampi(skin_idx, 0, TextureManager.RIG_NAMES.size() - 1))

func notify_profile_changed() -> void:
	# Runde 47: an Partner senden (vorher unerreichbarer toter Code)
	if coop_host:
		NetManager.h_send_profile(p_name, p_color, p_hat, p_rig)
	elif coop_client:
		NetManager.c_send_profile(p_name, p_color, p_hat, p_rig)

func _try_unlock_hat() -> void:
	var locked: Array = []
	for i in range(1, TextureManager.HAT_NAMES.size()):
		if not unlocked_hats.has(i):
			locked.append(i)
	if locked.is_empty():
		return
	var pick: int = int(locked[randi() % locked.size()])
	unlocked_hats.append(pick)
	_save_profile()
	ui_manager.show_banner("NEUER HUT: " + str(TextureManager.HAT_NAMES[pick]) + "!", Color(0.95, 0.55, 1.0))
	ui_manager.refresh_hat_buttons(unlocked_hats, p_hat)

func _input(event: InputEvent) -> void:
	# Runde 60: F9 oeffnet das Debug-Fenster. Der fruehere Freischalt-Trick
	# steckt jetzt als Knopf im Fenster (debug_unlock_all).
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		if debug_panel != null and is_instance_valid(debug_panel):
			debug_panel.call("toggle")
			get_viewport().set_input_as_handled()

func boss_heilung_durch_generator() -> void:
	# v1.81 (D6): Bruecke fuer volt_felder.gd - Phase 2 des Strom-Tyrannen heilt
	# sich, wenn ein Generator faellt.
	_boss_p().call("boss_heilung_durch_generator")

func debug_toggle() -> void:
	# Geheimer Debug-Modus (7x auf die Versionszeile tippen)
	if debug_panel == null or not is_instance_valid(debug_panel):
		print("[DEBUG] Fenster existiert noch nicht - wird erzeugt")
		debug_unlock_all()
		return
	debug_panel.call("toggle")
	print("[DEBUG] Fenster umgeschaltet (open=%s)" % str(debug_open))

func debug_unlock_all() -> void:
	gold += 99999
	for m in MAPS:
		_unlock_map(str(m["id"]))
	for i in range(TextureManager.COLOR_NAMES.size()):
		_unlock_color(i)
	for i in range(TextureManager.HAT_NAMES.size()):
		unlock_hat(i)
	# v1.39 D6: Skins fehlten hier komplett ("ALLE SKINS FREISCHALTEN" tat nichts)
	for i in range(TextureManager.RIG_NAMES.size()):
		unlock_rig(i)
	# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Jahreszeiten des gesperrten
	# Planeten werden weiter mit freigeschaltet, damit die Rueckkehr keine Luecke hat.
	for pid in ["mars", "jungle"]:
		season_unlocks[pid] = ["spring", "summer", "autumn", "winter"]
	_save_profile()
	var rigs_n: int = 0
	for i in range(TextureManager.RIG_NAMES.size()):
		if unlocked_rigs.has(i):
			rigs_n += 1
	var hats_n: int = 0
	for i in range(TextureManager.HAT_NAMES.size()):
		if unlocked_hats.has(i):
			hats_n += 1
	var col_n: int = 0
	for i in range(TextureManager.COLOR_NAMES.size()):
		if unlocked_colors.has(i):
			col_n += 1
	print("[DEBUG][UNLOCK] rigs=%d/%d huete=%d/%d farben=%d/%d" % [
		rigs_n, TextureManager.RIG_NAMES.size(), hats_n, TextureManager.HAT_NAMES.size(),
		col_n, TextureManager.COLOR_NAMES.size()])
	ui_manager.set_start_gold(gold)
	ui_manager.refresh_shop_ui()
	ui_manager.refresh_maps_ui()
	ui_manager.refresh_profile_ui()
	SoundManager.play("levelup")
	ui_manager.show_banner("DEBUG: ALLES FREIGESCHALTET", Color(1.0, 0.85, 0.3))
	print("[DEBUG] Alles freigeschaltet (gold=%d)" % gold)

func _lan_diag_hook() -> void:
	var a = load("res://scripts/tools/lan_diag_tmp.gd").new()
	add_child(a)
	a.start(self)
