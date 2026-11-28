# MonsterSpawner.gd - Spawnet Monster in Intervallen an zufälligen Positionen
extends Node2D

# ============================================================
# v1.56 (Spec A3/A4/B1/B2/C1) — ENDLOS laeuft als SAEGEZAHN
# ============================================================
# Der alte Spawner schuettete alle 30 s (dann alle 10 s) einen Haufen
# Zufallsgegner aus und setzte ab "Welle 3" JEDEN Schub einen Mini-Boss
# obendrauf. Genau das war der "sofort tot"-Effekt (P1/P3/P6).
#
# Jetzt gilt:
#   Anlauf   -> wenige, langsame Gegner (nur Laeufer)
#   Peak     -> Schuhe alle `fenster` s im Rollen-Mix der Stufe
#   Erholung -> KEIN Spawn, Restgegner 40 % langsamer, kein Fernkampf
#   Boss     -> 2 s Telegraph, dann NUR der Boss (adds=0), danach 6-8 s Ruhe
# Dazu: Schonfrist am Anfang, Hetzer-Limit, harte Gleichzeitig-Grenze und
# ein Rettungsanker (Level-Up + Heilung) bei niedriger HP.

var active: bool = false
var spawn_interval: float = 30.0
var time_since_last_spawn: float = 0.0
var game_manager: Node = null
var spawn_distance: float = 430.0     # v1.59 (B2): knapp ausserhalb des Bildes
var min_interval: float = 10.0
var quality_mult: float = 1.0      # Grafikstufe: laengere Abstaende = weniger Last
var max_monsters: int = 140        # Grafikstufe: harte Obergrenze gleichzeitig

# --- v1.56 Zustand ---
var stufe: String = "normal"
var t: float = 0.0                  # Laufzeit seit dem Spawner-Start
var phase: String = "anlauf"
var phase_left: float = 0.0
var burst_t: float = 0.0
var druck: float = 0.0
var wave_no: int = 0                # nur noch Anzeige (45 s = 1 "Welle")
var _erholung_log_t: float = 0.0
var _slow_marked: Array = []
var _anker_t: float = 0.0
var _mini_naechste: float = 0.0
var _boss_naechste: float = 0.0
var _letzte_grenze: int = -1
var _boss_art: String = ""          # "" | "mini" | "biom"
var _boss_telegraph: float = 0.0
var _boss_knoten: Node = null
var _boss_adds_log: bool = false
var _schon_log_t: float = -1.0
var _budget: float = 0.0            # kontinuierliches Spawn-Budget (Gegner)
var _pool_gemeldet: bool = false
var _fallback_gemeldet: bool = false
var _erster_schub: bool = false
var _dichte_t: float = 0.0          # v1.59 (B3): Takt fuer den Mindestbesatz
var _typen_gesehen: Dictionary = {}   # v1.59 (C3): Typverteilung je Lauf
var _karten_hp: float = 0.0           # v1.69 (D3b): Ø-HP des Karten-Pools
var _karten_norm_gemeldet: bool = false
var _typ_log_t: float = 0.0
var boss_alle_diag: float = -1.0   # v1.60: Diagnose-Takt


func start_spawning(first_delay: float, interval: float, gm: Node) -> void:
	# Diagnose (nur Messlaeufe): Spawnabstand ueberschreibbar
	var e_dist: String = OS.get_environment("COMIC_BAL_DIST")
	if e_dist != "":
		spawn_distance = float(e_dist)
		print("[BAL][SPAWN] dist=%.0f (override)" % spawn_distance)
	game_manager = gm
	spawn_interval = interval
	time_since_last_spawn = 0.0
	active = true
	t = 0.0
	wave_no = 0
	phase = "anlauf"
	burst_t = 0.0
	druck = 0.0
	_boss_knoten = null
	_boss_art = ""
	_boss_telegraph = 0.0
	_boss_adds_log = false
	_erholung_log_t = 0.0
	_budget = 0.0
	_anker_t = 0.0
	stufe = Balance.stufe_von_index(int(game_manager.get("difficulty")))
	phase_left = Balance.phase_laenge(stufe, "anlauf")
	_mini_naechste = float(Balance.data(stufe)["mini_ab"])
	_boss_naechste = float(Balance.data(stufe)["boss_ab"])
	# Diagnose: COMIC_BAL_BOSS_AB / _ALLE ziehen den Boss-Takt vor (nur Messlauf)
	var e_bab: String = OS.get_environment("COMIC_BAL_BOSS_AB")
	var e_bal: String = OS.get_environment("COMIC_BAL_BOSS_ALLE")
	if e_bab != "":
		_boss_naechste = float(e_bab)
	if e_bal != "":
		boss_alle_diag = float(e_bal)
	if e_bab != "" or e_bal != "":
		print("[BAL][BOSS] diag override boss_ab=%.0f boss_alle=%.0f" % [_boss_naechste, boss_alle_diag])
	# Belegzeile des alten Spawners bleibt (Golden-Referenz + Rueckwaertsvergleich)
	print("[SPAWN] start first_delay=%.1f interval=%.1f" % [first_delay, interval])
	print("[BAL][SPAWN] modus=endlos stufe=%s start=true schonfrist_gegner=%.0f schonfrist_hetzer=%.0f first_delay=%.1f" % [
		stufe, Balance.schonfrist_gegner(stufe), Balance.schonfrist_hetzer(stufe), first_delay])
	print(Balance.modell_zeile("endlos", stufe))


func stop_spawning() -> void:
	active = false
	print("[BAL][SPAWN] modus=endlos stop t=%.0f phase=%s" % [t, phase])


func _process(delta: float) -> void:
	if not active or game_manager == null:
		return
	t += delta
	wave_no = 1 + int(t / 45.0)
	_anker_tick(delta)

	# ---------- Boss-Telegraph ----------
	if _boss_telegraph > 0.0:
		_boss_telegraph -= delta
		if _boss_telegraph <= 0.0:
			_boss_telegraph = 0.0
			_spawn_boss_now()

	# ---------- Schonfrist: keine Gegner ----------
	if t < Balance.schonfrist_gegner(stufe):
		if _schon_log_t < 0.0:
			_schon_log_t = t
			print("[BAL][SCHONFRIST] modus=endlos t=%.1f gegner=0 dauer=%.0f art=start" % [
				t, Balance.schonfrist_gegner(stufe)])
		return
	# v1.56b (Bug 2): direkt nach der Schonfrist kommt ein erster Schub - vorher
	# lief der Anlauf leer und die ersten 20-30 s war nichts zu finden.
	if not _erster_schub:
		_erster_schub = true
		burst_t = 999.0
		print("[BAL][ANLAUF] modus=endlos t=%.1f erster_schub=true" % t)

	# ---------- Phasentakt ----------
	phase_left -= delta
	if phase_left <= 0.0:
		_next_phase()

	# ---------- Boss-Kadenz (ersetzt den 120-s-Timer) ----------
	# v1.61: Entscheidung liegt in Balance.boss_due() - dieselbe Funktion prueft
	# das Gate (Balance.boss_plan), damit Regel und Test nicht auseinanderlaufen.
	if _boss_art == "" and not _boss_wartet():
		var due: Dictionary = Balance.boss_due(t, stufe, _mini_naechste, _boss_naechste, boss_alle_diag)
		_mini_naechste = float(due["mini_naechste"])
		_boss_naechste = float(due["boss_naechste"])
		if str(due["art"]) != "":
			print("[BAL][BOSS] kadenz=%s faellig t=%.0f naechste_mini=%.0f naechste_boss=%.0f" % [
				str(due["art"]), t, _mini_naechste, _boss_naechste])
			_boss_start(str(due["art"]))

	# ---------- Laufender Boss: keine Adds (Spec K4) ----------
	if _boss_adds_log and not _boss_lebt():
		_boss_adds_log = false
		_boss_art = ""
		phase = "erholung"
		phase_left = Balance.erholung_nach_boss(stufe)
		print("[BAL][BOSS] modus=endlos besiegt=true adds=0 ruhe=%.1f" % phase_left)

	# ---------- Erholung: kein Spawn, Gegner langsam ----------
	if phase == "erholung":
		_slow_all(0.6)
		_erholung_log_t += delta
		if _erholung_log_t >= 1.0:
			_erholung_log_t = 0.0
			print("[BAL][ERHOLUNG] modus=endlos spawn=0 gegner_aktiv=%d dauer=%.1f" % [_count_aktiv(), phase_left])
		# v1.59 (B3): Auch in der Erholung wird der Mindestbesatz gehalten -
		# die Nachzuegler laufen langsam (0.6), damit das Fenster nicht leer wird.
		_dichte_tick(delta, true)
		return
	_clear_slow()

	# ---------- Spawn ----------
	if _boss_wartet() or _boss_lebt():
		if not _boss_adds_log and _boss_lebt():
			_boss_adds_log = true
			print("[BAL][BOSS] modus=endlos art=%s phase=1 ersetzt_peak=true adds=0 (kein Wellen-Spawn waehrend des Kampfes)" % _boss_art)
		return
	# v1.63 (F2): der Deckel waechst mit der Laufzeit (+1 je 3 min, max +4)
	var zeit_s: float = 0.0
	if game_manager != null:
		zeit_s = float(game_manager.get("_perf_lauf_s"))
	var grenze: int = Balance.max_aktiv_zeit(stufe, zeit_s)
	if grenze != _letzte_grenze:
		_letzte_grenze = grenze
		print("[BAL][MAXAKTIV] t=%.0f wert=%d basis=%d" % [zeit_s, grenze, Balance.max_aktiv(stufe)])
	if _count_aktiv() >= grenze:
		return
	var f: float = Balance.fenster(stufe)
	burst_t += delta
	if phase == "anlauf":
		# v1.59 (B5/B7): dichter takten, aber GEDECKELT. Vorher schob der Anlauf
		# alle 0,9*fenster drei Gegner nach, ohne Obergrenze - nach 5 s standen
		# 6 Gegner im Feld und der Anfaenger-Bot starb bei t=10 s
		# (Beleg: treffer60=13.3, kills=1). Jetzt hoechstens min_aktiv im Feld.
		if burst_t >= f * 0.9:
			burst_t = 0.0
			var ziel_an: int = mini(Balance.min_aktiv(stufe), Balance.max_aktiv_zeit(stufe, zeit_s))
			# v1.69 (D3b): auf Karten mit dicken Monstern weniger gleichzeitig
			ziel_an = maxi(1, int(round(float(ziel_an) * karten_rate_faktor())))
			var fehlt: int = ziel_an - _count_aktiv()
			if fehlt > 0:
				# v1.59b: Anlauf-Gegner kommen von WEIT (600-760 px) und laufen
				# herein. Mit 430 px standen sie nach 2 s geschlossen am Spieler
				# (Messung B: tot bei t=37 s, treffer60=9.6).
				_spawn_schub(mini(2, fehlt), "laeufer", 600.0, 760.0)
				print("[BAL][ANLAUF] nachschub=%d ziel=%d aktiv=%d zerg=false t=%.1f" % [
					mini(3, fehlt), ziel_an, _count_aktiv(), t])
		_dichte_tick(delta, false)
		return
	# Peak: kontinuierliches Budget statt "mindestens 1 Gegner je Fenster"
	var ziel: float = Balance.ziel_druck("endlos", stufe, t)
	var hpm: float = Balance.hp_mult(wave_no, stufe)
	var rate: float = Balance.rate_fuer_druck(ziel, hpm) * karten_rate_faktor()
	_budget = minf(_budget + rate * delta, 12.0)
	if _budget >= 1.0:
		var n: int = int(floor(_budget))
		_budget -= float(n)
		n = mini(n, maxi(0, Balance.max_aktiv_zeit(stufe, zeit_s) - _count_aktiv()))
		if n > 0:
			druck = Balance.druck(float(n), hpm, maxf(0.1, float(n) / maxf(0.001, rate)))
			_spawn_schub(n, "")
	_dichte_tick(delta, false)
	_typen_log(delta)
	var log_t: float = float(int(t / 10) * 10)
	if log_t != float(int((t - delta) / 10) * 10):
		print("[BAL][MODELL] modus=endlos stufe=%s t=%.0f druck=%.2f ziel=%.2f abweichung=%+.2f hp=%.2f rate=%.2f/s budget=%.2f aktiv=%d" % [
			stufe, t, druck, ziel, druck - ziel, hpm, rate, _budget, _count_aktiv()])


# ============================================================
# Phasen
# ============================================================

func _next_phase() -> void:
	if _boss_lebt() or _boss_wartet():
		phase_left = Balance.phase_laenge(stufe, "peak")
		return
	var alt: String = phase
	phase = Balance.naechste_phase(alt)
	phase_left = Balance.phase_laenge(stufe, phase)
	print("[BAL][PHASE] modus=endlos art=%s dauer=%.1f druck=%.2f t=%.0f" % [phase, phase_left, druck, t])


func _boss_wartet() -> bool:
	return _boss_telegraph > 0.0


func _boss_lebt() -> bool:
	return _boss_knoten != null and is_instance_valid(_boss_knoten) and not _boss_knoten.is_queued_for_deletion() \
		and int(_boss_knoten.get("current_health")) > 0


func _boss_start(art: String) -> void:
	_boss_art = art
	_boss_telegraph = 2.0
	print("[BAL][BOSS] modus=endlos art=%s telegraph=2.0 ersetzt_peak=true adds=0 t=%.0f" % [art, t])


func _spawn_boss_now() -> void:
	var gm = game_manager
	if gm == null:
		return
	var btype: int = int(gm.call("_biome_boss_type")) if _boss_art == "biom" else int(gm.call("_mini_boss_type"))
	var center: Vector2 = gm.get_player_position()
	var pos: Vector2 = _pos_aussen(center, 520.0)
	var knoten = gm.spawn_monster_at(pos, btype)
	_boss_knoten = knoten
	if knoten != null:
		# v1.56 (K4): Boss-HP aus der Spielerleistung, nicht aus type_stats
		var riese: bool = (_boss_art == "biom")
		# v1.69 (D1): HP aus der in DIESEM Run GEMESSENEN Spieler-DPS. Vorher
		# hing die HP an BOSS_REF_DPS=45 (Endgame) - ein Anfaenger mit Pistole
		# brauchte dadurch 200-500 s fuer einen Boss. Jetzt ist die Killzeit
		# die Ziel-Killzeit der Stufe, fuer jeden Spieler.
		var dps_gem: float = 0.0
		if gm != null and gm.has_method("spieler_dps_gemessen"):
			dps_gem = float(gm.call("spieler_dps_gemessen"))
		var hp_ziel: int = Balance.boss_hp_dps(dps_gem, stufe, true) if riese else Balance.mini_hp_dps(dps_gem, stufe)
		knoten.set("max_health", hp_ziel)
		knoten.set("current_health", hp_ziel)
		knoten.set("start_hp", hp_ziel)
		if not riese:
			knoten.set("speed", Balance.mini_speed(stufe))
			knoten.set("damage_amount", 1)
		knoten.set_meta("bal_boss", true)
		knoten.set_meta("bal_phase", 1)
		# v1.82 (B2): Staerken je Biom auch im SAEGEZAHN-Pfad (Endlos). Vorher
		# galten sie nur fuer bosses._spawn_boss - im echten Endlos-Run also nie.
		if riese and gm.has_method("apply_boss_biome_stats"):
			gm.call("apply_boss_biome_stats", knoten)
		gm.set("current_boss", knoten)
		gm.set("_boss_active", true)
		gm.set("_boss_last_type", str(knoten.get("type")))
		print("[BAL][BOSS] modus=endlos art=%s spawn=true hp=%d pos=(%.0f,%.0f) adds=0" % [
			_boss_art, int(knoten.get("start_hp")), pos.x, pos.y])
		# v1.69 (D1): HP-Beleg mit gemessener DPS und Soll-Ist-Killzeit
		print("[BOSS][HP] art=%s stufe=%s hp=%d dps_gemessen=%.2f killzeit_soll=%.0f killzeit_ist=%.1f" % [
			_boss_art, stufe, hp_ziel, dps_gem, Balance.boss_kill_ziel(stufe),
			Balance.killzeit(float(hp_ziel), dps_gem)])
	else:
		print("[BAL][FEHLER] Boss konnte nicht erzeugt werden (art=%s typ=%d)" % [_boss_art, btype])


# ============================================================
# Rettungsanker (Spec K5): Level-Up + Heilung bei niedriger HP
# ============================================================

func _anker_tick(delta: float) -> void:
	_anker_t += delta
	var iv: float = Balance.anker_intervall(stufe)
	if _anker_t < iv:
		return
	var gm = game_manager
	var p = gm.get("player")
	if p == null or not is_instance_valid(p):
		return
	var hp: int = int(p.call("get_health"))
	var mx: int = int(p.call("get_max_health"))
	if mx <= 0:
		return
	if float(hp) / float(mx) < Balance.anker_schwelle(stufe):
		_anker_t = 0.0
		p.call("heal", 1)
		gm.set("pending_upgrades", int(gm.get("pending_upgrades")) + 1)
		print("[BAL][ANKER] art=levelup+heilung grund=hp_niedrig hp=%d/%d (%.0f%%) t=%.0f" % [
			hp, mx, 100.0 * float(hp) / float(mx), t])


# ============================================================
# Spawn mit Rollen-Mix + Hetzer-Limit
# ============================================================

func _typen_log(delta: float) -> void:
	# v1.59 (C3): Beleg, dass sich die Gegner je Karte abwechseln.
	_typ_log_t += delta
	if _typ_log_t < 15.0 or _typen_gesehen.is_empty():
		return
	_typ_log_t = 0.0
	var gesamt: int = 0
	var max_anteil: float = 0.0
	var teile: Array = []
	for k in _typen_gesehen.keys():
		var n_k: int = int(_typen_gesehen[k])
		gesamt += n_k
	for k2 in _typen_gesehen.keys():
		var n2: int = int(_typen_gesehen[k2])
		var anteil: float = float(n2) / float(maxi(1, gesamt))
		max_anteil = maxf(max_anteil, anteil)
		teile.append("%s:%d(%.2f)" % [Rounds.type_name(int(k2)), n2, anteil])
	print("[BAL][TYPEN] karte=%s anzahl=%d max_anteil=%.2f t=%.0f verteilung={%s}" % [
		str(game_manager.get("active_map")), _typen_gesehen.size(), max_anteil, t, ", ".join(teile)])


func _dichte_tick(delta: float, langsam: bool) -> void:
	# v1.59 (Spec B3): Mindestbesatz. Ist das Feld leerer als `min_aktiv`,
	# wird sofort ein Gegner nachgelegt (hoechstens einer je 1,2 s), damit der
	# Spieler nie ueber die Karte laufen muss, um Gegner zu finden.
	var minimum: int = maxi(1, int(round(float(Balance.min_aktiv(stufe)) * karten_rate_faktor())))
	if minimum <= 0:
		return
	var aktiv: int = _count_aktiv()
	if aktiv >= minimum:
		_dichte_t = 0.0
		return
	_dichte_t += delta
	if _dichte_t < 1.2:
		return
	if get_tree().get_nodes_in_group("monsters").size() >= max_monsters:
		return
	_dichte_t = 0.0
	var vorher: int = aktiv
	# v1.61 (B4): Bei leerem Feld bis zu zwei Gegner und NAEHER setzen.
	# Vorher kam alle 1,2 s EIN Gegner bei 620-780 px - der laeuft dem Spieler
	# hinterher, das Feld blieb messbar leer ([BAL][DICHTE] aktiv=0 ueber
	# 15 s). Naeher + zwei auf einmal schliesst die Luecke in <= 2,4 s.
	var fehlt: int = minimum - aktiv
	var n: int = clampi(fehlt, 1, 2)
	_spawn_schub(n, "", 380.0, 520.0)
	var nachher: int = _count_aktiv()
	print("[BAL][DICHTE] aktiv=%d min=%d nachschub=%d langsam=%s t=%.1f" % [
		vorher, minimum, nachher - vorher, str(langsam), t])


func karten_hp_schnitt() -> float:
	# v1.69 (D3b): Durchschnitts-HP der Monster, die auf DIESER Karte spawnen.
	if _karten_hp > 0.0:
		return _karten_hp
	var pool: Array = _pool()
	var summe: float = 0.0
	for t in pool:
		summe += Balance.basis_hp(int(t))
	_karten_hp = summe / maxf(1.0, float(pool.size()))
	print("[BAL][KARTE] karte=%s pool=%d pool_hp=%.2f referenz_hp=%.2f" % [
		str(game_manager.get("active_map")) if game_manager != null else "?",
		pool.size(), _karten_hp, Balance.MITTLERE_HP])
	return _karten_hp


func karten_hp_faktor() -> float:
	# v1.69 (D3b): Auf dicken Karten bekommen die Monster MEHR HP und der
	# Nachschub wird im gleichen Verhaeltnis kleiner - die HP/s bleiben gleich,
	# aber das Feld ist nicht leer. Wurzel statt voller Verhaeltniszahl, damit
	# beide Seiten etwas tragen (Volt: 1,9x HP, 0,52x Rate).
	if not Balance.KARTEN_NORM:
		return 1.0
	# Verhaeltnis Referenz/Karte: Volt 3,6/13,4 = 0,27 -> Faktor 0,52
	var verh: float = Balance.MITTLERE_HP / maxf(0.1, karten_hp_schnitt())
	return clampf(sqrt(verh), 0.4, 1.6)


func karten_rate_faktor() -> float:
	# Gegenstueck zum HP-Faktor: dicke Karten liefern weniger Gegner.
	if not Balance.KARTEN_NORM:
		return 1.0
	return clampf(1.0 / karten_hp_faktor(), 0.4, 1.7)


func _spawn_schub(n: int, nur_rolle: String, dmin: float = -1.0, dmax: float = -1.0) -> void:
	var gm = game_manager
	var gewichte: Dictionary = Balance.mix_gewichte(stufe)
	var hetzer_aktiv: int = _count_hetzer()
	var aktiv: int = _count_aktiv()
	var gespawnt: int = 0
	var zaehler: Dictionary = { "laeufer": 0, "hetzer": 0, "anker": 0, "stoerer": 0 }
	var center: Vector2 = gm.get_player_position()
	var benutzt: Array = []          # v1.59 (C2): Typen im laufenden Schub
	for i in range(n):
		if aktiv + gespawnt >= Balance.max_aktiv_zeit(stufe, float(game_manager.get("_perf_lauf_s")) if game_manager != null else 0.0) or get_tree().get_nodes_in_group("monsters").size() >= max_monsters:
			break
		var rolle: String = nur_rolle
		if rolle == "":
			rolle = Balance.rolle_waehlen(stufe, gewichte, hetzer_aktiv, aktiv + gespawnt)
		# Schonfrist fuer Hetzer (Spec K5: 60 s kein Hetzer)
		if rolle == "hetzer" and t < Balance.schonfrist_hetzer(stufe):
			rolle = "laeufer"
		if rolle == "hetzer" and hetzer_aktiv >= Balance.hetzer_max(aktiv + gespawnt, stufe):
			rolle = "laeufer"
		var typ: int = _typ_fuer_rolle(rolle)
		# v1.59 (C2): innerhalb eines Schubs keine Doppelten, solange die Karte
		# eine andere Rolle mit anderem Typ anbietet (sonst wirken Schwärme
		# wie eine Kopie desselben Gegners).
		if benutzt.has(typ):
			for _v in range(4):
				var rolle2: String = Balance.rolle_waehlen(stufe, gewichte, hetzer_aktiv, aktiv + gespawnt)
				if rolle2 == "hetzer" and (t < Balance.schonfrist_hetzer(stufe) or hetzer_aktiv >= Balance.hetzer_max(aktiv + gespawnt, stufe)):
					rolle2 = "laeufer"
				var typ2: int = _typ_fuer_rolle(rolle2)
				if not benutzt.has(typ2):
					rolle = rolle2
					typ = typ2
					break
		benutzt.append(typ)
		_typen_gesehen[typ] = int(_typen_gesehen.get(typ, 0)) + 1
		# v1.59 (B2): Abstand je Gegner streuen - sonst kommt der ganze Schub
		# als Wand an und trifft gleichzeitig.
		var d_a: float = spawn_distance if dmin < 0.0 else dmin
		var d_b: float = spawn_distance * 1.45 if dmax < 0.0 else dmax
		var dist: float = randf_range(d_a, d_b)
		var m_neu = gm.spawn_monster_at(_pos_aussen(center, dist), typ)
		# v1.69 (D3b): Karten-Normierung auf den GEGNER, nicht nur auf die Rate
		var kf: float = karten_hp_faktor()
		if kf != 1.0 and m_neu != null:
			m_neu.call("apply_wave_mult", kf, 1.0)
			if not _karten_norm_gemeldet:
				_karten_norm_gemeldet = true
				print("[BAL][KARTE] norm_faktor=%.2f rate_faktor=%.2f angewendet=true" % [kf, karten_rate_faktor()])
		if rolle == "hetzer":
			hetzer_aktiv += 1
		gespawnt += 1
		zaehler[rolle] = int(zaehler[rolle]) + 1
	if gespawnt <= 0:
		return
	print("[BAL][MIX] modus=endlos rolle=hetzer anteil=%.2f aktiv_max=%d gespawnt=%d typen=%d mix=%s t=%.0f" % [
		float(int(zaehler["hetzer"])) / float(gespawnt), Balance.hetzer_max(aktiv + gespawnt, stufe),
		gespawnt, benutzt.size(), "%d/%d/%d/%d" % [int(zaehler["laeufer"]), int(zaehler["hetzer"]), int(zaehler["anker"]), int(zaehler["stoerer"])], t])


func _pool() -> Array:
	# v1.56b (Bug 1): Der Pool der AKTIVEN Karte ist bindend (Mars/Jungle/Elektro
	# haben eigene Gegner). Vorher fiel der Spawner bei fehlender Rolle auf
	# GREEN zurueck - die Elektro-Welt spawnte dadurch nur Wiesen-Monster.
	var pool: Array = []
	if game_manager != null and game_manager.has_method("map_data"):
		pool = (game_manager.map_data().get("pool", []) as Array).duplicate()
	var welt_spezifisch: bool = not pool.is_empty()
	if not welt_spezifisch:
		# v1.59 (C4): BURROWER dazu, damit die Wiese zwei Laeufer-Typen hat
		pool = [0, 8, 1, 2, 3, 4, 5, 6]
		var bio: String = str(game_manager.get("biome_id")) if game_manager != null else "meadow"
		match bio:
			"desert": pool = pool + [8]
			"ice": pool = pool + [9]
			"lava": pool = pool + [10]
	# Bosse/Mini-Bosse nie als normalen Gegner
	var gefiltert: Array = []
	for t in pool:
		if not Balance.ist_boss_typ(int(t)):
			gefiltert.append(int(t))
	if gefiltert.is_empty():
		gefiltert = [0, 1, 2]
	if welt_spezifisch and not _pool_gemeldet:
		_pool_gemeldet = true
		print("[BAL][POOL] karte=%s quelle=map pool=%s (nur Kartenmonster)" % [
			str(game_manager.get("active_map")), str(gefiltert)])
	return gefiltert


func _typ_fuer_rolle(rolle: String) -> int:
	var pool: Array = _pool()
	var kandidaten: Array = Balance.typen_fuer_rolle(rolle, pool)
	if kandidaten.is_empty():
		# Kein Typ dieser Rolle auf dieser Karte -> aus DEM POOL nehmen,
		# nicht auf GREEN ausweichen (das war der Elektro-Bug).
		var fallback: int = int(pool[randi() % pool.size()])
		if not _fallback_gemeldet:
			_fallback_gemeldet = true
			print("[BAL][POOL] rolle=%s kein_kandidat=true fallback=%s (aus Kartenpool)" % [
				rolle, Rounds.type_name(fallback)])
		return fallback
	return int(kandidaten[randi() % kandidaten.size()])


func _pos_aussen(center: Vector2, dist: float) -> Vector2:
	var wmax: float = float(game_manager.MAP_COLS * game_manager.TILE_SIZE) - 100.0
	var hmax: float = float(game_manager.MAP_ROWS * game_manager.TILE_SIZE) - 100.0
	var ang: float = randf_range(0.0, TAU)
	var pos: Vector2 = center + Vector2(cos(ang), sin(ang)) * dist
	pos.x = clampf(pos.x, 100.0, wmax)
	pos.y = clampf(pos.y, 100.0, hmax)
	return pos


func _count_aktiv() -> int:
	var n: int = 0
	for m in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if m.get("ghost") == true:
			continue
		n += 1
	return n


func _count_hetzer() -> int:
	var n: int = 0
	for m in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if m.get("ghost") == true:
			continue
		if Balance.rolle_von_type(int(m.get("type"))) == "hetzer":
			n += 1
	return n


func _slow_all(faktor: float) -> void:
	for m in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		if m.get("ghost") == true:
			continue
		if not m.has_meta("bal_speed_base"):
			var basis: float = float(m.get("speed"))
			m.set_meta("bal_speed_base", basis)
			m.set("speed", basis * faktor)
			m.set("shoot_timer", 6.0)
			_slow_marked.append(m)


func _clear_slow() -> void:
	if _slow_marked.is_empty():
		return
	for m in _slow_marked:
		if is_instance_valid(m) and not m.is_queued_for_deletion() and m.has_meta("bal_speed_base"):
			m.set("speed", float(m.get_meta("bal_speed_base")))
			m.remove_meta("bal_speed_base")
	_slow_marked.clear()
