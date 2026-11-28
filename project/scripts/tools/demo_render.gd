extends SceneTree

# demo_render.gd - v1.81
# Rendert alle NEUEN Grafiken als PNG nach screenshots/v181_demo/.
# Aufruf: ./Godot.exe --headless --path project --script scripts/tools/demo_render.gd

func _init() -> void:
	var gm = load("res://scripts/texture/gen_monsters.gd")
	var gw = load("res://scripts/texture/gen_world.gd")
	var gv = load("res://scripts/texture/gen_volt_objekte.gd")
	var gg = load("res://scripts/texture/gen_gebaeude.gd")

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../screenshots/v181_demo"))

	var monster: Array = [
		["volt_grinder", "_make_volt_grinder"],
		["volt_kondensator", "_make_volt_kondensator"],
		["volt_waechter", "_make_volt_waechter"],
		["volt_geist", "_make_volt_geist"],
		["volt_ueberlader", "_make_volt_ueberlader"],
		["mars_wurm", "_make_mars_wurm"],
		["mars_polyp", "_make_mars_polyp"],
		["mars_zieler", "_make_mars_zieler"],
		["mars_titan", "_make_mars_titan"],
		["mars_bomber", "_make_mars_bomber"],
	]
	for m in monster:
		var t = gm.call(str(m[1]))
		if t != null:
			t.get_image().save_png("res://../screenshots/v181_demo/%s.png" % str(m[0]))
			print("[DEMO][TEX] %s ok" % str(m[0]))

	var k = gw._make_kuerbis()
	if k != null:
		k.get_image().save_png("res://../screenshots/v181_demo/kuerbis.png")
		print("[DEMO][TEX] kuerbis ok")

	var vo: Dictionary = gv.alle()
	for key in vo.keys():
		(vo[key] as ImageTexture).get_image().save_png("res://../screenshots/v181_demo/%s.png" % str(key))
		print("[DEMO][TEX] %s ok" % str(key))

	var geb: Dictionary = gg.alle()
	for key2 in geb.keys():
		(geb[key2] as ImageTexture).get_image().save_png("res://../screenshots/v181_demo/%s.png" % str(key2))
		print("[DEMO][TEX] %s ok" % str(key2))

	print("[DEMO][ENDE] dateien=%d" % DirAccess.get_files_at("res://../screenshots/v181_demo").size())
	quit()
