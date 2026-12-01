# NetManager.gd - Autoload: LAN-Multiplayer (ENet + UDP-Beacon-Discovery)
# Recherche-Basis: Godot High-Level-Multiplayer (ENetMultiplayerPeer) +
# PacketPeerUDP.set_broadcast_enabled / PacketUDPServer fuer die Hostliste.
extends Node

var ENET_PORT: int = 7777      # per COMIC_ENET_PORT aenderbar (Tests/mehrere Hosts)
const BEACON_PORT := 7778
const BEACON_TAG := "CSHV1"
const MAX_CLIENTS := 3          # Host + bis zu 3 Mitspieler (4 Spieler gesamt)
const SEND_HZ := 15.0
const MAX_PLAYERS := 4

var active: bool = false
var is_host: bool = false
# v1.83: neuer Mehrspieler-Kern. Ist mp_modus an, treibt MpNet die Spielfiguren;
# der alte Pfad (net_manager) bleibt unberuehrt und ist der Rueckfall
# (COMIC_NET=alt).
var mp_modus: bool = false
var mp_ref: Node = null
var partner_id: int = 0
var discovered: Dictionary = {}     # ip -> Anzeigename (alter TCP-Scan)
# v1.88 (P2): UDP-Anzeige der Bildschirm-Rechner. Laeuft im Autoload, damit die
# Geraeteliste schon VOR dem Beitritt gefuellt ist.
const DISCO_PORT: int = 7778
var anzeigen: Dictionary = {}        # ip -> {name, port, sitze, max, t}
var _disco_udp: PacketPeerUDP = null



func disco_start() -> String:
	set_process(true)
	if _disco_udp != null:
		return ""
	_disco_udp = PacketPeerUDP.new()
	var err: int = _disco_udp.bind(DISCO_PORT)
	if err != OK:
		print("[DISCO][FEHLER] bind port=%d err=%d grund=evtl_belegt" % [DISCO_PORT, err])
		_disco_udp = null
		return "WLAN-Suche auf Port %d fehlgeschlagen (%s)." % [DISCO_PORT, error_string(err)]
	print("[DISCO][LAUSCH] port=%d aktiv=true" % DISCO_PORT)
	return ""


func disco_poll() -> void:
	if _disco_udp == null:
		return
	var geaendert := false
	while _disco_udp.get_available_packet_count() > 0:
		var pkt: PackedByteArray = _disco_udp.get_packet()
		var ip_paket: String = _disco_udp.get_packet_ip()
		var j = JSON.parse_string(pkt.get_string_from_utf8())
		if not (j is Dictionary):
			continue
		var port := int(j.get("p", 0))
		if port < 1 or port > 65535 or not j.has("n"):
			continue
		var key := "%s:%d" % [ip_paket, port]
		var eintrag := {"ip": ip_paket, "name": str(j["n"]), "port": port,
			"sitze": int(j.get("s", 0)), "max": int(j.get("max", 4))}
		var alt: Dictionary = anzeigen.get(key, {})
		alt.erase("t")
		geaendert = geaendert or alt != eintrag
		eintrag["t"] = Time.get_ticks_msec() / 1000.0
		anzeigen[key] = eintrag
	if anzeigen.is_empty():
		return
	var jetzt: float = Time.get_ticks_msec() / 1000.0
	for k in anzeigen.keys():
		if jetzt - float((anzeigen[k] as Dictionary).get("t", 0.0)) > 6.0:
			anzeigen.erase(k)
			geaendert = true
	if geaendert:
		hosts_changed.emit()
var status_text: String = ""

# --- Lobby / Mehrspieler (Runde 10) ---
var player_count: int = 2           # gewuenschte Gesamtzahl (2-4), vor host_game setzen
var my_slot: int = 1                # Host = 1, Clients 2..4
var lobby: Dictionary = {}          # peer_id -> {slot, name, color, hat, ready}
var lobby_active: bool = false

signal lobby_changed
signal partner_state(x: float, y: float, hp: int, mx: int, weapon_name: String, angle_deg: float, shield: int)
signal partner_left
signal run_start_signal             # Host hat freigegeben -> Client startet
signal conn_failed(why: String)
signal hosts_changed
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)

var _broadcaster: PacketPeerUDP = null
var _listener: PacketPeerUDP = null
var _beacon_t: float = 0.0
var _dests_t: float = 0.0
var _beacon_dests: Array = []

func _ready() -> void:
	# v1.82 (Couch): Der Net-Manager muss AUCH im pausierten Baum weiter pollen.
	# Ursache von P1: beim Karten-Empfang pausiert der Client seinen SceneTree
	# (upgrades.gd:167, game_manager.gd:5068) - damit stand der ENet-Poll und der
	# Host erklaerte den Client nach dem Timeout fuer tot ("Verbindung verloren").
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("[NET][MULTI] process_mode=always grund=pause_stoppt_sonst_den_poll")
	var penv := OS.get_environment("COMIC_ENET_PORT")
	if penv != "":
		ENET_PORT = int(penv)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connection_failed.connect(_on_conn_failed)
	multiplayer.server_disconnected.connect(_on_server_down)
	multiplayer.connected_to_server.connect(_on_connected_ok)


# v1.61 (C4): Der Client baut beim Koop-Start die Karte auf (3,5 s) und haengt
# dabei 7 s im Main-Thread - ENet erklaerte ihn in dieser Zeit fuer tot
# ("Verbindung zum Host verloren"). Timeout auf 32 s / min 5 s anheben, damit
# der Aufbau die Verbindung nicht abreisst.
func _set_peer_timeout(id: int) -> void:
	var mp := multiplayer.multiplayer_peer
	if mp is ENetMultiplayerPeer:
		var ep: ENetPacketPeer = (mp as ENetMultiplayerPeer).get_peer(id)
		if ep != null:
			# ENet: limit = Paketzaehler, min/max = Millisekunden (limit < min < max)
			# v1.68 (D2): min 5000 -> 30000 ms. Der Client blockiert beim
			# Karten-Empfang / Biom-Wechsel teils >5 s im Main-Thread; der alte
			# Wert liess ENet den Host-Peer nach 5 s fuer tot erklaeren
			# (Client verlor den Host ~5 s nach dem Karten-Schicken).
			ep.set_timeout(120, 30000, 60000)
			print("[LAN][TIMEOUT] peer=%d limit=120 min=30000ms max=60000ms" % id)


func _on_connected_ok() -> void:
	print("[LAN][VERBUNDEN] server_id=%d" % multiplayer.get_unique_id())
	_set_peer_timeout(1)

# Broadcast-Ziele: Limited-Broadcast + Broadcast-Adresse jedes Interfaces.
# (Manche WLAN-Router/APs verwerfen 255.255.255.255 — dann greift die
#  Subnetz-Broadcast-Adresse, z.B. 192.168.1.255)
func _refresh_beacon_dests() -> void:
	_beacon_dests.clear()
	_beacon_dests.append("255.255.255.255")
	for iface in IP.get_local_interfaces():
		var bcs = iface.get("broadcasts", [])
		for b in bcs:
			if b != "" and not _beacon_dests.has(b):
				_beacon_dests.append(b)

# ---------------- Host ----------------
func host_game(wanted_players: int = 2) -> String:
	player_count = clampi(wanted_players, 2, MAX_PLAYERS)
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(ENET_PORT, player_count - 1)
	if err != OK:
		return "Server-Start fehlgeschlagen (Port %d belegt?)" % ENET_PORT
	multiplayer.multiplayer_peer = peer
	active = true
	is_host = true
	my_slot = 1
	partner_id = 0
	# Lobby: Host ist Slot 1 und immer "bereit"
	lobby.clear()
	lobby[1] = { "slot": 1, "name": "", "color": 0, "hat": 0, "ready": true, "host": true }
	lobby_active = true
	if _broadcaster == null:
		_broadcaster = PacketPeerUDP.new()
		_broadcaster.set_broadcast_enabled(true)   # Pflicht vor Broadcast (Godot-Doku)
		# Explizit auf einen freien lokalen Port binden, damit der Beacon-Socket
		# nicht mit dem ENet-Serverport (7777) kollidiert.
		_broadcaster.bind(0, "0.0.0.0")
	_broadcaster.set_dest_address("255.255.255.255", BEACON_PORT)
	_beacon_t = 0.0
	_dests_t = 0.0
	_refresh_beacon_dests()
	# Scan-Socket schliessen, falls offen (Host braucht keinen)
	stop_scan()
	set_process(true)
	status_text = "Host aktiv auf Port %d" % ENET_PORT
	return ""

# ---------------- Discovery (Scan) ----------------
func start_scan() -> String:
	discovered.clear()
	if _listener == null:
		_listener = PacketPeerUDP.new()
		var err: int = _listener.bind(BEACON_PORT, "0.0.0.0")
		if err != OK:
			_listener = null
			return "Scan nicht moeglich (Port %d belegt?)" % BEACON_PORT
	set_process(true)
	return ""

func stop_scan() -> void:
	if _disco_udp != null:
		_disco_udp.close()
		_disco_udp = null
	anzeigen.clear()
	if _listener != null:
		_listener.close()
		_listener = null

# ---------------- Client ----------------
func join_game(ip: String) -> String:
	var addr := ip.strip_edges()
	if addr == "":
		return "Keine IP angegeben"
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(addr, ENET_PORT)
	if err != OK:
		return "Verbindungsaufbau fehlgeschlagen"
	multiplayer.multiplayer_peer = peer
	active = true
	is_host = false
	stop_scan()
	status_text = "Verbinde mit %s ..." % addr
	return ""

func leave() -> void:
	if is_instance_valid(mp_ref):
		mp_ref.call("stoppe")
		mp_ref.queue_free()
	mp_ref = null
	mp_modus = false
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	active = false
	is_host = false
	partner_id = 0
	my_slot = 1
	lobby.clear()
	lobby_active = false
	if _broadcaster != null:
		_broadcaster.close()
		_broadcaster = null
	stop_scan()
	discovered.clear()
	set_process(false)

func has_partner() -> bool:
	return active and not multiplayer.get_peers().is_empty()

# ---------------- Polling ----------------
func _process(delta: float) -> void:
	# v1.88 (P2): UDP-Anzeigen der Bildschirme einsammeln.
	disco_poll()
	# Host sendet Beacon (0.6s Takt) an alle Broadcast-Adressen
	if is_host and _broadcaster != null:
		_beacon_t += delta
		_dests_t += delta
		if _dests_t >= 5.0:
			_dests_t = 0.0
			_refresh_beacon_dests()
		if _beacon_t >= 0.6:
			_beacon_t = 0.0
			var msg := "%s|%s|%d" % [BEACON_TAG, OS.get_name(), ENET_PORT]
			var buf := msg.to_utf8_buffer()
			for d in _beacon_dests:
				_broadcaster.set_dest_address(str(d), BEACON_PORT)
				_broadcaster.put_packet(buf)
	# Client lauscht auf Beacons
	if _listener != null:
		var changed := false
		while _listener.get_available_packet_count() > 0:
			var bytes: PackedByteArray = _listener.get_packet()
			var txt: String = bytes.get_string_from_utf8()
			if txt.begins_with(BEACON_TAG + "|"):
				var ip: String = _listener.get_packet_ip()
				var parts: PackedStringArray = txt.split("|")
				var nm: String = parts[1] if parts.size() > 1 else "Host"
				if not discovered.has(ip):
					discovered[ip] = nm
					changed = true
		if changed:
			hosts_changed.emit()

# ---------------- Zustands-Sync ----------------
func send_partner_state(pos: Vector2, hp: int, mx: int, weapon_name: String, angle_deg: float, shield: int) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	push_state.rpc(pos.x, pos.y, hp, mx, weapon_name, angle_deg, shield)

# Runde 49: LAN-Bugs - Signale fuer Upgrade-/Death-/Downed-Sync
signal upgrade_options_received(opts: Array)
signal upgrade_choice_received(slot: int, id: String)
signal upgrade_applied_received(slot: int, id: String)
signal game_over_data(score_v: int, best_v: int, gold_gain: int, gold_total: int)
signal downed_state_received(slot: int, is_downed: bool, hp: int, progress: float)


@rpc("any_peer", "call_remote", "unreliable")
func push_state(x: float, y: float, hp: int, mx: int, weapon_name: String, angle_deg: float, shield: int) -> void:
	partner_id = multiplayer.get_remote_sender_id()
	partner_state.emit(x, y, hp, mx, weapon_name, angle_deg, shield)

@rpc("authority", "call_local", "reliable")
func begin_run() -> void:
	run_start_signal.emit()

# ---------------- Callbacks ----------------
func _on_peer_connected(id: int) -> void:
	partner_id = id
	_set_peer_timeout(id)
	if is_host:
		# Lobby (Runde 10): NICHT automatisch starten — der Host drueckt START.
		if not lobby.has(id):
			lobby[id] = { "slot": _free_slot(), "name": "", "color": 0, "hat": 0, "ready": false, "host": false }
		h_lobby_broadcast()
		peer_joined.emit(id)

func _on_peer_disconnected(id: int) -> void:
	partner_id = 0
	if is_host and lobby.has(id):
		lobby.erase(id)
		h_lobby_broadcast()
	peer_left.emit(id)
	partner_left.emit()

func _free_slot() -> int:
	var used := [1]
	for k in lobby.keys():
		used.append(int(lobby[k]["slot"]))
	for s in range(2, MAX_PLAYERS + 1):
		if not used.has(s):
			return s
	return 2

func slot_of_peer(pid: int) -> int:
	if lobby.has(pid):
		return int(lobby[pid]["slot"])
	return 0

func occupied_slots() -> Array:
	var out: Array = []
	for k in lobby.keys():
		out.append(int(lobby[k]["slot"]))
	out.sort()
	return out

# ---------------- Lobby-Sync (Host -> alle) ----------------
func h_lobby_broadcast() -> void:
	if not is_host:
		return
	my_slot = 1
	if multiplayer.get_peers().is_empty():
		lobby_changed.emit()
		return
	coop_lobby.rpc(lobby, player_count)
	lobby_changed.emit()

func c_send_lobby_profile(nm: String, color: int, hat: int, rig: int = 0) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	# v1.83: rig MUSS mit - vorher kam beim Host immer 0 an und Fremdspieler
	# standen im Standardskin da.
	coop_profile.rpc_id(1, nm, color, hat, rig)

func c_send_lobby_ready(r: bool) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_ready.rpc_id(1, r)

# Host startet den Run fuer ALLE gleichzeitig
func h_start_run() -> void:
	if not is_host:
		return
	lobby_active = false
	coop_begin.rpc()

func all_ready() -> bool:
	for k in lobby.keys():
		if int(k) == 1:
			continue
		if not bool(lobby[k].get("ready", false)):
			return false
	return lobby.size() > 1

func _on_conn_failed() -> void:
	active = false
	conn_failed.emit("Verbindung fehlgeschlagen — IP/Host pruefen")

func _on_server_down() -> void:
	active = false
	partner_left.emit()

# ============================================================
# CO-OP (Phase 2): Host simuliert die EINE Welt, Client rendert + sendet Input
# ============================================================
var coop_role: int = 0      # 1 = Host, 2 = Client

signal coop_init_received(net_seed: int, chests: PackedFloat32Array, zone_data: PackedFloat32Array, biome: String, map_id: String, mode: int, diff: int, rdiff: String, season: String)
signal world_synced(score: int, combo: int, biome: String, freeze: float, rapid: float, gold: float, boss_hp: int, boss_max: int)
signal spectator_received(slot: int)
signal mobs_synced(data: PackedByteArray)
signal items_synced(data: PackedFloat32Array, types: PackedStringArray, rarities: PackedStringArray)
signal shot_synced(x: float, y: float, angle: float, slot: int)
# v1.70 (E4): Rundenzustand vom Host (runde, am_leben, gesamt, getoetet, phase, muenzen)
signal round_synced(runde: int, am_leben: int, gesamt: int, getoetet: int, phase: String, muenzen: int)
# v1.70 (E6): Runden-Shop
signal pause_synced(an: bool)
signal lobby_settings_received(mode: int, diff: int, rdiff: String, season: String, map_id: String)
signal round_shop_open_received(offen: bool)
signal round_shop_state_received(sk: PackedStringArray, sv: PackedInt32Array, herzen: int, leben: int, schild: int, muenzen: int)
signal round_buy_requested(peer_id: int, kind: String, id: String, rar: String, rabatt: bool)
signal enemy_shot_synced(x: float, y: float, angle: float, speed: float)
signal coop_game_over()
signal remote_input_received(peer_id: int, dx: float, dy: float, shoot: bool, angle: float)
signal coop_profile_received(peer_id: int, peer_name: String, color: int, hat: int, rig: int)
signal players_synced(data: PackedFloat32Array, weapons: PackedStringArray)

func h_send_profile(peer_name: String, color: int, hat: int, rig: int = 0) -> void:
	if multiplayer.get_peers().is_empty():
		return
	coop_profile.rpc(peer_name, color, hat, rig)

func c_send_profile(peer_name: String, color: int, hat: int, rig: int = 0) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_profile.rpc_id(1, peer_name, color, hat, rig)

# ---------- Host: senden ----------
func h_send_init(net_seed: int, chests: PackedFloat32Array, zone_data: PackedFloat32Array, biome: String, map_id: String = "", mode: int = 0, diff: int = 1, rdiff: String = "normal", season: String = "") -> void:
	# v1.70 (E1): Host-Einstellungen mit uebertragen. Vorher kamen nur Seed,
	# Kisten, Zonen, Biom und Karte an - der Client spielte mit SEINEM Modus
	# und SEINER Schwierigkeit (Beleg: lan_recon.md §5).
	coop_init.rpc(net_seed, chests, zone_data, biome, map_id, mode, diff, rdiff, season)
	print("[LAN][INIT-OUT] mode=%d grad=%d runden_grad=%s season=%s karte=%s" % [
		mode, diff, rdiff, season, map_id])

@rpc("authority", "call_remote", "reliable")
func coop_init(net_seed: int, chests: PackedFloat32Array, zone_data: PackedFloat32Array, biome: String, map_id: String = "", mode: int = 0, diff: int = 1, rdiff: String = "normal", season: String = "") -> void:
	coop_init_received.emit(net_seed, chests, zone_data, biome, map_id, mode, diff, rdiff, season)

func h_send_world(score_v: int, combo_v: int, biome: String, frz: float, rap: float, gold: float, bhp: int, bmx: int) -> void:
	coop_world.rpc(score_v, combo_v, biome, frz, rap, gold, bhp, bmx)


func h_send_mobs(data: PackedByteArray) -> void:
	if multiplayer.get_peers().is_empty():
		return
	coop_mobs.rpc(data)

func h_send_items(data: PackedFloat32Array, types: PackedStringArray, rarities: PackedStringArray) -> void:
	if multiplayer.get_peers().is_empty():
		return
	coop_items.rpc(data, types, rarities)

func h_send_shot(x: float, y: float, angle: float, slot: int = -1) -> void:
	coop_shot.rpc(x, y, angle, slot)

# v1.61 (C3): Gegner-Geschoss an die Clients spiegeln (nur Optik, kein Schaden).
func h_send_enemy_shot(x: float, y: float, angle: float, speed: float) -> void:
	if multiplayer.get_peers().is_empty():
		return
	coop_enemy_shot.rpc(x, y, angle, speed)


@rpc("authority", "call_remote", "unreliable_ordered")
func coop_enemy_shot(x: float, y: float, angle: float, speed: float) -> void:
	enemy_shot_synced.emit(x, y, angle, speed)

func h_send_game_over() -> void:
	coop_over.rpc()

# ---------- Client: senden ----------
func c_send_input(dir: Vector2, shoot: bool, angle: float) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_input.rpc_id(1, dir.x, dir.y, shoot, angle)

# ============================================================
# Runde 15: Wellen-/Shop-Zustand + Kisten-Interaktion (Nicht-Host)
# ============================================================
signal wave_state_received(wave_v: int, in_shop: bool, shop_t: float, remaining: int, coins_v: int, mode: int)
signal chest_open_request_received(pos: Vector2)

func h_send_wave_state(wave_v: int, in_shop: bool, shop_t: float, remaining: int, coins_v: int, mode: int) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_wave_state.rpc(wave_v, in_shop, shop_t, remaining, coins_v, mode)

@rpc("authority", "call_remote", "reliable")
func coop_wave_state(wave_v: int, in_shop: bool, shop_t: float, remaining: int, coins_v: int, mode: int) -> void:
	wave_state_received.emit(wave_v, in_shop, shop_t, remaining, coins_v, mode)

# ============================================================
# Runde 33: Variante B - eigener Shop pro Spieler
# ============================================================
signal shop_state_received(coins_by_slot: PackedInt32Array, ready_flags: PackedByteArray,
		level_v: int, xp_v: int, xp_need: int, level_need: int)
signal shop_buy_requested(item_id: String)
signal shop_offers_received(ids: PackedStringArray, prices: PackedInt32Array,
	bought: PackedByteArray, buys_left: int, buys_max: int)
signal shop_ready_received()

func h_send_shop_state(coins_by_slot: PackedInt32Array, ready_flags: PackedByteArray,
		level_v: int, xp_v: int, xp_need: int, level_need: int) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_shop_state.rpc(coins_by_slot, ready_flags, level_v, xp_v, xp_need, level_need)

@rpc("authority", "call_remote", "reliable")
func coop_shop_state(coins_by_slot: PackedInt32Array, ready_flags: PackedByteArray,
		level_v: int, xp_v: int, xp_need: int, level_need: int) -> void:
	shop_state_received.emit(coins_by_slot, ready_flags, level_v, xp_v, xp_need, level_need)

func c_send_shop_buy(item_id: String) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_shop_buy.rpc_id(1, item_id)

signal hit_requested(monster_id: int, damage: int)

@rpc("any_peer", "call_remote", "reliable")
func c_hit(monster_id: int, damage: int) -> void:
	# Client meldet einen Treffer - der Host entscheidet ueber den Schaden
	hit_requested.emit(monster_id, damage)


func c_send_hit(monster_id: int, damage: int) -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	c_hit.rpc_id(1, monster_id, damage)


@rpc("any_peer", "call_remote", "reliable")
func coop_shop_buy(item_id: String) -> void:
	shop_buy_requested.emit(item_id)


func h_send_shop_offers(ids: PackedStringArray, prices: PackedInt32Array,
		bought: PackedByteArray, buys_left: int, buys_max: int) -> void:
	# Runde 52: Der Client muss DIESELBEN Angebote sehen wie der Host.
	# Vorher zeigte er SHOP_ITEMS (Gesamtkatalog) und Kaeufe ausserhalb
	# des Angebots wurden stillschweigend abgelehnt.
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_shop_offers.rpc(ids, prices, bought, buys_left, buys_max)


@rpc("authority", "call_remote", "reliable")
func coop_shop_offers(ids: PackedStringArray, prices: PackedInt32Array,
		bought: PackedByteArray, buys_left: int, buys_max: int) -> void:
	shop_offers_received.emit(ids, prices, bought, buys_left, buys_max)

func c_send_shop_ready() -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_shop_ready.rpc_id(1)

@rpc("any_peer", "call_remote", "reliable")
func coop_shop_ready() -> void:
	shop_ready_received.emit()

# Runde 34: Ping-Markierung (Partner markiert eine Stelle)
signal ping_received(x: float, y: float)

func c_send_ping(x: float, y: float) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_ping.rpc_id(1, x, y)

@rpc("any_peer", "call_remote", "reliable")
func coop_ping(x: float, y: float) -> void:
	ping_received.emit(x, y)

func c_send_chest_open(pos: Vector2) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_chest_open.rpc_id(1, pos)

@rpc("any_peer", "call_remote", "reliable")
func coop_chest_open(pos: Vector2) -> void:
	chest_open_request_received.emit(pos)

func get_local_ip() -> String:
	# v1.88: Vorher gewann die ERSTE 192.168./10./172.-Adresse - bei aktivem
	# NordVPN war das 10.180.x (VPN-Adapter) und das Handy verband ins Leere.
	# Jetzt: echtes LAN (192.168) vor 172.16-31 vor 10.x, VPN-/VM-Adapter hinten.
	var kandidaten: Array = []
	for iface in IP.get_local_interfaces():
		if bool(iface.get("loopback", false)):
			continue
		var nm: String = str(iface.get("name", "")).to_lower()
		var strafe: int = 0
		if nm.contains("vpn") or nm.contains("nord") or nm.contains("wireguard") 				or nm.contains("tap") or nm.contains("virtualbox") or nm.contains("vethernet") 				or nm.contains("vmware") or nm.contains("hyper-v") or nm.contains("wsl") or nm.contains("docker") or nm.contains("default switch"):
			strafe = 100
		if nm.begins_with("{"):
			strafe += 150   # GUID-Adapter (Hyper-V/WSL) ohne Klarnamen
		for a in iface.get("addresses", []):
			var ip_s := str(a)
			if ip_s.begins_with("127."):
				continue
			var p: int = 600
			if ip_s.begins_with("192.168.56."):
				p = 900         # VirtualBox Host-Only
			elif ip_s.begins_with("192.168."):
				p = 1           # echtes Heim-LAN -> klare Prioritaet
			elif ip_s.begins_with("169.254."):
				p = 950         # link-local
			elif ip_s.begins_with("172."):
				p = 8   # inkl. Hotspot 172.19.x; WSL/Hyper-V/VPN werden ueber den NAMEN (GUID/vEthernet) aussortiert
			elif ip_s.begins_with("10.5."):
				p = 950         # v1.94: NordLynx/NordVPN typisch 10.5.0.0/24 -> hinten
			elif ip_s.begins_with("10."):
				p = 400         # VPN oft 10.x
			elif ip_s.begins_with("100."):
				p = 5           # v1.94: CGNAT/Tethering (Handy-Hotspot, Mobil) = echtes Geraete-Netz -> vorne
			if ip_s.ends_with(".1"):
				p += 400   # .1 = typische vSwitch-/Host-Gateway (WSL/Hyper-V/VBox), selten echter Client
			kandidaten.append([p + strafe, ip_s, nm])
	if OS.get_environment("COMIC_IPDEBUG") != "":
		for _k in kandidaten:
			print("[NET][IPDBG] score=%d ip=%s name=%s" % [int(_k[0]), str(_k[1]), str(_k[2])])
	kandidaten.sort_custom(func(a, b): return int(a[0]) < int(b[0]))
	if kandidaten.size() > 0:
		var best: Array = kandidaten[0]
		print("[NET][IP] gewaehlt=%s iface=%s kandidaten=%d" % [str(best[1]), str(best[2]), kandidaten.size()])
		return str(best[1])
	return "127.0.0.1"


# ---------- RPCs: Host -> Client (Autoritaet = Server) ----------

@rpc("authority", "call_remote", "reliable")
func coop_world(score_v: int, combo_v: int, biome: String, frz: float, rap: float, gold: float, bhp: int, bmx: int) -> void:
	world_synced.emit(score_v, combo_v, biome, frz, rap, gold, bhp, bmx)


# v1.70 (E4): Rundenzustand. Vorher gab es KEINEN Kanal dafuer - der Client
# kannte weder Rundennummer noch Monsterzahl noch Rundenende.
func h_send_round(runde: int, am_leben: int, gesamt: int, getoetet: int, phase: String, muenzen: int) -> void:
	coop_round.rpc(runde, am_leben, gesamt, getoetet, phase, muenzen)

@rpc("authority", "call_remote", "reliable")
func coop_round(runde: int, am_leben: int, gesamt: int, getoetet: int, phase: String, muenzen: int) -> void:
	round_synced.emit(runde, am_leben, gesamt, getoetet, phase, muenzen)


# v1.70 (E6): Runden-Shop zwischen Host und Client.
# Der Client konnte den Shop weder oeffnen noch kaufen - er pausierte nur
# lokal beim Host. Jetzt: Oeffnen/Schliessen, Zustand und Kaufanfragen.
# v1.70 (E12): Lobby zeigt die Host-Einstellungen (Modus, Grad, Jahreszeit, Karte).
# Vorher erfuhr der Client sie erst beim Run-Start (coop_init).
func h_send_lobby_settings(mode: int, diff: int, rdiff: String, season: String, map_id: String) -> void:
	coop_lobby_settings.rpc(mode, diff, rdiff, season, map_id)
	print("[LOBBY][EINST] out mode=%d grad=%d runden_grad=%s season=%s karte=%s" % [mode, diff, rdiff, season, map_id])

@rpc("authority", "call_remote", "reliable")
func coop_lobby_settings(mode: int, diff: int, rdiff: String, season: String, map_id: String) -> void:
	lobby_settings_received.emit(mode, diff, rdiff, season, map_id)


# v1.70 (E10): Pause des Hosts
func h_send_pause(an: bool) -> void:
	coop_pause.rpc(an)
	print("[PAUSE][NET] out an=%s" % str(an))

@rpc("authority", "call_remote", "reliable")
func coop_pause(an: bool) -> void:
	pause_synced.emit(an)


func h_send_round_shop_open(offen: bool) -> void:
	coop_round_shop_open.rpc(offen)
	print("[WSHOP][NET] out offen=%s" % str(offen))

@rpc("authority", "call_remote", "reliable")
func coop_round_shop_open(offen: bool) -> void:
	round_shop_open_received.emit(offen)

func h_send_round_shop_state(sk: PackedStringArray, sv: PackedInt32Array, herzen: int, leben: int, schild: int, muenzen: int) -> void:
	coop_round_shop_state.rpc(sk, sv, herzen, leben, schild, muenzen)

@rpc("authority", "call_remote", "reliable")
func coop_round_shop_state(sk: PackedStringArray, sv: PackedInt32Array, herzen: int, leben: int, schild: int, muenzen: int) -> void:
	round_shop_state_received.emit(sk, sv, herzen, leben, schild, muenzen)

func c_send_round_buy(kind: String, id: String, rar: String, rabatt: bool) -> void:
	c_round_buy.rpc_id(1, kind, id, rar, rabatt)
	print("[WSHOP][NET] kauf_anfrage kind=%s id=%s rar=%s rabatt=%s" % [kind, id, rar, str(rabatt)])

@rpc("any_peer", "call_remote", "reliable")
func c_round_buy(kind: String, id: String, rar: String, rabatt: bool) -> void:
	if not multiplayer.is_server():
		return
	round_buy_requested.emit(multiplayer.get_remote_sender_id(), kind, id, rar, rabatt)


@rpc("authority", "call_remote", "unreliable")
func coop_mobs(data: PackedByteArray) -> void:
	mobs_synced.emit(data)

@rpc("authority", "call_remote", "unreliable")
func coop_items(data: PackedFloat32Array, types: PackedStringArray, rarities: PackedStringArray) -> void:
	items_synced.emit(data, types, rarities)

@rpc("authority", "call_remote", "unreliable")
func coop_shot(x: float, y: float, angle: float, slot: int = -1) -> void:
	shot_synced.emit(x, y, angle, slot)

@rpc("authority", "call_remote", "reliable")
func coop_over() -> void:
	coop_game_over.emit()


# Runde 49: "Run verloren" MIT Daten (Score/Gold) an alle Clients.
# Der bestehende coop_over bleibt fuer die einfache Variante.
func h_send_game_over_data(score_v: int, best_v: int, gold_gain: int, gold_total: int) -> void:
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_game_over_data.rpc(score_v, best_v, gold_gain, gold_total)


@rpc("authority", "call_remote", "reliable")
func coop_game_over_data(score_v: int, best_v: int, gold_gain: int, gold_total: int) -> void:
	game_over_data.emit(score_v, best_v, gold_gain, gold_total)

# ---------- RPC: Client -> Host ----------
@rpc("any_peer", "call_remote", "unreliable")
func coop_input(dx: float, dy: float, shoot: bool, angle: float) -> void:
	if not is_host:
		return
	remote_input_received.emit(multiplayer.get_remote_sender_id(), dx, dy, shoot, angle)

# Profil (Name/Farbe/Hut) — im Run in beide Richtungen, in der Lobby Client -> Host
@rpc("any_peer", "call_remote", "reliable")
func coop_profile(peer_name: String, color: int, hat: int, rig: int = 0) -> void:
	var from_id := multiplayer.get_remote_sender_id()
	if is_host and lobby.has(from_id):
		lobby[from_id]["name"] = peer_name
		lobby[from_id]["color"] = color
		lobby[from_id]["hat"] = hat
		lobby[from_id]["rig"] = rig
		h_lobby_broadcast()
	coop_profile_received.emit(from_id, peer_name, color, hat, rig)

@rpc("any_peer", "call_remote", "reliable")
func coop_ready(r: bool) -> void:
	var from_id := multiplayer.get_remote_sender_id()
	if is_host and lobby.has(from_id):
		lobby[from_id]["ready"] = r
		h_lobby_broadcast()

# Lobby-Stand (Host -> Clients)
@rpc("authority", "call_remote", "reliable")
func coop_lobby(data: Dictionary, maxp: int) -> void:
	lobby = data
	player_count = maxp
	var my_id := multiplayer.get_unique_id()
	if lobby.has(my_id):
		my_slot = int(lobby[my_id]["slot"])
	lobby_changed.emit()

# Host gibt den Run frei -> alle starten gleichzeitig
@rpc("authority", "call_local", "reliable")
func coop_begin() -> void:
	lobby_active = false
	run_start_signal.emit()

# Alle Spieler-Zustaende (Host -> Clients)
func h_send_players(data: PackedFloat32Array, weapons: PackedStringArray) -> void:
	if multiplayer.get_peers().is_empty():
		return
	coop_players.rpc(data, weapons)

@rpc("authority", "call_remote", "unreliable")
func coop_players(data: PackedFloat32Array, weapons: PackedStringArray) -> void:
	players_synced.emit(data, weapons)


# ============================================================
# Runde 49: LAN-Sync fuer Upgrade-Fenster, Upgrades, Game-Over
# und Downed/Revive. Der HOST ist autoritativ, der CLIENT zeigt an.
# ============================================================


func h_send_upgrade_options(opts: Array) -> void:
	# Runde 49: Der Host schickt die 3 Upgrade-Optionen an alle Clients
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_upgrade_options.rpc(opts)


@rpc("authority", "call_remote", "reliable")
func coop_upgrade_options(opts: Array) -> void:
	upgrade_options_received.emit(opts)


func h_apply_upgrade(slot: int, id: String) -> void:
	# Runde 49: Der Host bestaetigt eine Upgrade-Wahl
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_apply_upgrade.rpc(slot, id)


@rpc("authority", "call_remote", "reliable")
func coop_apply_upgrade(slot: int, id: String) -> void:
	upgrade_applied_received.emit(slot, id)


signal revive_request_received(slot: int, active: bool)

signal busy_received(slot: int, busy: bool)


func c_send_busy(busy: bool) -> void:
	# B3: Client meldet dem Host, dass er Karten waehlt (Welt laeuft weiter,
	# er ist in dieser Zeit unverwundbar).
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_busy_rpc.rpc_id(1, busy)


@rpc("any_peer", "call_remote", "reliable")
func coop_busy_rpc(busy: bool) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = multiplayer.get_remote_sender_id()
	busy_received.emit(int(slot_of_peer(pid)), busy)


func c_send_revive(slot: int, active: bool) -> void:
	# Client meldet dem Host, dass er beim liegenden Partner aufweckt.
	if not active or multiplayer.get_peers().is_empty():
		pass
	rpc_id(1, "srv_revive_request", slot, active)


@rpc("any_peer", "call_remote", "reliable")
func srv_revive_request(slot: int, active: bool) -> void:
	if not multiplayer.is_server():
		return
	revive_request_received.emit(slot, active)


func h_send_downed_state(slot: int, is_downed: bool, hp: int, progress: float) -> void:
	# Runde 49: Downed/Revive-Zustand (unreliable reicht - 10 Hz)
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_downed_state.rpc(slot, is_downed, hp, progress)


func h_send_spectator(slot: int) -> void:
	# Runde 51: Ein Spieler ist endgueltig tot und wird Zuschauer
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_spectator.rpc(slot)


@rpc("authority", "call_remote", "reliable")
func coop_spectator(slot: int) -> void:
	spectator_received.emit(slot)


@rpc("authority", "call_remote", "unreliable")
func coop_downed_state(slot: int, is_downed: bool, hp: int, progress: float) -> void:
	downed_state_received.emit(slot, is_downed, hp, progress)


func c_send_upgrade_choice(slot: int, id: String) -> void:
	# Runde 49: Client -> Host: "ich habe Upgrade X gewaehlt"
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_upgrade_choice.rpc_id(1, slot, id)


@rpc("any_peer", "call_remote", "reliable")
func coop_upgrade_choice(slot: int, id: String) -> void:
	upgrade_choice_received.emit(slot, id)


func h_send_upgrade_applied(slot: int, id: String) -> void:
	# Runde 49: Host -> alle: "Upgrade X wurde angewendet"
	if not active or multiplayer.get_peers().is_empty():
		return
	coop_upgrade_applied.rpc(slot, id)


@rpc("authority", "call_remote", "reliable")
func coop_upgrade_applied(slot: int, id: String) -> void:
	upgrade_applied_received.emit(slot, id)
