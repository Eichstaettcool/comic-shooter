extends SceneTree

# hut_kontakt.gd - v1.80 (D)
# Kontaktblatt fuer die Hut-Pruefung: ein Bild mit ALLEN Rigs fuer einen Hut,
# damit man mit einem Blick sieht, wo er sitzt und wo nicht.
#
# Aufruf: ./Godot.exe --headless --path project --script scripts/tools/hut_kontakt.gd -- 5
#   Argument = Hut-Index. Ohne Argument: Wollmuetze (5).

const SKALA := 4      # 64-px-Figuren auf 192 px hochziehen (Pixel bleiben hart)
const SPALTEN := 7


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var hut: int = 5
	if args.size() > 0:
		hut = int(args[0])
	# v1.80: zweites Argument = nur diesen Rig, dafuer ALLE Huete. Damit laesst
	# sich ein einzelner Skin (z. B. der Alien) gross pruefen.
	var nur_rig: int = -1
	if args.size() > 1:
		nur_rig = int(args[1])

	var gc = load("res://scripts/texture/gen_characters.gd")
	var td = load("res://scripts/texture/tex_draw.gd")
	var rigs: Array = td.RIG_NAMES
	var huete: Array = td.HAT_NAMES
	var farbe: Dictionary = td.PLAYER_COLORS[0]

	var n: int = rigs.size()
	if nur_rig >= 0:
		n = huete.size()
	var zeilen: int = int(ceil(float(n) / float(SPALTEN)))
	var zelle: int = 64 * SKALA
	var sheet := Image.create(SPALTEN * zelle, zeilen * zelle, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.08, 0.09, 0.12, 1.0))

	print("[HUTKONTAKT][START] hut=%d (%s) rigs=%d zellen=%dx%d" % [
		hut, str(huete[clampi(hut, 0, huete.size() - 1)]), n, SPALTEN, zeilen])

	for i in range(n):
		var rig_i: int = (nur_rig if nur_rig >= 0 else i)
		var hut_i: int = (i if nur_rig >= 0 else hut)
		var tex: ImageTexture = gc._make_player_rig(rig_i, farbe["shirt"], farbe["pants"], hut_i, true)
		if tex == null:
			continue
		var bild: Image = tex.get_image()
		bild.convert(Image.FORMAT_RGBA8)
		bild.resize(zelle, zelle, Image.INTERPOLATE_NEAREST)
		var sx: int = (i % SPALTEN) * zelle
		var sy: int = int(i / SPALTEN) * zelle
		# dunkler Rahmen je Zelle, damit die Grenzen sichtbar sind
		for y in range(zelle):
			sheet.set_pixel(sx, sy + y, Color(0.20, 0.22, 0.28))
		for x in range(zelle):
			sheet.set_pixel(sx + x, sy, Color(0.20, 0.22, 0.28))
		sheet.blit_rect(bild, Rect2i(0, 0, zelle, zelle), Vector2i(sx, sy))

	var name: String = ""
	if nur_rig >= 0:
		name = "rig%02d_%s_alle_huete" % [nur_rig, str(rigs[nur_rig]).to_lower().replace("-", "_").replace(" ", "_")]
	else:
		name = "hut_%02d_%s" % [hut, str(huete[clampi(hut, 0, huete.size() - 1)]).to_lower().replace("-", "_")]
	var pfad: String = "res://../screenshots/v180_hut/%s.png" % name
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../screenshots/v180_hut"))
	var err: int = sheet.save_png(pfad)
	print("[HUTKONTAKT][BILD] pfad=%s err=%d reihen=%d" % [pfad, err, zeilen])
	quit()
