# map_kollision.gd — v1.83: die Karte als reine Zahlenliste für den neuen Kern.
# Der Bildschirm und jedes Handy bauen dieselbe Liste aus derselben Karte; die
# Prädiktion in sim.gd prüft dagegen. Kein Node-Zugriff im Tick, nur Rechtecke
# und Kreise.
class_name MpMapKollision
extends RefCounted

# obstacles: Array von StaticBody2D (map_generator.obstacles).
# Rueckgabe: Array aus {"t":"r", "p":Vector2, "size":Vector2}
#            oder   {"t":"c", "p":Vector2, "rad":float}
#
# Wichtig: die Hindernis-Koerper haengen als Kind am Sprite (map_generator.
# _add_collision_body), NICHT am Eintrag in `obstacles`. Deshalb wird der ganze
# Kartenbaum abgesucht - sonst kommen nur die vier Randwaende heraus.
const LAYER_WELT: int = 16


static func aus_karte(root: Node) -> Array:
	var liste: Array = []
	if root != null and is_instance_valid(root):
		_sammeln(root, liste)
	return liste


static func _sammeln(n: Node, liste: Array) -> void:
	if n is StaticBody2D and (int((n as StaticBody2D).collision_layer) & LAYER_WELT) != 0:
		for c in n.get_children():
			if not (c is CollisionShape2D):
				continue
			var cs: CollisionShape2D = c
			if cs.disabled or cs.shape == null:
				continue
			var sk: float = cs.global_scale.x
			var p: Vector2 = cs.global_position
			if cs.shape is CircleShape2D:
				liste.append({"t": "c", "p": p, "rad": maxf(2.0, (cs.shape as CircleShape2D).radius * sk)})
			elif cs.shape is RectangleShape2D:
				var s: Vector2 = (cs.shape as RectangleShape2D).size
				liste.append({"t": "r", "p": p, "size": s * sk})
	for k in n.get_children():
		_sammeln(k, liste)


static func aus_obstacles(obstacles: Array) -> Array:
	var liste: Array = []
	for o in obstacles:
		if o == null or not is_instance_valid(o):
			continue
		var basis: Vector2 = (o as Node2D).global_position
		for c in (o as Node).get_children():
			if not (c is CollisionShape2D):
				continue
			var cs: CollisionShape2D = c
			if cs.shape == null or cs.disabled:
				continue
			var p: Vector2 = basis + cs.global_position - (o as Node2D).global_position
			if cs.shape is CircleShape2D:
				liste.append({"t": "c", "p": p, "rad": (cs.shape as CircleShape2D).radius})
			elif cs.shape is RectangleShape2D:
				liste.append({"t": "r", "p": p, "size": (cs.shape as RectangleShape2D).size})
	return liste


static func zaehle(liste: Array) -> Dictionary:
	var r: int = 0
	var c: int = 0
	for w in liste:
		if String(w.get("t", "r")) == "c":
			c += 1
		else:
			r += 1
	return {"rechtecke": r, "kreise": c, "gesamt": liste.size()}
