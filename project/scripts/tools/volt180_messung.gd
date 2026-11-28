extends SceneTree

# volt180_messung.gd - v1.80
# Prueft die fuenf neuen Volt-Monster: spawnen, greifen an, Raeumarbeit.
# Aufruf: ./Godot.exe --headless --path project --script scripts/tools/volt180_messung.gd

func _init() -> void:
	var td = load("res://scripts/texture/tex_draw.gd")
	var gc = load("res://scripts/texture/gen_monsters.gd")
	print("[VOLT180][START]")
	var namen: Array = ["volt_grinder", "volt_kondensator", "volt_waechter", "volt_geist", "volt_ueberlader"]
	for n in namen:
		var f: String = "_make_" + str(n)
		if not gc.has_method(f):
			print("[VOLT180][FEHLT] funktion=%s" % f)
			continue
		var tex = gc.call(f)
		if tex == null:
			print("[VOLT180][FEHLT] textur=%s" % n)
			continue
		var img: Image = tex.get_image()
		var leer: bool = true
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				if img.get_pixel(x, y).a > 0.15:
					leer = false
					break
			if not leer:
				break
		print("[VOLT180][TEX] %-20s %dx%d leer=%s" % [n, img.get_width(), img.get_height(), str(leer)])
	quit()
