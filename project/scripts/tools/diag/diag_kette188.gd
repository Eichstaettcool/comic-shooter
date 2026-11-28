extends Node
# diag_kette188.gd — v1.88 (A3): Prueft die game_manager-Script-Kette im echtem Spiel.
#
# Warum ein Diag-Modus und kein --script: im --script-Modus fehlen die Autoloads
# (Loc, SoundManager, NetManager, TextureManager) — dann melden alle Kernel-Dateien
# "Identifier not found", obwohl das Spiel sauber bootet. Messen muss man das mit
# echtem Spielzustand.
#
# Aufruf: COMIC_LANTEST=kette188 Godot.exe --headless --path project
#
# Belegzeilen:
#   [KETTE][AUFBAU] tiefe=.. dateien=..
#   [KETTE][DATEI]  ok/FEHLER je Ketten-Datei
#   [KETTE][KONST]  APP_VERSION=.. MAPS=.. RIG_RARITY=.. Blett_eigen=..
#   [KETTE][VOLLZ]  fn_soll=.. fn_fehlend=.. var_soll=.. var_fehlend=..
#   [KETTE][PROBE]  echte Implementierung erreicht (nicht der Stub)
#   [KETTE][ENDE]   fehler=..

const SKON = preload("res://scripts/core/script_konstanten.gd")

const KETTE := [
	"res://scripts/core/gm/gm_api.gd",
	"res://scripts/core/gm/gm_state.gd",
	"res://scripts/core/gm/gm_mp_events.gd",
	"res://scripts/core/gm/gm_difficulty.gd",
	"res://scripts/core/gm/gm_handy_shop.gd",
	"res://scripts/core/gm/gm_meta.gd",
	"res://scripts/core/gm/gm_welt.gd",
	"res://scripts/core/gm/gm_mp_sync.gd",
	"res://scripts/core/gm/gm_mp_client.gd",
	"res://scripts/core/gm/gm_downed.gd",
	"res://scripts/core/gm/gm_diag_wrap.gd",
	"res://scripts/core/gm/gm_events_end.gd",
	"res://scripts/game_manager.gd",
]
const SOLL := "res://scripts/tools/_chain_soll.json"


func start(gm: Node) -> void:
	var fehler := 0
	# 1) jede Ketten-Datei einzeln
	for pfad in KETTE:
		var s: Script = load(pfad)
		var ok: bool = s != null
		print("[KETTE][DATEI] %s %s" % ["ok    " if ok else "FEHLER", pfad.get_file()])
		if not ok:
			fehler += 1
	# 2) Kette aufrollen
	var dateien: Array[String] = []
	var k: Script = gm.get_script()
	while k != null:
		dateien.append(k.resource_path.get_file())
		k = k.get_base_script()
	print("[KETTE][AUFBAU] tiefe=%d dateien=%s" % [dateien.size(), " <- ".join(dateien)])
	if dateien.size() != KETTE.size():
		fehler += 1
		print("[KETTE][FEHLER] Kette hat %Daaten statt %d" % [dateien.size(), KETTE.size()])
	# 3) Konstanten ueber die Kette (die Blett-Map allein ist leer - die Falle)
	var km: Dictionary = SKON.karte(gm.get_script())
	var blett: Dictionary = (gm.get_script() as GDScript).get_script_constant_map()
	print("[KETTE][KONST] ueber_kette=%d Blett_eigen=%d APP_VERSION=%s APP_BUILD=%s RIG_RARITY=%d HAT_RARITY=%d CHESTS=%d" % [
		km.size(), blett.size(), str(km.get("APP_VERSION", "?")), str(km.get("APP_BUILD", "?")),
		(km.get("RIG_RARITY", []) as Array).size(), (km.get("HAT_RARITY", []) as Array).size(),
		(km.get("CHESTS", []) as Array).size()])
	# MAPS ist seit v1.77 eine VARIABLE (var MAPS = _maps_aktiv()), keine Konstante —
	# die Konstanten-Pruefung darf sich darauf nicht stuetzen, Beleg dafuer ist [PROBE].
	if str(km.get("APP_VERSION", "?")) == "?" or (km.get("RIG_RARITY", []) as Array).size() == 0:
		fehler += 1
		print("[KETTE][FEHLER] Konstanten ueber die Kette nicht lesbar")
	# 4) Soll-Liste der Mitglieder (aus der Datei VOR dem Split erzeugt)
	var soll: Dictionary = {}
	var f: FileAccess = FileAccess.open(SOLL, FileAccess.READ)
	if f == null:
		print("[KETTE][FEHLER] Soll-Datei fehlt: ", SOLL)
		fehler += 1
	else:
		var ps: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(ps) != TYPE_DICTIONARY:
			print("[KETTE][FEHLER] Soll-Datei ist kein JSON")
			fehler += 1
		else:
			soll = ps
	var fn_soll: Array = soll.get("func", [])
	var var_soll: Array = soll.get("var", [])
	var fn_fe := 0
	for n in fn_soll:
		if not gm.has_method(str(n)):
			fn_fe += 1
			if fn_fe <= 6:
				print("[KETTE][FEHLER] Funktion nicht erreichbar: ", n)
	var var_fe := 0
	for n in var_soll:
		if !is_instance_valid(gm) or not (n in gm.get_property_list().map(func(x): return x["name"])):
			var_fe += 1
			if var_fe <= 6:
				print("[KETTE][FEHLER] Variable nicht im Objekt: ", n)
	print("[KETTE][VOLLZ] fn_soll=%d fn_fehlend=%d var_soll=%d var_fehlend=%d" % [
		fn_soll.size(), fn_fe, var_soll.size(), var_fe])
	fehler += fn_fe + var_fe
	# 5) Dispatch: die echten Koenper muessen laufen, nicht die Stubs.
	#    Beweiskraft: MAPS ist ein Variablen-Initialisierer, der _maps_aktiv() ruft —
	#    der Stub wuerfe eine leere Liste, das Spiel haette keine Karten.
	var maps_live: Array = gm.get("MAPS")
	var dif_live: Array = gm.get("DIFFICULTY")
	print("[KETTE][PROBE] MAPS=%d DIFFICULTY=%d mp_phase=%s gold_diff_name=%s" % [
		maps_live.size(), dif_live.size(), str(gm.call("mp_phase")), str(gm.call("gold_diff_name"))])
	if maps_live.size() == 0 or dif_live.size() == 0:
		fehler += 1
		print("[KETTE][FEHLER] Initialisierer lief auf den Stub (leere Tabelle)")
	# 6) Lebenszyklus-Funktionen erreichbar
	for life in ["_ready", "_process", "_input"]:
		if not gm.has_method(life):
			fehler += 1
			print("[KETTE][FEHLER] Lebenszyklus fehlt: ", life)
	print("[KETTE][ENDE] fehler=%d" % fehler)
	get_tree().quit(0 if fehler == 0 else 1)
