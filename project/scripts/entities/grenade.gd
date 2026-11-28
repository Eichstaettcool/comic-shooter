extends Node2D

# v1.78 (C1): Granate des Mars-Bombers (scratch/mars_monster.md, Monster 1).
# Zahlen aus dem Konzept, mit dem Code abgeglichen:
#   Flug      1.0 - 1.33 s   (Wurfgeschwindigkeit 240 px/s, Weite 240-320 px)
#   Zuendung  1.8 s          NACH dem Aufprall, nicht ab Wurf
#   Radius    90 px          = 2.8 Tiles bei TILE_SIZE 32
#   Schaden   2
#   Flucht    90 / 160 = 0.5625 s = 34 Frames bei Spielertempo 160 px/s
# Bei 1.8 s Zuendzeit hat der Spieler 108 Frames - dreimal so viel wie noetig.
#
# Ablauf: Flug (Bogen) -> Aufprall (Zuender laeuft, blinkt schneller) -> Explosion.

const TILE := 32.0

var ziel: Vector2 = Vector2.ZERO
var start: Vector2 = Vector2.ZERO
var radius: float = 90.0
var schaden: int = 2
var flug_dauer: float = 1.15
var zuend_dauer: float = 1.8
var bogen: float = 70.0
# v1.78 (C2): dritter Nutzen derselben Technik - "krater" (Terra-Wurm) und
# "schock" (Bruchwerker). Gleiche Mechanik (Flaechenangriff mit Verzoegerung),
# andere Zeichnung und kein Wurf.
var modus: String = "granate"
# v1.78 (C3): letzte Positionen fuer den Schweif (Flugbahn lesbar machen)
var _spur: Array = []

var _t: float = 0.0
var _phase: int = 0        # 0 = Flug, 1 = Zuender, 2 = fertig
var _zuender: float = 0.0
var _gm: Node = null
var _blink: float = 0.0


func setup(von: Vector2, nach: Vector2, gm_node: Node) -> void:
	start = von
	ziel = nach
	_gm = gm_node
	global_position = von
	flug_dauer = clampf(von.distance_to(nach) / 240.0, 1.0, 1.33)
	print("[MON][BOMBE] flug=%.2f zuendung=%.1f radius=%.0f schaden=%d frames_flucht=%.1f weite=%.0f" % [
		flug_dauer, zuend_dauer, radius, schaden,
		radius / 160.0 * 60.0, von.distance_to(nach)])


func setup_effekt(pos: Vector2, m: String, r: float, dmg: int, zuend: float, gm_node: Node) -> void:
	# Krater / Schockwelle: liegt sofort am Boden, kein Bogen, kein Flug.
	start = pos
	ziel = pos
	modus = m
	radius = r
	schaden = dmg
	zuend_dauer = zuend
	flug_dauer = 0.25
	bogen = 0.0
	_gm = gm_node
	global_position = pos
	print("[ORTSEFFEKT] modus=%s radius=%.0f schaden=%d zuendung=%.1f pos=%s" % [
		m, r, dmg, zuend, str(pos.round())])


func _ready() -> void:
	z_index = 3
	set_process(true)


func _draw() -> void:
	# v1.78 (C3): Warnzonen muessen als GEFAHR lesbar sein, nicht als Deko-Kreis.
	# Jede Zone: dicker Rand, Fuellstand von innen wachsend, Fadenkreuz aussen.
	# Dazu zeigt die Granate im Flug ihre Bahn und ihr Ziel am Boden.
	if modus == "krater" or modus == "schock":
		var k: float = clampf(1.0 - _zuender / maxf(0.01, zuend_dauer), 0.0, 1.0)
		var rand: Color = Color(0.98, 0.72, 0.22, 0.95)
		var fuell: Color = Color(0.95, 0.66, 0.22, 0.50)
		if modus == "schock":
			rand = Color(1.0, 0.36, 0.18, 0.95)
			fuell = Color(0.78, 0.18, 0.12, 0.52)
		# Fuellstand: waechst bis zum Rand, zeigt die Restzeit
		draw_circle(Vector2.ZERO, radius * (0.15 + 0.85 * k), fuell)
		# Rand: doppelt (dunkel drunter, hell drueber) - auf Sand und Sandstein lesbar
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 36, Color(0.10, 0.06, 0.04, 0.85), 7.0)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 36, rand, 4.0)
		# Fadenkreuz: vier Striche ueber den Rand hinaus
		for i in range(4):
			var a: float = TAU * float(i) / 4.0
			var d: Vector2 = Vector2(cos(a), sin(a))
			draw_line(d * (radius + 4.0), d * (radius + 16.0), rand, 4.0)
		if modus == "schock":
			# acht Strahlen nach aussen - liest sich als "Druckwelle kommt"
			for i in range(8):
				var b: float = TAU * float(i) / 8.0
				var e: Vector2 = Vector2(cos(b), sin(b))
				draw_line(e * radius * 0.35, e * radius * 0.95, Color(1.0, 0.55, 0.25, 0.30 + 0.35 * k), 3.0)
		return

	# --- geworfene Granate ---
	if _phase == 0:
		# Flugbahn: gestrichelte Linie vom Abwurf zum Ziel, plus Zielmarkierung.
		var von: Vector2 = start - global_position
		var bis: Vector2 = ziel - global_position
		var laenge: float = von.distance_to(bis)
		if laenge > 1.0:
			var stuecke: int = int(laenge / 18.0)
			for i in range(stuecke):
				if i % 2 == 0:
					var a0: float = float(i) / float(maxi(1, stuecke))
					draw_line(von.lerp(bis, a0), von.lerp(bis, a0 + 0.5 / float(maxi(1, stuecke))),
						Color(1.0, 0.85, 0.45, 0.45), 2.0)
		# Zielmarkierung am Boden: Ring + Kreuz, solange die Granate fliegt
		draw_arc(bis, radius, 0.0, TAU, 32, Color(1.0, 0.85, 0.30, 0.55), 3.0)
		draw_line(bis + Vector2(-radius - 8, 0), bis + Vector2(-radius + 6, 0), Color(1.0, 0.85, 0.30, 0.75), 3.0)
		draw_line(bis + Vector2(radius - 6, 0), bis + Vector2(radius + 8, 0), Color(1.0, 0.85, 0.30, 0.75), 3.0)
		draw_line(bis + Vector2(0, -radius - 8), bis + Vector2(0, -radius + 6), Color(1.0, 0.85, 0.30, 0.75), 3.0)
		draw_line(bis + Vector2(0, radius - 6), bis + Vector2(0, radius + 8), Color(1.0, 0.85, 0.30, 0.75), 3.0)
	# Schweif: wer die Bahn nicht lesen kann, sieht wenigstens die Richtung
	if _spur.size() >= 2:
		for i in range(1, _spur.size()):
			var a1: float = float(i) / float(_spur.size())
			draw_line((_spur[i - 1] as Vector2) - global_position, (_spur[i] as Vector2) - global_position,
				Color(1.0, 0.68, 0.20, 0.10 + 0.45 * a1), 2.0 + 3.0 * a1)
	var kern: Color = Color(1.0, 0.78, 0.25)
	if _phase == 1:
		var f: float = 0.5 + 0.5 * sin(_blink * (6.0 + 10.0 * (1.0 - _zuender / zuend_dauer)))
		kern = Color(1.0, 0.25, 0.15).lerp(Color(1.0, 0.95, 0.6), f)
	# harter Rand in allen Lagen - vorher war die Granate auf Sand fast unsichtbar
	draw_circle(Vector2.ZERO, 11.0, Color(0.08, 0.06, 0.06, 0.9))
	draw_circle(Vector2.ZERO, 8.5, kern)
	draw_circle(Vector2(-2, -2), 2.6, Color(1, 1, 1, 0.9))
	if _phase == 1:
		# Warnkreis am Boden: zeigt den Explosionsradius VOR der Explosion
		var a: float = 0.55 + 0.30 * sin(_blink * 8.0)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(1.0, 0.35, 0.20, a), 5.0)
		draw_circle(Vector2.ZERO, radius * (1.0 - _zuender / maxf(0.01, zuend_dauer)) * 0.9,
			Color(1.0, 0.30, 0.15, 0.20))


func _process(delta: float) -> void:
	_blink += delta
	if _phase == 0:
		_spur.append(global_position)
		if _spur.size() > 9:
			_spur.pop_front()
	if _phase == 0:
		_t += delta
		var k: float = clampf(_t / flug_dauer, 0.0, 1.0)
		global_position = start.lerp(ziel, k) + Vector2(0, -sin(k * PI) * bogen)
		if k >= 1.0:
			_phase = 1
			global_position = ziel
			print("[MON][BOMBE] aufprall=true zuender=%.1fs pos=%s" % [zuend_dauer, str(ziel.round())])
		queue_redraw()
	elif _phase == 1:
		_zuender += delta
		queue_redraw()
		if _zuender >= zuend_dauer:
			_explodieren()


func _explodieren() -> void:
	_phase = 2
	print("[MON][BOMBE] explosion=true radius=%.0f schaden=%d" % [radius, schaden])
	# Treffer pruefen: nur der Spieler, Monster sind immun (sonst killt sich die Karte selbst)
	if _gm != null and is_instance_valid(_gm):
		var pl = _gm.get("player")
		if pl != null and is_instance_valid(pl) and pl is Node2D:
			var d: float = (pl as Node2D).global_position.distance_to(global_position)
			if d <= radius:
				print("[MON][BOMBE] treffer=true abstand=%.0f" % d)
				_gm.call("_on_monster_damage_player", schaden)
			else:
				print("[MON][BOMBE] treffer=false abstand=%.0f (ausserhalb)" % d)
	# Explosionsbild: kurz aufblitzender Ring, dann weg
	var fx := Node2D.new()
	fx.set_script(load("res://scripts/systems/grenade_fx.gd"))
	fx.set("radius", radius)
	get_parent().add_child(fx)
	fx.global_position = global_position
	queue_free()
