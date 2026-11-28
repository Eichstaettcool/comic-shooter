extends SceneTree

# Wegwerf-Skript zur Selbstpruefung: rendert die drei Mars-Gebaeude nach PNG
# nach screenshots/v181_haeuser/ (roh + 3x NEAREST auf hellem Grund).
# Aufruf:
#   Godot.exe --headless --path project --script scripts/tools/zeige_gebaeude2.gd

const ZIEL := "C:/Users/vince/Games/comic-shooter/screenshots/v181_haeuser"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ZIEL)
	var gen = load("res://scripts/texture/gen_gebaeude.gd")
	if gen == null:
		print("[TEST][FEHLER] gen_gebaeude.gd nicht ladbar")
		quit(1)
		return
	var d: Dictionary = gen.alle()
	if d.size() != 3:
		print("[TEST][FEHLER] alle() liefert %d Eintraege" % d.size())
		quit(1)
		return
	for k in d.keys():
		var t: ImageTexture = d[k]
		var img: Image = t.get_image()
		var pfad: String = "%s/%s.png" % [ZIEL, str(k)]
		var fehler: int = img.save_png(pfad)
		print("[TEST] %s -> %s (%dx%d, speichern=%d)" % [
			str(k), pfad, img.get_width(), img.get_height(), fehler])
		# 3x NEAREST auf hellem Grund -> Belegbild fuer die Sichtpruefung
		var gross: Image = img.duplicate()
		gross.resize(384, 384, Image.INTERPOLATE_NEAREST)
		var grund: Image = Image.create(384, 384, false, Image.FORMAT_RGBA8)
		grund.fill(Color(0.92, 0.90, 0.88, 1.0))
		grund.blend_rect(gross, Rect2i(0, 0, 384, 384), Vector2i.ZERO)
		grund.save_png("%s/%s_big.png" % [ZIEL, str(k)])
	quit(0)
