# mp_test_mover.gd — nur fuer Messlaeufe: ein bewegter Gegner ohne KI.
# Nachbildung eines Monsters, damit die Bandbreite mit 30 bewegten Einheiten
# gemessen werden kann, ohne 5 Minuten Wellen abzuwarten.
extends Node2D

var type: int = 0
var current_health: int = 5
var richtung: Vector2 = Vector2.RIGHT
var tempo: float = 60.0


func _process(delta: float) -> void:
	position += richtung * tempo * delta
	if position.x > 3400.0:
		position.x = 600.0
