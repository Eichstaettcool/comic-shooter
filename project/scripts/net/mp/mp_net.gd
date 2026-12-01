# mp_net.gd — v1.83: der Mehrspieler-Kern als laufender Dienst.
# Eine Autorität (Server/Bildschirm), Handys schicken Eingaben, der Server schickt
# Snapshots. Der Kern kennt keine Gegner, keine Waffen - nur Spielerzustand und
# Ereignisse. Alles andere (Monster, Kisten, Shop) haengt sich ueber `ereignis` an.
#
# Aufgabenverteilung:
#   Server: simuliert alle Spieler (MpSim), verschickt 20 Snapshots/s, verteilt
#           Ereignisse reliable, haelt Slots 20 s warm (Reconnect).
#   Client: praediziert den eigenen Spieler, gleicht gegen Snapshot ab, rechnet
#           nach, interpoliert die anderen mit 100 ms Puffer.
extends Node

const Proto = preload("res://scripts/net/mp/protocol.gd")
const Sim = preload("res://scripts/net/mp/sim.gd")

signal snapshot_angekommen(snap: Dictionary)
signal ereignis_angekommen(art: int, daten: Dictionary)
signal spieler_verbunden(slot: int, name: String)
signal spieler_getrennt(slot: int, grund: int)
signal profil_empfangen(slot: int, profil: Dictionary)
signal shop_geaendert(slot: int, daten: Dictionary)   # v1.84 (S2): Shop-Stand je Sitz
# v1.93: Lobby-Paket (P_LOBBY). von_slot = Absender-Slot (Server) bzw. eigener Slot (Client).
signal lobby_paket(von_slot: int, untertyp: int, daten: Dictionary)

signal sitz_bestaetigt(slot: int)
signal verbindung_verloren(grund: String)

const HANDSHAKE_TIMEOUT := 15.0

enum Rolle { AUS, SERVER, CLIENT }

const SLOT_WARM_SEK: float = 20.0
const INTERP_PUFFER: float = 0.1     # 100 ms
const MAX_SPIELER: int = 6

var rolle: int = Rolle.AUS
var mein_slot: int = 0
var _inp_gesamt: int = 0
var laeuft: bool = false

var tr: MPTransport = null    # B188-1: Kapsel um ENetConnection (mp_transport.gd)

# v1.88 (P2): Anzeige/Discovery ohne IP-Tippen. Der Server ruft alle 1,5 s per
# UDP-Broadcast, Clients sammeln die Eintraege fuer die Geraeteliste.
signal anzeige_empfangen
var port_num: int = 0
const ANZEIGE_SKRIPT := preload("res://scripts/net/mp/mp_annzeige.gd")
var anzeige = null    # MPAnzeige — v1.88 Split (SPEC A1)

var tick: int = 0
var versatz: int = 0
var rtt_ms: float = 0.0
var zustand: Dictionary = {}          # A4: letzte Zustandsfelder aus dem Snapshot
var _eigener: Dictionary = {}         # letzter eigener Zustand (Fallback nach Uhrenkorrektur)

# Spielerzustand: slot -> Dictionary (id, x, y, vx, vy, hp, flags, name)
var spieler: Dictionary = {}
var waende: Array = []
var gm: Node = null

# Server
var _puffer: Dictionary = {}         # slot -> {tick: input}
var _ack: Dictionary = {}            # slot -> seq
var _peer_slot: Dictionary = {}      # peer id -> slot
var _slot_peer: Dictionary = {}      # slot -> peer id
var _slot_warm: Dictionary = {}      # slot -> Zeitstempel, an dem er frei wird
var _namen: Dictionary = {}          # slot -> Name
var _snaps_s: int = 0
var _bytes_s: int = 0
var _sek_t: float = 0.0
var _sekunde: int = 0
var _abgelehnt: int = 0

# Client
var _seq: int = 0
var _pred: Dictionary = {}           # tick -> zustand
var _hist: Dictionary = {}           # tick -> input
var _snap_alt: Array = []            # [{tick, entities}] fuer Interpolation
var _ent_state: Dictionary = {}      # id -> letzte bekannte Entity (Delta-Zusammenbau)
var _synchron: bool = false
var _korrekturen: int = 0
var _drift: int = 0
var _fehler_summe: float = 0.0
var _fehler_max: float = 0.0
var _fehler_n: int = 0
var _snaps_gut: int = 0
var _snaps_fehlt: int = 0
var _letzter_snap: int = -1
var _begruesst: bool = false
var _verbinde_seit: float = 0.0
var _slot_token: String = ""
var mein_profil: Dictionary = {"name": "Handy", "color": 0, "hat": 0, "rig": 0}
var profile: Dictionary = {}        # slot -> {name, color, hat, rig}
var _profil_letzte: Dictionary = {}  # fuer "nur bei Aenderung anwenden"
var _slot_token_map: Dictionary = {} # slot -> Token des Handys (fuer Reconnect)
var _letzte_move: Dictionary = {}    # slot -> letzte Bewegung (Server)
var _letzte_tasten: Dictionary = {}  # slot -> letzte Tasten (Feuer-Bit)
var _letzte_ziel: Dictionary = {}    # slot -> letzte Zielrichtung (aim)
var _feuer_log: int = 0
var _monster_ids: Dictionary = {}    # Instanz-ID -> Net-ID (128+)
var _naechste_monster_id: int = 128
var gegner_texturen := true
var _puppen: Dictionary = {}         # Client: Net-ID -> Anzeige-Knoten
var _puppen_neu: int = 0
var _puppen_weg: int = 0
var _delta_gespart: int = 0          # Entities, die ein Delta nicht mitschickt
var _ent_je_snap: int = 0            # Entities je Snapshot (Summe fuer den Bericht)
var _letzte_felder_json: String = "" # Zustandsfelder nur bei Aenderung senden
var _shop_letzte_json: String = ""   # v1.84: Shop-Stand des eigenen Sitzes (Log/UI)
var _hp_letzte: int = -1             # v1.84 (S6): zuletzt gemeldetes eigenes Leben
var _letzte_ent: Dictionary = {}     # id -> [x, y, hp, typ, flags] fuer das Delta

# Lokale Eingabe (wird vom Spieler-Controller gesetzt)
var eingabe_move: Vector2 = Vector2.ZERO
var eingabe_ziel: Vector2 = Vector2.RIGHT
var eingabe_tasten: int = 0


func _ready() -> void:
	# B187-2: Pause stoppt den _physics_process von INHERIT-Knoten. Beim
	# Runstart baut der Bildschirm die Welt und pausiert - der Kern durfte
	# dabei nie schweigen, sonst lief dem Handy der ENet-Timeout ab
	# (snaps/s=0 ab Runstart, Peer raus nach ~6 s). Dieselbe Lehre wie
	# [NET][MULTI] process_mode=always im alten NetManager.
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_physics_process(true)
	anzeige = ANZEIGE_SKRIPT.new(self)
	_slot_token = _token_laden()
	print("[MP][TOKEN] vorhanden=%s" % ("ja" if _slot_token != "" else "nein"))


func _token_laden() -> String:
	if FileAccess.file_exists("user://mp_token.cfg"):
		var f: FileAccess = FileAccess.open("user://mp_token.cfg", FileAccess.READ)
		if f != null:
			var t: String = f.get_as_text().strip_edges()
			f.close()
			if t.length() >= 8:
				return t
	var neu: String = "%08x%08x" % [randi(), randi()]
	var w: FileAccess = FileAccess.open("user://mp_token.cfg", FileAccess.WRITE)
	if w != null:
		w.store_string(neu)
		w.close()
	return neu


func starte_server(port: int = 7791, max_verbindungen: int = 4) -> int:
	stoppe()
	tr = MPTransport.new()
	# v1.93: explizite Bind-IP per Env (Tests/mehrdeutige Adapter wie VPN/Hotspot).
	var _bip: String = str(OS.get_environment("COMIC_BIND_IP"))
	if _bip == "":
		_bip = "*"
	var err: int = tr.start_server(port, max_verbindungen, _bip)
	print("[MP][START] bind_ip=%s" % _bip)
	if err != OK:
		print("[MP][FEHLER] server create=%d port=%d" % [err, port])
		tr = null
		return err
	# B188-1: Kein ENetMultiplayerPeer mehr - die Kapsel pumpt service()-Events
	# selbst, die MultiplayerAPI (Offline-Peer fuer alte rpc()) ist aussen vor.
	rolle = Rolle.SERVER
	mein_slot = 1
	port_num = port
	laeuft = true
	print("[MP][START] rolle=server port=%d max=%d tick_hz=%d snap_hz=%d delay=%d" % [
		port, max_verbindungen, Proto.TICK_HZ, Proto.TICK_HZ / Proto.SNAP_EVERY, Proto.INPUT_DELAY])
	return OK


func starte_client(ip: String, port: int = 7791) -> int:
	stoppe()
	tr = MPTransport.new()
	var err: int = tr.start_client(ip, port)
	if err != OK:
		print("[MP][FEHLER] client create=%d ip=%s port=%d" % [err, ip, port])
		tr = null
		return err
	rolle = Rolle.CLIENT
	mein_slot = 0
	port_num = port
	laeuft = true
	_verbinde_seit = Time.get_ticks_msec() / 1000.0
	_begruesst = false
	_synchron = false
	print("[MP][START] rolle=client ip=%s port=%d" % [ip, port])
	return OK


func stoppe() -> void:
	if tr != null:
		if OS.get_environment("COMIC_MPDEBUG") == "1":
			print("[MP][STOPPE] verbunden=%s" % str(tr.status_verbunden()))
			print_stack()
		tr.shutdown()
	for puppe in _puppen.values():
		if is_instance_valid(puppe):
			puppe.queue_free()
	_puppen.clear()
	tr = null
	rolle = Rolle.AUS
	laeuft = false
	tick = 0
	versatz = 0
	spieler.clear()
	_pred.clear()
	_hist.clear()
	_snap_alt.clear()
	_puffer.clear()
	_peer_slot.clear()
	_slot_peer.clear()
	_slot_warm.clear()
	_ack.clear()
	_begruesst = false
	_synchron = false
	print("[MP][STOP] aufgeraeumt")


# ------------------------------------------------------------------ Karten
func setze_waende(liste: Array) -> void:
	waende = liste
	print("[MP][WAND] eintraege=%d" % waende.size())


# ------------------------------------------------------------------ Spieler
func spieler_anlegen(slot: int, name: String, pos: Vector2) -> void:
	var p: Dictionary = Sim.leer(slot)
	p["x"] = pos.x
	p["y"] = pos.y
	p["name"] = name
	# v1.96 (B196-3): einmalige Spawn-Korrektur, falls der Startpunkt in einem
	# Monster liegt. Der laufende Tick darf NICHT mehr schieben (monster_ausweichen).
	p = Sim.spawn_ausweichen(p, _monster_kreise())
	spieler[slot] = p
	_namen[slot] = name
	_puffer[slot] = {}
	print("[MP][SPIELER] angelegt slot=%d name=%s pos=(%.0f,%.0f) anzahl=%d" % [
		slot, name, pos.x, pos.y, spieler.size()])


func eingabe_setzen(move: Vector2, ziel: Vector2, tasten: int) -> void:
	eingabe_move = move
	eingabe_ziel = ziel
	eingabe_tasten = tasten


# ------------------------------------------------------------------ Ereignisse (A5)
func sende_ereignis(art: int, daten: Dictionary) -> void:
	if rolle != Rolle.SERVER or tr == null:
		return
	var b := PackedByteArray()
	b.resize(64)
	b[0] = 6                      # P_EVENT
	b[1] = Proto.VERSION
	b.encode_u8(2, art & 0xFF)
	b.encode_u16(3, 0)
	var txt: PackedByteArray = JSON.stringify(daten).to_utf8_buffer()
	var n: int = mini(txt.size(), 60)
	b.encode_u16(5, n)
	for i in range(n):
		b[7 + i] = txt[i]
	b.resize(7 + n)
	tr.send_an_alle(Proto.CH_EVENT, b, true)


func ereignis_senden(art: int, daten: Dictionary) -> void:
	# Vom Handy zum Server (Schuss, Kauf, Kiste).
	if rolle != Rolle.CLIENT or tr == null:
		return
	var b := PackedByteArray()
	b.resize(64)
	b[0] = 6
	b[1] = Proto.VERSION
	b.encode_u8(2, art & 0xFF)
	b.encode_u16(3, 0)
	var txt: PackedByteArray = JSON.stringify(daten).to_utf8_buffer()
	var n: int = mini(txt.size(), 60)
	b.encode_u16(5, n)
	for i in range(n):
		b[7 + i] = txt[i]
	b.resize(7 + n)
	tr.send(1, Proto.CH_EVENT, b, true)


# ------------------------------------------------------------------ Lobby (P_LOBBY)
func sende_lobby(untertyp: int, daten: Dictionary, ziel: int = -1) -> void:
	if tr == null:
		return
	var seq: int = int(daten.get("seq", 0))
	var b: PackedByteArray
	match untertyp:
		Proto.L_REQ_SET:
			b = Proto.encode_lobby_req_set(seq, int(daten.get("feld", 0)), int(daten.get("wert", 0)), int(daten.get("slot", 0)))
		Proto.L_STATE:
			b = Proto.encode_lobby_state(seq, str(daten.get("json", "{}")))
		Proto.L_READY:
			b = Proto.encode_lobby_ready(seq, int(daten.get("slot", 0)), bool(daten.get("bereit", false)))
		Proto.L_PHASE:
			b = Proto.encode_lobby_phase(seq, int(daten.get("phase", 0)), int(daten.get("countdown", -1)))
		Proto.L_REJECT:
			b = Proto.encode_lobby_reject(seq, int(daten.get("grund", 0)))
		Proto.L_NAME:
			b = Proto.encode_lobby_name(seq, int(daten.get("slot", 0)), str(daten.get("name", "")))
		_:
			return
	if rolle == Rolle.SERVER:
		if ziel > 0:
			tr.send(ziel, Proto.CH_EVENT, b, true)
		else:
			tr.send_an_alle(Proto.CH_EVENT, b, true)
	else:
		tr.send(1, Proto.CH_EVENT, b, true)
	print("[MP][LOBBY] sende untertyp=%d seq=%d bytes=%d rolle=%d" % [untertyp, seq, b.size(), rolle])


func _lobby_lesen(von: int, pkt: PackedByteArray) -> void:
	var d: Dictionary = Proto.decode_lobby(pkt)
	if d.is_empty():
		return
	var slot: int = int(_peer_slot.get(von, 0)) if rolle == Rolle.SERVER else int(d.get("slot", mein_slot))
	print("[MP][LOBBY] recv von=%d slot=%d untertyp=%d rolle=%d" % [von, slot, int(d.get("untertyp", 0)), rolle])
	lobby_paket.emit(slot, int(d.get("untertyp", 0)), d)


# ------------------------------------------------------------------ Tick
func _physics_process(delta: float) -> void:
	if not laeuft or tr == null:
		return
	# B188-1: Die Kapsel holt Events (join/leave/paket) aus ENetConnection.
	tr.pump()
	_events_verarbeiten()
	if not laeuft:
		return
	if rolle == Rolle.CLIENT and not _synchron and Time.get_ticks_msec() / 1000.0 - _verbinde_seit >= HANDSHAKE_TIMEOUT:
		_client_fehler("Keine Antwort vom Host. IP, Port und WLAN prüfen.")
		return
	anzeige.pflegen(0.0 if delta <= 0.0 else delta)
	if rolle == Rolle.CLIENT and not _begruesst and tr.status_verbunden():
		_begruesst = true
		_hello_senden()
	# Fester Tick: 60 Hz, unabhaengig von der Framerate.
	_tick_akkumulieren(delta)


func _events_verarbeiten() -> void:
	while laeuft and not tr.events.is_empty():
		var ev: Array = tr.events.pop_front()
		if ev.is_empty():
			continue
		if ev[0] is String:
			match str(ev[0]):
				MPTransport.E_JOIN:
					_on_peer_connected(int(ev[1]))
				MPTransport.E_LEAVE:
					if rolle == Rolle.CLIENT:
						_client_fehler("Verbindung zum Host getrennt.")
					elif int(ev[1]) > 0:
						_on_peer_disconnected(int(ev[1]))
				_:
					pass
		elif ev.size() == 2 and ev[0] is int:
			_paket_verarbeiten(int(ev[0]), ev[1])


var _acc: float = 0.0


func _tick_akkumulieren(delta: float) -> void:
	_acc += delta
	var n: int = 0
	while _acc >= Proto.DT:
		_acc -= Proto.DT
		tick += 1
		if rolle == Rolle.SERVER:
			_server_tick()
		else:
			_client_tick()
		n += 1
		if n > 8:
			_acc = 0.0
			break
	_sek_t += delta
	if _sek_t >= 1.0:
		_sek_t -= 1.0
		_sekunde += 1
		_bericht()


func _im_shop(slot: int) -> bool:
	# v1.84 (S4): Sitz steht im Shop (aus Sicht des Bildschirms).
	if gm == null or not gm.has_method("mp_slot_im_shop"):
		return false
	return bool(gm.call("mp_slot_im_shop", int(slot)))


func _modifikatoren(slot: int) -> Dictionary:
	# Tempo-Modifikatoren gehoeren in den Zustand, nicht in die Bewegung allein -
	# sonst praediziert das Handy mit anderen Werten als der Bildschirm.
	var d: Dictionary = {"speed": 1.0, "drift": 0.0, "slow": 1.0}
	if gm == null:
		return d
	var arr = gm.get("players")
	if arr is Dictionary and (arr as Dictionary).has(slot):
		var n = arr[slot]
		if n != null and is_instance_valid(n):
			if n.get("speed_mult") != null:
				d["speed"] = float(n.get("speed_mult"))
			if n.get("slow_time") != null and float(n.get("slow_time")) > 0.0:
				d["slow"] = 0.6
	if gm.has_method("get_drift"):
		d["drift"] = clampf(float(gm.call("get_drift")), 0.0, 0.85)
	return d


func _monster_entities() -> Array:
	# Ids 128+ sind Gegner, 1..5 Spieler - so kann nichts kollidieren.
	var aus: Array = []
	if gm == null:
		return aus
	var cont = gm.get("monster_container")
	if cont == null or not is_instance_valid(cont):
		return aus
	for m in (cont as Node).get_children():
		if m == null or not is_instance_valid(m) or not (m as Node).is_inside_tree():
			continue
		var inst: int = int(m.get_instance_id())
		var id: int = int(_monster_ids.get(inst, 0))
		if id == 0:
			id = _naechste_monster_id
			_naechste_monster_id = 128 + ((_naechste_monster_id - 128 + 1) % 127)
			_monster_ids[inst] = id
		var typ: int = 0
		if m.get("type") != null:
			typ = int(m.get("type")) & 0x7F
		var hp: int = 1
		if m.get("current_health") != null:
			hp = int(m.get("current_health"))
		var _n2d := m as Node2D
		if _n2d == null or not is_instance_valid(_n2d):
			continue
		var pos: Vector2 = _n2d.global_position
		aus.append({"id": id, "typ": typ, "flags": 0, "anim": 0,
			"x": pos.x, "y": pos.y, "vx": 0.0, "vy": 0.0, "hp": hp})
	return aus


func _monster_kreise() -> Array:
	# Positionen der Monster als Ausweich-Kreise (Server: echte, Client: Puppen).
	var arr: Array = []
	if rolle == Rolle.CLIENT:
		for id in _puppen.keys():
			var n = _puppen[id]
			if n != null and is_instance_valid(n):
				arr.append((n as Node2D).global_position)
	else:
		for m in get_tree().get_nodes_in_group("monsters"):
			if m != null and is_instance_valid(m):
				arr.append((m as Node2D).global_position)
	return arr


func _server_tick() -> void:
	var t_sim: int = tick - Proto.INPUT_DELAY
	if t_sim <= 0:
		return
	var e: Array = []
	for slot in spieler.keys():
		var p: Dictionary = spieler[slot]
		var move: Vector2 = Vector2.ZERO
		if int(slot) == 1:
			# Bildschirm spielt selbst (kein Handy): lokale Eingabe.
			move = eingabe_move
		else:
			var pu: Dictionary = _puffer.get(slot, {})
			var inp: Dictionary = pu.get(t_sim, {})
			if not inp.is_empty():
				pu.erase(t_sim)
				_letzte_move[slot] = Vector2(inp.get("move", Vector2.ZERO))
				_letzte_tasten[slot] = int(inp.get("buttons", 0))
				_letzte_ziel[slot] = Vector2(inp.get("aim", Vector2.ZERO))
			move = Vector2(_letzte_move.get(slot, Vector2.ZERO))
		# v1.84 (S4): im Shop steht der Sitz still - die Position bleibt, wo sie war.
		if _im_shop(int(slot)):
			move = Vector2.ZERO
		var mod: Dictionary = _modifikatoren(int(slot))
		p["speed_mult"] = float(mod["speed"])
		p["drift"] = float(mod["drift"])
		p["slow"] = float(mod["slow"])
		p = Sim.schritt_mit_waenden(p, move, Proto.DT, waende)
		p = Sim.monster_ausweichen(p, _monster_kreise())
		# v1.84 (S6): echtes Leben der Figur in den Snapshot - das Handy soll
		# denselben Balken zeigen wie der Bildschirm.
		var fig = null
		if gm != null:
			var tab = gm.get("players")
			if tab is Dictionary:
				fig = (tab as Dictionary).get(int(slot), null)
		if fig != null and is_instance_valid(fig) and fig.get("health") != null:
			p["hp"] = int(fig.get("health"))
		# v1.94: Blickrichtung + Feuer der Handy-Eingabe am Bildschirm anwenden.
		# (Der mp-Zweig der Figur pflegt weder facing_flip noch Schuss-Cooldown selbst.)
		if int(slot) != 1 and fig != null and is_instance_valid(fig):
			if absf(move.x) > 0.05:
				fig.set("facing_direction", Vector2(signf(move.x), 0.0))
				fig.call("_update_facing_visuals")
			var wc: float = float(fig.get("weapon_cooldown"))
			if wc > 0.0:
				wc = maxf(0.0, wc - Proto.DT)
				fig.set("weapon_cooldown", wc)
				if wc <= 0.0:
					fig.set("can_shoot", true)
			var feuer_an: bool = (int(_letzte_tasten.get(int(slot), 0)) & 1) == 1
			if feuer_an and bool(fig.get("can_shoot")):
				var _z: Vector2 = Vector2(_letzte_ziel.get(int(slot), Vector2.ZERO))
				if _z != Vector2.ZERO:
					fig.set("facing_direction", _z.normalized())
					fig.call("_update_facing_visuals")
				fig.call("_shoot")
				_feuer_log += 1
				if _feuer_log % 5 == 1:
					print("[MP][FEUER] slot=%d schuss=%d" % [int(slot), _feuer_log])
		spieler[slot] = p
		e.append(Sim.entity(p))
	# Gegner: Position, Typ, Leben - alles, was das Handy zum Zeichnen braucht.
	e.append_array(_monster_entities())
	if tick % Proto.SNAP_EVERY == 0:
		var voll: bool = (tick % Proto.FULL_SNAP_EVERY) == 0
		# Gegner nur mit halber Rate (10 Hz) - sie bewegen sich langsamer als Spieler
		# und sparen damit die Haelfte ihres Verkehrs.
		var gegner_dran: bool = (tick / Proto.SNAP_EVERY) % 2 == 0
		var senden: Array = []
		for ent in e:
			var id: int = int(ent["id"])
			var ist_gegner: bool = id >= 128
			if ist_gegner and not gegner_dran and not voll:
				continue
			var alt = _letzte_ent.get(id, null)
			var schwelle: float = 0.5 if ist_gegner else 0.25
			var neu: Array = [float(ent["x"]), float(ent["y"]), int(ent["hp"]), int(ent["typ"]), int(ent["flags"])]
			if voll or alt == null or absf(float(alt[0]) - neu[0]) > schwelle \
					or absf(float(alt[1]) - neu[1]) > schwelle \
					or int(alt[2]) != int(neu[2]) or int(alt[3]) != int(neu[3]) or int(alt[4]) != int(neu[4]):
				senden.append(ent)
				_letzte_ent[id] = neu
			else:
				_delta_gespart += 1
		var ack: int = int(_ack.get(mein_slot, 0))
		# Zustandsfelder (Profile, Gold, Welle …) nur bei Aenderung oder im Vollbild -
		# sonst waeren sie mit ~150 Byte 20x/s der groesste Posten.
		var felder: Dictionary = _zustand_felder()
		var fj: String = JSON.stringify(felder)
		var mit_feldern: bool = voll or fj != _letzte_felder_json
		var b: PackedByteArray
		if mit_feldern:
			_letzte_felder_json = fj
			b = Proto.encode_snapshot_full(t_sim, ack, senden, voll, felder)
		else:
			b = Proto.encode_snapshot(t_sim, ack, senden, voll)
		_snaps_s += 1
		_bytes_s += b.size()
		_ent_je_snap += senden.size()
		# B187-1/B188-1: Snapshots UNRELIABLE ueber die Transport-Kapsel -
		# jeder traegt seinen tick, der Client interpoliert und zaehlt Luecken
		# (verlust). Ein Sendfehler bedeutet: dieser Peer ist weg.
		for pid in _slot_peer.values():
			if tr.send(int(pid), Proto.CH_SNAP, b, false) != OK:
				print("[MP][SEND] fehler grund=peer_weg id=%d" % int(pid))
		if voll:
			# Ids, die es nicht mehr gibt, aus dem Delta-Gedaechtnis nehmen.
			var leben: Dictionary = {}
			for e2 in e:
				leben[int(e2["id"])] = true
			for id2 in _letzte_ent.keys():
				if not leben.has(id2):
					_letzte_ent.erase(id2)


func _zustand_felder() -> Dictionary:
	# A4: alles, was Zustand ist, gehoert hierher - nicht in eine eigene Nachricht.
	var f: Dictionary = {"welle": 0, "gold": 0, "pause": 0, "shop": 0, "boss": 0, "sp": {},
		"phase": "fight", "leben": 0,
		"build": str(ProjectSettings.get_setting("application/config/version", ""))}
	if gm != null:
		f["welle"] = int(gm.get("wave") if gm.get("wave") != null else 0)
		# v1.88 (P1): Phase und lebende Sitze. Ohne diese Felder erfuhr das Handy
		# nichts vom Run-Ende und blieb stehen ("stuck, keine neue Runde").
		f["phase"] = str(gm.call("mp_phase")) if gm.has_method("mp_phase") else "fight"
		f["leben"] = int(gm.call("mp_leben")) if gm.has_method("mp_leben") else 0
		f["gold"] = int(gm.get("gold") if gm.get("gold") != null else 0)
		f["pause"] = 1 if get_tree().paused else 0
		f["boss"] = int(gm.get("boss_state") if gm.get("boss_state") != null else 0)
	# Tempo-Modifikatoren je Spieler, damit das Handy identisch praediziert.
	var sp: Dictionary = {}
	for slot in spieler.keys():
		var mod: Dictionary = _modifikatoren(int(slot))
		sp[str(slot)] = {"s": float(mod["speed"]), "d": float(mod["drift"]), "w": float(mod["slow"])}
	f["sp"] = sp
	# Kisten: Position und Seltenheit. Öffnen entfernt den Eintrag, damit ist der
	# Snapshot die Wahrheit - kein eigenes "Kiste geöffnet"-Paket noetig.
	var kisten: Array = []
	var cc = gm.get("chest_container")
	if cc != null and is_instance_valid(cc):
		for c in (cc as Node).get_children():
			if c == null or not is_instance_valid(c):
				continue
			var p2: Vector2 = (c as Node2D).global_position
			var rar: String = String(c.get("rarity")) if c.get("rarity") != null else "common"
			kisten.append([int(p2.x), int(p2.y), rar.substr(0, 1)])
	f["kisten"] = kisten
	# Shop: welcher Sitz ist gerade im Shop. Auch Zustand, keine Aktion.
	# v1.84 (S1): je Sitz {offen, angebote:[[id,preis,rabatt,gekauft]...], muenzen, kaeufe}
	# - das Handy braucht Angebote UND Muenzstand aus DERSELBEN Quelle wie der
	# Bildschirm, sonst sieht es andere Artikel.
	var shop: Dictionary = {}
	for s2 in spieler.keys():
		shop[str(s2)] = _shop_fuer_slot(int(s2))
	f["shop"] = shop
	var shop_slots: Dictionary = {}
	for s3 in spieler.keys():
		shop_slots[str(s3)] = 1 if bool((shop[str(s3)] as Dictionary).get("offen", false)) else 0
	f["shop_slots"] = shop_slots
	_shop_loggen(shop)
	# Profile aller Sitze: Name, Farbe, Hut, Skin. Damit sehen alle die richtigen
	# Skins - im alten Pfad kam nur Farbe/Hut an, die Skin blieb Standard.
	f["pr"] = profile
	return f


func _shop_fuer_slot(slot: int) -> Dictionary:
	# v1.84 (S1): eine Quelle fuer Bildschirm und Handy (game_manager haelt die Kasse).
	if gm != null and gm.has_method("mp_shop_daten"):
		return gm.call("mp_shop_daten", slot)
	return { "offen": false, "angebote": [], "muenzen": 0, "kaeufe": 0 }


var _letzte_shop_json: String = ""


func _shop_loggen(shop: Dictionary) -> void:
	# Nur bei Aenderung (sonst 20 Zeilen/s). S1-Beleg des Bildschirms.
	var js: String = JSON.stringify(shop)
	if js == _letzte_shop_json:
		return
	_letzte_shop_json = js
	for k in shop.keys():
		var d: Dictionary = shop[k]
		var ids: Array = []
		for a in (d.get("angebote", []) as Array):
			ids.append(str(a[0]))
		print("[MP][SHOP][SERVER] slot=%s angebote=%d muenzen=%d offen=%s kaeufe=%d waffe=%s ids=%s" % [
			str(k), ids.size(), int(d.get("muenzen", 0)),
			str(bool(d.get("offen", false))), int(d.get("kaeufe", 0)),
			str(d.get("waffe", "-")), str(ids)])


func _client_tick() -> void:
	if not _synchron:
		return
	var jetzt: int = tick + versatz
	var mv: Vector2 = Proto.quantisiere(eingabe_move)
	# v1.84 (S4): Wer im Shop steht, bewegt sich nicht - der Kern haelt die Position.
	if _im_shop(mein_slot):
		mv = Vector2.ZERO
	# Tempo-Modifikatoren aus dem Snapshot uebernehmen (gleiche Werte wie der Server).
	var sp_all: Dictionary = zustand.get("sp", {})
	var eig: Dictionary = sp_all.get(str(mein_slot), {})
	if not _eigener.is_empty():
		_eigener["speed_mult"] = float(eig.get("s", 1.0))
		_eigener["drift"] = float(eig.get("d", 0.0))
		_eigener["slow"] = float(eig.get("w", 1.0))
	# Nach einer Uhrenkorrektur fehlt manchmal der Vortick - dann den letzten
	# bekannten eigenen Zustand weiterrechnen, NICHT bei (0,0) anfangen.
	var ich: Dictionary = _pred.get(jetzt - 1, _eigener)
	ich = Sim.schritt_mit_waenden(ich, mv, Proto.DT, waende)
	ich = Sim.monster_ausweichen(ich, _monster_kreise())
	_eigener = ich
	var inp: Dictionary = {"move": mv, "aim": eingabe_ziel, "buttons": eingabe_tasten}
	_pred[jetzt] = ich
	_hist[jetzt] = inp
	if _pred.size() > 240:
		_pred.erase(jetzt - 240)
		_hist.erase(jetzt - 240)
	_seq = (_seq + 1) & 0xFFFF
	var b: PackedByteArray = Proto.encode_input(jetzt, _seq, eingabe_move, eingabe_ziel, eingabe_tasten)
	# B187-1/B188-1: Eingabe UNRELIABLE. Der Kern designiert tick+seq+delay - ein
	# verlorenes Input ist ein stehender Tick, kein Fehler. Ereignisse
	# (ereignis_senden: Kauf/Weiter/Neustart) bleiben RELIABLE.
	tr.send(1, Proto.CH_EVENT, b, false)


func _bericht() -> void:
	if rolle == Rolle.SERVER:
		_warm_abrufen()
		var frei: Array = []
		for s in _slot_warm.keys():
			frei.append(s)
		print("[MP][SERVER] t=%d snaps/s=%d kb/s=%.2f spieler=%d gegner=%d ent/sp=%.1f delta_gespart=%d peers=%d frei=%s abgelehnt=%d hash=%08x" % [
			_sekunde, _snaps_s, float(_bytes_s) / 1024.0, spieler.size(), _monster_entities().size(),
			float(_ent_je_snap) / float(maxi(1, _snaps_s)), _delta_gespart,
			_slot_peer.size(), str(frei), _abgelehnt, Proto.state_hash(_entity_liste())])
		_snaps_s = 0
		_bytes_s = 0
		_ent_je_snap = 0
		_delta_gespart = 0
	else:
		var p95: float = _fehler_max
		print("[MP][CLIENT] t=%d snaps/s=%d kb/s=%.2f alter_ms=%.1f fehler_max=%.1fmm schnitt=%.2fmm korrekturen=%d drift=%d verlust=%d" % [
			_sekunde, _snaps_gut, float(_bytes_s) / 1024.0,
			float(tick + versatz - _letzter_snap) * 1000.0 / float(Proto.TICK_HZ),
			p95, (_fehler_summe / float(maxi(1, _fehler_n))), _korrekturen, _drift, _snaps_fehlt])
		_snaps_gut = 0
		_bytes_s = 0
		_fehler_max = 0.0
		_fehler_summe = 0.0
		_fehler_n = 0
		_snaps_fehlt = 0


func _entity_liste() -> Array:
	var e: Array = []
	for slot in spieler.keys():
		e.append(Sim.entity(spieler[slot]))
	return e


# ------------------------------------------------------------------ Pakete
func _hello_senden() -> void:
	# Token fuer Reconnect + Profil (Name, Farbe, Hut, Skin) in einem Feld.
	var p: Dictionary = {
		"token": _slot_token,
		"build": str(ProjectSettings.get_setting("application/config/version", "")),
		"name": String(mein_profil.get("name", "Handy")),
		"color": int(mein_profil.get("color", 0)),
		"hat": int(mein_profil.get("hat", 0)),
		"rig": int(mein_profil.get("rig", 0)),
	}
	var b: PackedByteArray = Proto.encode_hello(JSON.stringify(p), 0)
	tr.send(1, Proto.CH_EVENT, b, true)
	print("[MP][CLIENT] hello build=%s" % p["build"])


func _paket_verarbeiten(von: int, pkt: PackedByteArray) -> void:
	if pkt.size() < 3:
		return
	var art: int = int(pkt[0])
	match art:
		Proto.P_HELLO:
			_server_hello(von, pkt)
		Proto.P_INPUT:
			_server_input(von, pkt)
		Proto.P_WELCOME:
			_client_welcome(pkt)
		Proto.P_SNAP:
			_client_snapshot(pkt)
		Proto.P_BYE:
			_client_bye(pkt)
		6:
			_ereignis_lesen(von, pkt)
		Proto.P_LOBBY:
			_lobby_lesen(von, pkt)


func _warm_abrufen() -> void:
	# B186-6: abgelaufene Warm-Slots freigeben. Ohne diesen Schritt bleibt
	# _slot_warm bis auf einen Reconnect ewig gefuellt - die Sitzvergabe
	# (while slot... _slot_warm.has(slot)) springt darueber und das naechste
	# Handy bekommt Slot 3 statt des freien Slot 2.
	var jetzt: float = Time.get_ticks_msec() / 1000.0
	for s in _slot_warm.keys():
		if jetzt >= float(_slot_warm[s].get("bis", 0.0)):
			_slot_warm.erase(s)
			_slot_token_map.erase(s)
			print("[MP][WARM] abgelaufen slot=%d sitz_frei=true" % int(s))


func _server_hello(von: int, pkt: PackedByteArray) -> void:
	_warm_abrufen()
	var h: Dictionary = Proto.decode_hello(pkt)
	var roh: String = String(h.get("name", ""))
	var wahl: Dictionary = {}
	if roh.begins_with("{"):
		var j = JSON.parse_string(roh)
		if j is Dictionary:
			wahl = j
	var token: String = String(wahl.get("token", ""))
	var slot: int = -1
	# A6: Reconnect - derselbe Token bekommt seinen alten Slot zurueck.
	if token != "":
		for s in _slot_warm.keys():
			if String(_slot_warm[s].get("token", "")) == token \
					and Time.get_ticks_msec() / 1000.0 < float(_slot_warm[s].get("bis", 0.0)):
				slot = int(s)
				_slot_warm.erase(s)
				print("[MP][RECONNECT] token=%s slot=%d" % [token.substr(0, 8), slot])
				break
	if slot < 0:
		slot = 2
		while slot == 1 or _slot_peer.has(slot) or _slot_warm.has(slot):
			slot += 1
		if slot > MAX_SPIELER:
			tr.send(von, Proto.CH_EVENT, Proto.encode_bye(1), true)
			_abgelehnt += 1
			print("[MP][SERVER] abgelehnt peer=%d grund=voll" % von)
			return
		spieler_anlegen(slot, "Spieler %d" % slot, Vector2(400.0 + float(slot) * 120.0, 700.0))
	# Profil (Name, Farbe, Hut, Skin) uebernehmen - der Client kennt seine eigenen Werte.
	if not wahl.is_empty():
		var prof: Dictionary = {
			"name": String(wahl.get("name", "Spieler %d" % slot)),
			"color": int(wahl.get("color", 0)),
			"hat": int(wahl.get("hat", 0)),
			"rig": int(wahl.get("rig", 0)),
		}
		profile[slot] = prof
		if spieler.has(slot):
			spieler[slot]["name"] = prof["name"]
		print("[MP][SERVER] profil slot=%d name=%s farbe=%d hut=%d skin=%d" % [
			slot, str(prof["name"]), int(prof["color"]), int(prof["hat"]), int(prof["rig"])])
	_peer_slot[von] = slot
	_slot_peer[slot] = von
	_slot_token_map[slot] = token
	_ack[slot] = 0
	tr.send(von, Proto.CH_EVENT, Proto.encode_welcome(slot, maxi(1, tick - Proto.INPUT_DELAY)), true)
	spieler_verbunden.emit(slot, String(spieler[slot].get("name", "")))
	print("[MP][SERVER] hello peer=%d slot=%d client_build=%s" % [von, slot, str(wahl.get("build", "?"))])


func _server_input(von: int, pkt: PackedByteArray) -> void:
	var e: Dictionary = Proto.decode_input(pkt)
	if e.is_empty():
		return
	var slot: int = int(_peer_slot.get(von, 0))
	if slot == 0:
		return
	_inp_gesamt += 1
	if _inp_gesamt % 120 == 0:
		print("[MP][SERVER] input slot=%d move=(%.2f,%.2f) tasten=%d n=%d" % [slot, float(e["move"].x), float(e["move"].y), int(e["buttons"]), _inp_gesamt])
	var pu: Dictionary = _puffer.get(slot, {})
	pu[int(e["tick"])] = e
	if pu.size() > 180:
		pu.erase(int(e["tick"]) - 180)
	_puffer[slot] = pu
	_ack[slot] = int(e["seq"])


func _client_welcome(pkt: PackedByteArray) -> void:
	if rolle != Rolle.CLIENT or _synchron:
		return
	var w: Dictionary = Proto.decode_welcome(pkt)
	if int(w.get("slot", 0)) < 2:
		return
	mein_slot = int(w["slot"])
	versatz = int(w.get("tick", 0)) - tick
	_synchron = true
	sitz_bestaetigt.emit(mein_slot)
	print("[MP][CLIENT] welcome slot=%d server_tick=%d versatz=%d" % [mein_slot, int(w.get("tick", 0)), versatz])


func _client_bye(pkt: PackedByteArray) -> void:
	if rolle == Rolle.CLIENT:
		_client_fehler("Lobby voll." if int(pkt[2]) == 1 else "Beitritt vom Host abgelehnt.")

func _client_fehler(grund: String) -> void:
	laeuft = false
	verbindung_verloren.emit(grund)


func _client_snapshot(pkt: PackedByteArray) -> void:
	var sn: Dictionary = Proto.decode_snapshot(pkt)
	if sn.is_empty():
		return
	_snaps_gut += 1
	_bytes_s += pkt.size()
	if _letzter_snap >= 0:
		var luecke: int = int(sn["tick"]) - _letzter_snap
		_snaps_fehlt += maxi(0, int(luecke / Proto.SNAP_EVERY) - 1)
	_letzter_snap = int(sn["tick"])
	zustand = sn.get("felder", {}) if not (sn.get("felder", {}) as Dictionary).is_empty() else zustand
	# v1.84 (S1/S2): Shop-Stand des EIGENEN Sitzes melden + ans Spiel geben.
	# Beleg: [MP][SHOP] slot=2 angebote=3 muenzen=250 offen=true
	var shop_alle: Dictionary = zustand.get("shop", {})
	if shop_alle.has(str(mein_slot)):
		var eigen_shop: Dictionary = shop_alle[str(mein_slot)]
		var sj: String = JSON.stringify(eigen_shop)
		if sj != _shop_letzte_json:
			_shop_letzte_json = sj
			var ids: Array = []
			for a in (eigen_shop.get("angebote", []) as Array):
				ids.append("%s:%d" % [str(a[0]), int(a[1])])
			print("[MP][SHOP] slot=%d angebote=%d muenzen=%d offen=%s kaeufe=%d ids=%s" % [
				mein_slot, ids.size(), int(eigen_shop.get("muenzen", 0)),
				str(bool(eigen_shop.get("offen", false))), int(eigen_shop.get("kaeufe", 0)), str(ids)])
		shop_geaendert.emit(mein_slot, eigen_shop)
	# v1.84 (S6): eigenes Leben kommt aus dem Snapshot (Bildschirm ist Autoritaet).
	for e in sn["entities"]:
		if int(e["id"]) == mein_slot:
			var hp2: int = int(e["hp"])
			if hp2 != _hp_letzte:
				_hp_letzte = hp2
				print("[MP][HP] slot=%d leben=%d quelle=bildschirm" % [mein_slot, hp2])
	# Profile: nur bei Aenderung anwenden (sonst 20x/s neu setzen).
	var pr: Dictionary = zustand.get("pr", {})
	for k in pr.keys():
		var slot: int = int(k)
		var prof: Dictionary = pr[k]
		if _profil_letzte.get(slot, {}) != prof:
			_profil_letzte[slot] = prof.duplicate()
			profile[slot] = prof
			profil_empfangen.emit(slot, prof)
	# A3: Puffer fuer die Interpolation der anderen. Delta heisst: die Entities im
	# Paket sind nur die geaenderten - fuer die Zwischenbilder wird der letzte
	# bekannte Stand je Id gefuehrt.
	if sn.get("full", false):
		_ent_state.clear()
	for e in sn["entities"]:
		_ent_state[int(e["id"])] = e
	var stand: Array = []
	for id3 in _ent_state.keys():
		stand.append(_ent_state[id3])
	_snap_alt.append({"tick": sn["tick"], "entities": stand, "full": sn.get("full", false)})
	if _snap_alt.size() > 8:
		_snap_alt.pop_front()
	_puppen_aktualisieren(sn)
	# Uhrenabgleich
	var d: int = (tick + versatz) - int(sn["tick"]) - Proto.INPUT_DELAY
	if d < 0:
		versatz += 1
		_drift += 1
	elif d > 2:
		versatz -= 1
		_drift += 1
	for e in sn["entities"]:
		if int(e["id"]) == mein_slot and _pred.has(int(sn["tick"])):
			var v: Dictionary = _pred[int(sn["tick"])]
			# v1.84 (S6): eigenes Leben aus dem Snapshot - der Bildschirm ist die Autoritaet.
			_eigener["hp"] = int(e["hp"])
			var err_mm: float = Vector2(float(e["x"]), float(e["y"])).distance_to(
				Vector2(float(v["x"]), float(v["y"]))) * 1000.0
			if _synchron:
				_fehler_summe += err_mm
				_fehler_max = maxf(_fehler_max, err_mm)
				_fehler_n += 1
			if err_mm > 1000.0:
				# 1 px Toleranz: darunter ist es Float-Rundung der Eingabe (1/1000),
				# kein echter Desync - sonst "korrigiert" der Client jeden Snapshot.
				_korrigieren(int(sn["tick"]), e)
				_korrekturen += 1
		elif int(e["id"]) != mein_slot:
			# Fremdspieler: Zielzustand merken (Interpolation macht der Aufrufer)
			var s: Dictionary = spieler.get(int(e["id"]), Sim.leer(int(e["id"])))
			s["x"] = float(e["x"])
			s["y"] = float(e["y"])
			s["vx"] = float(e["vx"])
			s["vy"] = float(e["vy"])
			s["hp"] = int(e["hp"])
			s["flags"] = int(e["flags"])
			s["snap_tick"] = int(sn["tick"])
			spieler[int(e["id"])] = s
	snapshot_angekommen.emit(sn)


func _korrigieren(t: int, e: Dictionary) -> void:
	var z: Dictionary = Sim.leer(mein_slot)
	z["speed_mult"] = float(_eigener.get("speed_mult", 1.0))
	z["drift"] = float(_eigener.get("drift", 0.0))
	z["slow"] = float(_eigener.get("slow", 1.0))
	z["x"] = float(e["x"])
	z["y"] = float(e["y"])
	z["vx"] = float(e["vx"])
	z["vy"] = float(e["vy"])
	z["hp"] = int(e["hp"])
	z["flags"] = int(e["flags"])
	_pred[t] = z
	var bis: int = tick + versatz
	for n in range(t + 1, bis + 1):
		if _hist.has(n):
			var hp: Dictionary = _hist[n]
			_pred[n] = Sim.schritt_mit_waenden(_pred[n - 1], Vector2(hp.get("move", Vector2.ZERO)), Proto.DT, waende)


func _ereignis_lesen(von: int, pkt: PackedByteArray) -> void:
	if pkt.size() < 7:
		return
	var art: int = int(pkt[2])
	var n: int = int(pkt.decode_u16(5))
	var txt: String = ""
	if n > 0 and pkt.size() >= 7 + n:
		txt = pkt.slice(7, 7 + n).get_string_from_utf8()
	var daten: Dictionary = {}
	if txt != "":
		var j = JSON.parse_string(txt)
		if j is Dictionary:
			daten = j
	if rolle == Rolle.SERVER:
		# Server verteilt weiter und meldet lokal
		var slot: int = int(_peer_slot.get(von, 0))
		daten["slot"] = slot
		ereignis_angekommen.emit(art, daten)
		sende_ereignis(art, daten)
	else:
		ereignis_angekommen.emit(art, daten)


# ------------------------------------------------------------------ Peers
func _on_peer_connected(id: int) -> void:
	print("[MP][SERVER] peer_connected id=%d" % id)


func _on_peer_disconnected(id: int) -> void:
	var slot: int = int(_peer_slot.get(id, 0))
	if slot == 0:
		return
	_peer_slot.erase(id)
	_slot_peer.erase(slot)
	# A6/A7: Slot 20 s warm halten - der Spieler laeuft in der Simulation weiter,
	# das Spiel pausiert nicht.
	_slot_warm[slot] = {"token": String(_slot_token_map.get(slot, "")),
		"bis": Time.get_ticks_msec() / 1000.0 + SLOT_WARM_SEK}
	spieler_getrennt.emit(slot, 1)
	print("[MP][SERVER] peer_disconnected slot=%d warm=%ds spieler_bleibt=true" % [
		slot, int(SLOT_WARM_SEK)])


# ------------------------------------------------------------------ Puppen
func _puppen_aktualisieren(sn: Dictionary) -> void:
	# Gegner entstehen und verschwinden nur ueber den Bildschirm. Das Handy haelt
	# eine Anzeige-Kopie; verschwundene Ids werden abgeraeumt.
	if gm == null:
		return
	var eltern = gm.get("ysort")
	if eltern == null or not is_instance_valid(eltern):
		return
	var gesehen: Dictionary = {}
	for e in sn.get("entities", []):
		var typ: int = int(e.get("typ", 0))
		if typ <= 0:
			continue
		var id: int = int(e["id"])
		gesehen[id] = true
		var p = _puppen.get(id, null)
		if p == null or not is_instance_valid(p):
			var skript = load("res://scripts/net/mp/monster_puppet.gd")
			p = skript.new()
			p.call("aufbau", typ, gegner_texturen)
			(eltern as Node).add_child(p)
			_puppen[id] = p
			_puppen_neu += 1
		p.call("setze", float(e["x"]), float(e["y"]), int(e["hp"]), int(e.get("flags", 0)))
	for id in _puppen.keys():
		if not gesehen.has(id) and sn.get("full", false):
			var q = _puppen[id]
			if q != null and is_instance_valid(q):
				q.queue_free()
			_puppen.erase(id)
			_puppen_weg += 1


func puppen_stand() -> Dictionary:
	return {"puppen": _puppen.size(), "neu": _puppen_neu, "weg": _puppen_weg}


# ------------------------------------------------------------------ Abfragen
func ist_client() -> bool:
	return rolle == Rolle.CLIENT


func ist_server() -> bool:
	return rolle == Rolle.SERVER


func zustand_von(slot: int) -> Dictionary:
	return spieler.get(slot, {})


func fremde_positionen(jetzt_tick: int) -> Dictionary:
	# A3: lineare Interpolation 100 ms hinter dem neuesten Snapshot, damit Fremde
	# nicht im 20-Hz-Raster springen.
	var aus: Dictionary = {}
	if _snap_alt.size() < 2:
		return aus
	var a: Dictionary = _snap_alt[_snap_alt.size() - 2]
	var b: Dictionary = _snap_alt[_snap_alt.size() - 1]
	var ta: float = float(a.get("tick", 0))
	var tb: float = float(b.get("tick", 0))
	var ziel: float = float(jetzt_tick - Proto.INPUT_DELAY) - INTERP_PUFFER / Proto.DT
	var f: float = 0.0
	if tb > ta:
		f = clampf((ziel - ta) / (tb - ta), 0.0, 1.0)
	var alt_map: Dictionary = {}
	for e in a.get("entities", []):
		alt_map[int(e["id"])] = e
	for e in b.get("entities", []):
		var id: int = int(e["id"])
		if id == mein_slot:
			continue
		var x: float = float(e["x"])
		var y: float = float(e["y"])
		if alt_map.has(id):
			var e0: Dictionary = alt_map[id]
			x = lerpf(float(e0["x"]), x, f)
			y = lerpf(float(e0["y"]), y, f)
		aus[id] = Vector2(x, y)
	return aus


func interp_guete() -> Dictionary:
	# Nur fuer die Messung: wie viele Snapshots lagen im Puffer, wie weit rechnet
	# die Interpolation zurueck.
	return {"snapshots_im_puffer": _snap_alt.size(),
		"ziel_verzoegerung_ms": INTERP_PUFFER * 1000.0,
		"alter_ms": float(tick + versatz - _letzter_snap) * 1000.0 / float(Proto.TICK_HZ)}


# ---------------------------------------------------------------- Anzeige (P2)
