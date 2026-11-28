extends SceneTree
# Beweist: die Spielerposition (ueber MpSim.schritt_mit_waenden - exakt der Code,
# den Server UND Client fuer die Bewegung nutzen) wird von Waenden/Objekten blockiert.

const Sim = preload("res://scripts/net/mp/sim.gd")

func _init() -> void:
	var radius: float = Sim.RADIUS
	# Wand: Rechteck, Mittelpunkt (100,100), 40x200 -> linke Kante bei x=80
	var waende: Array = [{"t": "r", "p": Vector2(100.0, 100.0), "size": Vector2(40.0, 200.0)}]
	var p: Dictionary = Sim.leer(1)
	p["x"] = 0.0
	p["y"] = 100.0
	# 600 Ticks lang nach rechts in die Wand laufen
	for i in range(600):
		p = Sim.schritt_mit_waenden(p, Vector2(1.0, 0.0), 1.0 / 60.0, waende)
	var end_x: float = float(p["x"])
	var grenze: float = 80.0 - radius + 0.5
	# Kontrollprobe OHNE Waende: gleiche Bewegung, muss weit durchlaufen
	var q: Dictionary = Sim.leer(1)
	q["x"] = 0.0
	q["y"] = 100.0
	for i in range(600):
		q = Sim.schritt_mit_waenden(q, Vector2(1.0, 0.0), 1.0 / 60.0, [])
	var frei_x: float = float(q["x"])

	var blockiert: bool = end_x < grenze and end_x < 79.0
	print("[PROBE][KOLLISION] radius=%.1f wand_links=80.0 mit_wand_x=%.2f (grenze<=%.2f) ohne_wand_x=%.2f -> %s" % [
		radius, end_x, grenze, frei_x, "BLOCKIERT=PASS" if blockiert else "DURCHGELAUFEN=FAIL"])
	if frei_x <= 100.0:
		print("[PROBE][KOLLISION] FAIL Kontrollprobe lief nicht (ohne_wand_x=%.2f)" % frei_x)
		quit(1)
		return
	quit(0 if blockiert else 1)