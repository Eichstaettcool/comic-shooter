class_name BossesModule
extends RefCounted

# Runde 138: aus ui_manager.gd ausgelagert.
# Zustand bleibt in der Fassade - jeder Zugriff laeuft ueber `host`.
var host: Node = null

const MAP_COLS: int = 120
const MAP_ROWS: int = 80
const TILE_SIZE: int = 32

# v1.82 (B2): Staerken je Biom. Die HP bleiben am Kill-Zeit-Ziel (24 s) - sonst
# waere B4 nicht mehr messbar. Unterschieden wird ueber Kontaktschaden, Tempo
# und die Zahl der Diener, die der Boss beschwoeren darf.
const BIOM_STAERKE := {
	"erde": {"dmg": 1.00, "tempo": 1.00, "adds": 2},
	"meadow": {"dmg": 1.00, "tempo": 1.00, "adds": 2},
	"desert": {"dmg": 1.00, "tempo": 1.00, "adds": 2},
	"mars": {"dmg": 1.25, "tempo": 0.90, "adds": 3},
	"jungle": {"dmg": 0.90, "tempo": 1.15, "adds": 3},
	"volt": {"dmg": 1.10, "tempo": 1.05, "adds": 1},
}


func _spawn_boss() -> void:
	if not is_instance_valid(host.player):
		host._bdiag("SPAWN", "ABGEBROCHEN: kein Spieler-Knoten")
		return
	# Erst spawnen, wenn der alte Boss besiegt ist
	if host.current_boss != null and is_instance_valid(host.current_boss) and not host.current_boss.is_queued_for_deletion():
		host._bdiag("SPAWN", "ABGEBROCHEN: es lebt noch ein Boss (%s hp=%d)" % [
			str(host.current_boss.get("type")), int(host.current_boss.get("current_health"))])
		return
	host._boss_count += 1
	# Boss etwas ausserhalb des Schirms spawnen
	var ang := randf_range(0, TAU)
	var pos = host.player.position + Vector2(cos(ang), sin(ang)) * 600.0
	var wmax := float(MAP_COLS * TILE_SIZE) - 200.0
	var hmax := float(MAP_ROWS * TILE_SIZE) - 200.0
	pos.x = clampf(pos.x, 200.0, wmax)
	pos.y = clampf(pos.y, 200.0, hmax)
	# Runde 49: Es darf nie zwei Bosse gleichzeitig geben. Wenn
	# current_boss schon lebt, wird der alte zuerst entfernt.
	if host.current_boss != null and is_instance_valid(host.current_boss) and not host.current_boss.is_queued_for_deletion():
		host.current_boss.queue_free()
	host.current_boss = host.spawn_monster_at(pos, _biome_boss_type())
	if host.current_boss == null:
		host._bdiag("SPAWN", "WARNUNG: Boss-Spawn null - zweiter Versuch")
		pos = host.player.position + Vector2(cos(ang + PI), sin(ang + PI)) * 380.0
		host.current_boss = host.spawn_monster_at(pos, _biome_boss_type())
	host._boss_active = host.current_boss != null
	host.ui_manager.set_boss_name(_biome_boss_name())
	host.ui_manager.show_boss_warning(host._boss_count)
	if host.current_boss != null:
		# v1.63 (H1): Der Endlos-Boss kam bisher mit der Typ-Standard-HP (230) aus
		# `type_stats` - die Rechnung aus `Balance.boss_hp()` galt nur fuer Wellen,
		# Runden und den Spawner. Deshalb war "Boss = 62 HP" nur die halbe Wahrheit:
		# im Endlos-Lauf standen 230 HP ohne Kalibrierung. Jetzt EINE Quelle.
		var st_hp: String = str(host.call("gold_diff_name"))
		# v1.63 (H1): KEIN Modus-Faktor. Der Boss wird ueber die Killzeit
		# kalibriert (45 DPS * 24 s); der Endlos-Faktor 2,30 gilt fuer normale
		# Gegner und machte den Boss mit 2484 HP zu einem 55-s-Kampf.
		var hp_neu: int = Balance.boss_hp(st_hp)
		host.current_boss.set("max_health", hp_neu)
		host.current_boss.set("current_health", hp_neu)
		host.current_boss.set("start_hp", hp_neu)
		# Runde 26: echte Werte statt hart 40/40
		var bmx: int = int(host.current_boss.start_hp)
		host.ui_manager.update_boss_hp(int(host.current_boss.current_health), maxi(1, bmx))
		# v1.63 (H1): HP an der spaeten Spieler-DPS kalibriert - Zeile fuer den Beleg
		print("[BOSS][HP] art=biom stufe=%s hp=%d dauer_soll=%.0f spieler_dps=%.0f haerte_modus=%.2f angewandt=false" % [
			st_hp, bmx, Balance.boss_kill_ziel(st_hp), Balance.BOSS_REF_DPS, Balance.haerte("endlos")])
		# v1.82 (B2): Staerken je Biom anwenden und belegen.
		host.call("apply_boss_biome_stats", host.current_boss)
		host._bdiag("SPAWN", "Boss #%d type=%s hp=%d/%d pos=%s map=%s biome=%s" % [
			host._boss_count, str(host.current_boss.get("type")), int(host.current_boss.current_health),
			bmx, str(pos.round()), host.active_map, host.biome_id])
		host._boss_last_type = str(host.current_boss.get("type"))
	else:
		host._bdiag("SPAWN", "FEHLER: spawn_monster_at() lieferte null (type=%d)" % _biome_boss_type())


func _biome_boss_type() -> int:
	match host.biome_id:
		"volt":
			# Runde 49: BOSS_VOLT ist der Enum-Index 28. Vorher stand
			# hier 27 (VOLT_SPIDER) - der "Volt-Boss" war damit ein
			# normaler Spinnen-Gegner: kein Boss-Muster, keine Weak
			# Points, kein Boss-Balken. Genau das war die Meldung
			# "der Boss greift nicht an".
			return 28
		"mars":
			return 19
		# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Zweig bleibt als Daten.
		"jungle":
			return 20
		_:
			return 21


func _biome_boss_name() -> String:
	match host.biome_id:
		"volt":
			# v1.77: Volt hatte KEINEN eigenen Namen - der Boss hiess im HUD
			# "SPLITTER-KÖNIG", also wie der Erd-Boss, obwohl Typ 28 (BOSS_VOLT)
			# mit eigenem Muster spawnt. Aufgefallen bei der Konzeptpruefung.
			return "STROM-TYRANN"
		"mars":
			return "METEOR-GOLEM"
		# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Zweig bleibt als Daten.
		"jungle":
			return "ROBO-AFFE-KÖNIG"
		_:
			return "SPLITTER-KÖNIG"


func _mini_boss_type() -> int:
	# Runde 27: Mini-Bosse je Biom (Papagei / Sonde / Kaefer)
	match host.active_map:
		"mars": return 23
		# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Zweig bleibt als Daten.
		"jungle": return 24
		"volt":
			# Runde 54: eigener Volt-Mini (Index 30) statt Erd-Kaefer
			host._bdiag("MINI", "Volt-Karte -> MINI_VOLT (Spule)")
			return 30
		_: return 22


func _mini_boss_display_name(t: int) -> String:
	match t:
		22:
			return "ERD-KÄFER"
		23:
			return "MARS-SONDE"
		24:
			return "DSCHUNGEL-PAPAGEI"
		30:
			return "VOLT-SPULE"
	return "MINI-BOSS"


func name_miniboss(monster: Node) -> void:
	# E1: Name an der Boss-Leiste, wie beim grossen Boss
	if monster == null:
		return
	var nm: String = _mini_boss_display_name(int(monster.get("type")))
	host.ui_manager.set_boss_name(nm)
	print("[SPAWN][MINIBOSS] name=%s an der Leiste" % nm)


func on_miniboss_killed(dt: float, pos: Vector2 = Vector2.ZERO) -> void:
	# E2: 5x Gold eines Normalgegners + 1 Kiste, mit Belegzeile
	var normal_points: int = 20          # ein normaler Treffer im Mittelfeld
	var normal_gold: int = maxi(1, int(round(float(normal_points) * 0.24 * float(host.diff_data()["coins"]))))
	var bonus: int = normal_gold * 5
	host.gold += bonus
	print("[SPAWN][MINIBOSS] kill nach %.1fs, gold=+%d (5x %d, gesamt %d)" % [dt, bonus, normal_gold, host.gold])
	if pos == Vector2.ZERO and is_instance_valid(host.player):
		pos = host.player.global_position + Vector2(randf_range(-70, 70), randf_range(-70, 70))
	host.spawn_run_chest_at(pos, "rare")
	host.ui_manager.show_banner("MINI-BOSS BESIEGT  ·  +%d GOLD  ·  KISTE" % bonus, Color(0.99, 0.85, 0.35))


# --- v1.81 (D6): STROM-TYRANN mit zwei Phasen --------------------------------
# Phase 1: Salve. Ab 50 % Leben Phase 2 (Ueberlast) - dort heilt JEDER
# zerstoerte Generator den Boss um 10 LP. Die Heilung ist der Grund, warum man
# die Generatoren nicht einfach alle zu Beginn wegschiesst.
const BOSS_VOLT_TYP := 28
# v1.82 (B2): 0.60 wie der Musterwechsel in monster_ai._check_phase2 - vorher
# heilte der Boss ab 50 %, das Muster wechselte aber schon bei 60 %.
const PHASE_2_SCHWELLE := 0.60
const HEILUNG_PRO_GENERATOR := 10

var boss_phase: int = 1
var _phase_gemeldet: int = 0


func boss_phase_pruefen() -> void:
	var b = host.current_boss
	if b == null or not is_instance_valid(b):
		return
	if int(b.get("type")) != BOSS_VOLT_TYP:
		return
	var max_hp: float = maxf(1.0, float(b.get("max_health")))
	var anteil: float = float(b.get("current_health")) / max_hp
	var neu: int = 2 if anteil <= PHASE_2_SCHWELLE else 1
	if neu != boss_phase:
		boss_phase = neu
		if _phase_gemeldet != neu:
			_phase_gemeldet = neu
			print("[BOSS][PHASE] boss=%d phase=%d hp=%d heilung_pro_generator=%d" % [
				BOSS_VOLT_TYP, neu, int(b.get("current_health")), HEILUNG_PRO_GENERATOR])
			if host.ui_manager != null:
				host.ui_manager.show_banner(
					"UEBERLAST! GENERATOREN HEILEN DEN TYRANNEN" if neu == 2 else "STROM-TYRANN",
					Color(0.55, 0.90, 1.0) if neu == 2 else Color(1.0, 0.85, 0.35))


func boss_heilung_durch_generator() -> void:
	# Wird von volt_felder.gd bei jedem zerstoerten Generator gerufen.
	var b = host.current_boss
	if b == null or not is_instance_valid(b):
		return
	if int(b.get("type")) != BOSS_VOLT_TYP or boss_phase != 2:
		return
	var jetzt: int = int(b.get("current_health"))
	var max_hp2: int = int(b.get("max_health"))
	var neu2: int = mini(max_hp2, jetzt + HEILUNG_PRO_GENERATOR)
	b.set("current_health", neu2)
	print("[BOSS][HEILUNG] boss=%d generator=%d hp=%d->%d" % [
		BOSS_VOLT_TYP, HEILUNG_PRO_GENERATOR, jetzt, neu2])
