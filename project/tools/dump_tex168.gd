extends SceneTree

# v1.68:
#  - Teilauftrag "Jungle-Baeume zu klein": dumpt die vier jtree_*-Texturen
#    nach screenshots/v168_002/jungle_baeume/neu (Stand "neu").
#  - Teilauftrag "weitere geaenderte Props" (Block B1): dumpt zusaetzlich
#    palm, mars_boulder, jbush_leaf nach screenshots/v168_002/weitere_props/neu
#    und - falls res://tools/_tmp_gen_world_head168.gd bereitliegt (erzeugt von
#    tools/weitere_props168.py aus `git show HEAD:.../gen_world.gd`, Stand
#    v1.63) - denselben Satz nach .../weitere_props/vorher_alt.
# Aendert NICHTS am Generator, schreibt nur PNG.
# Aufruf:
#   ./Godot.exe --headless --path project --script res://tools/dump_tex168.gd

const ZIEL_REL := "screenshots/v168_002/jungle_baeume/neu"
const ZIEL_WEITERE_NEU_REL := "screenshots/v168_002/weitere_props/neu"
const ZIEL_WEITERE_ALT_REL := "screenshots/v168_002/weitere_props/vorher_alt"
# Stand v1.63 (Git-HEAD von gen_world.gd, class_name-frei umbenannt).
const HEAD_MODUL := "res://tools/_tmp_gen_world_head168.gd"

var _fehler: int = 0
var _weitere_neu: int = 0
var _weitere_alt: int = 0

func _ziel_ordner(rel: String) -> String:
	# res://project/ ... -> Projektwurzel ist der Elternordner von res://
	var proj: String = ProjectSettings.globalize_path("res://")
	proj = proj.replace("\\", "/")
	if proj.ends_with("/"):
		proj = proj.substr(0, proj.length() - 1)
	var wurzel: String = proj
	var idx: int = proj.rfind("/")
	if idx > 0:
		wurzel = proj.substr(0, idx)
	var ziel: String = wurzel + "/" + rel
	DirAccess.make_dir_recursive_absolute(ziel)
	return ziel

func _dump(gw: GDScript, funktion: String, groesse: int, name: String, ziel: String) -> bool:
	# Erst class_name-Weg (GenWorld), sonst GDScript-Objekt aus load().
	var tex = null
	var weg: String = ""
	if ClassDB.class_exists("GenWorld"):
		weg = "classdb"
	elif gw != null:
		weg = "gdscript_static"
	else:
		print("[BAUM][FEHLER] %s: kein Zugriff auf gen_world.gd (load null)" % name)
		_fehler += 1
		return false
	if gw == null:
		print("[BAUM][FEHLER] %s: GDScript fuer gen_world.gd ist null (weg=%s)" % [name, weg])
		_fehler += 1
		return false
	tex = gw.call(funktion, groesse)
	if tex == null:
		print("[BAUM][FEHLER] %s: %s(%d) lieferte null" % [name, funktion, groesse])
		_fehler += 1
		return false
	var img: Image = null
	if tex is Texture2D:
		img = tex.get_image()
	if img == null:
		print("[BAUM][FEHLER] %s: Textur ohne Image" % name)
		_fehler += 1
		return false
	var pfad: String = ziel + "/" + name + ".png"
	var rc: int = img.save_png(pfad)
	if rc != OK:
		print("[BAUM][FEHLER] %s: save_png(%s) rc=%d" % [name, pfad, rc])
		_fehler += 1
		return false
	print("[BAUM][DUMP] %s funktion=%s weg=%s px=%dx%d datei=%s" % [
		name, funktion, weg, img.get_width(), img.get_height(), pfad])
	return true

# Die drei in v1.68 zusaetzlich veraenderten Props - Argumente 1:1 aus
# scripts/texture/gen_registry.gd (R6: Aufruf nur hier nachgebaut, Werte und
# Reihenfolge unveraendert).
func _weitere_liste() -> Array:
	return [
		{"key": "palm", "fn": "_make_palm", "args": [], "quelle": "gen_registry.gd:219"},
		{"key": "mars_boulder", "fn": "_make_boulder",
			"args": [Color(0.62, 0.30, 0.22), Color(0.80, 0.46, 0.32), 64],
			"quelle": "gen_registry.gd:228"},
		{"key": "jbush_leaf", "fn": "_make_jbush_leaf", "args": [112], "quelle": "gen_registry.gd:238"},
	]


func _dump_weitere(gw: GDScript, stand: String, ziel: String) -> int:
	# Dumpt die drei Props eines Standes; Rueckgabe = Anzahl erfolgreicher PNG.
	if gw == null:
		print("[WEITER][FEHLER] stand=%s: Modul nicht ladbar (load null)" % stand)
		_fehler += 1
		return 0
	var ok: int = 0
	for e in _weitere_liste():
		var key: String = String(e["key"])
		var tex = gw.callv(String(e["fn"]), e["args"])
		if tex == null:
			print("[WEITER][FEHLER] %s stand=%s: %s() lieferte null" % [key, stand, e["fn"]])
			_fehler += 1
			continue
		var img: Image = null
		if tex is Texture2D:
			img = tex.get_image()
		if img == null:
			print("[WEITER][FEHLER] %s stand=%s: Textur ohne Image" % [key, stand])
			_fehler += 1
			continue
		var pfad: String = ziel + "/" + key + ".png"
		var rc: int = img.save_png(pfad)
		if rc != OK:
			print("[WEITER][FEHLER] %s stand=%s: save_png rc=%d pfad=%s" % [key, stand, rc, pfad])
			_fehler += 1
			continue
		print("[WEITER][DUMP] %s px=%dx%d stand=%s" % [key, img.get_width(), img.get_height(), stand])
		print("[WEITER][QUELLE] %s fn=%s() quelle=%s datei=%s" % [key, e["fn"], e["quelle"], pfad])
		ok += 1
	return ok


func _init() -> void:
	var ziel: String = _ziel_ordner(ZIEL_REL)
	var gw: GDScript = load("res://scripts/texture/gen_world.gd")
	var liste := [
		["jtree_round", "_make_jtree_round", 176],
		["jtree_tall", "_make_jtree_tall", 176],
		["jtree_willow", "_make_jtree_willow", 176],
		["jtree_ancient", "_make_jtree_ancient", 200],
	]
	print("[BAUM][START] ordner=%s texturen=%d" % [ziel, liste.size()])
	var ok: int = 0
	for e in liste:
		if _dump(gw, e[1], int(e[2]), String(e[0]), ziel):
			ok += 1
	# Zusatz: Palette fuer die Screenshot-Messung mitgeben (R6: eine Quelle)
	print("[BAUM][PALETTE] JT_LEAF=%s JT_LEAF_L=%s JT_LEAF_D=%s" % [
		str(TexDraw.JT_LEAF), str(TexDraw.JT_LEAF_L), str(TexDraw.JT_LEAF_D)])
	print("[BAUM][ENDE] texturen=%d fehler=%d" % [ok, _fehler])

	# --- Block B1: palm / mars_boulder / jbush_leaf, Stand NEU (Arbeitsbaum) ---
	var ziel_neu: String = _ziel_ordner(ZIEL_WEITERE_NEU_REL)
	print("[WEITER][START] ordner=%s texturen=%d stand=neu" % [ziel_neu, _weitere_liste().size()])
	_weitere_neu = _dump_weitere(gw, "neu", ziel_neu)

	# --- Block B1: derselbe Satz aus dem Git-HEAD (Stand v1.63) ---
	if not FileAccess.file_exists(HEAD_MODUL):
		print("[WEITER][FEHLER] stand=vorher_alt: %s fehlt — HEAD-Modul nicht erzeugt"
			% ProjectSettings.globalize_path(HEAD_MODUL).replace("\\", "/"))
		_fehler += 1
	else:
		var ziel_alt: String = _ziel_ordner(ZIEL_WEITERE_ALT_REL)
		var gw_head: GDScript = load(HEAD_MODUL)
		print("[WEITER][START] ordner=%s texturen=%d stand=vorher_alt modul=%s" % [
			ziel_alt, _weitere_liste().size(),
			ProjectSettings.globalize_path(HEAD_MODUL).replace("\\", "/")])
		_weitere_alt = _dump_weitere(gw_head, "vorher_alt", ziel_alt)

	print("[WEITER][ENDE] props=%d fehler=%d" % [_weitere_neu, _fehler])
	quit(0 if _fehler == 0 else 1)
