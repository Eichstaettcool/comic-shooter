# sim.gd — v1.83: die eine Bewegungsregel, die Server und Handy identisch rechnen.
# Alles, was später im Spiel ein Spieler tut, muss hier durch: Host simuliert,
# Handy prädiziert. Kein move_and_slide, kein Node - reine Zahlen, damit beide
# Seiten bitgleich rechnen.
class_name MpSim
extends RefCounted

const Proto = preload("res://scripts/net/mp/protocol.gd")

const SPEED: float = 160.0        # muss zu player_controller.SPEED passen
const ACCEL: float = 1600.0
const FRICTION: float = 1800.0


static func leer(id: int) -> Dictionary:
	return {"id": id, "x": 0.0, "y": 0.0, "vx": 0.0, "vy": 0.0, "hp": 100, "flags": 0,
		"speed_mult": 1.0, "drift": 0.0, "slow": 1.0}


# Ein Tick Bewegung - exakt die Regel aus player_controller:
#   ziel = richtung * SPEED * speed_mult * slow
#   velocity = velocity.lerp(ziel, clamp(dt * (1 - drift) * 14, 0, 1))   (Mars-Driftschleim)
#   ohne drift: velocity = ziel
# speed_mult (Items), drift (Karte) und slow (Zeitlupe) stecken im Zustand, damit
# Server und Handy mit denselben Werten rechnen.
static func schritt(p: Dictionary, move: Vector2, dt: float) -> Dictionary:
	var m: Vector2 = move
	if m.length() > 1.0:
		m = m.normalized()
	var sp: float = float(p.get("speed_mult", 1.0))
	var slow: float = float(p.get("slow", 1.0))
	var drift: float = clampf(float(p.get("drift", 0.0)), 0.0, 0.85)
	var v: Vector2 = Vector2(float(p.get("vx", 0.0)), float(p.get("vy", 0.0)))
	var ziel: Vector2 = m * SPEED * sp * slow
	if drift > 0.0:
		v = v.lerp(ziel, clampf(dt * (1.0 - drift) * 14.0, 0.0, 1.0))
	else:
		v = ziel
	var q: Dictionary = p.duplicate()
	q["x"] = float(p.get("x", 0.0)) + v.x * dt
	q["y"] = float(p.get("y", 0.0)) + v.y * dt
	q["vx"] = v.x
	q["vy"] = v.y
	q["flags"] = (int(q.get("flags", 0)) | Proto.EF_MOVING) if v.length() > 1.0 else (int(q.get("flags", 0)) & ~Proto.EF_MOVING)
	return q


# Bewegung mit Wandkontakt. Server und Handy rufen dieselbe Funktion mit derselben
# Wandliste - nur so bleibt die Prädiktion bitgleich. Achsengetrennt, damit man an
# einer Wand entlangrutscht statt haengenzubleiben.
const RADIUS: float = 12.0
const MONSTER_RAD: float = 24.0   # v1.94: Ausweich-Radius gegen Monster (beide Seiten gleich)

static func schritt_mit_waenden(p: Dictionary, move: Vector2, dt: float, waende: Array) -> Dictionary:
	var q: Dictionary = schritt(p, move, dt)
	if waende.is_empty():
		return q
	var alt: Vector2 = Vector2(float(p.get("x", 0.0)), float(p.get("y", 0.0)))
	var neu: Vector2 = Vector2(float(q["x"]), float(q["y"]))
	# X-Achse
	if _trifft(Vector2(neu.x, alt.y), waende):
		neu.x = alt.x
		q["vx"] = 0.0
	# Y-Achse
	if _trifft(Vector2(neu.x, neu.y), waende):
		neu.y = alt.y
		q["vy"] = 0.0
	q["x"] = neu.x
	q["y"] = neu.y
	return q


static func frei(m: Vector2, waende: Array) -> bool:
	return not _trifft(m, waende)


# v1.96 (B196-3): EINMALIGE Korrektur beim Anlegen/Respawn eines Spielers.
# EinSpawn/Teleport kann mitten in einem Monster landen; dann wird der Spieler
# auf den Mindestabstand gesetzt. Alle fehlenden Abstaende werden relativ zur
# UNVERAENDERTEN Startposition gesammelt und einmal angewandt (nicht pro
# Monster nacheinander auf `neu` — das war der Random-Walk-Drift).
# Diese Funktion gehoert zum SPAWN, nicht in den Tick.
static func spawn_ausweichen(p: Dictionary, kreise: Array) -> Dictionary:
	var start: Vector2 = Vector2(float(p.get("x", 0.0)), float(p.get("y", 0.0)))
	var mind: float = MONSTER_RAD + RADIUS
	var push: Vector2 = Vector2.ZERO
	for c in kreise:
		var cv: Vector2 = c
		var d: Vector2 = start - cv
		var dist: float = d.length()
		if dist >= mind:
			continue
		if dist < 0.001:
			d = Vector2(1.0, 0.0)
			dist = 0.0
		push += d.normalized() * (mind - dist)
	if push.length() > mind:
		push = push.normalized() * mind
	p["x"] = start.x + push.x
	p["y"] = start.y + push.y
	return p


# v1.94/v1.96: Kollision gegen Monster IM TICK. Diese Funktion wird auf Server
# (mp_net.gd:476) UND Client (mp_net.gd:660) mit demselben Zustand aufgerufen
# und MUSS zustandslos und bitgleich bleiben.
# Bis v1.95 schob sie den Spieler jedes Ticks aus jedem Monster heraus
# (`neu = cv + d.normalized()*mind`, `neu` veraendert weitergereicht). Bei
# 7 Monstern sprang die Position jeden Tick auf den Rand des zuletzt
# geprueften Monsters -> Random-Walk ueber die Karte. Beleg am Geraet:
# [COUCH][KAM] (640,700) -> (3862,307) trotz move=(1.00,0.09).
# Jetzt: Monster schieben NICHT. Wer von aussen frisch in ein Monster laeuft,
# dessen Bewegung wird blockiert (wie an einer Wand). Wer schon in der Traube
# steht, darf sich frei HERAUSbewegen — genau das war "ich kann sie nicht
# wegbewegen". Kontakt-Schaden kommt weiter ueber Angriffsreichweite (46 > 36),
# nicht ueber physischen Overlap.
static func monster_ausweichen(p: Dictionary, kreise: Array) -> Dictionary:
	var pos: Vector2 = Vector2(float(p.get("x", 0.0)), float(p.get("y", 0.0)))
	var v: Vector2 = Vector2(float(p.get("vx", 0.0)), float(p.get("vy", 0.0)))
	# schritt() setzt q.x = p.x + v.x*dt und q.vx = v.x -> Position vor dem
	# Tick exakt rekonstruierbar. Bei Wandkontakt ist vx=0 und alt.x == pos.x.
	var alt: Vector2 = pos - v * Proto.DT
	var mind: float = MONSTER_RAD + RADIUS
	for c in kreise:
		var cv: Vector2 = c
		if pos.distance_to(c) < mind and alt.distance_to(c) >= mind:
			p["x"] = alt.x
			p["y"] = alt.y
			p["vx"] = 0.0
			p["vy"] = 0.0
			return p
	return p


static func _trifft(m: Vector2, waende: Array) -> bool:
	for w in waende:
		if typeof(w) == TYPE_RECT2:
			var r: Rect2 = w
			if m.x + RADIUS > r.position.x and m.x - RADIUS < r.position.x + r.size.x \
					and m.y + RADIUS > r.position.y and m.y - RADIUS < r.position.y + r.size.y:
				return true
			continue
		# Kartenliste aus map_kollision.gd: {"t":"r"/"c", "p":..., ...}
		var d: Dictionary = w
		var art: String = String(d.get("t", "r"))
		var p: Vector2 = d.get("p", Vector2.ZERO)
		if art == "c":
			var rad: float = float(d.get("rad", 0.0)) + RADIUS
			if m.distance_squared_to(p) < rad * rad:
				return true
		else:
			var s: Vector2 = d.get("size", Vector2.ZERO)
			var h: Vector2 = s * 0.5
			if m.x + RADIUS > p.x - h.x and m.x - RADIUS < p.x + h.x \
					and m.y + RADIUS > p.y - h.y and m.y - RADIUS < p.y + h.y:
				return true
	return false


# Zustand eines Ticks als Snapshot-Entity
static func entity(p: Dictionary) -> Dictionary:
	return {
		"id": int(p.get("id", 0)),
		"typ": int(p.get("typ", 0)),
		"flags": int(p.get("flags", 0)),
		"anim": int(p.get("anim", 0)),
		"x": float(p.get("x", 0.0)),
		"y": float(p.get("y", 0.0)),
		"vx": float(p.get("vx", 0.0)),
		"vy": float(p.get("vy", 0.0)),
		"hp": int(p.get("hp", 1)),
	}
