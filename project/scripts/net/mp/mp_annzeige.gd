class_name MPAnzeige
extends RefCounted
# v1.88 (SPEC_V188_SPLIT A1): Broadcast-Anzeige des Hosts ("WER SPIELT? mit
# Geraeteliste ohne IP-Tippen") — aus mp_net herausgelöst, identisches
# Verhalten. Der Host ruft alle 1,5 s ein UDP-Broadcast auf ANZEIGE_PORT mit
# Name, Port, IP, Sitzzahl und Version; das Handy sammelt das über
# NetManager.disco_poll() (Autoload) — hier wird nur gesendet.
#
# host = mp_net: rolle, port_num, _slot_peer, _slot_warm, Rolle.SERVER

const ANZEIGE_PORT := 7778

var host: Node
var _t: float = 0.0
var _udp: PacketPeerUDP = null
var _log_takt: int = 0


func _init(h: Node) -> void:
	host = h


func pflegen(delta: float) -> void:
	if host.rolle != host.Rolle.SERVER:
		return
	_t += delta
	if _t < 1.5:
		return
	_t = 0.0
	if _udp == null:
		_udp = PacketPeerUDP.new()
		_udp.set_broadcast_enabled(true)
		# v1.93 (B188-20): Socket an die WLAN-IP binden, damit der Broadcast NICHT
		# ueber eine virtuelle Nebenstelle (VPN/VBox/WSL) rausgeht - sonst findet
		# das Handy den Host nie und es erscheint kein Port.
		var _ip_s: String = str(NetManager.get_local_ip())
		if _ip_s != "" and _ip_s != "127.0.0.1" and _ip_s != "0.0.0.0":
			var _be: int = _udp.bind(0, _ip_s)
			print("[DISCO][BIND] ip=%s err=%d" % [_ip_s, _be])
	var nam: String = OS.get_environment("COMPUTERNAME")
	if nam == "":
		nam = "BILDSCHIRM"
	# Die eigene LAN-Adresse mitschicken: die Quell-IP des Broadcasts ist oft
	# ein VirtualBox-/VPN-Interface, damit wuerde das Handy ins Leere verbinden.
	# Lobby-Zaehler: nur echt verbundene Sitze + noch warme (Reconnect moeglich).
	# spieler.size() waere die Zahl der Geister am Tisch (B186-6).
	var sitze_live: int = host._slot_peer.size() + host._slot_warm.size()
	var d: Dictionary = {"n": nam, "p": int(host.port_num), "s": sitze_live, "max": 5,
		"ip": str(NetManager.get_local_ip()),
		"v": str(Engine.get_version_info().get("string", ""))}
	var buf: PackedByteArray = JSON.stringify(d).to_utf8_buffer()
	# v1.93: zuerst an die SUBNETZ-Broadcast-Adresse (z.B. a.b.c.255) des gebundenen
	# WLAN-Interfaces, dann zusaetzlich limited broadcast - so wird der Host sicher gefunden.
	var _bc: String = "255.255.255.255"
	var _parts: PackedStringArray = str(NetManager.get_local_ip()).split(".")
	if _parts.size() == 4:
		_bc = "%s.%s.%s.255" % [_parts[0], _parts[1], _parts[2]]
	_udp.set_dest_address(_bc, ANZEIGE_PORT)
	var e1: int = _udp.put_packet(buf)
	_udp.set_dest_address("255.255.255.255", ANZEIGE_PORT)
	_udp.put_packet(buf)
	if _log_takt <= 0:
		print("[DISCO][SENDEN] port=%d host=%s sitze=%d err=%d" % [
			int(host.port_num), nam, sitze_live, e1])
		_log_takt = 4
	else:
		_log_takt -= 1
