# sound_bank.gd - A8: Stream-Bank (SFX-Synthese, Normalisierung, Pool, Abspielung)
# Kind des Autoloads SoundManager. Kein class_name (preload + .new() im Kern).
# Kein _ready mit Initialisierung: der Kern ruft setup(core) nach add_child().
extends Node

var _core = null


func setup(core: Node) -> void:
	_core = core
	_bau_pool()
	_build_streams()


# A8: Die acht SFX-Slots und der eigene Todes-Player. Vorher in _ready des
# Autoloads bzw. in _prepare_music, jetzt dort, wo der Pool hingehoert.
func _bau_pool() -> void:
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.volume_db = _core.SFX_PLAYER_DB
		p.bus = _core.SFX_BUS
		add_child(p)
		_pool.append(p)
	_death_player = AudioStreamPlayer.new()
	_death_player.volume_db = -4.0
	_death_player.bus = _core.SFX_BUS
	add_child(_death_player)


# A8: Kern-Fassade set_sfx_enabled(false) stoppt den Pool.
func stop_all() -> void:
	for p in _pool:
		if p != null:
			p.stop()


# A8: Abfrage fuer den Pegel-Beleg der Fassade.
func pegel_daten() -> Dictionary:
	return _sfx_pegel


# ---- Streams, Queue, Synthese: zeilenidentisch aus sound_manager.gd ----

const SAMPLE_RATE := 22050
var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
# v1.43 (S6.2): SFX-Bank ebenfalls als Haeppchen
var _sfx_queue: Array = []
var sfx_done: bool = false
var _sfx_boot_start: int = 0
var _sfx_last_step_ms: int = 0
# v1.45 (T): Ein Bezugspegel fuer alle Klaenge. Vorher trug jeder Klang seinen
# eigenen willkuerlichen Faktor aus der Synthese (0.16 bis 1.35) - dadurch war
# der Pickup leiser als der Schuss und der Boss-Groll doppelt so laut wie alles
# andere. Jetzt wird jeder Klang nach dem Bau auf einen RMS-Zielwert geregelt
# und die Spitze gedeckelt.
const SFX_TARGET_DB := {
	"shoot": -15.0, "shotgun": -15.0, "machine": -15.0,
	"hit": -14.0, "kill": -12.0, "hurt": -11.0,
	"pickup": -16.0,
	"chest": -15.0, "chest_lock": -15.0, "chest_tick": -15.0, "chest_tick_slow": -15.0,
	"chest_land": -14.0, "chest_open_standard": -13.0, "chest_open_silver": -12.0,
	"chest_open_premium": -11.0,
	"chest_win_common": -14.0, "chest_win_rare": -13.0, "chest_none": -15.0,
	"chest_win_epic": -9.0, "chest_win_legendary": -9.0,
	"slot_spin": -15.0, "slot_stop": -14.0, "slot_win": -9.0, "slot_jackpot": -8.0,
	"levelup": -9.0,
	# v1.81 (B3): boss/death waren mit -8 dB (nach Trim -0,5 dB) lauter als die
	# Musik (-10,5 dB RMS bei Regler 100 %) und liefen dauerhaft in den
	# Spitzendeckel. Neuer Zielpegel liegt unter der Musik.
	"boss": -11.0, "death": -12.0,
}
const SFX_PEAK_LIMIT_DB := -1.0          # keine Spitze ueber -1 dBFS
# v1.81 (B3): Einzelne Klaenge brauchen einen eigenen Spitzendeckel, sonst
# bestimmt der Deckel den Pegel und der Klang wird "so laut wie moeglich".
const SFX_PEAK_DB_PER_KEY := {
	"boss": -3.0, "death": -4.0, "levelup": -3.0,
	"chest_win_legendary": -3.0, "slot_jackpot": -3.0,
}
# v1.73 (D1/D2): Der Nutzer hoert das Spiel als zu leise, auch bei Regler 100 %.
# Vorher: Musik-RMS -20,5 dBFS und SFX mit -8 dB Pool-Absenkung (effektiv
# ~-23 dBFS). Jetzt: Musik -13 dBFS, SFX-Ziele +5 dB, Pool nur -2 dB - der
# Spitzendeckel bleibt der Master-Limiter (ceiling -0,5 dB).
const SFX_TRIM_DB := 7.5          # v1.76: 5,0 -> 7,5


# ---------------- P5: Todessound ----------------

var _death_player: AudioStreamPlayer = null
var _death_stream: AudioStreamWAV = null


func play_death() -> void:
	# P5.1: eigener 2,0-s-Jingle auf eigenem Player (-4 dB, also 4 dB lauter
	# als der SFX-Standard -8 dB). P5.2: Musik auf -24 dB absenken.
	if _death_stream == null:
		_death_stream = _gen_death_jingle()
	var gespielt: bool = false
	if _death_player != null and _core.sfx_on and not _core.muted:
		_death_player.stream = _death_stream
		_death_player.volume_db = -4.0
		_death_player.play()
		gespielt = true
	_core.set_music_ducked(true)
	print("[SFX][TOD] dauer=2.00s db=-4.0 eigener_player=true musik=%.1f sfx_aus=%s gespielt=%s" % [
		_core.MUSIC_DUCK_DB, str(not _core.sfx_on or _core.muted), str(gespielt)])


func _gen_death_jingle() -> AudioStreamWAV:
	# 2,0 s absteigender Sweep + Ausklang (zwei Stimmen, tief nach tief)
	var rate: int = SAMPLE_RATE
	var n: int = int(rate * 2.0)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t: float = float(i) / float(rate)
		var p: float = t / 2.0
		var f0: float = 420.0 * pow(0.16, p)
		var f1: float = 210.0 * pow(0.16, p)
		var env: float = pow(1.0 - p, 1.6)
		var s: float = sin(TAU * f0 * t) * 0.32 * env
		s += sin(TAU * f1 * t) * 0.26 * env
		s += sin(TAU * f0 * 0.5 * t) * 0.10 * env
		# kurzer Nachhall-Ausklang in den letzten 300 ms
		if p > 0.85:
			s *= 1.0 - (p - 0.85) / 0.15
		data.encode_s16(i * 2, int(clampf(s * 30000.0, -32768.0, 32767.0)))
	var wav := AudioStreamWAV.new()
	wav.data = data
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	return wav

func play(name: String) -> void:
	if _core.muted or not _core.sfx_on:
		return
	# v1.43 (S6.2): Vor dem Boot-Ende fehlende Klaenge synchron nachziehen
	if not _streams.has(name) and not sfx_done:
		sfx_force()
	if not _streams.has(name):
		# Runde 136 (G): kein stilles Schweigen mehr - ein fehlender Key wird
		# gemeldet, sonst sucht man den Ton im falschen Modul.
		if not _missing_logged.has(name):
			_missing_logged[name] = true
			print("[SND][FEHLER] key=%s fehlt" % name)
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[name]
			p.play()
			_log_play(name)
			return
	# Alle belegt -> naechsten ueberschreiben
	_pool[0].stream = _streams[name]
	_pool[0].play()
	_log_play(name)

var _missing_logged: Dictionary = {}

func _log_play(name: String) -> void:
	# Nur die Kistenkette wird protokolliert - Schuesse/Kills wuerden das Log
	# mit hunderten Zeilen fluten und die Belegzeilen unlesbar machen.
	if name.begins_with("chest"):
		print("[SND] %s" % name)

func _build_streams():
	# v1.43 (S6.2): Die Klaenge werden NICHT mehr hier am Stueck gerechnet,
	# sondern als Haeppchen-Liste vorbereitet. Der Boot-Loader arbeitet sie ab.
	_sfx_queue = _sfx_steps()
	_sfx_boot_start = Time.get_ticks_msec()
	print("[SND][BANK] bereit schritte=%d (Haeppchen-Bau)" % _sfx_queue.size())


func _sfx_steps() -> Array:
	var out: Array = []
	var put := func(n: String, f: Callable) -> void:
		out.append({ "name": n, "fn": f })
	put.call("shoot", func() -> void:
		_streams["shoot"] = _gen_sweep(900.0, 200.0, 0.08, "square", 0.5))
	put.call("shotgun", func() -> void:
		_streams["shotgun"] = _gen_noise(0.14, 0.6))
	put.call("machine", func() -> void:
		_streams["machine"] = _gen_sweep(700.0, 400.0, 0.04, "square", 0.35))
	put.call("hit", func() -> void:
		_streams["hit"] = _gen_sweep(300.0, 120.0, 0.07, "saw", 0.5))
	put.call("kill", func() -> void:
		_streams["kill"] = _gen_sweep(500.0, 150.0, 0.12, "square", 0.5))
	put.call("pickup", func() -> void:
		_streams["pickup"] = _gen_sweep(500.0, 1100.0, 0.12, "sine", 0.6))
	put.call("hurt", func() -> void:
		_streams["hurt"] = _gen_sweep(200.0, 60.0, 0.25, "saw", 0.7))
	put.call("chest", func() -> void:
		_streams["chest"] = _gen_sweep(150.0, 400.0, 0.3, "sine", 0.5))
	# Runde 136 (G1): Kiste klingt in Phasen.
	put.call("chest_lock", func() -> void:
		_streams["chest_lock"] = _gen_ratchet(0.35, 9, 0.26))
	put.call("chest_open_standard", func() -> void:
		_streams["chest_open_standard"] = _gen_chest_open(0.45, 0.85, false))
	put.call("chest_open_silver", func() -> void:
		_streams["chest_open_silver"] = _gen_chest_open(0.45, 1.10, false))
	put.call("chest_open_premium", func() -> void:
		_streams["chest_open_premium"] = _gen_chest_open(0.45, 1.35, true))
	put.call("chest_tick", func() -> void:
		_streams["chest_tick"] = _gen_tick(1.0, 0.16, 0.03)
		_streams["chest_tick_slow"] = _gen_tick(0.5, 0.16, 0.03))
	put.call("chest_land", func() -> void:
		_streams["chest_land"] = _gen_land(0.60))
	put.call("chest_wins_a", func() -> void:
		_streams["chest_win_common"] = _gen_arp([587.33, 880.0], 0.11, "sine", 0.42)
		_streams["chest_win_rare"] = _gen_arp([587.33, 739.99, 987.77], 0.10, "sine", 0.45))
	put.call("chest_wins_b", func() -> void:
		_streams["chest_win_epic"] = _gen_arp([523.25, 659.25, 783.99, 1046.5], 0.09, "sine", 0.50)
		_streams["chest_win_legendary"] = _gen_fanfare_cymbal(0.80, 0.55)
		_streams["chest_none"] = _gen_arp([392.0, 261.63], 0.15, "sine", 0.34))
	put.call("slot_spin", func() -> void:
		_streams["slot_spin"] = _gen_ratchet(0.38, 16, 0.30))
	put.call("slot_stop", func() -> void:
		_streams["slot_stop"] = _gen_clunk(0.65)
		_streams["slot_win"] = _gen_arp([659.25, 830.61, 1108.73], 0.085, "sine", 0.55))
	put.call("slot_jackpot", func() -> void:
		_streams["slot_jackpot"] = _gen_fanfare(0.62))
	put.call("levelup", func() -> void:
		_streams["levelup"] = _gen_chord([523.0, 659.0, 784.0, 1046.0], 0.5))
	put.call("boss", func() -> void:
		# v1.81 (B2): Ersatz fuer _gen_sweep(90, 40, 0.8, "saw", 0.9).
		# Der alte Klang war ein ungefilterter Saegezahn-Sweep: Grundton 40-90 Hz
		# (auf dem Handylautsprecher nicht hörbar), Oberwellen falten sich bei
		# 22 kHz zurueck (Aliasing) und das Ende riss ab -> "verbuggt".
		_streams["boss"] = _gen_boss_sting())
	put.call("death", func() -> void:
		_streams["death"] = _gen_sweep(400.0, 50.0, 1.2, "square", 0.7))
	return out


# Baut EINEN Klang. Rueckgabe true = alle fertig.
func sfx_next() -> bool:
	if _sfx_queue.is_empty():
		if not sfx_done:
			sfx_done = true
			print("[SND][BANK] fertig streams=%d bauzeit_ms=%d" % [
				_streams.size(), Time.get_ticks_msec() - _sfx_boot_start])
		return true
	var s: Dictionary = _sfx_queue.pop_front()
	var t0: int = Time.get_ticks_msec()
	(s["fn"] as Callable).call()
	# v1.45 (T1/T2): direkt nach dem Bau auf den Zielpegel regeln (bleibt im
	# Boot-Haeppchen, kostet je Klang wenige Millisekunden).
	_normalize_new_streams()
	_sfx_last_step_ms = Time.get_ticks_msec() - t0
	print("[SND][STEP] %s ms=%d rest=%d" % [str(s["name"]), _sfx_last_step_ms, _sfx_queue.size()])
	return _sfx_queue.is_empty()


var _normalized: Dictionary = {}      # v1.45 (T): schon geregelte Klaenge
var _sfx_pegel: Dictionary = {}       # key -> {rms, peak, ziel} fuer den Beleg


func _normalize_new_streams() -> void:
	# Alle Streams, die seit dem letzten Schritt dazugekommen sind, auf ihren
	# Zielpegel regeln. Der Zielwert steht in SFX_TARGET_DB; fehlt ein Key,
	# gilt der Standard (UI-Pegel) - und das wird geloggt, nie still.
	for key in _streams.keys():
		var k: String = str(key)
		if _normalized.has(k):
			continue
		var wav: AudioStreamWAV = _streams[key]
		if wav == null:
			continue
		var ziel: float = float(SFX_TARGET_DB.get(k, -15.0)) + SFX_TRIM_DB
		if not SFX_TARGET_DB.has(k):
			print("[SND][ZIEL] FEHLER: kein Ziel fuer key=%s - nehme %.1f dB" % [k, ziel])
		var deckel: float = float(SFX_PEAK_DB_PER_KEY.get(k, SFX_PEAK_LIMIT_DB))
		_streams[k] = _normalize_wav(wav, ziel, deckel, k)
		_normalized[k] = true


# Regelt einen Klang auf einen RMS-Zielwert. Die Spitze wird gedeckelt -
# dadurch wird ein sehr perkussiver Klang notfalls leiser als sein Ziel, statt
# zu clippen. Rueckgabe: neuer AudioStreamWAV (Original bleibt unberuehrt).
func _normalize_wav(wav: AudioStreamWAV, ziel_db: float, peak_db: float, key: String) -> AudioStreamWAV:
	var d: PackedByteArray = wav.data
	var n: int = d.size() / 2
	if n <= 0:
		return wav
	var sq: float = 0.0
	var peak: int = 0
	for i in range(n):
		var v: int = d.decode_s16(i * 2)
		sq += float(v) * float(v)
		var a: int = absi(v)
		if a > peak:
			peak = a
	var rms: float = sqrt(sq / float(n))
	if rms <= 0.0:
		print("[SND][PEGEL] key=%s rms=-140.0db peak=-140.0db ziel=%.1fdb still=true" % [key, ziel_db])
		return wav
	var scale: float = (pow(10.0, ziel_db / 20.0) * 32767.0) / rms
	var peak_lim: float = pow(10.0, peak_db / 20.0) * 32767.0
	if float(peak) * scale > peak_lim and peak > 0:
		scale = peak_lim / float(peak)
	var out := PackedByteArray()
	out.resize(d.size())
	var clips: int = 0
	var sq2: float = 0.0
	var peak2: int = 0
	for i in range(n):
		var v2: int = int(round(float(d.decode_s16(i * 2)) * scale))
		if v2 > 32767:
			v2 = 32767
			clips += 1
		elif v2 < -32768:
			v2 = -32768
			clips += 1
		out.encode_s16(i * 2, v2)
		sq2 += float(v2) * float(v2)
		var a2: int = absi(v2)
		if a2 > peak2:
			peak2 = a2
	var w := AudioStreamWAV.new()
	w.data = out
	w.format = wav.format
	w.mix_rate = wav.mix_rate
	w.stereo = wav.stereo
	var rms2: float = sqrt(sq2 / float(n))
	var rms_db: float = SoundManager._db(rms2 / 32767.0)
	var peak2_db: float = SoundManager._db(float(peak2) / 32767.0)
	_sfx_pegel[key] = { "rms": rms_db, "peak": peak2_db, "ziel": ziel_db, "clips": clips }
	print("[SND][PEGEL] key=%s rms=%.1fdb peak=%.1fdb ziel=%.1fdb skalierung=%.2f geclippt=%d" % [
		key, rms_db, peak2_db, ziel_db, scale, clips])
	return w


func sfx_remaining() -> int:
	return _sfx_queue.size()


func sfx_force() -> void:
	while not sfx_next():
		pass

func _gen_chest_open(dur: float, pitch: float, shine: bool) -> AudioStreamWAV:
	# Deckel auf: dumpfer Knall + Luft. pitch hebt die Kistenstufe an,
	# shine legt einen kurzen Glanz darueber (nur premium).
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	var lp := 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(200.0, 70.0, t) * pitch
		phase += TAU * f / float(SAMPLE_RATE)
		var thump: float = sin(phase) * pow(1.0 - t, 3.0)
		var noise: float = randf() * 2.0 - 1.0
		lp = lerpf(lp, noise, 0.35)
		var air: float = lp * pow(1.0 - t, 1.2) * 0.55
		var s2: float = thump * 0.85 + air
		if shine:
			s2 += sin(TAU * 2400.0 * float(i) / float(SAMPLE_RATE)) * pow(1.0 - t, 4.0) * 0.30
		data.encode_s16(i * 2, int(clampf(s2 * 0.58 * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_tick(pitch: float, vol: float, dur: float) -> AudioStreamWAV:
	# Trockener Klick fuer das Laufband. pitch 0.5 = halbe Tonhoehe, damit man
	# das Langsamerwerden hoert.
	var n := int(SAMPLE_RATE * maxf(0.02, dur))
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t: float = float(i) / float(n)
		var noise: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 8.0) * 0.8
		var ping: float = sin(TAU * 1400.0 * pitch * float(i) / float(SAMPLE_RATE)) * pow(1.0 - t, 12.0) * 0.5
		data.encode_s16(i * 2, int(clampf((noise + ping) * vol * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_land(vol: float) -> AudioStreamWAV:
	# Einrasten: sattes "Klack" + kurzer Bass, 0,2 s
	var dur := 0.20
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var f: float = lerpf(180.0, 48.0, t)
		phase += TAU * f / float(SAMPLE_RATE)
		var body: float = sin(phase) * pow(1.0 - t, 2.0)
		var bass: float = sin(TAU * 58.0 * float(i) / float(SAMPLE_RATE)) * pow(1.0 - t, 3.0) * 0.35
		var crack: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 10.0) * 0.45
		data.encode_s16(i * 2, int(clampf((body * 0.7 + bass + crack) * vol * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_fanfare_cymbal(dur: float, vol: float) -> AudioStreamWAV:
	# Legendär: 4 aufsteigende Toene, darunter ein Becken, das lange ausklingt.
	var freqs: Array = [523.25, 659.25, 783.99, 1046.5]
	var per: int = int(SAMPLE_RATE * 0.14)
	var n: int = int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var s2 := 0.0
		var k: int = i / per
		if k < freqs.size():
			var local: int = i - k * per
			var t2: float = float(local) / float(per)
			var ph: float = TAU * float(freqs[k]) * float(local) / float(SAMPLE_RATE)
			s2 += (sin(ph) + sin(ph * 2.0) * 0.30) * pow(1.0 - t2, 1.6) * 0.55
		var t: float = float(i) / float(n)
		if t > 0.40:
			var ct: float = (t - 0.40) / 0.60
			s2 += (randf() * 2.0 - 1.0) * pow(1.0 - ct, 2.2) * 0.35
		data.encode_s16(i * 2, int(clampf(s2 * vol * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_ratchet(dur: float, clicks: int, vol: float) -> AudioStreamWAV:
	# Mechanisches Ratscheln: kurze Klicks mit Koerper + tiefem Brummen
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var step: int = maxi(1, int(float(n) / float(clicks)))
	for i in range(n):
		var t: float = float(i) / float(n)
		var in_click: int = i % step
		var env_click: float = pow(1.0 - float(in_click) / float(step), 6.0)
		var noise: float = randf() * 2.0 - 1.0
		var hum: float = sin(TAU * 90.0 * float(i) / float(SAMPLE_RATE)) * 0.25
		var s2: float = (noise * env_click * 0.9 + hum) * vol * (1.0 - t * 0.25)
		data.encode_s16(i * 2, int(clampf(s2 * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_clunk(vol: float) -> AudioStreamWAV:
	# Satter mechanischer Anschlag: tiefer Ton + kurzer Knack
	var dur := 0.22
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var freq: float = lerpf(140.0, 55.0, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var body: float = sin(phase) * pow(1.0 - t, 2.2)
		var crack: float = (randf() * 2.0 - 1.0) * pow(1.0 - t, 14.0) * 0.5
		var s2: float = (body + crack) * vol
		data.encode_s16(i * 2, int(clampf(s2 * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_arp(freqs: Array, note_dur: float, type: String, vol: float) -> AudioStreamWAV:
	# Tonfolge (Muenzen klingeln) - jede Note mit eigenem Ausklingen
	var per_note: int = int(SAMPLE_RATE * note_dur)
	var n: int = per_note * freqs.size()
	var data := PackedByteArray()
	data.resize(n * 2)
	for k in range(freqs.size()):
		var f: float = float(freqs[k])
		var phase := 0.0
		for i in range(per_note):
			var t: float = float(i) / float(per_note)
			phase += TAU * f / float(SAMPLE_RATE)
			var s2 := 0.0
			match type:
				"sine": s2 = sin(phase)
				"square": s2 = 1.0 if sin(phase) >= 0.0 else -1.0
				_: s2 = 2.0 * fmod(phase / TAU, 1.0) - 1.0
			# zwei Oberschwingungen fuer Glockenklang
			s2 = s2 + sin(phase * 2.0) * 0.35 + sin(phase * 3.0) * 0.15
			var env: float = pow(1.0 - t, 2.0)
			data.encode_s16((k * per_note + i) * 2, int(clampf(s2 * vol * env * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)


func _gen_fanfare(vol: float) -> AudioStreamWAV:
	# Jackpot: aufsteigende Akkorde, lauter und laenger
	var notes: Array = [523.25, 659.25, 783.99, 1046.5, 1318.5]
	return _gen_arp(notes, 0.11, "sine", vol)


func _gen_boss_sting() -> AudioStreamWAV:
	# v1.81 (B2): Boss-Sting statt Saegezahn-Sweep.
	# Drei Schichten, alle mit Huellkurve, alles auf 0 auslaufend:
	#   1. Sub-Sinus 78 -> 42 Hz  (Gewicht, auf dem Geraet kaum hoerbar)
	#   2. zwei verstimmte Saegezaehne, Tiefpass 700 Hz (Koerper im Handy-Band,
	#      ohne Aliasing - der alte Klang hatte hier seine "kaputte" Kante)
	#   3. Rausch-Einschlag 140 ms + drei Metallteile (196/294/392 Hz) fuer den
	#      Lautsprecher, der unter 200 Hz nichts wiedergibt
	# Ende: 180 ms Cosinus-Ausblendung auf exakt 0 (kein Knacken).
	var rate: float = float(SAMPLE_RATE)
	var dur: float = 1.15
	var n: int = int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var angriff: float = 0.012 * rate
	var ausblenden: float = 0.180 * rate
	var phase_sub: float = 0.0
	var phase_a: float = 0.0
	var phase_b: float = 0.0
	var lp_a: float = 0.0
	var lp_b: float = 0.0
	var lp_n: float = 0.0
	# Ein-Pol-Tiefpass, Grenzfrequenz 2500 Hz (Grundton 116 Hz, Oberwellen hoerbar)
	var a_lp: float = 1.0 - exp(-TAU * 2500.0 / rate)
	var a_lp_n: float = 1.0 - exp(-TAU * 1200.0 / rate)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261122
	for i in range(n):
		var t: float = float(i) / rate
		var p: float = t / dur
		# Huellkurve: schneller Angriff, langes Abklingen, hartes Ausblenden
		var env: float = 1.0
		if float(i) < angriff:
			env = float(i) / angriff
		var env_rest: float = pow(1.0 - p, 1.35)
		env *= env_rest
		var rest: float = float(n - i)
		if rest < ausblenden:
			env *= 0.5 - 0.5 * cos(PI * rest / ausblenden)
		# 1) Sub
		var f_sub: float = 90.0 * pow(45.0 / 90.0, p)
		phase_sub += TAU * f_sub / rate
		var s: float = sin(phase_sub) * 0.10
		# 2) Saegezaehne (verstimmt), tiefpassgefiltert -> keine Faltung
		var f_a: float = 116.0 + 5.0 * sin(TAU * 5.0 * t)
		var f_b: float = 119.0 - 3.5 * sin(TAU * 4.3 * t)
		phase_a = fmod(phase_a + TAU * f_a / rate, TAU)
		phase_b = fmod(phase_b + TAU * f_b / rate, TAU)
		var saw_a: float = 2.0 * (phase_a / TAU) - 1.0
		var saw_b: float = 2.0 * (phase_b / TAU) - 1.0
		lp_a += a_lp * (saw_a - lp_a)
		lp_b += a_lp * (saw_b - lp_b)
		s += (lp_a + lp_b) * 0.55
		# 3) Einschlag + Metallteile
		if t < 0.14:
			var nz: float = rng.randf_range(-1.0, 1.0) * pow(1.0 - t / 0.14, 2.2)
			lp_n += a_lp_n * (nz - lp_n)
			s += lp_n * 0.60
		var tail: float = exp(-3.5 * t)
		s += sin(TAU * 233.0 * t) * 0.18 * tail
		s += sin(TAU * 349.0 * t) * 0.13 * tail
		s += sin(TAU * 466.0 * t) * 0.10 * tail
		s += sin(TAU * 699.0 * t) * 0.07 * tail
		# v1.81 (B2): weiche Saettigung drueckt die Spitze und hebt den RMS -
		# bei gleichem Spitzendeckel klingt der Sting voller statt nur laut.
		s = tanh(2.0 * s)
		var sample: int = int(clampf(s * env * 24000.0, -32000.0, 32000.0))
		data.encode_s16(i * 2, sample)
	print("[SND][BOSS] sting=true dauer=%.2fs schichten=3 grundton=116hz tiefpass=2500hz ende_null=true" % dur)
	return _make_wav(data)


func _gen_sweep(f0: float, f1: float, dur: float, type: String, vol: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var freq := lerpf(f0, f1, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var s := 0.0
		match type:
			"sine":
				s = sin(phase)
			"square":
				s = 1.0 if sin(phase) >= 0.0 else -1.0
			"saw":
				s = 2.0 * fmod(phase / TAU, 1.0) - 1.0
		# Ausklingende Huellkuurve
		var env := pow(1.0 - t, 1.6)
		var sample := int(clampf(s * vol * env * 32767.0, -32768.0, 32767.0))
		data.encode_s16(i * 2, sample)
	return _make_wav(data)

func _gen_noise(dur: float, vol: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(n)
		var s := (randf() * 2.0 - 1.0) * pow(1.0 - t, 2.0) * vol
		data.encode_s16(i * 2, int(clampf(s * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)

func _gen_chord(freqs: Array, dur: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(n)
		var s := 0.0
		for f in freqs:
			s += sin(TAU * f * t * (1.0 + t * 0.5))
		s = s / float(freqs.size()) * pow(1.0 - t, 1.3) * 0.6
		data.encode_s16(i * 2, int(clampf(s * 32767.0, -32768.0, 32767.0)))
	return _make_wav(data)

func _make_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.data = data
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	return wav