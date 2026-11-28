# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_mp_sync.gd"


# ---------- Client: Empfangen ----------
func _coop_client_tick(delta: float) -> void:
	if not is_instance_valid(player):
		return
	# Runde 50: Monster-Geister werden HIER (60+ Hz) zum letzten Ziel
	# interpoliert. Vorher geschah das nur im Paket-Callback (~10 Hz),
	# dadurch ruckelten sie trotz stabiler FPS.
	# (alte Einzelziel-Glaettung ersetzt durch Puffer-Interpolation)
	# Runde 79: Monster aus dem Puffer 100 ms hinter "jetzt" abspielen
	_mob_lerp_to(float(Time.get_ticks_msec()) - MOB_DELAY_MS)
	# Downed-Ringe fuer den Partner auch auf dem Client zeichnen
	for sl in downed.keys():
		if bool(downed[sl]):
			var dp: Node2D = players.get(sl)
			if is_instance_valid(dp):
				_update_downed_ring(int(sl), dp)
	_t_myp += delta
	if _t_myp >= 0.05:
		_t_myp = 0.0
		var ang := _my_aim_deg
		if player.input_direction != Vector2.ZERO:
			ang = rad_to_deg(player.input_direction.angle())
			_my_aim_deg = ang
		NetManager.c_send_input(player.input_direction, player.shoot_held, ang)

func _on_revive_hold(held: bool) -> void:
	_revive_held = held
	# Runde 89: Im Client muss die Anfrage zum Host - sonst kann der Client
	# den Host nie aufwecken (genau das war der Fehler).
	if coop_client and NetManager.active:
		for sl in downed.keys():
			if bool(downed[sl]) and int(sl) != int(my_slot):
				NetManager.c_send_revive(int(sl), held)
				print("[REVIVE] Client sendet Aufweck-Anfrage slot=%d active=%s" % [int(sl), str(held)])
	print("[REVIVE] Knopf %s" % ("gedrueckt - halte 5 s" if held else "losgelassen"))

func _on_revive_request(slot: int, active: bool) -> void:
	_remote_revive[slot] = active
	print("[REVIVE] Host: Client %s Slot %d" % ["weckt" if active else "laesst los", slot])

func _on_downed_state(slot: int, is_downed: bool, hp: int, progress: float) -> void:
	# Runde 78: Der Host sendet den Downed-/Revive-Zustand bereits, aber der
	# Client hat das Signal nie verbunden - dadurch gab es beim Partner
	# weder Ring noch Fortschritt, und der eigene Downed-Zustand kam nie an.
	if not coop_client:
		return
	var was: bool = bool(downed.get(slot, false))
	downed[slot] = is_downed
	if is_downed:
		revive_progress[slot] = progress
		if not was:
			if int(slot) == my_slot:
				ui_manager.show_banner("DU LIEGST - DEIN PARTNER MUSS DICH AUFWECKEN", Color(1.0, 0.40, 0.40))
				print("[NET][REVIVE] eigener Downed-Zustand empfangen")
			else:
				ui_manager.show_banner("PARTNER LIEGT - GEH ZU IHM!", Color(1.0, 0.72, 0.30))
				print("[NET][REVIVE] Partner downed slot=%d" % slot)
	else:
		revive_progress.erase(slot)
		if was:
			if int(slot) == my_slot:
				print("[NET][REVIVE] wieder auf den Beinen")
			else:
				print("[NET][REVIVE] Partner wieder auf den Beinen")

func _on_mobs_synced(data: PackedByteArray) -> void:
	# v1.70 (E11): Gegenstueck zu _send_mob_snapshot - gepacktes Delta.
	if not coop_client or current_state != GameState.PLAYING:
		return
	if data.size() < 5:
		return
	var seq: int = int(data.decode_u16(0))
	if seq <= _mob_seq_last and seq != 0:
		# Aeltere Pakete verwerfen (unreliable = ungeordnet). Seq laeuft bei
		# 65535 ueber: dann ist ein kleiner Wert ein NEUES Paket.
		if not (_mob_seq_last > 65000 and seq < 1000):
			return
	_mob_seq_last = seq
	_mob_pkt_count += 1
	_mob_bytes_in += data.size()
	var p: int = 2
	var voll: bool = (int(data[p]) & 1) == 1
	p += 1
	var n: int = int(data.decode_u16(p))
	p += 2
	var entries: Array = []
	for _i in range(n):
		if p + 10 > data.size():
			break
		var mid: int = int(data.decode_u16(p))
		var mtyp: int = int(data[p + 2])
		var mx: int = int(data.decode_u16(p + 3))
		var my: int = int(data.decode_u16(p + 5))
		var mhp: int = int(data.decode_u16(p + 7))
		var mflip: int = int(data[p + 9])
		p += 10
		entries.append({ "id": mid, "type": mtyp, "x": float(mx), "y": float(my),
			"hp": mhp, "ang": 180.0 if mflip == 1 else 0.0 })
	var n_weg: int = 0
	if p + 2 <= data.size():
		n_weg = int(data.decode_u16(p))
		p += 2
	var weg: Array = []
	for _j in range(n_weg):
		if p + 2 > data.size():
			break
		weg.append(int(data.decode_u16(p)))
		p += 2
	_mob_buf.append({ "t": Time.get_ticks_msec(), "seq": seq, "e": entries })
	while _mob_buf.size() > MOB_BUF_MAX:
		_mob_buf.pop_front()
	for e in entries:
		var id: int = int(e["id"])
		var g = _ghosts.get(id)
		if g == null or not is_instance_valid(g):
			g = _make_light_ghost(int(e["type"]))
			monster_container.add_child(g)
			g.set("net_id", id)
			g.position = Vector2(float(e["x"]), float(e["y"]))
			_ghosts[id] = g
		g.set_meta("hp", int(e["hp"]))
		g.set_meta("ang", float(e["ang"]))
	# Nur ausdruecklich entfernte Geister loeschen (Delta!)
	for id in weg:
		var gg = _ghosts.get(id, null)
		if gg != null and is_instance_valid(gg):
			gg.queue_free()
		_ghosts.erase(id)
	if _mob_pkt_count % 20 == 0:
		print("[SYNC][CLIENT] mob-pakete=%d seq=%d voll=%s neu=%d weg=%d geister=%d bytes=%d" % [
			_mob_pkt_count, seq, str(voll), entries.size(), weg.size(), _ghosts.size(), data.size()])

func _mob_lerp_to(target_ms: float) -> void:
	# Findet zwei Snapshots um target_ms und interpoliert dazwischen
	if _mob_buf.is_empty():
		return
	var a: Dictionary = _mob_buf[0]
	var b: Dictionary = _mob_buf[0]
	for k in range(_mob_buf.size()):
		var sn: Dictionary = _mob_buf[k]
		if float(sn["t"]) <= target_ms:
			a = sn
			b = _mob_buf[k + 1] if k + 1 < _mob_buf.size() else sn
		else:
			break
	var ta: float = float(a["t"])
	var tb: float = float(b["t"])
	var al: float = 0.0
	if tb > ta:
		al = clampf((target_ms - ta) / (tb - ta), 0.0, 1.0)
	var bmap: Dictionary = {}
	for e in b["e"]:
		bmap[int(e["id"])] = e
	for e in a["e"]:
		var id: int = int(e["id"])
		var g = _ghosts.get(id)
		if g == null or not is_instance_valid(g):
			continue
		var pa := Vector2(float(e["x"]), float(e["y"]))
		var pb := pa
		if bmap.has(id):
			var eb: Dictionary = bmap[id]
			pb = Vector2(float(eb["x"]), float(eb["y"]))
		g.position = pa.lerp(pb, al)

func _on_items_synced(data: PackedFloat32Array, types: PackedStringArray, rarities: PackedStringArray) -> void:
	if not coop_client or current_state != GameState.PLAYING:
		return
	var seen: Dictionary = {}
	var i := 0
	var n := 0
	while i + 3 <= data.size() and n < types.size():
		var id := int(data[i])
		var x := data[i + 1]
		var y := data[i + 2]
		seen[id] = true
		if not _item_ghosts.has(id) or not is_instance_valid(_item_ghosts.get(id)):
			var it = item_scene.instantiate()
			it.position = Vector2(x, y)
			it.set_item_type(types[n])
			if it.has_method("set_rarity"):
				it.set_rarity(rarities[n])
			item_container.add_child(it)
			it.set_physics_process(false)
			it.set_process(false)
			if it is Area2D:
				# Runde 109: monitoring NICHT waehrend der Physik-Abfrage umschalten -
				# genau das erzeugte "Can't change this state while flushing queries"
				# und fror beide Geraete ein.
				it.set_deferred("monitoring", false)
			it.net_id = id
			_item_ghosts[id] = it
		i += 3
		n += 1
	for id in _item_ghosts.keys():
		if not seen.has(id):
			var it = _item_ghosts[id]
			if is_instance_valid(it):
				it.queue_free()
			_item_ghosts.erase(id)

func _on_world_synced(score_v: int, combo_v: int, wbiome: String, frz: float, rap: float, gold: float, bhp: int, bmx: int) -> void:
	if not coop_client:
		return
	score = score_v
	combo_count = combo_v
	ui_manager.update_score(score)
	ui_manager.update_buffs(rap, frz, gold)
	if bmx > 0:
		ui_manager.update_boss_hp(bhp, bmx)
	if wbiome != biome_id:
		biome_id = wbiome
		map_generator.set_biome(biome_id)
		ui_manager.show_banner(_biome_name(wbiome), _biome_color(wbiome))

# v1.70 (E13): Der tote Pfad h_send_my_player/coop_player/_on_my_player_synced
# ist entfernt. Es gab nie einen Sender, und die Spielerliste (coop_players)
# uebertraegt den eigenen Slot ohnehin. Der Client-Held laeuft lokal voraus
# (player_controller.lan_local) und wird per Snapshot korrigiert.

func _on_shot_synced(x: float, y: float, angle_deg: float, slot: int = -1) -> void:
	if not coop_client or current_state != GameState.PLAYING:
		return
	_shot_recv_n += 1
	if _shot_recv_n % 20 == 1:
		print("[COOP][SHOT] empfangen=true nr=%d slot=%d" % [_shot_recv_n, slot])
	# v1.70 (E2): Muendungsfeuer nur beim EIGENEN Helden, Projektile fuer alle.
	if slot == my_slot and _client_fires_locally:
		return
	if is_instance_valid(player) and slot == my_slot:
		player.call("play_shot_visual")
	elif slot != my_slot:
		# Fremdschuss: Muendungsfeuer am Geist des Schuetzen
		var gp = partner_node if is_instance_valid(partner_node) else null
		if gp != null and gp.has_method("play_shot_visual"):
			gp.call("play_shot_visual")
	_spawn_cosmetic_projectile(Vector2(x, y), deg_to_rad(angle_deg))

func _on_enemy_shot(x: float, y: float, angle: float, speed: float) -> void:
	# v1.61 (C3): Client sieht das Gegner-Geschoss (Optik, kein Schaden -
	# Treffer rechnet der Host).
	if not coop_client or current_state != GameState.PLAYING:
		return
	_spawn_cosmetic_projectile(Vector2(x, y), angle)
	_proj_sync_n += 1
	if _proj_sync_n % 10 == 1:
		print("[LAN][PROJ] client=true nr=%d pos=(%.0f,%.0f) spd=%.0f" % [_proj_sync_n, x, y, speed])

func _spawn_cosmetic_projectile(pos: Vector2, angle: float) -> void:
	if projectile_scene == null:
		return
	var proj = projectile_scene.instantiate()
	proj.position = pos
	ysort.add_child(proj)
	proj.collision_layer = 0
	proj.collision_mask = 0
	proj.call("set_direction", Vector2.RIGHT.rotated(angle), 320.0)

func _on_coop_game_over() -> void:
	if not coop_client:
		return
	if current_state == GameState.PLAYING:
		_on_player_died()

func _ensure_partner_node() -> void:
	if is_instance_valid(partner_node):
		return
	partner_node = Node2D.new()
	partner_node.name = "LanPartner"
	var spr := Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = TextureManager.get_texture("player")     # Mitspieler = blauer Held
	spr.modulate = Color(1, 1, 1, 0.92)
	partner_node.add_child(spr)
	partner_node.z_index = 5
	ysort.add_child(partner_node)
	partner_target = partner_node.position

func _on_partner_state(x: float, y: float, hp: int, mx: int, weapon_name: String, angle_deg: float, shield: int) -> void:
	_partner_pos = Vector2(x, y)
	_partner_pos_fresh = 1.0
	if current_state != GameState.PLAYING:
		return
	if coop_host:
		return          # Host hat einen echten zweiten Spieler (kein Geist)
	_ensure_partner_node()
	if not is_instance_valid(partner_node):
		return
	var new_target := Vector2(x, y)
	# Runde 49: Geschwindigkeit fuer die Extrapolation messen
	var moved: Vector2 = new_target - partner_target
	if moved.length() > 0.5:
		partner_velocity = moved
		partner_pred_time = 0.12
	partner_target = new_target
	var spr = partner_node.get_node_or_null("Sprite2D")
	if spr:
		spr.rotation = deg_to_rad(angle_deg)
	ui_manager.update_partner(hp, mx, weapon_name, shield)

func _on_partner_gone() -> void:
	clear_partner()

func clear_partner() -> void:
	if is_instance_valid(partner_node):
		partner_node.queue_free()
	partner_node = null
	if ui_manager:
		ui_manager.clear_partner()

func _on_player_died():
	if current_state != GameState.PLAYING:
		return
	# Runde 34: Im Mehrspieler faellt man nicht sofort aus - man wird "downed"
	# und kann vom Partner wieder aufgeweckt werden (2,5 s neben ihm stehen).
	if lan_mode:
		_ldiag("DEATH", "Spieler gefallen - Downed-Zweig (players=%s)" % str(players.keys()))
		for slot in players.keys():
			var pp = players[slot]
			if is_instance_valid(pp) and int(pp.call("get_health")) <= 0:
				var sl: int = int(slot)
				downed[sl] = true
				downed_time[sl] = DOWNED_LIMIT
				revive_progress[sl] = 0.0
				pp.set("downed", true)
				ui_manager.show_banner("SPIELER %d IST GEFALLEN - GEH HIN UND WECK AUF" % sl, Color(1.0, 0.42, 0.42))
				return
	# RUNDEN-Modus (v1.40): gekaufte Versicherung loest statt Run-Ende aus
	if game_mode == 2 and _rm().revive():
		return
	# v1.45 (C12): Tod im Run zaehlt nicht als erledigt, Fortschritt bleibt
	if chal_active and chal_run != null and not bool(chal_run.beendet):
		chal_run._ende(false, "gestorben")
		print("[CHAL][ABBRUCH] id=%s zustand=LAEUFT fortschritt=%d" % [chal_id, int(chal_run.fortschritt)])
	# Co-op: einer faellt -> Run fuer beide beendet
	current_state = GameState.DEAD
	SoundManager.play_death()
	# Meta-Progression (Runde 11/12): Gold + Kartenschalter
	if run_xp > best_run_xp:
		best_run_xp = run_xp
	_check_map_gates()
	_check_season_gates()
	var gained_gold := award_run_gold()
	# Level-Up-Pause sauber aufloesen
	pending_upgrades = 0
	if get_tree().paused:
		get_tree().paused = false
	ui_manager.hide_upgrade_cards()
	# H3: ein offener Hinweis darf den Tod nicht ueberleben
	if _upg_toast_was_open:
		ui_manager.hide_upgrade_toast()
		_upg_toast_was_open = false
		print("[UPG][TOAST] entfernt (run vorbei)")

	# High Score speichern
	if score > high_score:
		high_score = score
		_save_high_score()

	# Death Screen anzeigen
	ui_manager.show_death_screen(score, high_score, gained_gold, gold)

	# v1.72 (A3): Score an die Bestenliste abgeben - EIN Request, nur score > 0.
	# Stufe: ENDLOS nutzt die Schwierigkeitsstufe des Runs, RUNDEN den Rundengrad.
	var lb_stufe: String = Balance.stufe_von_index(difficulty) if game_mode != 2 else round_difficulty
	if Leaderboard != null:
		Leaderboard.report_run(int(score), mode_name(game_mode), lb_stufe,
			APP_VERSION, p_name)
		print("[LB][RUNENDE] score=%d modus=%s stufe=%s version=%s" % [
			int(score), mode_name(game_mode), lb_stufe, APP_VERSION])

	# Runde 49: LAN-Broadcast MIT Daten - die Clients brauchen Score und
	# Gold fuer ihren eigenen Death-Screen.
	if coop_host and NetManager.active:
		NetManager.h_send_game_over_data(int(score), int(high_score), int(gained_gold), int(gold))

	# LAN: Partner ausblenden und Sitzung schliessen (Phase 1)
	if lan_mode:
		clear_partner()
		NetManager.leave()
		lan_mode = false

func _float_item_label(pos: Vector2, item_type: String, rarity: String) -> void:
	var l := Label.new()
	l.text = str(ITEM_NAMES.get(item_type, item_type))
	l.add_theme_font_size_override("font_size", 26)
	var col := Color(1, 1, 1)
	match rarity:
		"rare":
			col = Color(0.45, 0.80, 1.0)
		"epic":
			col = Color(0.85, 0.50, 1.0)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	l.add_theme_constant_override("outline_size", 10)
	l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(240, 30)
	l.position = pos - Vector2(120, 40)
	l.z_index = 20
	ysort.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 46.0, 1.1).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.1).set_delay(0.35)
	tw.tween_callback(l.queue_free)

func _on_chest_item_spawned(item_type: String, position: Vector2, rarity: String = "common"):
	# Runde 36: Pity-Zaehler (nach 10 Kisten ohne Rare ist Rare garantiert)
	if rarity == "rare" or rarity == "epic":
		chests_since_rare = 0
	else:
		chests_since_rare += 1
	_save_profile()
	SoundManager.play("chest")
	_float_item_label(position, item_type, rarity)
	var item = item_scene.instantiate()
	item.set_item_type(item_type)
	if item.has_method("set_rarity"):
		item.set_rarity(rarity)
	item.position = position
	item.connect("picked_up", Callable(self, "_on_item_picked_up"))
	item_container.add_child(item)

func _on_item_picked_up(item_type: String, who: Node2D, rarity: String = "common"):
	# v1.45 (C3/C4/C7): In einer Aufgabe sind bestimmte Pickups gesperrt.
	if chal_active and chal_run != null:
		if item_type.begins_with("weapon") and bool(chal_run.hat("waffen_pickups")):
			print("[CHAL][SPERRE] pickup=%s grund=waffen_pickups id=%s" % [item_type, chal_id])
			return
		if item_type == "heart" and bool(chal_run.hat("herz_pickup")):
			print("[CHAL][SPERRE] pickup=heart grund=herz_pickup id=%s" % chal_id)
			return
		if item_type == "maxhealth" and bool(chal_run.hat("heilung")):
			print("[CHAL][SPERRE] pickup=maxhealth grund=heilung id=%s" % chal_id)
			return
		if item_type == "shield" and bool(chal_run.hat("schild_pickup")):
			print("[CHAL][SPERRE] pickup=shield grund=schild_pickup id=%s" % chal_id)
			return
	SoundManager.play("pickup")
	var p = who if is_instance_valid(who) else player
	if p == null:
		return
	if item_type == "heart":
		# Episches Herz heilt voll
		var amt := 2 if rarity == "epic" else 1
		p.call("heal", amt)
	elif item_type == "shield":
		p.call("add_shield", 2)
	elif item_type == "freeze":
		freeze_time = FREEZE_DURATION
		ui_manager.show_banner("FROST!", Color(0.55, 0.85, 1.0))
		# v1.74 (E2): Der Frost war rein numerisch (Gegner -65 % Tempo), man sah
		# nichts. Jetzt: kalter Bildblitz, Frost-Ring am Spieler, Eis-Tint an
		# allen Gegnern (monster_ai._set_frost_look), Log mit Zahl.
		var ziel: Node2D = p if p is Node2D else player
		if ziel != null and is_instance_valid(ziel):
			FX.bildblitz(self, Color(0.72, 0.90, 1.00), 0.30, 0.12)
			FX.ring(ziel, ziel.global_position, Color(0.70, 0.92, 1.00, 0.95), 210.0, 0.35, 10.0, 9)
			FX.ring(ziel, ziel.global_position, Color(0.95, 0.99, 1.00, 0.85), 120.0, 0.22, 6.0, 10)
			FX.partikel(ziel, ziel.global_position, Color(0.80, 0.95, 1.00), 18, 90.0, 0.40, 5.0)
		var betroffen: int = 0
		for m in get_tree().get_nodes_in_group("monsters"):
			if is_instance_valid(m) and not m.is_queued_for_deletion():
				betroffen += 1
		print("[EFFEKT][FREEZE] gegner=%d faktor=0.35 dauer=%.1f zurueck=false" % [betroffen, FREEZE_DURATION])
	elif item_type == "rapid":
		rapid_time = RAPID_DURATION
		ui_manager.show_banner("SCHNELLFEUER!", Color(1.0, 0.8, 0.3))
	elif item_type == "maxhealth":
		p.call("add_max_health")
		if p == player:
			ui_manager.update_health(p.call("get_health"), p.call("get_max_health"), 1)
		else:
			ui_manager.update_health(p.call("get_health"), p.call("get_max_health"), 2)
	elif item_type.begins_with("weapon"):
		p.call("switch_weapon", item_type)
		# Waffen-HUD aktualisieren (nur fuer den lokalen Spieler)
		if p == player:
			ui_manager.refresh_weapon_hud(player.call("get_owned_weapons"), player.call("get_weapon_key"))
	# Epische Kisten können einen Hut freischalten (Punkt 8)
	if rarity == "epic" and randf() < 0.35:
		_try_unlock_hat()

# v1.56 (Spec A2): Die alte WAVE_BALANCE-Tabelle ist ENTFERNT. Die Wellenwerte
# kommen aus Balance.wave_balance() (core/balance.gd) - eine Zahlenquelle.
func wave_balance() -> Dictionary: return _waves_p().wave_balance()

func xp_multiplier() -> float:
	return float(XP_CURVE_MULT.get(active_map, 1.0))

func shop_price_mult() -> float: return _shopl_p().shop_price_mult()

func shop_price(base: int) -> int: return _shopl_p().shop_price(base)

func _build_shop_offers() -> Array: return _shopl_p()._build_shop_offers()

func _spawn_force_field() -> void:
	# Runde 38: ein wanderndes Kraftfeld - es bremst den Spieler und macht
	# die spaeteren Runden schwer (vor allem nach Boss-Wellen).
	if ZONE_SCENE == null:
		return
	var z = ZONE_SCENE.new()
	var center: Vector2 = map_generator.get_center()
	if is_instance_valid(player):
		center = player.global_position
	var pos: Vector2 = _wave_spawn_pos(center, true)
	var r: float = randf_range(130.0, 200.0)
	z.setup(pos, r)
	z.set_meta("ff_dir", Vector2.RIGHT.rotated(randf() * TAU))
	z.set_meta("ff_r", r)
	# Runde 39: sichtbares Hexagon-Feld (Overlay auf der Zone)
	var hex := Sprite2D.new()
	hex.texture = TextureManager.get_texture("force_field")
	hex.modulate = Color(0.6, 0.9, 1.0, 0.75)
	hex.scale = Vector2(float(r) / 128.0, float(r) / 128.0)
	hex.z_index = 3
	z.add_child(hex)
	var htw := hex.create_tween()
	htw.set_loops()
	htw.tween_property(hex, "rotation", 0.35, 2.4)
	htw.tween_property(hex, "modulate:a", 0.42, 1.3)
	ysort.add_child(z)
	force_fields.append(z)
	ui_manager.show_banner("KRAFTFELD AKTIV - VORSICHT", Color(0.55, 0.75, 1.0))

func _tick_force_fields(delta: float) -> void:
	# Runde 38: Kraftfelder wandern + bremsen den Spieler
	if force_fields.is_empty():
		return
	var slow: bool = false
	var wb: Rect2 = map_generator.get_map_bounds() if map_generator.has_method("get_map_bounds") else Rect2()
	for z in force_fields:
		if not is_instance_valid(z):
			continue
		var d: Vector2 = z.get_meta("ff_dir", Vector2.RIGHT)
		z.position += d * 34.0 * delta
		if wb.size.length() > 0.0:
			if z.position.x < wb.position.x + 120.0 or z.position.x > wb.end.x - 120.0:
				d.x = -d.x
			if z.position.y < wb.position.y + 120.0 or z.position.y > wb.end.y - 120.0:
				d.y = -d.y
			z.set_meta("ff_dir", d.normalized())
		if is_instance_valid(player):
			var rr: float = float(z.get_meta("ff_r", 150.0))
			if player.global_position.distance_to(z.position) < rr:
				slow = true
	if is_instance_valid(player):
		player.speed_mult = 0.65 if slow else maxf(1.0, player.speed_mult)

func _spawn_wave_monsters() -> void:
	# Runde 35b: Monster der aktuellen Welle erzeugen (auch nach Host-Wechsel)
	var center: Vector2 = map_generator.get_center()
	if is_instance_valid(player):
		center = player.global_position
	for i in range(_wave_monster_count()):
		spawn_monster_at(_wave_spawn_pos(center), _pick_random_monster_type())
	_recount_wave()

func _level_ups_gained() -> int:
	return maxi(0, level - wave_start_level)

func _spawn_reinforcement() -> void:
	# Runde 33: Nachschub, damit der Spieler sein Levelziel erreicht
	_reinforce_timer = 2.0
	var n: int = maxi(4, int(round(float(_wave_monster_count()) * 0.35)))
	var center: Vector2 = map_generator.get_center()
	if is_instance_valid(player):
		center = player.global_position
	for i in range(n):
		spawn_monster_at(_wave_spawn_pos(center), _pick_random_monster_type())
	_recount_wave()
	ui_manager.show_banner("NOCH %d LEVEL FUER DEN SHOP" % maxi(0, WAVE_LEVEL_UPS - _level_ups_gained()), Color(0.95, 0.85, 0.35))

func _map_type_weights() -> Dictionary:
	# Runde 35b: eigene Monster-Anteile pro Karte (Mars = mehr Schuetzen,
	# Jungle = mehr Pflanzen/Schweine, Elektro = mehr Technik-Gegner)
	match active_map:
		"mars":
			return { 11: 3.0, 12: 2.0, 15: 3.0, 16: 2.0, 32: 1.2, 19: 1.0, 21: 1.0 }
		# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Zweig bleibt als Daten,
		# active_map kann "jungle" nicht mehr werden.
		"jungle":
			return { 13: 2.0, 17: 2.5, 18: 2.5, 14: 2.0, 31: 1.2, 20: 1.0, 21: 1.0 }
		"volt":
			# Runde 49: Typ 29 = VOLT_SPOOLER (neu), 28 = BOSS_VOLT
			return { 25: 3.0, 26: 2.5, 27: 2.0, 29: 1.8, 33: 1.2, 24: 1.0, 28: 0.6 }
		_:
			return {}

func _wave_monster_count() -> int:
	# Runde 34: aus der Balance-Tabelle
	return int(wave_balance()["count"])

func _send_shop_state() -> void:
	# Runde 33: Shop-Zustand an die Clients (eigene Muenzen, Ready-Flags, Level)
	if not (coop_host and lan_mode):
		return
	var cb := PackedInt32Array()
	var rf := PackedByteArray()
	for i in range(1, 5):
		cb.append(int(slot_coins.get(i, 0)))
		rf.append(1 if bool(shop_ready.get(i, false)) else 0)
	NetManager.h_send_shop_state(cb, rf, level, xp, xp_needed, WAVE_LEVEL_UPS)

func _on_net_shop_offers(ids: PackedStringArray, prices: PackedInt32Array,
		bought: PackedByteArray, buys_left: int, buys_max: int) -> void:
	# Runde 52: Client baut seine Angebotsliste aus der Host-Nachricht.
	# Definitionen (Label/Preis/Rarity) kommen aus SHOP_ITEMS, damit die
	# Karten ihr Aussehen behalten.
	if coop_host:
		return
	shop_offers.clear()
	for i in range(ids.size()):
		var def: Dictionary = {}
		for it in SHOP_ITEMS:
			if str(it["id"]) == str(ids[i]):
				def = it.duplicate(true)
				break
		if def.is_empty():
			for it2 in SHOP_RARE_ITEMS:
				if str(it2["id"]) == str(ids[i]):
					def = it2.duplicate(true)
					break
		if def.is_empty():
			def = {"id": str(ids[i]), "label": str(ids[i]), "price": 1}
		if i < prices.size():
			def["price"] = int(prices[i])
		def["bought"] = (i < bought.size() and int(bought[i]) == 1)
		shop_offers.append(def)
	shop_purchases_left = buys_left
	_sdiag("NET", "Angebote vom Host: %s | Kaeufe=%d/%d" % [str(_shop_offer_ids()), buys_left, buys_max])
	if in_shop:
		if not mp_aktiv():
			ui_manager.show_shop(coins, shop_offers, buys_left, buys_max)

func _on_net_shop_state(coins_by_slot: PackedInt32Array, ready_flags: PackedByteArray,
		level_v: int, xp_v: int, xp_need: int, level_need: int) -> void:
	if not coop_client:
		return
	if coins_by_slot.size() > 0:
		var idx: int = clampi(my_slot - 1, 0, coins_by_slot.size() - 1)
		coins = int(coins_by_slot[idx])
		slot_coins[my_slot] = coins
	level = level_v
	xp = xp_v
	xp_needed = maxi(1, xp_need)
	ui_manager.update_xp(level, xp, xp_needed)
	if in_shop:
		# Runde 52: Nur Gold/Hinweis aktualisieren - der 4-Hz-Tick darf den
		# Shop NICHT neu aufbauen (sonst verschluckte Klicks).
		ui_manager.update_shop_coins(coins, shop_purchases_left, SHOP_BUY_LIMIT)
		ui_manager.update_wave_label(wave, coins, true, shop_time, wave_remaining)

func _on_net_shop_buy(item_id: String) -> void:
	if not coop_host:
		_sdiag("FAIL", "shop_buy empfangen, aber ich bin kein Host (ignoriert)")
		return
	var slot: int = 2
	var pid: int = multiplayer.get_remote_sender_id()
	if pid > 0:
		slot = int(NetManager.slot_of_peer(pid))
	_sdiag("NET", "Client-Anfrage '%s' von peer %d -> Slot %d" % [item_id, pid, slot])
	_apply_shop_purchase(item_id, slot)

func _on_net_shop_ready() -> void:
	if not coop_host:
		return
	var slot: int = 2
	var pid: int = multiplayer.get_remote_sender_id()
	if pid > 0:
		slot = int(NetManager.slot_of_peer(pid))
	shop_ready[slot] = true
	_send_shop_state()
	if _all_players_ready() and bool(shop_ready.get(my_slot, false)):
		_next_wave(true)
