extends Node2D

# v1.78 (C1): Explosionsbild der Granate. Bewusst als eigener, kurzlebiger Knoten:
# kein Partikelsystem (Android-Kosten), nur zwei Ringe, die in 0.35 s ausblenden.

var radius: float = 90.0
var _t: float = 0.0
const DAUER := 0.35


func _ready() -> void:
	z_index = 4
	set_process(true)


func _draw() -> void:
	var k: float = clampf(_t / DAUER, 0.0, 1.0)
	var r: float = radius * (0.35 + 0.65 * k)
	var a: float = 1.0 - k
	draw_circle(Vector2.ZERO, r, Color(1.0, 0.55, 0.15, 0.30 * a))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 36, Color(1.0, 0.88, 0.45, 0.85 * a), 4.0)
	draw_arc(Vector2.ZERO, r * 1.12, 0.0, TAU, 36, Color(0.25, 0.10, 0.05, 0.55 * a), 3.0)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= DAUER:
		queue_free()
