# UIManager.gd - Verwaltet HUD, StartScreen und DeathScreen inkl. Touch-Controls
extends Node
const SKON = preload("res://scripts/core/script_konstanten.gd")  # v1.88 (A3): Konstanten ueber die Script-Kette lesen

signal revive_hold_changed(held: bool)

const LootTable = preload("res://scripts/systems/loot_table.gd")

signal upgrade_chosen(id: String)
signal upgrade_toast_tapped

var game_manager: Node = null
var player: Node = null
var player2: Node = null

# UI-Elemente
var hud: Control = null
var start_screen: Control = null
var death_screen: Control = null
var heart_labels: Array[TextureRect] = []
var heart_labels2: Array[TextureRect] = []
var score_label: Label = null
var combo_label: Label = null
var health_bar = null
var health_bar2 = null
var lvl_label: Label = null
var xp_bar: ProgressBar = null
var boss_bar: ProgressBar = null
var boss_name_label: Label = null
var season_hud_label: Label = null
# Runde 136 (K): Sprache
var lang_buttons: Array = []
var _loc_throttle: float = 0.0
var _loc_total: int = 0
var _loc_inited: bool = false
var upgrade_overlay: Control = null
var upgrade_toast: Control = null
var shop_back_top: Button = null
var shop_back_bottom: Button = null

# Touch-Steuerung
var move_stick = null
var move_stick2 = null
var touch_layer = null
var shoot_btn = null
var shoot_btn2 = null

var duo_on: bool = false

# LAN-Partner-Anzeige (blass, oben rechts)
var partner_box: VBoxContainer = null
var partner_tag: Label = null
var partner_hearts_row: HBoxContainer = null
var partner_hearts: Array[TextureRect] = []
var partner_weapon_icon: TextureRect = null
var partner_weapon_label: Label = null

# Waffen-HUD (G2) + Buff-Anzeige
var weapon_hud: VBoxContainer = null
var weapon_row: GridContainer = null
var weapon_buttons: Array = []
# Runde 49: Reload-Indikator
var reload_row: HBoxContainer = null
var reload_bar: ProgressBar = null
var reload_label: Label = null
# Runde 49: Waffen-Stat-Seite
var stats_page: Control = null
# v1.63 (B1): eigene Level-Seite mit Meilensteinen und Erfolgen
var level_page: Control = null
# v1.72 (A3): Bestenliste
var lb_page: Control = null
var _lbp: LbPage = null
var _lvlp: LevelPage = null
var stat_cards: Array = []
var buff_label: Label = null
var banner_label: Label = null
var fps_label: Label = null
var debug_fps: bool = false
var _fps_timer: float = 0.0

# LAN-Auswahlfenster
var lan_panel: ColorRect = null
var lan_status: Label = null
var lan_list: VBoxContainer = null
var lan_ip_edit: LineEdit = null
var lan_refresh_t: float = 0.0

var mode_btn = null
var diff_btn: Button = null      # v1.40: Schwierigkeitsgrad im Menue
var levelup_btn: Button = null   # v1.71 (D5): pendent Level-Ups abholen
var char_page: Control = null
var settings_page: Control = null
# v1.42 (P1): Aufrufer der Einstellungen merken - "menu" | "pause" | "run"
var settings_origin: String = "menu"
var char_preview: TextureRect = null
# v1.81 (A2): letzter geloggter Vorschau-Zustand (verhindert Log-Spam)
var _vorschau_log_key: String = ""
# v1.78 (A): Verbrauchsgüter-Automat (Mars-Ort). Zustand liegt hier, weil das
# Overlay-Skript (overlays/mobile_shop.gd) ueber `host` auf die Fassade zugreift.
var mobile_shop_overlay: Control = null
var mobile_shop_open: bool = false
var char_name_chip: Label = null
# v1.46 (H1): Eingabefeld fuer den Charakternamen
var char_name_edit: LineEdit = null
var char_unlock_label: Label = null
# Runde 136 (D): neues Charakterfenster
var char_fields: Dictionary = {}
var char_choice_overlay: Control = null
var char_last_field: String = ""
var char_count_label: Label = null
var char_value_label: Label = null
var char_gold_chip: Control = null
var quality_btn = null
var fps_btn = null
var sound_btn = null
var sfx_btn = null
# v1.42 (P4.1): Musiklautstaerke-Regler in den Einstellungen
var music_slider = null
var music_slider_label = null
# v1.43 (S3.2): -/+ Knoepfe neben dem Regler
var music_minus_btn = null
var music_plus_btn = null
# v1.42 (P10.4): Schalter fuer den Biom-Uebergang
var biom_flash_btn = null
var fx_btn = null            # v1.63 (I5): Bildschirm-Effekte AN/AUS
var quality_info_label: Label = null
var quality_buttons: Array = []
var main_hero_img: TextureRect = null
var main_name_chip: Label = null
var name_edit = null
var color_buttons: Array = []
var skin_buttons: Array = []          # Runde 43: Skin-Kacheln im Charakter-Fenster
var confirm_page: Control = null      # Runde 43: Run-Uebersicht
var load_time: float = 0.0            # Runde 45: Ladebildschirm
var load_next: float = 0.0
const LOAD_MIN_TIME: float = 3.2
const LOAD_FADE: float = 0.25        # v1.45 (L4): ein Ausblenden fuer Boot und Run
# v1.42 (P14): Name + Ein-Satz-Beschreibung je Modus (Ladebildschirm)
const LOAD_MODE_INFO := {
	"runden": { "name": "RUNDEN-MODUS", "desc": "Wellen laufen in Gruppen ein, nach jeder Runde gibt es den Shop - regelmaessig ein Boss." },
	"endlos": { "name": "ENDLOS-MODUS", "desc": "Ein Run ohne Ende: Level-Up-Karten, Bosse alle 120 Sekunden, mehr Monster mit der Zeit." },
	"coop": { "name": "COOP (LAN)", "desc": "Zwei Spieler in einer Welt: einer hostet, der andere steigt ein und hilft mit." },
}
# v1.71 (E2): Ein-Tipp je Modus - steht beim Run-Load in der Sprechblase
# v1.85 (L1): Wellen-Modus entfernt, Eintrag geloescht.
const LOAD_TIPPS := {
	"runden": "TIPP: In der Runden-Pause kaufst du Upgrades - Gold fuer den Shop ansparen lohnt sich.",
	"endlos": "TIPP: Karten waehlen, die zusammenpassen - Schild und Herzen frueh, Tempo spaeter.",
}
# v1.71 (E1): drei Designs fuer Boot- und Run-Ladescreen. Gleiche Widgets,
# verschiedene Stilparameter - der Zufall waehlt je Anzeige.
const LOAD_DESIGN_INFO := [
	{ "name": "panel", "bg": Color(0.04, 0.04, 0.09), "titel": Color(1.0, 0.86, 0.12),
		"panel": Color(0.45, 0.72, 0.98), "bubble": Color(0.06, 0.05, 0.10),
		"burst": Color(1.0, 0.94, 0.66, 0.55), "burst_an": true, "bar": Color(0.98, 0.80, 0.20) },
	{ "name": "nacht", "bg": Color(0.05, 0.02, 0.10), "titel": Color(0.45, 0.85, 1.00),
		"panel": Color(0.62, 0.42, 0.95), "bubble": Color(0.16, 0.10, 0.28),
		"burst": Color(0.35, 0.22, 0.60, 0.60), "burst_an": true, "bar": Color(0.55, 0.48, 0.95) },
	{ "name": "tisch", "bg": Color(0.09, 0.055, 0.04), "titel": Color(1.0, 0.55, 0.28),
		"panel": Color(0.92, 0.62, 0.30), "bubble": Color(0.22, 0.12, 0.06),
		"burst": Color(0.95, 0.60, 0.30, 0.45), "burst_an": true, "bar": Color(0.95, 0.62, 0.22) },
]
var confirm_box: VBoxContainer = null
var hat_buttons: Array = []
var shop_coin_label: Label = null
var shop_wave_label: Label = null
var shop_hint: Label = null
var shop_continue_row: HBoxContainer = null
var partner_list: VBoxContainer = null
var coin_panel: PanelContainer = null
var coin_icon: TextureRect = null
var coin_label: Label = null
var switch_label: Label = null
var switch_bar: ProgressBar = null
var _gold_tween: Tween = null
var partner_slots: Dictionary = {}
var partner_rows: Dictionary = {}
var lobby_panel: Control = null
var lobby_title: Label = null
var lobby_info: Label = null
var lobby_rows_box: VBoxContainer = null
var lobby_ready_btn = null
var lobby_start_btn = null
var lobby_host: bool = false
var lobby_my_ready: bool = false
var lan_count_btns: Array = []
var main_score_chip: PanelContainer = null
var main_gold_chip: PanelContainer = null
# v1.62 (C7): Spieler-Level + XP-Balken auf der Startseite
var level_chip: PanelContainer = null
var level_bar: ProgressBar = null
var shop_page: Control = null
var info_page: Control = null
var info_origin: String = "settings"
var shop_gold_chip: PanelContainer = null
var chest_cards: Array = []
var start_box: VBoxContainer = null     # Runde 40: Inhalts-Box der Startseite
var chest_overlay: Control = null
var chest_result_icon: TextureRect = null
var chest_result_label: Label = null
var chest_item_box: VBoxContainer = null
var chest_item_rows: Array = []
var chest_confirm_btn: Button = null
var chest_ok_btn: Button = null
var chest_confirm_hint: Label = null
var chest_pending_tier: String = ""
var chest_box_icon: TextureRect = null
var maps_page: Control = null
var maps_gold_chip: PanelContainer = null
var maps_cards: Array = []
var maps_active_label: Label = null
var lan_player_count: int = 2
var wave_label: Label = null
var shop_panel: Control = null
var shop_list: GridContainer = null
var shop_scroll: ScrollContainer = null
# v1.56c (Bug 3): erst ab dieser Fingerbewegung ist es ein SCROLL-Zug,
# darunter ein Tipp (Knopf muss ihn bekommen).
const TIPP_SCHWELLE := 14.0
var _drag_gesamt: float = 0.0
var _drag_seite: String = ""
var _drag_von: int = 0
var _drag_nach: int = 0
var _drag_last_y: float = -99999.0
var _drag_px: float = 0.0
var _weapon_hud_sig: String = ""
var target_arrow: TextureRect = null
var collection_page: Control = null
# v1.44 (C): Aufgaben-Seite
var challenge_page: Control = null
var wave_shop: Control = null        # v1.40: Shop des RUNDEN-Modus
var wave_shop_btn: Button = null     # HUD-Icon "Shop"
var wave_next_btn: Button = null     # HUD-Icon "naechste Welle"
var wave_preview: Label = null       # Vorschau der folgenden Runde
var wave_icon_box: Control = null
var ping_btn: Button = null
var shop_title: Label = null

const SHOP_ICONS := {
	"heal": "heart_full",
	"shield": "icon_shield",
	"weapon": "weapon_shotgun",
	"maxhp": "rarity_epic",
	"speed": "powerup_rapid",
	"damage": "projectile"
}
const UPGRADE_ICONS := {
	"power": "upg_power",
	"turbo": "upg_turbo",
	"speed": "upg_speed",
	"vitality": "upg_vitality",
	"guardian": "upg_guardian",
	"vampire": "upg_vampire"
}
const UPGRADE_COLORS := {
	"power": Color(0.85, 0.36, 0.26),
	"turbo": Color(0.28, 0.58, 0.92),
	"speed": Color(0.26, 0.78, 0.52),
	"vitality": Color(0.92, 0.34, 0.52),
	"guardian": Color(0.32, 0.68, 0.96),
	"vampire": Color(0.66, 0.30, 0.88)
}

func _ready():
	# v1.43 (S6.2): Das UI wird NICHT mehr hier gebaut - der Start wuerde sonst
	# sofort alle Starttexturen anfordern und die Haeppchen wieder zu einem
	# Block machen. GameManager ruft nach dem Chunk-Boot build_ui() auf.
	process_mode = Node.PROCESS_MODE_ALWAYS   # Pausen-Menue muss auch pausiert klickbar sein
	print("[UI][BOOT] bereit (Aufbau folgt nach dem Chunk-Boot)")

func build_ui() -> void:
	var t0: int = Time.get_ticks_msec()
	_create_hud()
	print("[UI][BOOT] hud ms=%d" % (Time.get_ticks_msec() - t0))
	_create_start_screen()
	print("[UI][BOOT] start ms=%d" % (Time.get_ticks_msec() - t0))
	_create_death_screen()
	print("[UI][BOOT] tod ms=%d" % (Time.get_ticks_msec() - t0))
	show_start_screen()
	print("[UI][BOOT] show_start ms=%d" % (Time.get_ticks_msec() - t0))
	# Runde 45: Ladebildschirm einblenden (Helden + Sprueche)
	_build_load_screen()
	print("[UI][BOOT] load ms=%d" % (Time.get_ticks_msec() - t0))
	if load_screen != null:
		load_screen.visible = true
		load_screen.modulate.a = 1.0
		load_time = 0.0
		load_next = 0.35
	NetManager.hosts_changed.connect(_refresh_lan_list)
	NetManager.conn_failed.connect(_on_lan_failed)
	NetManager.run_start_signal.connect(_on_lan_run_started)
	NetManager.partner_left.connect(_on_lan_partner_left)
	print("[UI][BOOT] Oberflaeche gebaut")

func register_references(gm: Node, p: Node) -> void:
	game_manager = gm
	player = p

# v1.83 (Couch): Bildschirm-Modus. Es gibt keinen lokalen Spieler, also werden
# Lebensleiste + Waffenkasten ausgeblendet; Punktestand, Combo, Jahreszeit und
# die Boss-Leiste bleiben (die gehoeren zur Welt, nicht zum Spieler).
var _bildschirm_modus: bool = false

func set_bildschirm_modus(on: bool) -> void:
	_bildschirm_modus = on
	if hud == null or not is_instance_valid(hud):
		print("[COUCH][HUD] bildschirm=%s hud=fehlt" % str(on))
		return
	var links := hud.get_node_or_null("LeftPanel")
	var rechts := hud.get_node_or_null("RightPanel")
	if links != null:
		(links as CanvasItem).visible = not on
	if rechts != null:
		(rechts as CanvasItem).visible = not on
	# v1.85 (Couch): Der Bildschirm hat keinen Spieler - also auch keine
	# Touch-Steuerung. Vorher blieben Joystick und Feuerknopf stehen.
	if touch_layer != null and is_instance_valid(touch_layer):
		touch_layer.visible = not on
	print("[COUCH][HUD] bildschirm=%s links_sichtbar=%s rechts_sichtbar=%s touch_sichtbar=%s" % [
		str(on),
		str(links != null and (links as CanvasItem).visible),
		str(rechts != null and (rechts as CanvasItem).visible),
		str(touch_layer != null and is_instance_valid(touch_layer) and touch_layer.visible)])

func register_references2(p: Node) -> void:
	player2 = p

# --- v1.83 (Couch): Rollen-Screen ------------------------------------------
var role_screen: CanvasLayer = null

func show_role_screen() -> void:
	if role_screen != null and is_instance_valid(role_screen):
		role_screen.visible = true
		return
	var rs = load("res://scripts/ui/rolescreen.gd").new()
	role_screen = rs
	add_child(rs)
	rs.connect("gewaehlt", Callable(self, "_on_role_gewaehlt"))
	if start_screen != null and is_instance_valid(start_screen):
		start_screen.hide()
	print("[COUCH][ROLLE] screen=sichtbar")

func _on_role_gewaehlt(bildschirm: bool) -> void:
	if role_screen != null and is_instance_valid(role_screen):
		role_screen.queue_free()
	role_screen = null
	game_manager.call("set_role", bildschirm)
	if bildschirm:
		# Der Bildschirm ist Host und wartet auf Controller.
		# v1.89: Neuer Kern bindet ENET_PORT selbst -> alten NetManager NICHT
		# zusaetzlich starten (sonst ist der Port belegt und der Kern kann
		# nicht binden -> Handy verbindet ins Leere).
		if bool(game_manager.call("_kern_aktiv")):
			game_manager.call("start_lan_host", 2)
			print("[COUCH][START] rolle=bildschirm kern=true host=start_lan_host warte_auf_controller=true")
		else:
			var r: String = str(NetManager.host_game(2))
			show_lobby(true, 1)
			print("[COUCH][START] rolle=bildschirm host=true host_game=%s warte_auf_controller=true" % r)
	else:
		show_start_screen()
		print("[COUCH][START] rolle=spieler menue=true")

func set_duo(on: bool) -> void:
	duo_on = on
	if move_stick2:
		move_stick2.visible = on
	if shoot_btn2:
		shoot_btn2.visible = on
	if health_bar2:
		health_bar2.visible = on
	var p2tag = hud.get_node_or_null("P2Tag")
	if p2tag:
		p2tag.visible = on
	# Layout: Solo = Joystick links + Schuss-Button rechts unten.
	#        Duo  = beide Paare an ihrer Seite (P1 links, P2 rechts).
	if move_stick:
		move_stick.position = Vector2(96, 566)
		move_stick.force_reset()
	if move_stick2:
		move_stick2.position = Vector2(1384, 566)
		move_stick2.force_reset()
	if shoot_btn:
		# v1.48 (C3): Textur ist 256 px -> 0.9 bzw. 0.8 ergibt die alte Groesse.
		if on:
			shoot_btn.position = Vector2(1290, 880)
			shoot_btn.scale = Vector2(0.8, 0.8)
		else:
			shoot_btn.position = Vector2(1580, 790)
			shoot_btn.scale = Vector2(0.9, 0.9)

func _hud_panel_sb(alpha: float = 0.55, radius: int = 16) -> StyleBoxFlat: return UiStyle._hud_panel_sb(alpha, radius)

# Runde 61: Einheitlicher Comic-Stil wie auf der Startseite (dunkles Papier,
# dicke gelbe Kante, harter Versatzschatten). Wird fuer HUD, Pause und
# Uebersichten benutzt, damit alles aus einem Guss wirkt.
const COMIC_YELLOW := Color(0.99, 0.80, 0.22)
const COMIC_PAPER := Color(0.09, 0.12, 0.21)

func _hud_comic_sb(alpha: float = 0.94, accent: Color = COMIC_YELLOW, radius: int = 14, pad: int = 16) -> StyleBoxFlat: return UiStyle._hud_comic_sb(alpha, accent, radius, pad)

func _create_hud(): return _hud_p()._create_hud()

func _create_touch_controls(): return _hud_p()._create_touch_controls()

func _on_move_stick(dir: Vector2) -> void: _touch_p()._on_move_stick(dir)

func _on_move_stick2(dir: Vector2) -> void: _touch_p()._on_move_stick2(dir)

func _on_shoot_down() -> void: _touch_p()._on_shoot_down()

func _on_shoot_up() -> void: _touch_p()._on_shoot_up()

func _on_shoot_down2() -> void: _touch_p()._on_shoot_down2()

func _on_shoot_up2() -> void: _touch_p()._on_shoot_up2()

# ============================================================
# LAN-AUSWAHLFENSTER (Host / Beitreten)
# ============================================================
func _open_lan_panel() -> void: _lan_p()._open_lan_panel()

func _build_lan_panel() -> void: _lan_p()._build_lan_panel()

func _process(delta: float) -> void:
	if not _loc_inited and game_manager != null:
		_loc_inited = true
		Loc.set_lang(str(game_manager.get("lang")))
		print("[LOC][INIT] gespeicherte sprache=%s" % Loc.lang)
	# Runde 136 (K): bei ENGLISCH die Oberflaeche laufend uebersetzen.
	# Neue Seiten entstehen dynamisch - so wird jede ohne Einzelaufruf erfasst.
	if Loc.lang == "en":
		_loc_throttle += delta
		if _loc_throttle >= 0.35:
			_loc_throttle = 0.0
			var lst: Dictionary = Loc.apply_tree(self)
			if int(lst["done"]) > 0:
				_loc_total += int(lst["done"])
				print("[LOC][APPLY] uebersetzt=+%d (gesamt %d)" % [int(lst["done"]), _loc_total])
	# Runde 51: Verbindungsabbruch -> Countdown, dann Startseite
	if disconnect_left > 0.0:
		disconnect_left -= delta
		if disconnect_count != null:
			disconnect_count.text = "Rueckkehr zur Startseite in %d s" % maxi(0, int(ceil(disconnect_left)))
		if disconnect_left <= 0.0:
			_on_disconnect_back()
		return
	# Runde 45: Ladebildschirm-Logik
	_update_load_screen(delta)
	# Hostliste regelmaessig aktualisieren, solange das Fenster offen ist
	if lan_panel != null and lan_panel.visible:
		lan_refresh_t += delta
		if lan_refresh_t >= 0.7:
			lan_refresh_t = 0.0
			_refresh_lan_list()
	# FPS-/Debug-Anzeige
	if fps_label != null and fps_label.visible:
		_fps_timer += delta
		if _fps_timer >= 0.25:
			_fps_timer = 0.0
			var qname = "-"
			var q = 2
			if game_manager and game_manager.has_method("get_quality"):
				q = game_manager.get_quality()
				qname = str(game_manager.QUALITY_NAMES[q])
			var fx = "aus"
			if game_manager:
				var fxnode = game_manager.get_node_or_null("PostFX")
				if fxnode and fxnode.visible:
					fx = "an"
			fps_label.text = "FPS %d | Draw %d | Obj %d | Proz %.1fms | Phys %.1fms | Monster %d | Grafik %s | Shader %s" % [
				Engine.get_frames_per_second(),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
				Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
				get_tree().get_nodes_in_group("monsters").size(),
				qname, fx]

func _refresh_lan_list() -> void: _lan_p()._refresh_lan_list()

func _on_lan_host_pressed() -> void: _lan_p()._on_lan_host_pressed()

func _on_lan_count_pressed(n: int) -> void: _lan_p()._on_lan_count_pressed(n)

func _refresh_lan_count_ui() -> void: _lan_p()._refresh_lan_count_ui()

func _on_lan_scan_pressed() -> void: _lan_p()._on_lan_scan_pressed()

func _on_lan_join_manual(ip: String = "") -> void: _lan_p()._on_lan_join_manual(ip)

func _on_lan_back_pressed() -> void: _lan_p()._on_lan_back_pressed()

func _on_lan_failed(why: String) -> void: _lan_p()._on_lan_failed(why)

func _on_lan_run_started() -> void: _lan_p()._on_lan_run_started()

func _on_lan_partner_left() -> void: _lan_p()._on_lan_partner_left()

func _on_play_pressed2() -> void:
	pass

# ---------------- Partner-Anzeige (blasser Ton) ----------------
func update_partner(hp: int, mx: int, weapon_name: String, shield: int = 0, pname: String = "") -> void: _hud_p().update_partner(hp, mx, weapon_name, shield, pname)

func clear_partner() -> void: _hud_p().clear_partner()

# ============================================================
# WAFFEN-ANZEIGE (G2) — oben rechts, antippbar
# ============================================================
var util_buttons: Dictionary = {}

func _on_util_pressed(kind: String) -> void:
	if player == null or not is_instance_valid(player):
		return
	if kind == "potion":
		player.call("use_potion")
	else:
		player.call("use_bomb")
	if player.has_method("weapon_count"):
		refresh_utility_hud(player.utilities, player.call("get_weapon_key"))

func refresh_utility_hud(utils: Dictionary = {}, weapon_key: String = "") -> void: _hud_p().refresh_utility_hud(utils, weapon_key)

func update_reload_indicator(progress: float, text: String) -> void: _hud_p().update_reload_indicator(progress, text)

func refresh_weapon_hud(owned: Array, current_key: String) -> void: _hud_p().refresh_weapon_hud(owned, current_key)

func _rarry_placeholder() -> void:
	pass

func _rarity_col_of(r: String) -> Color:
	match r:
		"rare":
			return Color(0.35, 0.65, 0.95)
		"epic":
			return Color(0.72, 0.45, 0.95)
		"legendary":
			return Color(0.99, 0.72, 0.20)
	return Color(0.72, 0.74, 0.78)

func _rarity_label_de(r: String) -> String:
	match r:
		"rare":
			return "SELTEN"
		"epic":
			return "EPISCH"
		"legendary":
			return "LEGENDÄR"
	return "GEWÖHNLICH"

func _on_weapon_button(key: String) -> void: _hud_p()._on_weapon_button(key)

# ============================================================
# BUFF-ANZEIGE (Frost / Schnellfeuer)
# ============================================================
func update_switch_hint(txt: String, cur: int = -1, need: int = -1) -> void: _hud_p().update_switch_hint(txt, cur, need)

func update_buffs(rapid: float, freeze: float, gold: float = 0.0) -> void: _hud_p().update_buffs(rapid, freeze, gold)

# ============================================================
# BANNER (Biom-Wechsel / Boss besiegt)
# ============================================================
func show_banner(text: String, color: Color = Color(1, 1, 1)) -> void: _hud_p().show_banner(text, color)

# ---------------------------------------------------------------
# v1.63 (Block I): Runden-Banner und Bildschirm-Effekte
# ---------------------------------------------------------------
var round_banner: Label = null
var fx_vignette: ColorRect = null

func show_round_banner(nr: int, dauer: float = 0.5, letzte: bool = false) -> void: _hud_p().show_round_banner(nr, dauer, letzte)

func screen_fx(art: String, dauer: float = 0.25) -> void: _hud_p().screen_fx(art, dauer)

func _shop_font() -> Font: return UiStyle._shop_font()

func _shop_ls(size: int, col: Color, outline: int = 6) -> LabelSettings: return UiStyle._shop_ls(size, col, outline)

# ---------------------------------------------------------------
# Runde 82: Aufweck-Knopf mit 5-Sekunden-Leiste
# ---------------------------------------------------------------
var revive_panel: Control = null
var revive_bar: ProgressBar = null
var revive_hint: Label = null

func show_revive_prompt(on: bool) -> void:
	if revive_panel == null:
		_build_revive_prompt()
	if revive_panel != null:
		revive_panel.visible = on

func set_revive_progress(p: float) -> void:
	if revive_bar != null:
		revive_bar.value = clampf(p, 0.0, 1.0) * 100.0

func _build_revive_prompt() -> void:
	revive_panel = Control.new()
	revive_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	revive_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(revive_panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	box.offset_left = -260.0
	box.offset_right = 260.0
	box.offset_top = -210.0
	box.offset_bottom = -60.0
	box.alignment = BoxContainer.ALIGNMENT_END
	revive_panel.add_child(box)

	revive_hint = Label.new()
	revive_hint.text = "PARTNER LIEGT — HALTE ZUM AUFWECKEN"
	revive_hint.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	revive_hint.label_settings = _make_label_settings(24, Color(1.0, 0.85, 0.35), 6)
	box.add_child(revive_hint)

	revive_bar = ProgressBar.new()
	revive_bar.min_value = 0.0
	revive_bar.max_value = 100.0
	revive_bar.value = 0.0
	revive_bar.custom_minimum_size = Vector2(520, 34)
	revive_bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.11, 0.16, 0.95)
	bg.border_color = Color(0.05, 0.05, 0.08)
	bg.set_border_width_all(4)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.99, 0.80, 0.22)
	fill.set_corner_radius_all(3)
	revive_bar.add_theme_stylebox_override("background", bg)
	revive_bar.add_theme_stylebox_override("fill", fill)
	box.add_child(revive_bar)

	var btn := _make_pixel_button("AUFWECKEN", Color(0.20, 0.62, 0.42), 28)
	btn.custom_minimum_size = Vector2(520, 74)
	# Runde 87: EIN Klick startet den 5-Sekunden-Lauf. Halten war in der
	# Praxis nicht zu schaffen (Log: 4 Versuche, alle bei 2,1-2,3 s abgebrochen).
	btn.pressed.connect(func(): revive_hold_changed.emit(true))
	btn.text = "AUFWECKEN (5 s)"
	box.add_child(btn)
	revive_panel.visible = false
	print("[REVIVE][UI] Aufweck-Knopf erzeugt")

# ---------------------------------------------------------------
# Runde 84: Klarer Zuschauer-Bildschirm
# ---------------------------------------------------------------
var spec_overlay: Control = null

func show_spectator_overlay(on: bool, partner_name: String = "") -> void: _lan_p().show_spectator_overlay(on, partner_name)

func _make_label_settings(size: int, color: Color, outline: int) -> LabelSettings: return UiStyle._make_label_settings(size, color, outline)

func _make_stylebox(bg: Color) -> StyleBoxFlat: return UiStyle._make_stylebox(bg)

func _make_styled_button(text: String, bg: Color, font_size: int = 40) -> Button: return UiStyle._make_styled_button(text, bg, font_size)

# ============================================================
# Runde 40: COMIC-LOOK - Panels, Knöpfe, Chips, Zahnrad
# ============================================================

func _comic_panel_sb(fill: Color, border: Color = Color(0.06, 0.05, 0.10), bw: int = 7, pad: int = 14) -> StyleBoxFlat: return UiStyle._comic_panel_sb(fill, border, bw, pad)

func _comic_button_sb(fill: Color, pressed: bool = false) -> StyleBoxFlat: return UiStyle._comic_button_sb(fill, pressed)

func _make_comic_button(text: String, fill: Color, font_size: int = 40) -> Button: return UiStyle._make_comic_button(text, fill, font_size)

func _make_burst_texture(size: int = 512) -> ImageTexture: return UiStyle._make_burst_texture(size)

func ImageUtils_fill_polygon(img: Image, pts: PackedVector2Array, col: Color) -> void: UiStyle.ImageUtils_fill_polygon(img, pts, col)

func _make_halftone_texture(size: int = 64) -> ImageTexture: return UiStyle._make_halftone_texture(size)

# ============================================================
# Runde 43: PIXEL-ART-KACHELN (Punkt 7)
# Echte Pixel-Fase: die Ecken werden in 2-Stufen abgeschrägt, damit die
# Kachel "rund" wirkt, aber KEINE weichen Rundungen bekommt.
# ============================================================

func _make_pixel_panel_sb(fill: Color, border: Color = Color(0.06, 0.05, 0.10), bw: int = 4, pad: int = 8) -> StyleBoxFlat: return UiStyle._make_pixel_panel_sb(fill, border, bw, pad)

func _make_pixel_button(text: String, fill: Color, font_size: int = 40) -> Button: return UiStyle._make_pixel_button(text, fill, font_size)

# ---------------- Ladescreen (Runde 45) ----------------
var load_screen: Control = null
# v1.42 (P14): Modus-Vorschau im Ladebildschirm
var load_mode_icon: TextureRect = null
var load_mode_name: Label = null
var load_mode_desc: Label = null
var load_is_run: bool = false
var load_is_boot: bool = false    # v1.45 (L): App-Start benutzt dieselbe Flaeche
var load_shown_ms: int = 0
var load_actor: TextureRect = null
var load_quote: Label = null
var load_title: Label = null
var load_bar: ColorRect = null
# v1.45 (L-Nacharbeit): Rahmen + Kasten + Balken brauchen eigene Referenzen,
# sonst laesst sich die Mitte nicht messen und der leere Icon-Kasten nicht
# sauber ein-/ausschalten.
var load_icon_holder: Control = null
var load_panel: PanelContainer = null
var load_bubble: PanelContainer = null
var load_bar_bg: PanelContainer = null
var load_idx: int = 0
var load_tex: Array = []
# v1.71 (E1): Hintergrund + Burst als Referenz (Design wechselt sie je Anzeige)
var load_bg: ColorRect = null
var load_burst: TextureRect = null
var _load_design: int = 0

# v1.71 (E1): Farbe/Panel/Balken des aktuellen Ladescreens anpassen.
func _apply_load_design() -> void: _load_p()._apply_load_design()
# v1.43 (S6.2): nur die Varianten-Liste, Texturen entstehen beim Anzeigen
var load_specs: Array = []

# Runde 45: Sprueche fuer den Ladebildschirm
const LOAD_QUOTES := [
	"BEREIT FUER ACTION!",
	"LETZTER SCHUSS GEFAHR!",
	"DEINE WAFFEN SIND LADEN!",
	"MONSTER AUF DEM PLAN!",
	"DEIN HELD IST BEREIT!",
]

func _make_nav_tile(icon_key: String, text: String, fill: Color, cb: Callable) -> Control: return _start_p()._make_nav_tile(icon_key, text, fill, cb)

func _build_load_screen() -> void: _load_p()._build_load_screen()

# Holt die Figur an Position i - bei Bedarf jetzt erst zeichnen (gecacht).
func _load_tex_at(i: int) -> Texture2D: return _load_p()._load_tex_at(i)

func _next_load_actor() -> void: _load_p()._next_load_actor()

func _update_load_screen(delta: float) -> void: _load_p()._update_load_screen(delta)

# ============================================================
# v1.45 (L): EIN Ladebildschirm fuer App-Start und Run-Start
# ============================================================

var _boot_status: Label = null

func build_boot_screen() -> void: _load_p().build_boot_screen()

func _report_boot_layout(modus: String) -> void:
	# v1.45 (L-Nacharbeit): erst zwei Frames warten - vorher hat der Container
	# seine Groessen noch nicht verteilt (auf dem Geraet standen dort 0 px).
	await get_tree().process_frame
	await get_tree().process_frame
	var info: Dictionary = load_layout_probe()
	print("[BOOT][UI] panel_modus=%s icon=an leer=false balken=(%.0f,%.0f) in_flaeche=%s mitte_text=%.0f mitte_kasten=%.0f abweichung=%.1fpx desc_abweichung=%.1fpx" % [
		modus, float(info["balken"].x), float(info["balken"].y), str(bool(info["in_flaeche"])),
		float(info["text_mitte"]), float(info["kasten_mitte"]), float(info["abweichung"]),
		float(info["beschreibung_abweichung"])])

func _boot_mode_key() -> String: return _load_p()._boot_mode_key()

func boot_progress(frac: float, txt: String) -> void: _load_p().boot_progress(frac, txt)

func load_layout_probe() -> Dictionary: return _load_p().load_layout_probe()

func hide_boot_screen() -> void: _load_p().hide_boot_screen()

func show_load_for_run() -> void: _load_p().show_load_for_run()

func load_mode_key() -> String: return _load_p().load_mode_key()

func hide_load_after_run() -> void: await _load_p().hide_load_after_run()

func _mode_preview_texture(modus: String) -> Texture2D: return _load_p()._mode_preview_texture(modus)

func _tex_img_safe(t: Texture2D) -> Image: return _load_p()._tex_img_safe(t)

func _blit_scaled(dst: Image, src: Image, size: int, at: Rect2i) -> void: _load_p()._blit_scaled(dst, src, size, at)

func _hide_load_screen() -> void: _load_p()._hide_load_screen()

func _make_panel_sb(alpha: float = 0.92, radius: int = 26) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.14, alpha)
	sb.border_color = Color(0.42, 0.56, 0.72, 0.9)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 46.0
	sb.content_margin_right = 46.0
	sb.content_margin_top = 26.0
	sb.content_margin_bottom = 26.0
	return sb

func _make_chip_sb(bg: Color) -> StyleBoxFlat: return UiStyle._make_chip_sb(bg)

func _make_chip(text: String, bg: Color, size: int = 30) -> PanelContainer: return UiStyle._make_chip(text, bg, size)

# v1.44 (R1): Walzen-Look (Automaten-Panel, Banner, goldener Aktionsknopf)
func _slot_panel_sb(pad: int = 14, border: int = 3) -> StyleBoxFlat: return UiStyle._slot_panel_sb(pad, border)

func _slot_banner(text: String, font_size: int = 40) -> Control: return UiStyle._slot_banner(text, font_size)

func _slot_button(text: String, font_size: int = 28) -> Button: return UiStyle._slot_button(text, font_size)

func _make_page(title_text: String) -> Control:
	# Runde 45: zurueck zum einfachen Aufbau (wie vor der R44-Umbauten):
	# Dim + Panel + Box. Die Seite liegt im VOLLBILD, der Inhalt bekommt
	# Innenabstand. Kein Scroll, kein Scaling - das Layout verhaelt sich
	# wieder exakt wie vorher.
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_STOP
	start_screen.add_child(page)
	# Runde 103: Seite nach GANZ OBEN - sonst liegt sie unter dem Startbildschirm-
	# Overlay und Titel/Banner scheinen durch die Karten.
	start_screen.move_child(page, start_screen.get_child_count() - 1)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.05, 0.08, 1.0)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 0.0
	panel.offset_right = 0.0
	panel.offset_top = 0.0
	panel.offset_bottom = 0.0
	panel.add_theme_stylebox_override("panel", _comic_panel_sb(Color(0.05, 0.05, 0.10, 1.0), Color(0.98, 0.80, 0.20), 5, 30))
	page.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title := Label.new()
	title.name = "PageTitle"
	title.text = title_text
	# Runde 40: Comic-Titel mit dicker Kontur
	title.label_settings = _make_label_settings(52, Color(1.0, 0.85, 0.15), 11)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	page.set_meta("box", box)
	return page

func _page_box(page: Control) -> VBoxContainer:
	return page.get_meta("box")

var _start_mid_row: Control = null

func _create_start_screen(): _start_p()._create_start_screen()

func _gear_sichtbar(an: bool, grund: String = "") -> void: _start_p()._gear_sichtbar(an, grund)

func _fit_start_content() -> void: _start_p()._fit_start_content()

func _einflug_karten() -> void: _start_p()._einflug_karten()

func _build_confirm_page() -> void: _pause_p()._build_confirm_page()

func show_confirm_page() -> void: _pause_p().show_confirm_page()

func _create_char_page() -> void: _char_p()._create_char_page()

func _char_field(key: String, caption: String) -> Control: return _char_p()._char_field(key, caption)

func _on_char_field(key: String) -> void: _char_p()._on_char_field(key)

func _field_unlocked(key: String) -> Array: return _char_p()._field_unlocked(key)

func _field_total(key: String) -> int: return _char_p()._field_total(key)

func _field_icon(key: String, idx: int) -> Texture2D: return _char_p()._field_icon(key, idx)

func _rar_col(idx: int) -> Color: return _start_p()._rar_col(idx)

func _open_choice_overlay(key: String) -> void: _char_p()._open_choice_overlay(key)

func _close_choice_overlay() -> void: _char_p()._close_choice_overlay()

func _apply_choice(key: String, idx: int) -> void: _char_p()._apply_choice(key, idx)

func refresh_char_fields() -> void: _char_p().refresh_char_fields()

# ---------------- Einstellungs-Seite ----------------

# ============================================================
# PAUSEN-SCREEN (Runde 15, Tester-Feedback)
# ============================================================
var pause_overlay: Control = null
const DIFF_NAMES := ["LEICHT", "NORMAL", "SCHWER", "HARDCORE"]
const AIM_NAMES := ["AUS", "SCHWACH", "STARK"]
var settings_diff_buttons: Array = []
var settings_aim_buttons: Array = []
var diff_buttons: Array = []
var aim_buttons: Array = []

func is_modal_open() -> bool:
	# Runde 28: Shop + Upgrade-Fenster zaehlen als Modal (Spiel muss pausiert bleiben)
	if pause_overlay != null:
		return true
	if shop_panel != null and shop_panel.visible:
		return true
	if upgrade_overlay != null:
		return true
	return false

func _input(event: InputEvent) -> void:
	# Runde 30: Listen per Finger-Drag scrollen - global, weil Item-Buttons die
	# Drag-Events schlucken. v1.48 (B2): gilt fuer ALLE Seiten-Listen
	# (Sammlung, Shop) und protokolliert jeden Zug als Beleg.
	var ziel: Array = _scroll_ziel()
	if ziel.is_empty():
		_drag_reset()
		return
	var seite: String = str(ziel[0])
	var sc: ScrollContainer = ziel[1]
	# Mausrad scrollt die Liste (der Container selbst hoert nicht mehr zu)
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN or mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			sc.scroll_vertical += 120 if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -120
			return
	var pos_y: float = -99999.0
	if event is InputEventScreenDrag:
		pos_y = (event as InputEventScreenDrag).position.y
	elif event is InputEventMouseMotion and ((event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		pos_y = (event as InputEventMouseMotion).position.y
	if pos_y > -9999.0:
		# v1.48 (B2): Delta aus den POSITIONEN rechnen, nicht aus relative -
		# bei gestreckter UI sind die relativen Werte nicht in Canvas-Pixeln.
		#
		# v1.56c (Bug 3): ERST ab TIPP_SCHWELLE als Zug behandeln. Vorher wurde
		# JEDE Fingerbewegung geschluckt (`set_input_as_handled`) - ein Tipp auf
		# einen Knopf in einer Scroll-Liste verlor dadurch das Release, sobald
		# der Finger 8 px wanderte (auf dem Geraet normal). Messung: Zug 3 px =
		# Kiste oeffnet, Zug 8/14/25 px = Kiste oeffnet NICHT.
		var dy: float = 0.0
		if _drag_last_y > -9999.0:
			dy = pos_y - _drag_last_y
		_drag_last_y = pos_y
		_drag_gesamt += absf(dy)
		if _drag_gesamt < TIPP_SCHWELLE:
			return                       # noch ein Tipp - Knopf bekommt das Event
		if _drag_seite == "":
			_drag_seite = seite
			_drag_von = sc.scroll_vertical
			_drag_px = 0.0
		if absf(dy) > 0.0:
			sc.scroll_vertical -= int(dy * 1.6)
			_drag_px += absf(dy * 1.6)
			_drag_nach = sc.scroll_vertical
		get_viewport().set_input_as_handled()
		return
	var ende: bool = false
	if event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed:
		ende = true
	elif event is InputEventMouseButton and not (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		ende = true
	if ende and _drag_gesamt < TIPP_SCHWELLE:
		# Kurzer Tipp in einer Liste: durchlassen, damit der Knopf ihn bekommt.
		print("[SCROLL][TIPP] seite=%s px=%.0f schwelle=%.0f durchgelassen=true" % [
			seite, _drag_gesamt, TIPP_SCHWELLE])
		_drag_reset()
		return
	if ende and _drag_seite != "":
		print("[SCROLL][ZUG] seite=%s von=%d nach=%d px=%d" % [
			_drag_seite, _drag_von, _drag_nach, int(_drag_px)])
		if _drag_seite == "collection":
			var kurz: bool = _drag_px < 12.0
			print("[COLL][KLICK] skin=%d ausgeloest=false grund=readonly tipp_px=%d kurz=%s" % [
				-1, int(_drag_px), str(kurz)])
	_drag_reset()

func _drag_reset() -> void:
	_drag_gesamt = 0.0
	_drag_seite = ""
	_drag_von = 0
	_drag_nach = 0
	_drag_px = 0.0
	_drag_last_y = -99999.0

func _scroll_ziel() -> Array:
	# Erstes sichtbares Scroll-Ziel: Sammlung vor Shop.
	if collection_page != null and collection_page.visible:
		var cs = collection_page.find_child("CollectionScroll", true, false)
		if cs is ScrollContainer:
			return ["collection", cs]
	if shop_scroll != null:
		var aktiv: bool = (shop_panel != null and shop_panel.visible) \
			or (chest_page != null and chest_page.visible)
		if aktiv:
			return ["shop", shop_scroll]
	return []

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		# v1.42 (P1.6): ESC in den Einstellungen wirkt wie ZURUECK
		# v1.43 (S1.4): zusaetzlich die Aktion ui_cancel (Gamepad B / Android)
		if (event.keycode == KEY_ESCAPE or event.is_action_pressed("ui_cancel")) \
				and settings_page != null and settings_page.visible:
			print("[MENU][SETTINGS] esc=true")
			_close_settings_page()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			if game_manager != null and game_manager.has_method("toggle_pause"):
				game_manager.call("toggle_pause")
		elif event.keycode == KEY_A and game_manager != null and game_manager.current_state == 1:
			game_manager.call("cycle_game_mode")

func _notification(what: int) -> void:
	# v1.43 (S1.4): Android-Zurueck schliesst die Einstellungen.
	# Ohne das blieb die Seite bei Geraeten ohne ESC offen (Sackgasse).
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_back_button()

func _handle_back_button() -> void:
	# v1.43: Zurueck ist eine Navigation, kein Beenden (quit_on_go_back=false).
	if settings_page != null and settings_page.visible:
		print("[TAP] back_key einstellungen_geschlossen=true")
		_close_settings_page()
		get_viewport().set_input_as_handled()
		return
	if pause_overlay != null and is_instance_valid(pause_overlay) and pause_overlay.visible:
		print("[TAP] back_key pause_geschlossen=true")
		if game_manager != null:
			game_manager.paused = false
		get_tree().paused = false
		hide_pause()
		get_viewport().set_input_as_handled()
		return
	var offene: Array = []
	for seite in [char_page, shop_page, maps_page, collection_page, challenge_page, chest_page, confirm_page]:
		if seite != null and is_instance_valid(seite) and (seite as Control).visible:
			offene.append(seite)
	if not offene.is_empty():
		print("[TAP] back_key seiten_geschlossen=%d" % offene.size())
		_close_pages()
		get_viewport().set_input_as_handled()
		return
	if game_manager != null and int(game_manager.get("current_state")) == 2:
		print("[TAP] back_key pause_geoeffnet=true")
		show_pause()
		get_viewport().set_input_as_handled()
		return
	print("[TAP] back_key im_hauptmenue=true (ignoriert)")

func show_pause() -> void: _pause_p().show_pause()

func hide_pause() -> void: _pause_p().hide_pause()

func _on_difficulty_set(i: int) -> void: _pause_p()._on_difficulty_set(i)

func _on_aim_set(i: int) -> void: _pause_p()._on_aim_set(i)

func refresh_difficulty_ui() -> void: _pause_p().refresh_difficulty_ui()

func refresh_aim_ui() -> void: _pause_p().refresh_aim_ui()

# Reihen in der Einstellungsseite mitziehen (falls dort ebenfalls vorhanden)
func _sync_setting_rows() -> void: _pause_p()._sync_setting_rows()

func show_tip(text: String) -> void: _pause_p().show_tip(text)

func _on_lang_set(code: String) -> void: _set_p()._on_lang_set(code)

func refresh_lang_buttons() -> void: _set_p().refresh_lang_buttons()

func _create_settings_page() -> void: _set_p()._create_settings_page()

# ---------------- Navigation ----------------
func _open_char_page() -> void: _start_p()._open_char_page()

func _open_settings_page(origin: String = "") -> void: _pause_p()._open_settings_page(origin)

func _close_settings_page() -> void: _pause_p()._close_settings_page()

func _close_pages() -> void:
	if char_page:
		char_page.hide()
	if settings_page:
		settings_page.hide()
	if shop_page:
		shop_page.hide()
	if maps_page:
		maps_page.hide()
	if collection_page:
		collection_page.hide()
	# v1.44 (C8): Aufgaben-Seite mit schliessen
	if challenge_page:
		challenge_page.hide()
	# Runde 74: Kisten-Seite wurde nie geschlossen -> Zurueck tat nichts
	if chest_page:
		chest_page.hide()
	# v1.48 (D1): Info-Seite mit schliessen
	if info_page:
		info_page.hide()
	# v1.67 (Nutzer-Feedback "der Zurueck-Knopf geht nicht"): Level-Seite und
	# Waffen-Stats fehlten hier. Der Knopf FEUERTE, aber die Seite blieb danach
	# sichtbar - sie wurde nie geschlossen.
	if level_page:
		level_page.hide()
	if stats_page:
		stats_page.hide()
	# v1.72 (A3): Bestenliste mit schliessen (sonst bleibt sie ueber dem Menue)
	if lb_page:
		lb_page.hide()
	if start_screen:
		start_screen.show()
	# Runde 40: die Run-Uebersicht ist auch eine Seite - sonst liegt sie
	# beim Zurueck zur Startseite weiter ueber dem Menue
	if confirm_page:
		confirm_page.hide()
	refresh_profile_ui()
	# v1.80 (C): Zurueck auf der Startseite darf das Zahnrad wieder hin
	_gear_sichtbar(true, "seiten_zu")

func _on_quality_set(i: int) -> void: _set_p()._on_quality_set(i)

func _on_music_pressed() -> void: _set_p()._on_music_pressed()

func _on_sfx_pressed() -> void: _set_p()._on_sfx_pressed()

func refresh_settings_ui() -> void: _set_p().refresh_settings_ui()

func set_quality_label(name: String) -> void: _pause_p().set_quality_label(name)
func _create_death_screen(): return _death_p()._create_death_screen()

# Boss-Warnung (kurzer roter Blink-Banner)
func update_season_hud(cur_name: String, next_name: String, col: Color) -> void: _hud_p().update_season_hud(cur_name, next_name, col)

func set_boss_name(txt: String) -> void: _hud_p().set_boss_name(txt)

func hide_boss_bar() -> void: _hud_p().hide_boss_bar()

func show_boss_warning(n: int) -> void: _hud_p().show_boss_warning(n)

var _lazy_icon_tries: int = 0

func _refresh_lazy_icons() -> void:
	# Runde 47: Icons nachladen, falls die Seite vor der Erzeugung des
	# TextureManagers gebaut wurde. Funktioniert fuer TextureRect UND
	# fuer Buttons (Icon-Slot).
	if start_screen == null:
		return
	for c in start_screen.find_children("*", "TextureRect", true, false):
		if c.texture != null:
			continue
		var k: String = str(c.get_meta("icon_key", ""))
		if k == "":
			continue
		var t = TextureManager.get_texture(k)
		if t != null:
			c.texture = t
	for c in start_screen.find_children("*", "Button", true, false):
		if c.icon != null:
			continue
		var k2: String = str(c.get_meta("icon_key", ""))
		if k2 == "":
			continue
		var t2 = TextureManager.get_texture(k2)
		if t2 != null:
			c.icon = t2
			c.expand_icon = true

# ============================================================
# Runde 51: Verbindungsabbruch-Screen
# ============================================================
var disconnect_screen: Control = null
var disconnect_title: Label = null
var disconnect_count: Label = null
var disconnect_left: float = 0.0

func _build_disconnect_screen() -> void: _disc_p()._build_disconnect_screen()

func show_disconnect_screen(msg: String = "VERBINDUNG ZUM HOST ABGEBROCHEN") -> void: _disc_p().show_disconnect_screen(msg)

func hide_disconnect_screen() -> void: _disc_p().hide_disconnect_screen()

func _on_disconnect_back() -> void: _disc_p()._on_disconnect_back()

func show_start_screen() -> void: _start_p().show_start_screen()

func show_hud() -> void: _hud_p().show_hud()

func show_death_screen(current_score: int, best_score: int, gold_gain: int = 0, gold_total: int = 0) -> void: _death_p().show_death_screen(current_score, best_score, gold_gain, gold_total)

func set_start_score(score: int) -> void: _start_p().set_start_score(score)

func update_health(current: int, maximum: int, pid: int = 1) -> void: _hud_p().update_health(current, maximum, pid)

func update_combo(count: int, mult: float) -> void: _hud_p().update_combo(count, mult)

func update_score(new_score: int) -> void: _hud_p().update_score(new_score)

func _on_play_pressed() -> void: _start_p()._on_play_pressed()

func _on_quality_pressed() -> void: _start_p()._on_quality_pressed()

func _on_fps_pressed() -> void: _start_p()._on_fps_pressed()

func _on_name_changed(t: String) -> void: _start_p()._on_name_changed(t)

func _on_color_pressed(i: int) -> void: _start_p()._on_color_pressed(i)

func _on_skin_pressed(i: int) -> void: _start_p()._on_skin_pressed(i)

func _on_hat_pressed(i: int) -> void: _start_p()._on_hat_pressed(i)

func _current_hero_texture() -> Texture2D: return _start_p()._current_hero_texture()

func refresh_profile_ui() -> void: _start_p().refresh_profile_ui()

func refresh_hat_buttons(unlocked: Array, cur: int) -> void: _start_p().refresh_hat_buttons(unlocked, cur)

func _on_mode_pressed() -> void: _start_p()._on_mode_pressed()

func set_mode_label(m: int) -> void: _start_p().set_mode_label(m)

func refresh_mode_labels() -> void: _start_p().refresh_mode_labels()

# ============================================================
# WELLEN-MODUS: Anzeige + Shop (Punkt 6)
# ============================================================
func update_wave_label(w: int, coins_v: int, shop: bool, t: float, remaining: int = 0, level_now: int = 0, level_goal: int = 0) -> void: _hud_p().update_wave_label(w, coins_v, shop, t, remaining, level_now, level_goal)

# ============================================================
# v1.40: RUNDEN-Modus - Icons im HUD + eigener Shop
# ============================================================
func set_wave_icons(shop: bool, next: bool) -> void: _hud_p().set_wave_icons(shop, next)
func set_rounds_preview(txt: String) -> void: _hud_p().set_rounds_preview(txt)

func open_rounds_shop() -> void: _shopp().open_rounds_shop()
func shop_price_mult() -> float: return _shopp().shop_price_mult()

# Runde 52: Shop-Diagnose in der UI
func _sui(tag: String, msg: String) -> void:
	print("[SHOP][UI][%.2f][%s] %s" % [float(Time.get_ticks_msec()) / 1000.0, tag, msg])

# Runde 52: Signatur der zuletzt gezeichneten Shop-Liste. Verhindert,
# dass der 4-Hz-Netzwerk-Update den Shop komplett neu baut (Klicks gehen
# dabei verloren, weil die Karten im selben Frame ersetzt werden).
var _shop_sig: String = ""

func update_shop_coins(coins_v: int, buys_left: int = -1, buys_max: int = -1) -> void: _shoprun_p().update_shop_coins(coins_v, buys_left, buys_max)

func show_shop(coins_v: int, items: Array, buys_left: int = -1, buys_max: int = -1) -> void: _shoprun_p().show_shop(coins_v, items, buys_left, buys_max)

func _ui_k() -> float:
	# Runde 29: UI auf die Bildschirmgroesse skalieren (kleine Fenster/Handys)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	return clampf(minf(vp.y / 1000.0, vp.x / 1700.0), 0.50, 1.25)

func _build_shop() -> void: _shoprun_p()._build_shop()

func _on_shop_buy(id: String) -> void: _shoprun_p()._on_shop_buy(id)

func _on_shop_continue() -> void: _shoprun_p()._on_shop_continue()

func hide_shop() -> void: _shoprun_p().hide_shop()

func set_fps_label(on: bool) -> void: _hud_p().set_fps_label(on)

func _on_play_duo_pressed() -> void: _start_p()._on_play_duo_pressed()

func _on_restart_pressed() -> void: _death_p()._on_restart_pressed()

func _on_menu_pressed() -> void: _death_p()._on_menu_pressed()

func _on_exit_pressed() -> void: _death_p()._on_exit_pressed()

# Boss-HP-Leiste oben
func set_ping_visible(on: bool) -> void: _hud_p().set_ping_visible(on)

func _on_ping_pressed() -> void: _hud_p()._on_ping_pressed()

func update_target_arrow(show_it: bool, dir: Vector2) -> void: _hud_p().update_target_arrow(show_it, dir)

func update_boss_hp(cur: int, mx: int) -> void: _hud_p().update_boss_hp(cur, mx)

func update_xp(new_level: int, cur: int, needed: int) -> void: _hud_p().update_xp(new_level, cur, needed)

# Wahlkarten-Overlay (Stil B: Spiel pausiert, 3 Upgrades zur Auswahl)
func show_upgrade_cards(options: Array, idx: int = 1, total: int = 1) -> void: _cards_p().show_upgrade_cards(options, idx, total)

func _on_card_pressed(card: Button) -> void: _cards_p()._on_card_pressed(card)

func hide_upgrade_cards() -> void: _cards_p().hide_upgrade_cards()

# ============================================================
# Runde 136 (H1): Endlos-Modus - Hinweis statt Spielstopp
# Ein kleiner Toast unten mittig, das Spiel laeuft weiter. Er bleibt
# stehen, bis der Spieler tippt (kein Timeout), und zaehlt hoch, wenn
# waehrenddessen ein weiteres Upgrade dazukommt.
# ============================================================
func show_upgrade_toast(n: int) -> void: _toast_p().show_upgrade_toast(n)

func _toast_text(n: int) -> String: return _toast_p()._toast_text(n)

func _pop_toast(node: Control) -> void: _toast_p()._pop_toast(node)

func hide_upgrade_toast() -> void: _toast_p().hide_upgrade_toast()

func has_upgrade_toast() -> bool: return _toast_p().has_upgrade_toast()

# ============================================================
# MITSPIELER-LISTE (bis zu 3 Mitspieler, Runde 10)
# ============================================================
func update_partner_slot(slot: int, hp: int, mx: int, weapon_name: String, shield: int, pname: String = "") -> void: _hud_p().update_partner_slot(slot, hp, mx, weapon_name, shield, pname)

func _render_partner_rows() -> void: _hud_p()._render_partner_rows()

# ============================================================
# LOBBY (Runde 10): Host wartet, bis Mitspieler da sind -> START
# ============================================================
func _build_lobby() -> void: _lobby_p()._build_lobby()

func show_lobby(is_host: bool, slot: int) -> void: _lobby_p().show_lobby(is_host, slot)

func update_lobby(roster: Dictionary, max_players: int, is_host: bool) -> void: _lobby_p().update_lobby(roster, max_players, is_host)

func show_lobby_settings_text(text: String) -> void:
	# v1.70 (E12): Host-Einstellungen in der Lobby anzeigen.
	var lbl = _lobby_p().get("host").get("lobby_info")
	if lbl is Label and is_instance_valid(lbl):
		(lbl as Label).text = text
		print("[LOBBY][EINST] angezeigt=true text=\"%s\"" % text)

func hide_lobby() -> void: _lobby_p().hide_lobby()

func _on_lobby_ready_pressed() -> void: _lobby_p()._on_lobby_ready_pressed()

func _on_lobby_start_pressed() -> void: _lobby_p()._on_lobby_start_pressed()

func _on_lobby_leave_pressed() -> void: _lobby_p()._on_lobby_leave_pressed()

# ============================================================
# GOLD / META-ANZEIGE (Runde 11)
# ============================================================
func animate_gold(from_v: int, to_v: int) -> void: _start_p().animate_gold(from_v, to_v)

func set_start_gold(g: int) -> void: _start_p().set_start_gold(g)

func refresh_level_ui() -> void: _start_p().refresh_level_ui()

# ------------------------------------------------------------
# v1.71 (D2-D5): Abholung pendent Level-Ups auf der Startseite
# ------------------------------------------------------------

var _claim_pulse: Tween = null

func refresh_levelup_claim() -> void: _start_p().refresh_levelup_claim()

func _on_levelup_claim_pressed() -> void: _start_p()._on_levelup_claim_pressed()

func ui_manager_self_claim_refresh() -> void: _start_p().ui_manager_self_claim_refresh()

func _open_levelup_reward(ups: int, gold_aus: int, gems_aus: int) -> void: _start_p()._open_levelup_reward(ups, gold_aus, gems_aus)

# ============================================================
# SHOP-SEITE (Kisten + Direktkauf)
# ============================================================
# ============================================================
# Runde 67: KISTEN-SEITE (Edelsteine + Kosmetik-Kisten)
# ============================================================
var chest_page: Control = null
var gems_label: Control = null
var chest_msg: Label = null

func _open_chest_page() -> void: _shop_p()._open_chest_page()

func _create_chest_page() -> void: _shop_p()._create_chest_page()

func _num_dots(v: int) -> String: return _shop_p()._num_dots(v)

func _open_slot_ui() -> void: _shopp()._open_slot_ui()

# ============================================================
# v1.45 (C11/C14): Aufgaben-HUD + Ergebnis-Fenster
# ============================================================
var chal_hud: Label = null
var chal_result: Control = null

func set_challenge_hud(txt: String) -> void: _hud_p().set_challenge_hud(txt)

func hide_challenge_hud() -> void: _hud_p().hide_challenge_hud()

func show_challenge_result(id: String, stufe: String, gewonnen: bool, gems: int, fortschritt: int, runden_max: int, grund: String) -> void: _shopp().show_challenge_result(id, stufe, gewonnen, gems, fortschritt, runden_max, grund)

func _close_challenge_result() -> void: _shopp()._close_challenge_result()

func _open_wheel_ui() -> void: _shopp()._open_wheel_ui()

func refresh_chest_page() -> void: _shop_p().refresh_chest_page()

func _on_gem_package(i: int) -> void: _shop_p()._on_gem_package(i)

var _chest_kauf_ms: int = 0        # v1.57b: Doppelkauf-Schutz (Tipp + Karte)

func _on_chest_open(chest_id: String) -> void: _chestp()._on_chest_open(chest_id)

func _on_chest_closed() -> void: _chestp()._on_chest_closed()

func refresh_shop_ui() -> void: _shopp().refresh_shop_ui()
func _on_chest_buy(tier_id: String) -> void: _shop_p()._on_chest_buy(tier_id)

func _show_chest_confirm(tier_id: String) -> void: _shop_p()._show_chest_confirm(tier_id)

func _on_chest_confirm() -> void: _shop_p()._on_chest_confirm()

func _chest_icon_texture(res: Dictionary) -> Texture2D: return _chestp()._chest_icon_texture(res)

func _build_chest_overlay() -> void: _chestp()._build_chest_overlay()

func _play_chest_open_animation(res: Dictionary) -> void: _chestp()._play_chest_open_animation(res)

func show_chest_result(res: Dictionary) -> void: _chestp().show_chest_result(res)

func _on_chest_ok() -> void: _chestp()._on_chest_ok()

# ============================================================
# KARTEN-SEITE
# ============================================================
func _open_maps_page() -> void: _start_p()._open_maps_page()

func _create_maps_page() -> void: _maps_p()._create_maps_page()

func refresh_maps_ui() -> void: _maps_p().refresh_maps_ui()

func _on_season_mode(planet: String, mode: String) -> void: _maps_p()._on_season_mode(planet, mode)

func _on_season_pressed(planet: String, sid: String) -> void: _maps_p()._on_season_pressed(planet, sid)

func _on_map_action(mid: String) -> void: _maps_p()._on_map_action(mid)

# ============================================================
# Runde 37: SAMMLUNG (Cosmetics-Uebersicht)
# ============================================================

func _readonly_tile(b: Button) -> void: _coll_p()._readonly_tile(b)

func show_collection() -> void: _coll_p().show_collection()

# ============================================================
# v1.44 (C): AUFGABEN (Challenges)
# ============================================================

var _chalp: ChallengePage = null

func _challenge_p() -> ChallengePage:
	if _chalp == null:
		_chalp = ChallengePage.new()
		_chalp.host = self
	return _chalp

func _open_challenge_page() -> void: await _start_p()._open_challenge_page()

func _create_challenge_page() -> void: _challenge_p()._create_challenge_page()

func refresh_challenges_ui() -> void: _challenge_p().refresh_challenges_ui()

func _build_collection_page() -> void: _coll_p()._build_collection_page()

func _refresh_skin_buttons() -> void: _coll_p()._refresh_skin_buttons()

# --- v1.48 (D1): INFO-Seite ---
const InfoPageScript = preload("res://scripts/ui/pages/info_page.gd")
var _info = null

func _info_p():
	if _info == null:
		_info = InfoPageScript.new()
		_info.host = self
	return _info

func _open_info_page() -> void:
	_info_p().open("settings")

func _close_info_page() -> void:
	_info_p().close()

func _make_cat_section(parent: VBoxContainer, title: String, count: String, col: Color, columns: int) -> VBoxContainer: return _coll_p()._make_cat_section(parent, title, count, col, columns)

func _add_cat_header(grid: GridContainer, title: String, count: String, col: Color) -> void: _coll_p()._add_cat_header(grid, title, count, col)

func refresh_collection_ui() -> void: _coll_p().refresh_collection_ui()

# ============================================================
# Runde 49: WAFFEN-STATS - anklickbare Karten mit Schaden, RPM
# und Nachladezeit. Klick -> Detailzeile klappt auf.
# ============================================================

const WEAPON_STATS := [
	{ "key": "weapon_pistol", "name": "PISTOLE", "desc": "Der Standard. Unendlich Munition, keine Nachladezeit. Verlaesslich, aber schwach gegen Panzer." },
	{ "key": "weapon_shotgun", "name": "SCHROTFLINTE", "desc": "6 Schuss, 3 Streu-Patronen pro Schuss. Toetet_groups im Nahbereich, reloadt aber lang." },
	{ "key": "weapon_machine", "name": "SMG", "desc": "40 Schuss Magazin, 600 RPM. Dauerfeuer, aber nach 40 Schuss 2.2s Nachladen." },
	{ "key": "weapon_laser", "name": "LASER", "desc": "24 Schuss, sehr hohe RPM und 560 px/s Geschwindigkeit. Nach 24 Schuss 1.6s Nachladen." },
	{ "key": "weapon_revolver", "name": "REVOLVER", "desc": "6 Schuss, 9 Schaden pro Schuss. Wiegt schwer, trifft aber am haeufigsten." },
]

func _open_level_page(quelle: String = "nav") -> void: _lvl_p()._open_level_page(quelle)
# v1.72 (A3): Bestenliste oeffnen
func _open_lb_page() -> void: _lb_p()._open_lb_page()

func _lb_p() -> LbPage:
	if _lbp == null:
		_lbp = LbPage.new()
		_lbp.host = self
	return _lbp
func _refresh_level_page() -> void: _lvl_p()._refresh_level_page()
func refresh_ach_ui() -> void: _start_p().refresh_ach_ui()

func _lvl_p() -> LevelPage:
	if _lvlp == null:
		_lvlp = LevelPage.new()
		_lvlp.host = self
	return _lvlp

func _open_stats_page() -> void: _stats_p()._open_stats_page()

func _build_stats_page() -> void: _stats_p()._build_stats_page()

# Runde 49: Die echten Waffendaten (Spiegel von player_controller.gd,
# damit die Werte dort nicht nur im Spiel sichtbar sind)
const WEAPON_STAT_VALUES := {
	"weapon_pistol": { "damage": 3, "cooldown": 0.4, "mag": 0, "reload": 0.0 },
	"weapon_shotgun": { "damage": 5, "cooldown": 0.8, "mag": 6, "reload": 2.4 },
	"weapon_machine": { "damage": 2, "cooldown": 0.1, "mag": 40, "reload": 2.2 },
	"weapon_laser": { "damage": 2, "cooldown": 0.14, "mag": 24, "reload": 1.6 },
	"weapon_revolver": { "damage": 9, "cooldown": 1.05, "mag": 6, "reload": 1.9 },
}

func _weapon_stat_values(key: String) -> Array: return _stats_p()._weapon_stat_values(key)

func _refresh_stats_page() -> void: _stats_p()._refresh_stats_page()

func _toggle_stat_card(card: Control) -> void: _stats_p()._toggle_stat_card(card)

var _shop: ShopPage = null

func _shop_p() -> ShopPage:
	if _shop == null:
		_shop = ShopPage.new()
		_shop.host = self
	return _shop

var _char: CharPage = null

func _char_p() -> CharPage:
	if _char == null:
		_char = CharPage.new()
		_char.host = self
	return _char

var _maps: MapsPage = null

func _maps_p() -> MapsPage:
	if _maps == null:
		_maps = MapsPage.new()
		_maps.host = self
	return _maps

var _set: SettingsPage = null

func _set_p() -> SettingsPage:
	if _set == null:
		_set = SettingsPage.new()
		_set.host = self
	return _set

var _coll: CollectionPage = null

func _coll_p() -> CollectionPage:
	if _coll == null:
		_coll = CollectionPage.new()
		_coll.host = self
	return _coll

var _stats: StatsPage = null

func _stats_p() -> StatsPage:
	if _stats == null:
		_stats = StatsPage.new()
		_stats.host = self
	return _stats

var _cards: UpgradeCards = null

func _cards_p() -> UpgradeCards:
	if _cards == null:
		_cards = UpgradeCards.new()
		_cards.host = self
	return _cards

var _toast: UpgradeToast = null

func _toast_p() -> UpgradeToast:
	if _toast == null:
		_toast = UpgradeToast.new()
		_toast.host = self
	return _toast

var _pause: PauseOverlay = null

func _pause_p() -> PauseOverlay:
	if _pause == null:
		_pause = PauseOverlay.new()
		_pause.host = self
	return _pause

var _death: DeathOverlay = null

func hide_death_screen() -> void: _death_p().hide_death_screen()

func _death_p() -> DeathOverlay:
	if _death == null:
		_death = DeathOverlay.new()
		_death.host = self
	return _death

var _lobby: LobbyOverlay = null

func _lobby_p() -> LobbyOverlay:
	if _lobby == null:
		_lobby = LobbyOverlay.new()
		_lobby.host = self
	return _lobby

var _disc: DisconnectOverlay = null

func _disc_p() -> DisconnectOverlay:
	if _disc == null:
		_disc = DisconnectOverlay.new()
		_disc.host = self
	return _disc

var _shoprun: ShopRunOverlay = null

func _shoprun_p() -> ShopRunOverlay:
	if _shoprun == null:
		_shoprun = ShopRunOverlay.new()
		_shoprun.host = self
	return _shoprun

var _hud: Hud = null

func _hud_p() -> Hud:
	if _hud == null:
		_hud = Hud.new()
		_hud.host = self
	return _hud

# ------------------------------------------------------------
# v1.40: Schwierigkeitsgrad des RUNDEN-Modus (W6.8)
# ------------------------------------------------------------

func _on_difficulty_pressed() -> void: _pause_p()._on_difficulty_pressed()

func refresh_difficulty_label() -> void: _pause_p().refresh_difficulty_label()



# ============ v1.88 (A4): Panel-Singletons (Muster _hud_p/_shop_p) ===========
var _loadp: LoadScreenPanel = null

func _load_p() -> LoadScreenPanel:
	if _loadp == null:
		_loadp = LoadScreenPanel.new()
		_loadp.host = self
	return _loadp

var _lanp: LanPanelScript = null

func _lan_p() -> LanPanelScript:
	if _lanp == null:
		_lanp = LanPanelScript.new()
		_lanp.host = self
	return _lanp

var _chestp_inst: ChestOverlayPanel = null

func _chestp() -> ChestOverlayPanel:
	if _chestp_inst == null:
		_chestp_inst = ChestOverlayPanel.new()
		_chestp_inst.host = self
	return _chestp_inst

var _shopp_inst: ShopPanelScript = null

func _shopp() -> ShopPanelScript:
	if _shopp_inst == null:
		_shopp_inst = ShopPanelScript.new()
		_shopp_inst.host = self
	return _shopp_inst

var _startp: StartScreenPanel = null

func _start_p() -> StartScreenPanel:
	if _startp == null:
		_startp = StartScreenPanel.new()
		_startp.host = self
	return _startp

var _touchp: TouchControlsPanel = null

func _touch_p() -> TouchControlsPanel:
	if _touchp == null:
		_touchp = TouchControlsPanel.new()
		_touchp.host = self
	return _touchp
