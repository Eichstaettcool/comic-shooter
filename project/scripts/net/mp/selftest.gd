# selftest.gd — v1.83: Messstand für den Mehrspieler-Kern, ohne Spiel.
# Zwei Prozesse, echter ENet-Pfad:
#   MP_ROLE=server  -> Bildschirm: 3 Bots + 1 entfernter Spieler, 20 Snapshots/s
#   MP_ROLE=client  -> Handy: 60 Eingaben/s, prädiziert sich selbst, misst
# Ausgabe je Sekunde: Pakete, kB/s, Eingabe-Alter, Prädiktionsfehler, Verlust.
extends SceneTree

const Proto = preload("res://scripts/net/mp/protocol.gd")
# Testwaende: identisch auf beiden Seiten, sonst laeuft die Prädiktion durch Waende.
const WAENDE := [
	Rect2(500, 380, 36, 320),
	Rect2(880, 470, 36, 380),
	Rect2(280, 690, 520, 36),
]
const Sim = preload("res://scripts/net/mp/sim.gd")

var role: String = "server"
var port: int = 7801
var laufzeit: float = 30.0

var peer: ENetMultiplayerPeer = null
var tick: int = 0
var _acc: float = 0.0
var _t0: float = 0.0

# Server
var spieler: Dictionary = {}         # slot -> zustand
var _letzte_eingabe: Dictionary = {} # slot -> eingabe
var _ack: Dictionary = {}            # slot -> seq
var _peer_slot: Dictionary = {}      # peer id -> slot
var _peers: Array = []               # verbundene Peer-IDs (get_peers gibt es nicht)
var _slot_belegt: Dictionary = {}    # slot -> peer id
var _puffer: Dictionary = {}         # slot -> {tick: eingabe}
var _snaps_s: int = 0
var _bytes_s: int = 0

# Client
var mein_slot: int = 4
var _seq: int = 0
var _pred: Dictionary = {}           # tick -> zustand
var _alter: Array = []
var _fehler: Array = []
var _snaps_gut: int = 0
var _snaps_fehlt: int = 0
var _letzter_snap_tick: int = -1
var _sekunde: int = 0
var _sek_t: float = 0.0
var _begruesst: bool = false
var _tick_versatz: int = 0
var _synchronisiert: bool = false
var _korrekturen: int = 0
var _hist: Dictionary = {}           # tick -> move (fuer Nachrechnen nach Abgleich)
var _drift: int = 0                  # Uhrenkorrekturen


func _initialize() -> void:
	role = OS.get_environment("MP_ROLE")
	if role == "":
		role = "server"
	if OS.get_environment("MP_PORT") != "":
		port = int(OS.get_environment("MP_PORT"))
	if OS.get_environment("MP_SECONDS") != "":
		laufzeit = float(OS.get_environment("MP_SECONDS"))
	_t0 = Time.get_ticks_msec() / 1000.0
	peer = ENetMultiplayerPeer.new()
	var err: int = -1
	if role == "server":
		err = peer.create_server(port, 4)
	else:
		err = peer.create_client("127.0.0.1", port)
	if err != OK:
		print("[MP][FEHLER] rolle=%s create=%d port=%d" % [role, err, port])
		quit(1)
		return
	print("[MP][START] rolle=%s port=%d version=%d tick_hz=%d snap_hz=%d" % [
		role, port, Proto.VERSION, Proto.TICK_HZ, Proto.TICK_HZ / Proto.SNAP_EVERY])
	if role == "server":
		peer.peer_connected.connect(func(id: int) -> void:
			_peers.append(id)
			print("[MP][SERVER] peer_connected id=%d peers=%d" % [id, _peers.size()]))
		peer.peer_disconnected.connect(func(id: int) -> void:
			_peers.erase(id)
			print("[MP][SERVER] peer_disconnected id=%d peers=%d" % [id, _peers.size()]))
		for i in range(1, 2):
			var p: Dictionary = Sim.leer(i)
			p["x"] = 400.0 + float(i) * 120.0
			p["y"] = 600.0
			spieler[i] = p
			_letzte_eingabe[i] = {}


func _process(delta: float) -> bool:
	if peer == null:
		return true
	_acc += delta
	var schritte: int = 0
	while _acc >= Proto.DT:
		_acc -= Proto.DT
		_tick()
		schritte += 1
		if schritte > 8:
			_acc = 0.0
			break
	peer.poll()
	# Handshake: das Handy meldet sich, sobald ENet verbunden ist.
	if role == "client" and not _begruesst and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		_begruesst = true
		peer.set_transfer_channel(Proto.CH_EVENT)
		peer.set_target_peer(1)
		peer.put_packet(Proto.encode_hello("test", mein_slot))
		print("[MP][CLIENT] hello gesendet slot=%d" % mein_slot)
	_pakete_lesen()
	_sek_t += delta
	if _sek_t >= 1.0:
		_sek_t -= 1.0
		_sekunde += 1
		_bericht()
	if Time.get_ticks_msec() / 1000.0 - _t0 >= laufzeit:
		_bericht()
		print("[MP][ENDE] rolle=%s ticks=%d" % [role, tick])
		peer.close()
		return true
	return false


func _tick() -> void:
	tick += 1
	if role == "server":
		var t_sim: int = tick - Proto.INPUT_DELAY
		if t_sim <= 0:
			return
		var e: Array = []
		for id in spieler.keys():
			var move: Vector2 = Vector2.ZERO
			if int(id) == 1:
				var ph: float = float(t_sim) * 0.02 * float(id)
				move = Vector2(cos(ph), sin(ph * 0.7))
			else:
				var pu: Dictionary = _puffer.get(int(id), {})
				if pu.has(t_sim):
					_letzte_eingabe[id] = pu[t_sim]
					pu.erase(t_sim)
				move = Vector2(_letzte_eingabe[id].get("move", Vector2.ZERO))
			spieler[id] = Sim.schritt_mit_waenden(spieler[id], move, Proto.DT, WAENDE)
			e.append(Sim.entity(spieler[id]))
		if tick % Proto.SNAP_EVERY == 0:
			var voll: bool = (tick % Proto.FULL_SNAP_EVERY) == 0
			var daten: PackedByteArray = Proto.encode_snapshot(t_sim, int(_ack.get(4, 0)), e, voll)
			_snaps_s += 1
			_bytes_s += daten.size()
			peer.set_transfer_channel(Proto.CH_SNAP)
			for pid in _peers:
				peer.set_target_peer(pid)
				peer.put_packet(daten)
	else:
		# Der Client rechnet in Server-Ticks: Versatz kommt aus WELCOME.
		var jetzt: int = tick + _tick_versatz
		var winkel: float = float(jetzt) * 0.03
		var move: Vector2 = Vector2(cos(winkel), sin(winkel * 0.5))
		var ich: Dictionary = _pred.get(jetzt - 1, Sim.leer(mein_slot))
		ich = Sim.schritt_mit_waenden(ich, move, Proto.DT, WAENDE)
		_pred[jetzt] = ich
		_hist[jetzt] = move
		if _pred.size() > 240:
			_pred.erase(jetzt - 240)
			_hist.erase(jetzt - 240)
		_seq = (_seq + 1) & 0xFFFF
		var pkt: PackedByteArray = Proto.encode_input(jetzt, _seq, move, Vector2(1, 0), 0)
		peer.set_transfer_channel(Proto.CH_EVENT)
		peer.set_target_peer(1)
		peer.put_packet(pkt)


func _pakete_lesen() -> void:
	while peer.get_available_packet_count() > 0:
		var von: int = peer.get_packet_peer()
		var pkt: PackedByteArray = peer.get_packet()
		if pkt.size() < 2:
			continue
		if role == "server" and pkt[0] == Proto.P_HELLO:
			var h: Dictionary = Proto.decode_hello(pkt)
			if not _peer_slot.has(von):
				# Slot-Vergabe: 1 ist der Bildschirm, Handys bekommen 2..5.
				var frei: int = 2
				while frei == 1 or _slot_belegt.has(frei):
					frei += 1
				if frei > 5:
					peer.set_transfer_channel(Proto.CH_EVENT)
					peer.set_target_peer(von)
					peer.put_packet(Proto.encode_bye(1))
					print("[MP][SERVER] abgelehnt peer=%d grund=voll" % von)
					continue
				_slot_belegt[frei] = von
				_peer_slot[von] = frei
				var neu: Dictionary = Sim.leer(frei)
				neu["x"] = 300.0 + float(frei) * 110.0
				neu["y"] = 640.0
				spieler[frei] = neu
				_letzte_eingabe[frei] = {}
				print("[MP][SERVER] spieler angelegt slot=%d pos=(%d,%d) anzahl=%d" % [
					frei, int(neu["x"]), int(neu["y"]), spieler.size()])
			var s2: int = int(_peer_slot[von])
			peer.set_transfer_channel(Proto.CH_EVENT)
			peer.set_target_peer(von)
			peer.put_packet(Proto.encode_welcome(s2, maxi(1, tick - Proto.INPUT_DELAY)))
			print("[MP][SERVER] hello peer=%d slot=%d version=%d name=%s" % [
				von, s2, int(h.get("version", -1)), str(h.get("name", ""))])
		elif role == "server" and pkt[0] == Proto.P_INPUT:
			var e: Dictionary = Proto.decode_input(pkt)
			if e.is_empty():
				continue
			if not _peer_slot.has(von):
				_peer_slot[von] = 4
				print("[MP][SERVER] verbunden peer=%d slot=4" % von)
			var s: int = int(_peer_slot[von])
			if not _puffer.has(s):
				_puffer[s] = {}
			var pu: Dictionary = _puffer[s]
			pu[int(e["tick"])] = e
			if pu.size() > 120:
				var alt: int = int(e["tick"]) - 120
				pu.erase(alt)
			_ack[s] = int(e["seq"])
		elif role == "client" and pkt[0] == Proto.P_WELCOME:
			var w: Dictionary = Proto.decode_welcome(pkt)
			_tick_versatz = int(w.get("tick", 0)) - tick
			mein_slot = int(w.get("slot", mein_slot))
			print("[MP][CLIENT] welcome slot=%d server_tick=%d versatz=%d" % [
				mein_slot, int(w.get("tick", 0)), _tick_versatz])
		elif role == "client" and pkt[0] == Proto.P_SNAP:
			var sn: Dictionary = Proto.decode_snapshot(pkt)
			if sn.is_empty():
				continue
			_snaps_gut += 1
			_bytes_s += pkt.size()
			if _letzter_snap_tick >= 0:
				var luecke: int = int(sn["tick"]) - _letzter_snap_tick
				_snaps_fehlt += maxi(0, int(luecke / Proto.SNAP_EVERY) - 1)
			_letzter_snap_tick = int(sn["tick"])
			# Uhrenabgleich: der Client muss INPUT_DELAY Ticks vor der Simulation
			# laufen, sonst liegt er systematisch einen Tick daneben (Drift).
			var d: int = (tick + _tick_versatz) - int(sn["tick"]) - Proto.INPUT_DELAY
			if d < 0:
				_tick_versatz += 1
				_drift += 1
			elif d > 2:
				_tick_versatz -= 1
				_drift += 1
			_alter.append(float(tick + _tick_versatz - int(sn["tick"])) * 1000.0 / float(Proto.TICK_HZ))
			for e in sn["entities"]:
				if int(e["id"]) == mein_slot and _pred.has(int(sn["tick"])):
					var v: Dictionary = _pred[int(sn["tick"])]
					var err_mm: float = Vector2(float(e["x"]), float(e["y"])).distance_to(
						Vector2(float(v["x"]), float(v["y"]))) * 1000.0
					if _synchronisiert:
						_fehler.append(err_mm)
					# Abgleich: Serverzustand uebernehmen und bis jetzt nachrechnen.
					if err_mm > 0.01 or not _synchronisiert:
						_korrigieren(int(sn["tick"]), e)
						if not _synchronisiert:
							_synchronisiert = true
							_korrekturen += 1
							print("[MP][CLIENT] abgleich tick=%d fehler=%.1fmm" % [int(sn["tick"]), err_mm])


func _korrigieren(t: int, e: Dictionary) -> void:
	# Serverzustand als Wahrheit setzen und alle eigenen Ticks danach neu rechnen.
	var z: Dictionary = Sim.leer(mein_slot)
	z["x"] = float(e["x"])
	z["y"] = float(e["y"])
	z["vx"] = float(e["vx"])
	z["vy"] = float(e["vy"])
	z["hp"] = int(e["hp"])
	z["flags"] = int(e["flags"])
	_pred[t] = z
	var bis: int = tick + _tick_versatz
	for n in range(t + 1, bis + 1):
		if _hist.has(n):
			_pred[n] = Sim.schritt_mit_waenden(_pred[n - 1], Vector2(_hist[n]), Proto.DT, WAENDE)


func _bericht() -> void:
	if role == "server":
		var e2: Array = []
		for id in spieler.keys():
			e2.append(Sim.entity(spieler[id]))
		print("[MP][SERVER] t=%d snaps/s=%d kb/s=%.2f spieler=%d hash=%08x ack4=%d peers=%d" % [
			_sekunde, _snaps_s, float(_bytes_s) / 1024.0, spieler.size(),
			Proto.state_hash(e2), int(_ack.get(4, 0)), _peers.size()])
		_snaps_s = 0
		_bytes_s = 0
	else:
		print("[MP][CLIENT] t=%d snaps/s=%d kb/s=%.2f alter_p50=%.1fms alter_p95=%.1fms fehler_p95=%.2fmm verlust=%d drift=%d" % [
			_sekunde, _snaps_gut, float(_bytes_s) / 1024.0,
			_p50(_alter), _p95(_alter), _p95(_fehler), _snaps_fehlt, _drift])
		_snaps_gut = 0
		_bytes_s = 0
		_alter.clear()
		_fehler.clear()
		_snaps_fehlt = 0


func _p50(a: Array) -> float:
	if a.is_empty():
		return -1.0
	var s: Array = a.duplicate()
	s.sort()
	return float(s[int(float(s.size() - 1) * 0.5)])


func _p95(a: Array) -> float:
	if a.is_empty():
		return -1.0
	var s: Array = a.duplicate()
	s.sort()
	return float(s[mini(s.size() - 1, int(float(s.size()) * 0.95))])
