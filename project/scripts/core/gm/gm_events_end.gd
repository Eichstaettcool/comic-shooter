# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_diag_wrap.gd"


# ---------------- Zufalls-Events ----------------
func _trigger_random_event() -> void:
	# v1.41 (F1): im RUNDEN-Modus gibt es KEINE Zufalls-Events. Die Events
	# spawnen Monster, die nicht in `alive` der Runde zaehlen - die Runde
	# haette dadurch falsch beendet (oder nie beendet).
	if game_mode == 2:
		_event_blocked = int(_event_blocked) + 1
		print("[WAVE][EVENT] erlaubt=false modus=runden blockiert=%d" % int(_event_blocked))
		return
	if not is_instance_valid(player):
		return
	# v1.56 (Spec K1/K2): Zufalls-Events laufen DURCH das Balance-Modell.
	# Vorher spawnte "Monstersturm" fest 14 Gegner und "Elitewelle" 3 ORANGE +
	# 3 geteilte PURPLE - ohne Bezug zum Druck und ohne Ruecksicht auf das
	# Erholungsfenster. Genau diese Spitzen waren der unerklaerte "sofort tot"-
	# Effekt (Messung v1.56: Tod bei aktiv=0-2 Feldgegnern).
	var sp = monster_spawner
	var st_ev: String = Balance.stufe_von_index(int(difficulty))
	var phase_ev: String = str(sp.get("phase")) if sp != null else "peak"
	if phase_ev == "erholung":
		print("[BAL][EVENT] blockiert grund=phase phase=erholung (Fenster ist heilig)")
		return
	var t_ev: float = float(sp.get("t")) if sp != null else 0.0
	var platz: int = maxi(0, Balance.max_aktiv(st_ev) - get_tree().get_nodes_in_group("monsters").size())
	var ziel_ev: float = Balance.ziel_druck("endlos", st_ev, t_ev) * 2.5          # Event = kurzer Peak
	var hpm_ev: float = Balance.hp_mult(1 + int(t_ev / 45.0), st_ev)
	var erzwingen: String = OS.get_environment("COMIC_BAL_EVENT")
	var ev: String = EVENTS[randi() % EVENTS.size()]
	if erzwingen != "" and EVENTS.has(erzwingen):
		ev = erzwingen                    # Diag: Event gezielt ausloesen
		print("[BAL][EVENT] erzwungen=%s karte=%s" % [ev, str(active_map)])
	print("[BAL][EVENT] art=%s stufe=%s phase=%s platz=%d druck_ziel=%.2f t=%.0f" % [ev, st_ev, phase_ev, platz, ziel_ev, t_ev])
	match ev:
		"swarm":
			var n_sw: int = mini(platz, Balance.anzahl_fuer_druck(ziel_ev, hpm_ev, 4.0))
			ui_manager.show_banner("MONSTERSTURM!", Color(1.0, 0.45, 0.35))
			var gew_sw: Dictionary = Balance.mix_gewichte(st_ev)
			var typen_sw: Array = []
			for i in range(n_sw):
				var a := randf_range(0.0, TAU)
				var rolle_sw: String = Balance.rolle_waehlen(st_ev, gew_sw, 0, maxi(1, n_sw))
				var t_sw: int = _karten_typ(rolle_sw)
				if not typen_sw.has(t_sw):
					typen_sw.append(t_sw)
				spawn_monster_at(player.position + Vector2(cos(a), sin(a)) * randf_range(380.0, 520.0), t_sw)
			print("[BAL][EVENT] art=swarm gespawnt=%d typen=%s karte=%s (Modell statt 14)" % [
				n_sw, str(typen_sw), str(active_map)])
		"elite":
			var n_el: int = mini(2, maxi(0, platz - 1))
			ui_manager.show_banner("ELITEWELLE!", Color(0.85, 0.55, 1.0))
			var t_anker: int = _karten_typ("anker")
			var t_hetzer: int = _karten_typ("hetzer")
			for i in range(n_el):
				var a2 := randf_range(0.0, TAU)
				spawn_monster_at(player.position + Vector2(cos(a2), sin(a2)) * randf_range(380.0, 520.0), t_anker)
			for i in range(n_el):
				var a3 := randf_range(0.0, TAU)
				spawn_monster_at(player.position + Vector2(cos(a3), sin(a3)) * randf_range(380.0, 520.0), t_hetzer)
			print("[BAL][EVENT] art=elite gespawnt=%d typen=[%s,%s] karte=%s (Modell statt 3+3)" % [
				n_el * 2, Rounds.type_name(t_anker), Rounds.type_name(t_hetzer), str(active_map)])
		"lootrain":
			ui_manager.show_banner("LOOTREGEN!", Color(1.0, 0.85, 0.35))
			for i in range(8):
				var a4 := randf_range(0.0, TAU)
				_spawn_random_loot(player.position + Vector2(cos(a4), sin(a4)) * randf_range(140.0, 340.0))
		"frost":
			freeze_time = maxf(freeze_time, 6.0)
			ui_manager.show_banner("FROSTSTURM!", Color(0.55, 0.90, 1.0))
		"gold":
			gold_time = 12.0
			ui_manager.show_banner("GOLDRAUSCH! doppelte Punkte", Color(1.0, 0.85, 0.20))
	SoundManager.play("boss")

func _karten_typ(rolle: String = "") -> int:
	# v1.59 (Spec D1/D3): Events ziehen ihre Typen aus dem Pool der aktiven
	# Karte. Vorher standen hier feste Indizes (6 = ORANGE, 3 = PURPLE) - auf
	# Mars/Dschungel/Elektro kamen dadurch Wiesen-Monster.
	var sp = monster_spawner
	if rolle != "" and sp != null and sp.has_method("_typ_fuer_rolle"):
		return int(sp.call("_typ_fuer_rolle", rolle))
	return _pick_random_monster_type()

func _spawn_random_loot(pos: Vector2) -> void:
	var keys := ["heart", "shield", "maxhealth", "freeze", "rapid",
		"weapon_pistol", "weapon_shotgun", "weapon_machine", "weapon_laser", "weapon_revolver"]
	var key: String = keys[randi() % keys.size()]
	var r := randf()
	var rar := "common"
	if r > 0.90:
		rar = "epic"
	elif r > 0.60:
		rar = "rare"
	_on_chest_item_spawned(key, pos, rar)

func fx_variante() -> String:
	var v: String = OS.get_environment("COMIC_FX").strip_edges().to_lower()
	if v == "":
		v = str(ProjectSettings.get_setting("fx/variante", "aus")).strip_edges().to_lower()
	if v == "":
		v = "aus"
	if not FX_VARIANTEN.has(v):
		print("[FX][FEHLER] variante='%s' unbekannt - nehme 'aus' (bekannt=%s)" % [v, str(FX_VARIANTEN)])
		v = "aus"
	return v

func set_fx_variante(v: String) -> void:
	ProjectSettings.set_setting("fx/variante", v)
	_setup_post_process()

func _setup_post_process() -> void:
	var alt = get_node_or_null("PostFX")
	if alt != null and is_instance_valid(alt):
		alt.queue_free()
	var v: String = fx_variante()
	if v == "aus":
		print("[FX][SHADER] variante=aus layer=0 (keine Ebene ueber der Welt)")
		return
	var pfad: String = "res://shaders/post_%s.gdshader" % v
	if not ResourceLoader.exists(pfad):
		print("[FX][FEHLER] shader fehlt pfad=%s - bleibe bei aus" % pfad)
		return
	var layer := CanvasLayer.new()
	layer.name = "PostFX"
	layer.layer = 1                       # ueber der Welt, unter dem HUD (HUD = Layer 2)
	var rect := ColorRect.new()
	rect.name = "FX_" + v
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh = load(pfad)
	if sh == null:
		print("[FX][FEHLER] shader laden=false pfad=%s" % pfad)
		return
	var mat := ShaderMaterial.new()
	mat.shader = sh
	rect.material = mat
	layer.add_child(rect)
	add_child(layer)
	print("[FX][SHADER] variante=%s layer=1 shader=%s vorhanden=true" % [v, pfad.get_file()])

func _on_monster_damage_player(damage: int):
	# v1.81 (D2): Blitzableiter faengt den Treffer ab, wenn der Spieler hinter
	# einem geladenen Ableiter steht. Der Aufruf verbraucht die Ladung.
	if volt_felder != null and is_instance_valid(volt_felder):
		if bool(volt_felder.call("ableiter_schutz")):
			print("[VOLT][ABLEITER] schaden_abgefangen=true dmg=%d" % damage)
			return
	bal_treffer += 1
	if is_instance_valid(player):
		player.call("take_damage", damage)
	# v1.71 (C3): Rueckbau — der Rettungsanker EXISTSIERT seit v1.69 (Spec K5,
	# `monster_spawner._anker_tick`, leicht/normal alle 90 s unter 40 % HP mit
	# Heilung + Upgrade-Karte). Der hier eingebauter zweiter Anker wuerde
	# doppelt buchen und ist entfernt; Beleg der Ausloesung bleibt
	# `[BAL][ANKER] art=levelup+heilung …` (3-4x je Bot-Lauf).

func _bal_treffer(n: int) -> void:
	bal_treffer += maxi(0, int(n))

func _bal_dmg(n: int) -> void:
	# v1.56: ausgeteilter Schaden (Hook in monster_ai.take_damage)
	bal_schaden += maxi(0, int(n))
	# v1.69 (D1): fuer die gemessene Spieler-DPS mitschreiben
	var d: int = maxi(0, int(n))
	if d > 0:
		_dps_fenster.append([_perf_lauf_s, d])

func spieler_dps_gemessen(fenster: float = -1.0) -> float:
	# v1.69 (D1): DPS der letzten `fenster` Sekunden Spielzeit.
	# Ohne Daten (Run-Start, AFK) gilt die halbe Referenz-DPS der Startpistole -
	# die Untergrenze in Balance.boss_hp_dps() faengt den Rest ab.
	var f: float = _dps_fenster_max if fenster <= 0.0 else fenster
	var jetzt: float = _perf_lauf_s
	# alte Eintraege verwerfen
	while not _dps_fenster.is_empty() and jetzt - float(_dps_fenster[0][0]) > f:
		_dps_fenster.pop_front()
	var summe: float = 0.0
	for e in _dps_fenster:
		summe += float(e[1])
	# Bezugszeit: das Fenster selbst, mindestens aber 8 s (Anlauf)
	var bezug: float = maxf(8.0, minf(f, jetzt))
	_dps_letzte = summe / bezug
	return _dps_letzte

func dps_fenster_reset() -> void:
	_dps_fenster.clear()
	_dps_letzte = 0.0

func monster_abstossen(von: Vector2, radius: float = 110.0, dist: float = 46.0) -> int:
	# v1.69 (D3): Nach einem Treffer werden die Angreifer weggeschoben. Ohne
	# Rueckstoss bleibt der Gegner am Helden kleben und der naechste Treffer
	# folgt exakt nach der Schutzzeit - auf leichten Stufen unvermittelbar.
	# v1.72 (A2): Der Stoss war ein TELEPORT: `global_position = von + dir*maxf(d,1)
	# + dir*dist` setzte jeden Gegner im Radius 120 px um 90 px in EINEM Frame
	# ("Gegner springen nach dem Treffer"). Jetzt laeuft er als Rueckstoss-
	# Geschwindigkeit ueber move_and_slide: gedeckelt, kollidierend, messbar.
	var n: int = 0
	var ohne_funktion: int = 0
	# v1.72 (A2): Schalter fuer den VORHER-Beleg (alter Positionssprung), damit
	# derselbe Messmodus beide Staende misst statt zweier Instrumente.
	var alt_art: bool = OS.get_environment("COMIC_HIT_ALT") == "1"
	for m in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if m.get("ghost") == true:
			continue
		var mp: Vector2 = (m as Node2D).global_position
		var d: float = mp.distance_to(von)
		if d > radius:
			continue
		var dir: Vector2 = (mp - von)
		if dir.length() < 1.0:
			dir = Vector2.RIGHT
		if alt_art:
			var _alt_p: Vector2 = (m as Node2D).global_position
			(m as Node2D).global_position = von + dir.normalized() * maxf(d, 1.0) + dir.normalized() * dist
			print("[BA][ABSTOSS][ALT] id=%d pos_alt=(%.1f,%.1f) pos_neu=(%.1f,%.1f) teleport=%.1fpx frame=%d" % [
				m.get_instance_id(), _alt_p.x, _alt_p.y, (m as Node2D).global_position.x,
				(m as Node2D).global_position.y, dist, Engine.get_physics_frames()])
			n += 1
		elif m.has_method("apply_knockback"):
			m.call("apply_knockback", dir.normalized(), dist)
			n += 1
		else:
			ohne_funktion += 1
	if n > 0:
		# 480 px/s = Konstante KNOCK_SPEED_PX_S in monster_ai.gd (hier als Zahl,
		# weil die Klasse nicht geladen wird, wenn kein Gegner existiert)
		print("[BA][ABSTOSS] gegner=%d radius=%.0f dist=%.0f art=%s schiebe_px_s=%.0f" % [
			n, radius, dist, "positionssprung" if alt_art else "ruckstoss",
			0.0 if alt_art else 480.0])
	if ohne_funktion > 0:
		print("[BA][FEHLER] abstoss_ohne_apply_knockback=%d (kein Rueckstoss)" % ohne_funktion)
	return n

func schutz_ms() -> int:
	# v1.69 (D3): Unverwundbarkeit je Stufe/Modus (Balance.SCHUTZ_MS)
	var st_endlos: String = Balance.stufe_von_index(int(difficulty))
	var st: String = Balance.schutz_fuer_modus(int(game_mode), round_difficulty, st_endlos)
	return Balance.iframe_ms(st)

func ach_wert(id: String) -> int:
	# Eine Quelle je Erfolg.
	match id:
		"erste_kiste", "zehn_kisten":
			return int(chests_opened)
		"level5", "level10", "level20":
			return int(p_level)
		"erste_1000_kills", "zehntausend_kills":
			return int(ach_stats.get("kills", 0))
		"alle_karten":
			return (unlocked_maps as Array).size()
		"fuenf_skins":
			return (unlocked_rigs as Array).size()
		"drei_chals":
			return int(ach_stats.get("chals", 0))
		"hundert_runs":
			return int(ach_stats.get("runs", 0))
		"boss_ohne_treffer":
			return int(ach_stats.get("boss_nohit", 0))
	return 0

func _ach_check(quelle: String) -> void:
	# Fortschritt fortschreiben, faellige Erfolge buchen. Wird nach jedem
	# Ereignis aufgerufen, das einen Wert bewegen kann.
	if ach.is_empty():
		ach = ACH.leer()
	for d in ACH.DEFS:
		var id: String = str(d["id"])
		var eintrag: Dictionary = ach.get(id, { "wert": 0, "frei": false })
		var wert: int = maxi(int(eintrag.get("wert", 0)), ach_wert(id))
		var frei: bool = bool(eintrag.get("frei", false))
		if not frei and wert >= int(d["ziel"]):
			frei = true
			var lohn: int = int(d["gold"])
			gold += lohn
			print("[ACHIEVEMENT][LOHN] id=%s gold=+%d gems=+0 stand=%d quelle=%s" % [id, lohn, gold, quelle])
			if ui_manager != null and ui_manager.has_method("show_banner"):
				ui_manager.show_banner("ERFOLG: " + str(d["name"]), Color(0.99, 0.86, 0.35))
		if frei or wert != int(eintrag.get("wert", 0)):
			ach[id] = { "wert": wert, "frei": frei }
			print("[ACHIEVEMENT] id=%s wert=%d ziel=%d frei=%s quelle=%s" % [
				id, wert, int(d["ziel"]), str(frei), quelle])
	if ui_manager != null and ui_manager.has_method("refresh_ach_ui"):
		ui_manager.refresh_ach_ui()

func bal_reset_zaehler() -> void:
	bal_treffer = 0
	bal_schaden = 0
	bal_kills = 0
	bal_spawns = 0

func restart_game(direct_start: bool = false):
	# Sicherheitsnetz: Pause & Karten-Overlay aufraeumen
	if get_tree().paused:
		get_tree().paused = false
	ui_manager.hide_upgrade_cards()
	# v1.48 (E2): auch den Toast entfernen - er blieb nach dem Run stehen
	# und tauchte im naechsten Modus wieder auf.
	ui_manager.hide_upgrade_toast()
	pending_upgrades = 0
	# Alle Container bereinigen
	for child in monster_container.get_children():
		child.queue_free()
	for child in chest_container.get_children():
		child.queue_free()
	for child in item_container.get_children():
		child.queue_free()

	# Spieler entfernen
	if is_instance_valid(player):
		player.queue_free()
		player = null
	if is_instance_valid(player2):
		player2.queue_free()
		player2 = null
	for z in zones:
		if is_instance_valid(z):
			z.queue_free()
	zones.clear()

	# Karte bereinigen
	map_generator.clear_map()

	# Monster-Spawner stoppen
	monster_spawner.stop_spawning()

	# Buffs/Boss/Biom zuruecksetzen
	freeze_time = 0.0
	rapid_time = 0.0
	current_boss = null
	_boss_active = false
	biome_id = "meadow"

	# LAN-Sitzung beenden + Partner entfernen
	clear_partner()
	if NetManager.active:
		NetManager.leave()
	lan_mode = false
	# Co-op-Zustand zuruecksetzen
	coop_host = false
	coop_client = false
	NetManager.coop_role = 0
	_net_seed = 0
	_pending_client_start = false
	for id in _ghosts.keys():
		if is_instance_valid(_ghosts[id]):
			_ghosts[id].queue_free()
	_ghosts.clear()
	for id in _item_ghosts.keys():
		if is_instance_valid(_item_ghosts[id]):
			_item_ghosts[id].queue_free()
	_item_ghosts.clear()

	# Projektile/Effekte ausserhalb der Container aufraeumen (Leak-Fix)
	for p in get_tree().get_nodes_in_group("projectiles"):
		if is_instance_valid(p):
			p.queue_free()

	# UI zurücksetzen
	ui_manager.register_references(self, null)
	_setup_initial_state()
	if direct_start:
		start_game(false, false)

func exit_game():
	get_tree().quit()

func get_player_position() -> Vector2:
	if is_instance_valid(player):
		return player.position
	return Vector2.ZERO

func _load_high_score():
	var save_path = "user://savegame.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			high_score = file.get_32()
			# Grafikstufe (aeltere Speicherstaende haben das Feld nicht)
			if file.get_position() + 4 <= file.get_length():
				quality = clampi(file.get_32(), 0, 2)
			if file.get_position() + 4 <= file.get_length():
				debug_fps = file.get_32() == 1
			var cfg_ver := 0
			if file.get_position() + 4 <= file.get_length():
				cfg_ver = file.get_32()
			if cfg_ver < CONFIG_VERSION:
				quality = 1        # einmalig auf MITTEL (60 FPS) umstellen
			# Runde 62: Musik- und Effekt-Schalter (aeltere Saves haben sie nicht)
			if file.get_position() + 4 <= file.get_length():
				SoundManager.set_music_enabled(file.get_32() == 1)
			if file.get_position() + 4 <= file.get_length():
				SoundManager.set_sfx_enabled(file.get_32() == 1)
			if file.get_position() + 4 <= file.get_length():
				gems = maxi(0, file.get_32())
			file.close()

func _save_high_score():
	var save_path = "user://savegame.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_32(high_score)
		file.store_32(quality)
		file.store_32(1 if debug_fps else 0)
		file.store_32(CONFIG_VERSION)
		file.store_32(1 if SoundManager.music_on else 0)
		file.store_32(1 if SoundManager.sfx_on else 0)
		file.store_32(gems)
		file.close()

func _cosmetic_catalog() -> Array: return _prof_p()._cosmetic_catalog()

func _owned_map() -> Dictionary:
	return { "hat": unlocked_hats, "skin": unlocked_rigs, "color": unlocked_colors }

# ---------------------------------------------------------------
# v1.49 (A1.7): Der Vorab-Kauf ("Portionen") ist komplett entfernt.
# Er hat in mehreren Modi Abstuerze verursacht (Utility-Listen des Spielers
# wurden vor dem ersten Frame befuellt) und doppelte Werte erzeugt.
# ---------------------------------------------------------------


func exchange_gold_for_gems(pkg_index: int) -> bool:
	if pkg_index < 0 or pkg_index >= GEM_PACKAGES.size():
		print("[SHOP][GEMS] FEHLER: unbekanntes Paket %d" % pkg_index)
		return false
	var pkg: Dictionary = GEM_PACKAGES[pkg_index]
	var need: int = int(pkg["gold"])
	var give: int = int(pkg["gems"])
	if gold < need:
		print("[SHOP][GEMS] FEHLER: zu wenig Gold (%d von %d)" % [gold, need])
		return false
	gold -= need
	gems += give
	_save_profile()
	ui_manager.refresh_shop_ui()
	print("[SHOP][GEMS] exchange %d gold -> %d gems (gems=%d, gold=%d)" % [need, give, gems, gold])
	return true

func buy_chest(chest_id: String) -> Dictionary:
	var cost: int = LootTable.chest_cost(chest_id)
	if cost <= 0:
		print("[CHEST] FEHLER: unbekannte Kiste '%s'" % chest_id)
		return { "ok": false, "error": "unbekannte Kiste" }
	# v1.62: Kisten werden weiter mit DIAMANTEN bezahlt (12 / 18 / 28). Gold
	# kommt aus den Runs und geht in Karten und Level - Diamanten in Kisten.
	if gems < cost:
		print("[CHEST] FEHLER: zu wenig Diamanten (%d von %d)" % [gems, cost])
		return { "ok": false, "error": "zu wenig Diamanten" }
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var res: Dictionary = LootTable.roll(chest_id, _cosmetic_catalog(), _owned_map(), rng)
	if not bool(res.get("ok", false)):
		print("[CHEST] FEHLER: %s" % str(res.get("error", "?")))
		return res
	var gems_vor: int = gems
	gems -= cost
	print("[CHEST][KAUF] tier=%s preis=%d gems_vorher=%d gems_nachher=%d waehrung=diamanten" % [
		chest_id, cost, gems_vor, gems])
	# v1.52: Bonus je Seltenheit buchen (Niete bekommt keinen Bonus)
	if str(res.get("kind", "")) != "none":
		res = _apply_chest_bonus(res)
	else:
		res["bonus"] = { "gold": 0, "gems": 0 }
	var kind := str(res["kind"])
	var idx := int(res["index"])
	if kind == "none":
		print("[CHEST] open kind=%s cost=%d -> NIETE (nichts) gems=%d" % [chest_id, cost, gems])
		chests_opened += 1
		_ach_check("kiste")
		_save_profile()
		return res
	if kind == "gems":
		var g_add: int = int(res.get("gems", 0))
		gems += g_add
		print("[CHEST] open kind=%s cost=%d -> Trostpreis EDELSTEINE +%d (gems=%d)" % [chest_id, cost, g_add, gems])
		chests_opened += 1
		_ach_check("kiste")
		_save_profile()
		return res
	if kind == "gold":
		var g_add: int = int(res.get("gold", 0))
		gold += g_add
		print("[CHEST] open kind=%s cost=%d -> Trostpreis GOLD +%d (gold=%d)" % [chest_id, cost, g_add, gold])
		chests_opened += 1
		_ach_check("kiste")
		_save_profile()
		return res
	if bool(res["duplicate"]):
		var refund: int = int(res["refund"])
		gems += refund
		print("[CHEST] open kind=%s cost=%d -> item=%s_%d rarity=%s duplicate=true refund=%d" % [
			chest_id, cost, kind, idx, str(res["rarity"]), refund])
	else:
		match kind:
			"hat":
				if not unlocked_hats.has(idx):
					unlocked_hats.append(idx)
			"skin":
				if not unlocked_rigs.has(idx):
					unlocked_rigs.append(idx)
			"color":
				if not unlocked_colors.has(idx):
					unlocked_colors.append(idx)
		print("[CHEST] open kind=%s cost=%d -> item=%s_%d rarity=%s duplicate=false refund=0" % [
			chest_id, cost, kind, idx, str(res["rarity"])])
	chests_opened += 1
	_ach_check("kiste")
	_save_profile()
	print("[CHEST] Kontostand: gems=%d  geoeffnet=%d" % [gems, chests_opened])
	return res

func set_music_setting(on: bool) -> void:
	SoundManager.set_music_enabled(on)
	_save_high_score()
	print("[SETTINGS] Musik %s" % ("AN" if on else "AUS"))

func set_sfx_setting(on: bool) -> void:
	SoundManager.set_sfx_enabled(on)
	_save_high_score()
	print("[SETTINGS] Soundeffekte %s" % ("AN" if on else "AUS"))

# ============================================================
# Runde 49: LAN-Handler fuer Upgrade / Game-Over / Revive
# ============================================================


func _on_net_upgrade_choice(slot: int, id: String) -> void:
	# Der HOST bekommt die Wahl eines Clients und bestaetigt sie
	if not coop_host:
		return
	_apply_upgrade_local(id)
	NetManager.h_send_upgrade_applied(slot, id)

func _on_net_game_over_data(score_v: int, best_v: int, gold_gain: int, gold_total: int) -> void:
	# Der CLIENT bekommt den Run-Verlust und zeigt den Death-Screen
	if coop_host:
		return
	ui_manager.show_death_screen(score_v, best_v, gold_gain, gold_total)

func _on_net_downed_state(slot: int, is_downed: bool, hp: int, progress: float) -> void:
	# Der CLIENT uebernimmt den Downed/Revive-Zustand des Partners
	if coop_host:
		return
	_ldiag_th("DOWNED_CL", 0.5, "Client: Slot %d downed=%s hp=%d revive=%.1f" % [slot, str(is_downed), hp, progress])
	var p = players.get(slot, null)
	if not is_instance_valid(p):
		return
	p.set("downed", is_downed)
	p.set("health", hp)
	if p.has_signal("health_changed"):
		p.emit_signal("health_changed", hp)
	# Runde 49: Der Spieler bleibt SICHTBAR (halbtransparent), er wird
	# nicht versteckt - vorher verschwand er vom Feld.
	p.set("visible", true)
	if is_downed:
		p.set("modulate", Color(1.0, 1.0, 1.0, 0.45))
	else:
		p.set("modulate", Color(1, 1, 1, 1))
	revive_progress[slot] = progress

func _prof_p() -> ProfileModule:
	if _prof == null:
		_prof = ProfileModule.new()
		_prof.host = self
	return _prof

func _seas_p() -> SeasonsModule:
	if _seas == null:
		_seas = SeasonsModule.new()
		_seas.host = self
	return _seas

func _upg_p() -> UpgradesModule:
	if _upg == null:
		_upg = UpgradesModule.new()
		_upg.host = self
	return _upg

func _waves_p() -> WavesModule:
	if _waves == null:
		_waves = WavesModule.new()
		_waves.host = self
	return _waves

func _boss_p() -> BossesModule:
	if _boss == null:
		_boss = BossesModule.new()
		_boss.host = self
	return _boss

func _spawn_p() -> SpawnApi:
	if _spawn == null:
		_spawn = SpawnApi.new()
		_spawn.host = self
	return _spawn

func _shopl_p() -> ShopLogic:
	if _shopl == null:
		_shopl = ShopLogic.new()
		_shopl.host = self
	return _shopl
