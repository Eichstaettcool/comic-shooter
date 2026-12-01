# gm_lobby.gd — v1.93: geteilter Couch-Lobby-Zustand (KONZEPT_MERGED §4).
# Ein Modul am GameManager (als Kind-Node, NICHT in der extends-Kette, damit die
# bestehende Kette unangetastet bleibt). Der Host (= Bildschirm) ist Autoritaet:
# er haelt EINEN zustand, vergibt seq monoton und broadcastet per P_LOBBY.
# Clients halten eine Kopie und wenden nur seq-steigende STATEs an (Optimistic UI).
class_name Gm_lobby
extends Node

signal lobby_geaendert(z: Dictionary)
signal phase_gewechselt(phase: String)
signal countdown_tick(wert: String)
signal aenderung_blitz(von_slot: int, feld: String, wert: String)
signal slot_beigetreten(slot: int)
signal slot_verlassen(slot: int)
signal start_abgelehnt(grund: String)

const MODUS: Array = ["endlos", "runden", "challenge"]
const GRAD: Array = ["leicht", "normal", "schwer", "hardcore"]
const MODUS_GAME: Dictionary = {"endlos": 0, "runden": 2}
const PHASEN: Array = ["LOBBY", "COUNTDOWN", "RUN", "ENDE"]

var host: Node = null
var zustand: Dictionary = {}
var lokale_seq: int = 0
var ist_server: bool = false
var _optim_feld: String = ""
var _optim_wert: String = ""

var _hb: float = 0.0
var _cd_timer: float = -1.0
var _cd_wert: int = -1
var _ende_timer: float = -1.0


func _standard_zustand() -> Dictionary:
	return {
		"seq": 0,
		"phase": "LOBBY",
		"countdown": -1,
		"modus": "endlos",
		"grad": "normal",
		"karte": str(host.get("active_map")) if host != null else "earth",
		"saison": str(host.get("season_id")) if host != null else "spring",
		"bereit": {},
		"slots": {},
		"von": -1,
		"feld": "",
		"wert": "",
		"geaendert_ms": 0,
	}


# Vom GameManager beim Start aufgerufen.
func init_lobby(ist_bildschirm: bool) -> void:
	var kern := _net()
	if kern != null and not kern.is_connected("lobby_paket", _on_lobby_paket):
		kern.connect("lobby_paket", _on_lobby_paket)
	ist_server = ist_bildschirm
	zustand = _standard_zustand()
	lokale_seq = 0
	_optim_feld = ""
	_optim_wert = ""
	_cd_timer = -1.0
	_ende_timer = -1.0
	print("[LOBBY][INIT] server=%s modus=%s grad=%s karte=%s saison=%s" % [
		str(ist_server), str(zustand["modus"]), str(zustand["grad"]), str(zustand["karte"]), str(zustand["saison"])])
	lobby_geaendert.emit(zustand)


func _net() -> Node:
	if NetManager == null:
		return null
	return NetManager.mp_ref if NetManager.mp_ref != null else null


func _mein_slot() -> int:
	var n = _net()
	if n != null and n.get("mein_slot") != null:
		return int(n.get("mein_slot"))
	return 1


func beenden() -> void:
	var kern := _net()
	if kern != null and kern.is_connected("lobby_paket", _on_lobby_paket):
		kern.disconnect("lobby_paket", _on_lobby_paket)
	ist_server = false
	_cd_timer = -1.0
	_ende_timer = -1.0
	zustand.clear()

func _process(delta: float) -> void:
	# Heartbeat: Host sendet 1 Hz den STATE (Sicherheitsnetz, §4.6).
	if ist_server and str(zustand.get("phase", "LOBBY")) == "LOBBY":
		_hb += delta
		if _hb >= 1.0:
			_hb = 0.0
			_state_an_alle()
	# Countdown-Takt
	if _cd_timer >= 0.0:
		_cd_timer -= delta
		if _cd_timer <= 0.0:
			_cd_schritt()
	if _ende_timer >= 0.0:
		_ende_timer -= delta
		if _ende_timer <= 0.0:
			_ende_timer = -1.0
			_nach_ende()


# ------------------------------------------------------------------ Einstieg (beide Seiten)
func request_set(feld: int, wert: int) -> void:
	if str(zustand.get("phase", "LOBBY")) != "LOBBY":
		start_abgelehnt.emit("RUN_LOCKED")
		print("[LOBBY][SET] abgelehnt grund=RUN_LOCKED phase=%s" % str(zustand.get("phase", "")))
		return
	feld = clampi(feld, 0, 1)                      # v1: nur modus(0)/grad(1)
	var werte: Array = MODUS if feld == 0 else GRAD
	var feld_name: String = "modus" if feld == 0 else "grad"
	wert = clampi(wert, 0, werte.size() - 1)
	if ist_server:
		_server_req_set(_mein_slot(), feld, wert)
		return
	# Client: Optimistic UI (sofort), dann REQ_SET an den Host.
	_optim_feld = feld_name
	_optim_wert = str(werte[wert])
	zustand[feld_name] = _optim_wert
	lobby_geaendert.emit(zustand)
	var n = _net()
	if n != null:
		n.call("sende_lobby", MpProtocol.L_REQ_SET, {"seq": lokale_seq, "feld": feld, "wert": wert, "slot": _mein_slot()})
	print("[LOBBY][REQ] feld=%s wert=%s slot=%d" % [feld_name, _optim_wert, _mein_slot()])


func set_bereit(an: bool) -> void:
	if str(zustand.get("phase", "LOBBY")) != "LOBBY":
		start_abgelehnt.emit("RUN_LOCKED")
		return
	if ist_server:
		_server_ready(_mein_slot(), an)
		return
	if bool(zustand["bereit"].get(str(_mein_slot()), false)) == an:
		return   # unveraendert -> kein Re-Send (verhindert Flattern)
	zustand["bereit"][str(_mein_slot())] = an
	lobby_geaendert.emit(zustand)
	var n = _net()
	if n != null:
		n.call("sende_lobby", MpProtocol.L_READY, {"seq": lokale_seq, "slot": _mein_slot(), "bereit": an})
	print("[LOBBY][READY] slot=%d an=%s" % [_mein_slot(), an])


# START nur am Bildschirm (= Host), §4.11.
func request_start() -> void:
	if not ist_server:
		return
	if str(zustand.get("phase", "LOBBY")) != "LOBBY":
		return
	var handys: int = 0
	var bereit_n: int = 0
	for s in (zustand.get("slots", {}) as Dictionary).keys():
		if int(s) != 1:
			handys += 1
	for s in (zustand.get("bereit", {}) as Dictionary).keys():
		if bool(zustand["bereit"][s]):
			bereit_n += 1
	if handys < 1 or bereit_n < 1:
		var g: String = "kein_handy" if handys < 1 else "niemand_bereit"
		print("[LOBBY][START] abgelehnt grund=%s handys=%d bereit=%d" % [g, handys, bereit_n])
		start_abgelehnt.emit(g)
		return
	zustand["phase"] = "COUNTDOWN"
	zustand["countdown"] = 3
	zustand["seq"] += 1
	print("[LOBBY][START] countdown handys=%d bereit=%d seq=%d" % [handys, bereit_n, zustand["seq"]])
	_phase_an_alle()
	_state_an_alle()
	_cd_wert = 3
	_cd_timer = 0.7
	countdown_tick.emit("3")
	phase_gewechselt.emit("COUNTDOWN")


# ------------------------------------------------------------------ Server-Apply (§4.5)
func _server_req_set(slot: int, feld: int, wert: int) -> void:
	if str(zustand.get("phase", "LOBBY")) != "LOBBY":
		_reject(slot, 0)
		return
	feld = clampi(feld, 0, 1)
	var feld_name: String = "modus" if feld == 0 else "grad"
	var werte: Array = MODUS if feld == 0 else GRAD
	if wert < 0 or wert >= werte.size():
		_reject(slot, 1)
		return
	if feld_name == "modus" and wert == 2:          # challenge gesperrt (E15)
		_reject(slot, 1)
		return
	var nw: String = str(werte[wert])
	if str(zustand[feld_name]) == nw:
		return                                       # same value
	zustand[feld_name] = nw
	zustand["von"] = slot
	zustand["feld"] = feld_name
	zustand["wert"] = nw
	zustand["geaendert_ms"] = Time.get_ticks_msec()
	zustand["seq"] += 1
	print("[LOBBY][SET] slot=%d %s=%s seq=%d" % [slot, feld_name, nw, zustand["seq"]])
	_state_an_alle()
	lobby_geaendert.emit(zustand)
	aenderung_blitz.emit(slot, feld_name, nw)


func _server_ready(slot: int, an: bool) -> void:
	if str(zustand.get("phase", "LOBBY")) != "LOBBY":
		return
	if bool(zustand["bereit"].get(str(slot), false)) == an:
		return
	zustand["bereit"][str(slot)] = an
	zustand["seq"] += 1
	_state_an_alle()
	lobby_geaendert.emit(zustand)
	print("[LOBBY][READY] server slot=%d an=%s seq=%d" % [slot, an, zustand["seq"]])


func beitritt(slot: int, name: String = "", farbe: int = 0) -> void:
	if not ist_server:
		return
	zustand["slots"][str(slot)] = {"name": name, "color_idx": farbe, "verbunden": true}
	zustand["bereit"][str(slot)] = false
	zustand["seq"] += 1
	_state_an_alle()
	lobby_geaendert.emit(zustand)
	print("[LOBBY][JOIN] slot=%d name=%s seq=%d" % [slot, name, zustand["seq"]])


func austritt(slot: int) -> void:
	if not ist_server:
		return
	zustand["slots"].erase(str(slot))
	zustand["bereit"].erase(str(slot))
	zustand["seq"] += 1
	if str(zustand.get("phase", "")) == "COUNTDOWN":
		_cd_timer = -1.0
		zustand["phase"] = "LOBBY"
		zustand["countdown"] = -1
		_phase_an_alle()
	_state_an_alle()
	lobby_geaendert.emit(zustand)
	print("[LOBBY][LEAVE] slot=%d seq=%d" % [slot, zustand["seq"]])


# ------------------------------------------------------------------ Countdown + Start (§4.11)
func _cd_schritt() -> void:
	_cd_wert -= 1
	if _cd_wert > 0:
		_cd_timer = 0.7
		zustand["countdown"] = _cd_wert
		zustand["seq"] += 1
		_phase_an_alle()
		_state_an_alle()
		countdown_tick.emit(str(_cd_wert))
	else:
		_cd_timer = -1.0
		zustand["countdown"] = 0
		zustand["seq"] += 1
		_phase_an_alle()
		_state_an_alle()
		countdown_tick.emit("LOS!")
		_starte_run()


func _starte_run() -> void:
	var modus: String = str(zustand.get("modus", "endlos"))
	var grad: String = str(zustand.get("grad", "normal"))
	if host != null:
		host.set("game_mode", int(MODUS_GAME.get(modus, 0)))
		var gi: int = GRAD.find(grad)
		host.set("difficulty", gi if gi >= 0 else 1)
		host.set("round_difficulty", str(GRAD[gi]) if gi >= 0 else "normal")
	print("[LOBBY][LOS] modus=%s grad=%s difficulty=%d runden=%s" % [
		modus, grad, int(host.get("difficulty")) if host != null else -1,
		str(host.get("round_difficulty")) if host != null else "?"])
	zustand["phase"] = "RUN"
	zustand["countdown"] = -1
	zustand["seq"] += 1
	_phase_an_alle()
	phase_gewechselt.emit("RUN")
	if host != null and host.has_method("start_lan_run_as_host"):
		host.call("start_lan_run_as_host")


func phasen_ende() -> void:
	if not ist_server:
		return
	zustand["phase"] = "ENDE"
	zustand["seq"] += 1
	_phase_an_alle()
	_state_an_alle()
	_ende_timer = 3.0
	phase_gewechselt.emit("ENDE")


func _nach_ende() -> void:
	zustand["phase"] = "LOBBY"
	zustand["countdown"] = -1
	for s in (zustand.get("bereit", {}) as Dictionary).keys():
		zustand["bereit"][s] = false
	zustand["seq"] += 1
	_phase_an_alle()
	_state_an_alle()
	print("[LOBBY][ENDE] zurueck zur Lobby seq=%d" % zustand["seq"])
	phase_gewechselt.emit("LOBBY")


# ------------------------------------------------------------------ Netzwerk
func _on_lobby_paket(von_slot: int, untertyp: int, daten: Dictionary) -> void:
	if ist_server:
		match untertyp:
			MpProtocol.L_REQ_SET:
				_server_req_set(von_slot, int(daten.get("feld", 0)), int(daten.get("wert", 0)))
			MpProtocol.L_READY:
				_server_ready(von_slot, bool(daten.get("bereit", false)))
			_:
				pass
		return
	match untertyp:
		MpProtocol.L_STATE:
			var z = JSON.parse_string(str(daten.get("json", "")))
			if z is Dictionary:
				_state_empfangen(z, false)
		MpProtocol.L_PHASE:
			_phase_empfangen(int(daten.get("phase", 0)), int(daten.get("countdown", -1)))
		MpProtocol.L_REJECT:
			_optim_feld = ""
			start_abgelehnt.emit("REJECT")
		_:
			pass


func _state_empfangen(z: Dictionary, force: bool) -> void:
	if not force and int(z.get("seq", 0)) <= lokale_seq:
		return
	var alt_seq: int = lokale_seq
	zustand = z
	lokale_seq = int(z.get("seq", 0))
	_optim_feld = ""
	lobby_geaendert.emit(zustand)
	if int(z.get("von", -1)) >= 0 and lokale_seq > alt_seq:
		aenderung_blitz.emit(int(z.get("von", -1)), str(z.get("feld", "")), str(z.get("wert", "")))


func _phase_empfangen(phase: int, countdown: int) -> void:
	var p: String = str(PHASEN[clampi(phase, 0, PHASEN.size() - 1)])
	zustand["phase"] = p
	zustand["countdown"] = countdown
	phase_gewechselt.emit(p)
	if p == "COUNTDOWN" and countdown >= 0:
		countdown_tick.emit("LOS!" if countdown == 0 else str(countdown))


func _state_an_alle() -> void:
	var n = _net()
	if n == null:
		return
	n.call("sende_lobby", MpProtocol.L_STATE, {"seq": int(zustand.get("seq", 0)), "json": JSON.stringify(zustand)})


func _phase_an_alle() -> void:
	var n = _net()
	if n == null:
		return
	var pidx: int = PHASEN.find(str(zustand.get("phase", "LOBBY")))
	n.call("sende_lobby", MpProtocol.L_PHASE, {"seq": int(zustand.get("seq", 0)), "phase": pidx, "countdown": int(zustand.get("countdown", -1))})


func _reject(slot: int, grund: int) -> void:
	print("[LOBBY][REJECT] slot=%d grund=%d" % [slot, grund])
	start_abgelehnt.emit("REJECT")
