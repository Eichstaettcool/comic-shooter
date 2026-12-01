# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_state.gd"


func _load_role() -> void:
	role_bildschirm = false
	var env_role: String = OS.get_environment("COMIC_ROLE").strip_edges()
	if env_role != "":
		# Mess- und Testlauf: Rolle per Umgebung, ohne das Profil zu aendern.
		role_bildschirm = env_role == "bildschirm"
		print("[COUCH][ROLLE] gewaehlt=%s quelle=umgebung lokal_aktiv=%s" % [
			"bildschirm" if role_bildschirm else "spieler", str(not role_bildschirm)])
		return
	if FileAccess.file_exists(ROLE_PATH):
		var f := FileAccess.open(ROLE_PATH, FileAccess.READ)
		if f != null:
			var txt: String = f.get_as_text().strip_edges()
			f.close()
			role_bildschirm = txt == "bildschirm"
	print("[COUCH][ROLLE] gewaehlt=%s quelle=profil lokal_aktiv=%s" % [
		"bildschirm" if role_bildschirm else "spieler", str(not role_bildschirm)])

func set_role(bildschirm: bool) -> void:
	role_bildschirm = bildschirm
	var f2 := FileAccess.open(ROLE_PATH, FileAccess.WRITE)
	if f2 != null:
		f2.store_string("bildschirm" if bildschirm else "spieler")
		f2.close()
	print("[COUCH][ROLLE] gewaehlt=%s quelle=nutzer lokal_aktiv=%s" % [
		"bildschirm" if bildschirm else "spieler", str(not bildschirm)])
	if ui_manager != null and ui_manager.has_method("set_bildschirm_modus"):
		ui_manager.call("set_bildschirm_modus", bildschirm)

# v1.83: neuen Kern auf Wunsch einschalten (COMIC_MP=1). Standard bleibt der alte
# Pfad, bis Monster, Shop und Ereignisse umgezogen sind (A5 offen).
func _mp_starten(als_server: bool) -> void:
	if NetManager.mp_ref != null:
		return
	var skript = load("res://scripts/net/mp/mp_net.gd")
	if skript == null:
		print("[MP][FEHLER] Kern nicht ladbar")
		return
	var mp: Node = skript.new()
	mp.set("gm", self)
	add_child(mp)
	var koll = load("res://scripts/net/mp/map_kollision.gd")
	var karte_ok: bool = map_generator != null
	mp.call("setze_waende", koll.aus_karte(map_generator) if karte_ok else [])
	NetManager.mp_ref = mp
	NetManager.mp_modus = true
	# v1.86/v1.88: Der Kern bringt sein eigenes ENet mit, damit Godots
	# MultiplayerAPI aber "aktiv" ist (sonst wirft jeder Kern-Paketaufruf
	# "The multiplayer instance isn't currently active" und der Client wird
	# abgeworfen), muss VOR dem Start ein Peer gesetzt sein.
	# Der Kern liest seine Pakete selbst (Low-Level). Damit Godot bei jedem
	# put_packet/poll nicht "The multiplayer instance isn't currently active"
	# wirft, liegt ein Offline-Peer in der MultiplayerAPI.
	if multiplayer.multiplayer_peer == null:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		print("[MP][RUN] rpc_offline_peer=true alte_rpcs=stumm")
	# v1.86: Der Kern bringt sein eigenes ENet mit. Die 67 alten rpc()-Pfade
	# (v1.61-Co-op) wuerden ohne Multiplayer-Instanz Fehler spammen und den
	# Client-Frame so blockieren, dass ENet ihn abwirft. Ein Offline-Peer macht
	# multiplayer "aktiv" - die alten RPCs laufen damit lokal ins Leere.
	# v1.86: derselbe Port wie im LAN-Dialog (7777), nicht der Test-Port 7791.
	var port: int = int(NetManager.ENET_PORT)
	if als_server:
		var err: int = int(mp.call("starte_server", port, 5))
		# Bei Bildschirm-Rolle gibt es keinen lokalen Spieler - dann auch keinen Sitz 1.
		if not role_bildschirm:
			var start_pos: Vector2 = player.global_position if player != null and is_instance_valid(player) else Vector2(1920, 1280)
			mp.call("spieler_anlegen", 1, p_name, start_pos)
		print("[MP][RUN] rolle=server port=%d spieler=%d bildschirm=%s" % [port, mp.get("spieler").size(), str(role_bildschirm)])
	else:
		var ip: String = kern_server_ip if kern_server_ip != "" else "127.0.0.1"
		var err2: int = int(mp.call("starte_client", ip, port))
		print("[MP][RUN] rolle=client ip=%s port=%d start=%d" % [ip, port, err2])
	print("[MP][RUN] modus=neu kern=%s" % ("server" if als_server else "client"))
	# (in dieser Fassung nicht mehr hier - siehe VOR dem Start)
	mp.connect("spieler_verbunden", Callable(self, "_on_mp_spieler_verbunden"))
	mp.connect("profil_empfangen", Callable(self, "_on_mp_profil"))
	mp.connect("ereignis_angekommen", Callable(self, "_on_mp_ereignis"))
	# v1.84 (S2): Der Snapshot traegt den Shop-Stand je Sitz -> Handy-Overlay.
	mp.connect("shop_geaendert", Callable(self, "_on_mp_shop_geaendert"))
	# v1.85 (C3): abgehende Handys gelten im Runden-Shop als fertig.
	mp.connect("spieler_getrennt", Callable(self, "_on_mp_spieler_getrennt"))
	# v1.86: Client startet seinen Run, sobald der erste Snapshot da ist.
	mp.connect("snapshot_angekommen", Callable(self, "_on_mp_snapshot"))

func _on_mp_shop_geaendert(slot: int, daten: Dictionary) -> void:
	mp_shop_empfangen(slot, daten)

func _on_mp_snapshot(snap: Dictionary) -> void:
	# v1.86 (Couch): Das Handy spielt NICHT die Welt. Es zeigt HUD + Touch und
	# bekommt alles Weitere ueber den Snapshot. Der Client-Run startet, sobald der
	# Bildschirm laeuft (erster Snapshot).
	if current_state == GameState.PLAYING:
		return
	if not mp_aktiv() or not bool(NetManager.mp_ref.call("ist_client")):
		return
	if current_state != GameState.LOBBY and current_state != GameState.MENU:
		return
	_start_couch_client()

func _kern_neustart(grund: String) -> void:
	# v1.88 (P1): Neustart ohne den Kern neu zu starten - die Verbindungen
	# bleiben, nur der Spielzustand wird zurueckgesetzt.
	if not mp_aktiv() or not bool(NetManager.mp_ref.call("ist_server")):
		print("[KERN][NEUSTART] verworfen grund=kein_server quelle=%s" % grund)
		return
	var sitze: Array = []
	for s2 in (NetManager.mp_ref.get("spieler") as Dictionary).keys():
		if int(s2) != 1 or not role_bildschirm:
			sitze.append(int(s2))
	print("[KERN][NEUSTART] grund=%s quelle=%s sitze=%s runde=1" % [grund, grund, str(sitze)])
	spectator.clear()
	downed.clear()
	downed_time.clear()
	revive_progress.clear()
	slot_bought.clear()
	slot_purchases_left.clear()
	wave = 0
	score = 0
	combo_count = 0
	if _rm() != null:
		_rm().reset("normal")
	if ui_manager.has_method("hide_death_screen"):
		ui_manager.hide_death_screen()
	get_tree().paused = false
	# v1.88 (P1): start_game() hat eine Wache (nur MENU/LOBBY starten ihn) - aus
	# DEAD heraus wurde der Neustart still geschluckt, der Handy-HUD blieb auf
	# "over" kleben. Vor dem Start auf LOBBY zuruecksetzen, dann normaler Pfad.
	current_state = GameState.LOBBY
	start_game(false, true)
	for sl in sitze:
		if players.has(int(sl)):
			continue
		var node = _spawn_slot_player(int(sl), true, true)
		if node != null:
			node.set("mp_gesteuert", true)
			print("[KERN][NEUSTART] figur slot=%d angelegt" % int(sl))

func _handy_hud_bauen() -> void:
	# v1.87: Eigenes Controller-HUD statt der umgeschalteten Bildschirm-Panels.
	if _handy_hud != null and is_instance_valid(_handy_hud):
		_handy_hud.call("zeigen", true)
		return
	var sk = load("res://scripts/ui/overlays/handy_hud.gd")
	if sk == null:
		print("[HANDYHUD][FEHLER] skript=nicht_ladbar pfad=res://scripts/ui/overlays/handy_hud.gd")
		return
	_handy_hud = sk.new()
	add_child(_handy_hud)
	if _handy_hud.has_signal("neustart_gewuenscht"):
		_handy_hud.connect("neustart_gewuenscht", Callable(self, "_on_handy_neustart"))
	_handy_hud.call("zeigen", true)
	# Die breiten Bildschirm-Panels (Herzen links, Waffenbox rechts) wuerden das
	# Controller-HUD doppeln - auf dem Handy bleiben sie aus.
	if ui_manager != null and ui_manager.hud != null and is_instance_valid(ui_manager.hud):
		var links: Node = ui_manager.hud.get_node_or_null("LeftPanel")
		var rechts: Node = ui_manager.hud.get_node_or_null("RightPanel")
		if links != null:
			(links as CanvasItem).visible = false
		if rechts != null:
			(rechts as CanvasItem).visible = false
	print("[HANDYHUD][BAU] overlay=an panels=aus slot=%d" % int(NetManager.mp_ref.get("mein_slot")))

func _handy_hud_aktualisieren() -> void:
	if _handy_hud == null or not is_instance_valid(_handy_hud):
		return
	var ms: int = int(NetManager.mp_ref.get("mein_slot"))
	_handy_hud.call("setze_spieler", p_name, ms)
	# Der Client hat keine eigene Figur - HP kommt aus dem Snapshot des Kerns.
	var hp: int = int(NetManager.mp_ref.get("_hp_letzte"))
	var maxi: int = 5
	if player != null and is_instance_valid(player):
		if hp <= 0:
			hp = int(player.get("health"))
		maxi = int(player.call("get_max_health"))
	if hp <= 0:
		hp = player_health
	_handy_hud.call("setze_hp", hp, maxi)
	_handy_hud.call("setze_runde", int(wave))
	_handy_hud.call("setze_score", int(score))
	_handy_hud.call("setze_muenzen", int(slot_coins.get(ms, 0)))
	var wname: String = str(_slot_waffe_text(ms))
	if wname != _waffe_text_letzte:
		_waffe_text_letzte = wname
		print("[HANDYHUD][WAFFE] slot=%d text=%s quelle=snapshot_shop" % [
			ms, wname if wname != "" else "leer"])
	_handy_hud.call("setze_waffe", wname)
	# v1.88 (P1): Phase aus dem Snapshot -> Overlay "RUNDE VORBEI".
	# v1.97 (B196-7): Der Snapshot-Zustand kann nach "NEUE RUNDE" noch auf
	# "over" stehen, waehrend der Run laeuft. Dann klebt die Vollbild-Overkarte
	# (mouse_filter=STOP) und blockt JEDEN Touch -> input=0 -> Tod -> OVER ->
	# NEUSTART (Beleg geraet_final_srv.log Z.1405/1406). Ein laufender Run mit
	# vollen Herzen darf daher NIE die Overkarte zeigen.
	var ph: String = str((NetManager.mp_ref.get("zustand") as Dictionary).get("phase", "fight"))
	if int(current_state) == 2 and hp > 0:
		ph = "fight"
	_handy_hud.call("setze_phase", ph)

func _on_handy_neustart() -> void:
	# Der Sitz bittet um eine neue Runde - der Server entscheidet.
	if not mp_aktiv():
		return
	NetManager.mp_ref.call("ereignis_senden", MP_EV_NEUSTART, {"slot": int(NetManager.mp_ref.get("mein_slot"))})
	print("[KERN][NEUSTART] anfrage gesendet slot=%d" % int(NetManager.mp_ref.get("mein_slot")))

func _slot_waffe_text(slot: int) -> String:
	# Waffenname je Sitz. Der Kern tragt sie im Snapshot-Shop ("waffe" = weapon_xxx);
	# mp.get("shop_daten") gab es nie - deshalb blieb der Text immer leer.
	if not mp_aktiv():
		return ""
	var mp = NetManager.mp_ref
	var zustand = mp.get("zustand")
	if not (zustand is Dictionary):
		return ""
	var shop_alle: Dictionary = (zustand as Dictionary).get("shop", {})
	if not shop_alle.has(str(slot)):
		return ""
	var wk: String = str((shop_alle[str(slot)] as Dictionary).get("waffe", ""))
	if wk == "":
		return ""
	if ITEM_NAMES.has(wk):
		return str(ITEM_NAMES[wk])
	return shop_item_label(wk)

func _start_couch_client() -> void:
	# Minimaler Client-Start: keine Karte, keine Monster, keine Kollision - nur HUD.
	current_state = GameState.PLAYING
	coop_client = true
	coop_host = false
	score = 0
	level = 1
	combo_count = 0
	wave = 0
	# Welt aus: das Handy ist Controller (v1.83-Entwurf, Abschnitt 4.2).
	if ysort != null and is_instance_valid(ysort):
		ysort.visible = false
	if ui_manager != null and ui_manager.start_screen != null:
		ui_manager.start_screen.hide()
	ui_manager.show_hud()
	var hp0: int = int(NetManager.mp_ref.get("_hp_letzte"))
	if hp0 > 0:
		ui_manager.update_health(hp0, 5, 1)
	_handy_hud_bauen()
	print("[KERN][CLIENT-RUN] welt=false hud=true slot=%d" % int(NetManager.mp_ref.get("mein_slot")))

func _on_mp_spieler_verbunden(slot: int, name: String) -> void:
	print("[MP][RUN] spieler verbunden slot=%d name=%s" % [slot, name])
	# v1.86: Lobby im Kern nachziehen (Anzeige-Cache aus dem Kern).
	if current_state == GameState.LOBBY and not role_bildschirm:
		pass
	if current_state == GameState.LOBBY:
		_kern_lobby_neu()
	# v1.93: geteilte Couch-Lobby ueber den Beitritt informieren (Server).
	if lobby != null and bool(lobby.get("ist_server")):
		lobby.call("beitritt", slot, name)
	# Damit Schuesse/Treffer dieses Sitzes ausgefuehrt werden koennen, braucht der
	# Bildschirm eine Figur fuer den Slot. Sie wird vom Kern gefahren (mp_gesteuert).
	if current_state == GameState.PLAYING and not players.has(slot):
		var node = _spawn_slot_player(slot, true, true)
		if node != null:
			node.set("mp_gesteuert", true)
			print("[MP][RUN] figur angelegt slot=%d node_ok=%s" % [slot, str(node != null)])
	# v1.84: kommt ein Handy MITTEN in der Shop-Phase, bekommt es sofort seine
	# Kasse, seine Kaeufe und eine leere Belegung - sonst waere es "fertig".
	if in_shop and mp_aktiv():
		shop_ready[slot] = false
		slot_bought[slot] = {}
		slot_purchases_left[slot] = SHOP_BUY_LIMIT
		slot_coins[slot] = int(slot_coins.get(slot, 0))
		print("[MP][SHOP][BEITRITT] slot=%d muenzen=%d kaeufe=%d" % [
			slot, int(slot_coins[slot]), SHOP_BUY_LIMIT])

func _on_mp_profil(slot: int, prof: Dictionary) -> void:
	# v1.83: Farbe, Hut und Skin des Mitspielers anwenden. Im alten Pfad kam die
	# Skin nie an - dort stand bei Fremdspielern immer der Standardskin.
	var node = players.get(slot)
	if node == null or not is_instance_valid(node):
		return
	if not node.has_method("apply_profile"):
		return
	node.call("apply_profile", int(prof.get("color", 0)), int(prof.get("hat", 0)), int(prof.get("rig", 0)))
	print("[MP][PROFIL] angewendet slot=%d farbe=%d hut=%d skin=%d" % [
		slot, int(prof.get("color", 0)), int(prof.get("hat", 0)), int(prof.get("rig", 0))])

func _on_mp_ereignis(art: int, daten: Dictionary) -> void:
	# v1.84: Ereignisse fuehrt NUR der Bildschirm aus. Der Kern verteilt sie auch
	# an die Handys (Anzeige) - dort darf ein Kauf nicht noch einmal gebucht werden.
	if not mp_aktiv() or not bool(NetManager.mp_ref.call("ist_server")):
		return
	var slot: int = int(daten.get("slot", 0))
	match art:
		MP_EV_SCHUSS:
			var p = players.get(slot, null)
			if p == null or not is_instance_valid(p):
				print("[MP][SCHUSS] verworfen slot=%d grund=kein_spieler" % slot)
				return
			p.set("facing_direction", Vector2(float(daten.get("ax", 1.0)), float(daten.get("ay", 0.0))))
			if p.has_method("_shoot"):
				p.call("_shoot")
			print("[MP][SCHUSS] slot=%d richtung=(%.2f,%.2f) ausgefuehrt=true" % [
				slot, float(daten.get("ax", 1.0)), float(daten.get("ay", 0.0))])
		MP_EV_KISTE:
			var ziel: Vector2 = Vector2(float(daten.get("x", 0.0)), float(daten.get("y", 0.0)))
			_open_chest_bei(ziel, slot)
		MP_EV_KAUF:
			# v1.84 (S3): Kauf fuer GENAU diesen Sitz ausfuehren. Vorher lief es
			# ueber _on_net_shop_buy und nahm den Slot des alten Net-Managers.
			var item: String = String(daten.get("item", ""))
			if item == "":
				print("[MP][KAUF] verworfen slot=%d grund=leer" % slot)
				return
			mp_kauf(slot, item)
		MP_EV_WEITER:
			mp_weiter(slot)
		MP_EV_NEUSTART:
			print("[KERN][NEUSTART] anfrage slot=%d" % slot)
			_kern_neustart("handy")

func _open_chest_bei(pos: Vector2, slot: int) -> void:
	if chest_container == null:
		return
	var bester = null
	var best_d: float = 96.0
	for c in chest_container.get_children():
		if c == null or not is_instance_valid(c):
			continue
		var d: float = (c as Node2D).global_position.distance_to(pos)
		if d < best_d:
			best_d = d
			bester = c
	if bester == null:
		print("[MP][KISTE] keine in Reichweite slot=%d pos=(%.0f,%.0f)" % [slot, pos.x, pos.y])
		return
	bester.call("_on_open_timer_timeout")
	print("[MP][KISTE] geoeffnet slot=%d abstand=%.0f" % [slot, best_d])

func _kamera_ziel() -> Vector2:
	# v1.83: Ohne lokalen Spieler folgt die Kamera dem ersten verbundenen Handy,
	# sonst der Kartenmitte.
	var ziel: Vector2 = Vector2(float(MAP_COLS) * float(TILE_SIZE) * 0.5, float(MAP_ROWS) * float(TILE_SIZE) * 0.5)
	var quelle: String = "mitte"
	for s in players.keys():
		var p = players[s]
		if p != null and is_instance_valid(p):
			ziel = (p as Node2D).global_position
			quelle = "slot_%d" % int(s)
			break
	if Time.get_ticks_msec() - int(_kam_log_t) > 2000:
		_kam_log_t = Time.get_ticks_msec()
		print("[COUCH][KAMERA] ziel=(%.0f,%.0f) quelle=%s spieler=%d" % [
			ziel.x, ziel.y, quelle, players.size()])
	return ziel

# v1.83: Positionen der Spielfiguren aus dem neuen Kern uebernehmen.
# Server: eigene Wahrheit. Client: eigener Spieler praediziert, Fremde interpoliert.
func _mp_sync() -> void:
	var mp: Node = NetManager.mp_ref
	if mp == null or not is_instance_valid(mp):
		return
	var ist_client: bool = bool(mp.call("ist_client"))
	var mein: int = int(mp.get("mein_slot"))
	var jetzt: int = int(mp.get("tick")) + int(mp.get("versatz"))
	var fremd: Dictionary = mp.call("fremde_positionen", jetzt)
	for slot in players.keys():
		var node = players[slot]
		if node == null or not is_instance_valid(node):
			continue
		if "mp_gesteuert" in node:
			node.set("mp_gesteuert", true)
		var ziel: Vector2 = Vector2.INF
		if ist_client and int(slot) == mein:
			var e: Dictionary = mp.get("_eigener")
			if not e.is_empty():
				ziel = Vector2(float(e["x"]), float(e["y"]))
				# v1.84 (S6): Leben aus dem Snapshot auf die eigene Figur. Nur
				# Herz-Werte (1..10) uebernehmen - der Sim-Standard 100 heisst
				# "der Bildschirm hat noch kein echtes Leben geschickt".
				var hp_neu: int = int(e.get("hp", 0))
				if hp_neu > 0 and hp_neu <= 10 and is_instance_valid(player):
					if int(player.get("health")) != hp_neu:
						player.set("health", hp_neu)
						ui_manager.update_health(hp_neu, int(player.call("get_max_health")), 1)
						print("[MP][HP] slot=%d leben=%d quelle=snapshot" % [slot, hp_neu])
		elif not ist_client:
			var s: Dictionary = mp.call("zustand_von", int(slot))
			if not s.is_empty():
				ziel = Vector2(float(s["x"]), float(s["y"]))
		elif fremd.has(int(slot)):
			ziel = fremd[int(slot)]
		if ziel != Vector2.INF:
			(node as Node2D).global_position = ziel

func _alive_real_monsters() -> int:
	var n := 0
	for m in get_tree().get_nodes_in_group("monsters"):
		if is_instance_valid(m) and not m.ghost:
			n += 1
	return n

func _wave_spawn_pos(center: Vector2, far: bool = false) -> Vector2:
	# Bugfix Runde 9: Wellen-Monster MÜSSEN innerhalb der Welt spawnen.
	# Vorher: 520-900 px um den Helden ohne Begrenzung -> am Kartenrand landeten
	# sie hinter der Grenzwand, waren unerreichbar und die Welle war nie fertig
	# ("in Welle 2 spawnt nichts mehr").
	var b: Rect2 = map_generator.get_bounds()
	var margin := 130.0
	var dmin := 520.0 if far else 400.0
	var dmax := 830.0 if far else 700.0
	var best := center
	for attempt in range(20):
		var a := randf_range(0.0, TAU)
		var p: Vector2 = center + Vector2(cos(a), sin(a)) * randf_range(dmin, dmax)
		p.x = clampf(p.x, b.position.x + margin, b.end.x - margin)
		p.y = clampf(p.y, b.position.y + margin, b.end.y - margin)
		best = p
		if p.distance_to(center) >= 240.0:
			return p
	return best

func _start_wave() -> void: _waves_p()._start_wave()
