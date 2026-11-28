extends SceneTree
# Beweist: MpSim.monster_ausweichen schiebt den Spieler aus einem Monster-Kreis
# heraus (Mindestabstand MONSTER_RAD + RADIUS), deterministisch.
const Sim = preload("res://scripts/net/mp/sim.gd")

func _init() -> void:
	var mind: float = Sim.MONSTER_RAD + Sim.RADIUS
	var ok := true
	# Fall 1: Spieler exakt auf dem Monster -> muss auf mind geschoben werden
	var a: Dictionary = Sim.leer(1)
	a["x"] = 0.0
	a["y"] = 0.0
	a = Sim.monster_ausweichen(a, [Vector2(0.0, 0.0)])
	var da: float = Vector2(float(a["x"]), float(a["y"])).distance_to(Vector2.ZERO)
	# Fall 2: Spieler 10px neben dem Monster (Ueberlappung) -> auf mind schieben
	var b: Dictionary = Sim.leer(1)
	b["x"] = 10.0
	b["y"] = 0.0
	b = Sim.monster_ausweichen(b, [Vector2(0.0, 0.0)])
	var db: float = Vector2(float(b["x"]), float(b["y"])).distance_to(Vector2.ZERO)
	# Fall 3: weit weg -> unveraendert
	var c: Dictionary = Sim.leer(1)
	c["x"] = 200.0
	c["y"] = 0.0
	c = Sim.monster_ausweichen(c, [Vector2(0.0, 0.0)])
	var dc: float = Vector2(float(c["x"]), float(c["y"])).distance_to(Vector2.ZERO)
	ok = da >= mind - 0.5 and db >= mind - 0.5 and absf(dc - 200.0) < 0.01
	print("[PROBE][MONSTER] mind=%.1f exakt_d=%.2f ueberlapp_d=%.2f fern_d=%.2f -> %s" % [
		mind, da, db, dc, "AUSWEICHT=PASS" if ok else "FAIL"])
	quit(0 if ok else 1)