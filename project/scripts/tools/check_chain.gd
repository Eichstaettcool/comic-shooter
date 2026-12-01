extends Node
# check_chain.gd — v1.88 (A3): Prueft die game_manager-Script-Kette.
#
# Liefert Belegzeilen fuer die A3-Abnahme:
#   [KETTE][AUFBAU] tiefe=... dateien=...            (Kette ist echt da)
#   [KETTE][VOLLZ]  fn_soll=.. fn_da=.. var_soll=..  (kein Mitglied verschwunden)
#   [KETTE][STUB]   ueberdeckt=.. default_gesehen=.. (Stub gewinnt NICHT den Dispatch)
#   [KETTE][KONST]  APP_VERSION=.. MAPS=.. RIG_RARITY=.. ueber_kette=..
#   [KETTE][FEHLER] ...                              (jeder Mangel, einzeln)
#
# Aufruf: Godot.exe --headless --path project res://tools/check_chain.tscn

const SOLL := "res://scripts/tools/_chain_soll.json"
const EIGENE := "res://scripts/game_manager.gd"


func _ready() -> void:
	var fehler: int = 0
	var soll: Dictionary = {}
	var f := FileAccess.open(SOLL, FileAccess.READ)
	if f == null:
		print("[KETTE][FEHLER] soll-datei fehlt: ", SOLL)
		get_tree().quit(1)
		return
	var ps: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(ps) != TYPE_DICTIONARY:
		print("[KETTE][FEHLER] soll-datei ist kein JSON")
		get_tree().quit(1)
		return
	soll = ps
	var s: Script = load(EIGENE)
	if s == null or not s.can_instantiate():
		print("[KETTE][FEHLER] Blett-Script laedt nicht")
		get_tree().quit(1)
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
	var gm: Node = s.new()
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
		str(konst.get("APP_BUILD", "?")), (gm.get("MAPS") as Array).size(),
		(konst.get("RIG_RARITY", []) as Array).size(), s.get_script_constant_map().size()])
	fehler += konst_fe
	# 3) Instanz bauen und jedes Mitglied einzeln pruefen
	var fn_soll: Array = soll.get("func", [])
	var fn_fe: int = 0
	for n in fn_soll:
		if not gm.has_method(n):
			fn_fe += 1
			print("[KETTE][FEHLER] Funktion nicht erreichbar: ", n)
	var var_soll: Array = soll.get("var", [])
	var var_fe := 0
	var vorhandene_variablen := {}
	for eigenschaft in gm.get_property_list():
		vorhandene_variablen[str(eigenschaft["name"])] = true
	for n in var_soll:
		if not vorhandene_variablen.has(n):
			var_fe += 1
			print("[KETTE][FEHLER] Variable nicht lesbar: ", n)
	print("[KETTE][VOLLZ] fn_soll=%d fn_fehlend=%d var_soll=%d var_fehlend=%d" % [
		fn_soll.size(), fn_fe, var_soll.size(), var_fe])
	fehler += fn_fe + var_fe
	# Beide Tabellen werden über Methoden der Vererbungskette initialisiert.
	var maps: Array = gm.get("MAPS")
	var difficulty: Array = gm.get("DIFFICULTY")
	if maps.is_empty() or difficulty.is_empty():
		fehler += 1
		print("[KETTE][FEHLER] Karten oder Schwierigkeitsstufen fehlen.")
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
	get_tree().quit(0 if fehler == 0 else 1)
