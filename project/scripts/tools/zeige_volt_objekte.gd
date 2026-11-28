extends SceneTree

# Wegwerf-Skript zur Selbstpruefung: rendert die sechs Volt-Objekt-Texturen
# nach PNG (roh + 4x NEAREST auf hellem Grund) plus zwei Sonderbelegen:
#   - Schiene dreifach aneinandergesetzt (Nahtlos-Pruefung)
#   - Energie-Feld auf dunklem Volt-Boden (Alpha-Pruefung)
# Aufruf:
#   Godot.exe --headless --path project --script scripts/tools/zeige_volt_objekte.gd

const ZIEL := "C:/Users/vince/Games/comic-shooter/screenshots/v181_volt"
const HELLGRUND := Color(0.92, 0.90, 0.88, 1.0)
const VOLTGRUND := Color(0.17, 0.19, 0.30, 1.0)
const FAKTOR := 4


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ZIEL)
	var gen = load("res://scripts/texture/gen_volt_objekte.gd")
	if gen == null:
		print("[TEST][FEHLER] gen_volt_objekte.gd nicht ladbar")
		quit(1)
		return
	var d: Dictionary = gen.alle()
	print("[TEST] keys=%s" % str(d.keys()))
	for k in d.keys():
		var t: ImageTexture = d[k]
		var img: Image = t.get_image()
		var name: String = str(k)
		var e1: int = img.save_png("%s/%s.png" % [ZIEL, name])
		# 4x NEAREST auf hellem Grund mit 16 px Rand
		var gross: Image = img.duplicate()
		gross.resize(img.get_width() * FAKTOR, img.get_height() * FAKTOR,
			Image.INTERPOLATE_NEAREST)
		var grund: Image = Image.create(gross.get_width() + 32,
			gross.get_height() + 32, false, Image.FORMAT_RGBA8)
		grund.fill(HELLGRUND)
		grund.blend_rect(gross, Rect2i(0, 0, gross.get_width(), gross.get_height()),
			Vector2i(16, 16))
		var e2: int = grund.save_png("%s/%s_big.png" % [ZIEL, name])
		print("[TEST] %s %dx%d roh=%d big=%d" % [
			name, img.get_width(), img.get_height(), e1, e2])

	# Sonderbeleg 1: Schiene dreifach -> Nahtlosigkeit sichtbar
	var seg: Image = (d["volt_schiene"] as ImageTexture).get_image()
	var end: Image = (d["volt_schiene_ende"] as ImageTexture).get_image()
	var band: Image = Image.create(64 * 3 + 64, 32, false, Image.FORMAT_RGBA8)
	band.fill(HELLGRUND)
	for i in range(3):
		band.blit_rect(seg, Rect2i(0, 0, 64, 32), Vector2i(i * 64, 0))
	band.blit_rect(end, Rect2i(0, 0, 64, 32), Vector2i(3 * 64, 0))
	band.resize(band.get_width() * FAKTOR, band.get_height() * FAKTOR,
		Image.INTERPOLATE_NEAREST)
	var band_grund: Image = Image.create(band.get_width() + 32,
		band.get_height() + 32, false, Image.FORMAT_RGBA8)
	band_grund.fill(HELLGRUND)
	band_grund.blend_rect(band, Rect2i(0, 0, band.get_width(), band.get_height()),
		Vector2i(16, 16))
	print("[TEST] schiene_4xfach=%d" % band_grund.save_png(
		"%s/volt_schiene_4xfach_big.png" % ZIEL))

	# Sonderbeleg 2: Energie-Feld auf dunklem Volt-Boden (Alpha sichtbar)
	var feld: Image = (d["volt_energie_feld"] as ImageTexture).get_image()
	feld.resize(feld.get_width() * FAKTOR, feld.get_height() * FAKTOR,
		Image.INTERPOLATE_NEAREST)
	var dunkel: Image = Image.create(feld.get_width() + 32, feld.get_height() + 32,
		false, Image.FORMAT_RGBA8)
	dunkel.fill(VOLTGRUND)
	dunkel.blend_rect(feld, Rect2i(0, 0, feld.get_width(), feld.get_height()),
		Vector2i(16, 16))
	print("[TEST] feld_dunkel=%d" % dunkel.save_png(
		"%s/volt_energie_feld_dunkel_big.png" % ZIEL))
	quit(0)
