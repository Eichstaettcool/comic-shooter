class_name MonsterPhases
extends RefCounted

# A6 (SPEC A6, Variante B): Phasen-Teil von monster_ai.gd -
# Typ-Schalter (process_phase), Boss-Phasenwechsel, Sonderangriffe und Zustandstakt.
# Reine Verschiebung: Zugriffe auf das Monster laufen ausschliesslich ueber `host`.
var host: Node = null

# Spiegel von monster_ai.gd - Enum ist nicht ueber host erreichbar,
# Reihenfolge muss identisch bleiben.
enum MonsterType { GREEN, RED, BLUE, PURPLE, YELLOW, PINK, ORANGE, BOSS, BURROWER, GOLEM, PYRO, MARS_ALIEN, MARS_ROVER, ROBO_APE, BIG_FLOWER, MARS_DRONE, MARS_GUARD, ROBO_TIGER, VINE_TRAP, BOSS_MARS, BOSS_JUNGLE, BOSS_EARTH, MINI_EARTH, MINI_MARS, MINI_JUNGLE, VOLT_DRONE, VOLT_TROOPER, VOLT_SPIDER, BOSS_VOLT, VOLT_SPOOLER, MINI_VOLT, SPORENBRUT, SCHILD, HEROLD, SPORE, MARS_BOMBER, MARS_WURM, MARS_POLYP, MARS_ZIELER, MARS_TITAN, VOLT_GRINDER, VOLT_KONDENSATOR, VOLT_WAECHTER, VOLT_GEIST, VOLT_UEBERLADER }


func process_phase(delta: float, direction: Vector2, dist: float, spd_mult: float) -> void:
	if host.type == MonsterType.YELLOW and dist < 320.0:
		# WERFER: bleibt auf Abstand und schießt
		host.velocity = Vector2.ZERO
		if direction.x > 0:
			host.sprite.flip_h = false
		elif direction.x < 0:
			host.sprite.flip_h = true
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null:
			host.shoot_timer = 3.0
			host.gm.call("spawn_projectile", host.global_position + direction * 22.0, direction, host.damage_amount, 175.0)
	elif host.type == MonsterType.PYRO:
		# FEUERWERFER (Lava): hält Abstand, wirft große Feuerbälle
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		if dist > 460.0:
			host.velocity = direction * host.speed * spd_mult
		elif dist < 320.0:
			host.velocity = -direction * host.speed * 0.8 * spd_mult
		else:
			host.velocity = Vector2.ZERO
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 620.0:
			host.shoot_timer = 3.0
			host.gm.call("spawn_projectile", host.global_position + direction * 26.0, direction, host.damage_amount, 210.0)
	elif host.type == MonsterType.MARS_BOMBER:
		# v1.78 (C1): GRANATWERFER. Haelt 220-460 px Abstand, wirft alle 3.4 s eine
		# Granate auf die VORAUSBERECHNETE Spielerposition (Vorhalt 0.4 s). Die
		# Granate selbst traegt Zuendung und Flaechenschaden (entities/grenade.gd).
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		if dist > 460.0:
			host.velocity = direction * host.speed * spd_mult
		elif dist < 220.0:
			host.velocity = -direction * host.speed * 0.7 * spd_mult
		else:
			host.velocity = Vector2.ZERO
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 520.0:
			host.shoot_timer = 3.4
			_werfe_granate()
	elif host.type == MonsterType.MARS_WURM:
		# v1.78 (C2): TERRA-WURM. Graebt sich ein und legt drei Krater in einer
		# Linie auf die Spur des Spielers. Krater: Radius 64 px, Zuendung 1.1 s,
		# 1 Schaden je Krater. Fluchtweg 64/160 = 0.4 s = 24 Frames < 66 Frames.
		host.velocity = direction * host.speed * spd_mult * 0.8
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 420.0:
			host.shoot_timer = 4.6
			_kraterlinie()
	elif host.type == MonsterType.MARS_POLYP:
		# v1.78 (C2): SAUG-POLYP. Steht fest (speed 0) und zieht den Spieler in
		# sein Feld: Radius 120 px, Zug 25 px/s, Feld 3.0 s, 1 Schaden pro 1.5 s.
		host.velocity = Vector2.ZERO
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		if dist <= 120.0 and host.field_cd <= 0.0 and host.gm != null:
			host.field_cd = 3.0
			_feld_start()
		if host.field_cd > 0.0:
			host.field_cd -= delta * host._frost_faktor
			_zug_ausueben(delta)
			host.ability_cd -= delta * _volt_ladung()
			if host.ability_cd <= 0.0 and dist <= 120.0:
				host.ability_cd = 1.5
				_sog_schaden()
	elif host.type == MonsterType.MARS_ZIELER:
		# v1.78 (C2): ZIELER. Haelt 300-520 px Abstand, laedt 1.6 s eine Ziellinie
		# und schiesst dann einen Lanzer entlang der Linie (28 px breit, 2 Schaden).
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		if dist > 520.0:
			host.velocity = direction * host.speed * spd_mult
		elif dist < 300.0:
			host.velocity = -direction * host.speed * spd_mult
		else:
			host.velocity = Vector2.ZERO
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 620.0:
			host.shoot_timer = 3.6
			_zielschuss()
	elif host.type == MonsterType.MARS_TITAN:
		# v1.78 (C2): BRUCHWERKER. Stampft nach 1.2 s Laden eine Schockwelle:
		# Radius 72 px, 2 Schaden, Rueckstoss 90 px. Fluchtweg 27 Frames < 72.
		host.velocity = direction * host.speed * spd_mult * 0.9
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 150.0:
			host.shoot_timer = 3.2
			_schockwelle()
	elif host.type == MonsterType.VOLT_GRINDER:
		# v1.80 (Volt-Konzept): GRINDER. Laeuft auf den Spieler zu und brennt eine
		# Funken-Spur in den Boden: kleine Flaeche, kurze Zuendung, alle 0,4 s.
		host.velocity = direction * host.speed * spd_mult
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null:
			host.shoot_timer = 0.4
			host.gm.call("spawn_ortseffekt", host.global_position, "schock", 22.0, 1, 0.30)
	elif host.type == MonsterType.VOLT_KONDENSATOR:
		# Kondensator: steht still, laedt 2,5 s und entlaedt einen Ring (100 px).
		host.velocity = Vector2.ZERO
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 260.0:
			host.shoot_timer = 4.5
			print("[MON][VOLT] kondensator laedt=2.5 radius=100")
			host.gm.call("spawn_ortseffekt", host.global_position, "schock", 100.0, host.damage_amount, 2.5)
	elif host.type == MonsterType.VOLT_WAECHTER:
		# Waechter: langsam, schwer, stossen den Spieler weg. Die Reflektion aus dem
		# Konzept braucht einen Eingriff in den Trefferpfad - bewusst NICHT gemacht
		# (abgenommenes System). Ersatz: Druckwelle bei Kontakt.
		host.velocity = direction * host.speed * spd_mult * 0.9
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 80.0:
			host.shoot_timer = 2.5
			host.gm.call("spawn_ortseffekt", host.global_position, "schock", 70.0, host.damage_amount, 0.9)
	elif host.type == MonsterType.VOLT_GEIST:
		# Geist: springt zum naechsten Pylon in Sichtweite (max 320 px).
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.velocity = direction * host.speed * spd_mult
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist > 120.0:
			host.shoot_timer = 5.0
			_sprung()
	elif host.type == MonsterType.VOLT_UEBERLADER:
		# Ueberlader: markiert den Spieler, nach 2 s schlaegt der Blitz ein.
		host.velocity = direction * host.speed * spd_mult * 0.8
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 620.0:
			host.shoot_timer = 4.2
			_markiere()
	elif host.type == MonsterType.BURROWER:
		# GRABER (Wüste): gräbt sich unter und taucht beim Helden wieder auf
		host.velocity = direction * host.speed * spd_mult
		if direction != Vector2.ZERO:
			host.sprite.flip_h = direction.x < 0.0
		host.burrow_timer -= delta
		if host.burrow_timer <= 0.0 and dist > 240.0 and host.gm != null:
			host.burrow_timer = 4.0
			host._burrow_near()
	elif host.type == MonsterType.MARS_ALIEN:
		# MARS-MAENNCHEN: schwebt auf Abstand und schiesst Strahlen
		host.velocity = Vector2.ZERO
		if dist > 400.0:
			host.velocity = direction * host.speed * spd_mult
		elif dist < 260.0:
			host.velocity = -direction * host.speed * 0.7 * spd_mult
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 460.0:
			host.shoot_timer = 2.8
			host.gm.call("spawn_projectile", host.global_position + direction * 24.0, direction, host.damage_amount, 210.0)
	elif host.type == MonsterType.MARS_ROVER:
		# MARS-ROVER: faehrt langsam, rammt dann in Schueben (kurze Anlauf-Warnung)
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.charge_timer -= delta
		if host.charge_timer <= 0.0:
			host.charge_timer = 2.8
			host.charge_state = 1 - host.charge_state
			host.charge_hold = 0.45 if host.charge_state == 1 else 1.4
		host.charge_hold -= delta
		if host.charge_state == 1 and host.charge_hold <= 0.0:
			host.velocity = host.charge_dir * host.speed * 4.6 * spd_mult
		elif host.charge_state == 1:
			host.charge_dir = direction
			host.velocity = direction * host.speed * 0.4 * spd_mult
		else:
			host.velocity = direction * host.speed * spd_mult
	elif host.type == MonsterType.ROBO_APE:
		# ROBO-AFFE: wirft Bananen
		host.velocity = Vector2.ZERO
		if dist > 330.0:
			host.velocity = direction * host.speed * spd_mult
		elif dist < 190.0:
			host.velocity = -direction * host.speed * 0.6 * spd_mult
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 470.0:
			host.shoot_timer = 2.7
			host.gm.call("spawn_banana", host.global_position + direction * 26.0, direction, 1, 195.0)
	elif host.type == MonsterType.BIG_FLOWER:
		# RIESENBLUME: verwurzelt, spuckt Sporen
		host.velocity = Vector2.ZERO
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 430.0:
			host.shoot_timer = 3.1
			host.gm.call("spawn_projectile", host.global_position + direction * 20.0, direction, host.damage_amount, 175.0)
	elif host.type == MonsterType.MARS_DRONE:
		# MARS-DROHNE: stuermt direkt auf den Helden zu (Kamikaze)
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.velocity = direction * host.speed * spd_mult
	elif host.type == MonsterType.MARS_GUARD:
		# MARS-WAECHTER: langsam, aber gepanzert und schwer
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.velocity = direction * host.speed * spd_mult
	elif host.type == MonsterType.ROBO_TIGER:
		# ROBO-TIGER: schnelle Kurzattacken
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.charge_timer -= delta
		if host.charge_timer <= 0.0:
			host.charge_timer = 1.9
			host.charge_state = 1 - host.charge_state
			host.charge_hold = 0.34 if host.charge_state == 1 else 1.5
		host.charge_hold -= delta
		if host.charge_state == 1 and host.charge_hold > 0.0:
			host.charge_dir = direction
			host.velocity = direction * host.speed * spd_mult
		else:
			host.velocity = direction * host.speed * 0.35 * spd_mult
	elif host.type == MonsterType.VOLT_DRONE:
		# ELEKTRO-DROHNE: schwebt ueber dem Boden, saust auf den Helden zu
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.sprite.position.y = host.base_sprite_pos.y - 6.0 + sin(host.anim_time * 4.0) * 3.0
		host.velocity = direction * host.speed * 0.9 * spd_mult
	elif host.type == MonsterType.VOLT_TROOPER:
		# SPULENTROOPER (alt): laeuft deckungsuchend, feuert Einzelschuesse
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		host.velocity = direction * host.speed * spd_mult
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 520.0:
			host.shoot_timer = 2.4
			host.gm.call("spawn_projectile", host.global_position + direction * 26.0, direction, host.damage_amount, 240.0)
	elif host.type == MonsterType.VOLT_SPOOLER:
		# Runde 49: NEUER Gegner - SPULENTROOPER. Langsam und zaeh,
		# haelt auf mittlere Distanz und schiesst eine 3er-Salve.
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		if dist > 420.0:
			host.velocity = direction * host.speed * spd_mult
		elif dist < 210.0:
			host.velocity = -direction * host.speed * 0.55 * spd_mult
		else:
			host.velocity = Vector2.ZERO
		host.ranged = true
		host.shoot_timer -= delta * host._frost_faktor
		if host.shoot_timer <= 0.0 and host.gm != null and dist < 560.0:
			host.shoot_timer = 3.4
			# Salve: 3 Kugeln leicht gestreut
			for k in range(-1, 2):
				var ds := direction.rotated(float(k) * 0.20)
				host.gm.call("spawn_projectile", host.global_position + ds * 30.0, ds, host.damage_amount, 215.0)

	elif host.type == MonsterType.VINE_TRAP:
		# RANKENFALLE: verwurzelt, schnappt zu wenn der Held nahe kommt
		host.velocity = Vector2.ZERO
		if direction.x != 0.0:
			host.sprite.flip_h = direction.x < 0.0
		if host.charge_state == 1:
			host.charge_hold -= delta
			host.velocity = host.charge_dir * 250.0
			if host.charge_hold <= 0.0:
				host.charge_state = 0
				host.charge_timer = 1.7
		else:
			host.charge_timer -= delta
			if host.charge_timer <= 0.0 and dist < 185.0:
				host.charge_state = 1
				host.charge_hold = 0.32
				host.charge_dir = direction
	elif host.type == MonsterType.BOSS:
		host._boss_pattern(delta, direction, dist, spd_mult)
	elif host.is_biome_boss():
		# Runde 49: Vorher stand hier eine feste Typ-Liste
		# (BOSS_MARS/JUNGLE/EARTH) - BOSS_VOLT fehlte, dadurch
		# griff der Volt-Boss NICHT an.
		host._biome_boss(delta, direction, dist, spd_mult)
	elif host.is_mini_boss():
		# Runde 49: Die Mini-Bosse haben ihr eigenes Muster
		host._mini_boss_pattern(delta, direction, dist, spd_mult)


# ------------------------------------------------------------------ Boss-Phasenwechsel


func _check_phase2() -> void:
	# v1.63 (H4/H5): Wechsel bei 60 % HP - einmalig, mit Wut-Skin und Telegraph
	if not host.is_boss() or host.boss_phase >= 2:
		return
	if float(host.current_health) / maxf(1.0, float(host.max_health)) > 0.60:
		return
	host.boss_phase = 2
	host.bal_invuln_until_ms = Time.get_ticks_msec() + 1000
	host.p2_step = 0
	host.boss_state = 5
	host.boss_telegraph = 0.9
	host.boss_timer = 0.9
	# sichtbar: roetlicher Panzer, Glow, kurz groesser
	host.sprite.modulate = Color(1.45, 0.66, 0.62)
	var tw: Tween = host.create_tween()
	tw.tween_property(host.sprite, "scale", host.base_scale * 1.14, 0.30).set_trans(Tween.TRANS_BACK)
	tw.tween_property(host.sprite, "scale", host.base_scale, 0.25)
	if host.aura == null:
		host.aura = Sprite2D.new()
		host.aura.name = "WutAura"
		host.aura.texture = TextureManager.get_texture("glow_common")
		host.aura.z_index = -1
		host.add_child(host.aura)
	host.aura.visible = true
	host.aura.modulate = Color(1.5, 0.30, 0.25, 0.55)
	host.aura.scale = Vector2(1.5, 1.5)
	var muster_name: String = "ring+doppelsprung"
	match host.type:
		MonsterType.BOSS_MARS:
			muster_name = "kraterlinie"
		MonsterType.BOSS_JUNGLE:
			muster_name = "sporenkranz"
		MonsterType.BOSS_VOLT:
			muster_name = "blitzkette"
	print("[BOSS][PHASE] phase=2 muster=%s telegraph=0.9 skin=wut hp=%d/%d biom=%s" % [
		muster_name, host.current_health, host.max_health, host.gm.biome_id if host.gm != null else "?"])


# ------------------------------------------------------------------ Zustandstakt (Variante B)


func _tick_lifetime(delta: float) -> void:
	if host.life_left <= 0.0:
		return
	host.life_left -= delta
	if host.life_left <= 0.0:
		# Spore zerfaellt - zaehlt NICHT als Kill und nicht zur Runde
		print("[MON][SPORE] zerfallen nach 8 s")
		host.queue_free()


func _aura_tick_fn(delta: float) -> void:
	# v1.41 (M3): HEROLD bufft Monster im Radius 180 px mit +25 % Tempo
	if host.aura_radius <= 0.0:
		return
	host._aura_tick -= delta
	if host._aura_tick > 0.0:
		return
	host._aura_tick = 0.25
	var gebufft: int = 0
	for m in host.get_tree().get_nodes_in_group("monsters"):
		if m == host or not is_instance_valid(m):
			continue
		if (m as Node2D).global_position.distance_to(host.global_position) > host.aura_radius:
			continue
		if not m.has_method("apply_aura_buff"):
			continue
		m.call("apply_aura_buff", host.aura_speed)
		gebufft += 1
	print("[MON][AURA] gebufft=%d radius=%.0f bonus=%.0f%%" % [
		gebufft, host.aura_radius, (host.aura_speed - 1.0) * 100.0])


func apply_aura_buff(faktor: float) -> void:
	# vom Herold gerufen: Tempo-Bonus mit 0,6 s Nachlauf
	if not host.has_meta("aura_orig_speed"):
		host.set_meta("aura_orig_speed", host.speed)
	host.aura_buff_t = 0.6
	host.speed = float(host.get_meta("aura_orig_speed")) * faktor


func _tick_aura_buff(delta: float) -> void:
	if host.aura_buff_t > 0.0:
		host.aura_buff_t -= delta
		if host.aura_buff_t <= 0.0 and host.has_meta("aura_orig_speed"):
			host.speed = float(host.get_meta("aura_orig_speed"))
			host.remove_meta("aura_orig_speed")


func _volt_ladung() -> float:
	# v1.82 (A3): Im Volt-Blackout laden Monsterfaehigkeiten nur mit 60 %.
	# Wird an jeder Faehigkeits-Uhr als Faktor multipliziert.
	if host.gm != null and host.gm.has_method("volt_monster_ladung"):
		return float(host.gm.call("volt_monster_ladung"))
	return 1.0


func _set_frost_look(an: bool) -> void:
	host._frost_an = an
	if not an:
		if host._frost_rand != null and is_instance_valid(host._frost_rand):
			host._frost_rand.queue_free()
		host._frost_rand = null
		return
	if host._frost_rand != null and is_instance_valid(host._frost_rand):
		return
	if host.sprite == null or not is_instance_valid(host.sprite):
		return
	# Kind des Koerpers: Skalierung/Position/Bewegung kommen automatisch mit,
	# `show_behind_parent` legt den Rand hinter die Figur (kein zweiter Draw-Call
	# fuer Positionierung, nur fuer die Textur).
	var r := Sprite2D.new()
	r.name = "FrostRand"
	r.texture = host.sprite.texture
	r.centered = host.sprite.centered
	r.offset = Vector2.ZERO
	r.position = Vector2.ZERO
	r.scale = Vector2(1.12, 1.12)
	r.modulate = Color(0.88, 0.97, 1.00, 0.75)
	r.show_behind_parent = true
	host.sprite.add_child(r)
	host._frost_rand = r
	print("[EFFEKT][FREEZE] rand_an=true gegner=%s" % host.name)


# ================================================================
# v1.78 (C2): Sonderangriffe der neuen Mars-Monster
# ================================================================


func _werfe_granate() -> void:
	# Telegrafie 0.4 s: der Auswurftrichter leuchtet auf, dann fliegt die Granate.
	var pl = host.gm.get("player") if host.gm != null else null
	if pl == null or not is_instance_valid(pl):
		return
	var pv: Vector2 = Vector2.ZERO
	if pl is CharacterBody2D:
		pv = (pl as CharacterBody2D).velocity
	var ziel: Vector2 = (pl as Node2D).global_position + pv * 0.4
	print("[MON][BOMBE][TELEGRAF] dauer=0.40 ziel=%s vorhalt_px=%.0f" % [
		str(ziel.round()), (pv * 0.4).length()])
	if host.sprite != null and is_instance_valid(host.sprite):
		var tw: Tween = host.create_tween()
		tw.tween_property(host.sprite, "modulate", Color(1.7, 1.45, 0.75), 0.2)
		tw.tween_property(host.sprite, "modulate", Color(1, 1, 1), 0.2)
	host.gm.call("spawn_grenade", host.global_position, ziel)


func _kraterlinie() -> void:
	# Drei Krater in Blickrichtung des Spielers, 72 px auseinander (Konzept).
	var pl = host.gm.get("player") if host.gm != null else null
	if pl == null or not is_instance_valid(pl):
		return
	var ziel: Vector2 = (pl as Node2D).global_position
	var dir: Vector2 = (ziel - host.global_position).normalized()
	# v1.78 (C3): Der erste Krater liegt NICHT exakt auf dem Spieler, sondern mit
	# Vorhalt davor - drei deckungsgleiche Ringe auf dem Spieler wirkten wie ein
	# Grafikfehler ("random Kreise") und man konnte die Angriffsrichtung nicht lesen.
	var vor: Vector2 = pl.get("velocity") if pl.get("velocity") != null else Vector2.ZERO
	ziel += (vor as Vector2) * 0.45
	print("[MON][KRATER] linie=3 radius=52 zuendung=1.1+0.22 je Stueck abstand_px=88 vorhalt=true")
	for i in range(3):
		var p: Vector2 = ziel + dir * (88.0 * float(i))
		# gestaffelt: der zweite Knall kommt 0.22 s spaeter, der dritte 0.44 s
		host.gm.call("spawn_ortseffekt", p, "krater", 52.0, 1, 1.1 + 0.22 * float(i))


func _feld_start() -> void:
	var pl = host.gm.get("player") if host.gm != null else null
	if pl == null or not is_instance_valid(pl):
		return
	host._feld_ziel = pl
	print("[MON][FELD] start=true radius=120 zug=25 dauer=3.0")


func _zug_ausueben(delta: float) -> void:
	# Zieht den Spieler leicht zum Polypen. Bewusst klein (25 px/s): der Spieler
	# muss gegenlenken koennen, sonst ist der Raum nicht verlassbar.
	if host._feld_ziel == null or not is_instance_valid(host._feld_ziel):
		return
	var pd: float = (host.global_position - (host._feld_ziel as Node2D).global_position).length()
	if pd > 120.0:
		return
	var z: Vector2 = (host.global_position - (host._feld_ziel as Node2D).global_position).normalized()
	(host._feld_ziel as Node2D).global_position += z * 25.0 * delta


func _sprung() -> void:
	# v1.80: Zielpunkt in Blickrichtung, max 320 px, nicht in eine Wand.
	var pl = host.gm.get("player") if host.gm != null else null
	if pl == null or not is_instance_valid(pl):
		return
	var ziel: Vector2 = (pl as Node2D).global_position
	# nur bis 320 px springen, danach versetzt landen
	var d: Vector2 = ziel - host.global_position
	if d.length() > 320.0:
		ziel = host.global_position + d.normalized() * 320.0
	print("[MON][VOLT] geist sprung von=%s nach=%s" % [str(host.global_position.round()), str(ziel.round())])
	host.global_position = ziel


func _markiere() -> void:
	# v1.80: Fadenkreuz auf den Spieler, Blitz nach 2,0 s an DIESER Stelle.
	var pl = host.gm.get("player") if host.gm != null else null
	if pl == null or not is_instance_valid(pl):
		return
	var ziel: Vector2 = (pl as Node2D).global_position
	print("[MON][VOLT] ueberlader markiert=%s laden=2.0 radius=56" % str(ziel.round()))
	host.gm.call("spawn_ortseffekt", ziel, "schock", 56.0, host.damage_amount, 2.0)


func _sog_schaden() -> void:
	# v1.78 (C2): Der Polyp soll nicht harmlos sein - 1 Schaden je 1.5 s, solange
	# der Spieler im Feld steht. Fehlte in der ersten Fassung.
	if host.gm == null:
		return
	host.gm.call("_on_monster_damage_player", host.damage_amount)
	print("[MON][FELD] saug=true schaden=%d" % host.damage_amount)


func _zielschuss() -> void:
	var pl = host.gm.get("player") if host.gm != null else null
	if pl == null or not is_instance_valid(pl):
		return
	var ziel: Vector2 = (pl as Node2D).global_position
	print("[MON][ZIEL] laden=1.6 schuss=true speed=200 von=%s" % str(host.global_position.round()))
	# v1.78 (C3): erst die sichtbare Schusslinie (zeigt die Herkunft), sie feuert
	# nach 1.6 s selbst. Vorher kam der Schuss ohne Vorwarnung aus dem Nichts.
	host.gm.call("spawn_schusslinie", host.global_position, ziel, host.damage_amount, 200.0, 1.6)


func _schockwelle() -> void:
	print("[MON][SCHOCK] laden=1.2 radius=72 schaden=%d" % host.damage_amount)
	if host.gm != null:
		host.gm.call("spawn_ortseffekt", host.global_position, "schock", 72.0, host.damage_amount, 1.2)
