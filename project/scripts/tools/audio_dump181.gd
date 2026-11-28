extends SceneTree
# v1.81 (Audio-Beleg): dumpet Musik-Tracks und SFX als WAV nach
#   C:/Users/vince/Games/comic-shooter/scratch/audio181/
# Aufruf:
#   Godot.exe --headless --path project --script res://scripts/tools/audio_dump181.gd

const OUT_DIR := "C:/Users/vince/Games/comic-shooter/scratch/audio181"

func _init() -> void:
	var sm_script: Script = load("res://scripts/autoload/sound_manager.gd")
	var sm: Node = sm_script.new()
	sm.name = "SoundManagerDump"
	root.add_child(sm)
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	# Musik
	for t in ["menu_1", "game_1", "game_2", "game_3", "game_4", "boss_1"]:
		var wav: AudioStreamWAV = sm.call("_gen_track", t)
		if wav == null:
			print("[DUMP][FEHLER] track=%s null" % t)
			continue
		_save_wav("%s/track_%s.wav" % [OUT_DIR, t], wav)
	# SFX-Bank: die Haeppchen-Liste des Boot-Loaders hier synchron abarbeiten,
	# damit die Streams fertig geregelt sind (inkl. _normalize_new_streams).
	sm.call("_build_streams")
	var schutz: int = 0
	while not bool(sm.call("sfx_next")):
		schutz += 1
		if schutz > 200:
			print("[DUMP][FEHLER] sfx_bank haengt nach %d schritten" % schutz)
			break
	var bank: Dictionary = {}
	if "_streams" in sm:
		bank = sm.get("_streams")
	print("[DUMP][SFX] anzahl=%d namen=%s" % [bank.size(), str(bank.keys())])
	for k in bank.keys():
		var w: Variant = bank[k]
		if w is AudioStreamWAV:
			_save_wav("%s/sfx_%s.wav" % [OUT_DIR, str(k)], w)
	print("[DUMP][ENDE] dir=%s" % OUT_DIR)
	quit()


func _save_wav(path: String, wav: AudioStreamWAV) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("[DUMP][FEHLER] open %s" % path)
		return
	var data: PackedByteArray = wav.data
	var bits: int = 16 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 8
	var ch: int = 2 if wav.stereo else 1
	var ba: int = bits / 8 * ch
	var sr: int = wav.mix_rate
	var h: PackedByteArray = PackedByteArray()
	h.append_array("RIFF".to_ascii_buffer())
	_put_u32(h, 36 + data.size())
	h.append_array("WAVEfmt ".to_ascii_buffer())
	_put_u32(h, 16)
	_put_u16(h, 1)
	_put_u16(h, ch)
	_put_u32(h, sr)
	_put_u32(h, sr * ba)
	_put_u16(h, ba)
	_put_u16(h, bits)
	h.append_array("data".to_ascii_buffer())
	_put_u32(h, data.size())
	f.store_buffer(h)
	f.store_buffer(data)
	f.close()
	print("[DUMP][WAV] %s bytes=%d sr=%d bits=%d ch=%d" % [path, data.size(), sr, bits, ch])


func _put_u32(b: PackedByteArray, v: int) -> void:
	b.append(v & 0xFF)
	b.append((v >> 8) & 0xFF)
	b.append((v >> 16) & 0xFF)
	b.append((v >> 24) & 0xFF)


func _put_u16(b: PackedByteArray, v: int) -> void:
	b.append(v & 0xFF)
	b.append((v >> 8) & 0xFF)
