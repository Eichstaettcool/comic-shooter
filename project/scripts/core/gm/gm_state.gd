# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
# GameManager.gd - Zentraler Spiel-Controller
# Verwaltet Spielzustände, Score, Map, Monster-Spawning und UI-Übergänge
extends "res://scripts/core/gm/gm_api.gd"


const LootTable = preload("res://scripts/systems/loot_table.gd")

const FX = preload("res://scripts/systems/fx_burst.gd")

enum GameState { MENU, LOBBY, PLAYING, DEAD }

var current_state: GameState = GameState.MENU

var score: int = 0

var high_score: int = 0

var player_health: int = 5

const MAX_HEALTH: int = 5

# XP- & Levelsystem (Runde 3, Stil B: Wahlkarten)
var xp: int = 0

var xp_needed: int = 25

var level: int = 1

var pending_upgrades: int = 0

var _upg_toast_was_open: bool = false

var upg_stacks: Dictionary = {}

var _boss_timer: float = 0.0

var _boss_count: int = 0

const BOSS_INTERVAL := 120.0

var current_boss: Node2D = null

# Buffs (Kistenloot) + Biome (Agenda G1/G4)
var freeze_time: float = 0.0

var rapid_time: float = 0.0

const FREEZE_DURATION := 5.0

const RAPID_DURATION := 8.0

const RAPID_COOLDOWN_MULT := 0.45

var biome_id: String = "meadow"

# Runde 38: Die Jahreszeiten kamen viel zu frueh (zu viel XP pro Runde).
# Im Wellen-Modus wechselt die Jahreszeit jetzt alle 4 Wellen, im Endlos-Modus
# erst bei deutlich hoeherem Score.
const BIOME_STEPS := [
	{ "score": 2500, "id": "desert" },
	{ "score": 7000, "id": "ice" },
	{ "score": 14000, "id": "lava" }
]

const BIOME_STEPS_WAVE := [
	{ "wave": 4, "id": "desert" },
	{ "wave": 8, "id": "ice" },
	{ "wave": 12, "id": "lava" }
]

# Grafikstufen: 0 = NIEDRIG (kein Shader, kaum Details, weniger Monster)
#              1 = MITTEL  (kein Shader, Details, 60 FPS) — STANDARD
#              2 = HOCH    (Soft-Look-Shader + alle Details)
var quality: int = 1

const QUALITY_NAMES := ["NIEDRIG", "MITTEL", "HOCH"]

const CONFIG_VERSION := 3   # v1.39 D2: Profilformat 3 (stabile Skin-/Hut-IDs)

var debug_fps: bool = false

var gems: int = 0            # Runde 67: Edelsteine fuer Kosmetik-Kisten

# v1.44 (C1): Zustand der Aufgaben-Seite { id: {state, progress} } - liegt im Profil.
var challenges: Dictionary = {}

var chests_opened: int = 0

# Zufalls-Events
var event_timer: float = 55.0

var gold_time: float = 0.0

const EVENTS := ["swarm", "elite", "lootrain", "frost", "gold"]

# ---------------- CO-OP (LAN Phase 2): eine gemeinsame Welt ----------------
var coop_host: bool = false           # dieser Rechner simuliert die Welt

var coop_client: bool = false         # dieser Rechner rendert + sendet Input

var _net_seed: int = 0

var _net_biome: String = "meadow"

var _net_map: String = ""

var _net_chests: PackedFloat32Array = PackedFloat32Array()

var _net_zones: PackedFloat32Array = PackedFloat32Array()

# v1.70 (E1): Host-Einstellungen aus coop_init (host-authoritativ)
var _net_mode: int = 0

var _net_diff: int = 1

var _net_round_diff: String = "normal"

var _net_season: String = ""

# v1.70 (E2): Schuss-Zaehler fuer den Beleg im Log
var _shot_sync_n: int = 0

var _t_round: float = 0.0

# v1.70 (E3): HUD-Aenderungserkennung (verhindert Umbau pro Paket)
var _hud_hp_last: int = -1

var _hud_mx_last: int = -1

var _hud_wpn_last: String = ""

var _hud_partner_last: Dictionary = {}

var _round_sync_n: int = 0

# v1.70 (E): Empfangszaehler fuer den LAN-Nachweis
var _shot_recv_n: int = 0

var _round_recv_n: int = 0

var _pred_snap_n: int = 0

var _lan_shop_offen: bool = false

# v1.70 (E12): Host-Einstellungen fuer die Lobby-Anzeige beim Client
var _lobby_mode: int = 0

var _lobby_diff: int = 1

var _lobby_rdiff: String = "normal"

var _lobby_season: String = ""

var _lobby_map: String = ""

# v1.70 (E3): Client steuert seinen Helden lokal (false = alter Nachlauf)
var _client_fires_locally: bool = true

var _pending_client_start: bool = false

var _host_chests: PackedFloat32Array = PackedFloat32Array()

var _host_zones: PackedFloat32Array = PackedFloat32Array()

var _revive_held: bool = false

# B3: Karten offen (dieses Geraet waehlt) / Client meldet dem Host dasselbe
var in_upgrade: bool = false

var coop_busy: Dictionary = {}          # slot -> waehlt gerade Karten

var _ghosts: Dictionary = {}

# Runde 79: Snapshot-Puffer fuer Client-Interpolation (100 ms Verzoegerung)
var _mob_buf: Array = []          # [{ "t": ms, "seq": int, "e": [{id,type,x,y,hp,ang}] }]

var _mob_seq_last: int = -1

var _mob_pkt_count: int = 0

var _mob_seq_out: int = 0

# v1.70 (E11): Delta-Zustand Host + Bandbreitenmessung
var _mob_last_sent: Dictionary = {}

var _mob_full_next_ms: int = 0

var _mob_bytes_out: int = 0

var _mob_pakete_out: int = 0

var _mob_rate_ms: int = 0

var _mob_bytes_in: int = 0

const MOB_DELAY_MS: float = 100.0

const MOB_BUF_MAX: int = 6          # net_id -> Monster-Geist (Client)

var _item_ghosts: Dictionary = {}     # net_id -> Item-Geist (Client)

# --- Mehrspieler (Runde 10): bis zu 4 Spieler, Slot 1 = Host ---
var players: Dictionary = {}          # slot -> Player-Node

var my_slot: int = 1                  # eigener Slot (Host 1, Clients 2..4)

# --- v1.83 (Couch): Rolle BILDSCHIRM --------------------------------------
# Ein Tablet/TV im Bildschirm-Modus simuliert und rendert die Welt, hat aber
# KEINEN lokalen Spieler. Die Handys steuern, das Geraet zeigt nur.
var role_bildschirm: bool = false
var lobby: Node = null   # v1.93: geteilter Couch-Lobby-Zustand (Kind-Node am GM)
var couch_ui: Node = null   # v1.93: Glue-Overlay (LobbyScreen/LobbyHandy)

# v1.87: Eigenes Controller-HUD auf dem Handy (Name, HP-Zahl, Muenzen, Runde).
var _handy_hud: CanvasLayer = null

var _waffe_text_letzte: String = ""   # Change-Guard fuer [HANDYHUD][WAFFE] (250-ms-Tick)

var _handy_hud_tick: int = 0

# v1.86: Host-IP fuer den Kern (NetManager hatte kein eigenes Feld dafuer).
var kern_server_ip: String = "127.0.0.1"

const ROLE_PATH := "user://role.cfg"

# ============================================================
# v1.83: Spiel-Aktionen als Ereignisse. Der Bildschirm fuehrt sie aus, die Handys
# schicken nur den Wunsch. Kein neues Paketformat je Aktion - eine Art-Nummer.
# ============================================================
const MP_EV_SCHUSS: int = 10

const MP_EV_KISTE: int = 12

const MP_EV_KAUF: int = 13

const MP_EV_WEITER: int = 14

# v1.88 (P1): Sitz fordert nach dem Tod eine neue Runde an.
const MP_EV_NEUSTART: int = 15

var _kam_log_t: float = 0.0

# Runde 33: Variante B - jeder Spieler hat eigene Muenzen + eigenen Shop
var slot_coins: Dictionary = {}       # Slot -> Muenzen

var shop_ready: Dictionary = {}        # Slot -> hat den Shop verlassen?

var slot_bought: Dictionary = {}       # v1.84 (S5): Slot -> {id: true} (eigene Belegung)

var slot_purchases_left: Dictionary = {}  # v1.84 (S5): Slot -> Kaeufe uebrig

var shop_purchases_left: int = 3       # Runde 34: Kaeufe pro Shop-Phase

var shop_offers: Array = []             # Runde 34: in dieser Phase angebotene Items

# Runde 34: Mehrspieler - "downed" statt sofort Game Over + Aufwecken
var downed: Dictionary = {}             # Slot -> liegt am Boden

var downed_time: Dictionary = {}        # Slot -> Sekunden bis Game Over

var revive_progress: Dictionary = {}    # Slot -> Aufbauzeit (Partner in Naehe)

var spectator: Dictionary = {}          # Runde 51: Slot -> endgueltig tot (Zuschauer)

var _boss_defeats: int = 0              # Runde 53: wie viele Bosse WIRKLICH starben

var _boss_active: bool = false          # Runde 53: Boss lebt (Ref allein reicht nicht,
										# eine freigegebene Referenz vergleicht sich wie null)

var _boss_last_type: String = "?"       # Runde 53: Typ fuer das DEFEAT-Log merken

var _downed_rings: Dictionary = {}      # Runde 35b: HILFE-Ringe

var force_fields: Array = []            # Runde 38: wandernde Kraftfelder (ab Welle 7)

const DOWNED_LIMIT := 30.0              # Sekunden, bis der Run endet

const REVIVE_TIME := 5.0                # Runde 86: 5 s Halten zum Aufwecken

const WAVE_LEVEL_UPS := 2             # Level-Aufstiege pro Welle, BIS der Shop oeffnet

var wave_start_level: int = 1         # Level bei Wellebeginn (Differenz = Aufstiege)

var _reinforce_timer: float = 0.0     # Nachschub-Timer (Welle laeuft weiter bis Levelziel)

var slot_profiles: Dictionary = {}    # slot -> {name, color, hat}

var slot_ready: Dictionary = {}       # slot -> bool

var _t_mobs: float = 0.0

var _t_world: float = 0.0

var _t_myp: float = 0.0

var _t_items: float = 0.0

var _next_mid: int = 1

var _next_iid: int = 1

var _my_aim_deg: float = 0.0

# ---------------- Wellen-Modus mit Shop (Punkt 6) ----------------
var _event_blocked: int = 0

var game_mode: int = 0            # 0 = Endlos, 1 = Wellen (alt), 2 = Runden (v1.40)

var rounds_mode = null            # RoundsMode-Modul (game_mode == 2)

var round_difficulty: String = "normal"   # W6.8: leicht | normal | hart

var wave: int = 0

var wave_active: bool = false

var in_shop: bool = false

var shop_time: float = 0.0

var coins: int = 0

var run_xp: int = 0                # XP dieses Runs (Kartenschalter, Runde 12)

var best_run_xp: int = 0

var wave_remaining: int = 0       # zählt lebende Wellen-Monster (inkl. Splitter-Kinder)

# v1.56 (Spec K2): Erholungsfenster vor dem Shop - 6 s kein Spawn, keine Adds
var _shop_delay: float = 0.0

var _shop_delay_active: bool = false

var _shop_coins_start: int = 0        # Muenzen bei Wellenbeginn (C2: Guthaben vs Druck)

var _wave_watch_t: float = 0.0        # v1.56b: Watchdog gegen "Modus steht"

# v1.56 (Spec 4.1): Messzaehler fuer den Bot-Proxy (Treffer/Schaden/Heilung)
var bal_treffer: int = 0

var bal_schaden: int = 0

var bal_kills: int = 0

var bal_spawns: int = 0        # v1.63 (F3): Spawns je Minute messen

# v1.69 (D1): rollierendes Schadensfenster fuer die GEMESSENE Spieler-DPS.
# Die Boss-HP haengt daran, damit die Killzeit fuer jeden Spieler gleich ist.
var _dps_fenster: Array = []   # [[zeit_s, schaden], ...]

var _dps_fenster_max: float = 60.0

var _dps_letzte: float = 0.0

# v1.63 (I5): Bildschirm-Effekte (Shake, Vignette) abschaltbar
var bildschirm_effekte: bool = true

# v1.63 (B4-B6): Erfolge. `ach` haelt Fortschritt + Freischaltung, `ach_stats`
# die Zaehler, die sich nicht aus dem Profil ableiten lassen.
const ACH = preload("res://scripts/core/achievements.gd")

var ach: Dictionary = {}

var ach_stats: Dictionary = { "kisten": 0, "runs": 0, "kills": 0, "chals": 0, "boss_nohit": 0 }

var _wave_upgrade_hint_shown: bool = false

# Runde 34: Shop wird zur echten Entscheidung
const SHOP_BUY_LIMIT := 3              # maximale Kaeufe pro Shop-Phase

const SHOP_RARE_ITEMS := [
	{ "id": "heal_plus", "label": "GROSSE HEILUNG", "price": 45, "rare": true, "desc": "Volle Heilung + 3 Herzen" },
	{ "id": "shield_plus", "label": "PANZER +3", "price": 40, "rare": true, "desc": "3 Schildtreffer extra" },
	{ "id": "maxhp2", "label": "MAX-HERZ +2", "price": 55, "rare": true, "desc": "2 Herzen mehr Maximum" },
	{ "id": "bomb_stash", "label": "3 BOMBEN", "price": 35, "rare": true, "desc": "Drei Bomben fuer sofort" },
	{ "id": "damage_plus", "label": "SCHADEN +35%", "price": 50, "rare": true, "desc": "Deutlich mehr Schaden" },
	{ "id": "speed_plus", "label": "TEMPO +20%", "price": 42, "rare": true, "desc": "Du bewegst dich schneller" },
	{ "id": "rapid_plus", "label": "SCHNELLFEUER 12s", "price": 38, "rare": true, "desc": "Dauerfeuer fuer 12 Sekunden" },
	{ "id": "gold_plus", "label": "GOLD +60", "price": 45, "rare": true, "desc": "Sofort 60 Muenzen extra" },
	{ "id": "freeze_plus", "label": "FROST 10s", "price": 40, "rare": true, "desc": "Gegner stehen 10s still" },
	{ "id": "combo_plus", "label": "COMBO +1", "price": 44, "rare": true, "desc": "Punkte-Multiplikator bleibt laenger" },
]

const SHOP_ITEMS := [
	{ "id": "potion", "label": "HEILTRANK x1", "price": 12 },
	{ "id": "bomb", "label": "BOMBE x1", "price": 18 },
	{ "id": "heal", "label": "KOMPLETT HEILEN", "price": 15 },
	{ "id": "shield", "label": "SCHILD +2", "price": 20 },
	{ "id": "weapon", "label": "ZUFALLSWAFFE", "price": 25 },
	{ "id": "maxhp", "label": "MAX-HERZ +1", "price": 30 },
	{ "id": "speed", "label": "TEMPO +8%", "price": 35 },
	{ "id": "damage", "label": "SCHADEN +20%", "price": 40 }
]

# ============================================================
# SCHWIERIGKEIT + ZIELHILFE (Runde 15, Tester-Feedback)
# ============================================================
# Runde 49c: "coins" ist der MUENZ-FAKTOR und war VERKEHRT HERUM -
# haettere Schwierigkeit gab MEHR Gold (1.35 / 1.70). Jetzt gilt:
# haerter = weniger Gold, damit man nicht alles kaufen kann.
# v1.56 (Spec A2): KEINE eigene Balancetabelle mehr. Alle Stufenwerte kommen
# aus scripts/core/balance.gd (Single Source of Truth). Diese Liste ist nur
# noch ein Adapter mit dem alten Schluessel-Layout (hp/dmg/speed/spawn/coins/hearts),
# damit HUD, Shop und Netzwerk weiter funktionieren.
static func _build_difficulty() -> Array:
	var out: Array = []
	for s in Balance.STUFEN:
		var d: Dictionary = Balance.data(s)
		out.append({
			"name": str(s).to_upper(),
			"hp": float(d["hp"]),
			"dmg": float(d["dmg"]),
			"speed": float(d["speed"]),
			"spawn": float(d["wellen_anzahl"]),
			"coins": float(d["coins"]),
			"hearts": int(d["hearts"]),
		})
	return out

var DIFFICULTY: Array = _build_difficulty()

var difficulty: int = 1

# v1.42 (P4.1): Musiklautstaerke in Prozent (Profil)
var music_volume: int = 80

var aim_assist: int = 1          # 0 = aus, 1 = schwach, 2 = stark

var tip_shown: bool = false

var paused: bool = false

# v1.78 (B): Mars-Orte (System in scripts/systems/orte.gd). Haengt im YSort,
# damit Spieler und Dach korrekt nach Tiefe gezeichnet werden.
# preload statt class_name: ein neues class_name wird erst beim Editor-Import
# registriert - ueber preload laeuft es auch im Headless-Diag sofort.
const ORTE_SKRIPT := preload("res://scripts/systems/orte.gd")

# v1.81: Karten-Interaktionen der Elektro-Welt (Stromschienen, Generatoren, Schaltschrank)
const VOLT_FELDER_SKRIPT = preload("res://scripts/systems/volt_felder.gd")

var volt_felder: Node2D = null

var orte: Node2D = null

const SCHUSSLINIE_SKRIPT = preload("res://scripts/systems/schuss_linie.gd")

# v1.78 (A): UI des Verbrauchsgüter-Automaten (scripts/ui/overlays/mobile_shop.gd)
const MOBILE_SHOP_SKRIPT := preload("res://scripts/ui/overlays/mobile_shop.gd")

const GRENADE_SKRIPT := preload("res://scripts/entities/grenade.gd")

var _mobile_shop = null

# ------------------------------------------------------------
# v1.85 (E1): Endlos-Muenzen. Eigene, flachere Kurve als im Runden-Modus
# (Rounds.coins_per_points): KEIN Wellenfaktor, damit die Karten-Shops auch nach
# Welle 20 noch knapp bleiben. Grundlage ist der Punktewert des Monsters und der
# Muenz-Faktor der Schwierigkeit (Balance.DIFFICULTY[..].coins).
const ENDLOS_MUENZ_FAKTOR := 0.05

var _wave_muenz_summe: int = 0        # Muenzen dieser Welle (fuer die Bilanzzeile)

const HANDY_SHOP_SKRIPT := preload("res://scripts/ui/overlays/handy_shop.gd")

var _handy_shop = null

var _mp_shop_letzte: Dictionary = {}

const SHOP_ICON_FALLBACK := {
	"heal": "heart_full", "heal_plus": "heart_full",
	"shield": "icon_shield", "shield_plus": "icon_shield",
	"maxhp": "heart_gold", "maxhp2": "rarity_epic",
	"weapon": "weapon_shotgun", "speed": "powerup_rapid", "damage": "projectile",
	"bomb_stash": "bomb",
}

# ------------------------------------------------------------
# v1.84 (S1/S3/S5): RUNDEN-Shop je Sitz. Der Runden-Shop ist der Shop, der im
# Spiel wirklich aufgeht (game_mode 2). Drei Karten je Runde: eine Waffe, ein
# Lebens-Artikel, ein Trank - dieselben drei fuer alle Sitze, damit Bildschirm
# und Handy nie auseinanderlaufen. Bezahlt wird aus der Kasse DES SITZES.
# ------------------------------------------------------------
const WSHOP_SKRIPT := preload("res://scripts/ui/overlays/wave_shop.gd")

const ROUNDS_SHOP_SKRIPT := preload("res://scripts/core/rounds_shop.gd")

var _rounds_shop_ref = null

var _shop_pause_log_t: float = 0.0

# ---------------- Profil: Name, Farbe, Hut (Punkt 8) ----------------
var p_name: String = "HELD"

var lang: String = "de"        # Runde 136 (K): Spielsprache "de" | "en"

var p_color: int = 0

var p_hat: int = 0

var unlocked_hats: Array = [0, 1]      # ohne Hut + Kappe von Anfang an

var unlocked_rigs: Array = [0]          # Runde 38: Character-Rigs (0 = normal)

var p_rig: int = 0                      # Runde 38: aktives Rig

var partner_name: String = ""

var partner_color: int = 1

var partner_hat: int = 0

var partner_rig: int = 0

# Runde 111: zuletzt gemeldete Client-Position (fuer Naehe-Pruefung beim Revive)
var _partner_pos: Vector2 = Vector2.ZERO

var _partner_pos_fresh: float = 0.0

# ---------------- Meta-Progression (Runde 11): Gold, Kisten, Karten ----------------
var gold: int = 0

var chests_since_rare: int = 0          # Runde 36: Pity (10 Kisten ohne Rare -> Rare garantiert)

var xp_total: int = 0

# v1.62 (C1): Account-XP und Spieler-Level (nicht zu verwechseln mit `level`,
# der Upgrade-Stufe INNERHALB eines Runs).
var p_xp: int = 0

var p_level: int = 1

var unlocked_colors: Array = [0, 1]        # Blau + Rot frei

var unlocked_maps: Array = ["earth"]

var active_map: String = "earth"

# v1.62 (B2): Die Gold-Formel steht in scripts/core/economy.gd (EINE Stelle).
const GOLD_PER_SCORE := 12                 # Alt-Wert, nur noch fuer Logs/Referenz

const MAPS_ALLE := [
	{ "id": "earth", "name": "ERDE", "biome": "meadow", "desc": "Die ganze Reise: Wiese, Wueste, Eisfeld, Lavahoelle in einem Run", "price": 0,
	  "icon": "map_meadow", "progressive": true, "pool": [], "gate": {},
	  "speed": 1.0, "damage": 1.0 },
	{ "id": "mars", "name": "MARS", "biome": "mars", "desc": "Roter Sand, Mars-Maennchen und Rover. Alles rutscht — Drift-Physik!",
	  "price": 25000, "icon": "map_mars", "progressive": false, "pool": [11, 11, 15, 15, 12, 12, 16, 16, 32, 35, 36, 37, 38, 39],
	  "speed": 1.05, "damage": 1.0, "drift": 0.20,
	  "gate": {} },
	# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Eintrag bleibt vollstaendig,
	# der Pfad wird in _maps_aktiv() gesperrt. Rueckkehr = SeasonsModule.JUNGLE_AKTIV.
	{ "id": "jungle", "name": "JUNGLE-PLANET", "biome": "jungle", "desc": "Dichter Dschungel, Robo-Affen werfen Bananen, Riesenblumen spucken Sporen",
	  "price": 50000, "icon": "map_jungle", "progressive": false, "pool": [13, 13, 17, 17, 18, 14, 14, 31],
	  "speed": 1.0, "damage": 1.15, "vegetation": 2.1,
	  "gate": {} },
	{ "id": "volt", "name": "ELEKTRO-WELT", "biome": "volt", "desc": "Sturmland aus Stahl und Strom: Teslaspulen, Kapazitaeten, Schrottroboter",
	  "price": 75000, "icon": "map_volt", "progressive": false, "pool": [25, 25, 26, 26, 27, 29, 29, 33, 40, 41, 42, 43, 44],
	  "speed": 1.08, "damage": 1.25, "vegetation": 1.05,
	  "gate": {} }
]

# v1.77: Die Auswahlliste ist eine ABLEITUNG, keine zweite Wahrheit.
# Baut sich beim Start aus MAPS_ALLE und dem Schalter in seasons.gd.
var MAPS: Array = _maps_aktiv()

# Runde 42: NUR NOCH 3 KISTEN.
# Jede Kiste hat eine Seltenheits-VERTEILUNG fuer die KOSMETIK
# (Farben / Huete / Skins). Verbrauchsgueter und Gold sind immer
# "gewoehnlich" und fuellen den Rest auf.
# rarity-Keys: "common" = gewoehnlich, "rare" = selten, "epic" = episch
# v1.52: Jeder Gewinn zahlt zusaetzlich Gold/Edelsteine je Seltenheit - damit
# sich eine epische Kiste auch beim Geld lohnt, nicht nur optisch.
const CHEST_RARITY_BONUS := {
	"common": { "gold": 8, "gems": 0 },
	"rare": { "gold": 35, "gems": 2 },
	"epic": { "gold": 90, "gems": 6 },
	"legendary": { "gold": 220, "gems": 15 },
}

const CHESTS := [
	{ "id": "wood", "name": "HOLZKISTE", "price": 60, "icon": "chest_wood", "fallback": 20, "items": 1,
	  "mix": { "common": 78, "rare": 20, "epic": 2 },
	  "pool": [ ["gold", 62], ["gems", 38] ] },
	{ "id": "silver", "name": "SILBERKISTE", "price": 150, "icon": "chest_silver", "fallback": 60, "items": 1,
	  "mix": { "common": 40, "rare": 48, "epic": 12 },
	  "pool": [ ["gold", 70], ["gems", 30] ] },
	{ "id": "gold", "name": "GOLDKISTE", "price": 320, "icon": "chest_gold", "fallback": 150, "items": 2,
	  "mix": { "common": 14, "rare": 46, "epic": 40 },
	  "pool": [ ["gold", 78], ["gems", 22] ] },
]

# Runde 42: Seltenheit der KOSMETIK-Items (Index-basiert auf die Reihenfolge
# in COLOR_NAMES / HAT_NAMES / RIG_NAMES).
# Gewoehnlich = die Basics, Selten = die kräftigen Varianten,
# Episch = die Sonderformen.
const COLOR_RARITY := ["common", "common", "common", "common", "common", "rare", "common", "rare", "rare", "epic"]

const HAT_RARITY := ["common", "common", "common", "rare", "rare", "common", "rare", "rare", "epic", "legendary",
	"legendary", "rare", "epic",
	"common", "common", "common", "common",
	"rare", "rare", "rare",
	"epic", "epic", "epic",
	"legendary", "legendary"]

const RIG_RARITY := ["common", "rare", "rare", "epic", "epic", "legendary", "epic", "legendary", "epic",
	"epic", "legendary",
	# v1.41 (N5): 3 legendaere + 3 epische Konzept-Skins (Nutzerwahl)
	"legendary", "legendary", "legendary", "epic", "epic", "epic"]

const RARITY_NAMES := { "common": "GEWOEHNLICH", "rare": "SELTEN", "epic": "EPISCH", "legendary": "LEGENDAER" }

const RARITY_COLORS := {
	"common": Color(0.68, 0.72, 0.78),
	"rare": Color(0.38, 0.68, 1.0),
	"epic": Color(0.78, 0.46, 1.0)
}

# ---------------- Gold ----------------
var last_run_levelups: int = 0      # v1.62: Level-Ups des letzten Runs (Anzeige)

# v1.71 (D1): Level-Ups stehen als PENDENT im Profil, bis der Spieler sie auf
# der Startseite abholt (Animation + Gutschrift). Nicht sofort gutschreiben.
var pending_levelups: int = 0

# ---------------- Jahreszeiten (Runde 13, Option D Hybrid) ----------------
# Ein Planet startet in der gewaehlten Jahreszeit; im Run wandert sie per Score weiter.
const SEASONS := SeasonsModule.SEASONS

const SEASON_STEP := 1400.0        # Score pro Jahreszeiten-Wechsel im Run

var season_id: String = "spring"

var active_season: Dictionary = {}      # planet_id -> season_id (gewaehlt)

var season_unlocks: Dictionary = {}     # planet_id -> [season_id]

var season_mode: Dictionary = {}        # planet_id -> "fixed" | "cycle"

# ---------------------------------------------------------------
# Runde 93: Glueckswalze (nur Gold, siehe SPEC_SLOT.md)
# ---------------------------------------------------------------
const SlotMachine = preload("res://scripts/slot_machine.gd")

# B5: einzige Versionsquelle fuer Menue, Log und Export-Preset
const APP_VERSION := "1.88"

const APP_BUILD := 88

# v1.43 (S6.5): Laufzeit-Messung fuers Geraet
var _perf_lauf_s: float = 0.0

var _perf_tick: float = 0.0

var slot_rng := RandomNumberGenerator.new()

var slot_rng_ready: bool = false

var slot_spins_total: int = 0

var slot_gold_won_total: int = 0

# ============================================================
# v1.44 (C): Aufgaben-Modul
# ============================================================

var _chal: Challenges = null

# ============================================================
# v1.45 (C): Aufgaben als echte Spielmodi
# ============================================================
const ChallengeRunScript = preload("res://scripts/core/challenge_run.gd")

var chal_run = null                 # ChallengeRunScript-Instanz des laufenden Runs

var chal_active: bool = false

var chal_id: String = ""

var chal_stufe: String = "normal"

const TYPE_BOSS := 7  # Index im MonsterType-Enum

const UPGRADES := UpgradesModule.UPGRADES

# Game-Einstellungen (120x80 Kacheln = 3840x2560 px, automatisch generiert pro Run)
const MAP_COLS: int = 120

const MAP_ROWS: int = 80

const TILE_SIZE: int = 32

const NUM_CHESTS: int = 22

const NUM_TREES: int = 110

const NUM_ROCKS: int = 70

const MONSTER_SPAWN_INTERVAL: float = 30.0

const FIRST_WAVE_DELAY: float = 5.0

# Node-Referenzen
@onready var ysort = $YSort

@onready var monster_container = $YSort/MonsterContainer

@onready var chest_container = $YSort/ChestContainer

@onready var item_container = $YSort/ItemContainer

@onready var camera = $Camera2D

@onready var map_generator = $YSort/MapGenerator

@onready var monster_spawner = $MonsterSpawner

@onready var ui_manager = $CanvasLayer/UIManager

var player: Node2D = null

var debug_panel: CanvasLayer = null

var debug_open: bool = false

var player2: Node2D = null       # Duo-Modus (roter Held)

var duo_mode: bool = false

# Combo-Multiplikator
var combo_count: int = 0

var combo_timer: float = 0.0

const COMBO_WINDOW := 3.0

# Korruptionszonen
var zones: Array = []

const NUM_ZONES := 3

const ZONE_SCENE = preload("res://scripts/systems/corruption_zone.gd")

# LAN-Multiplayer (Phase 1: eigene Welt + sichtbarer Partner)
var lan_mode: bool = false

var partner_node: Node2D = null

var partner_target: Vector2 = Vector2.ZERO

var partner_velocity: Vector2 = Vector2.ZERO

var partner_pred_time: float = 0.0

var _net_acc: float = 0.0

var _monster_cache: Array = []

var monster_ai_script: Object = null      # Runde 34: statische Helfer (Geist-Textur)

var _arrow_tick: float = 0.0      # Runde 33: eigene Monster-Liste (kein get_nodes_in_group pro Snapshot)

var _net_wave_t: float = 0.0

# Runde 50: Zaehler fuer die LAN-Diagnose (Snapshots pro Sekunde)
var _t_diag_mobs: int = 0

var _t_diag_pl: int = 0

var _t_diag_ghost: int = 0

var _t_diag_world: int = 0

var _downed_net_t: Dictionary = {}

# Szenen werden per load() geladen (nicht preload, da sie per create_scenes.gd erstellt werden)
var player_scene: PackedScene = null

var monster_scene: PackedScene = null

var chest_scene: PackedScene = null

var item_scene: PackedScene = null

var projectile_scene: PackedScene = null

# ============================================================
# v1.43 (S6.1/S6.2) — Ladebildschirm mit echtem Fortschritt
# ============================================================
var _boot_layer: CanvasLayer = null

var _boot_bar: ProgressBar = null

var _boot_label: Label = null

var _boot_t0: int = 0

var _kam_limit_gesetzt: Vector4 = Vector4.ZERO

var _remote_revive: Dictionary = {}

const ITEM_NAMES := {
	"heart": "HERZ", "shield": "SCHILD", "maxhealth": "MAX-HERZ",
	"freeze": "FROST", "rapid": "SCHNELLFEUER",
	"weapon_pistol": "PISTOLE", "weapon_shotgun": "SCHROTFLINTE", "weapon_machine": "MASCHINENPISTOLE",
	"weapon_laser": "LASER", "weapon_revolver": "REVOLVER"
}

# Runde 33: Pro-Map-Kurve (Mars/Jungel geben mehr XP+Gold -> mehr XP pro Level noetig)
# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - Tabellen behalten den Eintrag,
# er wird nur nie ausgewertet, weil active_map nie "jungle" sein kann.
const XP_CURVE_MULT := { "earth": 1.0, "mars": 1.7, "jungle": 2.1 }

# Runde 49c: Die Preise steigen, damit Gold knapp bleibt.
const SHOP_PRICE_MULT := { "earth": 1.45, "mars": 1.9, "jungle": 2.25 }

# Werfer-Gegner: gelbe Kugel in Player-Richtung
var _proj_sync_n: int = 0

# ============================================================
# Runde 50: LAN-DIAGNOSE
# Explizite Logzeilen mit [LAN] fuer die Fehlersuche. Jede Zeile
# nennt Rolle + Slot, damit man Host- und Client-Log direkt
# vergleichen kann.
# ============================================================
const LAN_DIAG := true

# Drossel fuer Logs, die pro Frame kommen wuerden
var _ldiag_t: Dictionary = {}

# ============================================================
# Runde 52: SHOP-DIAGNOSE
# Gleiches Prinzip wie [LAN]: jede Entscheidung im Shop wird
# geloggt, jeder Abbruch mit EXPLIZITEM Grund.
# ============================================================
const SHOP_DIAG := true

# ============================================================
# Runde 53: BOSS-/MONSTER-DIAGNOSE
# Jede Boss-Entscheidung wird geloggt: Spawn, HP, Tod, Banner,
# Texturen. Jede Ablehnung mit explizitem Grund.
# ============================================================
const BOSS_DIAG := true

# --- Biome (G4) -------------------------------------------------------------
# v1.42 (P9): Feste Maps bleiben in ihrem Biom. Die Reise-Map ERDE wechselt
# nur an Rundengrenzen und nur nach festem Plan - nie mitten in einer Welle,
# und nie, wenn die Jahreszeit auf "fest" steht.
const BIOME_PLAN_ROUNDS := [1, 6, 11, 16]

const BIOME_PLAN_IDS := ["meadow", "desert", "ice", "lava"]

var biome_changes: int = 0

# v1.42 (P10): Uebergangs-Flash beim Biomwechsel (abschaltbar)
var biome_flash_on: bool = true

var _biome_flash_layer: CanvasLayer = null

var _biome_flash_rect: ColorRect = null

# --- Punkt 4/5: Boss-Beschwörung, Golem-Verlangsamung, Kartengrenzen ---
const BOSS_MINIONS_MAX := 4

# --- Post-Processing (Shader) ---
# v1.74 (B): Drei waehlbare Varianten statt des alten Soft-Look-Schleiers.
#   aus     - keine Ebene (Standard bis zur Auswahl)
#   grading - Saettigung/Kontrast/Farbtiefe + leichte Vignette (1 Tap)
#   kontur  - Comic-Kontur an Kanten + Farbstufen (5 Taps)
#   korn    - Highlight-Glow + feines Filmkorn (5 Taps)
# Umschalten ohne Neustart: set_fx_variante("<name>").
const FX_VARIANTEN := ["aus", "grading", "kontur", "korn"]

# ============================================================
# Runde 67: Edelsteine, Umtausch und Kosmetik-Kisten
# ============================================================

const GEM_PACKAGES := [
	# v1.62: Kurs unveraendert 1 Diamant = 1 000 Gold. Damit ist die Holzkiste
	# (12 Diamanten) genau 12 000 Gold wert = 4 Runden Gold-Auszahlung.
	{ "gold": 1000, "gems": 1 },
	{ "gold": 10000, "gems": 12 },
]

# ============================================================
# Runde 49: Test-Hook (temporaer) - LAN-Sync pruefen
# ============================================================


var _prof: ProfileModule = null

var _seas: SeasonsModule = null

var _upg: UpgradesModule = null

var _waves: WavesModule = null

var _boss: BossesModule = null

var _spawn: SpawnApi = null

var _shopl: ShopLogic = null
