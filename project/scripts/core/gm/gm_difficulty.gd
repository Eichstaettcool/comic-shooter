# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_mp_events.gd"


func diff_data() -> Dictionary:
	return DIFFICULTY[clampi(difficulty, 0, DIFFICULTY.size() - 1)]

func set_difficulty(d: int) -> void:
	difficulty = clampi(d, 0, DIFFICULTY.size() - 1)
	if is_instance_valid(player):
		player.aim_assist = aim_assist
	_save_profile()
	if ui_manager != null and ui_manager.has_method("refresh_difficulty_ui"):
		ui_manager.call("refresh_difficulty_ui")

func set_aim_assist(a: int) -> void:
	aim_assist = clampi(a, 0, 2)
	for p in player_nodes():
		p.aim_assist = aim_assist
	_save_profile()
	if ui_manager != null and ui_manager.has_method("refresh_aim_ui"):
		ui_manager.call("refresh_aim_ui")

func request_chest_open(pos: Vector2) -> void:
	# v1.83: neuer Kern - Wunsch als Ereignis, der Bildschirm oeffnet.
	if NetManager.mp_modus and NetManager.mp_ref != null:
		NetManager.mp_ref.call("ereignis_senden", 12, {"x": pos.x, "y": pos.y})
		print("[MP][KISTE] anfrage pos=(%.0f,%.0f)" % [pos.x, pos.y])
		return
	NetManager.c_send_chest_open(pos)

func _on_chest_open_request(pos: Vector2) -> void:
	# Host: Kiste in der Naehe finden, Loot normal spawnen (geht per Snapshot an
	# den Client) und die Kiste fuer beide entfernen.
	if not (lan_mode and NetManager.is_host):
		return
	var best: Node = null
	var best_d := 90.0
	for cc in chest_container.get_children():
		if not is_instance_valid(cc):
			continue
		var d: float = cc.global_position.distance_to(pos)
		if d < best_d:
			best_d = d
			best = cc
	if best != null:
		if best.has_method("_spawn_item"):
			best.call("_spawn_item")
		best.queue_free()

func _on_net_wave_state(w: int, shop: bool, t: float, remaining: int, c_v: int, mode: int) -> void:
	# Client: Wellen-/Shop-Zustand vom Host uebernehmen (vorher lief die Wellenlogik
	# beim Client nie -> im Mehrspieler kam der Nicht-Host nicht in den Shop)
	if not coop_client:
		return
	wave = w
	wave_remaining = remaining
	game_mode = mode
	# Runde 33: coins NICHT mehr vom Host uebernehmen - jeder Spieler hat eigene
	# Muenzen (kommen ueber _on_net_shop_state)
	if shop:
		if not in_shop:
			in_shop = true
			_sdiag("OPEN", "Client oeffnet Shop (Angebote bisher=%s)" % str(_shop_offer_ids()))
			# v1.84 (S2): Im Handy-Shop-Modus zeigt das Handy sein eigenes Overlay
			# (aus dem Snapshot) - das grosse Bildschirm-Panel bleibt aus.
			if not mp_aktiv():
				ui_manager.show_shop(coins, shop_offers, shop_purchases_left, SHOP_BUY_LIMIT)
			ui_manager.show_banner("SHOP! %.0fs" % t, Color(0.55, 0.95, 1.0))
		shop_time = t
		ui_manager.update_wave_label(wave, coins, true, shop_time, wave_remaining)
	else:
		if in_shop:
			in_shop = false
			shop_time = 0.0
			ui_manager.hide_shop()
			ui_manager.show_banner("WELLE %d" % wave, Color(0.95, 0.85, 0.35))
		ui_manager.update_wave_label(wave, coins, false, 0.0, wave_remaining)

func refresh_utility_hud() -> void:
	if ui_manager != null and is_instance_valid(player) and ui_manager.has_method("refresh_utility_hud"):
			ui_manager.call("refresh_utility_hud", player.utilities, player.call("get_weapon_key"))

func toggle_pause() -> void:
	if current_state != GameState.PLAYING:
		return
	if paused:
		paused = false
		get_tree().paused = false
		if ui_manager != null:
			ui_manager.hide_pause()
		# v1.42 (P1.4): Beleg - Run laeuft mit unveraenderten Werten weiter
		if is_instance_valid(player):
			print("[PAUSE][RESUME] welle=%d hp=%d/%d muenzen=%d paused=false" % [
				wave, int(player.health), int(player.max_health), coins])
		else:
			print("[PAUSE][RESUME] welle=%d hp=-/- muenzen=%d paused=false (kein Spieler)" % [wave, coins])
	else:
		paused = true
		get_tree().paused = true
		if ui_manager != null:
			ui_manager.show_pause()
	# v1.70 (E10): Pause des Hosts gilt fuer beide - sonst laeuft der Client
	# weiter, waehrend der Host steht (Beleg: kein Pause-Kanal vorhanden).
	if coop_host and lan_mode:
		NetManager.h_send_pause(paused)

func restart_run() -> void:
	paused = false
	get_tree().paused = false
	if ui_manager != null:
		ui_manager.hide_pause()
	start_game(false, false)

func _clear_run() -> void:
	# Runde 76: Beim Verlassen eines Runs blieben Spieler und Monster in der
	# Welt stehen. Beim naechsten Start existierten dann ZWEI Figuren.
	# Hier wird die Welt vollstaendig geraeumt - Knoten werden sofort aus dem
	# Baum genommen, nicht erst am Frame-Ende.
	var removed := 0
	for slot in players.keys():
		var p = players[slot]
		if is_instance_valid(p):
			if p.get_parent() != null:
				p.get_parent().remove_child(p)
			p.queue_free()
			removed += 1
	players.clear()
	for p2 in [player, player2]:
		if p2 != null and is_instance_valid(p2):
			if p2.get_parent() != null:
				p2.get_parent().remove_child(p2)
			p2.queue_free()
			removed += 1
	player = null
	player2 = null
	if monster_container != null and is_instance_valid(monster_container):
		for m in monster_container.get_children():
			monster_container.remove_child(m)
			m.queue_free()
			removed += 1
	_monster_cache.clear()
	current_boss = null
	_boss_active = false
	wave_active = false
	in_shop = false
	zones.clear()
	print("[RUN] Welt geraeumt: %d Knoten entfernt" % removed)

func quit_to_menu() -> void:
	paused = false
	get_tree().paused = false
	if chal_active:
		chal_stop()
	if ui_manager != null and ui_manager.has_method("hide_challenge_hud"):
		ui_manager.call("hide_challenge_hud")
	_clear_run()
	if ui_manager != null:
		ui_manager.hide_pause()
	current_state = GameState.MENU
	ui_manager.show_start_screen()
	# v1.42 (P1.5): echter Abbruch - Startseite muss wieder spielbar sein
	if ui_manager != null:
		var sp = ui_manager.get("settings_page")
		if sp != null and is_instance_valid(sp):
			sp.hide()
		ui_manager.set("settings_origin", "menu")
	var ss: bool = false
	if ui_manager != null and ui_manager.start_screen != null:
		ss = ui_manager.start_screen.visible
	print("[PAUSE][MENU] run_beendet=true start_screen=%s im_runden=%s paused=false" % [
		str(ss), str(current_state == GameState.PLAYING)])

func can_shoot_now() -> bool:
	# Runde 15: im Shop und in Menues darf nicht geschossen werden (Tester-Feedback)
	# Runde 60: auch nicht, waehrend das Debug-Fenster offen ist
	if debug_open:
		return false
	if in_shop or current_state != GameState.PLAYING:
		return false
	if ui_manager != null and ui_manager.has_method("is_modal_open") and bool(ui_manager.call("is_modal_open")):
		return false
	return true

func _open_shop() -> void:
	in_shop = true
	wave_active = false
	_shop_delay_active = false
	shop_time = 30.0
	shop_ready.clear()
	shop_ready[my_slot] = false
	# v1.56 (Spec K6/C2): Shop-Guthaben an den Druck der Welle koppeln.
	# Ziel = k * druck_peak (Balance.shop_guthaben), Boss-Wellen zahlen doppelt.
	# Was die Welle ueber Kills eingebracht hat, wird auf das Ziel aufgestockt.
	slot_coins[my_slot] = coins
	shop_purchases_left = SHOP_BUY_LIMIT          # Runde 34
	shop_offers = _build_shop_offers()           # Runde 34
	if mp_aktiv():
		# v1.84 (S1/S5/S4): Jeder Sitz hat eigene Muenzen, eigene Kaeufe und eine
		# eigene Belegung. Guthaben-Regel: der Bildschirm-Sitz behaelt seine
		# Muenzen, jedes Handy bekommt je Phase das Wellen-Guthaben
		# (Balance.shop_guthaben(druck_peak), Boss doppelt).
		var guthaben: int = Balance.shop_guthaben(float(_waves_p().wave_druck),
			bool(_waves_p().wave_boss))
		for s in _mp_slots():
			shop_ready[s] = false
			slot_bought[s] = {}
			slot_purchases_left[s] = SHOP_BUY_LIMIT
			if int(s) == int(my_slot):
				slot_coins[s] = coins
				print("[MP][SHOP][GELD] slot=%d muenzen=%d quelle=eigene" % [int(s), coins])
			else:
				slot_coins[s] = guthaben
				print("[MP][SHOP][GELD] slot=%d muenzen=%d quelle=wellenguthaben druck=%.2f boss=%s" % [
					int(s), guthaben, float(_waves_p().wave_druck), str(bool(_waves_p().wave_boss))])
	_sdiag("OPEN", "Welle %d | Gold=%d | Kaeufe=%d/%d | Angebote=%s" % [
		wave, coins, shop_purchases_left, SHOP_BUY_LIMIT, str(_shop_offer_ids())])
	if mp_aktiv() and role_bildschirm:
		# S4: Der Bildschirm zeigt weiter das laufende Spiel - kein Panel, kein Pause.
		ui_manager.hide_shop()
		print("[MP][SHOP] bildschirm=true panel=false grund=kein_lokaler_spieler")
	else:
		ui_manager.show_shop(coins, shop_offers, shop_purchases_left, SHOP_BUY_LIMIT)
	ui_manager.show_banner("SHOP! 30s", Color(0.55, 0.95, 1.0))
	_send_shop_state()
	_send_shop_offers()

func _send_shop_offers() -> void:
	# Runde 52: Die konkreten Angebote dieser Phase an die Clients.
	# Ohne das zeigte der Client den Gesamtkatalog (SHOP_ITEMS) und
	# Kaeufe wurden vom Host abgelehnt, ohne dass es sichtbar war.
	if not (coop_host and lan_mode):
		return
	var ids := PackedStringArray()
	var prices := PackedInt32Array()
	var bought := PackedByteArray()
	for o in shop_offers:
		ids.append(str(o.get("id", "?")))
		prices.append(int(o.get("price", 1)))
		bought.append(1 if bool(o.get("bought", false)) else 0)
	NetManager.h_send_shop_offers(ids, prices, bought, shop_purchases_left, SHOP_BUY_LIMIT)
	_sdiag("NET", "Angebote an Clients: %s | Kaeufe=%d" % [str(ids), shop_purchases_left])

func _next_wave(force: bool = false) -> void: _waves_p()._next_wave(force)

func _all_players_ready() -> bool:
	# Alle belegten Slots (ausser dem eigenen) muessen fertig sein.
	# shop_ready-Slots zaehlen mit, damit auch ein Spieler, dessen Verbindung
	# kurz weg war, nicht ewig blockiert.
	var slots: Array = []
	for s2 in NetManager.occupied_slots():
		slots.append(int(s2))
	for k in shop_ready.keys():
		var kk: int = int(k)
		if not slots.has(kk):
			slots.append(kk)
	for s3 in slots:
		if int(s3) == my_slot:
			continue
		if not bool(shop_ready.get(int(s3), false)):
			return false
	return true

func _orte_abraeumen() -> void:
	if orte != null and is_instance_valid(orte):
		orte.queue_free()
	orte = null

func _volt_felder_aufbauen() -> void:
	# v1.81: nur auf der Elektro-Welt
	_volt_felder_abraeumen()
	if str(active_map) != "volt":
		return
	volt_felder = VOLT_FELDER_SKRIPT.new()
	volt_felder.name = "VoltFelder"
	volt_felder.call("setup", self, map_generator, 32, ysort)
	# v1.81: ERST in den Baum haengen, DANN bauen - vorher wurden die Sprites
	# erzeugt, bevor das System selbst im Baum hing.
	ysort.add_child(volt_felder)
	volt_felder.call("bauen", map_generator.get("map_size"))
	print("[VOLT][FELDER] aktiv=true bericht=%s" % str(volt_felder.call("bericht")))
	# v1.81: Beleg, ob die Grafiken wirklich im Baum haengen
	var _kinder: int = volt_felder.get_child_count()
	var _sichtbar: int = 0
	for _c in volt_felder.get_children():
		if _c is Node2D and (_c as Node2D).visible:
			_sichtbar += 1
	print("[VOLT][FELDER] kinder=%d sichtbar=%d im_baum=%s parent=%s pos=%s" % [
		_kinder, _sichtbar, str(volt_felder.is_inside_tree()),
		str(volt_felder.get_parent().name) if volt_felder.get_parent() != null else "null",
		str(map_generator.global_position)])

func _volt_felder_abraeumen() -> void:
	if volt_felder != null and is_instance_valid(volt_felder):
		volt_felder.call("abraeumen")
		volt_felder.queue_free()
	volt_felder = null

# --- v1.82 (A2/A3): Volt-Bruecke -------------------------------------------
func volt_generator_treffer(body: Node) -> void:
	# Vom Projektil gerufen, wenn es einen Knoten der Gruppe volt_generator trifft.
	if volt_felder != null and is_instance_valid(volt_felder):
		volt_felder.call("generator_treffer", body)

func volt_monster_ladung() -> float:
	# 1.0 = normale Ladezeit, 0.60 = Volt-Blackout (Monsterfaehigkeiten laden
	# langsamer). monster_ai fragt das je Frame ab.
	if volt_felder != null and is_instance_valid(volt_felder):
		return float(volt_felder.get("monster_ladung"))
	return 1.0

func apply_boss_biome_stats(b: Node) -> void:
	# v1.82 (B2): Staerken je Biom - EINE Stelle, die ALLE Boss-Spawn-Pfade rufen.
	# Der Endlos-Boss kommt aus dem Saegezahn-Spawner (monster_spawner._spawn_boss_now),
	# Runden/Wellen aus bosses._spawn_boss - ohne diesen gemeinsamen Aufruf haetten
	# die Werte nur im Diagnose-Pfad gegriffen (Befund aus scratch/boss_muster_v182.md).
	if b == null or not is_instance_valid(b):
		return
	if not b.is_in_group("monsters"):
		return
	var biom_id: String = str(biome_id)
	var st: Dictionary = BossesModule.BIOM_STAERKE.get(biom_id, BossesModule.BIOM_STAERKE["erde"])
	b.set("dmg_mult", float(b.get("dmg_mult")) * float(st["dmg"]))
	b.set("speed", float(b.get("speed")) * float(st["tempo"]))
	b.set_meta("biom_adds", int(st["adds"]))
	print("[BOSS][BIOM] biom=%s hp=%d schaden=%.2f tempo=%.2f adds=%d art=%s" % [
		biom_id, int(b.get("max_health")), float(st["dmg"]), float(st["tempo"]),
		int(st["adds"]), "biom"])

func _orte_aufbauen() -> void:
	_orte_abraeumen()
	orte = ORTE_SKRIPT.new()
	orte.name = "Orte"
	ysort.add_child(orte)
	orte.call("bauen", ysort, str(active_map), TILE_SIZE, self)
	orte.call("bericht")

func ort_gesperrt(welt_pos: Vector2) -> bool:
	# Fuer den Monster-Spawner: Innenraeume sind tabu.
	if orte == null or not is_instance_valid(orte):
		return false
	return bool(orte.call("ist_gesperrt", welt_pos))

func spieler_aus_ort_setzen() -> void:
	# v1.78 (B): Sicherheitsnetz - landet der Spieler (Kartenmitte, Koop-Position)
	# in einem Gebaeude, wird er davor gesetzt. Sonst startet der Run mit offenem
	# Dach und der Spieler sieht sofort das Innere statt der Welt.
	if orte == null or not is_instance_valid(orte):
		return
	if player == null or not is_instance_valid(player):
		return
	var p: Vector2 = (player as Node2D).global_position
	if not bool(orte.call("ist_gesperrt", p)):
		return
	var e: Dictionary = orte.call("ort_an", p)
	var r: Rect2 = e.get("rect", Rect2(p, Vector2.ZERO))
	(player as Node2D).global_position = r.position + Vector2(r.size.x * 0.5, r.size.y + 90.0)
	print("[ORT][SPAWN] spieler_aus_ort=true ort=%s neu=%s" % [
		str(e.get("id", "?")), str((player as Node2D).global_position.round())])

func spawn_grenade(von: Vector2, nach: Vector2) -> void:
	# v1.78 (C1): Granate des Mars-Bombers in die Welt haengen.
	var g = GRENADE_SKRIPT.new()
	ysort.add_child(g)
	g.call("setup", von, nach, self)

func spawn_schusslinie(von: Vector2, nach: Vector2, schaden: int, tempo: float, ladezeit: float) -> void:
	# v1.78 (C3): sichtbare Schusslinie mit Ladefrist. Sie feuert selbst und
	# raeumt sich auf - kein await im Monster, damit ein toter Schuetze nichts
	# haengen laesst.
	var l = SCHUSSLINIE_SKRIPT.new()
	ysort.add_child(l)
	l.call("setup", von, nach, self, schaden, tempo, ladezeit)

func spawn_ortseffekt(pos: Vector2, modus: String, radius: float, schaden: int, zuend: float) -> void:
	# v1.78 (C2): Flaechenangriff mit Verzoegerung (Wurm-Krater, Titan-Schockwelle).
	# Gleiche Technik wie die Granate - ein Objekt, drei Modi.
	var g = GRENADE_SKRIPT.new()
	ysort.add_child(g)
	g.call("setup_effekt", pos, modus, radius, schaden, zuend, self)

func mobile_offers(ort_id: String = "") -> Array:
	# v1.80 (E1): Angebot des Terminals. Ohne Ort: das alte Vorrats-Angebot.
	if ort_id == "":
		ort_id = str(ui_manager.get_meta("mobil_ort", "")) if ui_manager != null else ""
	return _shopl_p().mobile_offers(ort_id)

func _mobile_shop_p():
	if _mobile_shop == null:
		_mobile_shop = MOBILE_SHOP_SKRIPT.new()
		_mobile_shop.host = ui_manager
	return _mobile_shop

func open_mobile_shop(ort_id: String = "") -> void:
	ui_manager.set_meta("mobil_ort", ort_id)
	_mobile_shop_p().open(ort_id)

func close_mobile_shop() -> void:
	_mobile_shop_p().close()

func buy_mobile(id: String) -> Dictionary:
	# v1.78 (A): Kauf im Mars-Lager. Nur die drei Verbrauchsgüter, kein
	# Kauf-Limit (der Shop hat keine 1-Kauf-Regel wie der Wellen-Shop), aber
	# Gold muss reichen. Effekt laeuft ueber denselben Pfad wie im Shop.
	var sl: Object = _shopl_p()
	var ort_id: String = str(ui_manager.get_meta("mobil_ort", "")) if ui_manager != null else ""
	if not bool(sl.call("ist_mobil_ware", id, ort_id)):
		print("[SHOP][MOBIL][ABGELEHNT] id=%s grund=nicht_verbrauchsgut" % id)
		return { "ok": false, "grund": "nicht_verbrauchsgut" }
	var angebot: Dictionary = sl.call("mobile_offer", id)
	if angebot.is_empty():
		print("[SHOP][MOBIL][ABGELEHNT] id=%s grund=nicht_im_angebot" % id)
		return { "ok": false, "grund": "nicht_im_angebot" }
	var preis: int = int(angebot.get("price", 0))
	if coins < preis:
		print("[SHOP][MOBIL][ABGELEHNT] id=%s grund=zu_wenig_gold (%d < %d)" % [id, coins, preis])
		return { "ok": false, "grund": "zu_wenig_gold", "preis": preis }
	coins -= preis
	slot_coins[my_slot] = coins
	if is_instance_valid(player):
		_apply_purchase(id, player)
	print("[SHOP][MOBIL][KAUF] id=%s preis=%d gold_neu=%d ort=mars" % [id, preis, coins])
	return { "ok": true, "preis": preis, "gold_neu": coins }

func buy_shop_item(id: String) -> void:
	# Runde 33 (Variante B): der Client kauft mit SEINEN Muenzen -> der Host
	# prueft und wendet den Kauf auf den richtigen Spieler an.
	if coop_client and not coop_host:
		NetManager.c_send_shop_buy(id)
		return
	_apply_shop_purchase(id, my_slot)

func _apply_shop_purchase(id: String, slot: int) -> Dictionary:
	# v1.84 (S3/S5): Belegung ist jetzt PRO SITZ - jeder Sitz hat eigene Kaeufe
	# und eine eigene "gekauft"-Liste. Sonst konnte der zweite Spieler ein Item
	# nicht mehr kaufen, nur weil der erste es genommen hatte.
	var frei: int = int(slot_purchases_left.get(slot, shop_purchases_left))
	_sdiag("REQ", "Kauf '%s' fuer Slot %d (Muenzen Slot=%d, Kaeufe=%d, Angebot=%s)" % [
		id, slot, int(slot_coins.get(slot, 0)), frei, str(_shop_offer_ids())])
	if frei <= 0:
		_sdiag("FAIL", "Kauf '%s' ABGELEHNT: keine Kaeufe mehr (0/%d)" % [id, SHOP_BUY_LIMIT])
		return { "ok": false, "grund": "keine_kaeufe" }
	# Runde 34: nur die aktuell angebotenen Items sind kaufbar
	var angebot: Dictionary = {}
	for o in shop_offers:
		if str(o["id"]) == id:
			angebot = o
			break
	if angebot.is_empty() and shop_offers.size() > 0:
		_sdiag("FAIL", "Kauf '%s' ABGELEHNT: nicht im Angebot %s" % [id, str(_shop_offer_ids())])
		return { "ok": false, "grund": "nicht_im_angebot" }
	# Runde 52 / v1.84: Ein bereits gekauftes Angebot ist fuer DIESEN Sitz verbraucht.
	var gekauft: Dictionary = slot_bought.get(slot, {})
	if bool(gekauft.get(id, false)):
		_sdiag("FAIL", "Kauf '%s' ABGELEHNT: bereits gekauft (Slot %d)" % [id, slot])
		return { "ok": false, "grund": "bereits_gekauft" }
	# Runde 52: Preis pro Slot - der Client sieht denselben Wert.
	var price: int = shop_price(int(angebot.get("price", 0)))
	var cur: int = int(slot_coins.get(slot, 0))
	if cur < price:
		_sdiag("FAIL", "Kauf '%s' ABGELEHNT: zu wenig Muenzen (%d < %d)" % [id, cur, price])
		return { "ok": false, "grund": "zu_teuer", "preis": price, "muenzen": cur }
	slot_coins[slot] = cur - price
	slot_purchases_left[slot] = frei - 1
	gekauft[id] = true
	slot_bought[slot] = gekauft
	if slot == my_slot:
		shop_purchases_left = frei - 1
		coins = int(slot_coins[slot])
		for o3 in shop_offers:            # Runde 36: Angebot als "verpasst" merken
			if str(o3["id"]) == id:
				o3["bought"] = true
	_sdiag("BUY", "Slot %d kauft '%s' fuer %d -> Muenzen %d, Kaeufe uebrig %d" % [
		slot, id, price, int(slot_coins[slot]), int(slot_purchases_left[slot])])
	SoundManager.play("pickup")
	var tgt = _player_for_slot(slot)
	if is_instance_valid(tgt):
		_apply_purchase(id, tgt, slot)
	else:
		_sdiag("WARN", "Kauf '%s': kein Spieler-Knoten fuer Slot %d (Wirkung fehlt!)" % [id, slot])
	if duo_mode and slot == my_slot and is_instance_valid(player2):
		_apply_purchase(id, player2, slot)
	if id == "maxhp" and is_instance_valid(tgt):
		ui_manager.update_health(tgt.call("get_health"), tgt.call("get_max_health"), 1)
	if slot == my_slot:
		# v1.84 (S4): Im Handy-Shop-Modus haengt die Anzeige am Snapshot - das
		# grosse Overlay des Bildschirms wird nicht neu gebaut.
		if not mp_aktiv():
			ui_manager.show_shop(coins, shop_offers, shop_purchases_left, SHOP_BUY_LIMIT)
		ui_manager.update_wave_label(wave, coins, true, shop_time, wave_remaining, level, wave_start_level + WAVE_LEVEL_UPS)
		_send_shop_state()
		_send_shop_offers()
	return { "ok": true, "preis": price, "muenzen": int(slot_coins[slot]),
		"kaeufe": int(slot_purchases_left[slot]) }
