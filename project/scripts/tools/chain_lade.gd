extends SceneTree
# chain_lade.gd — v1.88 (A3): laedt jede Datei der game_manager-Kette einzeln und
# meldet, WELCHE zuerst kaputt geht. Godot gibt den Fehler selbst aus, wir sichern
# nur die Zuordnung Datei -> Fehler.
# Aufruf: Godot.exe --headless --path project --script res://scripts/tools/chain_lade.gd

const KETTE := [
	"res://scripts/core/gm/gm_state.gd",
	"res://scripts/core/gm/gm_api.gd",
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


func _init() -> void:
	var kaputt := 0
	for pfad in KETTE:
		var s: Script = load(pfad)
		var ok: bool = s != null and s.can_instantiate()
		var zeilen: int = 0
		var f: FileAccess = FileAccess.open(pfad, FileAccess.READ)
		if f != null:
			var t: String = f.get_as_text()
			f.close()
			zeilen = t.count("\n")
		print("[LADE] %s %s (%d Z.)" % ["ok " if ok else "FEHLER", pfad.get_file(), zeilen])
		if not ok:
			kaputt += 1
	print("[LADE][ENDE] kaputt=%d von %d" % [kaputt, KETTE.size()])
	quit(0 if kaputt == 0 else 1)
