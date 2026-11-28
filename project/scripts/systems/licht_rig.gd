extends Node2D
# v1.76 — Licht-Rig: Ambient + eine gerichtete Sonne. Kein Screen-Pass.
#
# Warum kein Post-Processing: ein Filter über SCREEN_UV sieht nur Pixel, keine
# Objektkanten. Deshalb wirkte jeder Versuch als Schleier oder als gleichmäßiger
# Farbstich. Hier legt die Engine das Licht auf alle Welt-Sprites, und der
# Props-Shader (season_tint.gdshader, light()) formt es an der eigenen Silhouette.
#
# Kein `class_name`: preload, damit `--headless` die Klasse findet.
const LW = preload("res://scripts/systems/licht_werte.gd")

var ambient: CanvasModulate = null
var sonne: DirectionalLight2D = null
var _aus: bool = false


func _ready() -> void:
	_aus = OS.get_environment("COMIC_LICHT") == "aus"

	# Ambient: tönt das Albedo der Welt (Canvas 0). Das HUD liegt auf
	# CanvasLayer 2 und wird deshalb NICHT mitgedunkelt.
	ambient = CanvasModulate.new()
	ambient.name = "Ambient"
	ambient.color = Color(1, 1, 1, 1) if _aus else LW.AMBIENT
	add_child(ambient)

	sonne = DirectionalLight2D.new()
	sonne.name = "Sonne"
	sonne.color = LW.SONNE_FARBE
	sonne.energy = LW.SONNE_ENERGIE
	sonne.blend_mode = Light2D.BLEND_MODE_ADD
	sonne.shadow_enabled = false      # Richtungsschatten wären in Godot unendlich lang
	sonne.height = 0.0                # ohne Normal-Maps wirkungslos
	sonne.rotation_degrees = LW.SONNE_WINKEL_GRAD
	sonne.range_layer_min = 0         # HUD ist CanvasLayer 2 -> unberührt
	sonne.range_layer_max = 0
	sonne.range_z_min = -1024         # Boden (-10) bis Partikel (64) einschließen
	sonne.range_z_max = 1024
	sonne.enabled = not _aus
	add_child(sonne)

	_bericht()


func _bericht() -> void:
	var d: Vector2 = sonne.global_transform.y.normalized()
	var dot_prod: float = d.dot(LW.RICHTUNG)
	print("[LICHT][RIG] an=%s ambient=%s sonne=%s energy=%.2f richtung=(%.3f,%.3f) erwartet=(%.3f,%.3f) winkel_deg=%.1f konsistent=%s schatten=engine_aus layer=%d..%d" % [
		str(sonne.enabled), "#" + ambient.color.to_html(false), "#" + sonne.color.to_html(false),
		sonne.energy, d.x, d.y, LW.RICHTUNG.x, LW.RICHTUNG.y,
		rad_to_deg(atan2(d.y, d.x)), str(absf(dot_prod - 1.0) < 0.001),
		sonne.range_layer_min, sonne.range_layer_max])


# Für den A/B-Messlauf: Licht aus, Ambient neutral (Zustand wie vor v1.76).
func setze_an(an: bool) -> void:
	if sonne == null or ambient == null:
		return
	sonne.enabled = an
	ambient.color = LW.AMBIENT if an else Color(1, 1, 1, 1)
	print("[LICHT][RIG] umgeschaltet an=%s ambient=%s" % [
		str(an), "#" + ambient.color.to_html(false)])
