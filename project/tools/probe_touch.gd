extends SceneTree

# Beleg: ist die Maus->Touch-Emulation im Projekt wirklich aktiv?
# Kein Spielverhalten, nur Konfigurationspruefung (S2, v1.98).
func _init() -> void:
	var v: Variant = ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", "FEHLT")
	print("[PROBE][TOUCH] emulate_touch_from_mouse=%s" % str(v))
	print("[PROBE][TOUCH] Input-Methode vorhanden=%s" % str(Input.has_method("set_emulate_touch_from_mouse")))
	quit()
