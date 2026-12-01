# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_welt.gd"


# ---------------- Mehrspieler-Helfer (Runde 10) ----------------
func player_nodes() -> Array:
	var out: Array = []
	var keys := players.keys()
	keys.sort()
	for s in keys:
		var p = players[s]
		if is_instance_valid(p):
			out.append(p)
	return out

func local_player() -> Node:
	var p = players.get(my_slot, null)
	if is_instance_valid(p):
		return p
	return player if is_instance_valid(player) else null

func player_for_slot(s: int) -> Node:
	var p = players.get(s, null)
	return p if is_instance_valid(p) else null

func player_centroid() -> Vector2:
	var arr := player_nodes()
	if arr.is_empty():
		return map_generator.get_center()
	var c := Vector2.ZERO
	for p in arr:
		c += p.global_position
	return c / float(arr.size())

func _slot_texture_profile(slot: int) -> Dictionary:
	return slot_profiles.get(slot, { "name": "P%d" % slot, "color": (slot - 1) % 6, "hat": 0 })

# ---------------- LAN-Partner ----------------
func _on_lan_run_start() -> void:
	# Client: Host hat den Run freigegeben -> Co-op-Welt aufbauen
	# v1.61 (C1): Zustandszeile - ohne sie war "Client sieht keine Gegner"
	# nicht von "Client startet gar nicht" zu unterscheiden.
	print("[LAN][RUNSTART] rolle=%s state=%d peers=%d host=%s" % [
		"host" if NetManager.is_host else "client", int(current_state),
		multiplayer.get_peers().size(), str(NetManager.is_host)])
	if current_state != GameState.MENU and current_state != GameState.LOBBY:
		print("[LAN][RUNSTART] ignoriert grund=state_%d" % int(current_state))
		return
	if NetManager.is_host:
		return
	if multiplayer.get_peers().size() < 1:
		print("[LAN][FEHLER] run_start ohne Verbindung - Client bleibt im Menue")
		return
	coop_client = true
	NetManager.coop_role = 2
	my_slot = maxi(2, NetManager.my_slot)
	_build_slot_profiles()
	_pending_client_start = true
	_try_start_coop_client()

# ============================================================
# LOBBY (Runde 10): Host + Clients warten, Host startet
# ============================================================
func start_lan_host(wanted_players: int = 2) -> void:
	# v1.86: Standard ist der neue Kern (mp_net). Der alte NetManager startet nur
	# noch mit COMIC_NET=alt.
	if _kern_aktiv():
		if mp_aktiv():
			return
		var host_err := _mp_starten(true, NetManager.ENET_PORT)
		if host_err != OK:
			_lan_fehler("Host auf Port %d konnte nicht starten (%s)." % [NetManager.ENET_PORT, error_string(host_err)])
			return
		NetManager.stop_scan()
		# v1.88 (B188-1): Run-Texturen als Haepfchen-Queue anlegen. Der Treiber
		# in _process baut sie, waehrend der Host auf Handys wartet - so steht
		# beim Startknopf kein 19-Sekunden-Block und das Handy bleibt verbunden.
		TextureManager.begin_run_steps()
		# v1.86: Der Bildschirm hat keinen Sitz. Mit my_slot=1 hielt er sich fuer
		# Slot 1 und zeigte "DU BIST AUSGESCHIEDEN", sobald die Runde lief.
		my_slot = 0 if role_bildschirm else 1
		current_state = GameState.LOBBY
		_build_slot_profiles()
		_kern_lobby_neu()
		ui_manager.show_lobby(true, 1)
		if lobby != null:
			lobby.call("init_lobby", true)
		if couch_ui != null:
			couch_ui.call("zeigen", true)
		var ip_k: String = str(NetManager.get_local_ip())
		print("[KERN][LOBBY] host=true ip=%s port=%d max=%d" % [ip_k, NetManager.ENET_PORT, wanted_players])
		if ui_manager != null and ui_manager.get("lan_status") != null:
			ui_manager.lan_status.text = "HOST: %s  ·  PORT %d" % [ip_k, NetManager.ENET_PORT]
		return
	var err: String = NetManager.host_game(wanted_players)
	if err != "":
		ui_manager.lan_status.text = err
		return
	NetManager.c_send_lobby_profile("", 0, 0)   # Profile erst im Run
	my_slot = 1
	current_state = GameState.LOBBY
	NetManager.lobby[1]["name"] = p_name
	NetManager.lobby[1]["color"] = p_color
	NetManager.lobby[1]["hat"] = p_hat
	_build_slot_profiles()
	ui_manager.show_lobby(true, 1)
	var host_ip: String = str(NetManager.get_local_ip())
	print("LOBBY: Host gestartet, max ", NetManager.player_count, " Spieler, IP ", host_ip)
	# Runde 108: Der Host muss seine IP SEHEN - sonst kann der andere nicht
	# beitreten. Vorher stand sie nur im Log.
	if ui_manager != null and ui_manager.get("lan_status") != null:
		ui_manager.lan_status.text = "DEINE IP: %s   ·   WARTE AUF MITSPIELER (1/%d)" % [host_ip, NetManager.player_count]
	if ui_manager != null and ui_manager.get("lan_ip_edit") != null:
		ui_manager.lan_ip_edit.placeholder_text = host_ip
	# Runde 85: IP und Port direkt im LAN-Fenster anzeigen, damit der
	# Handy-Spieler sie nur abtippen muss.
	if ui_manager != null and ui_manager.get("lan_status") != null:
		ui_manager.lan_status.text = "HOST: %s  ·  PORT %d" % [NetManager.get_local_ip(), NetManager.ENET_PORT]

func start_lan_join(ip: String, port: int = 0) -> void:
	# v1.86: Der Client verbindet sich ueber den Kern (kein alter NetManager mehr).
	if _kern_aktiv():
		if mp_aktiv():
			return
		kern_server_ip = ip.strip_edges()
		if kern_server_ip.is_empty():
			_lan_fehler("Bitte die IP des Hosts eingeben.")
			return
		var ziel_port := NetManager.ENET_PORT if port == 0 else port
		var err := _mp_starten(false, ziel_port)
		if err != OK:
			_lan_fehler("Verbindung zu %s:%d fehlgeschlagen (%s)." % [kern_server_ip, ziel_port, error_string(err)])
			return
		if ui_manager.lan_status:
			ui_manager.lan_status.text = "Verbinde mit %s:%d ..." % [kern_server_ip, ziel_port]
		return
	# v1.61 (C4): Die Run-Texturen VOR dem Verbindungsaufbau erzeugen. Der
	# Client braucht sie beim Kartenaufbau (Fluss/Ufer/Grund); wurde dort
	# nachgeladen, stand der Main-Thread 3,2 s und ENet warf ihn raus
	# ("Verbindung zum Host verloren"). Hier blockiert es noch vor dem Handshake.
	var _t_pre: int = Time.get_ticks_msec()
	TextureManager.prebuild_run()
	print("[LAN][PREBUILD] run_texturen ms=%d" % (Time.get_ticks_msec() - _t_pre))
	var err: String = NetManager.join_game(ip)
	if err != "":
		ui_manager.lan_status.text = err
		return
	current_state = GameState.LOBBY
	ui_manager.show_lobby(false, 0)
	print("LOBBY: verbinde mit ", ip)

func _on_mp_welcome(slot: int) -> void:
	my_slot = slot
	NetManager.stop_scan()
	current_state = GameState.LOBBY
	ui_manager.show_lobby(false, slot)
	if lobby != null:
		lobby.call("init_lobby", false)
	if couch_ui != null:
		couch_ui.call("zeigen", false)

func _lan_fehler(grund: String) -> void:
	if not ui_manager.lan_panel or not ui_manager.lan_panel.visible:
		ui_manager.show_start_screen()
	ui_manager._open_lan_panel()
	ui_manager.lan_status.text = grund

func _on_mp_fehler(grund: String, kern: Node) -> void:
	if NetManager.mp_ref != kern:
		return
	leave_lobby()
	_lan_fehler(grund)

func leave_lobby() -> void:
	if lobby != null:
		lobby.call("beenden")
	_mp_shop_letzte.clear()
	if is_instance_valid(_handy_shop):
		_handy_shop.queue_free()
		_handy_shop = null
	if is_instance_valid(_handy_hud):
		for panel_name in ["LeftPanel", "RightPanel"]:
			var panel = ui_manager.hud.get_node_or_null(panel_name)
			if panel != null:
				panel.show()
		_handy_hud.queue_free()
		_handy_hud = null
	if ysort != null:
		ysort.visible = true
	coop_client = false
	coop_host = false
	my_slot = 1
	NetManager.leave()
	players.clear()
	slot_profiles.clear()
	slot_ready.clear()
	current_state = GameState.MENU
	ui_manager.hide_lobby()
	if couch_ui != null:
		couch_ui.call("verstecken")
	ui_manager.show_start_screen()

func _build_slot_profiles() -> void:
	# Host- und Client-Sicht: Profile aus der Lobby-Roster ableiten
	slot_profiles.clear()
	slot_ready.clear()
	var my_id := multiplayer.get_unique_id()
	for k in NetManager.lobby.keys():
		var pr: Dictionary = NetManager.lobby[k]
		var slot := int(pr.get("slot", 1))
		var is_me: bool = (int(k) == my_id) if not NetManager.is_host else (int(k) == 1)
		slot_profiles[slot] = {
			"name": p_name if is_me else str(pr.get("name", "P%d" % slot)),
			"color": p_color if is_me else int(pr.get("color", (slot - 1) % 6)),
			"hat": p_hat if is_me else int(pr.get("hat", 0))
		}
		slot_ready[slot] = bool(pr.get("ready", false))

func _on_lobby_changed() -> void:
	if current_state == GameState.LOBBY:
		_build_slot_profiles()
		ui_manager.update_lobby(NetManager.lobby, NetManager.player_count, NetManager.is_host)
	# Im Run: Profile fuer HUD/Texturen aktualisieren
	elif current_state == GameState.PLAYING:
		_build_slot_profiles()
		_apply_slot_profiles()

func _on_peer_left(_id: int) -> void:
	if current_state == GameState.PLAYING:
		ui_manager.show_banner("Mitspieler hat verlassen", Color(1.0, 0.5, 0.4))
	# Runde 104: Slot aufraeumen - vorher blieb die Figur als Geist stehen
	# und der Run lief mit einem toten Partner weiter.
	var removed := 0
	for sl in players.keys():
		if int(sl) == int(my_slot):
			continue
		var p = players[sl]
		if is_instance_valid(p):
			if p.get_parent() != null:
				p.get_parent().remove_child(p)
			p.queue_free()
			removed += 1
		players.erase(sl)
		downed.erase(int(sl))
		downed_time.erase(int(sl))
		revive_progress.erase(int(sl))
		spectator.erase(int(sl))
		var ring = _downed_rings.get(int(sl), null)
		if is_instance_valid(ring):
			ring.queue_free()
		_downed_rings.erase(int(sl))
	print("[LAN] Peer getrennt - %d Partner-Figur(en) entfernt, players=%s" % [removed, str(players.keys())])

func _apply_slot_profiles() -> void:
	for s in players.keys():
		var p = players[s]
		if not is_instance_valid(p):
			continue
		var pr := _slot_texture_profile(s)
		p.call("apply_profile", int(pr["color"]), int(pr["hat"]), int(pr.get("rig", 0)))

func start_lobby_from_menu(wanted_players: int) -> void:
	start_lan_host(wanted_players)

# Host drueckt im Lobby-Fenster START: Clients losschicken + selbst starten
func start_lan_run_as_host() -> void:
	# v1.86: Der neue Kern ist der Standard. Der alte NetManager-Pfad laeuft nur
	# noch mit COMIC_NET=alt.
	if _kern_aktiv():
		if current_state != GameState.LOBBY:
			return
		var handys: int = 0
		var mp = NetManager.mp_ref
		for s in (mp.get("spieler") as Dictionary).keys():
			if int(s) != 1:
				handys += 1
		if handys < 1:
			print("[KERN] START verweigert grund=kein_handy spieler=0")
			return
		print("[KERN][START] handys=%d rolle=%s" % [handys, "bildschirm" if role_bildschirm else "spieler"])
		ui_manager.hide_lobby()
		start_game(false, true)
		# v1.86: Figuren fuer alle verbundenen Handys anlegen (sie waren schon in
		# der Lobby da, also feuert spieler_verbunden nicht mehr).
		for s in (mp.get("spieler") as Dictionary).keys():
			if int(s) == 1 and not players.has(1):
				continue
			if players.has(int(s)):
				continue
			var node = _spawn_slot_player(int(s), true, true)
			if node != null:
				node.set("mp_gesteuert", true)
				print("[KERN][START] figur slot=%d angelegt" % int(s))
		return
	if not NetManager.is_host:
		return
	if current_state != GameState.LOBBY:
		return
	# Runde 99: Ohne Mitspieler darf kein Run starten - sonst laufen beide
	# Seiten als "SOLO/1" mit hp=0 (genau das stand im Log).
	var peers: int = multiplayer.get_peers().size()
	if peers < 1:
		print("[LAN] Warte auf Mitspieler: 1/2 - Run noch nicht gestartet")
		if ui_manager != null and ui_manager.get("lan_status") != null:
			ui_manager.lan_status.text = "WARTE AUF MITSPIELER (1/2)"
		return
	NetManager.h_start_run()      # coop_begin -> alle Clients bauen die Welt auf
	ui_manager.hide_lobby()
	start_game(false, true)       # Host baut seine Welt (coop_host)
	_send_coop_init()             # Seed/Kisten/Zonen JETZT schicken (nach dem Aufbau)

func _on_net_connected() -> void:
	# Client: sofort Profil an den Host schicken, damit die Lobby es anzeigt
	if not NetManager.is_host:
		NetManager.c_send_lobby_profile(p_name, p_color, p_hat, p_rig)

# ============================================================
# CO-OP (Phase 2): eine gemeinsame Welt
# ============================================================
func _on_peer_joined_coop(peer_id: int) -> void:
	# v1.70 (E12): Einstellungen sofort in die Lobby - auch VOR dem Run-Start,
	# denn dort ist coop_host noch false (das Flag kommt erst mit start_game).
	# lan_mode wird erst in start_game() gesetzt - hier zaehlt die
	# Netzwerkrolle, sonst kommt in der Lobby nie etwas an.
	if NetManager.is_host and NetManager.active:
		_send_lobby_settings()
	if coop_host:
		_send_coop_init()
		NetManager.h_send_profile(p_name, p_color, p_hat, p_rig)

func _on_coop_profile(peer_id: int, peer_name: String, color: int, hat: int, rig: int = 0) -> void:
	var slot := NetManager.slot_of_peer(peer_id)
	partner_name = peer_name
	partner_color = color
	partner_hat = hat
	partner_rig = rig
	if slot <= 0:
		slot = 2
	slot_profiles[slot] = { "name": peer_name, "color": color, "hat": hat, "rig": rig }
	var p = players.get(slot, null)
	if is_instance_valid(p):
		p.call("apply_profile", color, hat, rig)
	if is_instance_valid(player2):
		player2.call("apply_profile", color, hat, rig)
	# Partner-Grafik beim Client (Geist) einfärben
	if coop_client and is_instance_valid(partner_node):
		var spr = partner_node.get_node_or_null("Sprite2D")
		if spr:
			spr.texture = TextureManager.get_player_texture(color, hat)

func _send_coop_init() -> void:
	# v1.70 (E1): host-authoritativ - Modus, Grad, Rundengrad und Jahreszeit
	# gehen mit, damit der Client dieselbe Partie spielt.
	NetManager.h_send_init(_net_seed, _host_chests, _host_zones, biome_id, active_map,
		int(game_mode), int(difficulty), str(round_difficulty), str(season_id))

func _on_net_hit_request(monster_id: int, damage: int) -> void:
	# Runde 66: Treffer-Autoritaet - nur der Host zieht Schaden ab.
	if not coop_host:
		return
	for m in _monster_cache:
		if is_instance_valid(m) and int(m.get("net_id")) == monster_id:
			m.call("take_damage", damage, 0)
			return
	print("[COOP][HIT] FEHLER: monster=%d nicht gefunden (dmg=%d)" % [monster_id, damage])

func _on_coop_init(net_seed: int, chests: PackedFloat32Array, zone_data: PackedFloat32Array, biome: String, map_id: String = "", mode: int = 0, diff: int = 1, rdiff: String = "normal", season: String = "") -> void:
	print("[LAN][INIT] seed=%d biome=%s karte=%s modus=%d grad=%d runden_grad=%s season=%s pending=%s" % [
		net_seed, biome, map_id, mode, diff, rdiff, season, str(_pending_client_start)])
	_net_seed = net_seed
	_net_chests = chests
	_net_zones = zone_data
	_net_biome = biome
	_net_map = map_id
	# v1.70 (E1): Einstellungen des Hosts uebernehmen (host-authoritativ)
	_net_mode = mode
	_net_diff = diff
	_net_round_diff = rdiff
	_net_season = season
	_try_start_coop_client()

func _try_start_coop_client() -> void:
	if not _pending_client_start or _net_seed == 0:
		print("[LAN][START-CHECK] warte pending=%s seed=%d" % [str(_pending_client_start), _net_seed])
		return
	if current_state != GameState.MENU and current_state != GameState.LOBBY:
		print("[LAN][START-CHECK] warte state=%d" % int(current_state))
		return
	print("[LAN][START-CHECK] starte client=true seed=%d karte=%s" % [_net_seed, _net_map])
	_pending_client_start = false
	_start_coop_client()

func _start_coop_client() -> void:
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
	_boss_timer = 0.0
	_boss_count = 0
	current_boss = null
	freeze_time = 0.0
	rapid_time = 0.0
	gold_time = 0.0
	# Karte mit dem Host-Seed erzeugen -> identische Hindernisse.
	# Runde 65: WICHTIG - zuerst Karte und Biom vom Host uebernehmen, sonst
	# erzeugt der Client mit seiner eigenen Karte eine voellig andere Welt
	# (andere Dichte, andere Hindernisse) und laeuft gegen andere Kollisionen.
	if _net_map != "":
		active_map = _net_map
	if _net_biome != "":
		biome_id = _net_biome
	# v1.70 (E1): Host-Einstellungen VOR dem Aufbau uebernehmen - Modus,
	# Schwierigkeit und Rundengrad bestimmen Spawner, Kisten und Rundenzustand.
	var _mode_vorher: int = int(game_mode)
	var _grad_vorher: int = int(difficulty)
	var _rdiff_vorher: String = str(round_difficulty)
	game_mode = int(_net_mode)
	difficulty = clampi(int(_net_diff), 0, 3)
	round_difficulty = str(_net_round_diff)
	if _net_season != "":
		season_id = _net_season
	print("[COOP][EINST] quelle=host modus=%d->%d grad=%d->%d runden_grad=%s->%s season=%s" % [
		_mode_vorher, int(game_mode), _grad_vorher, int(difficulty),
		_rdiff_vorher, str(round_difficulty), str(season_id)])
	map_generator.biome_id = biome_id
	map_generator.clear_map()
	# v1.61 (C4): Aufbauzeit je Schritt messen. Der Client blockierte 7,7 s und
	# verlor dabei die ENet-Verbindung ("Verbindung zum Host verloren").
	var _t_build: int = Time.get_ticks_msec()
	map_generator.generate_map(MAP_COLS, MAP_ROWS, TILE_SIZE, _net_seed)
	print("[COOP][BUILD] schritt=map ms=%d" % (Time.get_ticks_msec() - _t_build))
	if not season_unlocks.has(active_map):
		season_unlocks[active_map] = ["spring"]
	# v1.70 (E1): Jahreszeit des Hosts gilt; nur ohne Host-Angabe ableiten.
	if _net_season == "":
		season_id = planet_season(active_map)
	map_generator.set_season(season_id, false)
	var _t_obs: int = Time.get_ticks_msec()
	map_generator.place_planet_obstacles(get_vegetation())
	# v1.78 (B): Mars-Orte (Dach-Tween, Innenraum, Tuer). Muss NACH den Props
	# laufen, damit die Ordnung im YSort stimmt, und VOR den Kisten.
	_orte_aufbauen()
	# v1.72 (A1): Farbe nach der Platzierung (sonst sind alle Props weiss)
	map_generator.apply_season_tint()
	print("[COOP][BUILD] schritt=hindernisse ms=%d" % (Time.get_ticks_msec() - _t_obs))
	biome_id = _net_biome
	if _net_biome == "" or _net_biome == "meadow":
		biome_id = str(map_data()["biome"])
	map_generator.set_biome(biome_id)
	map_generator.detail_level = quality
	var _t_vis: int = Time.get_ticks_msec()
	map_generator.rebuild_visuals()
	print("[COOP][BUILD] schritt=visuals ms=%d gesamt=%d" % [
		Time.get_ticks_msec() - _t_vis, Time.get_ticks_msec() - _t_build])
	# Monster-Geister leeren
	for id in _ghosts.keys():
		var g = _ghosts[id]
		if is_instance_valid(g):
			g.queue_free()
	_ghosts.clear()
	for id in _item_ghosts.keys():
		var it = _item_ghosts[id]
		if is_instance_valid(it):
			it.queue_free()
	_item_ghosts.clear()
	# Kisten des Hosts (nur Optik)
	for c in chest_container.get_children():
		c.queue_free()
	# v1.69 (B2): im RUNDEN-Modus baut auch der Client keine Kisten auf, selbst
	# wenn der Host veraltete Koordinaten mitschickt.
	if game_mode == 2 and _net_chests.size() > 0:
		print("[CHEST][GUARD] quelle=coop_client modus=runden erlaubt=false felder=%d" % (_net_chests.size() / 2))
		_net_chests = PackedFloat32Array()
	var i := 0
	while i + 1 < _net_chests.size():
		var chest = chest_scene.instantiate()
		chest.gm = self
		chest.position = Vector2(_net_chests[i], _net_chests[i + 1])
		chest.connect("item_spawned", Callable(self, "_on_chest_item_spawned"))
		chest.connect("chest_opened", Callable(self, "_on_run_chest_opened"))
		chest_container.add_child(chest)
		# NICHT mehr abschalten: der Client darf Kisten oeffnen (Host vergibt Loot)
		i += 2
	# Korruptionszonen des Hosts (nur Optik)
	for z in zones:
		if is_instance_valid(z):
			z.queue_free()
	zones.clear()
	i = 0
	while i + 2 < _net_zones.size():
		var zone = ZONE_SCENE.new()
		zone.setup(Vector2(_net_zones[i], _net_zones[i + 1]), _net_zones[i + 2])
		ysort.add_child(zone)
		zone.set_process(false)
		zones.append(zone)
		i += 3
	# Eigener Held + alle Mitspieler (Runde 10: bis zu 4 Slots, Host simuliert)
	players.clear()
	my_slot = maxi(2, NetManager.my_slot)
	# v1.70 (E5): Der Client bringt keinen eigenen Spawner und keine eigenen
	# Monster in die Sitzung mit. Vorher lief ein Spawner aus einem vorherigen
	# Solo-Run weiter und erzeugte ECHTE Monster zusaetzlich zu den Host-Geistern
	# (lan_recon.md §3). Nur der Host spawnt.
	if monster_spawner != null and monster_spawner.has_method("stop_spawning"):
		monster_spawner.call("stop_spawning")
		print("[COOP][SPAWN] client=true spawner_aus=true")
	_monster_cache.clear()
	if monster_container != null and is_instance_valid(monster_container):
		for _mc in monster_container.get_children():
			monster_container.remove_child(_mc)
			_mc.queue_free()
	print("[COOP][SPAWN] client=true monster_geleert=true cache=%d" % _monster_cache.size())
	_build_slot_profiles()
	var cslots := NetManager.occupied_slots()
	if cslots.is_empty():
		cslots = [1, my_slot]
	for s in cslots:
		var si := int(s)
		var p := _spawn_slot_player(si, false, true)
		if si == my_slot:
			player = p
			# v1.70 (E3): eigener Held laeuft lokal voraus (keine Kollision,
			# kein Schaden lokal) - der Host korrigiert per Snapshot.
			p.set("lan_local", true)
			print("[COOP][PRED] slot=%d lokal=true remote_controlled=%s" % [si, str(p.get("remote_controlled"))])
	player2 = null
	if is_instance_valid(player):
		# Runde 52: _spawn_slot_player() hat player_died schon verbunden -
		# ein zweites connect() warf "already connected" und liess den
		# Todes-Handler DOPPELT laufen.
		if not player.player_died.is_connected(Callable(self, "_on_player_died")):
			player.connect("player_died", Callable(self, "_on_player_died"))
		player.connect("health_changed", Callable(self, "_on_p1_health"))
	# Mitspieler-HUD aufbauen
	_refresh_partner_hud()
	# UI
	ui_manager.register_references(self, player)
	ui_manager.set_duo(false)
	ui_manager.show_hud()
	ui_manager.update_health(MAX_HEALTH, MAX_HEALTH, 1)
	ui_manager.update_score(0)
	ui_manager.update_combo(0, 1.0)
	ui_manager.update_buffs(0.0, 0.0, 0.0)
	ui_manager.refresh_weapon_hud(player.call("get_owned_weapons"), player.call("get_weapon_key"))
	print("COOP: Client-Run gestartet (Seed=", _net_seed, ", Kisten=", int(_net_chests.size() / 2), ", Zonen=", int(_net_zones.size() / 3), ")")

# ---------- Host: Senden ----------
func _send_round_state() -> void:
	# v1.70 (E4): Der Client hat vorher NICHTS vom Rundenfortschritt erfahren
	# (kein h_send_round*, Beleg lan_recon.md §4). Jetzt: Nummer, lebende und
	# getoetete Monster, Phase und Muenzen.
	var rm = _rm()
	var phase: String = "fight"
	if rm.intermission:
		phase = "shop"
	if in_shop:
		phase = "shop"
	if current_state == GameState.DEAD:
		phase = "over"
	NetManager.h_send_round(int(rm.round_no), int(rm.alive), int(rm.total), int(rm.killed),
		phase, int(rm.coins_round))
	_round_sync_n += 1
	if _round_sync_n % 8 == 1:
		print("[COOP][RUNDE] senden=true runde=%d leben=%d gesamt=%d getoetet=%d phase=%s muenzen=%d" % [
			int(rm.round_no), int(rm.alive), int(rm.total), int(rm.killed), phase, int(rm.coins_round)])

func _on_round_synced(runde: int, am_leben: int, gesamt: int, getoetet: int, phase: String, muenzen: int) -> void:
	# Client: Host-Zustand uebernehmen und anzeigen.
	if not coop_client:
		return
	_round_recv_n += 1
	var rm = _rm()
	var runde_neu: bool = int(rm.round_no) != runde
	rm.round_no = runde
	rm.alive = am_leben
	rm.total = gesamt
	rm.killed = getoetet
	rm.coins_round = muenzen
	rm.active = phase == "fight"
	if runde_neu:
		print("[COOP][RUNDE] empfangen=true runde=%d leben=%d gesamt=%d getoetet=%d phase=%s" % [
			runde, am_leben, gesamt, getoetet, phase])
		# v1.77 (G): kein zusaetzliches "WELLE n"-Banner im Coop - die Rundenzahl
		# zeigt nur der animierte Rundenbanner des Hosts (sonst doppelt).
	if phase == "over" and current_state == GameState.PLAYING:
		print("[COOP][RUNDE] ende=true grund=host_phase_over")
		_game_over_multiplayer()

func _coop_host_tick(delta: float) -> void:
	_t_mobs += delta
	if _t_mobs >= 0.05:      # Runde 77: 20 Hz - 10 Hz war fuer Egoshooter zu wenig
		_t_mobs = 0.0
		_send_mob_snapshot()
		_t_diag_mobs += 1
	# v1.70 (E4): Rundenzustand 4 Hz an die Clients (RUNDEN-Modus).
	if int(game_mode) == 2:
		_t_round += delta
		if _t_round >= 0.25:
			_t_round = 0.0
			_send_round_state()
	_t_world += delta
	if _t_world >= 0.4:
		_t_world = 0.0
		var bhp := 0
		var bmx := 0
		if current_boss != null and is_instance_valid(current_boss):
			bhp = int(current_boss.current_health)
			bmx = int(current_boss.max_health)
		NetManager.h_send_world(score, combo_count, biome_id, freeze_time, rapid_time, gold_time, bhp, bmx)
		_t_diag_world += 1
		# Runde 50: Zaehler erst NACH dem Log zuruecksetzen (vorher wurde
		# alle 0.4 s genullt -> die Ausgabe war keine Rate pro Sekunde).
		if _ldiag_th("SYNC", 1.0, "gesendet: mobs=%d/s players=%d/s world=%d/s monsters=%d paused=%s" % [
			_t_diag_mobs, _t_diag_pl, _t_diag_world, _monster_cache.size(), str(get_tree().paused)]):
			_t_diag_mobs = 0
			_t_diag_pl = 0
			_t_diag_world = 0
	_t_myp += delta
	if _t_myp >= 0.05:      # v1.70 (E3): 20 Hz statt 15 Hz - weniger Nachziehen
		_t_myp = 0.0
		_send_players_snapshot()
		_t_diag_pl += 1
	_t_items += delta
	if _t_items >= 0.25:
		_t_items = 0.0
		_send_item_snapshot()
	# Mitspieler-Anzeige (Name/Herzen/Waffe, blasser Ton) auf dem Host
	_refresh_partner_hud()

func _send_players_snapshot() -> void:
	var data := PackedFloat32Array()
	var weapons := PackedStringArray()
	var keys := players.keys()
	keys.sort()
	for s in keys:
		var p = players[s]
		if not is_instance_valid(p):
			continue
		data.append(float(int(s)))
		data.append(p.global_position.x)
		data.append(p.global_position.y)
		data.append(float(p.call("get_health")))
		data.append(float(p.call("get_max_health")))
		data.append(float(p.call("get_aim_degrees")))
		data.append(float(p.call("get_shield")))
		data.append(1.0 if bool(downed.get(int(s), false)) else 0.0)   # Runde 34: downed-Flag
		weapons.append(str(p.call("get_weapon_name")))
	NetManager.h_send_players(data, weapons)

func _refresh_partner_hud() -> void:
	for s in players.keys():
		var si := int(s)
		if si == my_slot:
			continue
		var p = players[si]
		if not is_instance_valid(p):
			continue
		ui_manager.update_partner_slot(si, int(p.call("get_health")), int(p.call("get_max_health")),
			str(p.call("get_weapon_name")), int(p.call("get_shield")), str(_slot_texture_profile(si)["name"]))

func _on_players_synced(data: PackedFloat32Array, weapons: PackedStringArray) -> void:
	if not coop_client or current_state != GameState.PLAYING:
		return
	var i := 0
	var n := 0
	while i + 7 <= data.size():
		var slot := int(data[i])
		var x := data[i + 1]
		var y := data[i + 2]
		var hp := int(data[i + 3])
		var mx := int(data[i + 4])
		var ang := data[i + 5]
		var sh := int(data[i + 6])
		var wpn: String = str(weapons[n]) if n < weapons.size() else ""
		var dwn_hint: int = int(float(data[i + 7])) if (i + 7 < data.size()) else 0
		var p = players.get(slot, null)
		if is_instance_valid(p):
			if wpn != "":
				var wk := "weapon_" + wpn
				if p.call("get_weapon_key") != wk:
					p.call("switch_weapon", wk)
			p.health = hp
			p.max_health = mx
			p.shield = sh
			p.call("set_remote_transform", Vector2(x, y), ang)
			if slot == my_slot:
				player_health = hp
				if hp != _hud_hp_last or mx != _hud_mx_last:
					_hud_hp_last = hp
					_hud_mx_last = mx
					ui_manager.update_health(hp, mx, 1)
				# v1.70 (E3): Waffen-HUD nur bei Aenderung - vorher 20x/s
				# Knotenumbau und damit Frame-Spikes beim Client.
				var wk2: String = str(p.call("get_weapon_key"))
				if wk2 != _hud_wpn_last:
					_hud_wpn_last = wk2
					ui_manager.refresh_weapon_hud(p.call("get_owned_weapons"), wk2)
			else:
				var pkey: String = "%d|%d|%d|%d|%d|%s" % [slot, hp, mx, sh, int(dwn_hint), wpn]
				if pkey != str(_hud_partner_last.get(slot, "")):
					_hud_partner_last[slot] = pkey
					ui_manager.update_partner_slot(slot, hp, mx, wpn, sh, str(_slot_texture_profile(slot)["name"]))
		var dwn: bool = (i + 7 < data.size()) and (float(data[i + 7]) > 0.5)
		if is_instance_valid(p):
			p.set("downed", dwn)
		elif dwn:
			print("[COOP][FEHLER] slot=%d nicht gespawnt (downed-Paket verworfen)" % slot)
		i += 8
		n += 1

func _make_light_ghost(mtype: int) -> StaticBody2D:
	# Runde 34: Client-Geister als einfaches Sprite (vorher: komplette Monster-Szene
	# mit CollisionShape + Warn-Sprite + KI-Skript pro Geist -> viel Last)
	# Runde 66: zusaetzlich eine Kollision auf der Monster-Ebene, damit
	# Schuesse des Clients ueberhaupt treffen (Treffer geht an den Host).
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.add_to_group("monsters")
	var sp := Sprite2D.new()
	var key: String = str(monster_ai_script.ghost_texture_key(mtype)) if monster_ai_script != null else "monster_green"
	var tex = TextureManager.get_texture(key)
	if tex != null:
		sp.texture = tex
	var sc: float = float(monster_ai_script.ghost_scale(mtype)) if monster_ai_script != null else 1.0
	sp.scale = Vector2(sc, sc)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sp.z_index = 1
	body.add_child(sp)
	var cs := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 16.0 * sc
	cs.shape = shape
	body.add_child(cs)
	body.set_script(load("res://scripts/ghost_body.gd"))
	body.set("gm", self)
	body.set("sprite", sp)
	return body

func _send_mob_snapshot() -> void:
	# v1.70 (E11): Gepackter Delta-Snapshot statt 6 Floats je Gegner bei 20 Hz.
	# Vorher: 24 Byte je Gegner je Paket, volle Liste ~800 Pakete/s bei 40
	# Gegnern. Jetzt: 10 Byte je Gegner, nur GEAENDERTE Gegner, Entfernungen
	# ausdruecklich, alle 2 s ein Vollbild (Resync).
	#   u16 seq | u8 flags(1=voll) | u16 n | n x (u16 id, u8 typ, u16 x, u16 y,
	#   u16 hp, u8 flip) | u16 n_entfernt | n_entfernt x u16 id
	var jetzt_ms: int = Time.get_ticks_msec()
	var voll: bool = jetzt_ms >= _mob_full_next_ms
	if voll:
		_mob_full_next_ms = jetzt_ms + 2000
	var anker: Array = []
	for sl in players.keys():
		var cp = players[sl]
		if is_instance_valid(cp):
			anker.append(cp.global_position)
	var have_anchor: bool = not anker.is_empty()
	var bufs := PackedByteArray()
	bufs.resize(2)
	bufs.encode_u16(0, 0)                 # Platzhalter fuer seq
	bufs.append(1 if voll else 0)
	var kopf_pos: int = bufs.size()
	bufs.resize(kopf_pos + 2)
	var n_gesendet: int = 0
	var jetzt_seen: Dictionary = {}
	for m in _monster_cache:              # Runde 33: eigene Liste statt Baumsuche
		if not is_instance_valid(m) or m.ghost:
			continue
		if have_anchor:
			var nah: bool = false
			for ap in anker:
				if m.global_position.distance_to(ap) <= 2600.0:
					nah = true
					break
			if not nah:
				continue
		if m.net_id == 0:
			m.net_id = _next_mid
			_next_mid += 1
		var mid: int = int(m.net_id)
		jetzt_seen[mid] = true
		var mx: int = clampi(int(round(m.global_position.x)), 0, 65535)
		var my: int = clampi(int(round(m.global_position.y)), 0, 65535)
		var mhp: int = clampi(int(m.current_health), 0, 65535)
		var mflip: int = 1 if (m.sprite != null and m.sprite.flip_h) else 0
		var alt = _mob_last_sent.get(mid, null)
		var gleich: bool = (alt is Array and int(alt[0]) == mx and int(alt[1]) == my
			and int(alt[2]) == mhp and int(alt[3]) == mflip)
		if not voll and gleich:
			continue
		bufs.append(mid & 0xFF)
		bufs.append((mid >> 8) & 0xFF)
		bufs.append(clampi(int(m.type), 0, 255))
		bufs.append(mx & 0xFF)
		bufs.append((mx >> 8) & 0xFF)
		bufs.append(my & 0xFF)
		bufs.append((my >> 8) & 0xFF)
		bufs.append(mhp & 0xFF)
		bufs.append((mhp >> 8) & 0xFF)
		bufs.append(mflip)
		_mob_last_sent[mid] = [mx, my, mhp, mflip]
		n_gesendet += 1
	bufs.encode_u16(kopf_pos, n_gesendet)
	# Entfernungen: alles, was zuletzt gesendet wurde, jetzt aber weg ist
	var weg := PackedByteArray()
	var n_weg: int = 0
	for mid in _mob_last_sent.keys():
		if jetzt_seen.has(mid):
			continue
		weg.append(int(mid) & 0xFF)
		weg.append((int(mid) >> 8) & 0xFF)
		_mob_last_sent.erase(mid)
		n_weg += 1
	bufs.resize(bufs.size() + 2)
	bufs.encode_u16(bufs.size() - 2, n_weg)
	bufs.append_array(weg)
	_mob_seq_out += 1
	bufs.encode_u16(0, _mob_seq_out & 0xFFFF)
	_mob_bytes_out += bufs.size()
	_mob_pakete_out += 1
	NetManager.h_send_mobs(bufs)
	# Bandbreite belegen (einmal je Sekunde)
	if jetzt_ms - _mob_rate_ms >= 1000:
		var sek: float = float(jetzt_ms - _mob_rate_ms) / 1000.0
		print("[NET][RATE] mobs_bytes_s=%.0f pakete_s=%.1f byte_je_paket=%.1f gegner_gesamt=%d voll=%s" % [
			float(_mob_bytes_out) / sek, float(_mob_pakete_out) / sek,
			float(_mob_bytes_out) / float(maxi(1, _mob_pakete_out)),
			_monster_cache.size(), str(voll)])
		_mob_bytes_out = 0
		_mob_pakete_out = 0
		_mob_rate_ms = jetzt_ms

func _send_item_snapshot() -> void:
	var data := PackedFloat32Array()
	var types := PackedStringArray()
	var rars := PackedStringArray()
	for it in item_container.get_children():
		if not is_instance_valid(it):
			continue
		if it.net_id == 0:
			it.net_id = _next_iid
			_next_iid += 1
		data.append(float(it.net_id))
		data.append(it.global_position.x)
		data.append(it.global_position.y)
		types.append(str(it.item_type))
		rars.append(str(it.rarity))
	NetManager.h_send_items(data, types, rars)

func _on_remote_input(peer_id: int, dx: float, dy: float, shoot: bool, angle: float) -> void:
	if not coop_host:
		return
	var slot := NetManager.slot_of_peer(peer_id)
	var p = players.get(slot, null)
	if is_instance_valid(p):
		p.call("set_remote_input", Vector2(dx, dy), shoot, angle)

func notify_shot(p: Node2D, angle_rad: float) -> void:
	# v1.70 (E2): Vorher stand hier "and p != player" - damit gingen die
	# Schüsse des HOSTS nie an den Client (Beleg: lan_recon.md §2). Jetzt wird
	# jeder Schuss gespiegelt, mit Slot-Kennung, damit der Client seinen
	# eigenen nicht doppelt zeichnet.
	if not coop_host or p == null:
		return
	var slot: int = _slot_of_player(p)
	NetManager.h_send_shot(p.global_position.x, p.global_position.y, rad_to_deg(angle_rad), slot)
	_shot_sync_n += 1
	if _shot_sync_n % 20 == 1:
		print("[COOP][SHOT] host=true nr=%d slot=%d pos=(%.0f,%.0f)" % [
			_shot_sync_n, slot, p.global_position.x, p.global_position.y])

func _slot_of_player(p: Node) -> int:
	for k in players.keys():
		if players[k] == p:
			return int(k)
	return -1
