# MonsterAI.gd - Monster-Verhalten: folgt Spieler, 7 Typen mit Funktionen
# GREEN/RED/BLUE/PURPLE wie bisher, YELLOW=Werfer, PINK=Splitter, ORANGE=Panzer
extends CharacterBody2D

signal monster_killed(points: int, owner_slot: int, monster_pos: Vector2)
signal boss_hp(current: int, max: int)

enum MonsterType { GREEN, RED, BLUE, PURPLE, YELLOW, PINK, ORANGE, BOSS, BURROWER, GOLEM, PYRO, MARS_ALIEN, MARS_ROVER, ROBO_APE, BIG_FLOWER, MARS_DRONE, MARS_GUARD, ROBO_TIGER, VINE_TRAP, BOSS_MARS, BOSS_JUNGLE, BOSS_EARTH, MINI_EARTH, MINI_MARS, MINI_JUNGLE, VOLT_DRONE, VOLT_TROOPER, VOLT_SPIDER, BOSS_VOLT, VOLT_SPOOLER, MINI_VOLT, SPORENBRUT, SCHILD, HEROLD, SPORE, MARS_BOMBER, MARS_WURM, MARS_POLYP, MARS_ZIELER, MARS_TITAN, VOLT_GRINDER, VOLT_KONDENSATOR, VOLT_WAECHTER, VOLT_GEIST, VOLT_UEBERLADER }

var type: MonsterType = MonsterType.GREEN
var speed: float = 80.0
var max_health: int = 3
var current_health: int = 3
var damage_amount: int = 1
var points_worth: int = 10
var target: Node2D = null
var damage_cooldown: float = 0.0
var facing_direction: Vector2 = Vector2.LEFT
var anim_time: float = 0.0
var gm: Node = null
var shoot_timer: float = 1.0
var base_scale := Vector2.ONE
# Boss-Angriffsmuster (Punkt 4)
var boss_state: int = 0            # 0 = Kugelfächer, 1 = Anlauf, 2 = Beschwören
var boss_timer: float = 3.0
var boss_telegraph: float = 0.0
var boss_charge_dir: Vector2 = Vector2.ZERO
# Graber
var burrow_timer: float = 3.0
# Rover-Anlauf (Runde 12)
var charge_timer: float = 2.8
var charge_state: int = 0
var charge_hold: float = 0.0
var charge_dir: Vector2 = Vector2.ZERO
var _escape_timer: float = 0.0
# Eigenschaften (Runde 14)
var armor: float = 0.0
var kamikaze: bool = false
var dmg_mult: float = 1.0          # Schwierigkeits-Faktor fuer Kontaktschaden
var ranged: bool = false          # schiesst dieser Gegner in diesem Frame?
var start_hp: int = 1             # fuer Phase 2
# v1.63 (H4/H5): Phase 2 ab 60 % HP - neues Muster (Ring-Salve + Doppel-Sprung),
# sichtbarer Wut-Zustand, 1 s unverwundbar beim Wechsel.
var boss_phase: int = 1
var p2_step: int = 0
var jump_dir: Vector2 = Vector2.ZERO
# v1.56 (Spec K4): Bosse haben 2 Phasen. Beim Wechsel (60 %) ist der Boss
# 1 s unverwundbar und wechselt das Muster - kein Schadensfenster.
var bal_invuln_until_ms: int = 0
var warn_sprite: Sprite2D = null   # Ladeblitz als Vorwarnung
# Runde 49: Miniboss-HP-Bar (schwebt ueber dem Kopf)
var mini_bar_bg: ColorRect = null
var mini_bar_fill: ColorRect = null
# Runde 49: Aura (zeigt die aktive Biom-Faehigkeit)
var aura: Sprite2D = null
var aura_tween: Tween = null
var ability_cd: float = 0.0
# v1.78 (C2): Zugfeld des Polypen
var field_cd: float = 0.0
var _feld_ziel: Node = null
var overcharged: bool = false       # Runde 54: Volt-Spule, Phase 2
var active_ability: Dictionary = {}
# Runde 49: Weak Points (Schild/Kern) - Schaden-Multiplikator
var weak_points: Array = []         # [{ "pos": Vector2, "r": float, "mult": float }]
var hit_flash: float = 0.0
# Runde 49: Dash-Angriff
var dash_state: int = 0             # 0 = kein Dash, 1 = Aufwind, 2 = Angriff
var dash_dir: Vector2 = Vector2.ZERO
var dash_timer: float = 0.0
var dash_cycle: int = 0
# Runde 49: Eigenes Muster fuer die Mini-Bosse
var mini_state: int = 0
# Runde 49: Basis-Position des Sprites - die schwebende Drohne
# braucht einen Anker, um sich relativ dazu zu bewegen
var base_sprite_pos: Vector2 = Vector2.ZERO
# v1.41 (M): Unterstuetzungs-Monster
var front_block: float = 0.0        # SCHILDTRÄGER: Schadensreduktion von vorn
var front_winkel: float = 70.0      # halber Oeffnungswinkel in Grad
var aura_radius: float = 0.0        # HEROLD: Wirkungsradius
var aura_speed: float = 1.0         # HEROLD: Tempo-Bonus
var split_into: int = -1            # SPORENBRUT: Kind-Typ beim Tod
var split_count: int = 0
var split_hp: float = 0.0
var life_left: float = -1.0         # SPORE: Restlebenszeit
var speed_ref: float = 0.0          # Basistempo ohne Aura-Buff
var aura_buff_t: float = 0.0        # laeuft ab, wenn kein Herold in der Naehe
var shield_hits: int = 0            # Diagnose: geblockte Treffer
var _aura_tick: float = 0.0

# v1.72 (A2): Rueckstoss ohne Teleport. Vorher setzte game_manager.monster_abstossen
# global_position direkt um 90 px -> ein Sprung in EINEM Frame (Nutzermeldung
# "Gegner teleportieren nach dem Treffer"). Jetzt laeuft der Rueckstoss als
# Geschwindigkeitsanteil durch move_and_slide: gedeckelt, kollidierend, messbar.
const KNOCK_SPEED_PX_S := 480.0      # 8 px je Frame bei 60 fps
var knock_dir: Vector2 = Vector2.ZERO
var knock_left: float = 0.0
var knock_schritte: int = 0
var knock_gesamt: float = 0.0
var knock_max: float = 0.0
var knock_erste_pos: Vector2 = Vector2.ZERO
var knock_log_offen: bool = false


# Runde 49: Biom-spezifische Miniboss-Faehigkeiten.
# Die Aura-Farbe und der Effekt folgen der Faehigkeit des aktuellen Bioms.
const MINI_ABILITIES := MonsterStats.MINI_ABILITIES

const type_stats: Dictionary = {   # Runde 34: const -> statische Helfer fuer Geist-Sprites
	MonsterType.GREEN: { "speed": 60.0, "health": 3, "damage": 1, "points": 10, "texture_key": "monster_green" },
	MonsterType.RED: { "speed": 125.0, "health": 2, "damage": 1, "points": 20, "texture_key": "monster_red" },
	MonsterType.BLUE: { "speed": 90.0, "health": 4, "damage": 1, "points": 30, "texture_key": "monster_blue" },
	MonsterType.PURPLE: { "speed": 70.0, "health": 6, "damage": 2, "points": 50, "texture_key": "monster_purple" },
	MonsterType.YELLOW: { "speed": 75.0, "health": 3, "damage": 1, "points": 15, "texture_key": "monster_yellow" },
	MonsterType.PINK: { "speed": 105.0, "health": 4, "damage": 1, "points": 12, "texture_key": "monster_pink" },
	MonsterType.ORANGE: { "speed": 45.0, "health": 12, "damage": 1, "points": 60, "texture_key": "monster_orange" },
	MonsterType.BOSS: { "speed": 38.0, "health": 120, "damage": 2, "points": 300, "texture_key": "boss", "scale": 1.9, "radius": 34.0 },
	# Runde 16 (B1): eigener Boss je Biom, deutlich mehr Leben + eigene Angriffe
	MonsterType.BOSS_MARS: { "speed": 44.0, "health": 180, "damage": 3, "points": 900, "texture_key": "boss_mars", "scale": 0.42, "radius": 52.0 },
	MonsterType.BOSS_JUNGLE: { "speed": 60.0, "health": 200, "damage": 3, "points": 1000, "texture_key": "boss_jungle", "scale": 0.44, "radius": 50.0 },
	MonsterType.BOSS_EARTH: { "speed": 46.0, "health": 230, "damage": 3, "points": 1100, "texture_key": "boss_earth", "scale": 0.42, "radius": 54.0, "armor": 0.20 },
	# Runde 27: eigene Mini-Bosse (alle 5 Wellen) - je Biom ein eigenes Design
	MonsterType.MINI_EARTH: { "speed": 100.0, "health": 125, "damage": 2, "points": 260, "texture_key": "boss_mini_earth", "scale": 0.45, "radius": 34.0 },
	MonsterType.MINI_MARS: { "speed": 90.0, "health": 120, "damage": 2, "points": 260, "texture_key": "boss_mini_mars", "scale": 0.45, "radius": 34.0 },
	MonsterType.MINI_JUNGLE: { "speed": 108.0, "health": 115, "damage": 2, "points": 260, "texture_key": "boss_mini_jungle", "scale": 0.45, "radius": 34.0 },
	# Runde 54: eigener Mini-Boss fuer die Elektro-Karte (vorher Erd-Kaefer)
	MonsterType.MINI_VOLT: { "speed": 96.0, "health": 130, "damage": 2, "points": 280, "texture_key": "boss_mini_volt", "scale": 0.45, "radius": 34.0, "armor": 0.15 },
	# Runde 35: Elektro-Welt - Schwebedrohne, Spulentrooper, Spinnenspule
	MonsterType.VOLT_DRONE: { "speed": 120.0, "health": 6, "damage": 2, "points": 70, "texture_key": "monster_volt_drone" },
	MonsterType.VOLT_TROOPER: { "speed": 78.0, "health": 16, "damage": 2, "points": 95, "texture_key": "monster_volt_trooper" },
	MonsterType.VOLT_SPIDER: { "speed": 105.0, "health": 10, "damage": 2, "points": 85, "texture_key": "monster_volt_spider" },
	MonsterType.BOSS_VOLT: { "speed": 50.0, "health": 260, "damage": 3, "points": 1400, "texture_key": "boss_volt", "scale": 0.45, "radius": 54.0 },
	# v1.78 (C1): Granatwerfer. 10 HP, 2 Schaden, wirft auf Vorhalt; die Granate
	# selbst richtet den Flaechenschaden an (scripts/entities/grenade.gd).
	MonsterType.MARS_BOMBER: { "speed": 46.0, "health": 10, "damage": 2, "points": 120, "texture_key": "monster_mars_bomber", "scale": 0.85, "radius": 30.0 },
	# v1.78 (C2): weitere Mars-Monster (scratch/mars_monster.md)
	MonsterType.MARS_WURM: { "speed": 52.0, "health": 12, "damage": 1, "points": 130, "texture_key": "monster_mars_wurm", "scale": 0.9, "radius": 28.0 },
	MonsterType.MARS_POLYP: { "speed": 0.0, "health": 16, "damage": 1, "points": 140, "texture_key": "monster_mars_polyp", "scale": 0.85, "radius": 30.0 },
	MonsterType.MARS_ZIELER: { "speed": 40.0, "health": 8, "damage": 2, "points": 110, "texture_key": "monster_mars_zieler", "scale": 0.8, "radius": 26.0 },
	MonsterType.MARS_TITAN: { "speed": 38.0, "health": 26, "damage": 2, "points": 190, "texture_key": "monster_mars_titan", "scale": 1.0, "radius": 34.0 },
	# v1.80 (Volt-Konzept): fuenf neue Typen der Elektro-Welt
	MonsterType.VOLT_GRINDER: { "speed": 96.0, "health": 14, "damage": 1, "points": 150, "texture_key": "monster_volt_grinder", "scale": 0.9, "radius": 26.0 },
	MonsterType.VOLT_KONDENSATOR: { "speed": 0.0, "health": 18, "damage": 2, "points": 170, "texture_key": "monster_volt_kondensator", "scale": 1.0, "radius": 30.0 },
	MonsterType.VOLT_WAECHTER: { "speed": 54.0, "health": 26, "damage": 2, "points": 210, "texture_key": "monster_volt_waechter", "scale": 1.05, "radius": 32.0 },
	MonsterType.VOLT_GEIST: { "speed": 110.0, "health": 10, "damage": 1, "points": 140, "texture_key": "monster_volt_geist", "scale": 0.85, "radius": 24.0 },
	MonsterType.VOLT_UEBERLADER: { "speed": 44.0, "health": 22, "damage": 2, "points": 190, "texture_key": "monster_volt_ueberlader", "scale": 1.0, "radius": 28.0 },
	# Runde 49: Spulentrooper - langsam, zaeh, schiesst eine 3er-Salve
	MonsterType.VOLT_SPOOLER: { "speed": 52.0, "health": 22, "damage": 3, "points": 130, "texture_key": "monster_volt_spooler" },
	# Biom-Spezialisten (Punkt 5)
	MonsterType.BURROWER: { "speed": 95.0, "health": 5, "damage": 1, "points": 45, "texture_key": "monster_burrower" },
	MonsterType.GOLEM: { "speed": 40.0, "health": 16, "damage": 1, "points": 70, "texture_key": "monster_golem" },
	MonsterType.PYRO: { "speed": 65.0, "health": 5, "damage": 1, "points": 55, "texture_key": "monster_pyro" },
	# Runde 12: Welten-spezifische Gegner
	MonsterType.MARS_ALIEN: { "speed": 72.0, "health": 4, "damage": 1, "points": 55, "texture_key": "monster_mars_alien" },
	MonsterType.MARS_ROVER: { "speed": 46.0, "health": 14, "damage": 2, "points": 85, "texture_key": "monster_mars_rover" },
	MonsterType.ROBO_APE: { "speed": 78.0, "health": 6, "damage": 1, "points": 65, "texture_key": "monster_robo_ape" },
	MonsterType.BIG_FLOWER: { "speed": 0.0, "health": 11, "damage": 1, "points": 90, "texture_key": "monster_big_flower" },
	# Runde 14: eigene Eigenschaften je Planet
	MonsterType.MARS_DRONE: { "speed": 132.0, "health": 3, "damage": 2, "points": 50, "texture_key": "monster_mars_drone", "kamikaze": true },
	MonsterType.MARS_GUARD: { "speed": 38.0, "health": 22, "damage": 2, "points": 110, "texture_key": "monster_mars_guard", "armor": 0.5 },
	MonsterType.ROBO_TIGER: { "speed": 124.0, "health": 8, "damage": 1, "points": 75, "texture_key": "monster_robo_tiger" },
	MonsterType.VINE_TRAP: { "speed": 0.0, "health": 12, "damage": 2, "points": 90, "texture_key": "monster_vine_trap" },
	# v1.41 (M): drei Unterstuetzungs-Monster + die Spore als Teilungs-Kind
	MonsterType.SPORENBRUT: { "speed": 128.0, "health": 6, "damage": 1, "points": 40, "texture_key": "monster_sporenbrut", "split_into": 34, "split_count": 2, "split_hp": 0.4 },
	MonsterType.SCHILD: { "speed": 56.0, "health": 14, "damage": 2, "points": 75, "texture_key": "monster_schild", "front_block": 0.70, "front_winkel": 70.0 },
	MonsterType.HEROLD: { "speed": 48.0, "health": 9, "damage": 0, "points": 95, "texture_key": "monster_herold", "aura_radius": 180.0, "aura_speed": 1.25, "hp_faktor": 1.5 },
	MonsterType.SPORE: { "speed": 112.0, "health": 3, "damage": 1, "points": 12, "texture_key": "monster_spore", "lifetime": 8.0 }
}

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

func _ready():
	add_to_group("monsters")
	collision_layer = 2
	collision_mask = 17
	_setup_type_stats()
	# Runde 49: Sprite-Basis merken (fuer das Schweben der Drohne)
	base_sprite_pos = sprite.position
	# Runde 49: Boss-Objekte aufbauen. ACHTUNG: set_type() wird erst
	# NACH add_child() gerufen - _ready() sieht also noch den
	# Default-Typ. Deshalb wird _apply_boss_visuals() auch in set_type()
	# aufgerufen (idempotent).
	_apply_boss_visuals()


func _apply_boss_visuals() -> void:
	# Runde 49: Idempotent - baut HP-Bar/Aura/Weak-Points je nach Typ
	if is_mini_boss():
		if mini_bar_bg == null:
			_build_mini_bar()
		elif mini_bar_fill != null:
			# Runde 49c: Die Bar muss zum Boss passen - sie haengt
			# an base_scale, das sich mit dem Typ aendert.
			var sc: float = base_scale.x
			mini_bar_bg.scale = Vector2(sc, sc)
			mini_bar_bg.position = Vector2(-48, -74)
		if aura == null:
			_build_aura()
	if is_boss() and weak_points.is_empty():
		_setup_weak_points()


func _update_mini_bar() -> void:
	# Runde 49: Die Bar zeigt current_health/max_health
	if mini_bar_fill == null or mini_bar_bg == null:
		return
	var frac: float = 0.0
	if max_health > 0:
		frac = clampf(float(current_health) / float(max_health), 0.0, 1.0)
	mini_bar_fill.size.x = 116.0 * frac
	# Farbe: gruen -> gelb -> rot
	if frac > 0.5:
		mini_bar_fill.color = Color(0.40, 0.88, 0.35)
	elif frac > 0.25:
		mini_bar_fill.color = Color(0.98, 0.80, 0.25)
	else:
		mini_bar_fill.color = Color(0.95, 0.25, 0.30)
	# Die Bar folgt der Skalierung des Monsters
	var sc: float = base_scale.x
	mini_bar_bg.scale = Vector2(sc, sc)
	mini_bar_bg.position = Vector2(-60.0 * sc, -110.0 * sc)


func _build_mini_bar() -> void:
	# Runde 49: Schwebende HP-Bar ueber dem Miniboss-Kopf
	# Runde 49c: Die Bar war 120 px breit bei einem nur 100 px hohen
	# Boss und lag bei -110 - sie war breiter als der Boss selbst und
	# schwebte abgeschnitten daneben. Jetzt: sie skaliert MIT dem
	# Boss und sitzt direkt ueber dem Kopf.
	var sc: float = base_scale.x
	mini_bar_bg = ColorRect.new()
	mini_bar_bg.name = "MiniBarBg"
	mini_bar_bg.color = Color(0.08, 0.06, 0.10, 0.88)
	mini_bar_bg.size = Vector2(96, 13)
	mini_bar_bg.position = Vector2(-48, -74)
	mini_bar_bg.scale = Vector2(sc, sc)
	mini_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_bar_bg.z_index = 40
	add_child(mini_bar_bg)
	mini_bar_fill = ColorRect.new()
	mini_bar_fill.name = "MiniBarFill"
	mini_bar_fill.color = Color(0.95, 0.25, 0.30)
	mini_bar_fill.size = Vector2(92, 9)
	mini_bar_fill.position = Vector2(2, 2)
	mini_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_bar_bg.add_child(mini_bar_fill)


func _build_aura() -> void:
	# Runde 53: FIX - hier stand "monster_green". Dadurch erschien hinter
	# dem neuen Boss-Sprite ein ALTES Monster-Sprite, das beim Einsatz
	# der Faehigkeit pulsierte ("alte Textur bewegt sich im Hintergrund").
	aura = Sprite2D.new()
	aura.name = "AbilityAura"
	aura.texture = TextureManager.get_texture("glow_common")
	aura.modulate = Color(1, 1, 1, 0)
	aura.scale = Vector2(1.6, 1.6)
	aura.z_index = -5
	add_child(aura)
	print("[BOSS][VISUAL] AbilityAura gebaut: texture=glow_common (vorher monster_green)")


func _setup_weak_points() -> void:
	if type == MonsterType.MINI_VOLT:
		# Runde 54: Nur der leuchtende Kern ist verwundbar (Weltkoordinaten,
		# unskaliert: Kern sitzt ~16 px unter der Mitte).
		weak_points = [ { "pos": Vector2(2, 16), "r": 16.0, "mult": 2.5 } ]
		return
	# Runde 49: Zwei Weak Points pro Boss - ein Schild (links) und ein
	# Kern (oben). Treffer dort richten den SCHILD-Multiplikator.
	weak_points = [
		{ "pos": Vector2(-46, -6), "r": 30.0, "mult": 2.5 },
		{ "pos": Vector2(0, -58), "r": 26.0, "mult": 2.5 },
	]


func _biome_key() -> String:
	# Runde 54: FIX - hier stand gm.active_map_id(), diese Methode gibt es
	# nicht. Dadurch fiel JEDER Mini-Boss auf "earth" zurueck und warf
	# immer ERDBEBEN, auch auf Mars/Jungle/Volt. Jetzt entscheidet der Typ.
	match type:
		MonsterType.MINI_MARS: return "mars"
		# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Zuordnung bleibt als Daten.
		MonsterType.MINI_JUNGLE: return "jungle"
		MonsterType.MINI_VOLT: return "volt"
		MonsterType.MINI_EARTH: return "earth"
	if gm != null and gm.has_method("active_map_id"):
		var mid: String = str(gm.call("active_map_id"))
		if MINI_ABILITIES.has(mid):
			return mid
	return "earth"


func _weak_point_at(local_pos: Vector2) -> Dictionary:
	# Runde 49: Liefert den Weak-Point, in den der Einschlag fiel
	for wp in weak_points:
		var d: Vector2 = local_pos - (wp["pos"] as Vector2)
		if d.length() <= float(wp["r"]):
			return wp
	return {}


func _trigger_ability() -> void: _mpat_p()._trigger_ability()


func _players_alive() -> Array: return MonsterTargeting.players_alive(gm)


func _nearest_player(): return MonsterTargeting.nearest_player(gm, global_position)


func _setup_type_stats(): return _mstats_p()._setup_type_stats()

func set_type(t: MonsterType) -> void:
	type = t
	_setup_type_stats()
	# Runde 49: Boss-Objekte (HP-Bar, Aura, Weak-Points) fuer den
	# neuen Typ aufbauen - set_type() laeuft nach add_child(),
	# also NACH _ready().
	_apply_boss_visuals()

func set_target(t: Node2D) -> void:
	target = t

func set_gm(g: Node) -> void:
	gm = g

# Mini-Version (Splitter-Kinder)
func set_mini() -> void:
	# Runde 75: Vorher wurde hier max_health/current_health auf 2 gesetzt.
	# Ein Mini-Boss mit 2 HP stirbt beim ersten Treffer - er wirkt dadurch
	# wie "gar nicht gespawnt". Nur die Groesse wird angepasst.
	base_scale = Vector2(0.72, 0.72)
	if current_health > 400:
		max_health = 400
		current_health = 400
	if collision_shape != null:
		collision_shape.scale = base_scale
	print("[BOSS] set_mini: hp=%d/%d scale=0.72" % [current_health, max_health])

# --- LAN-Geist (Client): keine KI, Position kommt vom Host ---
var ghost: bool = false
var net_id: int = 0
var ghost_target_pos: Vector2 = Vector2.ZERO
var ghost_hp: int = 0

func setup_ghost(gid: int, mtype: int, x: float, y: float, hp_max: int) -> void:
	ghost = true
	net_id = gid
	position = Vector2(x, y)
	ghost_target_pos = position
	set_type(mtype)
	max_health = hp_max
	current_health = hp_max
	ghost_hp = hp_max
	collision_layer = 0
	collision_mask = 0
	set_physics_process(false)   # keine KI, kein Kontakt
	set_process(true)

func sync_ghost(x: float, y: float, hp: int, angle_deg: float) -> void:
	ghost_target_pos = Vector2(x, y)
	if hp < ghost_hp:
		_flash_hit()
	ghost_hp = hp
	current_health = hp
	if sprite != null:
		sprite.flip_h = cos(deg_to_rad(angle_deg)) < 0.0

func _flash_hit() -> void:
	if sprite == null:
		return
	sprite.modulate = Color(2.2, 2.2, 2.2)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 1, 1), 0.12)

func _process(delta: float) -> void:
	if not ghost or sprite == null:
		return
	# Position weich nachziehen + Comic-Wackeln weiterlaufen lassen
	position = position.lerp(ghost_target_pos, clampf(delta * 12.0, 0.0, 1.0))
	anim_time += delta
	var bob := sin(anim_time * 9.0 + type * 2.0) * 0.06
	sprite.scale = Vector2((1.0 + bob) * base_scale.x, (1.0 - bob) * base_scale.y)

# BOSS: groß + Herzleiste im HUD
func is_boss() -> bool:
	return type == MonsterType.BOSS or type == MonsterType.BOSS_MARS or type == MonsterType.BOSS_JUNGLE 		or type == MonsterType.BOSS_EARTH or type == MonsterType.BOSS_VOLT or is_mini_boss()

static func ghost_texture_key(mtype: int) -> String:
	# Runde 34: Client-Geister sind nur noch ein Sprite (kein Monster-Scene)
	var st: Dictionary = type_stats.get(mtype, {})
	return str(st.get("texture_key", "monster_green"))

static func ghost_scale(mtype: int) -> float:
	var st: Dictionary = type_stats.get(mtype, {})
	return float(st.get("scale", 1.0))

func apply_wave_mult(hp_mult: float, spd_mult: float) -> void:
	# Runde 34: Balance-Tabelle (HP/Speed der aktuellen Welle)
	if hp_mult > 0.0:
		max_health = maxi(1, int(round(float(max_health) * hp_mult)))
		current_health = max_health
	if spd_mult > 0.0:
		speed *= spd_mult

func counts_for_wave() -> bool:
	# Runde 31: Rankenfallen und Pflanzen sind Hindernisse (sie schiessen bzw.
	# schaden bei Beruehrung), zaehlen aber NICHT zum Wellen-Fortschritt - sie
	# waren sonst schwer zu finden und blockierten den Wellenabschluss.
	return type != MonsterType.VINE_TRAP and type != MonsterType.BIG_FLOWER

func is_mini_boss() -> bool:
	return type == MonsterType.MINI_EARTH or type == MonsterType.MINI_MARS or type == MonsterType.MINI_JUNGLE or type == MonsterType.MINI_VOLT


func is_biome_boss() -> bool:
	# Runde 49: Die Biom-Bosse - als PREDICATE, damit ein neuer
	# Boss-Typ nicht wieder aus der Liste fällt (das war der Grund,
	# warum der Volt-Boss nicht angriff).
	return type == MonsterType.BOSS_MARS or type == MonsterType.BOSS_JUNGLE \
		or type == MonsterType.BOSS_EARTH or type == MonsterType.BOSS_VOLT


func _mini_boss_pattern(delta: float, direction: Vector2, dist: float, spd_mult: float) -> void: _mpat_p()._mini_boss_pattern(delta, direction, dist, spd_mult)


# v1.72 (A2): Sprung-Waechter im Monster selbst. Jedes Monster vergleicht seine
# Position mit der des letzten Physics-Frames; > 40 px ohne Respawn-Marker heisst
# Teleport. Das ist die Messquelle fuer den Diag (kein Abtast-Coroutine-Problem):
# der Vergleich laeuft genau auf dem Knoten, der sich bewegt.
const JUMP_SCHWELLE_PX := 40.0
static var jump_gesamt: int = 0
static var _dbg: int = -1
var _jw_prev: Vector2 = Vector2.ZERO
var _jw_ok: bool = false

static func jump_reset() -> void:
	jump_gesamt = 0


func _jump_watch() -> void:
	var _jw_pos: Vector2 = global_position
	if _jw_ok:
		var _jd: float = _jw_prev.distance_to(_jw_pos)
		if _dbg < 0:
			_dbg = 1 if OS.get_environment("COMIC_JUMP_DBG") == "1" else 0
		if _dbg == 1 and _jd > 20.0:
			print("[ENEMY][DBG] id=%d delta=%.1fpx frame=%d prev=(%.1f,%.1f) neu=(%.1f,%.1f) rf=%d abst=%d" % [
				get_instance_id(), _jd, Engine.get_physics_frames(), _jw_prev.x, _jw_prev.y,
				_jw_pos.x, _jw_pos.y, int(get_meta("respawn_frame", -999)),
				absi(Engine.get_physics_frames() - int(get_meta("respawn_frame", -999)))])
		if _jd > JUMP_SCHWELLE_PX:
			var _rf: int = int(get_meta("respawn_frame", -999))
			if absi(Engine.get_physics_frames() - _rf) > 2:
				jump_gesamt += 1
				print("[ENEMY][JUMP] id=%d typ=%d delta=%.1fpx frame=%d art=%s" % [
					get_instance_id(), int(type), _jd, Engine.get_physics_frames(),
					str(get_meta("respawn_art", "-"))])
	_jw_prev = _jw_pos
	_jw_ok = true


# v1.72 (A2): Rueckstoss anfordern. `dist` = Gesamtstrecke in px, verteilt auf
# Frames ueber move_and_slide (kein Positionssprung).
func apply_knockback(dir: Vector2, dist: float) -> void:
	if dist <= 0.0:
		return
	if dir.length() < 0.001:
		dir = Vector2.RIGHT
	knock_dir = dir.normalized()
	knock_left = maxf(knock_left, 0.0) + dist
	if not knock_log_offen:
		knock_log_offen = true
		knock_schritte = 0
		knock_gesamt = 0.0
		knock_max = 0.0
		knock_erste_pos = global_position


func _knock_velocity() -> Vector2:
	if knock_left <= 0.0:
		return Vector2.ZERO
	return knock_dir * KNOCK_SPEED_PX_S


func _knock_nach_move(vorher: Vector2) -> void:
	if knock_left <= 0.0 and not knock_log_offen:
		return
	var nachher: Vector2 = global_position
	var d: float = vorher.distance_to(nachher)
	knock_schritte += 1
	knock_gesamt += d
	knock_max = maxf(knock_max, d)
	if knock_schritte == 1:
		print("[ENEMY][HIT] id=%d typ=%d pos_alt=(%.1f,%.1f) pos_neu=(%.1f,%.1f) delta=%.2fpx frame=%d" % [
			get_instance_id(), int(type), vorher.x, vorher.y, nachher.x, nachher.y, d,
			Engine.get_physics_frames()])
	knock_left = maxf(0.0, knock_left - d)
	var abbruch: String = ""
	if knock_schritte >= 40 and knock_left > 0.001:
		abbruch = " wand"
		knock_left = 0.0
	if knock_left <= 0.001:
		print("[ENEMY][KNOCK] id=%d typ=%d schritte=%d gesamt=%.1fpx max_schritt=%.2fpx start=(%.1f,%.1f) ende=(%.1f,%.1f) abbruch=%s" % [
			get_instance_id(), int(type), knock_schritte, knock_gesamt, knock_max,
			knock_erste_pos.x, knock_erste_pos.y, nachher.x, nachher.y,
			abbruch if abbruch != "" else "keiner"])
		knock_log_offen = false


# v1.72 (A2): legitime Spruenge markieren, damit sie nicht als Teleport zaehlen.
func _respawn_mark(art: String) -> void:
	set_meta("respawn_frame", Engine.get_physics_frames())
	set_meta("respawn_art", art)


func _physics_process(delta: float) -> void:
	# Runde 110: Auf dem CLIENT keine eigene KI. Vorher lief jedes Monster
	# lokal weiter und wurde gleichzeitig vom Host-Snapshot versetzt ->
	# "Monster sind anders" + Teleportieren + Ruckeln.
	# Position/Leben kommen ausschliesslich vom Host.
	if gm != null and bool(gm.get("coop_client")):
		return
	# v1.72 (A2): Sprung-Waechter (Teleport-Erkennung) laeuft vor jeder Bewegung
	_jump_watch()
	# Lauf-Wackeln (Comic-Squash)
	anim_time += delta
	# v1.41 (M): Lebenszeit der Sporen, Aura des Herolds, Buff-Ablauf
	_mph_p()._tick_lifetime(delta)
	_mph_p()._tick_aura_buff(delta)
	if type == MonsterType.HEROLD:
		_mph_p()._aura_tick_fn(delta)
	# Runde 49: Der Weak-Point-Blitz verblasst wieder
	if hit_flash > 0.0:
		hit_flash -= delta
		if hit_flash <= 0.0:
			sprite.modulate = Color(1, 1, 1)
	# Runde 49: Miniboss-HP-Bar fuellen + Biom-Faehigkeit ausloesen
	if is_mini_boss():
		# Runde 54: Volt-Spule geht ab 35 % Leben in Ueberladung
		if type == MonsterType.MINI_VOLT and not overcharged and max_health > 0 \
				and current_health <= int(float(max_health) * 0.35):
			overcharged = true
			speed *= 1.35
			if aura != null:
				aura.modulate = Color(0.55, 0.85, 1.0, 0.55)
				aura.scale = Vector2(2.0, 2.0)
			print("[BOSS][PHASE] Volt-Spule ueberladen: hp=%d/%d speed=%.0f cd=3.0" % [
				current_health, max_health, speed])
		_update_mini_bar()
		ability_cd -= delta * _frost_faktor * _mph_p()._volt_ladung()
		if ability_cd <= 0.0:
			_trigger_ability()
	var bob := sin(anim_time * 9.0 + type * 2.0) * 0.06
	sprite.scale = Vector2((1.0 + bob) * base_scale.x, (1.0 - bob) * base_scale.y)

	if damage_cooldown > 0:
		damage_cooldown -= delta

	# Sicherheitsnetz (Bugfix Runde 9): nie ausserhalb der Weltwand feststecken,
	# sonst ist eine Welle nicht raeumbar (Monster unsichtbar hinter der Grenze).
	_escape_timer += delta
	if _escape_timer >= 1.0 and gm != null and gm.has_method("get_map_bounds"):
		_escape_timer = 0.0
		var wb: Rect2 = gm.call("get_map_bounds")
		if not wb.has_point(global_position):
			global_position = Vector2(
				clampf(global_position.x, wb.position.x + 90.0, wb.end.x - 90.0),
				clampf(global_position.y, wb.position.y + 90.0, wb.end.y - 90.0))

	# Korruptionszonen-Boost + Biom-Tint + Frost-Buff
	var zone_boost := 1.0
	var tint := Color(1, 1, 1)
	if gm != null and gm.has_method("is_corrupted") and gm.is_corrupted(global_position):
		zone_boost = 1.35
		tint = Color(1.0, 0.72, 0.72)
	# Karten-Tempo (Runde 11): Wueste/… geben Monstern mehr Tempo
	if gm != null and gm.has_method("get_monster_speed_mult"):
		zone_boost *= float(gm.call("get_monster_speed_mult"))
	if gm != null and gm.has_method("get_biome_tint"):
		tint *= gm.get_biome_tint()
	var frost := 1.0
	if gm != null and gm.has_method("is_frozen") and gm.is_frozen():
		frost = 0.35
		# v1.74 (E2): Der alte Tint (0.75/0.90/1.00) war auf einer farbigen Figur
		# praktisch unsichtbar. Jetzt deutlich eis-blau und heller; zusaetzlich
		# haengt ein heller Frost-Rand als Kind-Sprite daran (_frost_look).
		# Eisig = HELLER und blaustichig. Das alte 0.62/0.86/1.35 dunkelte die
		# Figur ab und las sich als "lila Monster", nicht als "eingefroren".
		tint *= Color(0.98, 1.30, 1.75)
		_mph_p()._set_frost_look(true)
	elif _frost_an:
		_mph_p()._set_frost_look(false)
	# v1.74 (E1): Auch Schuesse und Faehigkeiten laufen mit dem Frost-Faktor -
	# vorher bewegten sich eingefrorene Gegner langsamer, feuerten aber im
	# normalen Takt weiter (der Shop verspricht "stehen still").
	_frost_faktor = frost
	sprite.modulate = tint

	# Ziel: im Duo immer den naeheren Helden jagen
	if gm != null and gm.has_method("get_nearest_target"):
		target = gm.get_nearest_target(global_position)
	if target == null or not is_instance_valid(target):
		return

	var to_target := target.global_position - global_position
	var dist := to_target.length()
	var direction := Vector2.ZERO
	if dist > 0.001:
		direction = to_target / dist
	ranged = false
	# v1.61 (A4): Geschossschaden kommt aus damage_amount, nicht aus einer
	# Zahl im Aufruf. Vorher feuerte VOLT_TROOPER hart 2 Schaden, obwohl der
	# Runden-Modus ihn auf 1 herunterrechnet - Runde 1 auf Volt war toedlich.

	_mph_p().process_phase(delta, direction, dist, zone_boost * frost)

	# Telegraph (Runde 15): 0,42 s vor dem Schuss pulsiert ein roter Ladeblitz
	if ranged:
		_ensure_warn()
		var armed := shoot_timer <= 0.42 and shoot_timer > 0.0
		warn_sprite.visible = armed and current_health > 0
		if armed:
			var pl := 1.0 + 0.30 * sin(float(Time.get_ticks_msec()) * 0.022)
			warn_sprite.scale = Vector2(0.42 * pl, 0.42 * pl)
			warn_sprite.modulate.a = 0.8
	elif warn_sprite != null and is_instance_valid(warn_sprite):
		warn_sprite.visible = false
	else:
		if direction != Vector2.ZERO:
			facing_direction = direction
			if direction.x > 0:
				sprite.flip_h = false
			elif direction.x < 0:
				sprite.flip_h = true
		velocity = direction * speed * zone_boost * frost

	# v1.72 (A2): Rueckstoss als Geschwindigkeitsanteil - gedeckelt auf
	# KNOCK_SPEED_PX_S, laeuft durch move_and_slide (kollidiert, kein Sprung).
	var _knock_v: Vector2 = _knock_velocity()
	if _knock_v != Vector2.ZERO:
		velocity += _knock_v
	var _pos_vor_move: Vector2 = global_position
	move_and_slide()
	_knock_nach_move(_pos_vor_move)

	# Collision mit Spieler
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider != null and collider.is_in_group("player") and damage_cooldown <= 0:
			var dmg := damage_amount
			if gm != null and gm.has_method("get_monster_damage_mult"):
				dmg = int(round(float(damage_amount) * float(gm.call("get_monster_damage_mult"))))
			# v1.88 (B188-12): take_damage() meldet, ob der Treffer WIRKLICH landete.
			# Nur dann wird der Angreifer selbst zurueckgestossen - keine Nachbarn.
			var gelandet: bool = bool(collider.call("take_damage", maxi(1, int(round(float(dmg) * dmg_mult)))))
			if gelandet:
				var kb_dir: Vector2 = (global_position - (collider as Node2D).global_position)
				if kb_dir.length() < 1.0:
					kb_dir = Vector2.RIGHT
				apply_knockback(kb_dir.normalized(), 90.0)
				# EISGOLEM: verlangsamt den getroffenen Helden (nur bei echtem Treffer)
				if type == MonsterType.GOLEM and gm != null and gm.has_method("apply_player_slow_to"):
					gm.call("apply_player_slow_to", collider, 3.0)
				print("[KB][QUELLE] art=kontakt ziel=self hit=true id=%d dist=90" % get_instance_id())
			else:
				print("[KB][QUELLE] art=kontakt ziel=self hit=false (kein Rueckstoss) id=%d" % get_instance_id())
			damage_cooldown = 1.0
			if kamikaze:
				die()
			break
	# v1.94 (Couch): Kontaktschaden auch bei ANNAEHERUNG. Im MP haelt das Spieler-
	# Ausweichen die Monster auf ~36 px -> kein body_entered -> sonst kein Treffer.
	if NetManager.mp_modus and damage_cooldown <= 0:
		var _mind := 1.0e9
		var _ziel: Node = null
		for _p in get_tree().get_nodes_in_group("player"):
			if _p == null or not is_instance_valid(_p):
				continue
			if _p.get("health") == null or int(_p.get("health")) <= 0 or bool(_p.get("downed")):
				continue
			var _d: float = global_position.distance_to((_p as Node2D).global_position)
			if _d < _mind:
				_mind = _d
				_ziel = _p
		if _ziel != null and _mind < 46.0:
			var dmg2 := damage_amount
			if gm != null and gm.has_method("get_monster_damage_mult"):
				dmg2 = int(round(float(damage_amount) * float(gm.call("get_monster_damage_mult"))))
			_ziel.call("take_damage", maxi(1, int(round(float(dmg2) * dmg_mult))))
			damage_cooldown = 1.0
			if kamikaze:
				die()
func _boss_pattern(delta: float, direction: Vector2, dist: float, spd_mult: float) -> void: _mpat_p()._boss_pattern(delta, direction, dist, spd_mult)

func _biome_boss(delta: float, direction: Vector2, dist: float, spd_mult: float) -> void: _mpat_p()._biome_boss(delta, direction, dist, spd_mult)

func _enter_boss_state(s: int) -> void: _mpat_p()._enter_boss_state(s)


func _burrow_near() -> void:
	var alt: Vector2 = global_position
	_mpat_p()._burrow_near()
	_respawn_mark("graben")
	print("[ENEMY][RESPAWN] art=graben id=%d typ=%d pos_alt=(%.1f,%.1f) pos_neu=(%.1f,%.1f) delta=%.1fpx" % [
		get_instance_id(), int(type), alt.x, alt.y, global_position.x, global_position.y,
		alt.distance_to(global_position)])

func _ensure_warn() -> void: _mpat_p()._ensure_warn()

var last_hit_slot: int = 0       # Runde 33: Slot des letzten Treffers

func take_damage(amount: int, owner_slot: int = 0, hit_local: Vector2 = Vector2.INF) -> void:
	if bal_invuln_until_ms > 0 and Time.get_ticks_msec() < bal_invuln_until_ms:
		return     # Phasenwechsel: 1 s unverwundbar
	if owner_slot > 0:
		last_hit_slot = owner_slot
	if armor > 0.0:
		amount = maxi(1, int(round(float(amount) * (1.0 - armor))))
	# v1.56: ausgeteilten Schaden an den Game-Manager melden (Bot-Messung)
	if gm != null and gm.has_method("_bal_dmg"):
		gm.call("_bal_dmg", amount)
	# v1.41 (M2): SCHILDTRÄGER blockt 70 % aus dem Frontwinkel
	if front_block > 0.0 and hit_local != Vector2.INF and hit_local.length() > 0.5:
		var fdir: Vector2 = facing_direction
		if fdir.length() < 0.1:
			fdir = Vector2(-1.0 if sprite.flip_h else 1.0, 0.0)
		# hit_local zeigt vom Monster zum Einschlagpunkt; das Geschoss fliegt
		# also in Richtung -hit_local. Ein Treffer VON VORN kommt entgegen der
		# Blickrichtung -> Skalarprodukt <= -cos(Winkel).
		var schuss_dir: Vector2 = (-hit_local).normalized()
		var cosw: float = cos(deg_to_rad(front_winkel))
		if fdir.normalized().dot(schuss_dir) <= -cosw:
			var vorher: int = amount
			amount = maxi(1, int(round(float(amount) * (1.0 - front_block))))
			shield_hits += 1
			print("[MON][SCHILD] blockiert=%.0f%% winkel=%.0f schaden=%d->%d treffer=%d" % [
				front_block * 100.0, front_winkel, vorher, amount, shield_hits])
	# Runde 49: Weak-Point-Multiplikator - ein Treffer auf Schild oder
	# Kern richtet den SCHADEN.
	if not weak_points.is_empty() and hit_local != Vector2.INF:
		var wp: Dictionary = _weak_point_at(hit_local)
		if not wp.is_empty():
			amount = int(round(float(amount) * float(wp.get("mult", 2.5))))
			hit_flash = 0.18
			# Visuelles Feedback: der Boss blitzt kurz auf
			sprite.modulate = Color(1.9, 1.7, 1.5)
	current_health -= amount
	_mph_p()._check_phase2()
	if is_boss():
		emit_signal("boss_hp", current_health, max_health)
	if current_health <= 0:
		die()


func _check_phase2() -> void: _mph_p()._check_phase2()


func _split_children() -> void:
	# v1.41 (M1): Kinder erben Typ + 40 % HP, aber KEINEN weiteren Split
	var hp_kind: int = maxi(1, int(round(float(max_health) * split_hp)))
	for i in range(split_count):
		var off: Vector2 = Vector2(-30.0 + 60.0 * float(i), 0.0)
		var kind = gm.call("spawn_monster_at", global_position + off, split_into)
		if kind == null:
			continue
		kind.set("split_into", -1)
		kind.set("split_count", 0)
		kind.set("max_health", hp_kind)
		kind.set("current_health", hp_kind)
		kind.set("start_hp", hp_kind)
		# v1.72 (A2): Kinder sind legitime Spruenge (Respawn), nicht Teleports
		kind.call("_respawn_mark", "teilung")
		print("[MON][TEILUNG] typ=%d kinder=%d kind=%d hp=%d" % [
			type, split_count, split_into, hp_kind])
	print("[ENEMY][RESPAWN] art=teilung id=%d kinder=%d hp=%d" % [get_instance_id(), split_count, hp_kind])


func die() -> void:
	_spawn_xp_popup()
	if is_boss():
		SoundManager.play("boss")
	else:
		SoundManager.play("kill")
	# SPLITTER: teilt sich in 2 Minis
	if type == MonsterType.PINK and gm != null:
		gm.call("spawn_splitter_children", global_position)
	# v1.41 (M1): SPORENBRUT teilt sich in 2 Sporen (nur eine Stufe, keine Rekursion)
	if split_into >= 0 and split_count > 0 and gm != null:
		_split_children()
	# Runde 39: Position mitgeben (Kraftfeld-Bonus)
	emit_signal("monster_killed", points_worth, last_hit_slot, global_position)
	queue_free()

func _spawn_xp_popup() -> void:
	if get_parent() == null:
		return
	var lbl := Label.new()
	lbl.text = "+%d XP" % points_worth
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	lbl.z_index = 30
	get_parent().add_child(lbl)
	lbl.global_position = global_position + Vector2(-24, -46)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "global_position", lbl.global_position + Vector2(0, -50), 0.9).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.9)
	tw.chain().tween_callback(lbl.queue_free)


var _mstats: MonsterStats = null

func _mstats_p() -> MonsterStats:
	if _mstats == null:
		_mstats = MonsterStats.new()
		_mstats.host = self
	return _mstats


var _mpat: MonsterPatterns = null

func _mpat_p() -> MonsterPatterns:
	if _mpat == null:
		_mpat = MonsterPatterns.new()
		_mpat.host = self
	return _mpat


var _mph: MonsterPhases = null

func _mph_p() -> MonsterPhases:
	if _mph == null:
		_mph = MonsterPhases.new()
		_mph.host = self
	return _mph


# A6: Herold-Buff bleibt Methoden-API am Monster (Fremdaufruf per call()).
func apply_aura_buff(faktor: float) -> void: _mph_p().apply_aura_buff(faktor)


# ============================================================================
# v1.74 (E2): sichtbarer Frost-Zustand. Der Tempo-Faktor allein (0,35) war im
# Spiel nicht zu erkennen. Der Rand ist ein zweites Sprite mit derselben
# Textur, weiss eingefaerbt, 8 % groesser und hinter dem Koerper - billig
# (1 Draw-Call je eingefrorenem Gegner) und verschwindet mit dem Frost.
# ============================================================================
var _frost_faktor: float = 1.0


var _frost_an: bool = false
var _frost_rand: Sprite2D = null

