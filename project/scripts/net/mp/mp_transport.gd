class_name MPTransport
extends RefCounted
# B188-1 / SPEC_V188_SPLIT A1: Low-Level-ENet-Kapsel ohne Multiplayer-API.
#
# Warum: ENetMultiplayerPeer prueft in put_packet/poll ein `active`-Flag der
# MultiplayerAPI. Der Kern liegt dort absichtlich nicht (Offline-Peer nur fuer
# die 67 alten rpc-Stellen). Im Headless-Lauf kippte die Assoziation beim
# Runstart: Pakete liefen OS-seitig weiter, die Schicht stellte sie nicht zu
# (4900 Fehlerzeilen, snaps/s=0, Peer-Timeout). BUGLISTE B188-1.
# ENetConnection (enet_host + enet_peer) kennt dieses Flag nicht.
#
# Sprache des Kerns:
#   start_server(port, max) / start_client(ip, port)   -> Fehlercode
#   pump()               pro Frame: service() leer bis NONE, events anfuettern
#   events: Array        ["join", id] | ["leave", id] | ["joined", 1]
#                        oder [id, daten] (Paket von diesem Peer)
#   send(id, kanal, daten, zuverlaessig) -> Fehlercode
#   status_verbunden()   clientseitige Sicht auf die Verbindung
#   shutdown()           Host zerstoeren, alles zuruecksetzen
#
# Peer-Ids: Server vergeben 1,2,3,... (stabil pro Assoziation). Client sieht
# den Bildschirm als Id 1 - wie der Kern es immer schon adressiert hat.
#
# API-Beweis (24.11., Godot 4.7.2, Prober _probe_enet_hs6): service() liefert
# genau EIN Event pro Aufruf als [typ, peer, kanal, paket]; typ 0=NONE,
# 1=CONNECT, 2=DISCONNECT, 3=RECEIVE. Unreliable 357/358 zugestellt.

const E_JOIN := "join"
const E_LEAVE := "leave"
const E_JOINED := "joined"

const TYP_NONE := 0
const TYP_CONNECT := 1
const TYP_DISCONNECT := 2
const TYP_RECEIVE := 3

var enet := ENetConnection.new()
var rolle := ""                 # "server" | "client" | ""
var events: Array = []
var _by_key := {}               # Peer-Schluessel -> {"obj": ENetPacketPeer, "id": int}
var _by_id := {}                # int -> ENetPacketPeer
var _naechster: int = 1
var _eigener = null             # clientseitig: der Peer zum Bildschirm
var _verbunden := false


func _key(peer) -> int:
	# service()-Events koennen fuer denselben Peer ein anderes Referenzobjekt
	# mitgeben - Identitaet taugt nicht als Schluessel. ENetPeer-id ist stabil;
	# nur als Notfall fallback die Objekt-Instanz-id.
	if peer == null:
		return -1
	var v = peer.get("id")
	if v != null:
		return int(v)
	return peer.get_instance_id()


func start_server(port: int, max_clients: int, bind_ip: String = "*") -> int:
	rolle = "server"
	var bip: String = bind_ip if bind_ip != "" else "*"
	# v1.93: an die WLAN-IP binden (Multihoming: Antworten sonst aus falschem Interface).
	var e: int = enet.create_host_bound(bip, port, maxi(2, max_clients), 3, 0, 0)
	print("[TRANSPORT][SRV] bind=%s port=%d err=%d" % [bip, port, e])
	return e


func start_client(ip: String, port: int) -> int:
	rolle = "client"
	var e: int = enet.create_host(1, 3, 0, 0)
	if e != OK:
		print("[TRANSPORT][FEHLER] create_host err=%d" % e)
		return e
	_eigener = enet.connect_to_host(ip, port, 3)
	if _eigener == null:
		print("[TRANSPORT][FEHLER] connect_to_host null ip=%s port=%d" % [ip, port])
		return ERR_CANT_CONNECT
	_by_key[_key(_eigener)] = {"obj": _eigener, "id": 1}
	_by_id[1] = _eigener
	print("[TRANSPORT][CLI] connect ip=%s port=%d" % [ip, port])
	return OK


func _stopp_thermo(p) -> void:
	# Drossel-Konfig auf 0 (aus) + Ping alle 500 ms.
	if p != null:
		p.throttle_configure(0, 0, 0)
		p.ping_interval(500)


func status_verbunden() -> bool:
	if rolle == "client":
		return _verbunden
	return rolle == "server"


func send(id: int, kanal: int, daten: PackedByteArray, zuverlaessig: bool) -> int:
	var p = _by_id.get(id)
	if p == null:
		return ERR_UNAUTHORIZED
	# ENetPacketPeer.send erwartet FLAG_* (1=RELIABLE, 2=UNSEQUENCED), NICHT die
	# MultiplayerPeer-TRANSFER_MODE-Werte. Zuverlaessig = FLAG_RELIABLE.
	# Unzuverlaessige Datagramme haben in ENet KEIN Flag - 0 ist die korrekte
	# Form (UNSEQUENCED ist nur ein Modifier fuer reliable Pakete).
	var flags: int = ENetPacketPeer.FLAG_RELIABLE if zuverlaessig else 0
	return p.send(kanal, daten, flags)


func send_an_alle(kanal: int, daten: PackedByteArray, zuverlaessig: bool) -> void:
	for id in _by_id.keys():
		send(int(id), kanal, daten, zuverlaessig)


func pump() -> void:
	# service() gibt pro Aufruf genau ein Event zurueck - bis NONE leerpumpen.
	for _i in range(1024):
		var ev: Array = enet.service(0)
		if ev.is_empty():
			break
		var typ: int = int(ev[0])
		if typ == TYP_NONE:
			break
		var peer = ev[1] if ev.size() > 1 else null
		var k := _key(peer)
		if typ == TYP_CONNECT:
			if rolle == "server" and peer != null:
				var nid: int = _naechster
				_naechster += 1
				_by_key[k] = {"obj": peer, "id": nid}
				_by_id[nid] = peer
				_stopp_thermo(peer)
				events.append([E_JOIN, nid])
			elif rolle == "client":
				_verbunden = true
				_stopp_thermo(_eigener)
				events.append([E_JOINED, 1])
		elif typ == TYP_DISCONNECT:
			var ent = _by_key.get(k)
			var lid: int = int(ent.get("id", 0)) if ent != null else 0
			if ent != null:
				_by_key.erase(k)
				_by_id.erase(lid)
			if rolle == "client":
				_verbunden = false
			events.append([E_LEAVE, lid])
		elif typ == TYP_RECEIVE:
			var ent2 = _by_key.get(k)
			if ent2 == null:
				print("[TRANSPORT][FEHLER] paket_von_unbekanntem_schluessel key=%d typ=%d" % [k, typ])
				continue
			# Engine-Quelldetail (4.7, enet_connection.cpp _service): das Array
			# traegt [typ, peer, data, kanal] - das PAKET liegt in der Queue des
			# Peers und wird von dort geholt.
			if peer != null:
				while peer.get_available_packet_count() > 0:
					events.append([int(ent2.get("id", 0)), peer.get_packet()])


func anzahl_peers() -> int:
	return _by_id.size()


func shutdown() -> void:
	for peer in _by_id.values():
		peer.peer_disconnect_now()
	enet.destroy()
	events.clear()
	_by_key.clear()
	_by_id.clear()
	_eigener = null
	_verbunden = false
	rolle = ""
