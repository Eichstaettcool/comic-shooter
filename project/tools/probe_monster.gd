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
	a = Sim.spawn_ausweichen(a, [Vector2(0.0, 0.0)])
	var da: float = Vector2(float(a["x"]), float(a["y"])).distance_to(Vector2.ZERO)
	# Fall 2: Spieler 10px neben dem Monster (Ueberlappung) -> auf mind schieben
	var b: Dictionary = Sim.leer(1)
	b["x"] = 10.0
	b["y"] = 0.0
	b = Sim.spawn_ausweichen(b, [Vector2(0.0, 0.0)])
	var db: float = Vector2(float(b["x"]), float(b["y"])).distance_to(Vector2.ZERO)
	# Fall 3: weit weg -> unveraendert
	var c: Dictionary = Sim.leer(1)
	c["x"] = 200.0
	c["y"] = 0.0
	c = Sim.spawn_ausweichen(c, [Vector2(0.0, 0.0)])
	var dc: float = Vector2(float(c["x"]), float(c["y"])).distance_to(Vector2.ZERO)
	# Fall 4 (v1.96): Im TICK wird frisches Eindringen in ein Monster blockiert
	# (wie eine Wand), NICHT weggeschoben. pos=(100,0), vx=-160 -> alt=(102.67,0).
	var d4: Dictionary = Sim.leer(1)
	d4["x"] = 100.0
	d4["y"] = 0.0
	d4["vx"] = -160.0
	d4["vy"] = 0.0
	d4 = Sim.monster_ausweichen(d4, [Vector2(66.0, 0.0)])
	var erwartet4: float = 100.0 + 160.0 * Sim.Proto.DT
	var ok4: bool = absf(float(d4["x"]) - erwartet4) < 0.01 and float(d4["vx"]) == 0.0
	# Fall 5 (v1.96): Wer SCHON in der Traube steht, darf sich wegbewegen —
	# kein Push, die eigene Bewegung bleibt erhalten.
	var d5: Dictionary = Sim.leer(1)
	d5["x"] = 160.0 * Sim.Proto.DT
	d5["y"] = 0.0
	d5["vx"] = 160.0
	d5["vy"] = 0.0
	d5 = Sim.monster_ausweichen(d5, [Vector2(0.0, 0.0)])
	var ok5: bool = absf(float(d5["x"]) - 160.0 * Sim.Proto.DT) < 0.01
	ok = da >= mind - 0.5 and db >= mind - 0.5 and absf(dc - 200.0) < 0.01 \
		and ok4 and ok5
	print("[PROBE][MONSTER] mind=%.1f exakt_d=%.2f ueberlapp_d=%.2f fern_d=%.2f blockiert=%s bewegbar=%s -> %s" % [
		mind, da, db, dc, str(ok4), str(ok5), "AUSWEICHT=PASS" if ok else "FAIL"])
	quit(0 if ok else 1)