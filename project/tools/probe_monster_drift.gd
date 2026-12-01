extends SceneTree
# B196-3 (OFFEN) — Diagnose-Probe fuer den Bug, den der Nutzer am Geraet meldet:
# "die Figur wurde von den Monstern an den Rand geschoben, ich kann sie nicht
# mehr wegbewegen". 7 Monster jagen den Spieler 60 Ticks lang (wie im echten
# Endlos-Run bei gegner=7). Gemessen wird die Gesamtverschiebung.
#
# Bewusst NICHT in verify.sh: das Haupt-Gate prueft die etablierten Kriterien
# (1 Monster -> Mindestabstand 36). Diese Probe liefert quit(1), solange der
# Bug offen ist — sie ist der BELEG, nicht das Gate.
#
# Beleg am echten Geraet (logs_b18812/geraet_host_v196.log):
#   [COUCH][KAM] cam=(640,700) ... -> ... cam=(3862,307)   (~3220 px Drift)
#   trotz [MP][SERVER] input slot=2 move=(1.00,0.09) tasten=0
const Sim = preload("res://scripts/net/mp/sim.gd")

func _init() -> void:
	var d: Dictionary = Sim.leer(1)
	d["x"] = 640.0
	d["y"] = 700.0
	var start := Vector2(640.0, 700.0)
	var monster: Array = []
	for i in range(7):
		var w: float = TAU * float(i) / 7.0
		monster.append(start + Vector2(cos(w), sin(w)) * 30.0)
	for t in range(60):
		# Echter Tick: erst Bewegung (hier move=ZERO, der Spieler steht), dann
		# Monster-Kollision. So ist jede Verschiebung ausschliesslich dem Push
		# zuzuschreiben — genau der vom Nutzer gemeldete Fall.
		d = Sim.schritt_mit_waenden(d, Vector2.ZERO, Sim.Proto.DT, [])
		d = Sim.monster_ausweichen(d, monster)
		var pos := Vector2(float(d["x"]), float(d["y"]))
		var naechste: Array = []
		for m in monster:
			naechste.append(m + (pos - m).normalized() * 2.0)
		monster = naechste
	var drift: float = Vector2(float(d["x"]), float(d["y"])).distance_to(start)
	# Zulaessig: hoechstens ~0.5 px pro Tick. Der Push darf die Steuerung nicht
	# aufessen; 30 px / 60 Ticks ist die Obergrenze.
	var grenze: float = 30.0
	print("[PROBE][B196-3] drift7=%.2f px / 60 ticks grenze=%.2f -> %s" % [
		drift, grenze, "OK" if drift <= grenze else "DRIFT=OFFEN"])
	quit(0 if drift <= grenze else 1)
