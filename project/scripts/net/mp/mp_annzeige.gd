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
var _sender: Array[PacketPeerUDP] = []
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
	if _sender.is_empty():
		var bind_ip := OS.get_environment("COMIC_BIND_IP")
		for adresse in IP.get_local_addresses():
			if ":" in adresse or adresse.begins_with("127."):
				continue
			if bind_ip != "" and bind_ip != "*" and bind_ip != adresse:
				continue
			var udp := PacketPeerUDP.new()
			if udp.bind(0, adresse) == OK:
				udp.set_broadcast_enabled(true)
				udp.set_dest_address("255.255.255.255", ANZEIGE_PORT)
				_sender.append(udp)
	var nam: String = OS.get_environment("COMPUTERNAME")
	if nam == "":
		nam = "BILDSCHIRM"
	# Lobby-Zaehler: nur echt verbundene Sitze + noch warme (Reconnect moeglich).
	# spieler.size() waere die Zahl der Geister am Tisch (B186-6).
	var sitze_live: int = host._slot_peer.size() + host._slot_warm.size()
	var d: Dictionary = {"n": nam, "p": int(host.port_num), "s": sitze_live, "max": 5,
		"v": str(ProjectSettings.get_setting("application/config/version", ""))}
	var buf: PackedByteArray = JSON.stringify(d).to_utf8_buffer()
	for udp in _sender:
		udp.put_packet(buf)
	if _log_takt <= 0:
		print("[DISCO][SENDEN] port=%d host=%s sitze=%d adapter=%d" % [
			int(host.port_num), nam, sitze_live, _sender.size()])
		_log_takt = 4
	else:
		_log_takt -= 1
