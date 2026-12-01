# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_events_end.gd"



func _boot_show() -> void:
	# v1.45 (L): EIN Ladebildschirm fuer App-Start und Run-Start. Vorher baute
	# der Boot eine eigene Text-Flaeche (Titel + Balken ohne Grafik) - jetzt
	# benutzt er die Flaeche des UI-Managers (Burst, Titel mit Kontur, Panel,
	# Held) und nur der Balken/Status kommt aus dem Boot.
	_boot_t0 = Time.get_ticks_msec()
	var ui = get_node_or_null("CanvasLayer/UIManager")
	if ui != null and ui.has_method("build_boot_screen"):
		ui.call("build_boot_screen")
		print("[BOOT][UI] flaeche=geteilt boot=true balken=(720,28) quelle=ui_manager._build_load_screen")
		print("[BUILD] icon=icon146c_6.png quelle=res://icon.png px=1024 version=%s build=%d" % [APP_VERSION, APP_BUILD])
		return
	# Rueckfall (kein UI-Manager): schlichte Text-Flaeche, damit der Boot nie
	# ohne Anzeige laeuft.
	_boot_layer = CanvasLayer.new()
	_boot_layer.name = "BootLayer"
	_boot_layer.layer = 250
	add_child(_boot_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.06, 0.11, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boot_layer.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boot_layer.add_child(center)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	center.add_child(col)
	var t := Label.new()
	t.text = "COMIC SHOOTER"
	t.add_theme_font_size_override("font_size", 64)
	t.add_theme_color_override("font_color", Color(1.0, 0.85, 0.15))
	t.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	_boot_bar = ProgressBar.new()
	_boot_bar.name = "BootBar"
	_boot_bar.max_value = 100.0
	_boot_bar.show_percentage = false
	_boot_bar.custom_minimum_size = Vector2(720, 28)
	col.add_child(_boot_bar)
	_boot_label = Label.new()
	_boot_label.text = "Lade ..."
	_boot_label.add_theme_font_size_override("font_size", 24)
	_boot_label.add_theme_color_override("font_color", Color(0.86, 0.90, 0.94))
	_boot_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_boot_label)
	print("[BOOT][UI] flaeche=eigene boot=true (kein UI-Manager)")

func _boot_hide() -> void:
	var ui = get_node_or_null("CanvasLayer/UIManager")
	if _boot_layer == null and ui != null and ui.has_method("hide_boot_screen"):
		ui.call("hide_boot_screen")
		print("[LOAD][FADE] dauer=0.25 quelle=boot geteilt=true")
		_boot_bar = null
		_boot_label = null
		return
	if _boot_layer != null and is_instance_valid(_boot_layer):
		_boot_layer.queue_free()
	_boot_layer = null
	_boot_bar = null
	_boot_label = null

func _boot_set(frac: float, txt: String) -> void:
	if _boot_bar != null:
		_boot_bar.value = clampf(frac, 0.0, 1.0) * 100.0
	if _boot_label != null:
		_boot_label.text = txt
	var ui = get_node_or_null("CanvasLayer/UIManager")
	if ui != null and ui.has_method("boot_progress"):
		ui.call("boot_progress", frac, txt)

# Arbeitet Texturen und Musik Haeppchen fuer Haeppchen ab (je Frame eins).
func _boot_all() -> Dictionary:
	var total: int = SoundManager.sfx_remaining() + TextureManager.boot_remaining() + SoundManager.music_remaining() + 2
	var done: int = 0
	var haeppchen: int = 0
	var max_block: int = 0
	var max_name: String = ""
	# --- SFX-Bank ---
	while not SoundManager.sfx_done:
		var ts: int = Time.get_ticks_msec()
		var fs: bool = SoundManager.sfx_next()
		var dts: int = Time.get_ticks_msec() - ts
		if dts > max_block:
			max_block = dts
			max_name = "sfx"
		haeppchen += 1
		done += 1
		_boot_set(float(done) / float(maxi(1, total)), "Klaenge %d/%d" % [done, total - 2])
		if fs:
			break
		await get_tree().process_frame
	# --- Texturen ---
	var tex_total: int = total - SoundManager.music_remaining() - 2
	while not TextureManager.boot_done:
		var t0: int = Time.get_ticks_msec()
		var fertig: bool = TextureManager.boot_next()
		var dt: int = Time.get_ticks_msec() - t0
		if dt > max_block:
			max_block = dt
			max_name = "tex"
		haeppchen += 1
		done += 1
		_boot_set(float(done) / float(maxi(1, total)), "Texturen %d/%d" % [done, tex_total])
		if fertig:
			break
		await get_tree().process_frame
	# --- Musik ---
	while not SoundManager.music_done:
		var t1: int = Time.get_ticks_msec()
		var fertig2: bool = SoundManager.music_next()
		var dt2: int = Time.get_ticks_msec() - t1
		if dt2 > max_block:
			max_block = dt2
			max_name = "musik"
		haeppchen += 1
		done += 1
		_boot_set(float(done) / float(maxi(1, total)), "Musik %d/%d" % [done, total - 2])
		if fertig2:
			break
		await get_tree().process_frame
	_boot_set(0.99, "Oberflaeche ...")
	await get_tree().process_frame
	print("[BOOT] haeppchen=%d max_block_ms=%d (grösster Block: %s) bis_hier_ms=%d" % [
		haeppchen, max_block, max_name, Time.get_ticks_msec() - _boot_t0])
	return { "haeppchen": haeppchen, "max_block_ms": max_block }

func _ready():
	# Runde 50: Der GM muss bei get_tree().paused=true WEITERLAUFEN, damit
	# der LAN-Sync nicht stehen bleibt (Upgrade-Fenster des Hosts).
	# Kinder erben sonst ALWAYS -> Spielwelt explizit auf PAUSABLE setzen.
	process_mode = Node.PROCESS_MODE_ALWAYS
	ysort.process_mode = Node.PROCESS_MODE_PAUSABLE
	camera.process_mode = Node.PROCESS_MODE_PAUSABLE
	monster_spawner.process_mode = Node.PROCESS_MODE_PAUSABLE
	print("[LAN][BOOT] process_mode gesetzt (GM=ALWAYS, Welt=PAUSABLE)")
	# Runde 137 (P2): Boot-Phasen messen - der eigentliche Startkosten-Fresser
	var _bt: int = Time.get_ticks_msec()
	print("[BOOT][0] _ready start ms=%d tex_keys=%d" % [_bt, TextureManager.textures.size()])
	# v1.43 (S6.1/S6.2): Erst der Ladebildschirm mit Fortschritt, dann die
	# schwere Arbeit in Haeppchen. Vorher blockierte der Start mehrere Sekunden
	# am Stueck - fuer den Spieler sah das wie ein Absturz aus.
	_boot_show()
	await _boot_all()
	_boot_hide()
	print("[BOOT][0b] haeppchen fertig ms=%d" % (Time.get_ticks_msec() - _bt))
	# v1.43 (S6.2): Die Oberflaeche wird erst jetzt gebaut - sie braucht alle
	# Starttexturen. Vorher lief das in ui_manager._ready und blockierte mit.
	ui_manager.call("build_ui")
	print("[BOOT][0c] ui gebaut ms=%d" % (Time.get_ticks_msec() - _bt))
	if OS.get_environment("COMIC_LANTEST") != "":
		_lan_diag_hook()
	_load_high_score()
	_load_profile()
	_load_role()
	print("[SHOP][BOOST-ENTFERNT] eintraege=7 quellen=3 grund=v148_keine_run_boosts")
	print("[BOOT][1] profil+highscore ms=%d" % (Time.get_ticks_msec() - _bt))
	_load_scenes()
	print("[BOOT][2] szenen geladen ms=%d" % (Time.get_ticks_msec() - _bt))
	ui_manager.register_references(self, null)
	# v1.93: gm_lobby als Kind-Node registrieren (Host-Referenz = self).
	lobby = Gm_lobby.new()
	lobby.set("host", self)
	add_child(lobby)
	print("[LOBBY][BOOT] modul registriert host_ok=%s" % str(lobby.get("host") != null))
	# v1.93: Couch-Lobby-Glue (zeigt LobbyScreen/LobbyHandy), falls vorhanden.
	if ResourceLoader.exists("res://scripts/ui/overlays/couch_lobby_ui.gd"):
		couch_ui = load("res://scripts/ui/overlays/couch_lobby_ui.gd").new()
		couch_ui.set("gm", self)
		add_child(couch_ui)
		print("[LOBBY][BOOT] couch_ui registriert")
	else:
		print("[LOBBY][BOOT] couch_ui fehlt (noch nicht gebaut)")
	# Runde 60: Debug-Fenster (F9) - Charakter-Vorschau, Weltwechsel, Freischalten
	debug_panel = load("res://scripts/debug_panel.gd").new()
	add_child(debug_panel)
	debug_panel.call("setup", self)
	print("[BOOT][3] debug_panel ms=%d" % (Time.get_ticks_msec() - _bt))
	ui_manager.connect("upgrade_chosen", Callable(self, "_on_upgrade_chosen"))
	# Runde 136 (H1): Tipp auf den Toast oeffnet erst die Karten
	ui_manager.connect("upgrade_toast_tapped", Callable(self, "_on_upgrade_toast_tapped"))
	_setup_initial_state()
	_setup_post_process()
	ui_manager.set_fps_label(debug_fps)
	# LAN-/Co-op-Signale (muss in _ready passieren!)
	NetManager.run_start_signal.connect(_on_lan_run_start)
	NetManager.spectator_received.connect(_on_net_spectator)
	NetManager.partner_state.connect(_on_partner_state)
	NetManager.partner_left.connect(_on_partner_gone)
	NetManager.peer_joined.connect(_on_peer_joined_coop)
	NetManager.coop_init_received.connect(_on_coop_init)
	NetManager.hit_requested.connect(_on_net_hit_request)
	NetManager.wave_state_received.connect(_on_net_wave_state)
	NetManager.chest_open_request_received.connect(_on_chest_open_request)
	NetManager.world_synced.connect(_on_world_synced)
	NetManager.mobs_synced.connect(_on_mobs_synced)
	NetManager.downed_state_received.connect(_on_downed_state)
	NetManager.revive_request_received.connect(_on_revive_request)
	NetManager.busy_received.connect(_on_busy_received)
	ui_manager.revive_hold_changed.connect(_on_revive_hold)
	NetManager.items_synced.connect(_on_items_synced)
	NetManager.shot_synced.connect(_on_shot_synced)
	NetManager.round_synced.connect(_on_round_synced)
	NetManager.pause_synced.connect(_on_net_pause)
	NetManager.lobby_settings_received.connect(_on_lobby_settings)
	# v1.70 (E6): Runden-Shop
	NetManager.round_shop_open_received.connect(_on_round_shop_open)
	NetManager.round_shop_state_received.connect(_on_round_shop_state)
	NetManager.round_buy_requested.connect(_on_round_buy_request)
	NetManager.enemy_shot_synced.connect(_on_enemy_shot)
	NetManager.coop_game_over.connect(_on_coop_game_over)
	NetManager.remote_input_received.connect(_on_remote_input)
	NetManager.coop_profile_received.connect(_on_coop_profile)
	NetManager.lobby_changed.connect(_on_lobby_changed)
	NetManager.peer_left.connect(_on_peer_left)
	NetManager.players_synced.connect(_on_players_synced)
	NetManager.shop_state_received.connect(_on_net_shop_state)
	NetManager.shop_buy_requested.connect(_on_net_shop_buy)
	NetManager.shop_offers_received.connect(_on_net_shop_offers)
	NetManager.shop_ready_received.connect(_on_net_shop_ready)
	NetManager.ping_received.connect(_on_net_ping)
	# Runde 49: LAN-Sync fuer Upgrade-Fenster, Upgrades, Game-Over, Revive
	NetManager.upgrade_options_received.connect(_on_net_upgrade_options)
	NetManager.upgrade_choice_received.connect(_on_net_upgrade_choice)
	NetManager.upgrade_applied_received.connect(_on_net_upgrade_applied)
	NetManager.game_over_data.connect(_on_net_game_over_data)
	NetManager.downed_state_received.connect(_on_net_downed_state)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	multiplayer.connected_to_server.connect(_on_net_connected)

func _kamera_aspect_pflegen() -> void:
	# v1.88 (P8): Die Kamera hatte feste Limits (3840x2560) unabhaengig von der
	# Karte. Auf breiten Displays (Handy 20:9) zeigte sie dadurch ueber den
	# Kartenrand - eine Seite war "zu kurz"/leer. Hier kommt das Limit aus der
	# echten Kartengroesse, und die sichtbare Hoehe bleibt konstant, damit
	# breitere Displays mehr Breite sehen statt zu verzerren.
	if camera == null or not is_instance_valid(camera):
		return
	var mg = map_generator
	if mg == null or not is_instance_valid(mg):
		return
	var ts: int = int(mg.get("tile_size"))
	var ms = mg.get("map_size")
	if ts <= 0 or not (ms is Vector2):
		return
	var w: float = (ms as Vector2).x * float(ts)
	var h: float = (ms as Vector2).y * float(ts)
	if w < 64.0 or h < 64.0:
		return
	var neu := Vector4(0.0, 0.0, w, h)
	if neu != _kam_limit_gesetzt:
		_kam_limit_gesetzt = neu
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = int(w)
		camera.limit_bottom = int(h)
		var vp0: Vector2 = get_viewport().get_visible_rect().size
		print("[KAM][LIMIT] karte=%.0fx%.0f kachel=%d viewport=%s aspect=%.2f" % [
			w, h, ts, str(vp0), vp0.x / maxf(1.0, vp0.y)])
	# Sichtbare Hoehe konstant halten (16:9 = zoom 1.6). Bei 20:9 sieht man damit
	# mehr Breite, nichts wird angeschnitten.
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ziel: float = clampf(vp.y / 1080.0 * 1.6, 1.0, 3.2)
	if absf(float(camera.zoom.x) - ziel) > 0.01:
		camera.zoom = Vector2(ziel, ziel)
		print("[KAM][ASPECT] viewport=%s zoom=%.2f sichtbar=%.0fx%.0f" % [
			str(vp), ziel, vp.x / ziel, vp.y / ziel])

func _process(delta: float) -> void:
	# v1.88 (B188-1): Host-Lobby haemmert die Run-Texturen in Haeppchen vor
	# (ein Schritt pro Frame). Waehrend des Wartens auf Handys und im Menü ist
	# das unbezahlbar; spaetestens beim Runstart greift der synchrone Finalis.
	if mp_aktiv() and NetManager.mp_ref.call("ist_server") and not TextureManager.run_fertig():
		if current_state == GameState.MENU or current_state == GameState.LOBBY:
			TextureManager.run_next()
	# v1.88 (P8): Kamera an Karte und Seitenverhältnis binden.
	_kamera_aspect_pflegen()
	# v1.87: Controller-HUD auf dem Handy alle 250 ms nachziehen.
	if _handy_hud != null and is_instance_valid(_handy_hud):
		var jetzt: int = Time.get_ticks_msec()
		if jetzt - _handy_hud_tick >= 250:
			_handy_hud_tick = jetzt
			_handy_hud_aktualisieren()
	# v1.83: neuer Kern - Positionen der Figuren kommen aus MpNet.
	if NetManager.mp_modus:
		_mp_sync()
	# v1.43 (S6.5): Laufzeit-Beleg auf dem Geraet - alle 30 s eine Zeile
	if current_state == GameState.PLAYING:
		_perf_lauf_s += delta
		_perf_tick += delta
		if _perf_tick >= 10.0:
			_perf_tick = 0.0
			print("[PERF][GERAET] fps=%d lauf_s=%.0f abgestuerzt=false" % [
				Engine.get_frames_per_second(), _perf_lauf_s])
	if current_state != GameState.PLAYING:
		return
	_boss_phase_tick()
	# v1.84 (S4): Im Handy-Shop laeuft die Welt weiter. Die Shop-Uhr darf deshalb
	# NICHT am globalen Pause haengen (der alte Pfad tat genau das).
	if mp_aktiv() and in_shop:
		_tick_shop_offen(delta)
	# Runde 50: Bei pausiertem Spiel (Upgrade-Fenster) laeuft NUR der
	# Netzwerk-Sync weiter - die Simulation wird uebersprungen.
	# Vorher stoppte _process komplett, der Client bekam keine Snapshots
	# mehr und die Welt fror ein (FPS blieben stabil).
	if get_tree().paused:
		# Runde 52: Der Shop pausiert die Welt. Timer und Wellen-Zustand
		# muessen trotzdem weiterlaufen - sonst schliesst der Shop nie
		# von selbst und der Client erfaehrt nie, dass er offen ist.
		if in_shop and current_state == GameState.PLAYING:
			shop_time -= delta
			ui_manager.update_wave_label(wave, coins, true, shop_time, wave_remaining)
			if coop_host:
				_net_wave_t += delta
				if _net_wave_t >= 0.25:
					_net_wave_t = 0.0
					NetManager.h_send_wave_state(wave, in_shop, shop_time, wave_remaining, coins, game_mode)
					_send_shop_state()
			if shop_time <= 0.0:
				_sdiag("TIMEOUT", "Shop-Zeit abgelaufen -> naechste Welle")
				_next_wave(true)
				return
		if coop_client:
			_coop_client_tick(delta)
		elif coop_host:
			_coop_host_tick(delta)
		if lan_mode:
			_ldiag_th("PAUSED", 1.0, "Spiel pausiert - nur Sync laeuft, Welt steht")
		return
	_arrow_tick += 1.0
	if _arrow_tick >= 0.2:           # Runde 33: 5x/s statt pro Frame
		_arrow_tick = 0.0
		_tick_force_fields(delta)      # Runde 38: wandernde Kraftfelder
	if lan_mode and not downed.is_empty():
			_tick_downed(delta)      # Runde 34: Aufweck-/Game-Over-Timer
	_update_target_arrow()   # Runde 31: Pfeil zum letzten Wellen-Monster
	# Kamera folgt Midpoint der Spieler (V4-Fix bleibt: Camera nicht unter Player)
	# Kamera: Client folgt dem eigenen Helden, Host/Duo der Gruppe
	# Runde 51: Als Zuschauer folgt die Kamera dem ueberlebenden Partner
	var cam_tgt: Node2D = null
	if bool(spectator.get(int(my_slot), false)):
		var al: Array = _alive_slots()
		if not al.is_empty():
			cam_tgt = players.get(int(al[0]), null)
	if cam_tgt != null and is_instance_valid(cam_tgt):
		camera.global_position = cam_tgt.global_position
	elif coop_client:
		if is_instance_valid(player):
			camera.global_position = player.global_position
	elif (duo_mode or coop_host) and player_nodes().size() > 1:
		camera.global_position = player_centroid()
	elif role_bildschirm:
		# v1.94 (Couch/Bildschirm): Kamera auf die GRUPPE zentrieren, nicht auf Slot 1
		# (sonst erscheint der Handy-Spieler am falschen Ort und Geschosse ausserhalb des Bilds).
		camera.global_position = player_centroid() if player_nodes().size() >= 1 else _kamera_ziel()
		if Engine.get_physics_frames() % 120 == 0:
			var _pp: Vector2 = player_centroid()
			print("[COUCH][KAM] cam=(%.0f,%.0f) spieler=(%.0f,%.0f) d=%.1f n=%d" % [
				camera.global_position.x, camera.global_position.y, _pp.x, _pp.y,
				camera.global_position.distance_to(_pp), player_nodes().size()])
	elif is_instance_valid(player):
		camera.global_position = player.global_position
	else:
		# v1.83 (Couch): Bildschirm-Modus ohne lokalen Spieler - die Kamera folgt
		# dem ersten verbundenen Handy (oder der Kartenmitte).
		camera.global_position = _kamera_ziel()

	# --- Co-op: Host simuliert + sendet, Client rendert + sendet Input ---
	if coop_client:
		_coop_client_tick(delta)
		return
	if coop_host:
		_coop_host_tick(delta)

	# Combo-Fenster
	if combo_count > 0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0
			ui_manager.update_combo(0, 1.0)
	# --- LAN: Partnerposition interpolieren + eigenen Zustand senden ---
	# Runde 50: Im Co-op-Modus macht das h_send_players (15 Hz, alle Slots).
	# Der alte Einzelpartner-Sync lief zusaetzlich mit 15 Hz -> doppelte
	# Bandbreite. Nur noch im Legacy-LAN (ohne coop) aktiv.
	if lan_mode and not coop_host and not coop_client:
		if is_instance_valid(partner_node):
			# Runde 49: Zeitbasierte Interpolation statt fester Rate
			# (framerate-unabhaengig) + Extrapolation aus der letzten
			# Geschwindigkeit, damit der Partner bei Paketverlust nicht
			# stehen bleibt. Das war die Ursache des Rubber-Banding.
			var w: float = 1.0 - exp(-18.0 * delta)
			var goal: Vector2 = partner_target + partner_velocity * partner_pred_time
			partner_node.position = partner_node.position.lerp(goal, clampf(w, 0.0, 1.0))
			partner_pred_time = maxf(0.0, partner_pred_time - delta)
		if is_instance_valid(player) and NetManager.has_partner():
			_net_acc += delta
			if _net_acc >= 1.0 / NetManager.SEND_HZ:
				_net_acc = 0.0
				NetManager.send_partner_state(
					player.global_position,
					player.call("get_health"),
					player.call("get_max_health"),
					player.call("get_weapon_name"),
					player.call("get_aim_degrees"),
					player.call("get_shield"))
		if NetManager.is_host and current_state == GameState.PLAYING:
			_net_wave_t += delta
			if _net_wave_t >= 0.25:
				_net_wave_t = 0.0
				NetManager.h_send_wave_state(wave, in_shop, shop_time, wave_remaining, coins, game_mode)
				_send_shop_state()      # Runde 33: eigene Muenzen/Level des Clients

	# --- Buffs (Freeze / Rapid) ---
	if freeze_time > 0.0:
		var war_an: bool = freeze_time > 0.0
		freeze_time = maxf(0.0, freeze_time - delta)
		if war_an and freeze_time <= 0.0:
			print("[EFFEKT][FREEZE] abgelaufen=true zurueck=true (Eis-Tint faellt bei allen Gegnern)")
	if rapid_time > 0.0:
		rapid_time = maxf(0.0, rapid_time - delta)
	if gold_time > 0.0:
		gold_time = maxf(0.0, gold_time - delta)
	var buff_mult := RAPID_COOLDOWN_MULT if rapid_time > 0.0 else 1.0
	for p in player_nodes():
		p.buff_cooldown_mult = buff_mult
	ui_manager.update_buffs(rapid_time, freeze_time, gold_time)

	# --- RUNDEN-Modus (v1.40) ---
	if game_mode == 2:
		if not get_tree().paused:
			_rm().process_round(delta)

	# --- Zufalls-Events (Monstersturm, Elitewelle, Lootregen, Froststurm, Goldrausch) ---
	event_timer -= delta
	if event_timer <= 0.0:
		event_timer = randf_range(45.0, 75.0)
		_trigger_random_event()

	# Boss-Regel (G3): nur im Endlos-Modus ueber Zeit, sonst kommen Bosse in Welle 5/10/15...
	# Runde 26: Bossbar immer ausblenden, wenn der Boss nicht mehr existiert
	# Runde 53: Boss-Tod wird am VERSCHWINDEN des Knotens erkannt, nicht
	# ueber einen Timer. Vorher zeigte der Timer 60 s lang "BOSS BESIEGT!",
	# auch wenn nie ein Boss da war.
	# v1.56 (Spec K4): Boss-Phase 2 bei 60 % HP - 1 s unverwundbar, Musterwechsel
	if _boss_active and is_instance_valid(current_boss) and not current_boss.is_queued_for_deletion():
		var hp_now: int = int(current_boss.get("current_health"))
		var hp_max: int = maxi(1, int(current_boss.get("start_hp")))
		if int(current_boss.get_meta("bal_phase", 1)) == 1 and float(hp_now) / float(hp_max) <= 0.60:
			current_boss.set_meta("bal_phase", 2)
			current_boss.set("bal_invuln_until_ms", Time.get_ticks_msec() + 1000)
			# v1.82 (B2-Fix): NICHT boss_state/boss_timer setzen. Das tat
			# _check_phase2() (state 5 = neues Muster). Je nach Frame-Reihenfolge
			# ueberschrieb diese Zeile den Zustand mit 2 (Beschwoeren) - dann lief
			# das Phase-2-Muster nie. Der Aufruf ist idempotent (return bei phase>=2).
			if current_boss.has_method("_check_phase2"):
				current_boss.call("_check_phase2")
			_bdiag("PHASE", "Boss phase=2 hp=%d/%d (60%% erreicht) unverwundbar=1.0s" % [hp_now, hp_max])
			print("[BAL][BOSS] phase=2 schwelle=0.60 hp=%d/%d unverwundbar=1.0 muster=wechsel" % [hp_now, hp_max])
			ui_manager.show_banner("BOSS · PHASE 2", Color(1.0, 0.35, 0.35))
	if _boss_active and (not is_instance_valid(current_boss) or current_boss.is_queued_for_deletion()):
		var dead_type: String = str(current_boss.get("type")) if is_instance_valid(current_boss) else "?"
		var dead_hp: int = int(current_boss.get("current_health")) if is_instance_valid(current_boss) else -1
		_boss_active = false
		current_boss = null
		ui_manager.hide_boss_bar()
		_boss_defeats += 1
		if chal_active and chal_run != null:
			chal_run.on_boss_killed()
		_bdiag("DEFEAT", "Boss besiegt (#%d type=%s hp=%d map=%s) -> Banner" % [
			_boss_defeats, _boss_last_type, dead_hp, active_map])
		ui_manager.show_banner("BOSS BESIEGT!", Color(0.45, 1.0, 0.55))
		# v1.69 (D2): Erholungsfenster nach dem Boss auch im RUNDEN-Modus -
		# kein Nachschub, Restgegner 40 % langsamer. Belegzeile inklusive.
		if game_mode == 2 and rounds_mode != null:
			rounds_mode.call("boss_erholung", Balance.RUNDEN_ERHOLUNG_NACH_BOSS)
			print("[BAL][BOSS][DRUCK] modus=runden runde=%d adds_gleichzeitig=0 erholung_nach=%.1f" % [
				int(rounds_mode.get("round_no")), Balance.RUNDEN_ERHOLUNG_NACH_BOSS])
		# v1.42 (P4.4): nach dem Boss zurueck zum Rundentrack
		var rn_b: int = _round_no_now()
		if SoundManager.music_sequence and SoundManager.has_method("resume_after_boss"):
			# v1.82 (D2): Im Endlos-Modus laeuft die Reihe weiter statt neu bei
			# game_1 zu beginnen (das war "immer derselbe Titel").
			SoundManager.resume_after_boss()
		else:
			SoundManager.play_music_for_round(maxi(1, rn_b), false)
		# v1.46 (E3): Rueckkehr in den Rundentrack, ohne Aussetzer.
		print("[MUSIK][BOSS] ende=dauer%.1fs zurueck=game_%d" % [
			SoundManager.BOSS_FADE_OUT, ((maxi(1, rn_b) - 1) % 4) + 1])
		_boss_timer = 0.0
	if game_mode == 0:
		# v1.56 (Spec K4/B1): Bosse kommen AUSSCHLIESSLICH aus dem Saegezahn-Spawner
		# (Balance-Kadenz, 2 s Telegraph, keine Adds). Der alte 120-s-Zeittimer
		# setzte einen Boss "aus dem Off" mitten in den Peak - das ist entfernt.
		_boss_timer += delta
		if _boss_timer >= BOSS_INTERVAL:
			_boss_timer = 0.0

func is_corrupted(p: Vector2) -> bool:
	for z in zones:
		if is_instance_valid(z) and z.contains(p):
			return true
	return false

func _load_scenes() -> void:
	player_scene = load("res://scenes/Player.tscn") as PackedScene
	monster_scene = load("res://scenes/Monster.tscn") as PackedScene
	monster_ai_script = load("res://scripts/monster_ai.gd")   # Runde 34: statische Helfer
	chest_scene = load("res://scenes/Chest.tscn") as PackedScene
	item_scene = load("res://scenes/Item.tscn") as PackedScene
	projectile_scene = load("res://scenes/Projectile.tscn") as PackedScene

func _setup_initial_state():
	current_state = GameState.MENU
	score = 0
	# v1.89: WER SPIELT? kommt bei JEDEM Start (Nutzerwunsch 25.11.).
	# Nur Mess-/Testlaeufe (COMIC_ROLE/COMIC_LANTEST) gehen direkt ins Menue,
	# damit Diag-Runs nicht am Rollen-Screen haengen bleiben.
	var _diag_lauf: bool = OS.get_environment("COMIC_ROLE") != "" or OS.get_environment("COMIC_LANTEST") != ""
	if ui_manager != null and ui_manager.has_method("show_role_screen") and not _diag_lauf:
		ui_manager.call("show_role_screen")
	else:
		ui_manager.show_start_screen()
	ui_manager.set_start_score(high_score)
	ui_manager.set_start_gold(gold)
	ui_manager.refresh_level_ui()
	ui_manager.set_mode_label(game_mode)

func start_game_deferred() -> void:
	# v1.42 (P14): erst die Modus-Vorschau zeigen, dann die Welt bauen.
	if ui_manager != null and ui_manager.has_method("show_load_for_run"):
		ui_manager.call("show_load_for_run")
	await get_tree().process_frame
	await get_tree().process_frame
	start_game(false, false)

func start_game(duo: bool = false, lan: bool = false):
	if current_state != GameState.MENU and current_state != GameState.LOBBY:
		return
	# Runde 49: Action-Musik fuer den Run
	SoundManager.play_music_for_round(1, false)
	SoundManager.set_music_volume(music_volume)
	# v1.70 (C2): ENDLOS spielt game_1..game_4 als Reihe (ein Track nach dem
	# anderen), RUNDEN behaelt den Track je Rundennummer.
	SoundManager.set_music_sequence(int(game_mode) == 0)
	print("[MUSIK][MODUS] modus=%d reihe=%s" % [int(game_mode), str(int(game_mode) == 0)])
	duo_mode = duo
	lan_mode = lan
	# Runde 53: Zuschauer-Status eines alten Runs darf nicht ueberleben
	_clear_run()
	# v1.69 (B2) — BUGFIX "Kisten im Runden-Modus":
	# `_clear_run()` raeumt Spieler/Monster, aber NICHT den chest_container.
	# Kisten aus dem vorigen Run (Endlos oder ein Neustart) standen damit im
	# naechsten Run weiter auf der Karte - auch im RUNDEN-Modus, in dem die
	# Platzierung korrekt uebersprungen wurde. Die Kiste war ein Rest, kein
	# neuer Spawn.
	var kisten_alt: int = chest_container.get_child_count() if chest_container != null else 0
	if chest_container != null and kisten_alt > 0:
		for c in chest_container.get_children():
			if is_instance_valid(c):
				c.queue_free()
		print("[CHEST][CLEAR] entfernt=%d grund=run_start modus=%d" % [kisten_alt, game_mode])
	_host_chests = PackedFloat32Array()
	if chest_scene == null:
		chest_scene = load("res://scenes/Chest.tscn") as PackedScene
		print("[CHEST][SCENE] nachgeladen ok=%s" % str(chest_scene != null))
	# v1.71 (A2): Beleg-Verkettung Startseite -> Run. Die Startseite loggt
	# [MENU][GRAD] text=…; hier steht der Wert, der wirklich in den Spawner geht.
	var st_run: String = str(round_difficulty).to_upper() if int(game_mode) == 2 \
		else str(Balance.stufe_von_index(int(difficulty)))
	print("[BAL][STUFE] run modus=%d nutzt=%s" % [int(game_mode), st_run])
	spectator.clear()
	downed.clear()
	downed_time.clear()
	revive_progress.clear()
	_boss_defeats = 0
	current_boss = null
	_boss_active = false
	# Co-op-Rolle: Host simuliert die gemeinsame Welt
	coop_client = false
	coop_host = lan and NetManager.is_host
	# Runde 137 (P2.3): die zweite Texturgruppe JETZT zeichnen (waehrend der
	# Ladebildschirm laeuft), damit im ersten Spielbild keine 1-3 s Pause entsteht.
	TextureManager.call("_ensure_run")
	if coop_host:
		NetManager.coop_role = 1
		_net_seed = randi()
		seed(_net_seed)          # gleiche Karte auf beiden Seiten
		_next_mid = 1
		_next_iid = 1
	current_state = GameState.PLAYING
	score = 0
	player_health = MAX_HEALTH
	combo_count = 0
	combo_timer = 0.0
	xp = 0
	# Runde 49c: 25 -> 60. Vorher brauchte man nur 1-2 Kills
	# pro Level (Monster geben 10-30 Punkte) - zu oft ein Upgrade.
	xp_needed = maxi(20, int(round(60.0 * xp_multiplier())))
	level = 1
	pending_upgrades = 0
	upg_stacks.clear()
	run_xp = 0
	if not season_unlocks.has(active_map):
		season_unlocks[active_map] = ["spring"]
	season_id = planet_season(active_map)
	# Runde 136 (I2): Modus + Pool beim Run-Start protokollieren und im HUD zeigen
	print("[SEASON][MODE] planet=%s modus=%s pool=%s jahreszeit=%s" % [
		active_map, season_mode_of(active_map), str(season_pool(active_map)), season_id])
	print("[MAP][SEASON] planet=%s season=%s modus=%s" % [
		active_map, season_id, season_mode_of(active_map)])
	_update_season_hud()
	_boss_timer = 0.0
	_boss_count = 0
	current_boss = null
	freeze_time = 0.0
	rapid_time = 0.0
	biome_id = str(map_data()["biome"])
	# v1.80 (A4): Der Erd-Sommer ist die Wueste mit Kakteen - die Jahreszeit
	# wechselt also das Biom, nicht nur den Farbton.
	var _saison_biom: String = season_biome(active_map, season_id)
	if _saison_biom != biome_id:
		print("[BIOME][SAISON] planet=%s saison=%s biom=%s -> %s" % [
			active_map, season_id, biome_id, _saison_biom])
		biome_id = _saison_biom
	biome_changes = 0
	# v1.80: Die Jahreszeit MUSS vor dem Biom stehen - set_biome() baut den Boden
	# sofort neu und nimmt dabei den season_id, der noch vom vorigen Run im
	# Generator steht (sonst: Schnee auf Mars, weil dort zuletzt Winter lief).
	map_generator.set_season(season_id, false)
	map_generator.set_biome(biome_id)
	# v1.42 (P9): Biom beim Start, Wechselplan und Trennung von der Jahreszeit
	print("[BIOME][START] map=%s biome=%s saison=%s" % [active_map, biome_id, season_id])
	var _plan_txt: String = _biome_plan_text()
	if _plan_txt != "":
		print("[BIOME][PLAN] map=%s %s" % [active_map, _plan_txt])
	print("[BIOME][TRENNUNG] season=%s biome=%s unveraendert=true" % [season_id, biome_id])
	print("[MAP][WAHL] aktiv=%s modus=%s" % [active_map, season_mode_of(active_map)])
	event_timer = randf_range(40.0, 60.0)
	gold_time = 0.0
	_apply_quality()

	# Karte generieren
	map_generator.generate_map(MAP_COLS, MAP_ROWS, TILE_SIZE, _net_seed)
	# v1.74 (A3): Beim Kartenaufbau KEIN Uebergangsbild - es gibt nichts zu
	# ueberblenden, die Kopie des alten Bodens lag aber ueber der neuen Karte
	# (gemeldeter Schleier bei Erde/Winter).
	map_generator.set_season(season_id, false)
	map_generator.place_planet_obstacles(get_vegetation())
	# v1.78 (B): Mars-Orte (Dach-Tween, Innenraum, Tuer). Muss NACH den Props
	# laufen, damit die Ordnung im YSort stimmt, und VOR den Kisten.
	_orte_aufbauen()
	_volt_felder_aufbauen()
	# v1.72 (A1): Farbe auf die frisch platzierten Props + Bodenbilder aller
	# Jahreszeiten vorberechnen (Wechsel im Run wird damit ein Cache-Treffer).
	map_generator.apply_season_tint()
	# v1.94: Kollisionsliste NACH dem Kartenaufbau neu setzen. setze_waende() lief nur
	# in der Lobby (Karte noch nicht gebaut) -> waende war LEER -> Spieler lief durch
	# Objekte/Waende und Monster klebten. Gleicher _net_seed -> gleiche Liste beidseits.
	if NetManager.mp_modus and NetManager.mp_ref != null and is_instance_valid(NetManager.mp_ref):
		var _koll_neu = load("res://scripts/net/mp/map_kollision.gd")
		if _koll_neu != null:
			var _wl: Array = _koll_neu.aus_karte(map_generator)
			NetManager.mp_ref.call("setze_waende", _wl)
			print("[MP][WAND] nachbau eintraege=%d" % _wl.size())
	if season_mode_of(active_map) != "fixed":
		map_generator.prewarm_seasons(season_pool(active_map))

	# Kisten platzieren - im RUNDEN-Modus gibt es KEINE Kisten auf der Karte (v1.40)
	var kisten_im_run: bool = (game_mode == 2 and chal_active and chal_run != null and bool(chal_run.erlaubt_kisten()))
	if game_mode == 2 and not kisten_im_run:
		# v1.69 (B2): Nachweis, dass im Runden-Modus WIRKLICH keine Kiste steht -
		# inklusive Restbestand aus dem vorigen Run.
		var rest: int = chest_container.get_child_count() if chest_container != null else -1
		for c in (chest_container.get_children() if chest_container != null else []):
			if is_instance_valid(c):
				c.queue_free()
		print("[WAVE][KISTE] erlaubt=false aufrufe=0 felder=0 (platzierung uebersprungen) rest_entfernt=%d" % rest)
	else:
		_place_chests()
		if kisten_im_run:
			print("[CHAL][REGEL] id=sammler kisten_erlaubt=true quelle=run_map")
		print("[CHEST][ZAHL] modus=%d platzierung=true kisten=%d" % [
			game_mode, chest_container.get_child_count() if chest_container != null else -1])

	# Wellen-Modus: kein Dauer-Spawner, stattdessen Wellen + Shop
	coins = 0
	slot_coins.clear()
	slot_coins[my_slot] = 0
	shop_ready.clear()
	wave = 0
	in_shop = false
	shop_time = 0.0
	wave_active = false
	_wave_upgrade_hint_shown = false
	ui_manager.hide_shop()
	ui_manager.hide_upgrade_cards()
	if game_mode == 2:
		monster_spawner.stop_spawning()
		ui_manager.update_wave_label(0, 0, false, -1.0, 0)
		ui_manager.set_wave_icons(false, false)
	else:
		ui_manager.update_wave_label(0, 0, false, -1.0, 0)

	# Monster-Spawning starten (im Wellen-/Runden-Modus uebernimmt der Wellen-Manager)
	if game_mode == 0:
		monster_spawner.start_spawning(FIRST_WAVE_DELAY, MONSTER_SPAWN_INTERVAL, self)
	else:
		monster_spawner.stop_spawning()

	# --- Spieler erstellen (Runde 10: bis zu 4 Slots) ---
	players.clear()
	my_slot = 1
	if coop_host:
		var hslots := NetManager.occupied_slots()
		# v1.83 (Couch): `occupied_slots()` enthaelt beim Host immer Slot 1.
		# Im Bildschirm-Modus faellt der weg - dort spielt niemand lokal.
		if role_bildschirm:
			hslots = hslots.filter(func(x): return int(x) != 1)
		if hslots.is_empty():
			hslots = [] if role_bildschirm else [1]
		_build_slot_profiles()
		for s in hslots:
			var ist_lokal: bool = int(s) == 1 and not role_bildschirm
			_spawn_slot_player(int(s), not ist_lokal, false)
	else:
		# v1.94 (Couch): Im Bildschirm-Modus gibt es KEINEN lokalen Slot-1-Spieler -
		# der Bildschirm ist nur Anzeige. Sonst spawnt eine Standard-Figur, die
		# mitspielt und stirbt ("Spieler 1 tot") und gar nicht zur Runde gehoert.
		if not role_bildschirm:
			_spawn_slot_player(1, false, false)
			if duo_mode:
				_spawn_slot_player(2, false, false)
		# Couch-Bildschirm: KEINE festen Slots (1/2) - die echten Handy-Slots
		# werden beim Beitritt ueber spieler_verbunden -> _spawn_slot_player(slot) erzeugt.
	player = player_for_slot(1)
	player2 = player_for_slot(2)
	for _p in player_nodes():
		_p.aim_assist = aim_assist
	if duo_mode and is_instance_valid(player2):
		ui_manager.register_references2(player2)
	# Hinweis: health_changed/player_died werden bereits in _spawn_slot_player()
	# verbunden — hier NICHT nochmal (sonst "signal already connected"-Fehler).

	# Korruptionszonen (3 wandernde Felder)
	for z in zones:
		if is_instance_valid(z):
			z.queue_free()
	zones.clear()
	_host_zones = PackedFloat32Array()
	# v1.81 (Nutzerwunsch): Die lila Korruptionszonen passen nicht mehr ins Spiel.
	# Sie wurden bisher auf jeder Karte zweimal erzeugt. Zum Wiedereinschalten
	# einfach wieder 2 setzen.
	var num_zones: int = 0
	var zone_positions = map_generator.get_random_walkable_positions(num_zones, 12)
	for pos in zone_positions:
		var zone = ZONE_SCENE.new()
		var zr := randf_range(260.0, 380.0)
		zone.setup(pos, zr)
		ysort.add_child(zone)
		zones.append(zone)
		_host_zones.append(pos.x)
		_host_zones.append(pos.y)
		_host_zones.append(zr)

	# UI registrieren
	ui_manager.register_references(self, player)
	# v1.83 (Couch): Im Bildschirm-Modus wird die Spieler-HUD ausgeblendet.
	ui_manager.call("set_bildschirm_modus", role_bildschirm)
	ui_manager.set_duo(duo_mode)
	# v1.48 (A1): Startwerte belegen - beide Modi muessen identisch starten
	if is_instance_valid(player):
		print("[RUN][START] modus=%d hp=%d schild=%d tempo=%.2f schaden=%.2f" % [
			game_mode, int(player.max_health), int(player.shield),
			float(player.speed_mult), float(player.damage_mult)])

	# Kamera folgt Spieler (Camera bleibt Kind von Main -> überlebt Player-Tod, V4)
	# v1.83 (Couch): Im Bildschirm-Modus gibt es keinen lokalen Spieler - dann
	# folgt die Kamera dem ersten Handy bzw. der Kartenmitte.
	if role_bildschirm:
		camera.global_position = player_centroid() if player_nodes().size() >= 1 else _kamera_ziel()
	else:
		camera.global_position = player.position if is_instance_valid(player) else _kamera_ziel()
	camera.make_current()

	# UI anzeigen
	ui_manager.show_hud()
	# v1.83 (Couch): Im Bildschirm-Modus gibt es keinen lokalen Spieler - alle
	# Spieler-HUD-Aufrufe haengen an einem Guard, sonst bricht start_game ab.
	if is_instance_valid(player):
		ui_manager.update_health(player.call("get_health"), player.call("get_max_health"), 1)
		if duo_mode:
			ui_manager.update_health(MAX_HEALTH, MAX_HEALTH, 2)
		ui_manager.update_score(score)
		ui_manager.update_xp(1, 0, 25)
		ui_manager.update_combo(0, 1.0)
	else:
		print("[COUCH][RUN] host ohne lokalen spieler - spieler-hud uebersprungen")
	if lan_mode:
		ui_manager.set_duo(false)
		ui_manager.set_ping_visible(true)      # Runde 34: Ping-Knopf im Mehrspieler
		print("LAN: Run gestartet (Host=", NetManager.is_host, ", Partner=", NetManager.has_partner(), ")")
	# Waffen-HUD (G2) + Buff-Anzeige initialisieren
	if is_instance_valid(player):
		ui_manager.refresh_weapon_hud(player.call("get_owned_weapons"), player.call("get_weapon_key"))
		# Runde 63: Trank/Bombe-Beschriftung sofort setzen - vorher stand beim
		# Start auf beiden Knoepfen "TRANK x0".
		ui_manager.refresh_utility_hud(player.utilities, player.call("get_weapon_key"))
		ui_manager.update_buffs(0.0, 0.0)
	# Eigenes Profil auf den Helden anwenden
	_apply_profile()
	if coop_client and not coop_host:
		NetManager.c_send_profile(p_name, p_color, p_hat, p_rig)
	# v1.40: RUNDEN-Modus - Startherzen je Schwierigkeit, dann Runde 1
	if game_mode == 2:
		_rm().reset(round_difficulty)
		if chal_active and chal_run != null:
			chal_run.start(self)
			ui_manager.call("set_challenge_hud", str(chal_run.hud_text()))
		else:
			ui_manager.call("hide_challenge_hud")
		_rm().start_round()
	# v1.42 (P14): Ladebild nach dem Weltaufbau ausblenden (min. 0,8 s sichtbar)
	if ui_manager != null and ui_manager.has_method("hide_load_after_run"):
		ui_manager.call("hide_load_after_run")

func _spawn_slot_player(slot: int, is_remote_driven: bool, is_remote_ctrl: bool) -> Node:
	# v1.98 (B196-9): IDEMPOTENT. Drei Pfade rufen fuer denselben Slot:
	# game_manager.gd (Run-Start), gm_mp_sync.gd:246, gm_mp_sync.gd:483.
	# Vorher erzeugte JEDER Aufruf einen neuen Node; der alte wurde nur per
	# queue_free() (Frame-Ende) entfernt -> zwei Figuren gleichzeitig im
	# ysort. players[slot] zeigte auf den neuen, das sichtbare Rig blieb
	# stehen, der unsichtbare Schuetze feuerte von der Kartenmitte.
	# Nutzer seit Tagen: "er schiesst aber der spieler ist unsichtbar".
	var vorhanden = players.get(slot, null)
	if vorhanden != null and is_instance_valid(vorhanden) \
			and int(vorhanden.get("health")) > 0 and not bool(vorhanden.get("downed")):
		vorhanden.set("remote_driven", is_remote_driven)
		vorhanden.set("remote_controlled", is_remote_ctrl)
		print("[COOP][SPAWN] slot=%d idempotent=true figuren=%d" % [slot, _zaehle_figuren()])
		return vorhanden
	var old = players.get(slot, null)
	if old != null and is_instance_valid(old):
		if old.player_died.is_connected(Callable(self, "_on_player_died")):
			old.player_died.disconnect(Callable(self, "_on_player_died"))
		old.queue_free()
		print("[COOP][SPAWN] Alter Spieler fuer Slot %d entfernt" % slot)
	players.erase(slot)
	var p = player_scene.instantiate()
	p.max_health = int(diff_data()["hearts"])
	p.health = p.max_health
	p.player_id = slot
	p.gm = self
	p.remote_driven = is_remote_driven
	p.remote_controlled = is_remote_ctrl
	p.position = map_generator.get_center() + Vector2(74.0 * float(slot - 1), 0.0)
	ysort.add_child(p)
	# v1.78 (B): Startpunkt nie in einem Gebaeude-Innenraum (nutzt `p`, weil die
	# Fassade `player` erst nach dieser Funktion setzt).
	if slot == 1 and orte != null and is_instance_valid(orte):
		var _sp: Vector2 = p.position
		if bool(orte.call("ist_gesperrt", _sp)):
			var _e: Dictionary = orte.call("ort_an", _sp)
			var _rr: Rect2 = _e.get("rect", Rect2(_sp, Vector2.ZERO))
			p.position = _rr.position + Vector2(_rr.size.x * 0.5, _rr.size.y + 90.0)
			print("[ORT][SPAWN] spieler_aus_ort=true ort=%s neu=%s" % [
				str(_e.get("id", "?")), str(p.position.round())])
	p.connect("health_changed", Callable(self, "_on_slot_health").bind(slot))
	p.connect("player_died", Callable(self, "_on_player_died"))
	players[slot] = p
	print("[COOP][SPAWN] slot=%d neu=true figuren=%d" % [slot, _zaehle_figuren()])
	var pr := _slot_texture_profile(slot)
	p.call("apply_profile", int(pr["color"]), int(pr["hat"]), int(pr.get("rig", 0)))
	return p

func _zaehle_figuren() -> int:
	# Beleg fuer B196-9: wie viele Figuren liegen WIRKLICH im ysort?
	if ysort == null or not is_instance_valid(ysort):
		return -1
	var n: int = 0
	for c in ysort.get_children():
		if c is CharacterBody2D:
			n += 1
	return n

func _on_slot_health(new_health: int, slot: int) -> void:
	var p = players.get(slot, null)
	var mx := MAX_HEALTH
	var wpn := ""
	var sh := 0
	if is_instance_valid(p):
		mx = p.call("get_max_health")
		wpn = str(p.call("get_weapon_name"))
		sh = int(p.call("get_shield"))
	if slot == my_slot:
		player_health = new_health
		ui_manager.update_health(new_health, mx, 1)
	else:
		ui_manager.update_partner_slot(slot, new_health, mx, wpn, sh, str(_slot_texture_profile(slot)["name"]))

func _place_chests():
	_host_chests = PackedFloat32Array()
	var chest_cnt := maxi(4, int(round(float(NUM_CHESTS) * get_loot_mult())))
	var positions = map_generator.get_random_walkable_positions(chest_cnt, 5)
	for pos in positions:
		var chest = chest_scene.instantiate()
		chest.position = pos
		chest.connect("item_spawned", Callable(self, "_on_chest_item_spawned"))
		chest.connect("chest_opened", Callable(self, "_on_run_chest_opened"))
		chest.gm = self
		var cr := randf()
		var crar := "common"
		if cr >= 0.90:
			crar = "epic"
		elif cr >= 0.60:
			crar = "rare"
		chest.call("set_rarity", crar)
		chest_container.add_child(chest)
		_host_chests.append(pos.x)
		_host_chests.append(pos.y)

func _on_run_chest_opened() -> void:
	# v1.45 (C8): SAMMLER zaehlt Kisten, die im Run geoeffnet wurden.
	if chal_active and chal_run != null:
		chal_run.on_chest_opened()

func _on_p1_health(new_health: int):
	player_health = new_health
	var mx = MAX_HEALTH
	if is_instance_valid(player):
		mx = player.call("get_max_health")
	ui_manager.update_health(new_health, mx, 1)

func _on_p2_health(new_health: int):
	var mx = MAX_HEALTH
	if is_instance_valid(player2):
		mx = player2.call("get_max_health")
	ui_manager.update_health(new_health, mx, 2)

func get_nearest_target(from: Vector2) -> Node2D:
	# Alle Helden (Duo wie 4-Spieler-LAN): Monster jagen den naechsten
	var best: Node2D = null
	var best_d := INF
	for p in player_nodes():
		var d := from.distance_to(p.global_position)
		if d < best_d:
			best_d = d
			best = p
	if best != null:
		return best
	if is_instance_valid(player):
		return player
	return null
