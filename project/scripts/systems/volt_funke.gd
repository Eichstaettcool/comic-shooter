extends Node2D

# volt_funke.gd - v1.81
# Kleiner Funken-Burst, wenn der Spieler auf eine Stromschiene tritt.
# Sechs Funken fliegen nach aussen, dazu ein kurzer Ring. Nach 0.32 s weg.

var _t: float = 0.0
var _dauer: float = 0.32
var _winkel: Array = []


func _ready() -> void:
	z_index = 30
	for i in range(6):
		_winkel.append(randf() * TAU)


func _process(delta: float) -> void:
	_t += delta
	if _t >= _dauer:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k: float = clampf(_t / _dauer, 0.0, 1.0)
	var a: float = 1.0 - k
	# Ring
	draw_arc(Vector2.ZERO, 10.0 + 26.0 * k, 0.0, TAU, 20,
		Color(1.0, 0.92, 0.45, 0.75 * a), 3.0)
	# sechs Funken
	for i in range(_winkel.size()):
		var w: float = float(_winkel[i])
		var d: float = 6.0 + 34.0 * k
		var p: Vector2 = Vector2(cos(w), sin(w)) * d
		draw_circle(p, 3.0 * (1.0 - 0.6 * k), Color(1.0, 0.96, 0.65, a))
		draw_line(p, p - Vector2(cos(w), sin(w)) * 7.0 * a,
			Color(0.75, 0.95, 1.0, a * 0.9), 2.0)
