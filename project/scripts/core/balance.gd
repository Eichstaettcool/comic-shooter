class_name Balance
extends RefCounted

# ============================================================
# v1.56 — ZENTRALE ZAHLENQUELLE (Spec K1)
# ============================================================
# Alle Modi (ENDLOS, WELLEN+SHOP, RUNDEN) ziehen ihre Gegnerwerte aus DIESEM
# Modell. waves.gd / rounds.gd / game_manager.DIFFICULTY sind nur noch
# Adapter - sie halten keine eigenen Balancetabellen mehr.
#
# Leitidee (Spec K2): Schwierigkeit ist DRUCK PRO SEKUNDE relativ zur
# Spielerleistung, mit geplanten Erholungsfenstern (Saegezahn), nicht ein
# HP-Multiplikator.
#
#   druck()        = HP/s die auf den Spieler zukommen / spieler_dps()
#   ziel_druck()   = Soll-Kurve ueber die Zeit (je Modus + Stufe)
#   spieler_dps()  = Referenz-DPS der Startwaffe (Pistole 3 dmg / 0,4 s)
#   fehler_budget()= erlaubte Treffer in 60 s (Ziel-Erlebnis je Stufe)
#
# Belegzeilen (Pflicht laut Spec):
#   [BAL][MODELL] modus=... stufe=... druck=... ziel=... abweichung=...
#   [BAL][PHASE] art=anlauf|peak|erholung|boss dauer=... druck=...
#   [BAL][ERHOLUNG] spawn=0 gegner_aktiv=...
#   [BAL][MIX] rolle=hetzer anteil=... aktiv_max=...
#   [BAL][BOSS] art=mini|biom phase=1|2 ersetzt_peak=true adds=0 telegraph=2.0
#   [BAL][ANKER] art=levelup+heilung grund=hp_niedrig

const STUFEN := ["leicht", "normal", "schwer", "hardcore"]
const MODI := ["endlos", "wellen", "runden"]

# v1.59 (Spec A1): Endlos und Runden sind um 20 % haerter, Wellen bleibt die
# Referenz. Der Faktor wirkt auf den Soll-Druck, nicht auf einzelne Tabellen -
# damit gilt er automatisch fuer alle Stufen gleich.
static var MODUS_HAERTE: Dictionary = { "endlos": 2.30, "wellen": 1.00, "runden": 1.90 }

# MonsterType-Indizes (Spiegel von monster_ai.gd, Reihenfolge bindend)
const T_GREEN := 0
const T_RED := 1
const T_BLUE := 2
const T_PURPLE := 3
const T_YELLOW := 4
const T_PINK := 5
const T_ORANGE := 6

# ------------------------------------------------------------
# Das Modell. Jede Stufe unterscheidet sich in der STRUKTUR, nicht nur
# im Multiplikator (Fix gegen P5):
#   - Anlauf/Peak/Erholung sind unterschiedlich lang
#   - Hetzer-Limit und Schonfrist sind unterschiedlich
#   - Boss-Kadenz (erster Boss, Abstand) ist unterschiedlich
#   - Endlos-Druckkurve startet/endet anders und rampt anders schnell
# ------------------------------------------------------------
const MODELL := {
	"leicht": {
		"idx": 0, "hp": 0.85, "dmg": 0.75, "speed": 0.94, "hearts": 6, "coins": 1.25,
		"hit_ziel": 3.0, "preis": 0.90,
		# Endlos-Druckkurve: entspannt, aber nicht geschenkt
		"druck_start": 0.015, "druck_ende": 0.08, "druck_rampe": 720.0,
		# v1.63 (F1): zweite Rampe nach der ersten - +7 %/min bis zum Deckel
		"druck_ende_max": 0.32, "zweite_rampe": 0.07,
		"fenster": 3.2, "anlauf": 12.0, "peak": 15.0, "erholung": 11.0,
		"max_aktiv": 6, "min_aktiv": 2,
		"hetzer_pro": 8, "schon_gegner": 8.0, "schon_hetzer": 60.0,
		"mini_ab": 210.0, "mini_alle": 140.0, "boss_ab": 420.0, "boss_alle": 300.0,
		"boss_kampf": 28.0, "erholung_nach_boss": 8.0,
		"hp_wachstum": 0.045, "hp_deckel": 2.2,
		"anker_alle": 90.0, "anker_hp": 0.40,
		"wellen_hp": 1.15, "wellen_anzahl": 0.80,
		"runden_hp": 0.80, "runden_anzahl": 0.70,
	},
	"normal": {
		"idx": 1, "hp": 1.00, "dmg": 1.00, "speed": 1.00, "hearts": 5, "coins": 1.00,
		"hit_ziel": 5.5, "preis": 1.00,
		"druck_start": 0.030, "druck_ende": 0.20, "druck_rampe": 600.0,
		"druck_ende_max": 0.45, "zweite_rampe": 0.07,
		"fenster": 2.5, "anlauf": 10.0, "peak": 16.0, "erholung": 9.0,
		"max_aktiv": 8, "min_aktiv": 3,
		"hetzer_pro": 6, "schon_gegner": 6.0, "schon_hetzer": 60.0,
		"mini_ab": 150.0, "mini_alle": 110.0, "boss_ab": 300.0, "boss_alle": 210.0,
		"boss_kampf": 24.0, "erholung_nach_boss": 7.0,
		"hp_wachstum": 0.060, "hp_deckel": 3.2,
		"anker_alle": 90.0, "anker_hp": 0.40,
		"wellen_hp": 1.00, "wellen_anzahl": 1.00,
		"runden_hp": 1.00, "runden_anzahl": 1.00,
	},
	"schwer": {
		"idx": 2, "hp": 1.25, "dmg": 1.35, "speed": 1.08, "hearts": 4, "coins": 0.78,
		"hit_ziel": 10.0, "preis": 1.20,
		"druck_start": 0.05, "druck_ende": 0.18, "druck_rampe": 300.0,
		"druck_ende_max": 0.58, "zweite_rampe": 0.08,
		"fenster": 2.0, "anlauf": 7.0, "peak": 20.0, "erholung": 7.0,
		"max_aktiv": 12, "min_aktiv": 4,
		"hetzer_pro": 4, "schon_gegner": 5.0, "schon_hetzer": 30.0,
		"mini_ab": 90.0, "mini_alle": 70.0, "boss_ab": 180.0, "boss_alle": 140.0,
		"boss_kampf": 20.0, "erholung_nach_boss": 6.0,
		"hp_wachstum": 0.075, "hp_deckel": 4.0,
		"anker_alle": 120.0, "anker_hp": 0.30,
		"wellen_hp": 1.25, "wellen_anzahl": 0.95,
		"runden_hp": 1.25, "runden_anzahl": 1.15,
	},
	"hardcore": {
		"idx": 3, "hp": 1.45, "dmg": 1.70, "speed": 1.14, "hearts": 3, "coins": 0.58,
		"hit_ziel": 15.0, "preis": 1.35,
		"druck_start": 0.32, "druck_ende": 1.20, "druck_rampe": 120.0,
		"druck_ende_max": 1.90, "zweite_rampe": 0.06,
		"fenster": 1.6, "anlauf": 5.0, "peak": 24.0, "erholung": 5.0,
		"max_aktiv": 22, "min_aktiv": 5,
		"hetzer_pro": 3, "schon_gegner": 4.0, "schon_hetzer": 20.0,
		"mini_ab": 60.0, "mini_alle": 55.0, "boss_ab": 130.0, "boss_alle": 110.0,
		"boss_kampf": 16.0, "erholung_nach_boss": 6.0,
		"hp_wachstum": 0.090, "hp_deckel": 4.6,
		"anker_alle": 150.0, "anker_hp": 0.30,
		"wellen_hp": 1.50, "wellen_anzahl": 1.20,
		"runden_hp": 1.45, "runden_anzahl": 1.30,
	},
}

# ------------------------------------------------------------
# v1.69 (C1): EXTERNE TUNING-DATEI
# ------------------------------------------------------------
# project/balance.cfg (JSON) oder COMIC_BAL_FILE=<pfad> ueberschreibt die
# Werte aus MODELL sowie die Abschnitte boss / runden / schutz. Fehlt die
# Datei oder ist sie kaputt, gilt MODELL unveraendert (Log, kein Absturz).
# Belegzeilen:
#   [BAL][CONFIG] quelle=... schluessel=... ueberschrieben=[...]
#   [BAL][CONFIG][FEHLER] ... default=true
static var _cfg_geladen: bool = false
static var _ovr_mdl: Dictionary = {}
static var _ovr_data: Dictionary = {}
static var _cfg_log: String = "default"

# v1.69 (D1): Boss-HP aus der GEMESSENEN Spieler-DPS (nicht aus Endgame-Annahme)
static var BOSS_DPS_MIN: float = 4.0
static var BOSS_DPS_MAX: float = 60.0
static var MINI_FAKTOR: float = 0.55
# v1.69 (D2): Boss-Druck in RUNDEN (Ersatz-Anteil, Telegraph, Erholung)
static var RUNDEN_BOSS_ERSATZ: Dictionary = { "mini": 0.25, "biom": 0.40 }
static var RUNDEN_BOSS_TELEGRAPH: float = 2.0
static var RUNDEN_ERHOLUNG_NACH_BOSS: float = 6.0
static var RUNDEN_BOSS_GRUPPEN_STOPP: bool = true
# v1.69 (D3b): Karten-Normierung. Auf Mars/Dschungel/Elektro haben die
# Kartenmonster 6-22 HP und 2 Schaden, auf der Wiese 3 HP und 1 Schaden. Das
# Druckmodell rechnet mit MITTLERE_HP = 3,6 - ohne Normierung ist dieselbe
# Stufe auf "volt" also 3-4x schwerer als auf der Wiese (Messung: Anfänger-Bot
# stirbt auf volt in 14 s, auf der Wiese nach 4 min). KARTEN_NORM teilt die
# Spawn-RATE durch das Verhaeltnis Karten-HP / MITTLERE_HP.
static var KARTEN_NORM: bool = true

# v1.69 (D3): Unverwundbarkeit nach Treffer je Stufe (ms)
static var SCHUTZ_MS: Dictionary = { "leicht": 1400, "normal": 1100, "schwer": 850, "hardcore": 650 }


static func _cfg_pfad() -> String:
	var e: String = OS.get_environment("COMIC_BAL_FILE")
	if e != "":
		return e
	return "res://balance.cfg"


static func cfg_laden() -> void:
	if _cfg_geladen:
		return
	_cfg_geladen = true
	var pfad: String = _cfg_pfad()
	if not FileAccess.file_exists(pfad):
		_cfg_log = "default"
		print("[BAL][CONFIG] quelle=default datei=%s vorhanden=false" % pfad)
		return
	var f: FileAccess = FileAccess.open(pfad, FileAccess.READ)
	if f == null:
		_cfg_log = "default"
		print("[BAL][CONFIG][FEHLER] datei_nicht_lesbar pfad=%s default=true" % pfad)
		return
	var txt: String = f.get_as_text()
	f.close()
	var j: Variant = JSON.parse_string(txt)
	if typeof(j) != TYPE_DICTIONARY:
		_cfg_log = "default"
		print("[BAL][CONFIG][FEHLER] json_ungueltig pfad=%s default=true" % pfad)
		return
	var cfg: Dictionary = j
	var gesetzt: Array = []
	# 1) Stufen-Werte (MODELL): { "normal": { "hearts": 5, ... }, ... }
	var stufen_teil: Dictionary = cfg.get("stufen", {})
	for st in stufen_teil.keys():
		var k: String = str(st)
		if not MODELL.has(k):
			print("[BAL][CONFIG][FEHLER] unbekannte_stufe=%s ignoriert=true" % k)
			continue
		var eintrag: Dictionary = stufen_teil[st]
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var ziel: Dictionary = _ovr_mdl.get(k, {})
		for key in eintrag.keys():
			ziel[str(key)] = eintrag[key]
			gesetzt.append("%s.%s" % [k, str(key)])
		_ovr_mdl[k] = ziel
	# 2) Boss
	var b: Dictionary = cfg.get("boss", {})
	for key in b.keys():
		match str(key):
			"dps_min":
				BOSS_DPS_MIN = float(b[key]); gesetzt.append("boss.dps_min")
			"dps_max":
				BOSS_DPS_MAX = float(b[key]); gesetzt.append("boss.dps_max")
			"mini_faktor":
				MINI_FAKTOR = float(b[key]); gesetzt.append("boss.mini_faktor")
			"kill_ziel":
				var kz: Dictionary = b[key]
				for st2 in kz.keys():
					BOSS_KILL_ZIEL[str(st2)] = float(kz[st2])
					gesetzt.append("boss.kill_ziel.%s" % str(st2))
			_:
				print("[BAL][CONFIG][FEHLER] unbekannter_schluessel=boss.%s ignoriert=true" % str(key))
	# 3) Runden
	var r: Dictionary = cfg.get("runden", {})
	for key in r.keys():
		match str(key):
			"boss_ersatz_mini":
				RUNDEN_BOSS_ERSATZ["mini"] = float(r[key]); gesetzt.append("runden.boss_ersatz_mini")
			"boss_ersatz_biom":
				RUNDEN_BOSS_ERSATZ["biom"] = float(r[key]); gesetzt.append("runden.boss_ersatz_biom")
			"boss_telegraph":
				RUNDEN_BOSS_TELEGRAPH = float(r[key]); gesetzt.append("runden.boss_telegraph")
			"erholung_nach_boss":
				RUNDEN_ERHOLUNG_NACH_BOSS = float(r[key]); gesetzt.append("runden.erholung_nach_boss")
			"boss_gruppen_stopp":
				RUNDEN_BOSS_GRUPPEN_STOPP = bool(r[key]); gesetzt.append("runden.boss_gruppen_stopp")
			"modus_haerte":
				MODUS_HAERTE["runden"] = float(r[key]); gesetzt.append("runden.modus_haerte")
			_:
				print("[BAL][CONFIG][FEHLER] unbekannter_schluessel=runden.%s ignoriert=true" % str(key))
	# 4) Schutz (i-Frames)
	var s: Dictionary = cfg.get("schutz_ms", {})
	for key in s.keys():
		SCHUTZ_MS[str(key)] = int(s[key])
		gesetzt.append("schutz_ms.%s" % str(key))
	# 6) Karten-Normierung
	var k3: Dictionary = cfg.get("karten", {})
	for key in k3.keys():
		if str(key) == "norm":
			KARTEN_NORM = bool(k3[key])
			gesetzt.append("karten.norm")
		else:
			print("[BAL][CONFIG][FEHLER] unbekannter_schluessel=karten.%s ignoriert=true" % str(key))
	# 5) Endlos-Haerte
	var e2: Dictionary = cfg.get("endlos", {})
	for key in e2.keys():
		if str(key) == "modus_haerte":
			MODUS_HAERTE["endlos"] = float(e2[key])
			gesetzt.append("endlos.modus_haerte")
		else:
			print("[BAL][CONFIG][FEHLER] unbekannter_schluessel=endlos.%s ignoriert=true" % str(key))
	_ovr_data.clear()
	_cfg_log = pfad
	var liste: String = ", ".join(gesetzt)
	print("[BAL][CONFIG] quelle=%s schluessel=%d ueberschrieben=[%s]" % [pfad, gesetzt.size(), liste])


static func cfg_quelle() -> String:
	return _cfg_log


# Rollen (Spec K3). Reihenfolge bindend: 0=Laeufer 1=Hetzer 2=Anker 3=Stoerer
const ROLLEN := ["laeufer", "hetzer", "anker", "stoerer"]
const ROLLEN_QUOTE := {
	"leicht":   { "laeufer": 0.60, "hetzer": 0.20, "anker": 0.15, "stoerer": 0.05 },
	"normal":   { "laeufer": 0.50, "hetzer": 0.25, "anker": 0.20, "stoerer": 0.05 },
	"schwer":   { "laeufer": 0.40, "hetzer": 0.30, "anker": 0.22, "stoerer": 0.08 },
	"hardcore": { "laeufer": 0.30, "hetzer": 0.35, "anker": 0.25, "stoerer": 0.10 },
}

# Basis-HP je Typ (Spiegel monster_ai.type_stats - nur als Referenz fuer druck())
const TYP_HP := {
	0: 3, 1: 2, 2: 4, 3: 6, 4: 3, 5: 4, 6: 12,
	8: 5, 9: 16, 10: 5, 31: 6, 32: 14, 33: 9, 34: 3,
	# v1.59: Welt-Typen (Spiegel monster_ai.type_stats) - noetig, damit die
	# Runden-Uebersetzung die HP zwischen den Karten angleichen kann.
	11: 4, 12: 14, 15: 3, 16: 22, 13: 6, 14: 11, 17: 8, 18: 12,
	25: 6, 26: 16, 27: 10, 29: 22,
	# v1.78 (C): Mars-Bomber und die vier C2-Monster (Spiegel monster_ai.type_stats)
	35: 10, 36: 12, 37: 16, 38: 8, 39: 26,
	# v1.80: Volt-Typen
	40: 14, 41: 18, 42: 26, 43: 10, 44: 22,
}
const MITTLERE_HP := 3.6      # mix-gewichtete Basis-HP (Laeufer/Anker-Mittel)
const REF_DPS := 7.5          # Pistole: 3 Schaden / 0,4 s Schussfolge


# ============================================================
# Basisfunktionen (Spec K1: druck, ziel_druck, spieler_dps, fehler_budget)
# ============================================================

static func data(stufe: String) -> Dictionary:
	# v1.69 (C1): Werte aus balance.cfg ueberschreiben einzelne Schluessel.
	cfg_laden()
	var k: String = stufe if MODELL.has(stufe) else "normal"
	if _ovr_mdl.is_empty():
		return MODELL[k]
	if not _ovr_data.has(k):
		var d: Dictionary = (MODELL[k] as Dictionary).duplicate(true)
		var o: Dictionary = _ovr_mdl.get(k, {})
		for key in o.keys():
			d[key] = o[key]
		_ovr_data[k] = d
	return _ovr_data[k]


static func stufe_von_index(idx: int) -> String:
	return STUFEN[clampi(idx, 0, STUFEN.size() - 1)]


static func index_von_stufe(stufe: String) -> int:
	return int(data(stufe).get("idx", 1))


static func spieler_dps() -> float:
	return REF_DPS


static func fehler_budget(stufe: String) -> int:
	return int(round(float(data(stufe)["hit_ziel"])))


static func druck(anzahl: float, hp_mult: float, fenster: float, hp_basis: float = MITTLERE_HP) -> float:
	# Druck = (Gegner-HP * Anzahl) / Spawn-Fenster, normiert auf die Spieler-DPS
	if fenster <= 0.0:
		return 0.0
	return (float(anzahl) * float(hp_basis) * float(hp_mult)) / (fenster * spieler_dps())


static func rate_fuer_druck(ziel: float, hp_mult: float, hp_basis: float = MITTLERE_HP) -> float:
	# Gegner pro SEKUNDE fuer den Soll-Druck. Wichtig fuer kleine Druecke:
	# anzahl_fuer_druck() rundet auf mindestens 1 Gegner je Fenster und setzt
	# damit eine Untergrenze (1 Gegner / 2,5 s = 1,44 HP/s) - das war die
	# Ursache, warum "Druck senken" nichts bewirkt hat. Der Spawner arbeitet
	# deshalb mit diesem kontinuierlichen Budget.
	if hp_basis <= 0.0 or hp_mult <= 0.0:
		return 0.0
	return (float(ziel) * spieler_dps()) / (float(hp_basis) * float(hp_mult))


static func anzahl_fuer_druck(ziel: float, hp_mult: float, fenster: float, hp_basis: float = MITTLERE_HP) -> int:
	# Umkehrung von druck(): wie viele Gegner braucht es fuer den Soll-Druck?
	if hp_basis <= 0.0 or hp_mult <= 0.0:
		return 1
	var n: float = (float(ziel) * fenster * spieler_dps()) / (float(hp_basis) * float(hp_mult))
	return maxi(1, int(round(n)))


static func ziel_druck(modus: String, stufe: String, zeit_s: float) -> float:
	# Soll-Kurve. ENDLOS/WELLEN/RUNDEN haben unterschiedliche Anlaufphasen:
	# die Rampe startet erst nach der Schonfrist, damit der Anfang ruhig ist.
	var d: Dictionary = data(stufe)
	var start: float = float(d["druck_start"])
	var ende: float = float(d["druck_ende"])
	var rampe: float = maxf(1.0, float(d["druck_rampe"]))
	var schon: float = float(d["schon_gegner"])
	var t: float = maxf(0.0, float(zeit_s) - schon)
	var f: float = clampf(t / rampe, 0.0, 1.0)
	var z: float = lerpf(start, ende, f)
	# v1.63 (F1): Nach der ersten Rampe steigt der Druck weiter (+7 %/min vom
	# Endwert, gedeckelt bei druck_ende_max). Vorher sattigte er bei druck_ende
	# und die Spawn-Rate fiel mit wachsendem hp_mult - nach ~10 min lief der
	# Spieler in ein leeres Feld.
	if f >= 1.0:
		var deckel: float = float(d.get("druck_ende_max", ende))
		var zuwachs: float = ende * float(d.get("zweite_rampe", 0.07))
		z = minf(deckel, ende + zuwachs * (t - rampe) / 60.0)
	match modus:
		"runden":
			# Runden haben ihre eigene Progression (Rundenindex), hier nur Referenz
			z *= 0.85
		"wellen":
			z *= 0.95
	# v1.59 (A1): Modus-Haerte zuletzt, damit die Kurvenform erhalten bleibt
	z *= haerte(modus)
	return z


# ============================================================
# Wellen-/Runden-Kurven (Adapter-Ziele, ersetzen WAVE_BALANCE / ROUNDS.hp_mult)
# ============================================================

static func hp_mult(welle: int, stufe: String = "normal") -> float:
	# Spec K5: weiche Kurve 1 + 0.06*welle, hart gedeckelt (kein Exponentialwachstum)
	var d: Dictionary = data(stufe)
	var roh: float = 1.0 + float(d["hp_wachstum"]) * float(maxi(0, welle - 1))
	return minf(float(d["hp_deckel"]), roh) * float(d["hp"])


static func spd_mult(welle: int) -> float:
	# Tempodeckel 1.18 bleibt (v1.51) - darueber wird nicht gegangen
	return minf(1.18, 1.0 + 0.012 * float(maxi(0, welle - 1)))


static func dmg_mult(stufe: String) -> float:
	return float(data(stufe)["dmg"])


static func speed_mult(stufe: String) -> float:
	return float(data(stufe)["speed"])


static func hearts(stufe: String) -> int:
	return int(data(stufe)["hearts"])


static func coin_mult(stufe: String) -> float:
	return float(data(stufe)["coins"])


# ============================================================
# Rollen-Mix + Hetzer-Limit (Spec K3)
# ============================================================

static func rolle_von_type(t: int) -> String:
	# Rollen nach Spec K3. WICHTIG (Bug v1.56b): die Welt-Typen (Mars/Jungle/
	# Elektro) muessen EIGENE Rollen haben. Vorher waren 11..34 pauschal
	# "hetzer" - im Elektro-Pool gibt es damit keinen einzigen Laeufer/Anker,
	# also fiel der Spawner auf GREEN zurueck und die Elektro-Welt spawnte
	# nur gruene Wiesen-Monster.
	match t:
		0: return "laeufer"                       # GREEN
		1, 5: return "hetzer"                     # RED, PINK
		2, 3, 6: return "anker"                   # BLUE, PURPLE, ORANGE
		4, 31: return "stoerer"                  # YELLOW, SPORENBRUT
		# v1.59 (C4): BURROWER ist mit 95 px/s ein Laeufer, kein Stoerer. Vorher
		# war GREEN auf der Wiese der EINZIGE Laeufer - dadurch 55 % Anteil und
		# das Gefuehl "immer dasselbe Monster".
		8: return "laeufer"                      # BURROWER    95 px/s
		# Mars
		11: return "laeufer"                      # MARS_ALIEN   72 px/s
		12: return "anker"                        # MARS_ROVER   46 px/s
		15: return "hetzer"                       # MARS_DRONE  132 px/s kamikaze
		16: return "anker"                        # MARS_GUARD
		# Jungle
		13: return "laeufer"                      # ROBO_APE     78 px/s
		17: return "hetzer"                       # ROBO_TIGER
		18: return "anker"                        # VINE_TRAP    steht
		14: return "stoerer"                      # BIG_FLOWER   steht, spuckt
		# Elektro
		25: return "hetzer"                       # VOLT_DRONE   120 px/s
		26: return "laeufer"                      # VOLT_TROOPER  78 px/s
		27: return "hetzer"                       # VOLT_SPIDER  105 px/s
		29: return "stoerer"                      # VOLT_SPOOLER  52 px/s, Salve
		35: return "stoerer"   # v1.78: MARS_BOMBER wirft aus 220-460 px
		36: return "laeufer"   # v1.78: MARS_WURM 52 px/s
		37: return "anker"     # v1.78: MARS_POLYP steht und zieht
		38: return "stoerer"   # v1.78: MARS_ZIELER Fernkaempfer
		39: return "anker"     # v1.78: MARS_TITAN 38 px/s, schwer
		# v1.80: Volt-Typen
		40: return "hetzer"                      # VOLT_GRINDER    96 px/s
		41: return "anker"                       # VOLT_KONDENSATOR steht, laedt
		42: return "anker"                       # VOLT_WAECHTER   54 px/s, Schild
		43: return "hetzer"                      # VOLT_GEIST      110 px/s
		44: return "stoerer"                     # VOLT_UEBERLADER 44 px/s, markiert
	# Alles andere (inkl. Bosse/Minis) gilt als Anker - Bosse werden ohnehin
	# nicht aus dem Pool gezogen (siehe ist_boss_typ()).
	return "anker"


# v1.59 (D4c): Schaden je Typ. Wird bei der Runden-Uebersetzung auf den
# Plandwert gesetzt, sonst schickt Volt mit VOLT_TROOPER (2 Schaden) doppelt so
# harte Gegner wie die Wiese mit GREEN (1 Schaden) - Runde 1 war dort toedlich.
const TYP_DMG := {
	0: 1, 1: 1, 2: 1, 3: 2, 4: 1, 5: 1, 6: 1,
	8: 1, 9: 1, 10: 1, 31: 1, 32: 2, 33: 0, 34: 1,
	11: 1, 12: 2, 15: 2, 16: 2, 13: 1, 14: 1, 17: 1, 18: 2,
	25: 2, 26: 2, 27: 2, 29: 3,
	35: 2, 36: 1, 37: 1, 38: 2, 39: 2,
	40: 1, 41: 2, 42: 2, 43: 1, 44: 2,
}


# v1.61 (A3): Welche Typen schiessen? (monster_ai setzt dort `ranged = true`.)
const FERNKAMPF := [4, 10, 11, 13, 14, 26, 29, 35, 38, 41, 44]   # v1.81: +Kondensator

static func ist_fernkaempfer(t: int) -> bool:
	return int(t) in FERNKAMPF


static func basis_dmg(t: int) -> int:
	return int(TYP_DMG.get(int(t), 1))


static func basis_hp(t: int) -> float:
	return float(TYP_HP.get(int(t), MITTLERE_HP))


static func ist_boss_typ(t: int) -> bool:
	# Bosse/Mini-Bosse duerfen NICHT als normaler Wellengegner erscheinen.
	return t == 7 or t == 19 or t == 20 or t == 21 or t == 22 or t == 23 \
		or t == 24 or t == 28 or t == 30


static func quote(stufe: String, rolle: String) -> float:
	return float(ROLLEN_QUOTE.get(stufe, ROLLEN_QUOTE["normal"]).get(rolle, 0.0))


static func hetzer_max(aktiv: int, stufe: String) -> int:
	# Nie mehr als 1 Hetzer je N Gegner (HARDCORE 1 je 3)
	var pro: int = maxi(1, int(data(stufe).get("hetzer_pro", 6)))
	return maxi(1, int(ceil(float(maxi(1, aktiv)) / float(pro))))


static func typen_fuer_rolle(rolle: String, verfuegbar: Array) -> Array:
	var out: Array = []
	for t in verfuegbar:
		if rolle_von_type(int(t)) == rolle:
			out.append(int(t))
	return out


static func rolle_waehlen(stufe: String, mix_gewicht: Dictionary, aktiv_hetzer: int, aktiv: int) -> String:
	# Waehlt die Rolle fuer den naechsten Gegner. Das Hetzer-Limit wird HART
	# eingehalten (Hauptgrund fuer "sofort tot" laut Spec).
	var limit: int = hetzer_max(aktiv, stufe)
	if aktiv_hetzer >= limit:
		mix_gewicht = mix_gewicht.duplicate()
		mix_gewicht["hetzer"] = 0.0
		var summe: float = 0.0
		for r in ROLLEN:
			summe += float(mix_gewicht.get(r, 0.0))
		if summe <= 0.0:
			return "laeufer"
	var roll: float = randf()
	var acc: float = 0.0
	for r in ROLLEN:
		acc += float(mix_gewicht.get(r, 0.0))
		if roll <= acc:
			return r
	return "laeufer"


static func mix_gewichte(stufe: String) -> Dictionary:
	var out: Dictionary = {}
	for r in ROLLEN:
		out[r] = quote(stufe, r)
	return out


# ============================================================
# Phasen (Spec K2: Saegezahn)
# ============================================================

static func phase_laenge(stufe: String, art: String) -> float:
	var d: Dictionary = data(stufe)
	match art:
		"anlauf": return float(d["anlauf"])
		"peak": return float(d["peak"])
		"erholung": return float(d["erholung"])
		"boss": return float(d["boss_kampf"])
	return 8.0


static func naechste_phase(art: String) -> String:
	match art:
		"anlauf": return "peak"
		"peak": return "erholung"
		"erholung": return "anlauf"
		"boss": return "erholung"
	return "anlauf"


static func fenster(stufe: String) -> float:
	return float(data(stufe)["fenster"])


static var _dichte_ovr: bool = false
static var _ovr_max: int = -1
static var _ovr_min: int = -2

static func _dichte_ovr_lade() -> void:
	# Diagnose (nur Messlaeufe): COMIC_BAL_MAXAKTIV / COMIC_BAL_MINAKTIV
	# ueberschreiben die Dichtewerte, damit sich "alt gegen neu" mit demselben
	# Bot messen laesst.
	if _dichte_ovr:
		return
	_dichte_ovr = true
	var em: String = OS.get_environment("COMIC_BAL_MAXAKTIV")
	if em != "":
		_ovr_max = int(em)
	var en: String = OS.get_environment("COMIC_BAL_MINAKTIV")
	if en != "":
		_ovr_min = int(en)


static func max_aktiv_zeit(stufe: String, zeit_s: float) -> int:
	# v1.63 (F2): +1 je 3 Minuten, Deckel +4 ueber den Stufenwert.
	var basis: int = max_aktiv(stufe)
	return basis + clampi(int(float(zeit_s) / 180.0), 0, 4)


static func max_aktiv(stufe: String) -> int:
	_dichte_ovr_lade()
	if _ovr_max > 0:
		return _ovr_max
	return int(data(stufe)["max_aktiv"])


static func min_aktiv(stufe: String) -> int:
	# v1.59 (Spec B3): Untergrenze der Gegner im Feld. Faellt der Bestand
	# darunter, wird sofort nachgelegt - auch im Erholungsfenster. Sonst muss
	# der Spieler ueber die Karte laufen und Gegner suchen.
	_dichte_ovr_lade()
	if _ovr_min >= 0:
		return _ovr_min
	return int(data(stufe).get("min_aktiv", 2))


static var _haerte_override: float = -1.0
static var _haerte_gelesen: bool = false

static func haerte(modus: String) -> float:
	# Diagnose-Haken (nur fuer Messlaeufe): COMIC_BAL_HAERTE=0.95 ueberschreibt
	# den Faktor, damit sich die Wirkung ohne Codeaenderung messen laesst.
	if not _haerte_gelesen:
		_haerte_gelesen = true
		var e: String = OS.get_environment("COMIC_BAL_HAERTE")
		if e != "":
			_haerte_override = float(e)
			print("[BAL][HAERTE] override=%.2f (COMIC_BAL_HAERTE)" % _haerte_override)
	if _haerte_override > 0.0:
		return _haerte_override
	return float(MODUS_HAERTE.get(modus, 1.0))


static func runden_faktor() -> float:
	# v1.59 (A2): Gesamt-Haerte der Runden (Auftrag: Faktor 3 gegen v1.58).
	return float(MODUS_HAERTE["runden"])


static func runden_hp_faktor() -> float:
	# Aufgeteilt, weil Runden-Haerte sonst DOPPELT wirkt (Anzahl x HP):
	# sqrt(3) auf die HP ...
	return sqrt(runden_faktor())


static func runden_count_faktor() -> float:
	# ... und sqrt(3) auf die Gegnerzahl. Produkt = Gesamt-Haerte.
	return sqrt(runden_faktor())


# ============================================================
# Endlos: Schonfrist, Rettungsanker, Boss-Kadenz (Spec K5)
# ============================================================

static func schonfrist_gegner(stufe: String) -> float:
	return float(data(stufe)["schon_gegner"])


static func schonfrist_hetzer(stufe: String) -> float:
	return float(data(stufe)["schon_hetzer"])


static func anker_intervall(stufe: String) -> float:
	return float(data(stufe)["anker_alle"])


static func anker_schwelle(stufe: String) -> float:
	return float(data(stufe)["anker_hp"])


static func mini_boss_faellig(stufe: String, t_s: float) -> bool:
	var d: Dictionary = data(stufe)
	var ab: float = float(d["mini_ab"])
	var alle: float = float(d["mini_alle"])
	if t_s < ab:
		return false
	return fmod(t_s - ab, alle) < 0.5 or t_s < ab + 0.5


static func boss_faellig(stufe: String, t_s: float) -> bool:
	var d: Dictionary = data(stufe)
	var ab: float = float(d["boss_ab"])
	var alle: float = float(d["boss_alle"])
	if t_s < ab:
		return false
	return fmod(t_s - ab, alle) < 0.5 or t_s < ab + 0.5


static func erholung_nach_boss(stufe: String) -> float:
	return float(data(stufe)["erholung_nach_boss"])


# ============================================================
# Wellen-Modus: Boss-Takt (ersetzt Runde 16 "jede 5.")
# ============================================================

static func boss_due(t: float, stufe: String, mini_naechste: float, boss_naechste: float,
		boss_alle_override: float = -1.0) -> Dictionary:
	# v1.61: Die Kadenz-Regel steht ab jetzt HIER und wird vom Spawner und vom
	# Pruef-Gate gemeinsam benutzt (testbar statt "Glueckslauf").
	# WICHTIG: der grosse Boss hat Vorrang. Stand der Mini zuerst, verschluckte
	# er bei jedem gemeinsamen Termin den Biom-Boss (v1.59-Fehler, X-B86).
	if t >= boss_naechste:
		var alle: float = boss_alle_override if boss_alle_override > 0.0 else float(data(stufe)["boss_alle"])
		return { "art": "biom", "boss_naechste": boss_naechste + alle, "mini_naechste": mini_naechste }
	if t >= mini_naechste:
		return { "art": "mini", "boss_naechste": boss_naechste,
			"mini_naechste": mini_naechste + float(data(stufe)["mini_alle"]) }
	return { "art": "", "boss_naechste": boss_naechste, "mini_naechste": mini_naechste }


static func boss_plan(stufe: String, bis_s: float) -> Array:
	# Simuliert die Kadenz ohne Spiel - fuer das Pruef-Gate.
	var mini: float = float(data(stufe)["mini_ab"])
	var boss: float = float(data(stufe)["boss_ab"])
	var out: Array = []
	var t: float = 0.0
	while t <= bis_s:
		t += 0.5
		var r: Dictionary = boss_due(t, stufe, mini, boss)
		if str(r["art"]) != "":
			out.append({ "t": t, "art": str(r["art"]) })
		mini = float(r["mini_naechste"])
		boss = float(r["boss_naechste"])
	return out


static func boss_welle(welle: int) -> bool:
	return welle >= 5 and welle % 5 == 0


static func riesen_welle(welle: int) -> bool:
	return welle >= 10 and welle % 10 == 0


# ============================================================
# Oekonomie: Shop-Guthaben an den Druck koppeln (Spec K6)
# ============================================================

const SHOP_K := 9.0        # Guthaben = k * druck_peak
const SHOP_MIN := 24

static func shop_guthaben(druck_peak: float, boss: bool = false) -> int:
	var g: float = SHOP_K * maxf(0.2, float(druck_peak))
	if boss:
		g *= 2.0
	return maxi(SHOP_MIN, int(round(g)))


static func shop_verhaeltnis(guthaben: int, druck_peak: float) -> float:
	if druck_peak <= 0.0:
		return 0.0
	return float(guthaben) / (SHOP_K * druck_peak)


# ============================================================
# Diagnose: eine Tabellenzeile pro Modus x Stufe
# ============================================================

static func modell_zeile(modus: String, stufe: String) -> String:
	var d: Dictionary = data(stufe)
	var t_probe: Array = [0.0, 60.0, 180.0, 300.0]
	var teile: Array = []
	for t in t_probe:
		teile.append("t%.0f=%.2f" % [float(t), ziel_druck(modus, stufe, float(t))])
	return "[BAL][MODELL] modus=%s stufe=%s ziel(%s) haerte=%.2f hit_ziel=%.1f hearts=%d hp=%.2f dmg=%.2f spd=%.2f hetzer_pro=%d max_aktiv=%d min_aktiv=%d erholung=%.0f" % [
		modus, stufe, ", ".join(teile), haerte(modus), float(d["hit_ziel"]), int(d["hearts"]),
		float(d["hp"]), float(d["dmg"]), float(d["speed"]),
		int(d["hetzer_pro"]), int(d["max_aktiv"]), int(d.get("min_aktiv", 0)), float(d["erholung"])]


# ============================================================
# Boss-HP aus der Spielerleistung (Spec K4: "Boss-Kampf = Peak")
# ============================================================
# Vorher hatte ein Mini-Boss 125 Basis-HP und ein Riese 230 - unabhaengig
# davon, wie viel Schaden der Spieler macht. Ein Anfaenger (gemessen ca.
# 1,7 DPS effektiv) brauchte damit 70-140 s gegen einen Boss, der ihn
# gleichzeitig jagt: sicherer Tod. Jetzt gilt:
#   Boss-HP = Referenz-DPS * Ziel-Killzeit (je Stufe)
# Ziel-Killzeiten aus Spec 3.3 (RUNDEN, Spalte "Boss-Kill-Zeit").
static var BOSS_KILL_ZIEL: Dictionary = { "leicht": 16.0, "normal": 24.0, "schwer": 34.0, "hardcore": 44.0 }
# v1.63 (H1): Referenz-DPS ist die SPAETE Spielerleistung, nicht die Startpistole.
# Vorher 2,6 (Anfaenger-DPS) -> Biom-Boss 62 HP, mit Revolver legendaer (35 DPS)
# in 1,8 s tot. Jetzt 45 DPS (Revolver legendaer + ein Schaden-Upgrade):
#   normal: 45 * 24 s = 1080 HP
const BOSS_REF_DPS := 45.0
const RIESE_FAKTOR := 1.7


static func boss_kill_ziel(stufe: String) -> float:
	return float(BOSS_KILL_ZIEL.get(stufe, 24.0))


static func boss_hp(stufe: String, riese: bool = false) -> int:
	var hp: float = BOSS_REF_DPS * boss_kill_ziel(stufe)
	if riese:
		hp *= RIESE_FAKTOR
	return maxi(20, int(round(hp)))


static func mini_hp(stufe: String) -> int:
	# Mini-Boss = "Erholungsfenster mit Ziel" (K4). Messung v1.56: ein
	# Anfaenger braucht fuer 42 HP rund 25 s und stirbt dabei (der Mini-Boss
	# jagt ihn mit 100 px/s).
	# v1.69 (D1): Faktor als Stellschraube (MINI_FAKTOR), nicht mehr hart 0.55.
	cfg_laden()
	return maxi(10, int(round(BOSS_REF_DPS * boss_kill_ziel(stufe) * MINI_FAKTOR)))


# ============================================================
# v1.69 (D1) — Boss-HP aus der GEMESSENEN Spieler-DPS
# ============================================================
# Problem bis v1.68: die Boss-HP hing an BOSS_REF_DPS = 45 (Revolver legendaer
# + Schadens-Upgrade, also Endgame). Ein Spieler mit Pistole/common macht
# ~2-5 DPS -> derselbe Boss braucht 200-500 s. Genau das ist "der Boss ist
# nicht zu schaffen".
#
# Loesung: die HP richten sich nach dem, was der Spieler in diesem Run
# tatsaechlich austeilt (rollierendes Fenster, game_manager.spieler_dps_gemessen).
# Damit ist die Killzeit fuer jeden Spieler gleich (Ziel-Killzeit der Stufe),
# und die Herausforderung liegt im Ueberleben, nicht in einem DPS-Check.
# Untergrenze BOSS_DPS_MIN verhindert 0-HP-Bosse (AFK), Obergrenze
# BOSS_DPS_MAX verhindert HP-Schwaemme bei Extrem-Builds.

static func boss_hp_dps(dps: float, stufe: String, riese: bool = false) -> int:
	cfg_laden()
	var d: float = clampf(float(dps), BOSS_DPS_MIN, BOSS_DPS_MAX)
	var hp: float = d * boss_kill_ziel(stufe)
	if riese:
		hp *= RIESE_FAKTOR
	return maxi(20, int(round(hp)))


static func mini_hp_dps(dps: float, stufe: String) -> int:
	cfg_laden()
	var d: float = clampf(float(dps), BOSS_DPS_MIN, BOSS_DPS_MAX)
	return maxi(10, int(round(d * boss_kill_ziel(stufe) * MINI_FAKTOR)))


static func killzeit(hp: float, dps: float) -> float:
	if dps <= 0.01:
		return 999.9
	return float(hp) / float(dps)


# ============================================================
# v1.69 (D3) — Unverwundbarkeit nach Treffer je Stufe
# ============================================================
# Vorher 600 ms fuer alle Stufen. Mit 0,6 s kosten eine Traube Gegner und ein
# Boss mehrere Herzen in Sekunden - der Anfangsbereich ist damit nicht
# "anspruchsvoll", sondern unvermittelbar (Messung: LEICHT, Anfänger-Bot,
# 6 Treffer in 21,6 s). Auf leichten Stufen laenger, auf harten kuerzer.

static func iframe_ms(stufe: String) -> int:
	cfg_laden()
	return int(SCHUTZ_MS.get(stufe, 1100))


static func schutz_fuer_modus(game_mode: int, round_stufe: String, endlos_stufe: String) -> String:
	# Welche Stufe bestimmt den Schutz? RUNDEN -> Rundenstufe, sonst Endlos-Stufe
	if game_mode == 2:
		match str(round_stufe):
			"leicht": return "leicht"
			"hart", "schwer": return "schwer"
			"hardcore": return "hardcore"
		return "normal"
	return endlos_stufe


static var MINI_SPEED: Dictionary = { "leicht": 58.0, "normal": 64.0, "schwer": 80.0, "hardcore": 95.0 }


static func mini_speed(stufe: String) -> float:
	return float(MINI_SPEED.get(stufe, 84.0))
