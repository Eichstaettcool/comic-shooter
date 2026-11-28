class_name TouchControlsPanel
extends RefCounted

# v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht TOUCH).
# v1.90 (B188-18): Im Handy-Client gibt es KEINEN lokalen Player (Welt laeuft auf
# dem Bildschirm). Vorher setzte der Joystick nur host.player.set_input_direction
# -> lief ins Leere, der Kern sendete eingabe_move=0, die Figur bewegte sich nie.
# Jetzt wird die Eingabe zusaetzlich per eingabe_setzen() an den MP-Kern gereicht.
var host: Node = null

var _mp_move: Vector2 = Vector2.ZERO
var _mp_aim: Vector2 = Vector2.RIGHT
var _mp_fire: bool = false

func _mp_client() -> bool:
	var r = NetManager.mp_ref
	return r != null and is_instance_valid(r) and bool(r.call("ist_client"))

func _push_mp() -> void:
	var r = NetManager.mp_ref
	if r != null and is_instance_valid(r) and bool(r.call("ist_client")):
		r.call("eingabe_setzen", _mp_move, _mp_aim, (1 if _mp_fire else 0))

func _on_move_stick(dir: Vector2) -> void:
	if host.player:
		host.player.set_input_direction(dir)
	_mp_move = dir
	if dir.length() > 0.01:
		_mp_aim = dir.normalized()
	_push_mp()
	if _mp_client():
		print("[CLIENT][INPUT] move=(%.2f,%.2f) feuer=%s" % [dir.x, dir.y, str(_mp_fire)])

func _on_move_stick2(dir: Vector2) -> void:
	if host.player2:
		host.player2.set_input_direction(dir)
	_mp_move = dir
	if dir.length() > 0.01:
		_mp_aim = dir.normalized()
	_push_mp()

func _on_shoot_down() -> void:
	if host.player:
		host.player.set_shoot_held(true)
	_mp_fire = true
	_push_mp()

func _on_shoot_up() -> void:
	if host.player:
		host.player.set_shoot_held(false)
	_mp_fire = false
	_push_mp()

func _on_shoot_down2() -> void:
	if host.player2:
		host.player2.set_shoot_held(true)
	_mp_fire = true
	_push_mp()

func _on_shoot_up2() -> void:
	if host.player2:
		host.player2.set_shoot_held(false)
	_mp_fire = false
	_push_mp()
