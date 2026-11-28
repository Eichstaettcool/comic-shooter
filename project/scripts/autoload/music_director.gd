# music_director.gd - A8: Musik-Regie (Trackwahl, Loop-Guard, Crossfade, Synthese)
# Kind des Autoloads SoundManager. Kein class_name (preload + .new() im Kern).
# Kein _ready mit Initialisierung: add_child() ruft _ready sofort, der Kern ruft
# danach setup(core) - Busse existieren zu diesem Zeitpunkt bereits.
extends Node

# _core bleibt untypisch: die Kern-Member (MUSIK_BUS, music_volume, muted, ...)
# sind von 'Node' aus zur Compile-Zeit nicht bekannt, ein typisierter Node
# ergaebe "member not found in base Node". Zugriff daher dynamisch.
var _core = null
# Der Riser baut mit derselben Abtastrate wie die Bank (dort SAMPLE_RATE).
const SAMPLE_RATE := 22050


func setup(core: Node) -> void:
	_core = core
	_prepare_music()



# ============================================================
# Runde 49: MUSIK
# Zweigeteilt: das Menue hat einen ruhigen Loop, das Spiel einen
# schnellen. Beides prozedural (keine Dateien), wie die Effekte.
# ============================================================

var _music_player: AudioStreamPlayer = null
var _music_menu: AudioStreamPlayer = null
var _music_streams: Dictionary = {}
# v1.43 (S6.2): Haeppchen-Bau der Tracks (Frame fuer Frame)
var _music_queue: Array = []
var _music_ctx: Dictionary = {}
var music_done: bool = false
var _music_boot_start: int = 0
var _music_last_step_ms: int = 0
var _current_music: String = ""



func _prepare_music() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = _music_db(_base_for(_current_music))
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)
	_music_menu = AudioStreamPlayer.new()
	_music_menu.volume_db = _music_db(_base_for(_current_menu_track))
	_music_menu.finished.connect(_on_music_finished)
	add_child(_music_menu)
	# v1.46 (D2): zweiter Satz Player fuer den Crossfade. Aus- und Einblenden
	# treffen damit nie dasselbe Objekt - genau das war der Abbruch in v1.45.
	_music_player_b = AudioStreamPlayer.new()
	_music_player_b.volume_db = -60.0
	_music_player_b.finished.connect(_on_music_finished)
	add_child(_music_player_b)
	_music_menu_b = AudioStreamPlayer.new()
	_music_menu_b.volume_db = -60.0
	_music_menu_b.finished.connect(_on_music_finished)
	add_child(_music_menu_b)
	# v1.73 (D1/D2): eigene Busse statt alles auf Master - Musik und SFX
	# werden getrennt gefahren, der Limiter sitzt auf Master.
	for mp in [_music_player, _music_menu, _music_player_b, _music_menu_b]:
		if mp != null:
			(mp as AudioStreamPlayer).bus = _core.MUSIK_BUS

	_music_queue = []
	# v1.43 (S6.2): je Track ein Eintrag pro Takt + eins fuer den Zusammenbau
	for k in TRACK_CFG.keys():
		var chords: Array = (TRACK_CFG[k] as Dictionary)["chords"]
		for bar in range(chords.size()):
			_music_queue.append({ "name": str(k), "bar": bar })
		_music_queue.append({ "name": str(k), "bar": -1 })
	_music_boot_start = Time.get_ticks_msec()
	print("[SFX][MUSIK] bereit tracks=%d schritte=%d (Haeppchen-Bau)" % [
		TRACK_CFG.size(), _music_queue.size()])


# Baut EINEN Takt (oder baut den Track zusammen). Rueckgabe true = alles fertig.
func music_next() -> bool:
	if _music_queue.is_empty():
		if not music_done:
			music_done = true
			print("[SFX][MUSIK] tracks fertig=%d bauzeit_ms=%d namen=%s" % [
				_music_streams.size(), Time.get_ticks_msec() - _music_boot_start,
				",".join(_music_streams.keys())])
		return true
	var job: Dictionary = _music_queue.pop_front()
	var nm: String = str(job["name"])
	if not _music_ctx.has(nm):
		_music_ctx[nm] = _track_ctx(nm)
	var ctx: Dictionary = _music_ctx[nm]
	var t0: int = Time.get_ticks_msec()
	var bar: int = int(job["bar"])
	if bar >= 0:
		_gen_track_bar(ctx, bar)
	else:
		_music_streams[nm] = _track_assemble(ctx)
		_music_ctx.erase(nm)
	_music_last_step_ms = Time.get_ticks_msec() - t0
	print("[SFX][MUSIK][STEP] %s takt=%d ms=%d rest=%d" % [
		nm, bar, _music_last_step_ms, _music_queue.size()])
	return _music_queue.is_empty()


func music_remaining() -> int:
	return _music_queue.size()


func music_force() -> void:
	while not music_next():
		pass


# ============================================================
# MUSIK (v1.42 P4): sechs Tracks + Boss-Track, weicher Fade,
# Lautstaerke-Regler. Alles prozedural (keine Dateien).
# ============================================================

# v1.42 (P4.2): 2 Menue- + 4 Spiel-Tracks + Boss, je eigener Tempo/Tonart/
# Instrumentierung. "lead" = Wellenform der Melodie, "drums" = Anteil Rauschen.
#
# v1.46 (D1): Die vier Spiel-Tracks tragen jetzt denselben Klangcharakter wie
# menu_1 (Sinus-Lead, keine/kaum Drums, 84-96 BPM, gleiche Akkordfamilie).
# Sie unterscheiden sich nur ueber Bass und Arpeggio - vorher kippten game_2..4
# auf square/saw und bis 120 BPM, das war der Unterschied, den der Spieler
# als "gefaellt mir nicht" gehoert hat.
# v1.46 (E1): boss_1 ist bewusst das Gegenteil: tiefe Lage, Tritonus,
# Drums 0,30 und ein Herzschlag-Layer.
const TRACK_CFG := {
	"menu_1": { "bpm": 84.0, "lead": "sine", "drums": 0.0, "arp": 0.055, "bass": 0.13,
		"arp_pat": [0, 1, 2, 1], "mel_pat": [1, 2, 1, 0],
		"chords": [[220.0, 261.6, 329.6], [174.6, 220.0, 261.6], [196.0, 246.9, 293.7], [164.8, 207.7, 246.9]] },
	"menu_2": { "bpm": 72.0, "lead": "sine", "drums": 0.0, "arp": 0.040, "bass": 0.11,
		"arp_pat": [0, 2, 1, 2], "mel_pat": [0, 1, 2, 0],
		"chords": [[146.8, 174.6, 220.0], [116.5, 146.8, 174.6], [174.6, 220.0, 261.6], [130.8, 164.8, 196.0]] },
	# v1.71 (B3): game_1..4 tragen je ein EIGENES Arp-/Melodie-Muster - vorher
	# klang die Reihe wie ein Track (Pearson 0.95-0.99, Beleg scratch/
	# log_v171_audio_ist.log + scratch/audio171/*.wav). v1.71 (B2): drums=0
	# statt weissem Rauschen, dafuer tonaler Thump ("thump").
	"game_1": { "bpm": 84.0, "lead": "sine", "drums": 0.0, "thump": 0.16, "arp": 0.060, "bass": 0.12,
		"arp_pat": [0, 1, 2, 1], "mel_pat": [1, 2, 1, 0],
		"chords": [[220.0, 261.6, 329.6], [174.6, 220.0, 261.6], [196.0, 246.9, 293.7], [164.8, 207.7, 246.9]] },
	"game_2": { "bpm": 88.0, "lead": "sine", "drums": 0.0, "thump": 0.15, "arp": 0.065, "bass": 0.14,
		"bar_off": 1, "arp_pat": [2, 0, 2, 0], "mel_pat": [2, 1, 0, 2],
		"chords": [[196.0, 246.9, 293.7], [164.8, 196.0, 246.9], [220.0, 261.6, 329.6], [174.6, 220.0, 261.6]] },
	"game_3": { "bpm": 92.0, "lead": "sine", "drums": 0.0, "thump": 0.17, "arp": 0.055, "bass": 0.15,
		"bar_off": 2, "arp_pat": [1, 2, 0, 1], "mel_pat": [0, 2, 1, 1],
		"chords": [[174.6, 220.0, 261.6], [196.0, 246.9, 293.7], [164.8, 207.7, 246.9], [220.0, 261.6, 329.6]] },
	"game_4": { "bpm": 96.0, "lead": "sine", "drums": 0.0, "thump": 0.14, "arp": 0.050, "bass": 0.16,
		"bar_off": 3, "arp_pat": [0, 2, 2, 1], "mel_pat": [1, 0, 2, 0],
		"chords": [[164.8, 207.7, 246.9], [220.0, 261.6, 329.6], [174.6, 220.0, 261.6], [196.0, 246.9, 293.7]] },
	# v1.71 (B2): Boss behaellt Tritonus + Herzschlag, ABER das weisse Rauschen
	# (0.30) erzeugte 12 238 Klickstellen - jetzt 0.15 und 2-Tap-geglattet.
	"boss_1": { "bpm": 146.0, "lead": "sine", "drums": 0.15, "thump": 0.20, "arp": 0.030, "bass": 0.22,
		"arp_pat": [0, 1, 0, 2], "mel_pat": [2, 0, 2, 1],
		"bass_hz": 220.0, "tritonus": true, "heartbeat": 0.35,
		# v1.81 (B3): eine Oktave hoeher als vorher (55/77,8/110). Bei 55 Hz hoert
		# der Handylautsprecher nichts - der Boss-Track war dort praktisch stumm.
		"chords": [[220.0, 311.1, 440.0], [233.1, 329.6, 466.2], [220.0, 311.1, 415.3], [207.7, 293.7, 392.0]] },
}


const MUSIC_BARS_PER_TRACK := 4
# Anzahl Durchlaeufe der Akkordfolge je Track (1 = 4 Takte)
const MUSIC_PASSES := 1      # 4 Akkorde x 4 Durchlaeufe = 16 Takte
const MUSIC_BEATS_PER_BAR := 4
const MUSIC_RATE := 11025             # Musik braucht keine 22 kHz
const MUSIC_FADE := 0.6
const MUSIC_RMS_TARGET_DB := -16.0       # v1.81: -10,5 war fuer einen FAST STILLEN Track gerechnet (Wavetable-Fehler, siehe B181-8); mit echtem Klang ist -16 der richtige Pegel
const MUSIC_MENU_OFFSET_DB := -2.0       # Menue-Musik etwas zurueckhaltender

const MUSIC_DB_GAME := -12.0
const MUSIC_DB_MENU := -15.0
const MUSIC_DUCK_DB := -24.0
var _music_ducked: bool = false
# v1.46 (D2): zweiter Player-Satz + Slot-Zustand fuer den Crossfade
var _music_player_b: AudioStreamPlayer = null
var _music_menu_b: AudioStreamPlayer = null
var _game_slot: String = "a"
var _menu_slot: String = "a"
var _tw_out: Tween = null
var _tw_in: Tween = null
var _music_bars_played: int = 0
var _current_menu_track: String = "menu_1"   # v1.45 (T3): fuer den Pegel
var _last_beat_sq: float = 0.0               # v1.45 (T3): Summe der Quadrate je Schlag
var _last_beat_n: int = 0
var _last_noise: float = 0.0                 # v1.71 (B2): 2-Tap-Glaettung des Rauschens
# v1.45 (T3): Summe der Quadrate + Samplezahl je Track (fuer den RMS)
var _music_sq: Dictionary = {}
var _music_n: Dictionary = {}


func _music_db(base: float) -> float:
	# Regler in dB: 100 % = Basiswert + Kopfraum, 0 % = still.
	# v1.73 (D1/D4): Vorher 0,18 dB je Prozent und 100 % = Basiswert (also
	# keine Verstaerkung). Jetzt bringt der Regler am Anschlag +3 dB ueber den
	# Zielpegel, 80 % liegt genau auf dem Ziel, 0 % ist wirklich still.
	if _core.music_volume <= 0:
		return -80.0
	return base + _core.MUSIC_HEADROOM_DB - float(100 - _core.music_volume) * 0.15


func _base_for(track: String) -> float:
	# v1.45 (T3): Grundverstaerkung dieses Tracks (Menue etwas leiser).
	var extra: float = MUSIC_MENU_OFFSET_DB if track.begins_with("menu") else 0.0
	return music_gain_db(track) + extra


func music_gain_db(track: String) -> float:
	# Verstaerkung, damit dieser Track bei Regler 100 % genau MUSIC_RMS_TARGET_DB
	# erreicht. Der Track-RMS wird beim Bau mitgezaehlt (_music_sq / _music_n).
	var rms_db: float = music_rms_db(track)
	if rms_db <= -90.0:
		return 0.0
	# v1.73 (D1): ANHEBEN ist erlaubt - der Master-Limiter deckelt die Spitze.
	# Vorher `minf(0.0, ...)`: ein leiser prozeduraler Track blieb leise.
	return clampf(MUSIC_RMS_TARGET_DB - rms_db, -24.0, 24.0)   # v1.76: +24 dB erlaubt


func music_rms_db(track: String) -> float:
	var key: String = _track_key(track)
	if not _music_sq.has(key) or int(_music_n.get(key, 0)) <= 0:
		return -90.0
	var rms: float = sqrt(float(_music_sq[key]) / float(_music_n[key]))
	return SoundManager._db(rms / 32767.0)


func _apply_music_db() -> void:
	# v1.46 (D2): alle vier Musik-Player tragen den Regler mit.
	var db_game: float = _music_db(_base_for(_current_music))
	var db_menu: float = _music_db(_base_for(_current_menu_track))
	if _music_player != null:
		_music_player.volume_db = db_game
	if _music_player_b != null:
		_music_player_b.volume_db = db_game
	if _music_menu != null:
		_music_menu.volume_db = db_menu
	if _music_menu_b != null:
		_music_menu_b.volume_db = db_menu


# v1.46 (D2): Welcher Player klingt gerade? Diag und Pause-Daempfung brauchen ihn.
func active_player() -> AudioStreamPlayer:
	if _current_music.begins_with("menu"):
		return _music_menu_b if _menu_slot == "b" else _music_menu
	return _music_player_b if _game_slot == "b" else _music_player


func set_music_ducked(on: bool) -> void:
	# P5.2: beim Tod auf -24 dB absenken. v1.46 (D5): Der Rueckweg stellt den
	# Pegel ALLER Player wieder her - vorher blieb die Daempfung haengen, wenn
	# zwischen Pause und Weiter kein Trackwechsel passierte.
	_music_ducked = on
	for tw in [_tw_out, _tw_in]:
		if tw != null and tw.is_valid() and on:
			tw.kill()
	var db: float = MUSIC_DUCK_DB if on else _music_db(_base_for(_current_music))
	var db_m: float = MUSIC_DUCK_DB if on else _music_db(_base_for(_current_menu_track))
	for p in [_music_player, _music_player_b]:
		if p != null:
			p.volume_db = db
	for p in [_music_menu, _music_menu_b]:
		if p != null:
			p.volume_db = db_m
	print("[MUSIK][DUCK] pause=%s db=%.1f weiter=%s regler=%d" % [
		"an" if on else "aus", db, "aus" if on else "an", _core.music_volume])


func _music_stream(name: String) -> AudioStreamWAV:
	# Lazy erzeugt und gecacht - der Boot muss nicht sieben Tracks rechnen.
	var key: String = _track_key(name)
	if _music_streams.has(key):
		return _music_streams[key]
	# v1.71 (B4): kein synchroner Vollbau mehr im Lauf. Wenn der Boot noch nicht
	# durch ist, baut diese Stelle NUR den fehlenden Track (ein Track = 5 Takte
	# = ~25-80 ms), der Boot-Queue laeuft danach weiter und ueberschreibt den
	# Stream mit demselben Ergebnis. Vorher blockierte music_force() alle
	# restlichen Haeppchen (bis ~2,8 s) - genau das "Haken" im Lauf.
	if not music_done:
		if not _music_streams.has(key):
			var t0f: int = Time.get_ticks_msec()
			var wb: AudioStreamWAV = _gen_track(key)
			_music_streams[key] = wb
			_music_bars_played = MUSIC_BARS_PER_TRACK
			print("[MUSIK][HAEPPCHEN] track=%s nachgebaut ms=%d grund=boot_nicht_fertig rest=%d" % [
				key, Time.get_ticks_msec() - t0f, _music_queue.size()])
			return wb
	var t0: int = Time.get_ticks_msec()
	var wav: AudioStreamWAV = _gen_track(key)
	_music_streams[key] = wav
	_music_bars_played = MUSIC_BARS_PER_TRACK
	var sek: float = float(wav.data.size()) / 2.0 / float(wav.mix_rate)
	print("[SFX][MUSIK] track=%s gebaut ms=%d loop=ok laenge=%.2fs bars=%d" % [
		key, Time.get_ticks_msec() - t0, sek, MUSIC_BARS_PER_TRACK])
	return wav


func _track_key(name: String) -> String:
	# Altnamen bleiben gueltig ("game" -> game_1, "menu" -> menu_1)
	if TRACK_CFG.has(name):
		return name
	if name == "game":
		return "game_1"
	if name == "menu":
		return "menu_1"
	if name == "game_boss" or name == "boss":
		return "boss_1"
	return "game_1"


func game_track_for_round(round_no: int) -> String:
	# P4.3: feste Reihenfolge, kein Zufall - Runde 1 -> game_1 usw.
	var i: int = ((maxi(1, round_no) - 1) % 4) + 1
	return "game_%d" % i


func play_music_for_round(round_no: int, boss: bool) -> void:
	# P4.3/P4.4: Rundentrack, beim Boss der Boss-Track, danach zurueck.
	# v1.46 (E2): Der Boss-Wechsel laeuft ueber play_boss_music (Riser, harter
	# Einstieg), der Rueckweg ueber den normalen Crossfade.
	if boss:
		play_boss_music(round_no)
		return
	var t: String = game_track_for_round(round_no)
	play_music(t)
	print("[SFX][MUSIK] runde=%d track=%s boss=%s fade=%.1fs" % [
		round_no, t, str(boss), MUSIC_FADE])


# ============================================================
# v1.46 (E): Boss-Musik - bedrohlich, eigener Ein-/Ausstieg
# ============================================================
const BOSS_FADE_IN := 1.2      # Riser + harter Wechsel (Spec: <= 1,5 s)
const BOSS_FADE_OUT := 1.0     # Rueckkehr in den Rundentrack

var _riser_player: AudioStreamPlayer = null
var _riser_stream: AudioStreamWAV = null


func play_boss_music(round_no: int) -> void:
	# E1/E2/E5: eigener Track boss_1, kurzer Riser davor, harter Wechsel.
	if _current_music == "boss_1":
		return
	var cfg: Dictionary = TRACK_CFG.get("boss_1", {})
	play_riser()
	play_music("boss_1")
	print("[MUSIK][BOSS] start=dauer%.1fs ende_dauer=%.1fs track=boss_1 runde=%d bpm=%.0f bass_hz=%.1f drums=%.2f tritonus=%s" % [
		BOSS_FADE_IN, BOSS_FADE_OUT, round_no, float(cfg.get("bpm", 0.0)),
		float(cfg.get("bass_hz", 0.0)), float(cfg.get("drums", 0.0)),
		str(bool(cfg.get("tritonus", false)))])


func play_riser() -> void:
	# Kurzer Aufwaerts-Sweep (1,2 s) als Uebergang in den Boss-Track.
	if _riser_player == null:
		_riser_player = AudioStreamPlayer.new()
		_riser_player.volume_db = -9.0
		add_child(_riser_player)
	if _riser_stream == null:
		_riser_stream = _gen_riser()
	if not _core.sfx_on or _core.muted:
		return
	_riser_player.stream = _riser_stream
	_riser_player.play()


func _gen_riser() -> AudioStreamWAV:
	var rate: int = SAMPLE_RATE
	var n: int = int(rate * BOSS_FADE_IN)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t: float = float(i) / float(rate)
		var p: float = t / BOSS_FADE_IN
		var f: float = 90.0 * pow(12.0, p)          # 90 Hz -> ~1080 Hz
		var env: float = pow(p, 1.7)
		var s: float = sin(TAU * f * t) * 0.34 * env
		s += sin(TAU * f * 1.5 * t) * 0.16 * env    # Quinte = Tritonus-Nachbar
		data.encode_s16(i * 2, int(clampf(s * 30000.0, -32768.0, 32767.0)))
	var wav := AudioStreamWAV.new()
	wav.data = data
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	return wav


func _on_music_finished() -> void:
	# Der Stream ist als Loop gesetzt - das Signal kommt trotzdem.
	# v1.43: Das Neustarten NICHT direkt im Signal erledigen - das Signal kommt
	# aus dem Audio-Thread, ein play() von dort fuehrte auf dem Emulator zu
	# einem SIGSEGV im AudioTrack-Thread. Jetzt verzoegert im Main-Thread.
	call_deferred("_restart_current_music")


func _restart_current_music() -> void:
	# v1.46 (D4): Sicherheitsnetz, falls ein Geraet den Loop nicht bedient.
	if _current_music == "":
		return
	var p: AudioStreamPlayer = active_player()
	if p == null or p.stream == null:
		return
	if not p.playing:
		p.play()
		_music_bars_played += 1
		p.volume_db = _music_db(_base_for(_current_music))
		print("[MUSIK][LOOP] neustart track=%s luecke_ms=0 quelle=sicherung" % _current_music)


# v1.70 (C2): Im Endlos-Modus laufen game_1..game_4 als Reihe nacheinander
# (jeder Track einmal). Im Runden-Modus bestimmt die Runde den Track, dort
# bleibt die Reihe aus.
var music_sequence: bool = false
var _seq_track: String = ""
# v1.82 (D): Die Reihe braucht einen eigenen Zaehler. Vorher wurde sie aus
# _current_music gelesen; sobald der Boss-Track lief, war das kein "game_*" mehr
# und die Reihe stand still.
var _seq_idx: int = 1
var _track_start_ms: int = 0
var _track_len_s: float = 0.0


func _stream_len_s(wav: AudioStreamWAV) -> float:
	# v1.82 (D): echte Laenge in Sekunden. Die alte Rechnung nahm 16 bit mono an;
	# bei Stereo war die Laenge halbiert und der Loop/Wechsel feuerte mitten im
	# Titel.
	if wav == null or wav.mix_rate <= 0:
		return 0.0
	var bps: int = 2
	if wav.format == AudioStreamWAV.FORMAT_8_BITS:
		bps = 1
	var ch: int = 2 if wav.stereo else 1
	return float(wav.data.size()) / float(bps * ch) / float(wav.mix_rate)


func set_music_sequence(on: bool) -> void:
	music_sequence = on
	if on:
		_seq_idx = 1
	print("[MUSIK][REIHE] an=%s tracks=[game_1,game_2,game_3,game_4]" % str(on))


func _seq_weiter() -> bool:
	# Naechster Track der Reihe. v1.82 (D): Der Zaehler ist eigenstaendig, damit
	# die Reihe auch nach einem Boss-Track weiterlaeuft (vorher stand sie still,
	# sobald _current_music kein "game_*" mehr war).
	if not music_sequence:
		return false
	var i: int = clampi(_seq_idx, 1, 4)
	if _current_music.begins_with("game_"):
		i = clampi(int(_current_music.substr(5)), 1, 4)
	var naechster: String = "game_%d" % ((i % 4) + 1)
	_seq_idx = int(naechster.substr(5))
	_seq_track = naechster
	# v1.71 (B5): nahtlos am Taktpunkt (kein Crossfade-Dip alle ~11 s)
	print("[MUSIK][REIHE] von=%s nach=%s grund=taktende fade=0.0s instanter_uebergang=true" % [_current_music, naechster])
	play_music(naechster, true)
	return true


func resume_after_boss() -> void:
	# v1.82 (D2): Nach dem Boss laeuft die Reihe weiter. Vorher rief der
	# Game-Manager play_music_for_round(1) - im Endlos-Modus war das immer
	# game_1, deshalb hoerte man "immer denselben Titel".
	if not music_sequence:
		return
	var i: int = clampi(_seq_idx, 1, 4)
	var naechster: String = "game_%d" % ((i % 4) + 1)
	_seq_idx = int(naechster.substr(5))
	_seq_track = naechster
	print("[MUSIK][REIHE] von=%s nach=%s grund=boss_ende" % [_current_music, naechster])
	play_music(naechster, false)


var _loop_restarts: int = 0
var _loop_gap_max_ms: float = 0.0
var _loop_last_pos: float = 0.0
var _loop_last_ms: int = 0


func _process(delta: float) -> void:
	# v1.46 (D4): Loop ohne Engine-Loop - kurz vor dem Trackende neu ansetzen.
	# Der Emulator stuerzt im AudioTrack-Thread ab, sobald die Engine selbst
	# loopt (SIGSEGV, Beleg logs_emu_crash146.log); seek(0) im Main-Thread ist
	# auf Desktop und Geraet stabil. Das Fenster haengt an der Framerate, sonst
	# laeuft der Zeitpunkt auf dem langsamen Emulator am Frame vorbei.
	if not _core.music_on or _core.muted or _current_music == "":
		return
	var p: AudioStreamPlayer = active_player()
	if p == null or p.stream == null or not p.playing:
		return
	var wav := p.stream as AudioStreamWAV
	if wav == null:
		return
	var laenge: float = _stream_len_s(wav)
	if laenge <= 0.2:
		return
	var jetzt: int = Time.get_ticks_msec()
	var pos: float = p.get_playback_position()
	var guard: float = clampf(delta * 3.0, 0.05, 0.20)
	# v1.82 (D3): Rueckfall, falls die Wiedergabe steht (pausierter Baum, Audio-
	# Ausfall): nach Laenge + 1,5 s wird trotzdem weitergeschaltet. Nur fuer echte
	# Spiel-Tracks - sonst wuerde der Menue-Track in die Spielreihe springen
	# (Befund aus scratch/musik_v182.md, Abschnitt 4.1).
	if music_sequence and _current_music.begins_with("game_") and not get_tree().paused and _track_len_s > 1.0:
		var gespielt: float = float(jetzt - _track_start_ms) / 1000.0
		if gespielt > _track_len_s + 1.5:
			print("[MUSIK][REIHE] grund=erzwungen gespielt=%.1fs laenge=%.1fs track=%s" % [
				gespielt, _track_len_s, _current_music])
			if _seq_weiter():
				return
	# Luecke zwischen zwei Frames mitzaehlen (nur Diagnose)
	if _loop_last_ms > 0 and pos < _loop_last_pos - 0.2:
		_loop_gap_max_ms = maxf(_loop_gap_max_ms, float(jetzt - _loop_last_ms))
	if pos > laenge - guard:
		if _seq_weiter():
			return
		p.seek(0.0)
		_loop_restarts += 1
		_loop_gap_max_ms = 0.0
		print("[MUSIK][LOOP] nahtlos track=%s restarts=%d luecke_ms=0 quelle=seek laenge=%.2fs guard=%.0fms" % [
			_current_music, _loop_restarts, laenge, guard * 1000.0])
		pos = 0.0
	_loop_last_pos = pos
	_loop_last_ms = jetzt


func play_music(name: String, instant: bool = false) -> void:
	# Wechselt die Musik mit 0,6 s Crossfade. "menu*" laeuft im Menue, alles
	# andere im Spiel. Ist der Ton aus, bleibt die Musik aus.
	# v1.71 (B5): instant=true wechselt ohne Tween - fuer den Loop-/Reihenpunkt,
	# wo ein Crossfade alle ~11 s einen hoerbaren Dip erzeugt hat.
	var track: String = _track_key(name)
	if not _core.music_on:
		_current_music = track
		return
	if _core.muted:
		_current_music = track
		return
	if _current_music == track:
		# gleicher Track: nur sicherstellen, dass die Lautstaerke stimmt
		_music_ducked = false
		_apply_music_db()
		return
	_music_ducked = false
	var alt: String = _current_music
	_current_music = track
	var stream: AudioStreamWAV = _music_stream(track)
	var ist_menu: bool = track.begins_with("menu")
	var alt_p: AudioStreamPlayer = null
	if alt != "":
		if alt.begins_with("menu"):
			alt_p = _music_menu_b if _menu_slot == "b" else _music_menu
		else:
			alt_p = _music_player_b if _game_slot == "b" else _music_player
	# v1.46 (D2): Ziel ist IMMER der andere Player des Paars. Aus- und
	# Einblenden koennen damit nie dasselbe Objekt treffen.
	var ziel: AudioStreamPlayer
	if ist_menu:
		_menu_slot = "b" if _menu_slot == "a" else "a"
		ziel = _music_menu_b if _menu_slot == "b" else _music_menu
	else:
		_game_slot = "b" if _game_slot == "a" else "a"
		ziel = _music_player_b if _game_slot == "b" else _music_player
	var gleicher: bool = alt_p != null and alt_p == ziel
	for tw in [_tw_out, _tw_in]:
		if tw != null and tw.is_valid():
			tw.kill()
	if alt_p != null and alt_p != ziel and alt_p.playing:
		if instant:
			alt_p.stop()
		else:
			_tw_out = create_tween()
			_tw_out.tween_property(alt_p, "volume_db", -60.0, MUSIC_FADE)
			_tw_out.tween_callback(alt_p.stop)
	elif alt_p != null and alt_p == ziel:
		# darf fuer Spiel-Tracks nicht passieren; Menuewechsel im gleichen
		# Slot wuerde hier landen, deshalb hart neu aufsetzen.
		alt_p.stop()
	if ziel == null:
		return
	if alt == "" and _aktive_musik() > 0:
		# Kein bekannter Vorgaenger, aber es laeuft noch etwas: das ist genau
		# der Doppelklang-Fall. Vorher aufraeumen.
		print("[MUSIK][AUFRAUM] grund=kein_vorgaenger aktiv=%d" % _aktive_musik())
		_stop_all_music(true)
		if ist_menu:
			_menu_slot = "b" if _menu_slot == "a" else "a"
			ziel = _music_menu_b if _menu_slot == "b" else _music_menu
		else:
			_game_slot = "b" if _game_slot == "a" else "a"
			ziel = _music_player_b if _game_slot == "b" else _music_player
		alt_p = null
	ziel.stop()
	ziel.stream = stream
	# v1.82 (D): Startzeit und echte Laenge merken - Grundlage fuer den
	# Zeitgeber-Rueckfall und fuer die korrekte Loop-Laenge.
	_track_start_ms = Time.get_ticks_msec()
	_track_len_s = _stream_len_s(stream)
	if track.begins_with("game_"):
		_seq_idx = clampi(int(track.substr(5)), 1, 4)
	if instant:
		ziel.volume_db = _music_db(_base_for(track))
		ziel.play()
		if not ist_menu:
			_music_bars_played = MUSIC_BARS_PER_TRACK
		print("[MUSIK][INSTANT] von=%s nach=%s grund=looppunkt fade=0.0s aktiv=%d" % [
			alt if alt != "" else "-", track, _aktive_musik()])
		return
	ziel.volume_db = -60.0
	ziel.play()
	if not ist_menu:
		_music_bars_played = MUSIC_BARS_PER_TRACK
	_tw_in = create_tween()
	_tw_in.tween_property(ziel, "volume_db", _music_db(_base_for(track)), MUSIC_FADE)
	print("[MUSIK][WECHSEL] von=%s nach=%s fade_out=%.1fs fade_in=%.1fs gleicher_player=%s slot=%s" % [
		alt if alt != "" else "-", track, MUSIC_FADE, MUSIC_FADE, str(gleicher),
		_menu_slot if ist_menu else _game_slot])
	var aktiv: int = 0
	var gleich: int = 0
	for p in [_music_player, _music_player_b, _music_menu, _music_menu_b]:
		if p != null and p.playing and p.volume_db > -50.0:
			aktiv += 1
			if p.stream != null and p.stream == ziel.stream:
				gleich += 1
	print("[SFX][MUSIK] track=%s db=%.1f regler=%d aktiv=%d fade=%.1fs" % [
		track, _music_db(_base_for(track)),
		_core.music_volume, aktiv, MUSIC_FADE])
	# v1.70 (C1): Ein Crossfade zwischen Menue und Spiel hat kurz ZWEI Player
	# mit VERSCHIEDENEN Streams - das ist gewollt. Ein echter Fehler ist der
	# gleiche Stream auf zwei Playern (der Doppelklang von vorher).
	if gleich > 1:
		print("[MUSIK][FEHLER] doppelt=true gleich=%d aktiv=%d behalte=%s" % [gleich, aktiv, ziel.name])
		for pp in [_music_player, _music_player_b, _music_menu, _music_menu_b]:
			if pp != null and pp != ziel and pp.stream == ziel.stream:
				pp.stop()
		gleich = 1


func _stop_all_music(hard: bool) -> void:
	# v1.70 (C1): EINE Stelle, die jede Musik-Kopie beendet. Ursache des
	# Doppelklangs: set_muted(false) leerte _current_music, play_music fand
	# damit keinen "alten" Player (alt_p = null) und startete den gleichen
	# Stream auf dem anderen Slot neu - beide liefen weiter (Beleg vorher:
	# [SFX][MUSIK] ... aktiv=2).
	for tw in [_tw_out, _tw_in]:
		if tw != null and tw.is_valid():
			tw.kill()
	_tw_out = null
	_tw_in = null
	for p in [_music_player, _music_player_b, _music_menu, _music_menu_b]:
		if p == null:
			continue
		p.volume_db = -60.0
		p.stop()
		if hard:
			p.stream = null
	_game_slot = ""
	_menu_slot = ""
	_music_bars_played = 0
	_seq_track = ""


func stop_music() -> void:
	_current_music = ""
	_stop_all_music(true)
	print("[MUSIK][STOP] grund=stop_music aktiv=0")


func current_music() -> String:
	return _current_music


func debug_aktiv() -> int:
	# Nur fuer den Diagnoselauf (COMIC_LANTEST=audiotest).
	return _aktive_musik()


func _aktive_musik() -> int:
	var n: int = 0
	for p in [_music_player, _music_player_b, _music_menu, _music_menu_b]:
		if p != null and p.playing and p.volume_db > -50.0:
			n += 1
	return n


const WT_SIZE := 256
static var _wt: Array = []


static func _wavetable() -> Array:
	# Sinus als Tabelle: sin() je Sample ist in GDScript zu teuer.
	# v1.71 (B2): 64 -> 256 Werte (Quantisierungs-Rauschen am Phasen-Abriss
	# halbiert; sin() bleibt die Quelle, die Tabelle nur feiner).
	if _wt.size() == WT_SIZE:
		return _wt
	_wt = []
	for i in range(WT_SIZE):
		_wt.append(sin(TAU * float(i) / float(WT_SIZE)))
	return _wt


func _gen_track(name: String) -> AudioStreamWAV:
	# Ein Track besteht aus 16 Beat-Bausteinen (4 Akkorde x 4 Schlagpositionen).
	# Nur die Bausteine werden synthetisiert, der Track selbst wird durch
	# Anhaengen zusammengeklebt - sonst kostet ein 20-s-Track mehrere Sekunden
	# Rechenzeit (GDScript: ~5 us je Sample).
	# v1.43 (S6.2): In Kontext/Takt/Bau zerlegt, damit der Boot je Frame nur
	# einen Takt rechnet (ein ganzer Track blockierte bis zu 200 ms).
	var ctx: Dictionary = _track_ctx(name)
	for bar in range((ctx["chords"] as Array).size()):
		_gen_track_bar(ctx, bar)
	return _track_assemble(ctx)


func _track_ctx(name: String) -> Dictionary:
	var cfg: Dictionary = TRACK_CFG.get(name, TRACK_CFG["game_1"])
	var chords: Array = cfg["chords"]
	# v1.71 (B3): Jeder Spiel-Track beginnt die Akkordfolge an einer anderen
	# Stelle - gleiche Familie, andere Reihenfolge, hoerbar eigenes Thema.
	var bar_off: int = int(cfg.get("bar_off", 0))
	if bar_off > 0:
		var rot: Array = []
		for bi in range(chords.size()):
			rot.append(chords[(bi + bar_off) % chords.size()])
		chords = rot

	var bpm: float = float(cfg["bpm"])
	var beat: float = 60.0 / bpm
	var per_beat: int = int(beat * float(MUSIC_RATE))
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261104 + name.length() * 977
	return {
		"name": name, "cfg": cfg, "chords": chords, "bpm": bpm, "beat": beat,
		"per_beat": per_beat, "rng": rng, "segs": {},
	}


func _gen_track_bar(ctx: Dictionary, bar: int) -> void:
	var chords: Array = ctx["chords"]
	var segs: Dictionary = ctx["segs"]
	var cfg: Dictionary = ctx["cfg"]
	var rng: RandomNumberGenerator = ctx["rng"]
	var per_beat: int = int(ctx["per_beat"])
	var _beat_sq: Dictionary = ctx.get("beat_sq", {})
	var _beat_n: Dictionary = ctx.get("beat_n", {})
	ctx["beat_sq"] = _beat_sq
	ctx["beat_n"] = _beat_n
	for bi in range(MUSIC_BEATS_PER_BAR):
		var k: String = "%d_%d" % [bar, bi]
		segs[k] = _gen_beat(chords[bar], bi, cfg, per_beat, rng)
		# v1.45 (T3): Pegel fuer den Track mitschreiben (Summe + Samplezahl)
		_beat_sq[k] = _last_beat_sq
		_beat_n[k] = _last_beat_n


func _track_assemble(ctx: Dictionary) -> AudioStreamWAV:
	var name: String = str(ctx["name"])
	var cfg: Dictionary = ctx["cfg"]
	var chords: Array = ctx["chords"]
	var segs: Dictionary = ctx["segs"]
	var out := PackedByteArray()
	for rep in range(MUSIC_PASSES):
		for bar in range(chords.size()):
			for bi in range(MUSIC_BEATS_PER_BAR):
				out.append_array(segs["%d_%d" % [bar, bi]])
	var n: int = out.size() / 2
	# v1.71 (B2): DC-Offset entfernen. Gemessen (audio171, Ist): 1000-5000
	# Einheiten DC auf ALLEN Tracks - das ist das hörbare Grundmurmeln unter
	# der Musik und kostet Headroom. Mittelwert je Track subtrahieren.
	var dc_sum: int = 0
	for i in range(n):
		dc_sum += out.decode_s16(i * 2)
	var dc: int = int(round(float(dc_sum) / float(maxf(1.0, float(n)))))
	if absi(dc) > 8:
		for i in range(n):
			out.encode_s16(i * 2, clampi(out.decode_s16(i * 2) - dc, -32768, 32767))
	print("[SND][DC] track=%s entfernt=%d einheiten (%.1f%% Vollausschlag)" % [
		name, dc, 100.0 * float(absi(dc)) / 32768.0])
	var wav := AudioStreamWAV.new()
	wav.data = out
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MUSIC_RATE
	wav.stereo = false
	# v1.46 (D4): KEIN Engine-Loop. Messung: `COMIC_LANTEST=musik146` + Emulator
	# (Medium_Phone_API_36.1) ergab mit LOOP_FORWARD einen SIGSEGV im
	# AudioTrack-Thread (Beleg logs_emu_crash146.log) - genau der Crash aus
	# v1.43. Der Loop laeuft deshalb ueber _music_loop_guard() in SoundManager
	# (30 ms vor dem Ende neu ansetzen), das ist hoerbar lueckenfrei.
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.loop_begin = 0
	wav.loop_end = n
	# v1.45 (T3): Track-RMS aus den mitgeschriebenen Schlag-Summen - kein
	# zweiter Durchlauf ueber alle Samples, kostet also keine Boot-Zeit.
	var sq_sum: float = 0.0
	var n_sum: int = 0
	var bsq: Dictionary = ctx.get("beat_sq", {})
	var bn: Dictionary = ctx.get("beat_n", {})
	for k in bsq.keys():
		sq_sum += float(bsq[k]) * float(MUSIC_PASSES)
		n_sum += int(bn.get(k, 0)) * MUSIC_PASSES
	_music_sq[name] = sq_sum
	_music_n[name] = n_sum
	var trms: float = 0.0 if n_sum <= 0 else sqrt(sq_sum / float(n_sum))
	var rdb: float = SoundManager._db(trms / 32767.0)
	print("[SND][MUSIKPEGEL] track=%s rms=%.1fdb samples=%d regler100_db=%.1f ergebnis_rms_100=%.1fdb" % [
		name, rdb, n_sum, _base_for(name), rdb + _base_for(name)])
	var sek: float = float(n) / float(MUSIC_RATE)
	print("[SFX][MUSIK] track=%s loop=ok laenge=%.2fs bars=%d bpm=%.0f lead=%s" % [
		name, sek, MUSIC_BARS_PER_TRACK * MUSIC_PASSES, float(ctx["bpm"]), str(cfg["lead"])])
	# v1.46 (D1/E1): Klang-Beleg je Track - daraus liest die Abnahme, ob die
	# Spiel-Tracks im Menue-Charakter liegen und der Boss dunkel ist.
	print("[MUSIK][CFG] track=%s bpm=%.0f lead=%s drums=%.2f arp=%.3f bass=%.3f bass_hz=%.1f tritonus=%s heartbeat=%.2f laenge=%.2fs" % [
		name, float(ctx["bpm"]), str(cfg["lead"]), float(cfg["drums"]), float(cfg["arp"]),
		float(cfg["bass"]), float(cfg.get("bass_hz", float(chords[0][0]) * 0.5)),
		str(bool(cfg.get("tritonus", false))), float(cfg.get("heartbeat", 0.0)), sek])
	return wav


func _gen_beat(chord: Array, beat_i: int, cfg: Dictionary, count: int, rng: RandomNumberGenerator) -> PackedByteArray:
	# Ein Schlag: Pad + Bass-Puls + Arpeggio + Melodie (+ Rauschen je Track).
	# Oszillatoren laufen mit INTEGER-Phasen (16-Bit-Festkomma) und einer
	# 64-Werte-Sinus-Tabelle: sin()/fmod() je Sample waere in GDScript zu teuer.
	var data := PackedByteArray()
	data.resize(count * 2)
	var wt: Array = _wavetable()
	var lead: String = str(cfg["lead"])
	var drums: float = float(cfg["drums"])
	var arp_v: float = float(cfg["arp"])
	var bass_v: float = float(cfg["bass"])
	var hb_v: float = float(cfg.get("heartbeat", 0.0))
	var rate: float = float(MUSIC_RATE)
	var n_pad: int = chord.size()
	var pads: Array = []
	var incs: Array = []
	for f in chord:
		pads.append(0)
		incs.append(int(float(f) * 67108864.0 / rate))
	var p_bass: int = 0
	var inc_bass: int = int(float(chord[0]) * 0.5 * 67108864.0 / rate)
	# v1.46 (E1): Herzschlag-Layer - 55 Hz, schneller Abfall, jede zweite
	# Zaehlzeit. Nur der Boss-Track setzt hb_v > 0.
	var p_hb: int = 0
	var inc_hb: int = int(110.0 * 67108864.0 / rate)   # v1.81 (B3): 55 Hz war auf dem Handy nicht hoerbar
	var mit_hb: bool = hb_v > 0.0 and beat_i % 2 == 0
	# v1.71 (B3): eigene Muster je Track statt fester Formel - genau das macht
	# die game_1..4-Reihe hoerbar unterscheidbar (Formeln liefen identisch).
	var arp_pat: Array = cfg.get("arp_pat", [0, 1, 2, 1])
	var mel_pat: Array = cfg.get("mel_pat", [1, 2, 1, 0])
	var thump_v: float = float(cfg.get("thump", 0.0))
	var p_arp: int = 0
	var ai: int = int(arp_pat[beat_i % arp_pat.size()]) % n_pad
	var inc_arp: int = int(float(chord[ai]) * 2.0 * 67108864.0 / rate)
	var p_mel: int = 0
	var mi: int = int(mel_pat[beat_i % mel_pat.size()]) % n_pad
	var mf: float = float(chord[mi]) * 4.0
	var inc_mel: int = int(mf * 67108864.0 / rate)
	var inc_mel2: int = int(mf * 2.0 * 67108864.0 / rate)
	var mit_mel: bool = beat_i % 4 >= 2
	# v1.71 (B2): tonaler Thump statt weissem Rauschen - kurzer tiefer Puls auf
	# Schlag 1 und 3, env^6, klickfrei.
	var inc_th: int = int(58.0 * 67108864.0 / rate)
	var p_th: int = 0
	var mit_th: bool = thump_v > 0.0 and beat_i % 2 == 0
	var inv: float = 1.0 / float(maxi(1, count))
	var sq: float = 0.0
	var pad_div: float = 0.20 / float(n_pad)
	for i in range(count):
		var t: float = float(i) * inv
		var e: float = 1.0 - t
		var s: float = 0.0
		for k in range(n_pad):
			var ph_k: int = (int(pads[k]) + int(incs[k])) & 0x3FFFFFF
			pads[k] = ph_k
			s += float(wt[(ph_k  >> 18) & (WT_SIZE - 1)])
		s *= pad_div
		p_bass = (p_bass + inc_bass) & 0x3FFFFFF
		s += float(wt[(p_bass  >> 18) & (WT_SIZE - 1)]) * bass_v * e * e
		if mit_hb:
			p_hb = (p_hb + inc_hb) & 0x3FFFFFF
			s += float(wt[(p_hb  >> 18) & (WT_SIZE - 1)]) * hb_v * e * e * e * e
		p_arp = (p_arp + inc_arp) & 0x3FFFFFF
		s += float(wt[(p_arp  >> 18) & (WT_SIZE - 1)]) * arp_v * e * e
		if mit_mel:
			var env2: float = e * e
			p_mel = (p_mel + inc_mel) & 0x3FFFFFF
			var w: float = float(wt[(p_mel  >> 18) & (WT_SIZE - 1)])
			match lead:
				"square":
					s += (0.10 if w >= 0.0 else -0.10) * env2
				"saw":
					s += w * 0.13 * env2
				_:
					s += w * 0.22 * env2
					s += float(wt[((p_mel * inc_mel2 / maxi(1, inc_mel))  >> 18) & (WT_SIZE - 1)]) * 0.05 * env2
		if mit_th:
			# v1.71 (B2): Thump-Puls (58 Hz, env^6) unter dem Bass - klickfreie
			# Percussion ohne Hochfrequenz-Anteil.
			p_th = (p_th + inc_th) & 0x3FFFFFF
			s += float(wt[(p_th  >> 18) & (WT_SIZE - 1)]) * thump_v * e * e * e * e * e * e
		if drums > 0.0:
			# v1.71 (B2): Rauschen 2-Tap-geglattet - halber HF-Anteil, keine
			# Klickstellen mehr (vorher 12 238 im Boss-Track).
			var nz: float = rng.randf_range(-1.0, 1.0)
			nz = (nz + _last_noise) * 0.5
			_last_noise = nz
			s += nz * drums * e * e * e
		var env_r: float = 1.0
		if t < 0.02:
			env_r = t / 0.02
		elif t > 0.98:
			env_r = (1.0 - t) / 0.02
		var sv: int = int(clampf(s * env_r * 31000.0, -32768.0, 32767.0))
		data.encode_s16(i * 2, sv)
		sq += float(sv) * float(sv)
	_last_beat_sq = sq
	_last_beat_n = count
	return data

# A8: Reglerweg fuer den Kern (set_music_volume): Ducking aufheben, alle vier
# Player neu regeln, dB des laufenden Spiel-Tracks zurueckgeben.
func apply_volume() -> float:
	_music_ducked = false
	_apply_music_db()
	return _music_db(_base_for(_current_music))


# A8: Abfrage fuer den Pegel-Beleg der Fassade (pegel_bericht kennt keine Module-
# Interna). Reihenfolge und Duplikate wie vorher: Menue-Track, dann Spiel-Track.
func pegel_daten() -> Dictionary:
	var tracks: Array = []
	for tr in [_current_menu_track, _current_music]:
		var t: String = str(tr)
		if t == "":
			continue
		tracks.append({ "name": t, "rms": music_rms_db(t),
			"player_db": _music_db(_base_for(t)) })
	var pdb: float = _music_player.volume_db if _music_player != null else 0.0
	return { "player_db": pdb, "tracks": tracks }