# protocol.gd — v1.83: Paketformat des neuen Mehrspieler-Kerns.
# Zwei Pakete in beide Richtungen, alles andere ist Zustand im Snapshot.
#   INPUT  (Handy -> Bildschirm)  60 Hz, 12 Byte
#   SNAP   (Bildschirm -> Handy)  20 Hz, Delta; alle 2 s voll
# Kein @rpc, keine Nachricht pro Feature. Kanäle: 0 = unreliable (SNAP),
# 1 = reliable (HELLO/WELCOME/BYE).
class_name MpProtocol
extends RefCounted

const VERSION: int = 1
const TICK_HZ: int = 60
const DT: float = 1.0 / float(TICK_HZ)
const SNAP_EVERY: int = 3                 # 60 / 3 = 20 Snapshots je Sekunde
const FULL_SNAP_EVERY: int = TICK_HZ * 2  # alle 2 s ein Vollbild
# Der Server rechnet 2 Ticks hinter der Wanduhr, damit die Eingabe fuer Tick T
# sicher angekommen ist, bevor T simuliert wird. Ohne diesen Puffer entsteht
# bei jedem Paket, das einen Tick zu spaet kommt, ein Rueckruf (Prädiktion springt).
const INPUT_DELAY: int = 2

const CH_SNAP: int = 0
const CH_EVENT: int = 1

const P_INPUT: int = 1
const P_SNAP: int = 2
const P_HELLO: int = 3
const P_WELCOME: int = 4
const P_BYE: int = 5
const P_EVENT: int = 6

# Entity-Flags im Snapshot
const EF_MOVING: int = 1
const EF_FIRING: int = 2
const EF_DEAD: int = 4


static func quantisiere(v: Vector2) -> Vector2:
	# Die Eingabe geht als i16 mit 1/1000-Schritten ueber die Leitung. Der Client
	# muss mit genau diesem gerundeten Wert rechnen, sonst laufen Server und
	# Praediktion langsam auseinander (Rundung statt Desync).
	return Vector2(roundf(v.x * 1000.0) / 1000.0, roundf(v.y * 1000.0) / 1000.0)


# ---------------------------------------------------------------- INPUT
# Layout: [typ u8][ver u8][tick u32][seq u16][mx i16][my i16][ax i16][ay i16][btn u8]
# Bewegungs- und Zielvektoren sind auf -1000..1000 normiert (i16), damit ein
# Stick-Wert ohne Float-Rundung ankommt.
static func encode_input(tick: int, seq: int, move: Vector2, aim: Vector2, buttons: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(18)
	b[0] = P_INPUT
	b[1] = VERSION
	b.encode_u32(2, tick)
	b.encode_u16(6, seq & 0xFFFF)
	b.encode_s16(8, int(clampf(move.x, -1.0, 1.0) * 1000.0))
	b.encode_s16(10, int(clampf(move.y, -1.0, 1.0) * 1000.0))
	b.encode_s16(12, int(clampf(aim.x, -1.0, 1.0) * 1000.0))
	b.encode_s16(14, int(clampf(aim.y, -1.0, 1.0) * 1000.0))
	b[16] = buttons & 0xFF
	b[17] = 0
	return b


static func decode_input(b: PackedByteArray) -> Dictionary:
	if b.size() < 17 or b[0] != P_INPUT:
		return {}
	return {
		"tick": int(b.decode_u32(2)),
		"seq": int(b.decode_u16(6)),
		"move": Vector2(float(b.decode_s16(8)), float(b.decode_s16(10))) / 1000.0,
		"aim": Vector2(float(b.decode_s16(12)), float(b.decode_s16(14))) / 1000.0,
		"buttons": int(b[16]),
	}


# ---------------------------------------------------------------- SNAP
# Layout: [typ u8][ver u8][tick u32][ack_seq u16][count u8][voll u8][pad u8]
#         dann je Entity (12 Byte):
#           [id u8][typ u8][flags u8][anim u8][x s16][y s16][vx s8][vy s8][hp u16]
# x/y sind Viertelpixel (Wert/4), vx/vy in 4 px/s - das reicht fuer Bewegung und
# haelt 45 Einheiten bei ~540 Byte je Snapshot.
const ENT_BYTES: int = 12


static func encode_snapshot(tick: int, ack_seq: int, entities: Array, full: bool) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(10)
	b[0] = P_SNAP
	b[1] = VERSION
	b.encode_u32(2, tick)
	b.encode_u16(6, ack_seq & 0xFFFF)
	b[7] = entities.size() & 0xFF
	b[8] = 1 if full else 0
	b[9] = 0
	for e in entities:
		var off: int = b.size()
		b.resize(off + ENT_BYTES)
		b[off] = int(e.get("id", 0)) & 0xFF
		b[off + 1] = int(e.get("typ", 0)) & 0xFF
		b[off + 2] = int(e.get("flags", 0)) & 0xFF
		b[off + 3] = int(e.get("anim", 0)) & 0xFF
		b.encode_s16(off + 4, clampi(int(roundf(float(e.get("x", 0.0)) * 4.0)), -32768, 32767))
		b.encode_s16(off + 6, clampi(int(roundf(float(e.get("y", 0.0)) * 4.0)), -32768, 32767))
		b.encode_s8(off + 8, clampi(int(roundf(float(e.get("vx", 0.0)) / 4.0)), -127, 127))
		b.encode_s8(off + 9, clampi(int(roundf(float(e.get("vy", 0.0)) / 4.0)), -127, 127))
		b.encode_u16(off + 10, int(e.get("hp", 1)) & 0xFFFF)
	return b


static func decode_snapshot(b: PackedByteArray) -> Dictionary:
	if b.size() < 10 or b[0] != P_SNAP:
		return {}
	var tick: int = int(b.decode_u32(2))
	var ack: int = int(b.decode_u16(6))
	var count: int = int(b[7])
	var ent: Array = []
	var off: int = 10
	for i in range(count):
		if off + ENT_BYTES > b.size():
			break
		ent.append({
			"id": int(b[off]),
			"typ": int(b[off + 1]),
			"flags": int(b[off + 2]),
			"anim": int(b[off + 3]),
			"x": float(b.decode_s16(off + 4)) / 4.0,
			"y": float(b.decode_s16(off + 6)) / 4.0,
			"vx": float(b.decode_s8(off + 8)) * 4.0,
			"vy": float(b.decode_s8(off + 9)) * 4.0,
			"hp": int(b.decode_u16(off + 10)),
		})
		off += ENT_BYTES
	return {"tick": tick, "ack": ack, "entities": ent, "full": int(b[8]) == 1, "felder": _felder_lesen(b, off)}


static func _felder_lesen(b: PackedByteArray, off: int) -> Dictionary:
	# A4: Zustandsfelder haengen als JSON hinter den Entities.
	if off + 2 > b.size():
		return {}
	var n: int = int(b.decode_u16(off))
	if n <= 0 or off + 2 + n > b.size():
		return {}
	var j = JSON.parse_string(b.slice(off + 2, off + 2 + n).get_string_from_utf8())
	return j if j is Dictionary else {}


static func encode_snapshot_full(tick: int, ack_seq: int, entities: Array, full: bool, felder: Dictionary) -> PackedByteArray:
	var basis: PackedByteArray = encode_snapshot(tick, ack_seq, entities, full)
	var txt: PackedByteArray = JSON.stringify(felder).to_utf8_buffer()
	var off: int = basis.size()
	basis.resize(off + 2 + txt.size())
	basis.encode_u16(off, txt.size())
	for i in range(txt.size()):
		basis[off + 2 + i] = txt[i]
	return basis


# ---------------------------------------------------------------- HASH
static func state_hash(entities: Array) -> int:
	# FNV-1a ueber die auf Millimeter gerundeten Positionen - zwei Seiten mit
	# derselben Simulation muessen denselben Wert liefern.
	var h: int = 0x811C9DC5
	for e in entities:
		var v: Array = [
			int(round(float(e.get("x", 0.0)) * 1000.0)),
			int(round(float(e.get("y", 0.0)) * 1000.0)),
		]
		for n in v:
			var x: int = int(n) & 0xFFFFFFFF
			for k in range(4):
				h = (h ^ ((x >> (k * 8)) & 0xFF)) & 0xFFFFFFFF
				h = (h * 16777619) & 0xFFFFFFFF
	return h


# ---------------------------------------------------------------- HELLO/WELCOME/BYE
static func encode_hello(name: String, slot: int) -> PackedByteArray:
	var nb: PackedByteArray = name.to_utf8_buffer()
	var b := PackedByteArray()
	b.resize(6 + nb.size())
	b[0] = P_HELLO
	b[1] = VERSION
	b[2] = slot & 0xFF
	b.encode_u16(3, nb.size())
	b[5] = 0
	for i in range(nb.size()):
		b[6 + i] = nb[i]
	return b


static func decode_hello(b: PackedByteArray) -> Dictionary:
	if b.size() < 6 or b[0] != P_HELLO:
		return {}
	var n: int = int(b.decode_u16(3))
	var nm: String = ""
	if b.size() >= 6 + n:
		nm = b.slice(6, 6 + n).get_string_from_utf8()
	return {"slot": int(b[2]), "name": nm, "version": int(b[1])}


static func encode_welcome(slot: int, tick: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(8)
	b[0] = P_WELCOME
	b[1] = VERSION
	b[2] = slot & 0xFF
	b.encode_u32(4, tick)
	return b


static func decode_welcome(b: PackedByteArray) -> Dictionary:
	if b.size() < 8 or b[0] != P_WELCOME:
		return {}
	return {"slot": int(b[2]), "tick": int(b.decode_u32(4))}


static func encode_bye(grund: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(3)
	b[0] = P_BYE
	b[1] = VERSION
	b[2] = grund & 0xFF
	return b

# ---------------------------------------------------------------- LOBBY (P_LOBBY = 7)
const P_LOBBY: int = 7
const L_REQ_SET: int = 1
const L_STATE: int = 2
const L_READY: int = 3
const L_PHASE: int = 4
const L_REJECT: int = 5
const L_NAME: int = 6
# Kopf: [typ u8 = 7][ver u8][untertyp u8][seq u32 LE] = 7 Byte (§4.4)


static func _lobby_kopf(untertyp: int, seq: int, groesse: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(groesse)
	b[0] = P_LOBBY
	b[1] = VERSION
	b[2] = untertyp & 0xFF
	b.encode_u32(3, seq & 0xFFFFFFFF)
	return b


static func encode_lobby_req_set(seq: int, feld: int, wert: int, slot: int) -> PackedByteArray:
	var b: PackedByteArray = _lobby_kopf(L_REQ_SET, seq, 10)
	b[7] = feld & 0xFF
	b[8] = wert & 0xFF
	b[9] = slot & 0xFF
	return b


static func encode_lobby_state(seq: int, json_text: String) -> PackedByteArray:
	var jb: PackedByteArray = json_text.to_utf8_buffer()
	if jb.size() > 60000:
		jb = jb.slice(0, 60000)
	var b: PackedByteArray = _lobby_kopf(L_STATE, seq, 9 + jb.size())
	b.encode_u16(7, jb.size())
	for i in range(jb.size()):
		b[9 + i] = jb[i]
	return b


static func encode_lobby_ready(seq: int, slot: int, bereit: bool) -> PackedByteArray:
	var b: PackedByteArray = _lobby_kopf(L_READY, seq, 9)
	b[7] = slot & 0xFF
	b[8] = 1 if bereit else 0
	return b


static func encode_lobby_phase(seq: int, phase: int, countdown: int) -> PackedByteArray:
	var b: PackedByteArray = _lobby_kopf(L_PHASE, seq, 9)
	b[7] = phase & 0xFF
	b[8] = countdown & 0xFF
	return b


static func encode_lobby_reject(seq: int, grund: int) -> PackedByteArray:
	var b: PackedByteArray = _lobby_kopf(L_REJECT, seq, 8)
	b[7] = grund & 0xFF
	return b


static func encode_lobby_name(seq: int, slot: int, name: String) -> PackedByteArray:
	var nb: PackedByteArray = name.to_utf8_buffer()
	if nb.size() > 12:
		nb = nb.slice(0, 12)
	var b: PackedByteArray = _lobby_kopf(L_NAME, seq, 9 + nb.size())
	b[7] = slot & 0xFF
	b[8] = nb.size() & 0xFF
	for i in range(nb.size()):
		b[9 + i] = nb[i]
	return b


static func decode_lobby(b: PackedByteArray) -> Dictionary:
	if b.size() < 7 or b[0] != P_LOBBY:
		return {}
	var u: int = int(b[2])
	var d: Dictionary = {"untertyp": u, "seq": int(b.decode_u32(3))}
	match u:
		L_REQ_SET:
			if b.size() >= 10:
				d["feld"] = int(b[7]); d["wert"] = int(b[8]); d["slot"] = int(b[9])
		L_STATE:
			if b.size() >= 9:
				var n: int = int(b.decode_u16(7))
				if b.size() >= 9 + n:
					d["json"] = b.slice(9, 9 + n).get_string_from_utf8()
		L_READY:
			if b.size() >= 9:
				d["slot"] = int(b[7]); d["bereit"] = int(b[8]) == 1
		L_PHASE:
			if b.size() >= 9:
				d["phase"] = int(b[7]); d["countdown"] = int(b[8])
		L_REJECT:
			if b.size() >= 8:
				d["grund"] = int(b[7])
		L_NAME:
			if b.size() >= 9:
				var n2: int = int(b[8])
				if b.size() >= 9 + n2:
					d["slot"] = int(b[7]); d["name"] = b.slice(9, 9 + n2).get_string_from_utf8()
	return d
