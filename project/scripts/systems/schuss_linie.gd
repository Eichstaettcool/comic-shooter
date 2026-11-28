# schuss_linie.gd - v1.78 (C3)
# Zeigt VOR dem Schuss, woher er kommt: eine Linie vom Werfer zum Ziel, die sich
# fuellt, dann feuert. Vorher war der Zieler-Schuss ohne Vorwarnung im Bild und
# man konnte die Herkunft nicht erkennen.
extends Node2D

var von: Vector2 = Vector2.ZERO
var nach: Vector2 = Vector2.ZERO
var ladezeit: float = 1.6
var schaden: int = 2
var tempo: float = 200.0
var _t: float = 0.0
var _gm: Node = null
var _gefeuert: bool = false


func setup(a: Vector2, b: Vector2, gm_node: Node, dmg: int, spd: float, dauer: float) -> void:
	von = a
	nach = b
	_gm = gm_node
	schaden = dmg
	tempo = spd
	ladezeit = dauer
	global_position = a
	z_index = 2
	print("[SCHUSS][LINIE] von=%s nach=%s laden=%.1f" % [str(a.round()), str(b.round()), dauer])


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if not _gefeuert and _t >= ladezeit:
		_gefeuert = true
		_feuern()
	if _t >= ladezeit + 0.25:
		queue_free()


func _feuern() -> void:
	if _gm == null or not is_instance_valid(_gm):
		return
	var d: Vector2 = (nach - von).normalized()
	if d == Vector2.ZERO:
		d = Vector2.RIGHT
	print("[SCHUSS][LINIE] feuert=true dmg=%d spd=%.0f" % [schaden, tempo])
	_gm.call("spawn_projectile", von + d * 22.0, d, schaden, tempo)


func _draw() -> void:
	# Restzeit als Fuellstand: der Strich zieht sich zum Ziel hin voll.
	var k: float = clampf(_t / maxf(0.01, ladezeit), 0.0, 1.0)
	var bis: Vector2 = (nach - von)
	var farbe: Color = Color(1.0, 0.34, 0.24, 0.35)
	if _gefeuert:
		farbe = Color(1.0, 0.55, 0.35, 0.85)
	# Grundlinie gestrichelt - lesbar, ohne die Sicht zu verdecken
	var laenge: float = bis.length()
	if laenge < 2.0:
		return
	var stuecke: int = int(laenge / 16.0)
	for i in range(stuecke):
		if i % 2 == 0:
			var a0: float = float(i) / float(maxi(1, stuecke))
			draw_line(bis * a0, bis * minf(1.0, a0 + 0.55 / float(maxi(1, stuecke))), farbe, 2.0)
	# Ladefortschritt: kraeftige Linie von der Muendung aus
	draw_line(Vector2.ZERO, bis * k, Color(1.0, 0.30, 0.20, 0.85), 4.0)
	# Muendungsmarkierung am Werfer: kleiner Ring, damit die Herkunft klar ist
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 20, Color(1.0, 0.42, 0.28, 0.35 + 0.55 * k), 3.0)
	# Zielmarke am Ende
	if _gefeuert:
		draw_arc(bis, 14.0, 0.0, TAU, 16, Color(1.0, 0.75, 0.40, 0.70), 3.0)
