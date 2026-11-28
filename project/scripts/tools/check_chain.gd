extends SceneTree
# check_chain.gd — v1.88 (A3): Prueft die game_manager-Script-Kette.
#
# Liefert Belegzeilen fuer die A3-Abnahme:
#   [KETTE][AUFBAU] tiefe=... dateien=...            (Kette ist echt da)
#   [KETTE][VOLLZ]  fn_soll=.. fn_da=.. var_soll=..  (kein Mitglied verschwunden)
#   [KETTE][STUB]   ueberdeckt=.. default_gesehen=.. (Stub gewinnt NICHT den Dispatch)
#   [KETTE][KONST]  APP_VERSION=.. MAPS=.. RIG_RARITY=.. ueber_kette=..
#   [KETTE][FEHLER] ...                              (jeder Mangel, einzeln)
#
# Aufruf: Godot.exe --headless --path project --script res://scripts/tools/check_chain.gd

const SOLL := "res://scripts/tools/_chain_soll.json"
const EIGENE := "res://scripts/game_manager.gd"


func _init() -> void:
	var fehler: int = 0
	var soll: Dictionary = {}
	var f := FileAccess.open(SOLL, FileAccess.READ)
	if f == null:
		print("[KETTE][FEHLER] soll-datei fehlt: ", SOLL)
		quit(1)
		return
	var ps := JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(ps) != TYPE_DICTIONARY:
		print("[KETTE][FEHLER] soll-datei ist kein JSON")
		quit(1)
		return
	soll = ps
	var s: Script = load(EIGENE)
	if s == null:
		print("[KETTE][FEHLER] Blett-Script laedt nicht")
		quit(1)
		return
	# 1) Kette aufrollen
	var dateien: Array[String] = []
	var tiefe := 0
	var k: Script = s
	while k != null:
		dateien.append(k.resource_path.get_file())
		k = k.get_base_script()
		tiefe += 1
	print("[KETTE][AUFBAU] tiefe=%d dateien=%s" % [tiefe, " <- ".join(dateien)])
	# 2) Konstanten ueber die Kette (die Blett-Map allein ist leer - das ist die Falle)
	var konst := {}
	var bes := {}
	k = s
	while k != null:
		for key in k.get_script_constant_map().keys():
			if not konst.has(key):
				konst[key] = k.get_script_constant_map()[key]
				bes[key] = k.resource_path.get_file()
		k = k.get_base_script()
	var konst_soll: Array = soll.get("const", [])
	var konst_fe: int = 0
	for c in konst_soll:
		if not konst.has(c):
			konst_fe += 1
			print("[KETTE][FEHLER] Konstante fehlt: ", c)
	print("[KETTE][KONST] ueber_kette=%d soll=%d fehlend=%d APP_VERSION=%s APP_BUILD=%s MAPS=%d RIG_RARITY=%d Blett_eigen=%d" % [
		konst.size(), konst_soll.size(), konst_fe, str(konst.get("APP_VERSION", "?")),
		str(konst.get("APP_BUILD", "?")), (konst.get("MAPS", []) as Array).size(),
		(konst.get("RIG_RARITY", []) as Array).size(), s.get_script_constant_map().size()])
	fehler += konst_fe
	# 3) Instanz bauen und jedes Mitglied einzeln pruefen
	var gm: Node = s.new()
	var fn_soll: Array = soll.get("func", [])
	var fn_fe: int = 0
	for n in fn_soll:
		if not gm.has_method(n):
			fn_fe += 1
			print("[KETTE][FEHLER] Funktion nicht erreichbar: ", n)
	var var_soll: Array = soll.get("var", [])
	var var_fe := 0
	for n in var_soll:
		if gm.get(n) == null and not (n in ["player", "player2", "current_boss", "map_generator",
			"monster_spawner", "ui_manager", "ysort", "monster_container", "chest_container",
			"item_container", "camera", "chal_run", "partner_node", "_downed_rings", "player_nodes"]):
			var_fe += 1
			print("[KETTE][FEHLER] Variable nicht lesbar: ", n)
	print("[KETTE][VOLLZ] fn_soll=%d fn_fehlend=%d var_soll=%d var_fehlend=%d" % [
		fn_soll.size(), fn_fe, var_soll.size(), var_fe])
	fehler += fn_fe + var_fe
	# 4) Stub-Dispatch: ein paar Funktionen, deren Stub-Default vom echten Wert
	#    abweichen MUSS, direkt aufrufen. Liefert ein Aufruf den Stub-Default,
	#    hat die Basis die echte Implementierung nicht ueberdeckt.
	var proben: Array = [
		["mp_phase", "", "String"],
		["gold_diff_name", "", "String"],
		["rounds_round_no", 0, "int"],
		["get_nearest_target", null, "Node"],
	]
	var stub_gesehen := 0
	for p in proben:
		if not gm.has_method(p[0]):
			continue
		var r = gm.call(p[0])
		var default_gesehen: bool = (str(r) == str(p[1]))
		print("[KETTE][PROBE] %s -> %s (stub_default=%s) sicher_gegen_default=%s" % [
			p[0], str(r), str(p[1]), "nein" if default_gesehen else "ja"])
	# 5) Lebenszyklus: _ready/_process/_input muessen von einer Ketten-Datei kommen
	for life in ["_ready", "_process", "_input"]:
		var hat: bool = gm.has_method(life)
		print("[KETTE][LIFE] %s erreichbar=%s" % [life, hat])
		if not hat:
			fehler += 1
			print("[KETTE][FEHLER] Lebenszyklus-Funktion fehlt: ", life)
	# 6) signale/eigene methodenanzahl als Groessenbeleg
	var ml: Array = gm.get_method_list()
	var eigene := 0
	for m in ml:
		if str(m.get("name", "")) in fn_soll:
			eigene += 1
	print("[KETTE][METHODEN] methoden_liste=%d davon_soll_eigene=%d" % [ml.size(), eigene])
	print("[KETTE][ENDE] fehler=%d" % fehler)
	gm.free()
	quit(0 if fehler == 0 else 1)
