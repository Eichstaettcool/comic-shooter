extends SceneTree

# v1.68: Uebersichts-Dump ALLER Welt-Textur-Keys (GenWorld._make_*) in zwei
# Staenden. Die Tabelle unten ist GENERIERT aus scripts/texture/gen_registry.gd
# (tools/alle_objekte168.py liest die Zeilen `tex["<key>"] = GenWorld._make_<fn>(<args>)`),
# damit Aufruf und Argumente exakt die der Registry sind (R6: ein Ort pro Zahl).
# Aendert NICHTS am Generator, schreibt nur PNG.
# Aufruf:
#   ./Godot.exe --headless --path project --script res://tools/dump_alle168.gd

const ZIEL_NEU_REL := "screenshots/v168_002/alle_objekte/neu"
const ZIEL_ALT_REL := "screenshots/v168_002/alle_objekte/vorher_alt"
const HEAD_MODUL := "res://tools/_tmp_alle_genworld168.gd"

# >>> TABELLE-START (generiert aus gen_registry.gd - nicht von Hand editieren)
var TABELLE := [
	{"key": "tree", "fn": "_make_tree", "args": [], "gruppe": "ERDE"},
	{"key": "rock", "fn": "_make_rock", "args": [], "gruppe": "ERDE"},
	{"key": "pbush_a", "fn": "_make_bush_prop", "args": [56, 0], "gruppe": "ERDE"},
	{"key": "pbush_b", "fn": "_make_bush_prop", "args": [56, 1], "gruppe": "ERDE"},
	{"key": "pbush_c", "fn": "_make_bush_prop", "args": [56, 2], "gruppe": "ERDE"},
	{"key": "pbush_d", "fn": "_make_bush_prop", "args": [56, 3], "gruppe": "ERDE"},
	{"key": "grass_tuft", "fn": "_make_grass_tuft", "args": [], "gruppe": "ERDE"},
	{"key": "stone_v0", "fn": "_make_stone_variant", "args": [0, 128], "gruppe": "ERDE"},
	{"key": "stone_v1", "fn": "_make_stone_variant", "args": [1, 128], "gruppe": "ERDE"},
	{"key": "stone_v2", "fn": "_make_stone_variant", "args": [2, 128], "gruppe": "ERDE"},
	{"key": "stone_v3", "fn": "_make_stone_variant", "args": [3, 128], "gruppe": "ERDE"},
	{"key": "stone_v4", "fn": "_make_stone_variant", "args": [4, 128], "gruppe": "ERDE"},
	{"key": "jflower", "fn": "_make_jflower", "args": [48], "gruppe": "ERDE"},
	{"key": "jflower_pink", "fn": "_make_jflower", "args": [48, Color(0.98, 0.55, 0.70), Color(0.86, 0.42, 0.58), Color(0.99, 0.85, 0.35)], "gruppe": "ERDE"},
	{"key": "jflower_yellow", "fn": "_make_jflower", "args": [48, Color(0.99, 0.88, 0.35), Color(0.88, 0.72, 0.22), Color(0.55, 0.32, 0.12)], "gruppe": "ERDE"},
	{"key": "jflower_blue", "fn": "_make_jflower", "args": [48, Color(0.62, 0.72, 0.98), Color(0.45, 0.55, 0.86), Color(0.98, 0.92, 0.55)], "gruppe": "ERDE"},
	{"key": "cactus", "fn": "_make_cactus", "args": [], "gruppe": "WUESTE"},
	{"key": "rock_desert", "fn": "_make_rock_col", "args": [Color(0.80, 0.68, 0.44), Color(0.58, 0.46, 0.26)], "gruppe": "WUESTE"},
	{"key": "pine", "fn": "_make_pine", "args": [], "gruppe": "EIS"},
	{"key": "ice_rock", "fn": "_make_rock_col", "args": [Color(0.74, 0.86, 0.94), Color(0.50, 0.66, 0.80)], "gruppe": "EIS"},
	{"key": "dead_tree", "fn": "_make_dead_tree", "args": [], "gruppe": "VULKAN"},
	{"key": "lava_rock", "fn": "_make_rock_col", "args": [Color(0.44, 0.30, 0.28), Color(0.24, 0.14, 0.14)], "gruppe": "VULKAN"},
	{"key": "mars_rock", "fn": "_make_rock_col", "args": [Color(0.66, 0.32, 0.24), Color(0.44, 0.18, 0.14)], "gruppe": "MARS"},
	{"key": "mars_crater", "fn": "_make_rock_col", "args": [Color(0.52, 0.24, 0.18), Color(0.34, 0.14, 0.11)], "gruppe": "MARS"},
	{"key": "mars_boulder", "fn": "_make_boulder", "args": [Color(0.62, 0.30, 0.22), Color(0.80, 0.46, 0.32), 64], "gruppe": "MARS"},
	{"key": "mars_boulder_big", "fn": "_make_boulder", "args": [Color(0.58, 0.27, 0.20), Color(0.76, 0.42, 0.28), 128], "gruppe": "MARS"},
	{"key": "mars_crater_decal", "fn": "_make_crater", "args": [160], "gruppe": "MARS"},
	{"key": "monster_big_flower", "fn": "_make_big_flower", "args": [], "gruppe": "JUNGLE"},
	{"key": "banana", "fn": "_make_banana", "args": [], "gruppe": "JUNGLE"},
	{"key": "palm", "fn": "_make_palm", "args": [], "gruppe": "JUNGLE"},
	{"key": "bush", "fn": "_make_bush_dot", "args": [], "gruppe": "JUNGLE"},
	{"key": "jungle_tree", "fn": "_make_jungle_tree", "args": [128], "gruppe": "JUNGLE"},
	{"key": "jtree_round", "fn": "_make_jtree_round", "args": [176], "gruppe": "JUNGLE"},
	{"key": "jtree_tall", "fn": "_make_jtree_tall", "args": [176], "gruppe": "JUNGLE"},
	{"key": "jtree_willow", "fn": "_make_jtree_willow", "args": [176], "gruppe": "JUNGLE"},
	{"key": "jtree_ancient", "fn": "_make_jtree_ancient", "args": [200], "gruppe": "JUNGLE"},
	{"key": "jpalm", "fn": "_make_jpalm", "args": [176], "gruppe": "JUNGLE"},
	{"key": "jbush_leaf", "fn": "_make_jbush_leaf", "args": [112], "gruppe": "JUNGLE"},
	{"key": "jvine", "fn": "_make_jvine", "args": [112], "gruppe": "JUNGLE"},
	{"key": "jmushroom_red", "fn": "_make_jmushroom", "args": [52, Color(0.86, 0.24, 0.22)], "gruppe": "JUNGLE"},
	{"key": "jmushroom_brown", "fn": "_make_jmushroom", "args": [44, Color(0.62, 0.44, 0.24)], "gruppe": "JUNGLE"},
	{"key": "jcrystal", "fn": "_make_jcrystal", "args": [96], "gruppe": "JUNGLE"},
	{"key": "jreed", "fn": "_make_jreed", "args": [80], "gruppe": "JUNGLE"},
	{"key": "bridge", "fn": "_make_bridge", "args": [], "gruppe": "JUNGLE"},
	{"key": "jrock", "fn": "_make_jrock", "args": [64], "gruppe": "JUNGLE"},
	{"key": "bamboo", "fn": "_make_bamboo_pixel", "args": [], "gruppe": "JUNGLE"},
	{"key": "jleafpile", "fn": "_make_jleafpile", "args": [96], "gruppe": "JUNGLE"},
	{"key": "fern", "fn": "_make_fern", "args": [64], "gruppe": "JUNGLE"},
	{"key": "mushroom", "fn": "_make_mushroom", "args": [40], "gruppe": "JUNGLE"},
	{"key": "volt_pylon", "fn": "_make_volt_pylon", "args": [], "gruppe": "VOLT"},
	{"key": "volt_capacitor", "fn": "_make_volt_capacitor", "args": [], "gruppe": "VOLT"},
	{"key": "volt_spool", "fn": "_make_volt_spool", "args": [], "gruppe": "VOLT"},
	{"key": "volt_wreck", "fn": "_make_volt_wreck", "args": [], "gruppe": "VOLT"},
	{"key": "volt_antenna", "fn": "_make_volt_antenna", "args": [], "gruppe": "VOLT"},
]
# <<< TABELLE-ENDE

var _fehler: int = 0


func _ziel_ordner(rel: String) -> String:
	# res://project -> Projektwurzel ist der Elternordner von res://
	var proj: String = ProjectSettings.globalize_path("res://").replace("\\", "/")
	if proj.ends_with("/"):
		proj = proj.substr(0, proj.length() - 1)
	var wurzel: String = proj
	var idx: int = proj.rfind("/")
	if idx > 0:
		wurzel = proj.substr(0, idx)
	var ziel: String = wurzel + "/" + rel
	DirAccess.make_dir_recursive_absolute(ziel)
	return ziel


func _methoden(gw: GDScript) -> Dictionary:
	# Namen der static func im Modul - Grundlage fuer "gibt es im HEAD?".
	var namen: Dictionary = {}
	if gw == null:
		return namen
	for m in gw.get_script_method_list():
		namen[String(m["name"])] = true
	return namen


func _dump(gw: GDScript, e: Dictionary, stand: String, ziel: String) -> bool:
	if gw == null:
		print("[ALLE][FEHLER] %s stand=%s: Modul nicht ladbar" % [e["key"], stand])
		_fehler += 1
		return false
	var tex = gw.callv(String(e["fn"]), e["args"])
	if tex == null:
		print("[ALLE][FEHLER] %s stand=%s: %s() lieferte null" % [e["key"], stand, e["fn"]])
		_fehler += 1
		return false
	var img: Image = null
	if tex is Texture2D:
		img = (tex as Texture2D).get_image()
	if img == null:
		print("[ALLE][FEHLER] %s stand=%s: Textur ohne Image" % [e["key"], stand])
		_fehler += 1
		return false
	var pfad: String = ziel + "/" + String(e["key"]) + ".png"
	var rc: int = img.save_png(pfad)
	if rc != OK:
		print("[ALLE][FEHLER] %s stand=%s: save_png rc=%d pfad=%s" % [e["key"], stand, rc, pfad])
		_fehler += 1
		return false
	print("[ALLE][KEY] %s px=%dx%d stand=%s gruppe=%s" % [
		e["key"], img.get_width(), img.get_height(), stand, e["gruppe"]])
	return true


func _init() -> void:
	var ziel_neu: String = _ziel_ordner(ZIEL_NEU_REL)
	var ziel_alt: String = _ziel_ordner(ZIEL_ALT_REL)
	var gw_neu: GDScript = load("res://scripts/texture/gen_world.gd")
	var gw_alt: GDScript = null
	var head_da: bool = FileAccess.file_exists(HEAD_MODUL)
	if head_da:
		gw_alt = load(HEAD_MODUL)
	else:
		print("[ALLE][WARN] HEAD-Modul fehlt: %s" % ProjectSettings.globalize_path(HEAD_MODUL))
	var m_neu: Dictionary = _methoden(gw_neu)
	var m_alt: Dictionary = _methoden(gw_alt)
	print("[ALLE][START] keys=%d neu=%s alt=%s" % [TABELLE.size(), ziel_neu, ziel_alt])
	print("[ALLE][MODUL] neu_funcs=%d alt_funcs=%d head_modul=%s" % [
		m_neu.size(), m_alt.size(), "da" if head_da else "fehlt"])

	var neu_ok: int = 0
	var alt_ok: int = 0
	var fehlt: int = 0
	for e in TABELLE:
		var fn: String = String(e["fn"])
		if not m_neu.has(fn):
			print("[ALLE][FEHLER] %s: %s() existiert im ARBEITSBAUM nicht" % [e["key"], fn])
			_fehler += 1
			continue
		if _dump(gw_neu, e, "neu", ziel_neu):
			neu_ok += 1
		if not head_da or not m_alt.has(fn):
			print("[ALLE][FEHLT] %s (nur neu)" % e["key"])
			fehlt += 1
			continue
		if _dump(gw_alt, e, "alt", ziel_alt):
			alt_ok += 1

	print("[ALLE][DUMP] neu=%d alt=%d fehlt_im_head=%d keys=%d" % [neu_ok, alt_ok, fehlt, TABELLE.size()])
	print("[ALLE][ENDE] keys=%d paare=%d fehler=%d" % [TABELLE.size(), alt_ok, _fehler])
	quit(0 if _fehler == 0 else 1)
