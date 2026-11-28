# volt_felder.gd - v1.81
# Karten-Interaktionen der Elektro-Welt (Konzept scratch/volt_kampagne.md, Abschnitt 3).
# Wird nur auf der Volt-Karte aufgebaut. Drei Dinge:
#   1. Stromschienen - betreten gibt Tempo, kostet aber Leben
#   2. Generatoren   - zerstoerbar; faellt der letzte, wird es dunkel
#   3. Schaltschrank - einmal je Run: Schienen aus (sicher) oder scharf (doppelt)
extends Node2D

const SCHIENE_TEMPO := 1.30        # Faktor auf das Spielertempo
const FUNKE_SKRIPT = preload("res://scripts/systems/volt_funke.gd")
const PULS_TEMPO := 7.0            # Geschwindigkeit des Energie-Pulses
var _segmente: Array = []
var _glut: Array = []
var _draw_gemeldet: bool = false          # alle Schienen-Sprites fuer den Puls
var _auf_schiene: bool = false     # fuer den Tempowechsel
var _basis_mult: float = 1.0       # Tempo vor dem Betreten (Upgrades bleiben erhalten)
const SCHIENE_TAKT := 1.2          # Sekunden zwischen zwei Schadenspunkten
const GEN_HP := 6                  # Schuesse bis ein Generator faellt
const BLACKOUT_DAUER := 20.0
const SCHRANK_DAUER := 15.0

# v1.82 (A1): Generatoren werden jetzt WIRKLICH gebaut. Vier Stueck stehen auf
# handgeprueften Positionen um den Spielerspawn, abseits der drei Schienen, der
# vier Blitzableiter und des Schaltschranks. Ein StaticBody2D je Generator
# haelt Spieler und Gegner auf und ist in der Gruppe "volt_generator", damit
# das Geschoss ihn treffen kann (vorher gab es weder Knoten noch Trefferpfad).
const GEN_ANZAHL := 4
const GEN_TEX := "volt_generator"
const GEN_RADIUS := 26.0
const GEN_OFFSETS := [
	Vector2(260.0, -100.0),
	Vector2(-270.0, -40.0),
	Vector2(-50.0, 290.0),
	Vector2(100.0, -280.0),
]
const SCHRANK_OFFSET := Vector2(360.0, 60.0)
const SCHRANK_TEX := "volt_schaltschrank"

# v1.81 (D2): Blitzableiter. Vier Stuecke stehen im Umkreis der Kartenmitte.
# Sie fangen eine eingehende Attacke ab, wenn der Spieler hinter ihnen steht.
const ABLEITER_ANZAHL := 4         # Stueck pro Karte
const ABLEITER_RADIUS := 90.0      # Fang-Radius um den Ableiter (px)
const ABLEITER_LADUNG_ZEIT := 2.0  # Sekunden: laden ODER entladen
const ABLEITER_LADUNG_MIN := 0.3   # ab hier faengt der Ableiter
const ABLEITER_MIN_R := 200.0      # min. Abstand zur Kartenmitte (px)
const ABLEITER_MAX_R := 450.0      # max. Abstand zur Kartenmitte (px)
const ABLEITER_TEX := "volt_blitzableiter"
# Notnagel-Texturquelle: wenn der TextureManager-Autoload nicht erreichbar
# ist (z. B. im Headless-Diag), wird die Textur direkt erzeugt.
const GEN_VOLT := preload("res://scripts/texture/gen_volt_objekte.gd")

var gm_ref: Node = null
var tile_size: int = 32
var karte: Node2D = null
# v1.81: Die Grafiken haengen in der Spielebene (ysort), NICHT unter dem
# MapGenerator - dort wurden sie trotz 149 sichtbarer Kinder nicht gezeichnet.
var _ebene: Node = null

var generatoren: Array = []        # [{ "pos": Vector2, "hp": int, "sprite": Sprite2D }]
# v1.81 (D2): [{ "pos": Vector2, "sprite": Sprite2D, "ladung": float }]
var ableiter: Array = []
var schienen: Array = []           # [Rect2] in Weltkoordinaten
var schrank_pos: Vector2 = Vector2.ZERO
var schrank_benutzt: bool = false
var _schrank_abgelehnt_gemeldet: bool = false
# v1.81 (D3): Faktor fuer Monster-Ladezeiten im Blackout (1.0 = normal)
var monster_ladung: float = 1.0
const SICHT_BLACKOUT := 240.0

var _schienen_scharf: bool = false
var _schienen_aus_bis: float = 0.0
var _blackout_bis: float = 0.0
var _schaden_takt: float = 0.0
var _zeit: float = 0.0

# v1.81 (D2): Selbsttest-Zustand (nur mit COMIC_VOLT_SELBSTTEST=1 genutzt)
var _selbst_phase: int = 0
var _selbst_ziel: Vector2 = Vector2.ZERO


func _eltern() -> Node:
	# v1.81: Grafiken in die Spielebene haengen (unter dem MapGenerator wurden
	# 149 sichtbare Kinder nicht gezeichnet).
	if _ebene != null and is_instance_valid(_ebene):
		return _ebene
	return self


func setup(host: Node, karte_node: Node2D, tsize: int, ebene: Node = null) -> void:
	_ebene = ebene
	gm_ref = host
	karte = karte_node
	tile_size = tsize
	print("[VOLT][FELDER] aufbau=true")


func bauen(karte_groesse: Vector2i) -> void:
	# Alles relativ zur Karte, damit es auf jeder Groesse sitzt.
	abraeumen()
	var w: float = float(karte_groesse.x * tile_size)
	var h: float = float(karte_groesse.y * tile_size)
	if w < 400.0 or h < 400.0:
		print("[VOLT][FELDER] abbruch grund=karte_zu_klein %dx%d" % [int(w), int(h)])
		return

	# --- Stromschienen: drei Laengsbahnen mit Abstand ---
	# v1.81: Die Schienen duerfen NICHT durch den Startpunkt laufen - der Spieler
	# spawnt in der Kartenmitte und verlor sonst ab der ersten Sekunde Leben.
	# Deshalb liegen sie bei 22 / 64 / 82 % der Hoehe, die Mitte bleibt frei.
	# v1.81: Die Schienen liegen als drei kurze Bahnen UM den Startpunkt.
	# Vorher liefen sie bei 22/64/82 % der Kartenhoehe quer ueber die ganze Karte -
	# davon war im ersten Bild keine einzige zu sehen.
	var mitte_s := Vector2(w * 0.5, h * 0.5)
	var bretter: Array = [
		Rect2(mitte_s + Vector2(-420, -190), Vector2(420.0, 26.0)),
		Rect2(mitte_s + Vector2(0, 190), Vector2(420.0, 26.0)),
		Rect2(mitte_s + Vector2(-210, -260), Vector2(26.0, 150.0)),
	]
	for i in range(bretter.size()):
		var r: Rect2 = bretter[i]
		schienen.append(r)
		print("[VOLT][SCHIENE] bau=%d rect=%s" % [i, str(r)])

	# --- Blitzableiter (D2): vier Stuecke im Umkreis der Kartenmitte ---
	_ableiter_bauen(mitte_s)

	# --- v1.82 (A1/A4): Generatoren und Schaltschrank ---
	# Vorher standen hier nur Schienen und Ableiter: `generatoren` blieb leer,
	# `schrank_pos` blieb Vector2.ZERO, damit waren Blackout und Schalter
	# unerreichbar.
	_generatoren_bauen(mitte_s)
	_schrank_bauen(mitte_s)


func _ableiter_bauen(mitte: Vector2) -> void:
	# v1.81 (D2): Vier Blitzableiter stehen 200-450 px um die Kartenmitte.
	# Sie sind reine Sicht-Objekte (keine Kollision) und dienen als Deckung:
	# steht der Spieler hinter einem von ihnen, faengt der Ableiter eine
	# eingehende Attacke ab (siehe ableiter_schutz()).
	# Die Winkel/Radien sind fest gewaehlt, damit jede Karte dasselbe Bild
	# zeigt, der Ableiter nicht auf einer Stromschiene steht und alle vier
	# im Kamerabild liegen (Kamera zeigt ca. 1000 x 560 px um den Spieler,
	# also max. +/- 500 px waagerecht und +/- 280 px senkrecht).
	var muster: Array = [
		{"w": 10.0, "r": 430.0},
		{"w": 170.0, "r": 390.0},
		{"w": 245.0, "r": 250.0},
		{"w": 295.0, "r": 190.0},
	]
	var tex: Texture2D = _ableiter_textur()
	for i in range(muster.size()):
		var m: Dictionary = muster[i]
		var winkel: float = deg_to_rad(float(m["w"]))
		var rad: float = float(m["r"])
		rad = clampf(rad, ABLEITER_MIN_R, ABLEITER_MAX_R)
		var pos: Vector2 = mitte + Vector2(cos(winkel), sin(winkel)) * rad
		var sp := Sprite2D.new()
		sp.name = "Ableiter%d" % (i + 1)
		if tex != null and tex.get_width() > 0:
			sp.texture = tex
		else:
			# Notnagel: weisser Block, damit der Ableiter IMMER zu sehen ist.
			sp.texture = _weiss()
			sp.modulate = Color(0.58, 0.66, 0.80, 1.0)
			sp.scale = Vector2(64.0, 96.0)
		sp.centered = false
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Fuss auf den Boden: der Knoten sitzt auf "pos" (fuer die Tiefen-
		# Sortierung wichtig), die Textur wird 32 px links / 96 px hoch
		# versetzt (Textur ist 64x96 px).
		sp.offset = Vector2(-32.0, -96.0)
		sp.position = pos
		_eltern().add_child(sp)
		var basis: Color = sp.modulate
		ableiter.append({
			"pos": pos, "sprite": sp, "ladung": 0.0, "sperr": 0.0,
			"basis": basis,
		})
	print("[VOLT][ABLEITER] gebaut=%d radius=%d" % [
		ableiter.size(), int(ABLEITER_RADIUS)])


func _ableiter_textur() -> Texture2D:
	# v1.81 (D2): Die Blitzableiter-Textur holen. Der TextureManager-Autoload
	# ist im normalen Spiel vorhanden; im Headless-Diag (wo Autoloads beim
	# --script-Aufruf fehlen) wird die Textur direkt aus dem Generator
	# erzeugt - das Ergebnis ist dieselbe 64x96-Textur.
	var tm := get_node_or_null("/root/TextureManager")
	if tm != null and tm.has_method("get_texture"):
		var t: Texture2D = tm.call("get_texture", ABLEITER_TEX)
		if t != null and t.get_width() > 0:
			return t
	var alle: Dictionary = GEN_VOLT.alle()
	if alle.has(ABLEITER_TEX):
		var t2: Texture2D = alle[ABLEITER_TEX]
		return t2
	return null


# ------------------------------------------------------------
# v1.82 (A1) — Generatoren bauen
# ------------------------------------------------------------
func _generatoren_bauen(mitte: Vector2) -> void:
	var tex: Texture2D = _objekt_textur(GEN_TEX)
	var abstand_min: float = 9999.0
	for i in range(GEN_ANZAHL):
		var pos: Vector2 = mitte + GEN_OFFSETS[i]
		# Kollision: der Generator ist Deckung und Hindernis.
		var body := StaticBody2D.new()
		body.name = "Generator%d" % (i + 1)
		body.position = pos
		body.collision_layer = 1
		body.collision_mask = 0
		body.add_to_group("volt_generator")
		body.set_meta("volt_gen_idx", i)
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = GEN_RADIUS
		shape.shape = circle
		shape.position = Vector2(0.0, -18.0)
		body.add_child(shape)
		# Sicht: 128-px-Textur auf 64 px, Fuss auf pos (Y-Sortierung stimmt dann).
		var sp := Sprite2D.new()
		sp.name = "Gehaeuse"
		if tex != null:
			sp.texture = tex
			sp.scale = Vector2(0.5, 0.5)
		else:
			sp.texture = _weiss()
			sp.scale = Vector2(56.0, 72.0)
			sp.modulate = Color(0.62, 0.68, 0.82)
		sp.position = Vector2(0.0, -32.0)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		body.add_child(sp)
		_eltern().add_child(body)
		var d: float = _abstand_schienen(pos)
		abstand_min = minf(abstand_min, d)
		generatoren.append({
			"pos": pos, "hp": GEN_HP, "body": body, "area": body,
			"sprite": sp, "kern": sp, "idx": i,
		})
		print("[VOLT][GEN] bau=%d pos=%s hp=%d abstand_schiene=%.0f" % [
			i + 1, str(pos.round()), GEN_HP, d])
	print("[VOLT][GEN] bau=%d hp=%d radius=%.0f abstand_schiene_min=%.0f" % [
		generatoren.size(), GEN_HP, GEN_RADIUS, abstand_min])


# ------------------------------------------------------------
# v1.82 (A4) — Schaltschrank bauen
# ------------------------------------------------------------
func _schrank_bauen(mitte: Vector2) -> void:
	schrank_pos = mitte + SCHRANK_OFFSET
	var tex: Texture2D = _objekt_textur(SCHRANK_TEX)
	var sp := Sprite2D.new()
	sp.name = "Schaltschrank"
	if tex != null:
		sp.texture = tex
		sp.scale = Vector2(0.6, 0.6)
	else:
		sp.texture = _weiss()
		sp.scale = Vector2(44.0, 58.0)
		sp.modulate = Color(0.78, 0.70, 0.32)
	sp.position = schrank_pos - Vector2(0.0, 30.0)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_eltern().add_child(sp)
	print("[VOLT][SCHRANK] bau=true pos=%s tex=%s" % [
		str(schrank_pos.round()), "ja" if tex != null else "notnagel"])


func _objekt_textur(key: String) -> Texture2D:
	# Textur ueber den TextureManager; im Headless-Diag direkt aus dem Generator.
	var tm := get_node_or_null("/root/TextureManager")
	if tm != null and tm.has_method("get_texture"):
		var t: Texture2D = tm.call("get_texture", key)
		if t != null and t.get_width() > 0:
			return t
	var alle: Dictionary = GEN_VOLT.alle()
	if alle.has(key):
		return alle[key]
	return null


func _abstand_schienen(p: Vector2) -> float:
	# Kuerzester Abstand von p zu einer Schiene (0 = steht auf der Schiene).
	var d_min: float = 9999.0
	for r in schienen:
		var rr: Rect2 = r as Rect2
		var cx: float = clampf(p.x, rr.position.x, rr.position.x + rr.size.x)
		var cy: float = clampf(p.y, rr.position.y, rr.position.y + rr.size.y)
		d_min = minf(d_min, p.distance_to(Vector2(cx, cy)))
	return d_min


func _rechteck(pos: Vector2, groesse: Vector2, farbe: Color, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _weiss()
	s.centered = false
	s.modulate = farbe
	s.scale = groesse
	s.position = pos
	s.z_index = z
	return s


func _weiss() -> ImageTexture:
	var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)


func abraeumen() -> void:
	for g in generatoren:
		var a = g.get("area", null)
		if a != null and is_instance_valid(a):
			a.queue_free()
	# v1.81 (D2): Die Ableiter-Sprites haengen in der Spielebene (ysort),
	# nicht in diesem Knoten - deshalb hier einzeln freigeben.
	for ab in ableiter:
		var sp = ab.get("sprite", null)
		if sp != null and is_instance_valid(sp):
			sp.queue_free()
	ableiter.clear()
	for c in get_children():
		c.queue_free()
	generatoren.clear()
	schienen.clear()
	schrank_benutzt = false
	_schienen_scharf = false


func _draw() -> void:
	# v1.81 (D3): Sichtbegrenzung im Blackout. Ein sehr dick gezeichneter Ring
	# (Radius 240 + 1000) deckt alles ausserhalb des 240-px-Kreises ab, ohne
	# Shader oder zweite Ebene.
	if _blackout_bis > 0.0 and gm_ref != null:
		var pl0 = gm_ref.get("player")
		if pl0 != null and is_instance_valid(pl0):
			var pp: Vector2 = (pl0 as Node2D).global_position - global_position
			draw_arc(pp, SICHT_BLACKOUT + 500.0, 0.0, TAU, 48, Color(0.02, 0.02, 0.05, 0.92), 1000.0)
	if not _draw_gemeldet:
		_draw_gemeldet = true
		print("[VOLT][DRAW] aufgerufen schienen=%d visible=%s typ0=%s" % [
			schienen.size(), str(visible), str(typeof(schienen[0]) if schienen.size() > 0 else -1)])
	# v1.81: Die Schienen werden DIREKT gezeichnet. Als Sprite2D in der
	# Spielebene waren sie trotz 149 sichtbarer Kinder nicht zu sehen.
	var puls: float = 0.5 + 0.5 * sin(_zeit * 4.0)
	for r in schienen:
		var rr: Rect2 = r as Rect2
		# Leuchtband
		draw_rect(rr.grow(6.0), Color(1.0, 0.80, 0.20, 0.16 + 0.14 * puls), true)
		# Schienenkoerper
		draw_rect(rr, Color(0.44, 0.48, 0.62, 0.95), true)
		# zwei Leiter
		draw_rect(Rect2(rr.position + Vector2(0, 3), Vector2(rr.size.x, 5)), Color(1.0, 0.86, 0.25, 0.95))
		draw_rect(Rect2(rr.position + Vector2(0, rr.size.y - 8), Vector2(rr.size.x, 5)), Color(1.0, 0.86, 0.25, 0.95))
		# Energiepunkte, die wandern
		var abstand: float = 96.0
		var lauf: float = fmod(_zeit * 120.0, abstand)
		var x: float = rr.position.x + lauf
		while x < rr.position.x + rr.size.x - 12.0:
			draw_circle(Vector2(x, rr.position.y + rr.size.y * 0.5), 5.0,
				Color(1.0, 0.96, 0.60, 0.95))
			x += abstand
		# Kontur
		draw_rect(rr, Color(0.10, 0.10, 0.16, 0.9), false, 2.0)

	# v1.82 (A4): Puls-Ring am Fuss jedes lebenden Generators. Das Gehaeuse
	# allein war farbgleich mit dem Boden (DeltaL 0,00) - der Ring macht den
	# Generator auf einen Blick sichtbar, auch im Blackout.
	for g in generatoren:
		if int(g.get("hp", 0)) <= 0:
			continue
		var gp: Vector2 = to_local(g["pos"] as Vector2)
		var pul_g: float = 0.5 + 0.5 * sin(_zeit * 3.2)
		draw_arc(gp + Vector2(0.0, -6.0), 30.0 + 3.0 * pul_g, 0.0, TAU, 24,
			Color(1.0, 0.86, 0.28, 0.30 + 0.28 * pul_g), 2.0, true)

	# v1.81 (D2): Cyan-Ring um die Spitze eines GELADENEN Blitzableiters.
	# Die Spitze liegt bei y = -79 ueber dem Fuss (Textur 64x96).
	for a in ableiter:
		var lad: float = float(a.get("ladung", 0.0))
		if lad <= 0.0:
			continue
		var ap: Vector2 = a["pos"]
		var spitze: Vector2 = to_local(ap + Vector2(0.0, -88.0))
		var puls_ab: float = 0.5 + 0.5 * sin(_zeit * 9.0)
		draw_arc(spitze, 11.0 + 4.0 * puls_ab, 0.0, TAU, 20,
			Color(0.35, 0.95, 1.0, 0.35 + 0.55 * lad), 2.0, true)
		draw_circle(spitze, 3.5 + 1.5 * puls_ab, Color(0.75, 1.0, 1.0, 0.55 * lad))


func _process(delta: float) -> void:
	if gm_ref == null or not is_instance_valid(gm_ref):
		return
	_zeit += delta
	queue_redraw()
	var pl = gm_ref.get("player")
	if pl == null or not is_instance_valid(pl):
		return
	var p: Vector2 = (pl as Node2D).global_position

	# --- Stromschienen ---
	# v1.81: Der Energie-Puls laeuft sichtbar ueber die Schienen, damit man
	# schon von weitem sieht, dass die Bahn etwas tut.
	if not _segmente.is_empty():
		for i in range(_segmente.size()):
			var sp = _segmente[i]
			if sp != null and is_instance_valid(sp):
				var phase: float = _zeit * PULS_TEMPO - float(i) * 0.45
				var welle: float = 0.5 + 0.5 * sin(phase)
				sp.modulate = Color(2.10, 1.95, 1.35) * (0.95 + 0.35 * welle)
	if not _glut.is_empty():
		for g in _glut:
			if g != null and is_instance_valid(g):
				var w2: float = 0.5 + 0.5 * sin(_zeit * 4.0)
				(g as CanvasItem).modulate = Color(1.0, 1.0, 1.0, 0.75 + 0.25 * w2)

	if _zeit >= _schienen_aus_bis:
		if _auf_schiene:
			# Schienen wurden abgeschaltet, waehrend der Spieler draufstand
			_auf_schiene = false
			if pl.get("speed_mult") != null:
				pl.set("speed_mult", _basis_mult)
			print("[VOLT][SCHIENE] betritt=false grund=abgeschaltet")
		var auf_schiene: bool = false
		for r in schienen:
			if (r as Rect2).has_point(p):
				auf_schiene = true
				break
		# Tempowechsel EINMAL setzen statt jeden Frame die velocity zu multiplizieren
		# (vorher multipliziert, aber der Player-Controller ueberschreibt sie jeden
		# Frame - deshalb war der Effekt im Spiel nicht spuerbar).
		if auf_schiene != _auf_schiene:
			_auf_schiene = auf_schiene
			if pl.get("speed_mult") != null:
				# Basiswert merken, damit dauerhafte Tempo-Upgrades nicht verloren gehen
				if auf_schiene:
					_basis_mult = float(pl.get("speed_mult"))
					pl.set("speed_mult", _basis_mult * SCHIENE_TEMPO)
				else:
					pl.set("speed_mult", _basis_mult)
			print("[VOLT][SCHIENE] betritt=%s speed_mult=%.2f" % [
				str(auf_schiene), SCHIENE_TEMPO if auf_schiene else 1.0])
			if auf_schiene:
				var f = FUNKE_SKRIPT.new()
				f.position = p
				_eltern().add_child(f)
				if gm_ref.get("ui_manager") != null:
					gm_ref.get("ui_manager").call("show_banner", "STROM! +30% TEMPO", Color(1.0, 0.9, 0.4))
		if auf_schiene:
			_schaden_takt -= delta
			if _schaden_takt <= 0.0:
				_schaden_takt = SCHIENE_TAKT if not _schienen_scharf else SCHIENE_TAKT * 0.5
				gm_ref.call("_on_monster_damage_player", 1)
				var f2 = FUNKE_SKRIPT.new()
				f2.position = p
				_eltern().add_child(f2)
				print("[VOLT][SCHIENE] treffer=1 scharf=%s" % str(_schienen_scharf))
		if not auf_schiene and pl.get("speed_mult") != null:
			# sicher zuruecksetzen, falls ein Zustandswechsel dazwischenkam
			if float(pl.get("speed_mult")) > 1.0 and _zeit >= _schienen_aus_bis:
				pl.set("speed_mult", 1.0)

	# --- Blitzableiter (D2): Ladung, Ableiter faengt eingehende Attacken ---
	# Steht der Spieler im Fang-Radius (90 px), ist der Ableiter voll geladen
	# (Ladung 1.0) und kann eine Attacke abfangen. Nach einem Fang ist die
	# Ladung verbraucht - der Ableiter braucht ABLEITER_LADUNG_ZEIT (2 s),
	# bis er wieder einsatzbereit ist. verlaesst der Spieler den Radius,
	# baut sich die Ladung ueber dieselben 2 s ab.
	if not ableiter.is_empty():
		for a in ableiter:
			var lad: float = float(a.get("ladung", 0.0))
			var sperr: float = float(a.get("sperr", 0.0))
			var ap: Vector2 = a["pos"]
			var ab: float = p.distance_to(ap)
			if sperr > 0.0:
				# Ladung wurde verbraucht - der Ableiter braucht 2 s,
				# bis er wieder faengt.
				sperr = maxf(0.0, sperr - delta)
				a["sperr"] = sperr
				lad = 0.0
			elif ab <= ABLEITER_RADIUS:
				# Spieler steht hinter dem Ableiter -> voll geladen
				lad = 1.0
			else:
				# Ladung baut sich ueber 2 s ab
				lad = maxf(0.0, lad - delta / ABLEITER_LADUNG_ZEIT)
			a["ladung"] = lad
			var sp = a.get("sprite", null)
			if sp != null and is_instance_valid(sp):
				var basis: Color = a.get("basis", Color(1, 1, 1, 1))
				(sp as Sprite2D).modulate = basis * (1.0 + 0.55 * lad)

	# --- D4: Schaltschrank mit ausdruecklicher WAHL ---
	# Einmal je Run. Zwei Modi: Schienen AUS (sicher) oder SCHARF (doppelter
	# Schaden, halber Takt) - je 15 s. Der Hinweis nennt beide Wege.
	if p.distance_to(schrank_pos) < 70.0 and not schrank_benutzt:
		if gm_ref.get("ui_manager") != null:
			var uim0 = gm_ref.get("ui_manager")
			if uim0.has_method("show_hint"):
				uim0.call("show_hint", "[F] SCHALTER: AUS  /  [E] SCHARF")
		if Input.is_key_pressed(KEY_F):
			_schalte_schrank("aus")
		elif Input.is_action_just_pressed("ui_accept"):
			_schalte_schrank("scharf")
	elif schrank_benutzt and p.distance_to(schrank_pos) < 70.0:
		# Zweite Benutzung im selben Run wird abgelehnt (einmal je Run)
		if Input.is_key_pressed(KEY_F) or Input.is_action_just_pressed("ui_accept"):
			if not _schrank_abgelehnt_gemeldet:
				_schrank_abgelehnt_gemeldet = true
				print("[VOLT][SCHRANK] abgelehnt grund=schon_genutzt")

	# --- Blackout zuruecknehmen ---
	if _blackout_bis > 0.0 and _zeit >= _blackout_bis:
		_blackout_bis = 0.0
		var cm = get_tree().root.find_children("*", "CanvasModulate", true, false)
		if cm.size() > 0:
			(cm[0] as CanvasModulate).color = Color(1, 1, 1, 1)
		monster_ladung = 1.0
		print("[VOLT][GEN] blackout=false monster_ladung=1.00")

	# --- Selbsttest: nur aktiv mit COMIC_VOLT_SELBSTTEST=1 ---
	# Belegt, dass ableiter_schutz() eine Attacke wirklich abfaengt.
	# COMIC_VOLT_RING=1 laesst den Spieler nur hinter dem Ableiter stehen
	# (ohne Fang) - damit bleibt der cyanfarbene Ring sichtbar.
	if OS.get_environment("COMIC_VOLT_SELBSTTEST") != "" \
			or OS.get_environment("COMIC_VOLT_RING") != "":
		_selbsttest(p)


func _selbsttest(p: Vector2) -> void:
	# v1.81 (D2): Beweislauf fuer den Blitzableiter. Phase 1 stellt den
	# Spieler hinter den naechsten Ableiter, Phase 2 ruft ableiter_schutz()
	# auf und meldet, ob der Schaden unterdrueckt wurde.
	# Mit COMIC_VOLT_RING=1 wird nicht gefangen - der Ableiter bleibt geladen
	# und sein cyanfarbener Ring bleibt sichtbar (Screenshot-Beleg).
	var nur_ring: bool = OS.get_environment("COMIC_VOLT_RING") != ""
	if ableiter.is_empty():
		return
	var pl = gm_ref.get("player")
	if pl == null or not is_instance_valid(pl):
		return
	if _selbst_phase == 0:
		var best: Dictionary = {}
		var bd: float = 999999.0
		for a in ableiter:
			var d: float = p.distance_to(a["pos"])
			if d < bd:
				bd = d
				best = a
		if best.is_empty():
			return
		_selbst_ziel = (best["pos"] as Vector2) + Vector2(0.0, 40.0)
		_selbst_phase = 1
		print("[VOLT][SELBSTTEST] phase=1 ziel=%s" % str(_selbst_ziel))
		return
	if _selbst_phase == 1:
		# Spieler jeden Frame zurueck setzen, damit der Ableiter laedt
		(pl as Node2D).global_position = _selbst_ziel
		var l1: float = 0.0
		for a in ableiter:
			l1 = maxf(l1, float(a.get("ladung", 0.0)))
		if l1 > ABLEITER_LADUNG_MIN:
			_selbst_phase = 2
		return
	if _selbst_phase == 2:
		var lad: float = 0.0
		for a in ableiter:
			lad = maxf(lad, float(a.get("ladung", 0.0)))
		if lad <= ABLEITER_LADUNG_MIN:
			(pl as Node2D).global_position = _selbst_ziel
			return
		if nur_ring:
			# Nicht fangen - der Ableiter bleibt geladen (Ring sichtbar)
			(pl as Node2D).global_position = _selbst_ziel
			_selbst_phase = 3
			print("[VOLT][SELBSTTEST] phase=2 ladung=%.2f ring=true" % lad)
			return
		var res: bool = ableiter_schutz()
		print("[VOLT][SELBSTTEST] phase=2 ladung=%.2f schutz=%s" % [lad, str(res)])
		_selbst_phase = 3
	if _selbst_phase == 3:
		# Spieler bleibt hinter dem Ableiter stehen - so laedt er wieder
		# und der cyanfarbene Ring bleibt sichtbar (Screenshot-Beleg).
		(pl as Node2D).global_position = _selbst_ziel


func generator_treffer(area: Node) -> void:
	# Wird vom Trefferpfad der Geschosse gerufen (Gruppe volt_generator).
	# v1.82 (A2): Der Treffer kommt als StaticBody2D herein (der fruehere
	# Vergleich gegen "area" lief ins Leere, weil es keinen Knoten gab).
	for g in generatoren:
		if g.get("body", null) == area or g.get("area", null) == area:
			g["hp"] = int(g["hp"]) - 1
			var kern = g.get("kern", null)
			if kern != null and is_instance_valid(kern):
				(kern as Sprite2D).modulate = Color(1.0, 0.4 + 0.05 * float(g["hp"]), 0.2)
			print("[VOLT][GEN] treffer hp=%d von=%d" % [int(g["hp"]), GEN_HP])
			if int(g["hp"]) <= 0:
				_generator_faellt(g)
			return


func _schalte_schrank(modus: String) -> void:
	# v1.81 (D4): AUS = Schienen sicher (kein Schaden) fuer 15 s,
	# SCHARF = doppelter Schaden / halber Takt fuer 15 s.
	schrank_benutzt = true
	if modus == "aus":
		_schienen_scharf = false
		_schienen_aus_bis = _zeit + SCHRANK_DAUER
		print("[VOLT][SCHRANK] modus=aus dauer=%.0f" % SCHRANK_DAUER)
	else:
		_schienen_scharf = true
		_schienen_aus_bis = 0.0
		print("[VOLT][SCHRANK] modus=scharf dauer=%.0f" % SCHRANK_DAUER)
	if gm_ref.get("ui_manager") != null:
		gm_ref.get("ui_manager").call("show_banner",
			"SCHIENEN AUS - 15 s SICHER" if modus == "aus" else "SCHIENEN SCHARF - DOPPELTER SCHADEN",
			Color(0.45, 0.85, 1.0) if modus == "aus" else Color(1.0, 0.8, 0.3))


func _generator_faellt(g: Dictionary) -> void:
	var kern = g.get("kern", null)
	if kern != null and is_instance_valid(kern):
		(kern as Sprite2D).modulate = Color(0.10, 0.10, 0.12)
	# v1.82 (A2): Der zerstoerte Generator ist kein Hindernis mehr - sonst
	# blockiert eine unsichtbare Wand den Weg.
	var body = g.get("body", null)
	if body != null and is_instance_valid(body):
		(body as StaticBody2D).collision_layer = 0
		g["body"] = null
	var lebend: int = 0
	for x in generatoren:
		if int(x["hp"]) > 0:
			lebend += 1
	print("[VOLT][GEN] zerstoert=%d lebend=%d" % [int(g.get("idx", 0)) + 1, lebend])
	if lebend == 0:
		_blackout_bis = _zeit + BLACKOUT_DAUER
		var cm = get_tree().root.find_children("*", "CanvasModulate", true, false)
		if cm.size() > 0:
			(cm[0] as CanvasModulate).color = Color(0.42, 0.42, 0.55, 1.0)
		# v1.81 (D3): Monsterfaehigkeiten laden nur noch mit 60 %, die Sicht
		# faellt auf 240 px, die Schienen sind aus.
		monster_ladung = 0.60
		_schienen_scharf = false
		_schienen_aus_bis = _zeit + BLACKOUT_DAUER
		print("[VOLT][GEN] zerstoert=%d/%d blackout=true dauer=%.0f sicht=%.0f monster_ladung=%.2f" % [
			generatoren.size(), generatoren.size(), BLACKOUT_DAUER, SICHT_BLACKOUT, monster_ladung])
		if gm_ref.has_method("boss_heilung_durch_generator"):
			gm_ref.call("boss_heilung_durch_generator")
		if gm_ref.get("ui_manager") != null:
			gm_ref.get("ui_manager").call("show_banner", "BLACKOUT - SICHT 240 px", Color(0.5, 0.55, 0.8))


func ableiter_schutz() -> bool:
	# v1.81 (D2): Vom Kopf (game_manager) VOR dem Spielerschaden aufzurufen.
	# Liefert true, wenn ein geladener Blitzableiter die Attacke abfaengt -
	# der Schaden wird dann fuer diesen Frame unterdrueckt. Die Ladung des
	# Ableiters wird dabei verbraucht (Sperre 2 s bis zum naechsten Fang).
	if gm_ref == null or not is_instance_valid(gm_ref):
		return false
	if ableiter.is_empty():
		return false
	var pl = gm_ref.get("player")
	if pl == null or not is_instance_valid(pl):
		return false
	var p: Vector2 = (pl as Node2D).global_position
	for a in ableiter:
		var lad: float = float(a.get("ladung", 0.0))
		if lad <= ABLEITER_LADUNG_MIN:
			continue
		var ap: Vector2 = a["pos"]
		var ab: float = p.distance_to(ap)
		if ab > ABLEITER_RADIUS:
			continue
		# Gefangen: Ladung verbrauchen, Ableiter 2 s sperren
		a["ladung"] = 0.0
		a["sperr"] = ABLEITER_LADUNG_ZEIT
		print("[VOLT][ABLEITER] faengt=true abstand=%d ladung=%.2f" % [
			int(round(ab)), lad])
		return true
	return false


func bericht() -> String:
	return "schienen=%d generatoren=%d ableiter=%d schrank_benutzt=%s scharf=%s" % [
		schienen.size(), generatoren.size(), ableiter.size(),
		str(schrank_benutzt), str(_schienen_scharf)]
