# SoundManager.gd - Autoload: prozedural generierte Sounds (keine Dateien)
# v1.83 (SPEC A8): Fassade. Die Musik-Regie liegt in music_director.gd, die
# Stream-Bank in sound_bank.gd - beide als Kinder dieses Autoloads. Alle
# Aufrufnamen (SoundManager.play, .play_music, .music_volume, ...) bleiben.
# Der Kern besitzt Busse, oeffentliche Einstellungen, Fertig-Flags, die
# Weiterleitungen und den Pegel-Beleg.
extends Node

const MusicDirectorScript := preload("res://scripts/autoload/music_director.gd")
const SoundBankScript := preload("res://scripts/autoload/sound_bank.gd")

# v1.73 (D1-D4): Ein Master-Limiter als Spitzendeckel und zwei Busse, damit
# Musik und SFX getrennt gefahren werden koennen. Der Limiter ist noetig,
# weil Musik jetzt auch ANGEHOBEN wird (vorher nur abgesenkt) - ohne Deckel
# wuerde ein leiser Track an der Spitze clippen.
const SFX_BUS := "SFX"
const MUSIK_BUS := "Musik"
const MASTER_GAIN_DB := 1.5        # v1.76: +1,5 dB; Limiter (Ceiling -0,5) faengt Spitzen
const MASTER_CEILING_DB := -0.5
const SFX_PLAYER_DB := 0.0         # v1.76: von -2 auf 0 (D2 war ~6 dB zu leise)
const MUSIC_HEADROOM_DB := 3.0     # Regler 100 % darf ueber den Zielpegel
var _bus_ready: bool = false

# Oeffentliche Einstellungen - echte Variablen am Autoload (settings_page,
# gm_events_end und profile lesen/schreiben sie direkt).
var music_volume: int = 80            # P4.1: Regler 0..100 %, Standard 80
var music_on: bool = true
var muted: bool = false
var sfx_on: bool = true
var music_sequence: bool = false      # v1.70 (C2): Endlos-Reihe game_1..4 an/aus
var _vor_stumm: String = ""           # v1.70 (C1): Track, der beim Stummschalten lief
var _vor_aus: String = ""             # v1.70 (C1): Track, der beim Ausschalten lief

# Fertig-Flags des Boot-Loaders. Der Boot prueft sie VOR dem Aufruf von
# music_next()/sfx_next() - deshalb liegen sie hier und spiegeln nur das
# Ergebnis der Modul-Queues ("KERN spiegelt", Bericht A8 4.5).
var music_done: bool = false
var sfx_done: bool = false

# Kinder (A8). Aufbau-Reihenfolge: Busse -> Bank -> Musik, damit das Boot-Log
# [SND][BANK] bereit vor [SFX][MUSIK] bereit bleibt.
# Bewusst untypisch: die Modul-Member sind von 'Node' aus zur Compile-Zeit nicht
# bekannt; ein typisierter Node ergaebe "member not found in base Node".
var music = null
var bank = null

# Konstanten-Fassade: Alias auf das Musik-Modul, keine Kopie (Werte identisch).
# var statt const, weil das Falten von Konstanten aus einem preload nicht in
# jeder GDScript-4-Version garantiert ist (Bericht A8, OFFEN-4); extern wird
# ausschliesslich gelesen.
var TRACK_CFG: Dictionary = MusicDirectorScript.TRACK_CFG
var MUSIC_RMS_TARGET_DB: float = MusicDirectorScript.MUSIC_RMS_TARGET_DB
var MUSIC_FADE: float = MusicDirectorScript.MUSIC_FADE
var MUSIC_BARS_PER_TRACK: int = MusicDirectorScript.MUSIC_BARS_PER_TRACK
var BOSS_FADE_OUT: float = MusicDirectorScript.BOSS_FADE_OUT
var MUSIC_DUCK_DB: float = MusicDirectorScript.MUSIC_DUCK_DB


func _ready() -> void:
	# 1. Busse zuerst - sonst landen alle neu erzeugten Player auf Master.
	_ensure_buses()
	# 2. Bank: acht SFX-Slots, Todes-Player, SFX-Queue (Log [SND][BANK] bereit).
	# add_child() ruft _ready() des Kindes sofort - die Initialisierung steckt
	# deshalb in setup(), nicht in einem _ready der Module.
	bank = SoundBankScript.new()
	bank.name = "SoundBank"
	add_child(bank)
	bank.setup(self)
	# 3. Musik: vier Musik-Player + Track-Queue (Log [SFX][MUSIK] bereit).
	music = MusicDirectorScript.new()
	music.name = "MusicDirector"
	add_child(music)
	music.setup(self)


func _ensure_buses() -> void:
	if _bus_ready:
		return
	var mi: int = AudioServer.get_bus_index("Master")
	if mi < 0:
		mi = 0
	AudioServer.set_bus_volume_db(mi, MASTER_GAIN_DB)
	var hat_limiter: bool = false
	for i in range(AudioServer.get_bus_effect_count(mi)):
		if AudioServer.get_bus_effect(mi, i) is AudioEffectLimiter:
			hat_limiter = true
	if not hat_limiter:
		var lim := AudioEffectLimiter.new()
		lim.ceiling_db = MASTER_CEILING_DB
		lim.threshold_db = -1.0
		lim.soft_clip_db = 0.0
		lim.soft_clip_ratio = 1.0
		AudioServer.add_bus_effect(mi, lim)
	for nm in [MUSIK_BUS, SFX_BUS]:
		if AudioServer.get_bus_index(nm) < 0:
			var idx: int = AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, nm)
			AudioServer.set_bus_send(idx, "Master")
			AudioServer.set_bus_volume_db(idx, 0.0)
	_bus_ready = true
	print("[SFX][BUS] master_gain=%.1fdb limiter_neu=%s ceiling=%.1fdb busse=%d" % [
		MASTER_GAIN_DB, str(not hat_limiter), MASTER_CEILING_DB, AudioServer.get_bus_count()])


static func _db(lin: float) -> float:
	if lin <= 0.0000001:
		return -140.0
	return 20.0 * log(lin) / log(10.0)


# ============================================================
# Oeffentliche Regler des Kerns. Sie fuehren Einstellung und Modul zusammen.
# ============================================================

func set_music_volume(pct: int) -> void:
	music_volume = clampi(pct, 0, 100)
	# Ducking aufheben, alle vier Player neu regeln, dB des laufenden Tracks.
	var db: float = music.apply_volume()
	print("[SFX][MUSIK] regler=%d track=%s db=%.1f" % [music_volume, music.current_music(), db])


# v1.70 (C1): Der gemerkte Track liegt hier, gespielt wird ueber die Fassade.
func set_music_enabled(on: bool) -> void:
	music_on = on
	if not on:
		_vor_aus = music.current_music()
		music.stop_music()
		print("[MUSIK][REGEL] an=false gemerkt=%s" % _vor_aus)
	elif _vor_aus != "":
		var c: String = _vor_aus
		_vor_aus = ""
		music.stop_music()
		music.play_music(c)
		print("[MUSIK][REGEL] an=true weiter=%s" % c)


func set_sfx_enabled(on: bool) -> void:
	# Runde 62: eigene Einstellung fuer Soundeffekte, unabhaengig von der Musik
	sfx_on = on
	if not on:
		bank.stop_all()


func set_muted(m: bool) -> void:
	if m == muted:
		return
	muted = m
	# Runde 49: Beim Stummschalten auch die Musik stoppen
	if muted:
		# v1.70 (C1): Track merken - stop_music() leert _current_music, sonst
		# konnte "Stumm AUS" die Musik nie wieder starten (Log: stumm_aus
		# aktiv=0).
		_vor_stumm = music.current_music()
		music.stop_music()
		print("[MUSIK][STUMM] an=true gemerkt=%s" % _vor_stumm)
	elif music_on and _vor_stumm != "":
		var c: String = _vor_stumm
		_vor_stumm = ""
		music.stop_music()
		music.play_music(c)
		print("[MUSIK][STUMM] an=false weiter=%s" % c)


# ============================================================
# Weiterleitungen an die Module (Namen und Signaturen wie vor dem Schnitt).
# ============================================================

# --- Boot-Queue: der Kern spiegelt das Ergebnis in die Fertig-Flags --------
func music_next() -> bool:
	music_done = bool(music.music_next())
	return music_done


func music_remaining() -> int:
	return int(music.music_remaining())


func music_force() -> void:
	music.music_force()


func sfx_next() -> bool:
	sfx_done = bool(bank.sfx_next())
	return sfx_done


func sfx_remaining() -> int:
	return int(bank.sfx_remaining())


func sfx_force() -> void:
	bank.sfx_force()


# --- Bank ------------------------------------------------------------------
func _build_streams() -> void:
	# v1.81-Audio-Beleg baut die Queue am Skript direkt auf und arbeitet sie ab.
	bank._build_streams()


func play(name: String) -> void:
	bank.play(name)


func play_death() -> void:
	bank.play_death()


# --- Musik -----------------------------------------------------------------
func _gen_track(name: String) -> AudioStreamWAV:
	# v1.81-Audio-Beleg (scripts/tools/audio_dump181.gd) baut Tracks direkt.
	return music._gen_track(name) as AudioStreamWAV


func play_music(name: String, instant: bool = false) -> void:
	music.play_music(name, instant)


func play_music_for_round(round_no: int, boss: bool) -> void:
	music.play_music_for_round(round_no, boss)


func play_boss_music(round_no: int) -> void:
	music.play_boss_music(round_no)


func play_riser() -> void:
	music.play_riser()


func resume_after_boss() -> void:
	music.resume_after_boss()


func set_music_sequence(on: bool) -> void:
	music_sequence = on
	music.set_music_sequence(on)


func set_music_ducked(on: bool) -> void:
	music.set_music_ducked(on)


func current_music() -> String:
	return String(music.current_music())


func stop_music() -> void:
	music.stop_music()


func debug_aktiv() -> int:
	return int(music.debug_aktiv())


func music_rms_db(track: String) -> float:
	return float(music.music_rms_db(track))


func music_gain_db(track: String) -> float:
	return float(music.music_gain_db(track))


func _music_db(base: float) -> float:
	return float(music._music_db(base))


func _base_for(track: String) -> float:
	return float(music._base_for(track))


func active_player() -> AudioStreamPlayer:
	return music.active_player() as AudioStreamPlayer


func _seq_weiter() -> bool:
	return bool(music._seq_weiter())


func _music_stream(name: String) -> AudioStreamWAV:
	return music._music_stream(name) as AudioStreamWAV


# ============================================================
# Private Diag-Zustaende: die Module besitzen sie, die Diag-Tools lesen und
# schreiben sie per get()/set() bzw. direkt am Autoload. Variante A aus dem
# Bericht (4.6): Weiterleitung ueber die Property-Liste der Module, damit die
# Diagnose-Skripte unveraendert bleiben.
# Die vier Namen, die diag_alt141 direkt liest (SoundManager._music_player usw.),
# sind zusaetzlich echte Lese-Eigenschaften - so findet schon der Compiler ein
# Member und der Wert kommt live aus dem Modul (keine Kopie, kein Drift).
# ============================================================

var _music_player: AudioStreamPlayer:
	get:
		return music._music_player as AudioStreamPlayer


var _music_menu: AudioStreamPlayer:
	get:
		return music._music_menu as AudioStreamPlayer


var _current_music: String:
	get:
		return String(music._current_music)


var _death_player: AudioStreamPlayer:
	get:
		return bank._death_player as AudioStreamPlayer


# _streams wird von audio_dump181.gd per "in"/get() geprueft - als echte
# Lese-Eigenschaft bleibt auch der Existenztest unveraendert wahr.
var _streams: Dictionary:
	get:
		return bank._streams


func _get(prop: StringName) -> Variant:
	for t in [music, bank]:
		if t == null:
			continue
		for p in t.get_script().get_script_property_list():
			if StringName(p["name"]) == prop:
				return t.get(prop)
	return null


func _set(prop: StringName, value: Variant) -> bool:
	for t in [music, bank]:
		if t == null:
			continue
		for p in t.get_script().get_script_property_list():
			if StringName(p["name"]) == prop:
				t.set(prop, value)
				return true
	return false


# ============================================================
# v1.73 (D5): Pegel-Beleg. Gibt JE Klang eine Zeile mit dem Wert aus, der
# wirklich auf dem Master ankommt (Stream-RMS + Player-dB + Bus-dB + Master)
# - nicht eine zweite Formel daneben. Die Werte holen sich die Module selbst
# (bank.pegel_daten() / music.pegel_daten()), dieser Code kennt keine Interna.
# ============================================================
func pegel_bericht(keys: Array = []) -> Dictionary:
	var mi: int = AudioServer.get_bus_index("Master")
	var si: int = AudioServer.get_bus_index(SFX_BUS)
	var ki: int = AudioServer.get_bus_index(MUSIK_BUS)
	var master_db: float = AudioServer.get_bus_volume_db(mi) if mi >= 0 else 0.0
	var sfx_bus_db: float = AudioServer.get_bus_volume_db(si) if si >= 0 else 0.0
	var musik_bus_db: float = AudioServer.get_bus_volume_db(ki) if ki >= 0 else 0.0
	var mpegel: Dictionary = music.pegel_daten()
	var musik_p_db: float = float(mpegel["player_db"])
	print("[SND][BUS-PEGEL] master=%.1f musik_bus=%.1f sfx_bus=%.1f musik_player=%.1f sfx_player=%.1f regler=%d" % [
		master_db, musik_bus_db, sfx_bus_db, musik_p_db, SFX_PLAYER_DB, music_volume])
	var out: Dictionary = {}
	var sfx_pegel: Dictionary = bank.pegel_daten()
	if keys.is_empty():
		keys = ["shoot", "hit", "hurt", "pickup", "kill", "boss"]
	for k in keys:
		var kk: String = str(k)
		if not sfx_pegel.has(kk):
			print("[SND][PEGEL] key=%s fehlt=true (noch nicht geregelt)" % kk)
			continue
		var d: Dictionary = sfx_pegel[kk]
		var eff: float = float(d["rms"]) + SFX_PLAYER_DB + sfx_bus_db + master_db
		var eff_peak: float = float(d["peak"]) + SFX_PLAYER_DB + sfx_bus_db + master_db
		out[kk] = { "rms": eff, "peak": eff_peak }
		print("[SND][PEGEL] key=%s stream_rms=%.1f stream_peak=%.1f player=%.1f bus=%.1f master=%.1f rms_db=%.1f peak_db=%.1f deckel=%.1f" % [
			kk, float(d["rms"]), float(d["peak"]), SFX_PLAYER_DB, sfx_bus_db, master_db, eff, eff_peak, MASTER_CEILING_DB])
	# Musik: Ziel-RMS des laufenden Tracks + Reglerweg
	for tr in (mpegel["tracks"] as Array):
		var t: String = str(tr["name"])
		var rms: float = float(tr["rms"])
		var pdb: float = float(tr["player_db"])
		if rms <= -90.0:
			print("[SND][MUSIKPEGEL] track=%s fehlt=true (noch nicht gebaut)" % t)
			continue
		var eff2: float = rms + pdb + musik_bus_db + master_db
		out["musik_" + t] = { "rms": eff2, "peak": eff2 }
		print("[SND][MUSIKPEGEL] track=%s stream_rms=%.1f player=%.1f bus=%.1f master=%.1f rms_db=%.1f regler=%d" % [
			t, rms, pdb, musik_bus_db, master_db, eff2, music_volume])
	return out