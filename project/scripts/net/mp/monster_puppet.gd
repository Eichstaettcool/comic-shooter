# monster_puppet.gd — v1.83: Anzeige-Gegner auf dem Handy.
# Der Bildschirm rechnet alle Gegner; das Handy bekommt nur Typ, Position und Leben
# im Snapshot und zeigt sie hier an. Keine KI, keine Treffer, keine Punkte.
extends Node2D

const FALLBACK_TEX: String = "monster_green"
const FALLBACK_HP: int = 3

var typ: int = 0
var hp: int = 1
var max_hp: int = 1
var _sprite: Sprite2D = null
var _key: String = ""
var _ziel: Vector2 = Vector2.ZERO
var _hat_ziel: bool = false


func _daten(t: int) -> Dictionary:
	# Werte kommen aus monster_ai.type_stats - dort steht Textur und Leben je Typ.
	# Zur Laufzeit geladen, damit dieser Anzeige-Knoten nicht vom ganzen KI-Skript
	# abhaengt (Parse-Reihenfolge).
	var s = load("res://scripts/monster_ai.gd")
	if s != null and s.get("type_stats") != null and (s.type_stats as Dictionary).has(t):
		return s.type_stats[t]
	return {"texture_key": FALLBACK_TEX, "health": FALLBACK_HP}


func aufbau(t: int, mit_textur: bool = true) -> void:
	typ = t
	if not mit_textur:
		hide()
		return
	var d: Dictionary = _daten(t)
	var key: String = String(d.get("texture_key", FALLBACK_TEX))
	max_hp = maxi(1, int(d.get("health", FALLBACK_HP)))
	_key = key
	_sprite = Sprite2D.new()
	_sprite.texture = TextureManager.get_texture(key)
	_sprite.name = "PuppetSprite"
	add_child(_sprite)
	z_index = 3
	print("[MP][PUPPE] bau typ=%d textur=%s hp_max=%d" % [t, key, max_hp])


func setze(x: float, y: float, hp_neu: int, flags: int) -> void:
	_ziel = Vector2(x, y)
	# v1.94: 20-Hz-Snapshots NICHT hart setzen (sonst sichtbare Spruenge).
	# Erster Wert oder echter Sprung (Spawn/Reset) -> sofort; sonst weich interpolieren.
	if not _hat_ziel or global_position.distance_to(_ziel) > 300.0:
		global_position = _ziel
		_hat_ziel = true
	if hp_neu != hp:
		hp = hp_neu
		queue_redraw()
	if _sprite != null:
		_sprite.flip_h = (flags & 8) != 0


func _process(delta: float) -> void:
	if _hat_ziel:
		global_position = global_position.lerp(_ziel, clampf(delta * 20.0, 0.0, 1.0))


func _draw() -> void:
	if hp >= max_hp:
		return
	var w: float = 22.0
	var y: float = -24.0
	draw_rect(Rect2(-w * 0.5, y, w, 4.0), Color(0.08, 0.08, 0.10, 0.85))
	var anteil: float = clampf(float(hp) / float(max_hp), 0.0, 1.0)
	draw_rect(Rect2(-w * 0.5, y, w * anteil, 4.0), Color(0.86, 0.24, 0.20, 1.0))
