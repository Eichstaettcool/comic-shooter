# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_mp_client.gd"


func _tick_downed(delta: float) -> void:
	# Runde 34: Aufweck-Timer, Game-Over wenn alle liegen
	if downed.is_empty():
		return
	for slot in downed.keys():
		var sl: int = int(slot)
		downed_time[sl] = maxf(0.0, float(downed_time.get(sl, DOWNED_LIMIT)) - delta)
		# v1.88 (B187-1): Ein Slot, der schon Zuschauer ist, darf die Downed-
		# Schleife nicht ewig fuellen - das erzeugte 5113 Logzeilen mit
		# rest=-2592s und blockierte jeden Neustart.
		if bool(spectator.get(sl, false)):
			downed.erase(sl)
			downed_time.erase(sl)
			revive_progress.erase(sl)
			print("[DOWNED][AUFRAUM] slot=%d grund=bereits_zuschauer" % sl)
			continue
		var dp = players.get(sl, null)
		if not is_instance_valid(dp):
			continue
		# Runde 111: downed=true bei hp=1 fuehrte dazu, dass die Revive-Logik
		# mit 1 HP weiterrechnete. Beim Liegen ist health = 0.
		if int(dp.get("health")) > 0 and bool(downed.get(sl, false)):
			dp.set("health", 0)
		var near := false
		for s2 in players.keys():
			if int(s2) == sl:
				continue
			var o = players[s2]
			if is_instance_valid(o) and not bool(downed.get(int(s2), false)):
				if o.global_position.distance_to(dp.global_position) < 95.0:
					near = true
					break
		# Runde 111: Der Host hat die Client-Figur evtl. nicht synchron - dann war
		# near IMMER false und die Leiste lief nie. Zusaetzlich die zuletzt
		# gemeldete Partnerposition pruefen.
		if not near and int(sl) != 2 and _partner_pos_fresh > 0.0:
			if _partner_pos.distance_to(dp.global_position) < 110.0:
				near = true
		# Runde 50: Downed-Zustand an die Clients melden - 10 Hz pro Slot
		# (vorher ein reliable-RPC in JEDEM Frame = ~60/s)
		if coop_host and NetManager.active:
			var now_ms: int = Time.get_ticks_msec()
			var last_ms: int = int(_downed_net_t.get(sl, 0))
			if now_ms - last_ms >= 100:
				_downed_net_t[sl] = now_ms
				NetManager.h_send_downed_state(sl, true, int(dp.get("health")), float(revive_progress.get(sl, 0.0)))
		_update_downed_ring(sl, dp)
		# Runde 50: Diagnose - wer liegt, wie lange noch, ist jemand nah?
		_ldiag_th("DOWNED", 0.5, "Slot %d liegt: rest=%.1fs near=%s revive=%.1f/%.1f partner=%s" % [
			sl, float(downed_time.get(sl, 0.0)), str(near),
			float(revive_progress.get(sl, 0.0)), REVIVE_TIME,
			str(players.keys())])
		# Runde 111: Liegen ALLE, kann niemand mehr aufwecken -> Run beenden.
		# Vorher lief der Timer ab und die Verbindung riss ab.
		var any_standing := false
		for s3 in players.keys():
			if not bool(downed.get(int(s3), false)):
				any_standing = true
				break
		if not any_standing:
			# v1.96/v1.97 (S1, B196-2 zurueckgenommen): Solo-Couch = genau 1
			# Handy, der Bildschirm hat keinen Sitz. Die Downed-/Revive-Mechanik
			# braucht einen PARTNER; ohne ihn ist any_standing bei JEDEM Tod
			# sofort false -> alle_liegen -> OVER -> Vollbild-Overkarte
			# (mouse_filter=STOP, Touch=0) -> NEUE RUNDE -> NEUSTART -> Runde 1.
			# v1.96-Zwischenstand "1 Revive dann OVER" hat genau diesen Pfad
			# wieder geoeffnet (Beleg geraet_final_srv.log Z.1405/1406:
			# [KERN][NEUSTART] grund=handy ... runde=1). Deshalb bei Solo
			# konsequent KEIN OVER: automatischer Revive, Run laeuft weiter.
			# Die Revive-Kaskade entstand aus input=0 (klebende Overkarte),
			# nicht aus der Anzahl der Revives — mit funktionierender Eingabe
			# bewegt sich der Spieler und stirbt nicht im 7,5-s-Takt.
			if mp_aktiv() and players.size() <= 1:
				var solo_fig = players.get(sl, null)
				_revive_player(sl)
				var solo_hp: int = int(solo_fig.get("health")) if is_instance_valid(solo_fig) else -1
				print("[KERN][SOLO][REVIVE] slot=%d grund=kein_partner over_verhindert=true hp=%d runde=%d" % [
					sl, solo_hp, int(wave)])
				return
			# v1.88 (P1): Im Kern-Modus NICHT ins Menue springen - der Bildschirm
			# bleibt im Run-Ende, die Handys bekommen phase=over und den Knopf
			# NEUE RUNDE. Vorher lief hier quit_to_menu() und alle Handys hingen.
			if mp_aktiv():
				print("[KERN][OVER] alle_liegen=true modus=kern overlay=handy")
				_game_over_multiplayer()
				return
			print("[LAN][GAME OVER] alle Spieler liegen - Run wird beendet")
			if ui_manager != null:
				ui_manager.show_banner("BEIDE BESIEGT", Color(1.0, 0.35, 0.35))
			await get_tree().create_timer(2.0).timeout
			quit_to_menu()
			return
		# Runde 83: Aufwecken nur, solange der Knopf gehalten wird
		if near:
			if ui_manager != null:
				ui_manager.call("show_revive_prompt", true)
				ui_manager.call("set_revive_progress", float(revive_progress.get(sl, 0.0)) / REVIVE_TIME)
			var client_holds: bool = bool(_remote_revive.get(sl, false))
			if _revive_held or client_holds:
				revive_progress[sl] = float(revive_progress.get(sl, 0.0)) + delta
			if float(revive_progress[sl]) >= REVIVE_TIME:
				_revive_player(sl)
				_revive_held = false
				_remote_revive.erase(sl)
				revive_progress[sl] = 0.0
				if ui_manager != null:
					ui_manager.call("show_revive_prompt", false)
				# B18: _revive_player() loescht downed/downed_time. Ohne dieses
				# continue lief derselbe Tick in den "nicht mehr aufweckbar"-Zweig,
				# setzte health=0 und machte den Geretteten zum Zuschauer.
				print("[REVIVE] Slot %d wieder im Spiel (health=%d) - Zuschauer-Zweig uebersprungen"
					% [sl, int(dp.get("health"))])
				continue
		else:
			revive_progress[sl] = 0.0
			_revive_held = false
			if ui_manager != null:
				ui_manager.call("show_revive_prompt", false)
		if not downed.has(sl):
			# B18: waehrend dieses Ticks wiederbelebt -> Timer-Zweig ueberspringen
			continue
		if float(downed_time.get(sl, 0.0)) <= 0.0:
			# Runde 51: Nicht mehr wiederbelebbar. Wenn noch jemand lebt,
			# wird dieser Spieler Zuschauer - sonst ist der Run vorbei.
			var alive_now: Array = _alive_slots()
			if alive_now.is_empty():
				_game_over_multiplayer()
				return
			_make_spectator(sl)

func _alive_slots() -> Array:
	# Runde 51: Wer lebt noch (nicht downed, kein Zuschauer)?
	var out: Array = []
	for s in players.keys():
		var sl: int = int(s)
		if bool(spectator.get(sl, false)):
			continue
		var p = players[sl]
		if is_instance_valid(p) and not bool(downed.get(sl, false)):
			out.append(sl)
	return out

func _make_spectator(sl: int) -> void:
	# Runde 51: Endgueltig tot -> Zuschauer beim ueberlebenden Partner.
	if bool(spectator.get(sl, false)):
		# v1.88 (B187-1): Auch beim fruehen Return aufraeumen, sonst bleibt der
		# Slot für immer in downed und die Schleife loggt jede halbe Sekunde.
		downed.erase(sl)
		downed_time.erase(sl)
		revive_progress.erase(sl)
		return
	spectator[sl] = true
	downed.erase(sl)
	downed_time.erase(sl)
	revive_progress.erase(sl)
	var ring = _downed_rings.get(sl, null)
	if is_instance_valid(ring):
		ring.queue_free()
	_downed_rings.erase(sl)
	var p = players.get(sl, null)
	if is_instance_valid(p):
		p.set("downed", false)
		p.set("spectating", true)
		p.set("health", 0)
		p.visible = false
		p.set_physics_process(false)
	_ldiag("SPECTATE", "Slot %d endgueltig tot -> Zuschauer (leben: %s)" % [sl, str(_alive_slots())])
	if coop_host and NetManager.active:
		NetManager.h_send_spectator(sl)
	if sl == int(my_slot):
		if role_bildschirm:
			print("[SPEC][BILDSCHIRM] overlay=aus my_slot=%d grund=bildschirm_hat_keinen_sitz" % int(my_slot))
			return
		# Kamera auf den ueberlebenden Partner haengen, damit man nicht auf
		# der eigenen Leiche steht. Dazu ein klarer Zuschauer-Bildschirm.
		var alive: Array = _alive_slots()
		var pname: String = ""
		if alive.size() > 0:
			var partner = players.get(int(alive[0]), null)
			if is_instance_valid(partner):
				var cam = p.get("camera") if p != null else null
				if cam != null and cam is Camera2D:
					cam.reparent(partner)
					cam.position = Vector2.ZERO
					cam.make_current()
					print("[SPEC] Kamera auf Slot %d umgehaengt" % int(alive[0]))
			pname = str(_slot_texture_profile(int(alive[0])).get("name", "PARTNER"))
		ui_manager.call("show_spectator_overlay", true, pname)
		ui_manager.show_banner("DU BIST ZUSCHAUER", Color(0.75, 0.85, 1.0))

func _on_net_spectator(slot: int) -> void:
	# Runde 51: Der Host meldet, dass ein Spieler endgueltig tot ist
	if coop_host:
		return
	_make_spectator(slot)

func _update_downed_ring(slot: int, dp: Node2D) -> void:
	# Runde 35b: sichtbarer HILFE-Ring mit Aufweck-Fortschritt
	var ring = _downed_rings.get(slot, null)
	if not is_instance_valid(ring):
		ring = Sprite2D.new()
		ring.texture = TextureManager.get_texture("glow_common")
		ring.modulate = Color(1.0, 0.35, 0.35, 0.85)
		ring.z_index = 30
		ysort.add_child(ring)
		_downed_rings[slot] = ring
	ring.visible = true
	ring.position = dp.global_position
	var prog: float = clampf(float(revive_progress.get(slot, 0.0)) / REVIVE_TIME, 0.0, 1.0)
	ring.scale = Vector2(0.5 + prog * 0.9, 0.5 + prog * 0.9)
	ring.modulate = Color(1.0, 0.75 - prog * 0.35, 0.3 + prog * 0.5, 0.85)

func _revive_player(slot: int) -> void:
	# Runde 49: Der Host ist autoritativ fuer den Revive und meldet
	# das Ergebnis an alle Clients.
	if coop_host and NetManager.active:
		NetManager.h_send_downed_state(slot, false, 1, 0.0)
	var p = players.get(slot, null)
	if is_instance_valid(p):
		p.set("downed", false)
		p.set("health", maxi(1, int(round(float(p.call("get_max_health")) * 0.6))))
		print("[REVIVE] Slot %d health=%d (max=%d)" % [slot, int(p.get("health")), int(p.call("get_max_health"))])
		if p.has_signal("health_changed"):
			p.emit_signal("health_changed", int(p.get("health")))
		# Runde 86: 2 s Schutz, sonst wird man im Monsterknäuel sofort wieder
		# umgelegt (im Log: revive 2.3/2.5 -> wieder downed mit frischen 30 s).
		p.set("god_mode", true)
		var _guard = p
		get_tree().create_timer(2.0).timeout.connect(func():
			if is_instance_valid(_guard):
				_guard.set("god_mode", false)
				print("[REVIVE] Schutz vorbei slot=%d" % slot))
		print("[REVIVE] Slot %d aufgeweckt, 2 s Schutz" % slot)
	var ring2 = _downed_rings.get(slot, null)
	if is_instance_valid(ring2):
		ring2.queue_free()
	_downed_rings.erase(slot)
	downed.erase(slot)
	downed_time.erase(slot)
	revive_progress.erase(slot)
	ui_manager.show_banner("SPIELER %d IST WIEDER DA" % slot, Color(0.45, 1.0, 0.6))

func _game_over_multiplayer() -> void:
	# Runde 34: niemand mehr aufweckbar -> Run vorbei
	downed.clear()
	downed_time.clear()
	revive_progress.clear()
	spectator.clear()
	if coop_host:
		NetManager.h_send_game_over()
	current_state = GameState.DEAD
	# v1.70 (E4): phase=over erst nach dem Statuswechsel schicken
	if coop_host and int(game_mode) == 2:
		_send_round_state()
	SoundManager.play_death()

func send_ping() -> void:
	# Runde 34: Ping an der eigenen Position
	if not is_instance_valid(player):
		return
	var p: Vector2 = player.global_position
	if coop_client and not coop_host:
		NetManager.c_send_ping(p.x, p.y)
	_show_ping_marker(p.x, p.y)

func _on_net_ping(x: float, y: float) -> void:
	_show_ping_marker(x, y)

func _show_ping_marker(x: float, y: float) -> void:
	var m := Sprite2D.new()
	m.texture = TextureManager.get_texture("glow_common")
	m.modulate = Color(1.0, 0.9, 0.3, 0.9)
	m.position = Vector2(x, y)
	m.scale = Vector2(0.6, 0.6)
	m.z_index = 40
	ysort.add_child(m)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector2(1.8, 1.8), 0.6)
	tw.tween_property(m, "modulate:a", 0.0, 0.9)
	tw.chain().tween_callback(m.queue_free)

func _on_server_disconnected() -> void:
	# Runde 51: KEINE Host-Migration mehr. Der Client bekommt einen klaren
	# Hinweis und kehrt anschliessend auf die Startseite zurueck.
	if not coop_client:
		return
	_ldiag("NET", "Verbindung zum Host verloren -> Abbruch-Screen")
	coop_client = false
	get_tree().paused = false
	if ui_manager != null:
		ui_manager.show_disconnect_screen("VERBINDUNG ZUM HOST ABGEBROCHEN")

func abort_run_to_start() -> void:
	# Runde 51: Nach einem Verbindungsabbruch sauber auf die Startseite.
	# Alles zuruecksetzen, damit kein halber Co-op-Zustand haengen bleibt.
	_ldiag("NET", "abort_run_to_start (state=%d)" % int(current_state))
	get_tree().paused = false
	lan_mode = false
	coop_host = false
	coop_client = false
	_clear_all_monsters()
	downed.clear()
	downed_time.clear()
	revive_progress.clear()
	spectator.clear()
	_downed_rings.clear()
	NetManager.leave()
	players.clear()
	slot_profiles.clear()
	slot_ready.clear()
	current_state = GameState.MENU
	ui_manager.hide_lobby()
	ui_manager.hide_disconnect_screen()
	ui_manager.show_start_screen()
	_ldiag("NET", "zurueck auf Startseite")

func _clear_all_monsters() -> void:
	for m in _monster_cache:
		if is_instance_valid(m):
			m.queue_free()
	_monster_cache.clear()
	for g in _ghosts.values():
		if is_instance_valid(g):
			g.queue_free()
	_ghosts.clear()

func _recount_wave() -> void: _waves_p()._recount_wave()

func _update_target_arrow() -> void:
	# Runde 31: Pfeil zum letzten Monster (nur Wellen-Modus, nur wenn genau 1 uebrig)
	if ui_manager == null or not ui_manager.has_method("update_target_arrow"):
		return
	if true:   # v1.63 (E): den Wellen-Modus gibt es nicht mehr -> kein Zielpfeil
		ui_manager.update_target_arrow(false, Vector2.ZERO)
		return
	var last: Node2D = null
	for m2 in monster_container.get_children():
		if not is_instance_valid(m2) or m2.is_queued_for_deletion():
			continue
		if not m2.has_method("counts_for_wave"):
			continue
		if m2.get("ghost") == true:
			continue
		# wichtig: das Signal kommt VOR queue_free() - sterbende Monster nicht mitzaehlen
		if int(m2.get("current_health")) <= 0:
			continue
		if not m2.call("counts_for_wave"):
			continue
		last = m2
		break
	if last == null:
		ui_manager.update_target_arrow(false, Vector2.ZERO)
		return
	ui_manager.update_target_arrow(true, last.global_position - player.global_position)

func spawn_monster_at(position: Vector2, mtype: int = -1, as_mini: bool = false):
	bal_spawns += 1
	return _spawn_p().spawn_monster_at(position, mtype, as_mini)

func _boss_phase_tick() -> void:
	# v1.81 (D6): Phase 2 ab 50 % Leben
	if _boss != null:
		_boss.call("boss_phase_pruefen")

func _on_boss_hp(cur: int, mx: int):
	ui_manager.update_boss_hp(cur, mx)

func spawn_projectile(position: Vector2, dir: Vector2, dmg: int, spd: float, chain: int = 0) -> void:
	_spawn_p().spawn_projectile(position, dir, dmg, spd, chain)
	# v1.61 (C3): Gegner-Geschosse an den Client spiegeln. Vorher sah der
	# zweite Spieler im Koop nur die eigenen Schuesse.
	if coop_host and NetManager.has_partner():
		NetManager.h_send_enemy_shot(position.x, position.y, dir.angle(), spd)
		_proj_sync_n += 1
		if _proj_sync_n % 10 == 1:
			print("[LAN][PROJ] host_sendet=true client=false nr=%d dmg=%d spd=%.0f" % [_proj_sync_n, dmg, spd])

func spawn_banana(position: Vector2, dir: Vector2, dmg: int, spd: float) -> void:
	if projectile_scene == null:
		return
	var proj = projectile_scene.instantiate()
	proj.call("set_banana", dmg)
	proj.position = position
	proj.set_direction(dir, spd)
	ysort.add_child(proj)

# Splitter: 2 gruenen Minis beim Tod
func spawn_splitter_children(position: Vector2) -> void:
	# v1.59 (Spec D2): Der Kindtyp kommt aus dem Pool der AKTIVEN Karte. Vorher
	# stand hier fest Typ 0 (gruener Wiesen-Klopfer) - auf Mars/Dschungel/Elektro
	# sprangen dadurch Wiesen-Monster aus den Eltern.
	var kind: int = _pick_random_monster_type()
	print("[BAL][SPLIT] vater=splitter kinder=[%s] kartenfest=true karte=%s" % [
		Rounds.type_name(kind), str(active_map)])
	spawn_monster_at(position + Vector2(-26, 0), kind, true)
	spawn_monster_at(position + Vector2(26, 0), kind, true)

func _xp_factor() -> float:
	# Erd-Mobs ~30 Punkte im Schnitt, Mars ~70, Jungle ~85 -> gleiches Leveltempo
	match active_map:
		# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Zweig bleibt als Daten.
		"jungle":
			return 0.34
		"mars":
			return 0.42
		_:
			return 1.0

func _mini_boss_type() -> int: return _boss_p()._mini_boss_type()

func _biome_boss_type() -> int: return _boss_p()._biome_boss_type()

func _biome_boss_name() -> String: return _boss_p()._biome_boss_name()

func _spawn_boss() -> void: _boss_p()._spawn_boss()
