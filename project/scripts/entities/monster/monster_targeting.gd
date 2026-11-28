class_name MonsterTargeting
extends RefCounted

# A6 (SPEC A6): Zielauswahl aus monster_ai.gd - reine Funktionen ohne Zustand.
# `gm` und die eigene Position kommen als Argumente; keine host-Referenz noetig.

static func players_alive(gm: Node) -> Array:
	# Runde 54: alle lebenden Spieler (nicht downed, kein Zuschauer)
	var out: Array = []
	if gm == null:
		return out
	var ps = gm.get("players")
	if ps == null:
		return out
	for s in ps.keys():
		var p = ps[s]
		if not is_instance_valid(p):
			continue
		if bool(p.get("downed")) or bool(p.get("spectating")):
			continue
		out.append(p)
	return out


static func nearest_player(gm: Node, from: Vector2):
	var best = null
	var bd: float = 1e20
	for p in players_alive(gm):
		var d: float = from.distance_to(p.global_position)
		if d < bd:
			bd = d
			best = p
	return best
