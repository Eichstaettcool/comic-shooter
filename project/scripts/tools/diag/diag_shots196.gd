extends "res://scripts/tools/diag/diag_base.gd"
# shots196 — Galerie fuer das README (FENSTER, 1920x1080), Stand v1.96.
#
# Beweist: die Bilder im Repo zeigen den AKTUELLEN Stand — Startseite, die
# beiden Spielmodi (ENDLOS, RUNDEN) als Ankuendigungs-Karte UND im Spiel,
# vier Welten, Boss.
#
# Aufruf:  COMIC_LANTEST=shots196 ./Godot.exe --path project
# (Fenster, NICHT headless — headless ueberspringt _shot()).
#
# Erwartete Belegzeilen:
#   [SHOTS196] bild=02-modus-endlos modus=ENDLOS score=0 gegner=0
#   [SHOTS196][ENDE] bilder=10 profil_zurueck gold=.. gems=..
#
# Die Dateien landen direkt in <repo>/screenshots/ (SHOT_DIR der diag_base).

const MAPS_SHOTS: Array = [
	["earth", "06-welt-erde"],
	["mars", "07-welt-mars"],
	["jungle", "08-welt-dschungel"],
	["volt", "09-welt-elektro"],
]

var _anzahl: int = 0


func start(g: Node, m: String = "") -> void:
	gm = g
	mode = m
	print("[SHOTS196] start version=%s" % str(gm.get("APP_VERSION")))
	await _lauf()
	print("[SHOTS196][ENDE] bilder=%d profil_zurueck gold=%d gems=%d" % [
		_anzahl, int(gm.get("gold")), int(gm.get("gems"))])
	get_tree().quit()


func _lauf() -> void:
	for _f in range(10):
		await get_tree().process_frame
	get_window().size = Vector2i(1920, 1080)
	await get_tree().create_timer(0.6).timeout

	var uim = gm.get("ui_manager")
	# Profil nur fuer die Bilder aufhuebschen (grosse Zahlen, alles freigeschaltet).
	var gold0: int = int(gm.get("gold"))
	var gems0: int = int(gm.get("gems"))
	gm.set("gold", 48000)
	gm.set("gems", 240)
	gm.call("debug_unlock_all")
	await get_tree().create_timer(0.6).timeout

	# Einzelne Bilder neu aufnehmen, ohne den ganzen Satz zu fahren:
	#   COMIC_SHOTS196_NUR=boss  -> nur 10-boss (ca. 20 s statt 4 min)
	if OS.get_environment("COMIC_SHOTS196_NUR") == "boss":
		await _boss_bild()
		return

	# 1) Startseite (zeigt den Modus-Button)
	uim.call("show_start_screen")
	await get_tree().create_timer(1.0).timeout
	await _bild("01-startseite", -1, 0.0)

	# 2) ENDLOS: Ankuendigungs-Karte + Spiel (Mars, damit die Bilder sich von
	#    RUNDEN unterscheiden lassen)
	await _modus_paar(0, "02-modus-endlos", "03-modus-endlos-spiel", "mars", 12.0, false)

	# 3) RUNDEN: Ankuendigungs-Karte + Spiel (HUD-Zeile "NAECHSTE RUNDE ...")
	await _modus_paar(2, "04-modus-runden", "05-modus-runden-spiel", "earth", 10.0, false)

	# 4) Vier Welten (Modus ENDLOS, damit HUD und Gegnerdichte gleich aussehen)
	for w in MAPS_SHOTS:
		await _welt_bild(str(w[0]), str(w[1]))

	# 5) Boss (Erde)
	await _boss_bild()

	# 6) Menue-Seiten fuer das README
	await _menue_bilder()

	gm.set("gold", gold0)
	gm.set("gems", gems0)
	gm.call("_save_profile")


# Ein Modus = zwei Bilder: die Ankuendigung (Ladekarte mit Modusname) und das
# laufende Spiel. banner=true wartet auf den RUNDE-Banner des HUD.
func _modus_paar(game_mode: int, name_karte: String, name_spiel: String,
		map_id: String, spielzeit: float, banner: bool) -> void:
	gm.call("set_active_map", map_id)
	gm.call("set_game_mode", game_mode)
	gm.call("set_difficulty", 1)
	gm.call("start_game", false, false)
	# Ankuendigung: der Ladebildschirm traegt Modusname + Beschreibung.
	await get_tree().create_timer(1.4).timeout
	await _bild(name_karte, game_mode, 0.0)
	await get_tree().create_timer(0.4).timeout

	if banner:
		var uim = gm.get("ui_manager")
		var hud = uim.get("hud")
		var gewartet: float = 0.0
		while gewartet < 6.0:
			await get_tree().process_frame
			gewartet += get_process_delta_time()
			var rb = hud.get("round_banner") if hud != null else null
			if rb != null and is_instance_valid(rb) and rb.visible:
				await get_tree().create_timer(0.28).timeout
				await _bild(name_spiel, game_mode, gewartet)
				gm.call("quit_to_menu")
				await get_tree().create_timer(0.6).timeout
				return
		print("[SHOTS196] %s banner=FEHLT nach %.1fs" % [name_spiel, gewartet])

	await _spiel_bis(name_spiel, game_mode, spielzeit)
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.6).timeout


func _welt_bild(map_id: String, name: String) -> void:
	gm.call("set_active_map", map_id)
	gm.call("set_game_mode", 0)
	gm.call("set_difficulty", 1)
	gm.call("start_game", false, false)
	await get_tree().create_timer(0.8).timeout
	await _spiel_bis(name, 0, 10.0)
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.6).timeout


# Laufen lassen, bis mindestens 3 Gegner im Feld sind und die Mindestspielzeit
# erreicht ist: ein leeres Feld oder Score 0 ist als Praesentationsbild wertlos.
func _spiel_bis(name: String, game_mode: int, mindestzeit: float) -> void:
	_overlays_aus()
	var p = gm.get("player")
	var basis: float = float(gm.get("_perf_lauf_s"))
	var t: float = 0.0
	var bereit: bool = false
	# Harte Wanduhr-Grenze: _perf_lauf_s bleibt bei Spielende stehen — ohne
	# diese Grenze haengt der Lauf genau dann, wenn der Bot stirbt (gemessen:
	# 05-modus-runden-spiel blieb bei t<6 s stehen und lief nie weiter).
	var start_ms: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - start_ms < 45000:
		await get_tree().process_frame
		t = float(gm.get("_perf_lauf_s")) - basis
		var n_akt: int = get_tree().get_nodes_in_group("monsters").size()
		if p != null and is_instance_valid(p):
			_bot(p, t)
		if not bereit and n_akt >= 3 and t > 6.0:
			bereit = true
		if bereit and t >= mindestzeit:
			break
	await _bild(name, game_mode, t)


func _boss_bild() -> void:
	gm.call("set_active_map", "earth")
	gm.call("set_game_mode", 0)
	gm.call("start_game", false, false)
	await get_tree().create_timer(1.0).timeout
	_overlays_aus()
	var sp = gm.get("monster_spawner")
	if sp != null:
		sp.call("_boss_start", "biom")
		await get_tree().create_timer(2.3).timeout
		sp.call("_spawn_boss_now")
		var pb = gm.get("player")
		# Bild erst, wenn der Boss wirklich im Bild steht (Messung erster Lauf:
		# 1.6 s nach Spawn lag er halb ausserhalb des Bildrands). Also: zum
		# Boss hinlaufen und ausloesen, sobald er nah genug ist.
		var t: float = 0.0
		var nah: bool = false
		# 5 s spielen: der Boss spawnt 520 px entfernt (monster_spawner.gd:265)
		# und laeuft erst dann ins Bild; nach 1.8 s war er noch am Rand.
		while t < 5.0:
			await get_tree().process_frame
			t += get_process_delta_time()
			if pb == null or not is_instance_valid(pb):
				break
			_bot(pb, t)
			var boss = gm.get("current_boss")
			if boss != null and is_instance_valid(boss) and pb.global_position.distance_to(boss.global_position) < 380.0:
				nah = true
		print("[SHOTS196] boss gespawnt=%s nah=%s t=%.1fs" % [
			str(gm.get("current_boss") != null), str(nah), t])
	await _bild("10-boss", 0, 0.0)
	gm.call("quit_to_menu")
	await get_tree().create_timer(0.5).timeout


func _menue_bilder() -> void:
	var uim = gm.get("ui_manager")
	uim.call("show_start_screen")
	await get_tree().create_timer(0.8).timeout
	# 11) Kartenauswahl
	uim.call("_open_maps_page")
	await get_tree().create_timer(0.9).timeout
	await _bild("11-karten", -1, 0.0)
	uim.call("_close_pages")
	await get_tree().create_timer(0.5).timeout
	# 12) Sammlung (Skins, Huete, Farben)
	uim.call("show_collection")
	await get_tree().create_timer(0.9).timeout
	await _bild("12-sammlung", -1, 0.0)
	uim.call("_close_pages")
	await get_tree().create_timer(0.5).timeout
	# 13) Einstellungen
	uim.call("_open_settings_page", "menu")
	await get_tree().create_timer(0.9).timeout
	await _bild("13-einstellungen", -1, 0.0)
	uim.call("_close_pages")
	await get_tree().create_timer(0.5).timeout
	# 14) Shop: Kisten
	uim.call("_open_chest_page")
	uim.call("refresh_chest_page")
	await get_tree().create_timer(1.0).timeout
	await _bild("14-shop-kisten", -1, 0.0)
	# 15) Shop: Gluecksautomaten (heruntergescrollt)
	var sc: ScrollContainer = uim.get("shop_scroll")
	if sc != null:
		sc.scroll_vertical = 760
		await get_tree().create_timer(0.7).timeout
	await _bild("15-gluecksautomaten", -1, 0.0)
	if sc != null:
		sc.scroll_vertical = 0
	uim.call("_close_pages")
	await get_tree().create_timer(0.5).timeout


func _overlays_aus() -> void:
	var uim = gm.get("ui_manager")
	for ov in ["load_screen", "start_screen"]:
		var o = uim.get(ov)
		if o != null and is_instance_valid(o):
			o.visible = false
			o.set_process(false)


func _bild(name: String, game_mode: int, t: float) -> void:
	var gegner: int = get_tree().get_nodes_in_group("monsters").size()
	await _shot(name + ".png")
	_anzahl += 1
	var modus_txt: String = "-" if game_mode < 0 else str(gm.call("mode_name", game_mode))
	print("[SHOTS196] bild=%s modus=%s score=%d gegner=%d t=%.1fs datei=%s%s.png" % [
		name, modus_txt, int(gm.get("score")), gegner, t, SHOT_DIR, name])


# Einfacher Bot: Abstandsband halten, dabei laufen (das Spiel schiesst in die
# LAUFrichtung) und von nahen Gegnern wegdruecken. Reicht fuer ein Bild mit
# lebendem Helden — kein Anspruch auf Balance-Tauglichkeit.
func _bot(p: Node, sim_t: float) -> void:
	var pos: Vector2 = p.global_position
	var best: Node2D = null
	var best_d: float = 1.0e9
	for m in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if m.get("ghost") == true:
			continue
		var d: float = pos.distance_to(m.global_position)
		if d < best_d:
			best_d = d
			best = m
	if best == null:
		p.set("input_direction", Vector2(cos(sim_t * 0.7), sin(sim_t * 0.7)))
		p.set("shoot_held", false)
		return
	var to_m: Vector2 = (best.global_position - pos)
	if to_m.length() < 1.0:
		to_m = Vector2.RIGHT
	to_m = to_m.normalized()
	var strafe: Vector2 = Vector2(-to_m.y, to_m.x) * (1.0 if sim_t < 0.5 else -1.0)
	var repuls: Vector2 = Vector2.ZERO
	for m2 in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m2) or m2.is_queued_for_deletion():
			continue
		var dm: float = pos.distance_to(m2.global_position)
		if dm < 1.0 or dm > 220.0:
			continue
		repuls += (pos - m2.global_position).normalized() * (1.0 - dm / 220.0)
	if repuls.length() > 0.05:
		repuls = repuls.normalized()
	var dir: Vector2 = (to_m * 0.8 + strafe * 0.5 + repuls * 0.7)
	if dir.length() > 0.01:
		dir = dir.normalized()
	p.set("input_direction", dir)
	p.set("shoot_held", true)