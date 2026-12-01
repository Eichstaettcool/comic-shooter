extends Node
# v1.72 (A3) — Leaderboard M1 (PlayFab Development Mode, anonymous).
#
# v1.81 (E2/E4/E6) — Der Endpunkt ist jetzt einstellbar, es gibt einen
# lokalen Rueckfall, und der Server prueft die Einsendung.
#
# Was hier passiert (Backend vollstaendig, keine UI-Stubs):
#   * Score-Abgabe am Run-Ende (EIN Request, nur score > 0, Retry mit Backoff,
#     lokale Warteschlange bei Fehler) - inkl. run_seconds fuer das Anti-Cheat
#   * Abruf Top-100 je (modus, stufe) vom eigenen Server (tools/lb_server.py)
#   * Rueckfall ohne Netz: eigener Bestwert pro Modus/Grad + die letzten 20
#     gecachten Zeilen von der Platte (E4)
#   * Ablehnung des Servers (nicht gewertet) wird als normale Meldung
#     angezeigt - kein Absturz, kein Fehlerdialog (E6)
#
# Endpunkt-Reihenfolge (E2, kein Neubau noetig):
#   1. COMIC_LB_URL / COMIC_LB_BACKEND  (Diagnose, hoechste Prioritaet)
#   2. Profil (Einstellungen-Seite "BESTENLISTE-SERVER")  -> quelle=profil
#   3. project.godot online/lb_url                        -> quelle=projekt
#   4. kein Server eingetragen -> lokaler Modus (kein Fehler)
# ntfy.sh ist raus aus dem ausgelieferten Standard (E2).
#
# Logzeilen (Belegpflicht): [LB][LOGIN], [LB][SUBMIT], [LB][FETCH], [LB][FEHLER],
# [LB][OFFLINE], [LB][QUEUE], [LB][HTTP], [LB][CFG], [LB][LOKAL].

signal rows_ready(rows: Array)
signal status_changed(zustand: String, text: String)

const QUEUE_PATH := "user://lb_queue.json"
const ID_PATH := "user://lb_device_id.txt"
const STAT_PREFIX := "score"
const TIMEOUT_S := 8.0
const BACKOFF := [0.5, 1.5, 4.0]
# v1.81 (E4): Cache auf der Platte - die letzten 20 Zeilen + der eigene
# Bestwert je Modus/Grad. Damit ist die Seite nie leer (auch offline).
const CACHE_PATH := "user://lb_cache.json"
const CACHE_MAX := 20

var session_ticket: String = ""
var playfab_id: String = ""
var angemeldet: bool = false
var letzter_fehler: String = ""
var zustand: String = "leer"          # leer|lade|ok|fehler|offline|unkonfiguriert|nicht_gewertet
var zeilen: Array = []
var cache_ms: int = 0
var _cache_filter := ""
var versuche_gesamt: int = 0
var letzte_abgabe_score: int = -1
var letzte_abgabe_ms: int = 0

# --- v1.81 (E2/E4/E6) ---
var cfg_backend: String = "lokal"     # server|lokal|playfab
var cfg_url: String = ""              # effektiver Server-Endpunkt
var cfg_quelle: String = "keine"       # profil|umgebung|projekt|keine
var cfg_sig: String = ""              # letzte gemeldete Konfiguration
var lokal: bool = false               # true = es werden lokale Daten gezeigt
var cache_beste: Dictionary = {}       # "MODUS|stufe" -> {"score":int,"name":String}
var run_start_ms: int = 0             # Startzeit des laufenden Runs (E6)
var _state_alt: int = -1              # letzter GameState (PLAYING-Erkennung, E6)
var _proc_t: float = 0.0

var _login_laeuft: bool = false
var _letzter_result: int = 0      # v1.73: 0=OK, sonst Verbindungsfehler (siehe _http)
var _letzter_code: int = 0        # v1.81 (E6): letzter HTTP-Status (422 = nicht gewertet)
var _letzter_body: String = ""    # v1.81 (E6): letzter Antworttext
var _submit_laeuft: bool = false
var name_gesetzt: bool = false
var cache_zeilen: Array = []      # v1.81 (E4): die letzten 20 Serverzeilen


func _ready() -> void:
	# Der Leaderboard laeuft auch im Pause-Fenster weiter - sonst faellt der
	# Run-Timer (E6) im Pausenschild aus.
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("[LB][START] autoload=Leaderboard backend=%s title_id=%s api=%s" % [
		backend(), "gesetzt" if title_id() != "" else "leer",
		api_base_eff() if api_base_eff() != "" else "-"])
	cfg_aktualisieren(true)
	if backend() == "playfab":
		_set_zustand("leer", "BESTENLISTE LADEN …")
	elif backend() == "server":
		# server/lokal brauchen keinen Login - der Endpunkt ist der Zugang.
		# playfab_id traegt hier die Geraete-Kennung, damit die eigene Zeile
		# in der Liste hervorgehoben wird (die Seite vergleicht `pid`).
		angemeldet = true
		playfab_id = geraete_id().substr(0, 16)
		_set_zustand("leer", "LADE BESTENLISTE …")
		print("[LB][MODUS] backend=%s angemeldet=true grund=kein_login_noetig ziel=%s" % [
			backend(), cfg_url if cfg_url != "" else "-"])
	else:
		# Kein Server eingetragen: lokaler Modus (E4). Das ist KEIN Fehler -
		# die Seite zeigt Bestwert + Cache.
		_set_zustand("lokal", "LOKALER MODUS — KEIN SERVER")
		print("[LB][MODUS] backend=lokal konfiguriert=false grund=kein_server (Spiel laeuft weiter)")
	# Offene Abgaben aus dem letzten Lauf nachreichen (fire and forget)
	call_deferred("_nachreichen")
	# v1.81 (E4): Lokaler Cache von der Platte lesen (Bestwert + 20 Zeilen).
	_cache_laden()


# ---------------------------------------------------------------- Konfiguration
func title_id() -> String:
	var t: String = OS.get_environment("PLAYFAB_TITLE_ID")
	if t == "":
		t = str(ProjectSettings.get_setting("online/playfab_title_id", ""))
	return t.strip_edges()


func api_base() -> String:
	var e: String = OS.get_environment("PLAYFAB_API")
	if e != "":
		return e.rstrip("/")
	var t: String = title_id()
	if t == "":
		return ""
	return "https://%s.playfabapi.com" % t


# ---------------------------------------------------------------- Backend
# v1.81 (E2): Der Endpunkt ist frei einstellbar. Reihenfolge:
#   1. Umgebung  (COMIC_LB_URL / COMIC_LB_BACKEND) - nur fuer Diagnose
#   2. Profil    (Einstellungen-Seite "BESTENLISTE-SERVER") - der Normalfall
#   3. Projekt   (online/lb_url in project.godot) - Auslieferungs-Default
#   4. kein Server -> lokaler Modus (E4: eigene Bestwerte + Cache)
# ntfy.sh ist NICHT mehr dabei - der ausgelieferte Standard war ein
# oeffentliches Topic (Cache 12 h) und damit nicht dauerhaft.
func _profil_url() -> String:
	# v1.81 (E2): Der Wert steht im Profil (ProfileModule). Das Profil ist
	# eine eigene Datei mit einem Dictionary - dort gibt es ein zusaetzliches
	# Feld lb_server_url. Wichtig: das Flag lb_url_gesetzt unterscheidet
	# "nie eingestellt" (Default des Projekts gilt) von "leer" (Nutzer hat
	# das Feld geleert -> lokaler Modus).
	if not ProfileModule.lb_url_gesetzt:
		return ""
	return str(ProfileModule.lb_server_url).strip_edges()


func backend() -> String:
	var b: String = OS.get_environment("COMIC_LB_BACKEND").strip_edges().to_lower()
	if b == "":
		b = str(ProjectSettings.get_setting("online/backend", "")).strip_edges().to_lower()
	if b == "ntfy":
		b = ""     # v1.81 (E2): ntfy ist raus aus dem Standard
	if b == "":
		b = "server" if lb_url() != "" else "lokal"
	return b


func lb_url() -> String:
	# v1.81 (E2): Reihenfolge Umgebung (Diagnose) > Profil (Spieler) >
	# Projekt (Auslieferung).
	var e: String = OS.get_environment("COMIC_LB_URL").strip_edges()
	if e != "":
		return e.rstrip("/")
	if ProfileModule.lb_url_gesetzt:
		return _profil_url().rstrip("/")
	return str(ProjectSettings.get_setting("online/lb_url", "")).strip_edges().rstrip("/")


func _cfg_quelle() -> String:
	if OS.get_environment("COMIC_LB_URL").strip_edges() != "":
		return "umgebung"
	if ProfileModule.lb_url_gesetzt:
		return "profil"
	if str(ProjectSettings.get_setting("online/lb_url", "")).strip_edges() != "":
		return "projekt"
	return "keine"


# v1.81 (E2): Konfiguration aufloesen und protokollieren. Wird bei jedem
# Start, bei jeder Aenderung (Einstellungen-Seite) und beim Nachladen des
# Profils gerufen - die Zeile [LB][CFG] ist der Beleg.
func cfg_aktualisieren(erzwingen: bool = false) -> void:
	var b: String = backend()
	var u: String = lb_url()
	var q: String = _cfg_quelle()
	if b == "lokal":
		u = ""
	var alt_backend := cfg_backend
	var alt_url := cfg_url
	cfg_backend = b
	cfg_url = u
	cfg_quelle = q
	var sig := "%s|%s|%s" % [b, u, q]
	if not erzwingen and sig == cfg_sig:
		return
	cfg_sig = sig
	if alt_backend != b or alt_url != u:
		# Neuer Endpunkt -> die alte Liste gilt nicht mehr.
		cache_ms = 0
		_cache_filter = ""
		zeilen = []
	print("[LB][CFG] backend=%s url=%s quelle=%s" % [
		b, u if u != "" else "-", q])


# v1.81 (E2): Das Profil wird NACH dem Autoload-Start geladen (game_manager
# laedt es in _ready). Deshalb wird die Konfiguration hier laufend neu
# bestimmt - sobald das Profil einen Endpunkt liefert, steht der Server.
func _process(delta: float) -> void:
	_proc_t += delta
	if _proc_t < 0.5:
		return
	_proc_t = 0.0
	cfg_aktualisieren()


func api_base_eff() -> String:
	if backend() == "server":
		return cfg_url if cfg_url != "" else "-"
	return api_base()


func konfiguriert() -> bool:
	if backend() == "server":
		return cfg_url != ""
	if backend() == "playfab":
		return title_id() != ""
	return true     # lokal: der Rueckfall (E4) ist immer verfuegbar


func queue_size() -> int:
	return _queue_size()


# ---------------------------------------------------------------- ntfy-Transport
func _http(url: String, methode: int, body: String = "", kopf: PackedStringArray = PackedStringArray()) -> Dictionary:
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = TIMEOUT_S
	add_child(req)
	var r: Dictionary = { "ok": false, "code": 0, "text": "" }
	var err: int = req.request(url, kopf, methode, body)
	if err != OK:
		print("[LB][FEHLER] http_start url=%s err=%d" % [url, err])
		r["text"] = "start_%d" % err
		req.queue_free()
		return r
	var res: Array = await req.request_completed
	req.queue_free()
	r["result"] = int(res[0])
	_letzter_result = int(res[0])
	r["code"] = int(res[1])
	if res.size() > 3 and res[3] is PackedByteArray:
		r["text"] = (res[3] as PackedByteArray).get_string_from_utf8()
	r["ok"] = int(r["code"]) >= 200 and int(r["code"]) < 300
	# result: 0=OK, 1=CHUNKED, 2=CANT_CONNECT, 3=CANT_RESOLVE, 4=CONNECTION_ERROR,
	# 5=TLS_HANDSHAKE_ERROR, 6=NO_RESPONSE, 7=BODY, 8=BODY_SIZE, 9=REDIRECT_LIMIT,
	# 10=TIMEOUT
	print("[LB][HTTP] url=%s result=%d status=%d bytes=%d" % [
		url.get_file(), int(r["result"]), int(r["code"]), str(r["text"]).length()])
	return r


# ---------------------------------------------------------------- eigener Server
# v1.81 (E2/E4): ntfy.sh ist RAUS. Der Client spricht nur noch mit dem
# eigenen Server (tools/lb_server.py). Die ntfy-Funktionen (_ntfy_send /
# _ntfy_fetch) sind entfernt - es gibt keinen ntfy-Transport mehr.
#
# E4: Lokaler Rueckfall. Damit die Seite nie leer ist, liegt auf der Platte:
#   * der eigene Bestwert je Modus/Grad (cache_beste)
#   * die letzten 20 Serverzeilen (cache_zeilen)
# Beides liegt in user://lb_cache.json und wird nach jedem erfolgreichen
# Abruf aktualisiert.
func _cache_pfad() -> String:
	return CACHE_PATH


# v1.81 (E4): Cache von der Platte lesen (eigener Bestwert + 20 Zeilen).
func _cache_laden() -> void:
	var d: Dictionary = _cache_lesen()
	var b = d.get("beste", {})
	if b is Dictionary:
		cache_beste = b
	var z = d.get("zeilen", [])
	if z is Array:
		cache_zeilen = z
	# v1.85 (L1): Wellen-Modus entfernt - alte Bestwerte und Zeilen fliegen raus,
	# sonst wuerde die Seite einen Modus anbieten, den es nicht mehr gibt.
	var weg_b: int = _wellen_entfernen(cache_beste)
	var weg_z: int = 0
	var z_neu: Array = []
	for r in cache_zeilen:
		if r is Dictionary and str((r as Dictionary).get("modus", "")).to_upper() == "WELLEN":
			weg_z += 1
			continue
		z_neu.append(r)
	cache_zeilen = z_neu
	if weg_b > 0 or weg_z > 0:
		_cache_schreiben()
	print("[LB][LOKAL] cache_geladen zeilen=%d bestwerte=%d pfad=%s" % [
		cache_zeilen.size(), cache_beste.size(), CACHE_PATH])
	print("[LB][MIGR] wellen_ignoriert=%d bestwerte=%d zeilen=%d" % [weg_b + weg_z, weg_b, weg_z])


func _wellen_entfernen(tab: Dictionary) -> int:
	# Schluessel sind "MODUS|stufe" - alles mit WELLEN davor raus.
	var weg: Array = []
	for k in tab.keys():
		if str(k).to_upper().begins_with("WELLEN|"):
			weg.append(k)
	for k in weg:
		tab.erase(k)
	return weg.size()


func _cache_lesen() -> Dictionary:
	var d: Dictionary = {}
	if not FileAccess.file_exists(CACHE_PATH):
		return d
	var f: FileAccess = FileAccess.open(CACHE_PATH, FileAccess.READ)
	if f == null:
		return d
	var roh: String = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(roh)
	if parsed is Dictionary:
		d = parsed
	return d


func _cache_schreiben() -> void:
	var d: Dictionary = {
		"beste": cache_beste,
		"zeilen": cache_zeilen,
		"stand": int(Time.get_unix_time_from_system())
	}
	var f: FileAccess = FileAccess.open(CACHE_PATH, FileAccess.WRITE)
	if f == null:
		print("[LB][FEHLER] cache_schreiben=false pfad=%s" % CACHE_PATH)
		return
	f.store_string(JSON.stringify(d))
	f.close()


# Eigener Bestwert je Modus/Grad - der wird BEIM ABGEBEN gepflegt (eigener
# Score) und beim Abruf, wenn die eigene Zeile in der Liste auftaucht.
func _beste_key(modus: String, stufe: String) -> String:
	return "%s|%s" % [modus.to_upper(), stufe.to_lower()]


func _beste_setzen(modus: String, stufe: String, score: int, name: String) -> void:
	if score <= 0:
		return
	var k: String = _beste_key(modus, stufe)
	var alt: Dictionary = cache_beste.get(k, {}) if cache_beste.has(k) else {}
	if int(alt.get("score", 0)) >= score:
		return
	cache_beste[k] = { "score": score, "name": name }
	_cache_schreiben()
	print("[LB][LOKAL] bestwert modus=%s stufe=%s score=%d" % [modus, stufe, score])


func cache_zeilen_laden() -> Array:
	return cache_zeilen.duplicate()


func cache_beste_laden() -> Dictionary:
	return cache_beste.duplicate()


# v1.81 (E4): Beim erfolgreichen Abruf die letzten 20 Zeilen merken und den
# eigenen Bestwert mitfuehren (falls die eigene Zeile dabei ist).
func _cache_aktualisieren(rows: Array, modus: String, stufe: String) -> void:
	var neu: Array = []
	for r in rows:
		if r is Dictionary:
			neu.append(r)
	neu.sort_custom(func(a, b): return int(a.get("score", 0)) > int(b.get("score", 0)))
	if neu.size() > CACHE_MAX:
		neu = neu.slice(0, CACHE_MAX)
	cache_zeilen = neu
	var eigene_id: String = playfab_id
	if eigene_id != "":
		for r in neu:
			if str(r.get("pid", "")) == eigene_id:
				_beste_setzen(modus, stufe, int(r.get("score", 0)), str(r.get("name", "")))
				break
	_cache_schreiben()


# v1.81 (E4): Lokale Zeilen bauen - eigener Bestwert zuerst, dann der Cache.
# Wird benutzt, wenn kein Server erreichbar ist (Flugmodus) oder gar kein
# Server eingetragen wurde.
func _lokale_zeilen(modus: String, stufe: String) -> Array:
	var out: Array = []
	var k: String = _beste_key(modus, stufe)
	var b: Dictionary = cache_beste.get(k, {}) if cache_beste.has(k) else {}
	if int(b.get("score", 0)) > 0:
		out.append({
			"rang": 0,
			"name": str(b.get("name", "SPIELER")),
			"score": int(b.get("score", 0)),
			"pid": playfab_id,
			"modus": modus.to_upper(),
			"stufe": stufe.to_lower(),
			"eigen_best": true
		})
	for r in cache_zeilen:
		if r is Dictionary:
			out.append(r)
	return out


func _server_send(eintrag: Dictionary) -> bool:
	var base: String = lb_url()
	if base == "":
		return false
	var h: PackedStringArray = PackedStringArray(["Content-Type: application/json"])
	var r: Dictionary = await _http(base + "/submit", HTTPClient.METHOD_POST, JSON.stringify(eintrag), h)
	# v1.81 (E6): Der Server kann die Einsendung ablehnen (422 = nicht gewertet,
	# 429 = Rate-Limit). Der Code wird hier festgehalten, damit der Aufrufer
	# NICHT weiterretryt und NICHT in die Warteschlange legt.
	_letzter_code = int(r.get("code", 0))
	_letzter_body = str(r.get("text", ""))
	return bool(r.get("ok", false))


func _server_fetch(modus: String, stufe: String) -> Array:
	var base: String = lb_url()
	if base == "":
		return []
	var url: String = "%s/top?modus=%s&stufe=%s&n=100" % [base, modus.to_upper(), stufe.to_lower()]
	var r: Dictionary = await _http(url, HTTPClient.METHOD_GET)
	if not bool(r.get("ok", false)):
		letzter_fehler = "server_%d" % int(r.get("code", 0))
		return []
	var d = JSON.parse_string(str(r.get("text", "")))
	if not (d is Dictionary):
		return []
	var rows: Array = (d as Dictionary).get("rows", [])
	var out: Array = []
	for e in rows:
		if e is Dictionary:
			out.append(e)
	return out


func _remote_send(eintrag: Dictionary) -> bool:
	# v1.81 (E2): Es gibt nur noch den eigenen Server. Kein ntfy-Transport.
	return await _server_send(eintrag)


func _remote_fetch(modus: String, stufe: String) -> Array:
	# v1.81 (E2): Es gibt nur noch den eigenen Server. Kein ntfy-Transport.
	return await _server_fetch(modus, stufe)


func stat_name(modus: String, stufe: String) -> String:
	return "%s_%s_%s" % [STAT_PREFIX, modus.to_lower(), stufe.to_lower()]


# ---------------------------------------------------------------- Geraete-ID
func geraete_id() -> String:
	if FileAccess.file_exists(ID_PATH):
		var f: FileAccess = FileAccess.open(ID_PATH, FileAccess.READ)
		if f != null:
			var s: String = f.get_as_text().strip_edges()
			f.close()
			if s != "":
				return s
	var neu: String = "cs-%s-%d" % [str(OS.get_unique_id().hash()).substr(0, 12),
		int(Time.get_unix_time_from_system())]
	var w: FileAccess = FileAccess.open(ID_PATH, FileAccess.WRITE)
	if w != null:
		w.store_string(neu)
		w.close()
	print("[LB][ID] neu angelegt=%s pfad=%s" % [neu.substr(0, 6) + "…", ID_PATH])
	return neu


# ---------------------------------------------------------------- HTTP
func _post(pfad: String, body: Dictionary, mit_ticket: bool) -> Dictionary:
	var base: String = api_base()
	if base == "":
		return { "ok": false, "fehler": "kein_endpunkt", "code": 0, "text": "" }
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = TIMEOUT_S
	add_child(req)
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json"])
	if mit_ticket and session_ticket != "":
		headers.append("X-Authorization: " + session_ticket)
	var ergebnis: Dictionary = { "ok": false, "fehler": "", "code": 0, "text": "" }
	var err: int = req.request(base + pfad, headers, HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		print("[LB][FEHLER] http_start pfad=%s err=%d" % [pfad, err])
		ergebnis["fehler"] = "start_%d" % err
		req.queue_free()
		return ergebnis
	var res: Array = await req.request_completed
	req.queue_free()
	var code: int = int(res[1])
	var text: String = ""
	if res.size() > 3 and res[3] is PackedByteArray:
		text = (res[3] as PackedByteArray).get_string_from_utf8()
	ergebnis["code"] = code
	ergebnis["text"] = text
	print("[LB][HTTP] pfad=%s status=%d body=%s" % [pfad, code, text.substr(0, 400)])
	var daten = JSON.parse_string(text) if text != "" else null
	if daten is Dictionary:
		var d: Dictionary = daten
		if int(d.get("code", 0)) == 200:
			ergebnis["ok"] = true
			ergebnis["data"] = d.get("data", {})
		else:
			ergebnis["fehler"] = "playfab_%s" % str(d.get("code", code))
			ergebnis["message"] = str(d.get("errorMessage", ""))
	else:
		ergebnis["fehler"] = "http_%d" % code
	return ergebnis


# ---------------------------------------------------------------- Login
func login() -> bool:
	# Rueckgabe: true = Ticket vorhanden (aus diesem oder einem frueheren Lauf)
	if backend() != "playfab":
		# v1.73 (E1): ntfy/server brauchen keinen Login - der Endpunkt ist der Zugang.
		angemeldet = true
		return true
	if angemeldet and session_ticket != "":
		return true
	if title_id() == "":
		print("[LB][FEHLER] login_ohne_title_id=true (kein Request)")
		return false
	if _login_laeuft:
		return false
	_login_laeuft = true
	_set_zustand("lade", "ANMELDUNG …")
	var body: Dictionary = {
		"TitleId": title_id(),
		"CustomId": geraete_id(),
		"CreateAccount": true
	}
	var r: Dictionary = await _post("/Client/LoginWithCustomID", body, false)
	_login_laeuft = false
	if not bool(r.get("ok", false)):
		letzter_fehler = str(r.get("fehler", "unbekannt"))
		_set_zustand("offline", "OFFLINE — KEINE VERBINDUNG" if int(r.get("code", 0)) != 0 else "OFFLINE — KEIN NETZ")
		print("[LB][LOGIN] ok=false fehler=%s code=%d" % [letzter_fehler, int(r.get("code", 0))])
		return false
	var d: Dictionary = r.get("data", {})
	session_ticket = str(d.get("SessionTicket", ""))
	playfab_id = str(d.get("PlayFabId", ""))
	angemeldet = session_ticket != ""
	versuche_gesamt = 0
	print("[LB][LOGIN] ok=%s title=%s id_quelle=%s playfab_id=%s neu=%s" % [
		str(angemeldet), title_id(), "env|project",
		playfab_id.substr(0, 8) + "…", str(d.get("NewlyCreated", false))])
	_set_zustand("ok", "ONLINE")
	return angemeldet


func setze_anzeigename(name: String) -> void:
	if not angemeldet or name.strip_edges() == "" or name_gesetzt:
		return
	var r: Dictionary = await _post("/Client/UpdateUserTitleDisplayName",
		{ "DisplayName": name.strip_edges().substr(0, 24) }, true)
	name_gesetzt = bool(r.get("ok", false))
	print("[LB][NAME] name=%s ok=%s" % [name, str(name_gesetzt)])


# ---------------------------------------------------------------- Abgabe
func report_run(score: int, modus: String, stufe: String, version: String, name: String) -> void:
	if score <= 0:
		print("[LB][SUBMIT] uebersprungen=true grund=score_0")
		return
	# Ein Request je Run: derselbe Score+Derselbe Frame wird nicht doppelt gesendet
	var jetzt: int = Time.get_ticks_msec()
	if score == letzte_abgabe_score and jetzt - letzte_abgabe_ms < 60000:
		print("[LB][SUBMIT] uebersprungen=true grund=doppelt score=%d" % score)
		return
	letzte_abgabe_score = score
	letzte_abgabe_ms = jetzt
	# v1.81 (E6): Laufzeit des Runs mitschicken. Der Server prueft
	# score <= 400 * run_seconds - ein 10 000 000er Score in 3 s kann nicht
	# durch. Der Timer laeuft ueber die Spielzeit (Level-Ups pausieren das
	# Spiel, aber nicht die Uhr des Runs - deshalb wird die verstrichene
	# Zeit seit dem Run-Start genommen).
	var lauf_s: float = _laufzeit_s()
	var eintrag: Dictionary = {
		"score": score, "modus": modus, "stufe": stufe,
		"version": version, "name": name,
		"ts": int(Time.get_unix_time_from_system()),
		"cid": geraete_id().substr(0, 16),
		"run_seconds": lauf_s
	}
	# v1.81 (E4): Der eigene Bestwert je Modus/Grad wird IMMER lokal
	# gepflegt - auch wenn der Server nicht erreichbar ist.
	_beste_setzen(modus, stufe, score, name)
	if score > 10000000:
		print("[LB][HINWEIS] score=%d unplausibel_hoch=true (wird trotzdem gesendet)" % score)
	if backend() == "lokal" or not konfiguriert():
		# Kein Server eingetragen: lokal merken, nicht in die Warteschlange.
		# Das Spiel laeuft weiter - der Wert erscheint in "DEIN BESTER".
		print("[LB][SUBMIT] backend=lokal score=%d modus=%s stufe=%s lokal=true queue=0" % [
			score, modus, stufe])
		_set_zustand("lokal", "LOKALER MODUS — KEIN SERVER")
		return
	_abgeben(eintrag)


# v1.81 (E6): Sekunden seit dem Start des laufenden Runs. Der Start wird
# ueber den Spielzustand erkannt (PLAYING). Ohne erkannten Start wird eine
# konservative Mindestzeit von 1 s angenommen (sonst wuerde der Server
# jeden Score als zu hoch ablehnen).
func _laufzeit_s() -> float:
	var jetzt: int = Time.get_ticks_msec()
	if run_start_ms <= 0:
		return 1.0
	var s: float = float(jetzt - run_start_ms) / 1000.0
	return maxf(1.0, s)


# v1.81 (E6): Aus der Serverantwort den Ablehnungsgrund lesen. Die Antwort
# ist {"ok":false,"nicht_gewertet":true,"fehler":"<grund>","grund":"<grund>"}.
func _ablehnungsgrund() -> String:
	var d = JSON.parse_string(_letzter_body)
	if d is Dictionary:
		var g: String = str((d as Dictionary).get("grund", ""))
		if g == "":
			g = str((d as Dictionary).get("fehler", ""))
		if g != "":
			return g
	return "unbekannt"


func _abgeben(eintrag: Dictionary) -> void:
	if _submit_laeuft:
		print("[LB][SUBMIT] laeuft_bereits=true -> Warteschlange")
		_queue_add(eintrag)
		return
	_submit_laeuft = true
	versuche_gesamt += 1
	# v1.81 (E2): EIN Request, Retry mit Backoff, sonst Warteschlange.
	if backend() != "playfab":
		var ok2: bool = false
		var letzte2: String = ""
		for i in range(BACKOFF.size() + 1):
			_letzter_code = 0
			_letzter_body = ""
			ok2 = await _remote_send(eintrag)
			if ok2:
				print("[LB][SUBMIT] backend=%s score=%d modus=%s stufe=%s versuche=%d result=ok ziel=%s" % [
					backend(), int(eintrag["score"]), str(eintrag["modus"]), str(eintrag["stufe"]), i + 1,
					lb_url()])
				break
			# v1.81 (E6): Der Server hat die Einsendung ABGELEHNT (422 =
			# nicht gewertet, 429 = Rate-Limit). Das ist kein Netzfehler -
			# nicht weiterprobieren, nicht in die Warteschlange legen. Der
			# Spieler bekommt eine normale Meldung, keinen Absturz.
			if _letzter_code == 422 or _letzter_code == 429:
				letzte2 = "nicht_gewertet"
				var grund: String = _ablehnungsgrund()
				print("[LB][SUBMIT] backend=%s score=%d versuch=%d result=nicht_gewertet code=%d grund=%s" % [
					backend(), int(eintrag["score"]), i + 1, _letzter_code, grund])
				_set_zustand("nicht_gewertet", "NICHT GEWERTET")
				letzter_fehler = "nicht_gewertet"
				break
			letzte2 = "transport_%d" % _letzter_result
			print("[LB][SUBMIT] backend=%s score=%d versuch=%d result=fehler transport=%d" % [
				backend(), int(eintrag["score"]), i + 1, _letzter_result])
			if _letzter_result != 0:
				# Kein Netz / Server nicht erreichbar: nicht 30 s weiterdrehen,
				# der Spieler steht im Todesbildschirm. Ab in die Warteschlange.
				print("[LB][OFFLINE] transport=%d kein_retry=true (Warteschlange)" % _letzter_result)
				break
			if i < BACKOFF.size():
				await get_tree().create_timer(float(BACKOFF[i])).timeout
		_submit_laeuft = false
		if letzte2 == "nicht_gewertet":
			# Nicht gewertet: der Score bleibt beim Spieler (lokaler
			# Bestwert), geht aber nicht in die Warteschlange.
			return
		if not ok2:
			_queue_add(eintrag)
			print("[LB][OFFLINE] gepuffert=1 grund=%s queue=%d" % [letzte2, _queue_size()])
			return
		return
	var ok: bool = false
	var letzte: String = ""
	for i in range(BACKOFF.size() + 1):
		if not angemeldet:
			await login()
		if not angemeldet:
			letzte = "login"
			break
		# Anzeigename einmal je Sitzung setzen (sonst steht "SPIELER" in der Liste)
		if not name_gesetzt:
			await setze_anzeigename(str(eintrag.get("name", "")))
		var body: Dictionary = {
			"Statistics": [{
				"StatisticName": stat_name(str(eintrag["modus"]), str(eintrag["stufe"])),
				"StatisticValue": int(eintrag["score"])
			}]
		}
		var r: Dictionary = await _post("/Client/UpdatePlayerStatistics", body, true)
		if bool(r.get("ok", false)):
			ok = true
			print("[LB][SUBMIT] score=%d modus=%s stufe=%s versuche=%d result=ok stat=%s" % [
				int(eintrag["score"]), str(eintrag["modus"]), str(eintrag["stufe"]), i + 1,
				stat_name(str(eintrag["modus"]), str(eintrag["stufe"]))])
			break
		letzte = str(r.get("fehler", "unbekannt"))
		print("[LB][SUBMIT] score=%d versuch=%d result=fehler fehler=%s" % [
			int(eintrag["score"]), i + 1, letzte])
		if i < BACKOFF.size():
			await get_tree().create_timer(float(BACKOFF[i])).timeout
	_submit_laeuft = false
	if not ok:
		_queue_add(eintrag)
		print("[LB][OFFLINE] gepuffert=1 grund=%s queue=%d" % [letzte, _queue_size()])


# ---------------------------------------------------------------- Warteschlange
func _queue_load() -> Array:
	if not FileAccess.file_exists(QUEUE_PATH):
		return []
	var f: FileAccess = FileAccess.open(QUEUE_PATH, FileAccess.READ)
	if f == null:
		return []
	var roh: String = f.get_as_text()
	f.close()
	var d = JSON.parse_string(roh)
	return d if d is Array else []


func _queue_save(liste: Array) -> void:
	var f: FileAccess = FileAccess.open(QUEUE_PATH, FileAccess.WRITE)
	if f == null:
		print("[LB][FEHLER] queue_schreiben=false")
		return
	f.store_string(JSON.stringify(liste))
	f.close()


func _queue_add(eintrag: Dictionary) -> void:
	var liste: Array = _queue_load()
	liste.append(eintrag)
	while liste.size() > 50:
		liste.pop_front()
	_queue_save(liste)


func _queue_size() -> int:
	return _queue_load().size()


func _nachreichen() -> void:
	var liste: Array = _queue_load()
	if liste.is_empty():
		return
	if not konfiguriert():
		print("[LB][QUEUE] offen=%d nicht_gesendet=true grund=backend_unvollstaendig" % liste.size())
		return
	print("[LB][QUEUE] offen=%d nachreichen=true backend=%s" % [liste.size(), backend()])
	if backend() != "playfab":
		var rest_n: Array = []
		for e in liste:
			var okn: bool = await _remote_send(e if e is Dictionary else {})
			if okn:
				print("[LB][QUEUE] gesendet=true backend=%s score=%d" % [backend(), int((e as Dictionary).get("score", 0))])
			else:
				rest_n.append(e)
		_queue_save(rest_n)
		print("[LB][QUEUE] danach_offen=%d" % rest_n.size())
		return
	await login()
	if not angemeldet:
		print("[LB][QUEUE] nachreichen=abgebrochen grund=login")
		return
	var rest: Array = []
	for e in liste:
		var body: Dictionary = {
			"Statistics": [{
				"StatisticName": stat_name(str(e.get("modus", "ENDLOS")), str(e.get("stufe", "normal"))),
				"StatisticValue": int(e.get("score", 0))
			}]
		}
		var r: Dictionary = await _post("/Client/UpdatePlayerStatistics", body, true)
		if bool(r.get("ok", false)):
			print("[LB][QUEUE] gesendet=true score=%d" % int(e.get("score", 0)))
		else:
			rest.append(e)
	_queue_save(rest)
	print("[LB][QUEUE] danach_offen=%d" % rest.size())


# ---------------------------------------------------------------- Abruf
func fetch(modus: String, stufe: String, erzwingen: bool = false) -> Array:
	var filter := "%s|%s" % [modus.to_upper(), stufe.to_lower()]
	var jetzt: int = Time.get_ticks_msec()
	if not erzwingen and filter == _cache_filter and not zeilen.is_empty() and jetzt - cache_ms < 300000:
		print("[LB][FETCH] cache=true rows=%d alter_ms=%d" % [zeilen.size(), jetzt - cache_ms])
		rows_ready.emit(zeilen)
		return zeilen
	if not konfiguriert():
		_set_zustand("unkonfiguriert", "KEIN ONLINE-ZUGANG KONFIGURIERT")
		return []
	letzter_fehler = ""
	_set_zustand("lade", "LADE BESTENLISTE …")
	if backend() != "playfab":
		var out_n: Array = await _remote_fetch(modus, stufe)
		if out_n.is_empty() and letzter_fehler != "":
			_set_zustand("fehler", "LISTE NICHT LADBAR (%s)" % letzter_fehler)
			print("[LB][FETCH] backend=%s rows=0 ok=false fehler=%s" % [backend(), letzter_fehler])
			return []
		zeilen = out_n
		_cache_filter = filter
		cache_ms = Time.get_ticks_msec()
		var top_n: int = int(out_n[0]["score"]) if out_n.size() > 0 else 0
		print("[LB][FETCH] backend=%s rows=%d modus=%s stufe=%s top1_score=%d ok=true" % [
			backend(), out_n.size(), modus, stufe, top_n])
		_set_zustand("ok" if out_n.size() > 0 else "leer",
			"TOP %d" % out_n.size() if out_n.size() > 0 else "NOCH KEINE EINTRAEGE")
		rows_ready.emit(out_n)
		return out_n
	if not angemeldet:
		await login()
	if not angemeldet:
		print("[LB][FETCH] rows=0 ok=false fehler=login (kein Abruf)")
		_set_zustand("offline", "OFFLINE — KEINE LISTE")
		return []
	var body: Dictionary = {
		"StatisticName": stat_name(modus, stufe),
		"StartPosition": 0,
		"MaxResultsCount": 100
	}
	var r: Dictionary = await _post("/Client/GetLeaderboard", body, true)
	if not bool(r.get("ok", false)):
		letzter_fehler = str(r.get("fehler", "unbekannt"))
		_set_zustand("fehler", "LISTE NICHT LADBAR (%s)" % letzter_fehler)
		print("[LB][FETCH] rows=0 ok=false fehler=%s" % letzter_fehler)
		return []
	var d: Dictionary = r.get("data", {})
	var liste: Array = d.get("Leaderboard", [])
	var out: Array = []
	for e in liste:
		var zeile: Dictionary = e if e is Dictionary else {}
		out.append({
			"rang": int(zeile.get("Position", 0)) + 1,
			"name": str(zeile.get("DisplayName", "")).strip_edges(),
			"score": int(zeile.get("StatValue", 0)),
			"pid": str(zeile.get("PlayFabId", ""))
		})
	zeilen = out
	_cache_filter = filter
	cache_ms = Time.get_ticks_msec()
	var top: int = int(out[0]["score"]) if out.size() > 0 else 0
	print("[LB][FETCH] rows=%d stat=%s top1_score=%d ok=true" % [
		out.size(), stat_name(modus, stufe), top])
	_set_zustand("ok" if out.size() > 0 else "leer",
		"TOP %d" % out.size() if out.size() > 0 else "NOCH KEINE EINTRAEGE")
	rows_ready.emit(out)
	return out


func _set_zustand(z: String, text: String) -> void:
	zustand = z
	status_changed.emit(z, text)
