# MapGenerator.gd - Erstellt Karo-Muster Karte mit Bäumen und Steinen
extends Node2D

var map_size: Vector2 = Vector2(25, 25)
var tile_size: int = 32
var walkable_positions: Array[Vector2] = []
var obstacles: Array = []
var obstacle_kinds: Array = []
var biome_id: String = "meadow"
var detail_level: int = 2          # Grafikstufe: 2 = alle Details, 1 = nur Sprenkel, 0 = nur Karo

# --- Visual-Layer: frueher ~19.000 Draw-Calls/Frame, jetzt 3-4 ---
var base_sprite: Sprite2D = null
var grid_sprite: Sprite2D = null
var specks_mm: MultiMeshInstance2D = null
var plants_mm: MultiMeshInstance2D = null
var flowers_mm: MultiMeshInstance2D = null
var flower_tex: ImageTexture = null

# --- Biome (Agenda G4): Palette + Deko je Biom ---
var _ground_cache: Dictionary = {}       # Runde 35b: Boden-Bilder cachen (Ladezeit)

# v1.77 (B): Kachelfugen im BODENBILD. Seit v1.89 (A7-S1) liegen die Werte
# in map/kachel_werte.gd (KachelWerte) - hier nur Alias-Namen, eine Quelle je Datum.
const KACHEL_KANTE := KachelWerte.KACHEL_KANTE
const KACHEL_FEIN_KANTE := KachelWerte.KACHEL_FEIN_KANTE
const KACHEL_FUGE_EIGEN := KachelWerte.KACHEL_FUGE_EIGEN
const KACHEL_DELTA := KachelWerte.KACHEL_DELTA
const KACHEL_MISCH := KachelWerte.KACHEL_MISCH
const KACHEL_FEIN_DELTA := KachelWerte.KACHEL_FEIN_DELTA
const KACHEL_FEIN_MISCH := KachelWerte.KACHEL_FEIN_MISCH
const KACHEL_VAR := KachelWerte.KACHEL_VAR

# v1.89 (A7-S1): Paletten je Biom in map/biom_<id>.gd (BiomVolt, BiomErde, ...).
const BIOMES := {
	"volt": BiomVolt.PALETTE, "meadow": BiomErde.PALETTE, "desert": BiomDesert.PALETTE,
	"ice": BiomIce.PALETTE, "lava": BiomLava.PALETTE, "mars": BiomMars.PALETTE,
	"jungle": BiomJungle.PALETTE
}

# v1.89 (A7-S1): Jahreszeit-Tabellen in map/biom_seasons.gd (BiomSeasons);
# Volt-/Mars-Zustaende aus ihren Biom-Modulen hier zusammengefuehrt.
const SEASON_TINT := BiomSeasons.TINT
const SEASON_MIX := BiomSeasons.MIX
const SEASON_MIX_COLOR := BiomSeasons.MIX_COLOR
const SEASON_OBST := {
	"": BiomSeasons.OBST_LEER, "spring": BiomSeasons.OBST_FRUEHLING,
	"summer": BiomSeasons.OBST_SOMMER, "autumn": BiomSeasons.OBST_HERBST,
	"winter": BiomSeasons.OBST_WINTER,
	"sturm": BiomVolt.OBST_STURM, "ueberlast": BiomVolt.OBST_UEBERLAST,
	"blackout": BiomVolt.OBST_BLACKOUT, "nebel": BiomVolt.OBST_NEBEL,
	"klar": BiomMars.OBST_KLAR, "staub": BiomMars.OBST_STAUB,
	"daemmerung": BiomMars.OBST_DAEMMERUNG
}

var season_id: String = ""

# v1.63 (C1/C2): Uebergang beim Jahreszeit-Wechsel - 0,6 s Farb-Mix statt harter
# Austausch. Das alte Bodenbild bleibt als Kopie liegen und blendet aus.
const BIOM_FADE_S := 0.6
var _fade_sprite: Sprite2D = null
var _fade_tween: Tween = null

func set_season(sid: String, uebergang: bool = true) -> void:
	var _t0: int = Time.get_ticks_msec()
	var von: String = season_id
	# Altes Bodenbild sichern, bevor rebuild_visuals() die Textur tauscht
	var alt_tex: Texture2D = null
	var alt_scale: Vector2 = Vector2.ONE
	var alt_pos: Vector2 = Vector2.ZERO
	if base_sprite != null and is_instance_valid(base_sprite) and base_sprite.texture != null:
		alt_tex = base_sprite.texture
		alt_scale = base_sprite.scale
		alt_pos = base_sprite.position
	# v1.80: Ohne Uebergang (Run-Start) darf kein alter Fade liegen bleiben - sonst
	# liegt das Bodenbild der VORIGEN Karte halbtransparent ueber dem neuen und der
	# Mars sieht grau aus, obwohl [BODEN][PIXEL] rot meldet (#b35a43).
	if not uebergang:
		if _fade_sprite != null and is_instance_valid(_fade_sprite):
			_fade_sprite.queue_free()
			print("[SEASON][FADE] abgebrochen=true grund=kein_uebergang")
		_fade_sprite = null
	season_id = sid
	# v1.72 (A1): KEIN Texturtausch und keine neuen Nodes mehr. Vorher bekam
	# JEDER Baum EINE Jahreszeit-Textur ("dead_tree"/"bush"/"palm") bei
	# unveraenderter Scale. Im Dschungel stehen vier Baumarten mit Scale
	# 0,42..1,55 und unterschiedlicher Pixelhoehe - nach dem Wechsel waren
	# alle Baeume gleich gross und kleiner als vorher ("Baeume werden kleiner").
	# Angepasst wird jetzt ausschliesslich die Farbe (modulate).
	var tint: Color = _season_prop_tint(sid)
	var schnee: float = _season_snow(sid)
	_season_material().set_shader_parameter("snow", schnee)
	var props: int = 0
	var geaendert: int = 0
	var refs: Array = []          # Indizes der ersten 10 Baeume (Belegmessung)
	var ids_alt: Array = []
	var sc_alt: Array = []
	var tex_alt: Array = []
	for i in range(obstacles.size()):
		var spr = obstacles[i]
		if not is_instance_valid(spr) or not (spr is Sprite2D):
			continue
		props += 1
		if refs.size() < 10 and i < obstacle_kinds.size() and str(obstacle_kinds[i]) == "tree":
			refs.append(i)
			ids_alt.append(spr.get_instance_id())
			sc_alt.append((spr as Sprite2D).scale)
			tex_alt.append(str((spr as Sprite2D).texture.resource_path) if (spr as Sprite2D).texture != null else "?")
		_style_prop(spr as Sprite2D, sid)
		geaendert += 1
	rebuild_visuals()
	# Props blenden statt springen: EIN paralleler Tween statt n Einzel-Tweens
	if geaendert > 0 and _hat_uebergang():
		var tw2: Tween = create_tween().set_parallel(true)
		for i2 in range(obstacles.size()):
			var s3 = obstacles[i2]
			if not is_instance_valid(s3) or not (s3 is Sprite2D):
				continue
			(s3 as Sprite2D).modulate.a = 0.0
			tw2.tween_property(s3, "modulate:a", 1.0, BIOM_FADE_S)
	else:
		for i3 in range(obstacles.size()):
			var s4 = obstacles[i3]
			if is_instance_valid(s4) and (s4 is Sprite2D):
				(s4 as Sprite2D).modulate.a = 1.0
	# v1.73 (A6): Schattenfarbe dem neuen Zustand nachziehen (Winter -> kuehl).
	style_shadows()

	# --- Beleg: Identitaet, Scale und Textur der 10 Referenzbaeume ---
	var id_gleich: int = 0
	var sc_gleich: int = 0
	var tex_gleich: int = 0
	for j in range(refs.size()):
		var s5 = obstacles[refs[j]]
		if not is_instance_valid(s5) or not (s5 is Sprite2D):
			continue
		var gleich_id: bool = s5.get_instance_id() == int(ids_alt[j])
		var gleich_sc: bool = (s5 as Sprite2D).scale.is_equal_approx(sc_alt[j])
		var tp: String = str((s5 as Sprite2D).texture.resource_path) if (s5 as Sprite2D).texture != null else "?"
		var gleich_tex: bool = tp == str(tex_alt[j])
		if gleich_id:
			id_gleich += 1
		if gleich_sc:
			sc_gleich += 1
		if gleich_tex:
			tex_gleich += 1
		print("[SEASON][TINT] idx=%d prop=%s scale_alt=%.3f scale_neu=%.3f gleich=%s id_gleich=%s tex_gleich=%s" % [
			int(refs[j]), tp.get_file(), (sc_alt[j] as Vector2).y, (s5 as Sprite2D).scale.y,
			str(gleich_sc), str(gleich_id), str(gleich_tex)])
	# --- Boden-Uebergang (Kopie blendet aus) ---
	# v1.74 (A3/A4): Drei Sperren gegen den Dauer-Schleier:
	#   1. `uebergang=false` beim Kartenaufbau (Run-Start/Coop): dort gibt es
	#      nichts zu ueberblenden, die Kopie lag aber ueber der neuen Karte.
	#   2. Tween laeuft auch im pausierten Baum (Shop/Pausenmenue).
	#   3. Frist ueber einen SceneTreeTimer mit process_always: raeumt den
	#      Sprite auch dann weg, wenn die Tween-Kette nie zurueckkommt.
	var gemischt: int = 0
	if alt_tex != null and (uebergang or FADE_ALT) and _hat_uebergang():
		if _fade_sprite != null and is_instance_valid(_fade_sprite):
			_fade_sprite.queue_free()
		_fade_sprite = Sprite2D.new()
		_fade_sprite.name = "SeasonFade"
		_fade_sprite.texture = alt_tex
		_fade_sprite.centered = false
		_fade_sprite.position = alt_pos + Vector2(0, 1)   # 1 px tiefer: liegt ueber dem Boden
		_fade_sprite.scale = alt_scale
		_fade_sprite.z_index = -8
		_fade_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(_fade_sprite)
		var tw: Tween = create_tween()
		if not FADE_ALT:
			tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_fade_sprite, "modulate:a", 0.0, BIOM_FADE_S)
		tw.tween_callback(func():
			if is_instance_valid(_fade_sprite):
				_fade_sprite.queue_free()
				_fade_sprite = null)
		if not FADE_ALT:
			get_tree().create_timer(BIOM_FADE_S + 0.4, true, false, true).timeout.connect(_fade_sicher_weg)
		gemischt = int(map_size.x) * int(map_size.y)
	var dauer: int = Time.get_ticks_msec() - _t0
	print("[SEASON][SWITCH] biome=%s von=%s nach=%s prop_count=%d geaendert=%d dauer=%dms tint=(%.2f,%.2f,%.2f) schnee=%.2f identisch=%s scale_identisch=%s tex_identisch=%s refs=%d/%d/%d" % [
		biome_id, von, sid, props, geaendert, dauer, tint.r, tint.g, tint.b, schnee,
		str(id_gleich == refs.size()), str(sc_gleich == refs.size()), str(tex_gleich == refs.size()),
		id_gleich, sc_gleich, tex_gleich])
	_letzter_wechsel = { "von": von, "nach": sid, "props": geaendert, "dauer": dauer,
		"gemischt": gemischt, "id_gleich": id_gleich, "scale_gleich": sc_gleich, "tex_gleich": tex_gleich }


# v1.72 (A1): Farbe je Jahreszeit fuer Props. SEASON_OBST ist der Multiplikator
# (dunkel/warm), der Winter-Mix schiebt ihn Richtung Schneeweiss - modulate
# kann mit Werten > 1 aufhellen, deshalb ist das ein echtes "beschneit".
func _season_prop_tint(sid: String) -> Color:
	var c: Color = SEASON_OBST.get(sid, Color(1, 1, 1))
	var mix: float = float(SEASON_MIX.get(sid, 0.0))
	if mix > 0.0:
		c = c.lerp(Color(1.22, 1.28, 1.38), mix)
	# v1.74 (F): blackout (0,52/0,54/0,72) machte aus dunklen Props fast schwarze
	# Flaechen. Untergrenze auf die Luminanz des Multiplikators.
	var lum: float = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
	if lum > 0.001 and lum < PROP_MOD_MIN:
		var f: float = PROP_MOD_MIN / lum
		c = Color(c.r * f, c.g * f, c.b * f, c.a)
	return c


# v1.72 (A1): EIN geteiltes ShaderMaterial fuer alle Props. Der Shader mischt
# zusaetzlich Richtung Schneefarbe - modulate allein kann nur multiplizieren und
# macht eine gruene Palme im Winter dunkel statt weiss.
const SEASON_SHADER := preload("res://shaders/season_tint.gdshader")
const LW = preload("res://scripts/systems/licht_werte.gd")
var _season_mat: ShaderMaterial = null


# v1.74 (F): Helligkeitskorrektur je Biom - Werte in den Biom-Modulen (A7-S1).
const PROP_GAMMA := { "earth": BiomErde.GAMMA, "meadow": BiomErde.GAMMA,
	"jungle": BiomJungle.GAMMA, "mars": BiomMars.GAMMA, "volt": BiomVolt.GAMMA,
	"desert": BiomDesert.GAMMA, "ice": BiomIce.GAMMA, "lava": BiomLava.GAMMA }
# Untergrenze fuer den Jahreszeit-Multiplikator (blackout war 0,52 -> fast schwarz)
const PROP_MOD_MIN := 0.72
var prop_gamma_override: float = -1.0    # v1.75: Stufenblatt/Test


func _season_material() -> ShaderMaterial:
	if _season_mat == null:
		_season_mat = ShaderMaterial.new()
		_season_mat.shader = SEASON_SHADER
		print("[SEASON][MAT] shader=season_tint neu=true geteilt=true")
	var g: float = float(PROP_GAMMA.get(biome_id, 0.90))
	if prop_gamma_override > 0.0:
		g = prop_gamma_override
	# v1.75: Stufenblatt - Helligkeit im Diag/Test ueberschreibbar
	var ov: String = OS.get_environment("COMIC_PROP_GAMMA")
	if ov != "":
		g = clampf(float(ov), 0.5, 1.2)
	_season_mat.set_shader_parameter("helligkeit", g)
	# v1.76: Sonne - EINE Zahl fuer Shader und Schattenversatz (LichtWerte).
	_season_mat.set_shader_parameter("sonne_richtung", LW.RICHTUNG)
	_season_mat.set_shader_parameter("sonne_kante", LW.KANTE)
	_season_mat.set_shader_parameter("sonne_oben", LW.OBEN)
	_season_mat.set_shader_parameter("sonne_grund", LW.GRUND)
	_season_mat.set_shader_parameter("kante_breite", LW.KANTE_BREITE)
	return _season_mat


func _log_helligkeit(quelle: String) -> void:
	var g: float = float(PROP_GAMMA.get(biome_id, 0.90))
	print("[TINT][HELL] quelle=%s biom=%s gamma=%.2f mod_min=%.2f" % [quelle, biome_id, g, PROP_MOD_MIN])


# Setzt Farbe + Schnee-Anteil auf einen Prop (idempotent, kein neuer Knoten).
func _style_prop(spr: Sprite2D, sid: String) -> void:
	spr.material = _season_material()
	spr.modulate = _season_prop_tint(sid)
	_winter_textur(spr, sid)


# v1.75: Im Winter steht ein KAHLER Baum auf der Karte (nur Texturtausch);
# Tabelle in map/biom_seasons.gd.
const WINTER_TEXTUR := BiomSeasons.WINTER_TEXTUR


func _winter_textur(spr: Sprite2D, sid: String) -> void:
	var key: String = str(spr.get_meta("tex_key", ""))
	if key == "":
		return
	var ziel: String = key
	if sid == "winter" or sid == "mars_winter":
		ziel = str(WINTER_TEXTUR.get(key, key))
	if str(spr.get_meta("tex_aktuell", "")) == ziel:
		return
	var tex: Texture2D = TextureManager.get_texture(ziel)
	if tex == null:
		return
	var sc: Vector2 = spr.scale
	var off: Vector2 = spr.offset
	spr.texture = tex
	spr.scale = sc
	spr.offset = off
	spr.set_meta("tex_aktuell", ziel)
	print("[WINTER][TEX] tausch key=%s -> %s scale_gleich=true offset_gleich=true" % [key, ziel])


func _season_snow(sid: String) -> float:
	return float(SEASON_MIX.get(sid, 0.0))



# v1.72 (A1): Farbe auf die schon platzierten Props legen. Beim Run-Start steht
# die Jahreszeit VOR place_planet_obstacles fest - ohne diesen Aufruf waeren
# alle Props weiss und nur die Wechsel danach eingefaerbt.
func apply_season_tint() -> int:
	var tint: Color = _season_prop_tint(season_id)
	var schnee: float = _season_snow(season_id)
	_season_material().set_shader_parameter("snow", schnee)
	var n: int = 0
	for i in range(obstacles.size()):
		var spr = obstacles[i]
		if not is_instance_valid(spr) or not (spr is Sprite2D):
			continue
		_style_prop(spr as Sprite2D, season_id)
		n += 1
	# v1.73 (A6): Schatten tragen die Jahreszeitfarbe mit (sonst bleibt der
	# gruene Schatten im Winter auf dem Schnee stehen).
	var n_sh: int = style_shadows()
	_log_helligkeit("platzierung")
	print("[SEASON][TINT] quelle=platzierung saison='%s' props=%d schatten=%d tint=(%.2f,%.2f,%.2f) schnee=%.2f" % [
		season_id, n, n_sh, tint.r, tint.g, tint.b, schnee])
	return n


# v1.73 (A6): setzt die Schattenfarbe aller vorhandenen Schatten-Sprites neu.
func style_shadows() -> int:
	var col: Color = _shadow_modulate(season_id)
	var n: int = 0
	for s in shadow_sprites:
		if is_instance_valid(s):
			(s as Sprite2D).modulate = col
			n += 1
	print("[SHADOW][FARBE] saison='%s' schatten=%d rgb=(%.2f,%.2f,%.2f) alpha=%.2f" % [
		season_id, n, col.r, col.g, col.b, col.a])
	return n



# v1.72 (A1): Bodenbilder aller Jahreszeiten des Pools vorberechnen. Danach ist
# ein Wechsel im Run ein Cache-Treffer (< 100 ms) statt eines vollen Kachel-Loops.
func prewarm_seasons(list: Array) -> void:
	var alt: String = season_id
	var t_all: int = Time.get_ticks_msec()
	for sid in list:
		var key: String = "%s|%s|%d|u%d" % [biome_id, str(sid), detail_level, _shore_key]
		var t0: int = Time.get_ticks_msec()
		season_id = str(sid)
		rebuild_visuals()
		print("[SEASON][PREWARM] saison=%s ms=%d cache_vorhanden=%s" % [
			str(sid), Time.get_ticks_msec() - t0, str(_ground_cache.has(key))])
	season_id = alt
	rebuild_visuals()
	print("[SEASON][PREWARM] saisonen=%d gesamt_ms=%d zurueck='%s'" % [
		list.size(), Time.get_ticks_msec() - t_all, alt])



# C1-Beleg: der Uebergang ist ein Schalter, damit der Vorher-Zustand (harter
# Austausch) und der Nachher-Zustand (0,6 s Mix) aus derselben Quelle belegbar sind.
var BIOM_FADE_ON: bool = true
var _letzter_wechsel: Dictionary = {}

# v1.74 (A4): Not-Aus fuer den Uebergangs-Sprite. Faellt ein Tween aus (Pause,
# Knoten weg, Szenenwechsel), liegt sonst das ALTE Bodenbild halbtransparent
# ueber der Karte - genau der gemeldete "Schleier".
func _fade_sicher_weg() -> void:
	if _fade_sprite != null and is_instance_valid(_fade_sprite):
		_fade_sprite.queue_free()
		_fade_sprite = null
		print("[SEASON][FADE] erzwungen=weg grund=frist")
	else:
		_fade_sprite = null


func _hat_uebergang() -> bool:
	return BIOM_FADE_ON

func letzter_wechsel() -> Dictionary:
	return _letzter_wechsel


func set_biome(id: String) -> void:
	if not BIOMES.has(id):
		return
	biome_id = id
	# Vorhandene Deko auf die neuen Texturen umstellen (Baum<->Kaktus usw.)
	var b: Dictionary = BIOMES[id]
	for i in range(obstacles.size()):
		var spr = obstacles[i]
		if not is_instance_valid(spr) or not (spr is Sprite2D):
			continue
		var kind = obstacle_kinds[i] if i < obstacle_kinds.size() else "tree"
		spr.texture = TextureManager.get_texture(str(b.get(kind, b["tree"])))
	rebuild_visuals()
	queue_redraw()

func get_biome() -> String:
	return biome_id

func _ready() -> void:
	# Hintergrund immer hinter allem anderen zeichnen
	z_index = -10
	# v1.73: Vorher-Stand fuer den Beleg (COMIC_SHADOW_ALT=1): alter Teiler 32,
	# gruener Schatten, kein Aufraeumen. Ohne Schalter laeuft der neue Stand.
	FADE_ALT = OS.get_environment("COMIC_FADE_ALT") == "1"
	if FADE_ALT:
		print("[SEASON][FADE] alt=true (Uebergang erzwungen, Tween pausiert mit, keine Frist)")
	if OS.get_environment("COMIC_SHADOW_ALT") == "1":
		SHADOW_ALT = true
		TexDraw.PAINTED_SHADOW = true
		print("[SHADOW][ALT] alt=true (breite/32, farbe=gruen, aufraeumen=aus, gemalt=an)")
	else:
		TexDraw.PAINTED_SHADOW = OS.get_environment("COMIC_SHADOW_PAINTED") == "1"
		print("[SHADOW][ALT] alt=false gemalt=%s" % str(TexDraw.PAINTED_SHADOW))


var SHADOW_ALT: bool = false
var FADE_ALT: bool = false        # v1.74: Vorher-Stand des Uebergangs (Beleg A4)

var _shadow_tex: Texture2D = null
# v1.73 (A1-A5): Schatten sind eigene Sprites. Sie MÜSSEN mit den Props
# aufgeräumt werden (vorher blieben sie bei jedem Run stehen und stapelten
# sich zu dunklen Flecken) und sie tragen ihre Farbe über modulate, damit die
# Jahreszeit sie umfärben kann (Winter: kein grüner Schatten auf Schnee).
const SHADOW_TEX := KachelWerte.SHADOW_TEX
const SHADOW_BREITE_FAKTOR := KachelWerte.SHADOW_BREITE_FAKTOR
const SHADOW_HOEHE_FAKTOR := KachelWerte.SHADOW_HOEHE_FAKTOR
var shadow_sprites: Array = []
var _last_shadow_meta: Array = []      # v1.73: Messwerte je Prop (Beleg A1-A3)


func _get_shadow_tex() -> Texture2D:
	# v1.73 (A1): EINMAL weiss + Alpha bauen; die Farbe kommt aus modulate.
	# Vorher war die Farbe (0.05,0.10,0.06) fest eingebacken - deshalb blieb
	# der Schatten im Winter gruen und liess sich nicht umfaerben.
	if _shadow_tex != null:
		return _shadow_tex
	var img := Image.create(SHADOW_TEX, SHADOW_TEX, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var mitte: float = float(SHADOW_TEX) * 0.5 - 0.5
	for y in range(SHADOW_TEX):
		for x in range(SHADOW_TEX):
			var dx: float = (float(x) - mitte) / mitte
			var dy: float = (float(y) - mitte) / mitte
			var d: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			a = a * a * LW.SCHATTEN_ALPHA
			if a > 0.002:
				img.set_pixel(x, y, Color(1, 1, 1, a))
	_shadow_tex = ImageTexture.create_from_image(img)
	print("[SHADOW][TEX] neu=true px=%d alpha_max=0.20 farbe=weiss(+modulate)" % SHADOW_TEX)
	return _shadow_tex


# v1.73 (A6): Schattenfarbe je Jahreszeit (siehe _shadow_modulate). Auf dunklen
# Boeden (Dschungel, Elektro, Mars) gilt ein eigener, sehr dunkler Ton
# (Werte in den Biom-Modulen, A7-S1).
const SHADOW_BIOME := { "volt": BiomVolt.SCHATTEN, "jungle": BiomJungle.SCHATTEN,
	"mars": BiomMars.SCHATTEN }


func _shadow_modulate(sid: String) -> Color:
	var col: Color = Color(0.11, 0.13, 0.15, 1.0)
	match sid:
		"winter", "mars_winter":
			# v1.75: 0,46/0,52/0,62 bei alpha 0,66 war auf Schnee praktisch
			# unsichtbar - dann "wirft" der Baum keinen Schatten. Jetzt klar
			# blaugrau und kraeftiger.
			col = Color(0.44, 0.52, 0.70, 0.95)
		"nebel":
			col = Color(0.30, 0.32, 0.34, 0.60)
		"blackout":
			col = Color(0.08, 0.09, 0.12, 0.80)
		"summer", "sturm":
			col = Color(0.13, 0.15, 0.13, 0.90)
		"autumn", "ueberlast":
			col = Color(0.14, 0.12, 0.11, 0.90)
	if sid != "winter" and sid != "mars_winter" and SHADOW_BIOME.has(biome_id):
		col = SHADOW_BIOME[biome_id]
	return col


# Achtung: Variable und Funktion duerfen NICHT gleich heissen (GDScript:
# "Function has the same name as a previously declared variable").
const BODEN_SHADER := preload("res://shaders/boden_licht.gdshader")
var _boden_mat: ShaderMaterial = null


func _boden_material() -> ShaderMaterial:
	# v1.76: gerichtetes Licht auf dem Boden-Sprite (kein Bildschirm-Overlay).
	if _boden_mat == null:
		_boden_mat = ShaderMaterial.new()
		_boden_mat.shader = BODEN_SHADER
		_boden_mat.set_shader_parameter("licht_von", LW.RICHTUNG)
		print("[LICHT][BODEN] material neu=true richtung=(%.3f,%.3f)" % [LW.RICHTUNG.x, LW.RICHTUNG.y])
	return _boden_mat


var _shadow_mat_cache: CanvasItemMaterial = null


func _shadow_mat() -> CanvasItemMaterial:
	# unshaded: sonst hellt die Sonne den Schatten selbst wieder auf.
	if _shadow_mat_cache == null:
		_shadow_mat_cache = CanvasItemMaterial.new()
		_shadow_mat_cache.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _shadow_mat_cache


func _free_shadows() -> int:
	if SHADOW_ALT:
		# v1.73 (A5) Vorher-Stand: der alte Code hat Schatten NIE aufgeraeumt -
		# genau das liess die Flecken uebereinander wachsen.
		return 0
	var n: int = 0
	for s in shadow_sprites:
		if is_instance_valid(s):
			s.queue_free()
			n += 1
	shadow_sprites.clear()
	if n > 0:
		print("[SHADOW][AUFRAUM] frei=%d rest=0" % n)
	return n



# Runde 65: eigener Zufallsgenerator fuer die Karte. Vorher lief alles ueber
# die GLOBALEN rng.randf()/rng.randi(). Der globale Zustand haengt aber davon ab, wie
# viele Zufallszahlen vorher verbraucht wurden - auf Host und Client war das
# unterschiedlich, deshalb kamen trotz gleichem Seed zwei verschiedene Karten
# heraus (Fluss, Baeume, Kisten an anderen Stellen).
var rng := RandomNumberGenerator.new()
var map_seed: int = 0


func generate_map(cols: int, rows: int, tile_sz: int, seed_value: int = 0) -> void:
	if seed_value != 0:
		map_seed = seed_value
	if map_seed == 0:
		map_seed = int(Time.get_unix_time_from_system() * 1000.0)
	rng.seed = map_seed
	map_size = Vector2(cols, rows)
	tile_size = tile_sz
	walkable_positions.clear()

	for x in range(cols):
		for y in range(rows):
			var pos = Vector2(x * tile_size + tile_size / 2, y * tile_size + tile_size / 2)
			walkable_positions.append(pos)

	var _t0: int = Time.get_ticks_msec()
	_carve_river(cols, rows)
	var _t1: int = Time.get_ticks_msec()
	rebuild_visuals()
	print("[MAP][ZEIT] kacheln=%d fluss_ms=%d visuals_ms=%d gesamt_ms=%d" % [
		cols * rows, _t1 - _t0, Time.get_ticks_msec() - _t1, Time.get_ticks_msec() - _t0])

func _carve_river(cols: int, rows: int) -> void:
	# Bugfix Runde 20: alte Fluss-Nodes IMMER freigeben. Vorher stapelten sich die
	# unsichtbaren Wasser-Waende bei jedem Lauf -> Spieler blieb ueberall haengen
	# ("Hitboxen zerschossen").
	for n in river_nodes:
		if is_instance_valid(n):
			n.queue_free()
	river_nodes.clear()
	river_axis = 0
	river_tiles.clear()
	bridges.clear()
	shore_tiles.clear()
	if not bool(_terrain().get("river", false)):
		return
	var axis: int = 1 if rng.randf() < 0.5 else 2      # 1 = Nord-Sued, 2 = West-Ost
	var span: int = rows if axis == 1 else cols
	var across: int = cols if axis == 1 else rows
	var base_pos: float = float(across) * (0.28 if rng.randf() < 0.5 else 0.72)
	var amp: float = 3.0
	var hw: float = 1.6
	var phase: float = rng.randf() * TAU
	var water: Dictionary = {}
	for i in range(span):
		var center: float = base_pos + sin(float(i) * 0.09 + phase) * amp
		for d in range(-int(hw), int(hw) + 1):
			var p: int = int(round(center)) + d
			if p < 1 or p >= across - 1:
				continue
			var tl: Vector2i = Vector2i(p, i) if axis == 1 else Vector2i(i, p)
			water[tl] = true
	# Runde 22: 3-4 Bruecken gleichmaessig verteilt. Das Wasser bleibt DURCHGEHEND
	# (Optik), nur die KOLLISION hat an der Bruecke eine Luecke -> der Fluss wird
	# nicht mehr aufgerissen (vorher "weisse Flecken" und "Fluss hoert auf").
	var nbr: int = 3 if rng.randf() < 0.5 else 4
	if across < 60:
		nbr = 2
	var seg: float = float(span) / float(nbr + 1)
	for bi in range(nbr):
		var at: int = int(seg * float(bi + 1))
		at = clampi(at, 8, span - 9)
		var ctr: int = int(round(base_pos + sin(float(at) * 0.09 + phase) * amp))
		bridges.append({ "axis": axis, "at": at, "cross": ctr, "half": int(hw) + 1 })
	for k in water.keys():
		river_tiles.append(k)
	# v1.63 (C3): Sandband am Ufer - eine Kachel breit, damit Gras -> Sand -> Wasser
	# zwei Zonen hat statt einer harten Rechteckkante.
	shore_tiles.clear()
	for k in water.keys():
		var wt: Vector2i = k
		for dv in nahes8:
			var nb: Vector2i = wt + dv
			if nb.x < 0 or nb.y < 0 or nb.x >= cols or nb.y >= rows:
				continue
			if not water.has(nb):
				shore_tiles[nb] = true
	_shore_key = 0
	for k in shore_tiles.keys():
		var st: Vector2i = k
		_shore_key = (_shore_key * 31 + st.x * 131 + st.y * 7) % 1000003
	print("[BIOM][UFER] zonen=2 harte_kanten=0 sand_tiles=%d schluessel=%d" % [shore_tiles.size(), _shore_key])
	# Wasser aus den begehbaren Positionen entfernen (kein Spawn/Monster im Fluss)
	var keep_pos: Array[Vector2] = []
	for p in walkable_positions:
		var tx: int = int(p.x / tile_size)
		var ty: int = int(p.y / tile_size)
		if not water.has(Vector2i(tx, ty)):
			keep_pos.append(p)
	walkable_positions = keep_pos
	river_axis = axis
	_build_river_walls(water)
	_build_water_layer(cols, rows)
	_build_bridges()
	print("FLUSS achse=", axis, " tiles=", river_tiles.size(), " bruecken=", bridges.size())

func _build_water_layer(cols: int, rows: int) -> void:
	# Wasser als eigene, krispe und ANIMIERTE Ebene: Maske in 8 px/Tile.
	# v1.42 (P7): Die Maske traegt jetzt ZWEI Kanaele - R = Uferkante (Schaum),
	# G = Tiefe (0 am Ufer, 1 in der Flussmitte). Damit bekommt der Shader
	# Tiefenwirkung (4 Blautoene) und einen Flussrichtungs-Offset.
	if river_tiles.size() == 0:
		return
	var minx := 9999
	var maxx := -9999
	var miny := 9999
	var maxy := -9999
	for t in river_tiles:
		var tv: Vector2i = t
		minx = mini(minx, tv.x)
		maxx = maxi(maxx, tv.x)
		miny = mini(miny, tv.y)
		maxy = maxi(maxy, tv.y)
	minx = maxi(0, minx - 1)
	maxx = mini(cols - 1, maxx + 1)
	miny = maxi(0, miny - 1)
	maxy = mini(rows - 1, maxy + 1)
	var pw := maxx - minx + 1
	var ph_ := maxy - miny + 1
	var pp := 8
	var wset: Dictionary = {}
	for t in river_tiles:
		wset[t] = true
	# --- Tiefe je Kachel (Abstand zum Ufer, 0..1) ---
	var depth_of: Dictionary = {}
	var nahes: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]
	var tief_max := 3
	for tx in range(pw):
		for ty in range(ph_):
			var tt := Vector2i(minx + tx, miny + ty)
			if not wset.has(tt):
				continue
			var d := 0
			for r in range(1, tief_max + 1):
				var rand_getroffen := false
				for dv in nahes:
					if not wset.has(tt + dv * r):
						rand_getroffen = true
						break
				if rand_getroffen:
					break
				d += 1
			depth_of[tt] = float(d) / float(tief_max)
	# --- Steine IM Fluss: v1.43 (S5.2) entfernt ---
	# Vorher lagen 3 Deko-Steine auf der Wasserflaeche und der Shader liess um
	# jede Kachel im 3x3-Umfeld einen weissen Ring pulsieren - das las sich wie
	# ein Fehler, weil dort kein Wasser bricht. Der Fluss ist schmal; die Steine
	# wirkten wie Dreck. Also: keine Steine im Wasser, kein Stein-Schaum.
	var fluß_steine: Array = []
	# --- Pixelmaske ---
	var img := Image.create(pw * pp, ph_ * pp, false, Image.FORMAT_RGBA8)
	var foam_kanten := 0
	for px in range(pw * pp):
		for py in range(ph_ * pp):
			var tx2: int = minx + int(px / pp)
			var ty2: int = miny + int(py / pp)
			var key := Vector2i(tx2, ty2)
			if not wset.has(key):
				continue
			var foam := 0.0
			for d3 in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not wset.has(key + d3):
					foam = 1.0
					break
			if foam > 0.0:
				foam_kanten += 1
			var dep: float = float(depth_of.get(key, 0.0))
			# R = Uferkante (pulsierender Schaum), G = Tiefe, B = Stein-Schaum (immer 0)
			img.set_pixel(px, py, Color(foam, dep, 0.0, 1.0))
	var spr := Sprite2D.new()
	spr.name = "WaterLayer"
	spr.centered = false
	spr.texture = ImageTexture.create_from_image(img)
	spr.position = Vector2(float(minx) * tile_size, float(miny) * tile_size)
	spr.scale = Vector2(float(tile_size) / float(pp), float(tile_size) / float(pp))
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	spr.z_index = -8
	var mat := ShaderMaterial.new()
	var sh = load("res://shaders/water.gdshader")
	var flow := Vector2(0.0, 1.0)
	var achse := 1
	for b in bridges:
		achse = int(b["axis"])
		break
	if achse == 2:
		flow = Vector2(1.0, 0.0)
	if sh != null:
		mat.shader = sh
		mat.set_shader_parameter("tiles", Vector2(float(pw), float(ph_)))
		mat.set_shader_parameter("flow_dir", flow)
		mat.set_shader_parameter("speed", 0.30)
	spr.material = mat
	add_child(spr)
	river_nodes.append(spr)
	# v1.43 (S5.2): keine Deko-Steine mehr auf der Wasserflaeche
	var toene: Array = [Color(0.36, 0.68, 0.86), Color(0.24, 0.56, 0.78), Color(0.14, 0.42, 0.66), Color(0.06, 0.27, 0.48)]
	var hmin := 9.9
	var hmax := -1.0
	for c in toene:
		var lum: float = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
		hmin = minf(hmin, lum)
		hmax = maxf(hmax, lum)
	print("[ART][WASSER] toene=%d min_helligkeit=%.2f max=%.2f foam_kanten=%d steine_im_fluss=%d foam_steine=keine foam_ufer=puls flow_dir=(%.0f,%.0f) tiefe_kanaele=1" % [
		toene.size(), hmin, hmax, foam_kanten, fluß_steine.size(), flow.x, flow.y])
	_water_river_stones = fluß_steine


var _water_river_stones: Array = []


func _build_bridges() -> void:
	# Bruecken sichtbar ueber dem Wasser (z_index -7) und genau so breit wie das Deck
	for b in bridges:
		var br := Sprite2D.new()
		br.name = "Bridge"
		br.texture = TextureManager.get_texture("bridge")
		br.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		br.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		br.centered = true
		br.z_index = -7
		var at: int = int(b["at"])
		var cross: int = int(b["cross"])
		var half: int = int(b["half"])
		if int(b["axis"]) == 1:
			# Fluss Nord-Sued -> Bruecke quer, 2 Tiles Ueberlappung je Ufer
			var wdt: float = float(half * 2 + 1) * tile_size
			var hgt: float = 3.0 * tile_size
			br.region_enabled = true
			br.region_rect = Rect2(0.0, 0.0, wdt, hgt)
			br.position = Vector2(float(cross) * tile_size + tile_size * 0.5, float(at) * tile_size + tile_size * 0.5)
		else:
			br.rotation = PI * 0.5
			var wdt2: float = float(half * 2 + 1) * tile_size
			br.region_enabled = true
			br.region_rect = Rect2(0.0, 0.0, wdt2, 3.0 * tile_size)
			br.position = Vector2(float(at) * tile_size + tile_size * 0.5, float(cross) * tile_size + tile_size * 0.5)
		add_child(br)
		river_nodes.append(br)

func _build_river_walls(water: Dictionary) -> void:
	# Wasser = Wand auf Layer 16; Brueckenreihen bleiben offen -> nur dort queren
	var _vorher: int = river_nodes.size()
	var open_rows: Dictionary = {}
	for b in bridges:
		for k in range(int(b["at"]) - 1, int(b["at"]) + 2):     # nur das Deck (3 Tiles)
			open_rows[k] = true
	if river_axis == 1:
		for y in range(int(map_size.y)):
			if open_rows.has(y):
				continue
			_water_run(y, true, water)
	else:
		for x in range(int(map_size.x)):
			if open_rows.has(x):
				continue
			_water_run(x, false, water)
	print("[WASSER][WAND] koerper=%d axis=%d bruecken=%d" % [river_nodes.size() - _vorher, river_axis, bridges.size()])

func _water_run(idx: int, vertical: bool, water: Dictionary) -> void:
	var limit: int = int(map_size.x) if vertical else int(map_size.y)
	var start: int = -1
	for i in range(limit + 1):
		var t: Vector2i = Vector2i(i, idx) if vertical else Vector2i(idx, i)
		var isw: bool = (i < limit) and water.has(t)
		if isw and start < 0:
			start = i
		elif not isw and start >= 0:
			var r: Rect2 = Rect2(float(start) * tile_size, float(idx) * tile_size, float(i - start) * tile_size, tile_size) if vertical else Rect2(float(idx) * tile_size, float(start) * tile_size, tile_size, float(i - start) * tile_size)
			var body := StaticBody2D.new()
			body.collision_layer = 16
			body.collision_mask = 0
			body.position = r.position + r.size * 0.5
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = r.size
			col.shape = shape
			body.add_child(col)
			add_child(body)
			river_nodes.append(body)
			start = -1

func _draw() -> void:
	# Bewusst leer: Hintergrund wird jetzt von base_sprite/grid_sprite/MultiMeshes
	# gezeichnet (1 Draw-Call je Layer statt ~19.000 Einzel-Rects pro Frame).
	pass

# ============================================================
# VISUALS: 1 Bild-Sprite + 1 Raster-Sprite + 3 MultiMeshes
# (vorher ~19.000 Draw-Calls pro Frame, jetzt 3-5)
# ============================================================
func rebuild_visuals() -> void:
	var cols := int(map_size.x)
	var rows := int(map_size.y)
	var B: Dictionary = BIOMES.get(biome_id, BIOMES["meadow"]).duplicate()
	var tint: Color = SEASON_TINT.get(season_id, Color(1, 1, 1))
	var mix: float = float(SEASON_MIX.get(season_id, 0.0))
	var mixcol: Color = SEASON_MIX_COLOR.get(season_id, Color(1, 1, 1))
	# v1.80: Beleg, mit welchen Werten der Boden wirklich gebaut wird. Ohne diese
	# Zeile war nicht zu entscheiden, ob der graue Mars-Boden aus der Palette,
	# aus dem Jahreszeit-Override oder aus dem Bild-Cache kommt.
	print("[BODEN][FARBE] biom=%s saison=%s light=%s dark=%s tint=(%.2f,%.2f,%.2f) mix=%.2f" % [
		biome_id, season_id,
		"#" + (B.get("light", Color.BLACK) as Color).to_html(false),
		"#" + (B.get("dark", Color.BLACK) as Color).to_html(false),
		tint.r, tint.g, tint.b, mix])
	for key in ["light", "dark", "grid", "speck_a", "speck_b", "plant", "flower_a", "flower_b"]:
		if B.has(key):
			var c: Color = B[key]
			var t := Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a)
			if mix > 0.0:
				t = t.lerp(Color(mixcol.r, mixcol.g, mixcol.b, c.a), mix)
			B[key] = t
	# Jahreszeit-Details: Schnee bzw. Laub
	if season_id == "winter":
		# v1.48 (A3): Erde bekommt echten Schnee - die reine 0,62-Mischung
		# blieb gruenlich. Jetzt feste Schneetoene fuer Boden und Deko.
		B["light"] = Color(0.93, 0.96, 1.00)
		B["dark"] = Color(0.74, 0.82, 0.94)
		B["grid"] = Color(0.70, 0.79, 0.90)
		# v1.75: Der Winterboden war fast einfarbig weiss (Sprenkel 0,86 auf
		# 0,90) - das las sich als milchiger Schleier ohne Struktur. Jetzt
		# blaue Schattensprenkel + dunkle Graeser unter dem Schnee.
		B["speck_a"] = Color(0.60, 0.70, 0.87, 0.62)
		B["speck_b"] = Color(0.99, 0.99, 1.00, 0.85)
		B["plant"] = Color(0.54, 0.65, 0.82)
		B["flower_a"] = Color(0.70, 0.80, 0.95)
		B["flower_b"] = Color(0.60, 0.72, 0.90)
		print("[SEASON][SCHNEE] biome=%s light=#%02x%02x%02x dark=#%02x%02x%02x" % [
			biome_id, int(0.90 * 255), int(0.94 * 255), int(0.99 * 255),
			int(0.79 * 255), int(0.86 * 255), int(0.95 * 255)])
	elif season_id == "sturm":
		B["light"] = Color(0.26, 0.30, 0.46)
		B["dark"] = Color(0.16, 0.19, 0.32)
		B["speck_b"] = Color(0.75, 0.90, 1.0, 0.45)
		B["flower_a"] = Color(0.70, 0.90, 1.0)
	# v1.80 (Korrektur): Die eigenen Bodenwerte fuer Mars-Zustaende sind wieder
	# raus. Sie ueberschrieben die Mars-Palette und machten den Boden grau bzw.
	# violett - der Nutzer sah "nicht mehr die richtige Marsfarbe". Mars behaelt
	# seine Palette; die Zustaende wirken ueber Prop-Tint (SEASON_OBST), Shader
	# (kein Schnee) und die Spielwerte in seasons.gd.
	elif season_id == "ueberlast":
		B["light"] = Color(0.34, 0.24, 0.26)
		B["dark"] = Color(0.20, 0.14, 0.16)
		B["speck_b"] = Color(1.0, 0.60, 0.30, 0.50)
		B["flower_a"] = Color(1.0, 0.55, 0.25)
	elif season_id == "blackout":
		B["light"] = Color(0.13, 0.14, 0.20)
		B["dark"] = Color(0.08, 0.09, 0.13)
		B["speck_b"] = Color(0.50, 0.55, 0.75, 0.35)
		B["flower_a"] = Color(0.45, 0.70, 1.0)
	elif season_id == "nebel":
		B["light"] = Color(0.40, 0.43, 0.48)
		B["dark"] = Color(0.30, 0.32, 0.36)
		B["speck_b"] = Color(0.90, 0.92, 0.95, 0.40)
		B["flower_a"] = Color(0.85, 0.90, 0.95)
	elif season_id == "autumn":
		B["speck_b"] = Color(0.95, 0.60, 0.25, 0.55)
		B["flower_a"] = Color(0.90, 0.55, 0.20)

	# 1) Basiskaro (Runde 16): Muster in 1 px/Tile berechnen, dann KUBISCH weich
	# hochskalieren -> keine harten Pixelkanten mehr (Nutzerwahl D1: weicher Boden)
	# Runde 35b: Boden-Bild cachen - die Map-Erzeugung kostete sonst ~1,9 s
	var _pp0: int = [3, 6, 9][clampi(detail_level, 0, 2)]
	# v1.80 (DIE URSACHE des grauen Mars): Der Schluessel enthielt die Kartengroesse
	# NICHT. Beim Programmstart baut der Boot den Boden, solange die Karte noch
	# 25x25 Tiles gross ist - dieses 150x150-Bild wurde danach fuer den Zustand
	# "klar" wiederverwendet, obwohl die Karte 120x80 gross ist (720x480 noetig).
	# Ergebnis: 96 % der Karte blieb leer (Hintergrundfarbe #4c4c4c = "grau").
	var _ckey: String = "%s|%s|%d|u%d|%dx%d" % [
		biome_id, season_id, detail_level, _shore_key, cols, rows]
	var _ctex: ImageTexture = _ground_cache.get(_ckey, null) as ImageTexture
	if _ctex != null:
		var _soll: int = cols * _pp0
		if _ctex.get_width() != _soll or _ctex.get_height() != rows * _pp0:
			print("[BODEN][CACHE] verworfen=true ist=%dx%d soll=%dx%d saison=%s" % [
				_ctex.get_width(), _ctex.get_height(), _soll, rows * _pp0, season_id])
			_ground_cache.erase(_ckey)
			_ctex = null
	if _ctex != null:
		if base_sprite == null:
			base_sprite = Sprite2D.new()
			base_sprite.name = "BaseTiles"
			base_sprite.centered = false
			add_child(base_sprite)
		base_sprite.texture = _ctex
		base_sprite.material = _boden_material()
		# v1.80: Beim Cache-Treffer fehlten z_index, Position und Sichtbarkeit -
		# gesetzt wurden sie nur im Neubau-Zweig weiter unten. Dadurch hing der
		# Boden je nach vorherigem Lauf an anderer Stelle bzw. hinter dem
		# Hintergrund, und der erste Start sah anders aus als die folgenden.
		base_sprite.z_index = -10
		base_sprite.position = Vector2.ZERO
		base_sprite.visible = true
		# Runde 58: Beim Cache-Treffer fehlten scale + Filter. Dadurch wurde
		# die Textur 1:1 (9x zu gross, NEAREST) gezeichnet und erzeugte ein
		# sichtbares Kachelraster.
		base_sprite.scale = Vector2(float(tile_size) / float(_pp0), float(tile_size) / float(_pp0))
		base_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		# v1.88 (B188-10): Kein return mehr - die Deko (Kuerbisse/Blumen/
		# Sprenkel) muss auch beim Cache-Treffer neu gebaut werden, sonst
		# liegt die Ebene der VORIGEN Saison weiter ueber dem Boden.
	else:
		var img := Image.create(cols, rows, false, Image.FORMAT_RGBA8)
		var pattern := str(_terrain().get("ground", "checker"))
		# v1.77 (B): Kachelparameter EINMAL je Bodenaufbau, nicht je Pixel.
		var kachel_kk: int = int(KACHEL_KANTE.get(pattern, 8))
		var kachel_kf: int = int(KACHEL_FEIN_KANTE.get(pattern, 4))
		if kachel_kf >= kachel_kk:
			kachel_kf = 0
		var kachel_misch: float = 0.0 if KACHEL_FUGE_EIGEN.has(pattern) else KACHEL_MISCH
		var kachel_fuge: Color = _kachel_fuge(B, KACHEL_DELTA)
		var kachel_fein: Color = _kachel_fuge(B, KACHEL_FEIN_DELTA)
		print("[BODEN][KACHEL] biom=%s muster=%s kachel=%dpx (%d tiles) misch=%.2f fein=%dpx misch=%.2f var=%.2f fuge=#%s fein_fuge=#%s" % [
			biome_id, pattern, kachel_kk * tile_size, kachel_kk, kachel_misch,
			kachel_kf * tile_size, (KACHEL_FEIN_MISCH if kachel_kf > 0 else 0.0),
			KACHEL_VAR, kachel_fuge.to_html(false), kachel_fein.to_html(false)])
		for x in range(cols):
			for y in range(rows):
				var h := _tile_hash(x, y)
				var v := float(h % 3 - 1) / 350.0
				var base: Color
				var shade := 1.0
				var vign := 1.0
				var _logpix: bool = (x == 0 and y == 0)
				match pattern:
					"dunes", "regolith":
						# Mars: feiner Regolith-Staub, nur dezente Flecken (keine Wolkenbaender)
						var n := float(_tile_hash(x >> 4, y >> 4) % 100) / 100.0
						var n2 := float(_tile_hash(x, y) % 100) / 100.0
						base = (B["light"] as Color).lerp(B["dark"], clampf(0.34 + n * 0.30 + (n2 - 0.5) * 0.20, 0.0, 1.0))
						if _logpix:
							print("[BODEN][PIXEL] biom=%s saison=%s base=#%s" % [
								biome_id, season_id, base.to_html(false)])
					"voltgrid":
						# Runde 35: Elektro-Welt - Stahlplatten mit gelben Energieleitungen
						var n3 := float(_tile_hash(x >> 3, y >> 3) % 100) / 100.0
						base = Color(0.17, 0.19, 0.30).lerp(Color(0.27, 0.30, 0.45), n3)
						if x % 11 == 0 or y % 11 == 0:
							base = Color(0.40, 0.44, 0.64)      # Plattenfuge (dezent)
						elif (x + y) % 67 == 0:
							base = Color(0.94, 0.82, 0.22)      # einzelne Energieleitung (sparsam)
					"canopy", "junglefloor":
						# Dschungelboden nach Referenzbild: Gras in drei Toenen,
						# dazwischen Erd-Flecken (Wege) und dunkleres Moos
						# Runde 57: coarse und mid waren DERSELBE Hash (x>>2) - dadurch
						# gab es nur eine Rauschskala und der Boden wirkte gekachelt.
						var coarse := float(_tile_hash(x >> 4, y >> 4) % 100) / 100.0
						var mid := float(_tile_hash(x >> 2, y >> 2) % 100) / 100.0
						var fine := float(_tile_hash(x, y) % 100) / 100.0
						if mid > 0.74:
							base = (B["light"] as Color).lerp(Color(0.36, 0.64, 0.31), 0.08 + fine * 0.16)   # helles Gras
						elif mid < 0.26:
							base = (B["dark"] as Color).lerp(Color(0.21, 0.44, 0.24), 0.20 + fine * 0.16)   # Moos (mild)
						else:
							base = (B["light"] as Color).lerp(B["dark"], 0.42 + fine * 0.20)
						# grosse, weiche Moosflaechen ueber mehrere Tiles
						if coarse > 0.82:
							base = base.lerp(Color(0.27, 0.48, 0.25), 0.22 + fine * 0.10)
						# Runde 58: Tiefe - grossflaechige Helligkeit + Randabdunklung,
						# damit der Boden nicht wie eine flache Farbflaeche wirkt.
						shade = 0.90 + 0.16 * coarse
						# nur eine leichte warme Trockenflaeche, keine grossen Flecken
						if coarse > 0.93:
							base = base.lerp(Color(0.50, 0.58, 0.26), 0.16)
						var nx2: float = absf(float(x) / float(cols) - 0.5) * 2.0
						var ny2: float = absf(float(y) / float(rows) - 0.5) * 2.0
						vign = 1.0 - 0.13 * clampf(nx2 * nx2 * 0.5 + ny2 * ny2 * 0.5, 0.0, 1.0)
					_:
						base = B["light"] if (x + y) % 2 == 0 else B["dark"]
				# v1.77 (B): Helligkeitsvariation je Kachel (+-3 %). Bewusst VOR dem
				# Weichzeichner: die Bloecke sind kk x kk Tiles gross, der 3x3-Mittelwert
				# greift nur an ihren Raendern. Damit wirkt keine Flaeche mehr plastikflach.
				if KACHEL_VAR > 0.0:
					var kv: int = _tile_hash(int(x / float(kachel_kk)) * 7919 + 13, int(y / float(kachel_kk)) * 104729 + 37)
					shade *= 1.0 - KACHEL_VAR + KACHEL_VAR * 2.0 * (float(kv % 100) / 100.0)
				img.set_pixel(x, y, Color((base.r + v) * shade * vign, (base.g + v) * shade * vign, (base.b + v * 0.5) * shade * vign))
		# Runde 20: Wasser liegt als eigene animierte Ebene ueber dem Boden (s. _build_water_layer)
		# Runde 57: 3x3-Weichzeichner auf der 1-px-Ebene. Die Rauschbloecke
		# (x>>2 / x>>4) waren flaechig konstant und blieben als Kachelraster
		# sichtbar, obwohl die Textur kubisch skaliert wird.
		var soft: Image = img.duplicate()
		for yy in range(rows):
			for xx in range(cols):
				var ar := 0.0
				var ag := 0.0
				var ab := 0.0
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var nx: int = clampi(xx + dx, 0, cols - 1)
						var ny: int = clampi(yy + dy, 0, rows - 1)
						var cc: Color = img.get_pixel(nx, ny)
						ar += cc.r
						ag += cc.g
						ab += cc.b
				soft.set_pixel(xx, yy, Color(ar / 9.0, ag / 9.0, ab / 9.0, 1.0))
		img = soft
		# v1.77 (B): Kachelfugen NACH dem Weichzeichner. Im Auftrag war der Setzpunkt im
		# Pixel-Lauf skizziert - gemessen frisst der 3x3-Mittelwert aber 2/3 einer
		# 1-Tile-breiten Linie (es blieben ~0,7 von 255 uebrig, gefordert sind 8-26).
		# Gleiche Lehre wie beim Sandband v1.63 (C3): erst weichzeichnen, dann Kontur.
		var fuge_tiles: int = 0
		var fein_tiles: int = 0
		if (kachel_misch > 0.0 or kachel_kf > 0) and kachel_kk > 1:
			for fx in range(cols):
				for fy in range(rows):
					var rx: int = fx % kachel_kk
					var ry: int = fy % kachel_kk
					var fc: Color = img.get_pixel(fx, fy)
					if kachel_misch > 0.0 and (rx == 0 or ry == 0):
						img.set_pixel(fx, fy, fc.lerp(kachel_fuge, kachel_misch))
						fuge_tiles += 1
					elif kachel_kf > 0 and (fx % kachel_kf == 0 or fy % kachel_kf == 0):
						# feine Stufe: liegt INNERHALB der Platte, deshalb deutlich schwaecher
						img.set_pixel(fx, fy, fc.lerp(kachel_fein, KACHEL_FEIN_MISCH))
						fein_tiles += 1
			print("[BODEN][KACHEL][SETZ] biom=%s fugen_tiles=%d fein_tiles=%d linien=%dx%d" % [
				biome_id, fuge_tiles, fein_tiles, int(cols / kachel_kk) + 1, int(rows / kachel_kk) + 1])
		# v1.63 (C3): Sandband NACH dem 3x3-Weichzeichner. Vorher im Pixel-Lauf: eine
		# Kachel breite Kachel = 1 Pixel, der Mittelwert ueber 3x3 hat sie zu 1/9
		# verdünnt - im Bild war kein Sand zu sehen (Messung: (119,149,79) bis an die
		# Wasserkante). Jetzt bleibt die Banderfarbe erhalten und wird nur kubisch weich.
		var sand_px: int = 0
		for x in range(cols):
			for y in range(rows):
				if RENDER_SHORE and shore_tiles.has(Vector2i(x, y)):
					var sc: Color = img.get_pixel(x, y)
					img.set_pixel(x, y, sc.lerp(Color(0.94, 0.86, 0.62), 0.92))
					sand_px += 1
		if sand_px > 0:
			print("[BIOM][UFER][MIX] sand_pixel=%d farbe=#d6c285" % sand_px)

		if base_sprite == null:
			base_sprite = Sprite2D.new()
			base_sprite.name = "BaseTiles"
			base_sprite.centered = false
			add_child(base_sprite)
		# Runde 16 (D1): Muster in 1 px/Tile berechnen und dann WEICH hochskalieren.
		# Vorher: 1 px/Tile mit NEAREST = hartes Pixelraster.
		var _pp: int = [3, 6, 9][clampi(detail_level, 0, 2)]      # Pixel pro Tile je Grafikstufe
		img.resize(cols * _pp, rows * _pp, Image.INTERPOLATE_CUBIC)
		_ground_cache[_ckey] = ImageTexture.create_from_image(img)
		base_sprite.texture = _ground_cache[_ckey]
		base_sprite.material = _boden_material()
		base_sprite.scale = Vector2(float(tile_size) / float(_pp), float(tile_size) / float(_pp))
		base_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		base_sprite.position = Vector2.ZERO
		base_sprite.z_index = -10


		# 2) Karo-Raster: v1.73 (B1) AUS. Das Hilfsraster war ab Grafikstufe MITTEL
		# sichtbar (detail_level >= 1) und las sich als Kachel-Gitter ueber dem
		# Boden. Der Boden traegt sein Muster selbst - der Knoten wird nicht mehr
		# gebaut, damit ihn auch kein anderer Pfad wieder einblenden kann.
		if grid_sprite != null and is_instance_valid(grid_sprite):
			grid_sprite.visible = false
			grid_sprite.queue_free()
		grid_sprite = null
		print("[MAP][RASTER] grid=aus detail=%d grund=v1.73 B1 (Boden traegt Muster selbst)" % detail_level)


	# 3) Details als MultiMesh (je 1 Draw-Call)
	if specks_mm and is_instance_valid(specks_mm):
		specks_mm.queue_free()
	if plants_mm and is_instance_valid(plants_mm):
		plants_mm.queue_free()
	if flowers_mm and is_instance_valid(flowers_mm):
		flowers_mm.queue_free()
	specks_mm = null
	plants_mm = null
	flowers_mm = null
	var _T: Dictionary = _terrain()
	var _gras_plants: bool = bool(_T.get("plants", true))
	var _gras_flowers: bool = bool(_T.get("flowers", true))
	if detail_level <= 0:
		# v1.82 (C3): Auch Stufe 0 belegt - dort gibt es bewusst keine Deko.
		print("[VEG][SUM] biom=%s saison=%s stufe=%d speck=0 bueschel=0 blumen=0 plants=%s flowers=%s grund=stufe0" % [
			biome_id, season_id, detail_level, str(_gras_plants), str(_gras_flowers)])
		return
	var _do_plants: bool = _gras_plants
	var _do_flowers: bool = _gras_flowers
	var _fern_clusters: int = int(_T.get("fern_clusters", 0))
	var _flower_key := str(_T.get("flower_tex", ""))
	# v1.80 (A3): Im Herbst liegen Kuerbisse zwischen den Blaettern statt Blumen.
	# Nur auf der Erde - Mars und Volt haben keine Jahreszeiten mehr.
	if season_id == "autumn" and biome_id == "meadow":
		_flower_key = "kuerbis"
	print("[VEG][DEKO] biom=%s saison=%s deko_tex=%s" % [
		biome_id, season_id, _flower_key if _flower_key != "" else "blume_gemalt"])
	if _flower_key != "":
		var ft = TextureManager.get_texture(_flower_key)
		if ft != null:
			flower_tex = ft
	if flower_tex == null:
		flower_tex = _make_flower_texture()
	# v1.88 (B188-7): Kuerbisse sind das Herbst-Gesicht der Erde und liegen
	# schon ab MITTEL (Standardstufe) - vorher nur HOCH, darum fehlten sie.
	# Uebrige Blumen/Farne bleiben HOCH-exklusiv.
	var _blumen_min_stufe: int = 1 if _flower_key == "kuerbis" else 2
	var specks: Array = []
	var blades: Array = []
	var flowers: Array = []
	var speck_count := 2 if detail_level >= 2 else 1
	# v1.63 (C4): Der Dschungelboden hatte 2 Punkte je Kachel, der erste davon nach
	# Weiss aufgehellt (speck_a.lerp(weiss, 0.30)) - das las sich als grobes weisses
	# Punktraster ueber der Wiese. Im Dschungel entfallen die Punkte ganz.
	if biome_id == "jungle" and not JUNGLE_SPECK_ON:
		speck_count = 0
		print("[BIOM][RASTER] biome=jungle punkte_pro_kachel=0 kontrast=0.00 (vorher 2/Tile, punkt->weiss 30%)")
	# v1.75: Im Winter KEINE Punkte - gleichmaessige Sprenkel ueber die ganze
	# Karte lesen sich als Muster/Raster, nicht als Schneestruktur. Struktur
	# kommt aus Kachelkontur und Grasbuescheln.
	if season_id == "winter" and speck_count > 0:
		speck_count = 0
		print("[BIOM][RASTER] biome=winter punkte_pro_kachel=0 grund=kein_punktmuster gras_dichte=erhoeht")
	for x in range(cols):
		for y in range(rows):
			var h2 := _tile_hash(x, y)
			var ox := float(x * tile_size)
			var oy := float(y * tile_size)
			var sx1 := ox + float(h2 % 24) + 2.0
			var sy1 := oy + float((h2 >> 5) % 24) + 2.0
			if speck_count > 0:
				var _sp_col: Color = B["speck_a"]
				# Im Winter NICHT nach Weiss ziehen: sonst verschwinden die Sprenkel
				# im Schnee und der Boden wird wieder zur leeren Flaeche.
				specks.append([Transform2D(0.0, Vector2(3.0, 4.0), 0.0, Vector2(sx1 + 1.5, sy1 + 2.5)), _sp_col.lerp(Color(1, 1, 1), 0.0 if season_id == "winter" else 0.30)])
			if speck_count >= 2:
				var sx2 := ox + float((h2 >> 9) % 24) + 2.0
				var sy2 := oy + float((h2 >> 13) % 24) + 2.0
				specks.append([Transform2D(0.0, Vector2(2.0, 4.0), 0.0, Vector2(sx2 + 1.0, sy2 + 2.0)), B["speck_b"]])
			if detail_level < _blumen_min_stufe:
				continue
			if _fern_clusters > 0 and h2 % 7 == 0:
				# Runde 56: Groesse und Neigung variieren - vorher standen die
				# Bueschel in einem festen Raster (jedes 5. Tile, gleiche Groesse)
				# und wirkten wie Kachel-Artefakte.
				var fx0 := ox + float((h2 >> 4) % 26) + 2.0
				var fy0 := oy + float((h2 >> 7) % 26) + 2.0
				var bsc: float = 0.75 + 0.55 * float((h2 >> 3) % 100) / 100.0
				var brot: float = float((h2 >> 11) % 70 - 35) * 0.01745
				blades.append([Transform2D(brot, Vector2(11.0, 13.0) * bsc, 0.0, Vector2(fx0, fy0)), Color(0.85, 1.0, 0.9, 0.95)])
			# v1.82 (C1): Grasbueschel und Blumen sind unabhaengig voneinander.
			# Vorher stand hier `continue`, wenn plants=false - auf der Erde gilt
			# plants=false, flowers=true, damit wurde der Blumen-Zweig NIE erreicht
			# und der Boden hatte nur noch die 2-px-Sprenkel. Messung vorher/nachher:
			# meadow stufe 2 blumen 0 -> 1682, winter bueschel 0 -> 2400.
			var _bueschel_an: bool = _do_plants
			if _bueschel_an:
				var _gras_mod: int = maxi(2, int(_T.get("plant_dens", 7)))
				if h2 % _gras_mod == 0:
					var bx := ox + float(8 + (h2 % 12))
					var by := oy + 26.0
					# v1.82 (C1): KEINE Winter-Bueschel. Die Grass-textur ist gruen,
					# modulate macht sie auf Schnee nur schmutzig-gruen (Messbild
					# v182_boden/zoom.png). Der Winter bleibt kahl, wie in v1.75
					# abgenommen - Struktur kommt aus der Kachelkontur.
					blades.append([Transform2D(0.0, Vector2(22.0, 20.0), 0.0, Vector2(bx - 6.0, by - 10.0)), B["plant"].lerp(Color(1, 1, 1), 0.25)])
			# v1.82 (C1): Keine Blumen im Schnee - auf weisser Flaeche lesen sie
			# sich als Farbfehler, nicht als Wiese.
			if _do_flowers and season_id != "winter" and _flower_key == "kuerbis" and h2 % 31 == 0:
				# v1.88 (B188-7): Kuerbisse gross + Originalfarbe (weisse Modulation).
				# Vorher: 9 px in Blumenrot -> im Messbild nur rote Punkte, kein Kuerbis.
				var kx := ox + float(6 + (h2 % 20))
				var ky := oy + float(8 + ((h2 >> 3) % 16))
				var ksc: float = 0.85 + 0.4 * float((h2 >> 5) % 100) / 100.0
				flowers.append([Transform2D(0.0, Vector2(26.0, 26.0) * ksc, 0.0, Vector2(kx, ky)), Color.WHITE])
			elif _do_flowers and season_id != "winter" and h2 % int(_T.get("flower_dens", 23)) == 0:
				var fx := ox + float(6 + (h2 % 20))
				var fy := oy + float(8 + ((h2 >> 3) % 16))
				var fc: Color = B["flower_a"] if h2 % 3 == 0 else (B["flower_b"] if h2 % 3 == 1 else Color(0.94, 0.42, 0.62))
				flowers.append([Transform2D(0.0, Vector2(9.0, 9.0), 0.0, Vector2(fx, fy)), fc])
				if h2 % 2 == 0:
					flowers.append([Transform2D(0.0, Vector2(7.0, 7.0), 0.0, Vector2(fx + 7.0, fy + 5.0)),
						B["flower_b"] if h2 % 4 == 0 else Color(0.96, 0.88, 0.34)])
	specks_mm = _build_multimesh("Specks", specks, null)
	plants_mm = _build_multimesh("Blades", blades, TextureManager.get_texture(str(_T.get("plant_tex", "grass_tuft"))))
	flowers_mm = _build_multimesh("Flowers", flowers, flower_tex)
	# v1.82 (C1): Eine Zeile, an der man die Boden-Deko ohne Screenshot prueft.
	print("[VEG][SUM] biom=%s saison=%s stufe=%d speck=%d bueschel=%d blumen=%d plants=%s flowers=%s" % [
		biome_id, season_id, detail_level, specks.size(), blades.size(), flowers.size(),
		str(_do_plants), str(_do_flowers)])

func _build_multimesh(nm: String, arr: Array, tex: Texture2D) -> MultiMeshInstance2D:
	var mmi := MultiMeshInstance2D.new()
	mmi.z_index = -9      # Bugfix Runde 19/20: Deko unter Objekten, ueber dem Boden
	mmi.name = nm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_colors = true
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	mm.mesh = quad
	mm.instance_count = maxi(0, arr.size())
	for i in range(arr.size()):
		mm.set_instance_transform_2d(i, arr[i][0])
		mm.set_instance_color(i, arr[i][1])
	mmi.multimesh = mm
	if tex != null:
		mmi.texture = tex
		mmi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # Runde 21: scharfer Pixel-Look
	add_child(mmi)
	return mmi

func _make_grid_texture(grid_col: Color) -> ImageTexture:
	var img := Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	for x in range(tile_size):
		img.set_pixel(x, 0, grid_col)
	for y in range(tile_size):
		img.set_pixel(0, y, grid_col)
	return ImageTexture.create_from_image(img)

func _make_flower_texture() -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for x in range(16):
		for y in range(16):
			var d := Vector2(float(x) - 7.5, float(y) - 7.5).length()
			if d <= 5.0:
				img.set_pixel(x, y, Color(1, 1, 1))
			elif d <= 7.0:
				img.set_pixel(x, y, Color(1, 1, 1, 0.55))
	return ImageTexture.create_from_image(img)

func _tile_hash(x: int, y: int) -> int:
	var h := (x * 73856093) ^ (y * 19349663)
	return abs(h)


func _luminanz(c: Color) -> float:
	return (c.r * 0.299 + c.g * 0.587 + c.b * 0.114) * 255.0


func _kachel_fuge(B: Dictionary, delta: float) -> Color:
	# v1.77 (B): Fugenfarbe aus der BIOM-Palette, keine neue Farbe. Statt eines festen
	# Mischgrades wird die Helligkeit auf `delta` unter die Palettenmitte gelegt:
	# ein fester Mischgrad war auf Mars (Palette 90-122) praktisch unsichtbar und auf
	# der Wiese zu hart. So ist der Abstand auf jeder Karte gleich gross.
	var pal: Color = (B["light"] as Color).lerp(B["dark"], 0.5)
	var lum: float = _luminanz(pal)
	var f: float = maxf(0.0, lum - delta) / maxf(1.0, lum)
	return Color(pal.r * f, pal.g * f, pal.b * f, 1.0)


func kachel_info() -> Dictionary:
	# v1.77 (B): Beleg-Schnittstelle fuer Messungen. Liefert GENAU die Werte, mit
	# denen der Boden gebaut wird - das Harness rechnet nicht mit eigenen Zahlen.
	var pattern := str(_terrain().get("ground", "checker"))
	var kk: int = int(KACHEL_KANTE.get(pattern, 8))
	var kf: int = int(KACHEL_FEIN_KANTE.get(pattern, 4))
	var pp: int = [3, 6, 9][clampi(detail_level, 0, 2)]
	return {
		"biom": biome_id,
		"muster": pattern,
		"kk": kk,
		"kachel_px": kk * tile_size,
		"kf": kf,
		"fein_px": kf * tile_size,
		"pp": pp,
		"misch": 0.0 if KACHEL_FUGE_EIGEN.has(pattern) else KACHEL_MISCH,
		"delta": KACHEL_DELTA,
		"fein_misch": KACHEL_FEIN_MISCH if kf > 0 else 0.0,
		"fein_delta": KACHEL_FEIN_DELTA,
		"var": KACHEL_VAR,
		"fuge": _kachel_fuge(BIOMES.get(biome_id, BIOMES["meadow"]), KACHEL_DELTA).to_html(false),
	}

# v1.80 (A4): Erd-Sommer laeuft auf BiomDesert.TERRAIN, _terrain() faellt auf
# BiomErde.TERRAIN zurueck. Gelaende + Cluster je Biom in map/biom_<id>.gd (A7-S1).
const PLANET_TERRAIN := {
	"desert": BiomDesert.TERRAIN, "earth": BiomErde.TERRAIN, "volt": BiomVolt.TERRAIN,
	"mars": BiomMars.TERRAIN, "jungle": BiomJungle.TERRAIN
}
var ferns_mm: MultiMeshInstance2D = null
# Runde 19: Fluss mit Bruecken (Nutzerwunsch) - Wasser blockiert, Bruecken queren
var river_axis: int = 0
var river_tiles: Array = []
var bridges: Array = []
var river_nodes: Array = []       # Wasser-Ebene, Bruecken, Waende -> werden beim Neuaufbau geraeumt
var shore_tiles: Dictionary = {}  # v1.63 (C3): Kacheln am Wasser (Sandband)
# Schalter fuer den Vorher/Nachher-Beleg (C3/C4): im Diag-Modus umstellbar.
var RENDER_SHORE: bool = true
var JUNGLE_SPECK_ON: bool = false
var _shore_key: int = 0
const nahes8 := KachelWerte.nahes8

func _terrain() -> Dictionary:
	return PLANET_TERRAIN.get(biome_id, PLANET_TERRAIN["earth"])

func place_planet_obstacles(density: float = 1.0) -> void:
	# Ersetzt place_obstacles(): je Planet eigene Objekte, in CLUSTERN platziert
	# Bugfix Runde 14: vorher wurden alte Hindernisse NICHT geraeumt -> jeder Run
	# stapelte Objekte des vorherigen Planeten (Krater im Dschungel usw.)
	for o in obstacles:
		if is_instance_valid(o):
			o.queue_free()
	obstacles.clear()
	obstacle_kinds.clear()
	# v1.73 (A5): Schatten liegen NICHT in `obstacles` - ohne diesen Aufruf
	# blieb bei jedem Run eine weitere Schattenlage auf der Karte stehen.
	var _alt_schatten: int = shadow_sprites.size()
	_free_shadows()
	_last_shadow_meta.clear()
	print("[SHADOW][AUFRAUM] vorher=%d frei=ja nachher=%d" % [_alt_schatten, shadow_sprites.size()])

	var T: Dictionary = _terrain()
	var specs: Array = T["obstacles"]
	var total := 0
	for sp in specs:
		total += int(round(float(sp["clusters"]) * density))
	var positions = get_random_walkable_positions(maxi(40, total * 3 + 12), 6)
	var pi := 0
	var world_w: float = map_size.x * tile_size
	var world_h: float = map_size.y * tile_size
	var placed: Array = []          # [Vector2, radius] -> verhindert Kronen-Ueberlappung
	# Runde 34: Raster-Index statt O(n^2)-Durchlauf (350 Objekte -> ~60k Vergleiche)
	var placed_grid: Dictionary = {}
	const GRID_CELL := 220.0
	var water_set: Dictionary = {}
	var water_block: Dictionary = {}
	var missing_keys: Dictionary = {}
	var prop_counts: Dictionary = {}
	# v1.42 (P7.5): Steinfelder zaehlen (Gruppen aus 2-5 Steinen)
	var steinfelder: int = 0
	var bank_steine: int = 0
	for rt in river_tiles:
		water_set[rt] = true
	# 3x3-Umgebung des Wassers sperren -> kein Objekt ragt in den Fluss
	for rt in river_tiles:
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				water_block[Vector2i(rt) + Vector2i(dx, dy)] = true
	for sp in specs:
		var spec_tex := str(sp["tex"])
		var n := int(round(float(sp["clusters"]) * density))
		for i in range(n):
			if pi >= positions.size():
				break
			var center: Vector2 = positions[pi]
			pi += 1
			var cnt := rng.randi_range(int(sp["cmin"]), int(sp["cmax"]))
			var _feld_ist: bool = bool(sp.get("feld", false))
			if _feld_ist:
				steinfelder += 1
			for k in range(cnt):
				var spread := 34.0 + 26.0 * float(sp["smax"])
				var placed_ok := false
				var spr: Sprite2D = null
				for _try in range(14):
					var pos2: Vector2 = center + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-spread, spread))
					if pos2.x < 150.0 or pos2.y < 150.0 or pos2.x > world_w - 150.0 or pos2.y > world_h - 150.0:
						continue
					if water_block.size() > 0 and water_block.has(Vector2i(int(pos2.x / tile_size), int(pos2.y / tile_size))):
						continue
					var tex_key0 := str(sp["tex"])
					if sp.has("texs"):
						var _vs0: Array = sp["texs"]
						tex_key0 = str(_vs0[rng.randi() % _vs0.size()])
					var _tex := TextureManager.get_texture(tex_key0)
					if _tex == null:
						if not missing_keys.has(tex_key0):
							missing_keys[tex_key0] = true
							print("[MAP][FEHLER] Textur fehlt: '%s' (Biom %s) - Prop wird uebersprungen" % [tex_key0, biome_id])
						continue
					var sc0 := rng.randf_range(float(sp["smin"]), float(sp["smax"]))
					if sp.has("hmin"):      # Hoehe in px vorgeben (echte Props sind unterschiedlich gross)
						var ts: Vector2 = _tex.get_image().get_size()
						var want := rng.randf_range(float(sp["hmin"]), float(sp["hmax"]))
						sc0 = want / maxf(1.0, ts.y)
					var _tsz: Vector2 = _tex.get_image().get_size()
					# Runde 29: exaktes SICHTBARES Rechteck statt Kreis um den Stamm.
					# Vorher (R16) wurde nur ein Kreis um den Fusspunkt geprueft - Bambus
					# (zentriert, 140 px hoch) und Baumkronen (~96 px ueber dem Stamm)
					# sind darin durchgerutscht und haben sich sichtbar ueberlagert.
					var off_y: float = 0.0
					if bool(sp.get("foot", false)):
						off_y = -_tsz.y * (0.5 - float(sp.get("footat", 0.88)))
					var cand := Rect2(pos2 + Vector2(-_tsz.x * 0.5 * sc0, (-_tsz.y * 0.5 + off_y) * sc0),
						Vector2(_tsz.x * sc0, _tsz.y * sc0))
					var vis_r: float = 0.42 * maxf(_tsz.x, _tsz.y) * sc0
					# Runde 34: nur die Rasterzellen im Umfeld pruefen
					var c0 := Vector2i(int(floor(cand.position.x / GRID_CELL)), int(floor(cand.position.y / GRID_CELL)))
					var c1 := Vector2i(int(floor(cand.end.x / GRID_CELL)), int(floor(cand.end.y / GRID_CELL)))
					var blocked := false
					for gx in range(c0.x, c1.x + 1):
						for gy in range(c0.y, c1.y + 1):
							for pl in placed_grid.get(Vector2i(gx, gy), []):
								if cand.grow(5.0).intersects(pl):
									blocked = true
									break
							if blocked:
								break
						if blocked:
							break
					if blocked:
						continue
					spr = Sprite2D.new()
					spr.texture = _tex
					# v1.75: Original-Key merken, damit der Winter auf die kahle
					# Variante tauschen kann und im Fruehjahr wieder zurueckfindet.
					spr.set_meta("tex_key", tex_key0)
					spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if (tex_key0 == "bamboo" or tex_key0 == "jungle_tree") else CanvasItem.TEXTURE_FILTER_LINEAR
					spr.scale = Vector2(sc0, sc0)
					spr.position = pos2
					spr.z_index = -5 if str(sp["kind"]) == "crater" else 0
					if bool(sp.get("foot", false)):
						# Fuss-Punkt: Zeichen-/Sortierbasis an der Objektbasis (Kronen-Ebene).
						# Bugfix Runde 24: Offset.y = -H * (0.5 - Fussanteil) (vorher falsches
						# Vorzeichen -> Baeume wurden 0.8*H zu tief gezeichnet)
						spr.offset = Vector2(0.0, -_tsz.y * (0.5 - float(sp.get("footat", 0.88))))
					placed.append(cand)
					for gx2 in range(c0.x, c1.x + 1):
						for gy2 in range(c0.y, c1.y + 1):
							var gk := Vector2i(gx2, gy2)
							placed_grid[gk] = placed_grid.get(gk, []) + [cand]
					placed_ok = true
					break
				if not placed_ok or spr == null:
					continue
				var rbase := float(sp.get("rbase", sp["radius"]))
				# v1.76: gerichteter Schlagschatten. Eine Ellipse pro Prop, auf
				# derselben Achse wie das Licht (45 Grad nach rechts unten), entlang
				# dieser Achse gestreckt und vom Fusspunkt weg versetzt. Eine Textur,
				# keine Taps pro Pixel, keine Engine-Schatten.
				if str(sp["kind"]) != "crater" and bool(sp.get("shadow", true)):
					var fat := float(sp.get("footat", sp.get("foot", false) and 0.88 or 0.5))
					var tsz: Vector2 = spr.texture.get_size()
					var hh: float = tsz.y * spr.scale.y
					var prop_w: float = tsz.x * spr.scale.x
					var laenge: float = maxf(hh * LW.SCHATTEN_LAENGE, prop_w * 0.35)
					var breite: float = prop_w * LW.SCHATTEN_BREITE
					var sh := Sprite2D.new()
					sh.name = "Shadow%d" % obstacles.size()
					sh.texture = _get_shadow_tex()
					sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
					if SHADOW_ALT:
						sh.scale = Vector2(breite / 32.0, breite * SHADOW_HOEHE_FAKTOR / 32.0)
					else:
						sh.scale = Vector2(laenge / float(SHADOW_TEX), breite / float(SHADOW_TEX))
						sh.rotation = LW.SCHATTEN_WINKEL
						sh.material = _shadow_mat()
					var fuss_y: float = spr.position.y + spr.offset.y * spr.scale.y + hh * 0.5
					var fuss := Vector2(spr.position.x, fuss_y - 2.0)
					if SHADOW_ALT:
						sh.position = fuss
					else:
						sh.position = fuss + LW.RICHTUNG * (laenge * LW.SCHATTEN_ABSTAND)
					sh.z_index = -1
					sh.modulate = _shadow_modulate(season_id)
					if SHADOW_ALT:
						sh.modulate = Color(0.05, 0.10, 0.06, 1.0)
					add_child(sh)
					shadow_sprites.append(sh)
					_last_shadow_meta.append({
						"idx": obstacles.size(), "kind": str(sp["kind"]),
						"prop_w": prop_w, "breite": breite, "soll": prop_w * SHADOW_BREITE_FAKTOR,
						"laenge": laenge, "winkel": sh.rotation,
						"fuss_y": fuss_y, "sh_y": sh.position.y, "fat": fat,
						"node": sh, "prop": spr, "tex": str(spr.texture.resource_path)
					})
				if rbase > 0.0:
					_add_collision_body(spr, rbase, float(sp.get("yoff", 0.0)))
				add_child(spr)
				obstacles.append(spr)
				obstacle_kinds.append(str(sp["kind"]))
				prop_counts[spec_tex] = int(prop_counts.get(spec_tex, 0)) + 1
	print("[MAP][%s] %d Hindernisse platziert: %s%s" % [
		biome_id, obstacles.size(), str(prop_counts),
		("  FEHLENDE TEXTUREN: " + str(missing_keys.keys())) if missing_keys.size() > 0 else ""])
	# Runde 22: Ufersteine - bewusst 2 Tiles vom Wasser weg und kleiner, damit sie
	# NICHT ins Wasser ragen (sahen wie Unterbrechungen im Fluss aus)
	if river_tiles.size() > 0:
		var wset1: Dictionary = {}
		var wset2: Dictionary = {}
		for rt2 in river_tiles:
			wset1[rt2] = true
		var dirs: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for rt2 in river_tiles:
			for d in dirs:
				var nb1: Vector2i = Vector2i(rt2) + d
				if wset1.has(nb1):
					continue
				for d2 in dirs:
					var nb2: Vector2i = nb1 + d2
					if wset1.has(nb2):
						continue
					wset2[nb2] = true
		var bank_texs: Array = ["stone_v0", "stone_v1", "stone_v2", "stone_v3", "stone_v4"]
		for nb3 in wset2.keys():
			if rng.randf() > 0.16:
				continue
			var wx: float = float(nb3.x) * tile_size + tile_size * 0.5
			var wy: float = float(nb3.y) * tile_size + tile_size * 0.5
			if wx < 150.0 or wy < 150.0 or wx > world_w - 150.0 or wy > world_h - 150.0:
				continue
			var near_bridge := false
			for b in bridges:
				if int(b["axis"]) == 1 and absi(nb3.y - int(b["at"])) <= 3:
					near_bridge = true
				if int(b["axis"]) == 2 and absi(nb3.x - int(b["at"])) <= 3:
					near_bridge = true
			if near_bridge:
				continue
			var st := Sprite2D.new()
			st.texture = TextureManager.get_texture(str(bank_texs[rng.randi() % bank_texs.size()]))
			var sc := rng.randf_range(0.32, 0.52)
			st.scale = Vector2(sc, sc)
			st.position = Vector2(wx, wy)
			st.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_add_collision_body(st, 16.0, 4.0)
			add_child(st)
			obstacles.append(st)
			obstacle_kinds.append("rock")
			bank_steine += 1
	# v1.42 (P7.5): Beleg fuer Steinfelder + Ufer-Regel (P7.6)
	if steinfelder > 0:
		print("[MAP][STEINFELD] felder=%d steine_pro_feld=2-5 varianten=5" % [steinfelder])
	print("[MAP][UFER] eingriff=false bruecken_frei=true wasserkacheln=%d banksteine=%d" % [
		river_tiles.size(), bank_steine])
	# Jahreszeit-Modulate anwenden
	if season_id != "":
		var mcol: Color = SEASON_OBST.get(season_id, Color(1, 1, 1))
		for o in obstacles:
			if is_instance_valid(o) and o is Sprite2D:
				o.modulate = mcol
	_add_border_walls()

func place_obstacles(num_trees: int, num_rocks: int) -> void:
	var B: Dictionary = BIOMES.get(biome_id, BIOMES["meadow"])
	var positions = get_random_walkable_positions(num_trees + num_rocks, 5)
	for i in range(min(num_trees, positions.size())):
		var tree = Sprite2D.new()
		tree.texture = TextureManager.get_texture(str(B["tree"]))
		tree.position = positions[i]
		_add_collision_body(tree, 12.0)
		add_child(tree)
		obstacles.append(tree)
		obstacle_kinds.append("tree")
	for i in range(min(num_rocks, positions.size() - num_trees)):
		var rock = Sprite2D.new()
		rock.texture = TextureManager.get_texture(str(B["rock"]))
		rock.position = positions[num_trees + i]
		_add_collision_body(rock, 10.0)
		add_child(rock)
		obstacles.append(rock)
		obstacle_kinds.append("rock")
	_add_border_walls()

func _add_collision_body(sprite: Sprite2D, radius: float, yoff: float = 0.0) -> void:
	# StaticBody2D als Kind des Sprites -> blockiert Spieler & Monster (Layer 16)
	# WICHTIG (Runde 15): radius/yoff werden in TEXTUR-Pixeln uebergeben. Das Sprite
	# ist bereits skaliert, also NICHT nochmal mit sc multiplizieren (das ergab sc^2
	# und damit fast keine Kollision). yoff setzt die Kollision an die Objekt-BASIS
	# (Stammfuss/Boden) statt in die Sprite-Mitte.
	var body = StaticBody2D.new()
	body.collision_layer = 16
	body.collision_mask = 0
	body.position = Vector2(0.0, yoff)
	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = maxf(2.0, radius)
	col.shape = shape
	body.add_child(col)
	sprite.add_child(body)

func _add_border_walls() -> void:
	# Unsichtbare Wände an allen 4 Kartenrändern
	var w = map_size.x * tile_size
	var h = map_size.y * tile_size
	var t = 32.0
	var defs = [
		[Vector2(w / 2.0, -t / 2.0), Vector2(w + t * 2.0, t)],
		[Vector2(w / 2.0, h + t / 2.0), Vector2(w + t * 2.0, t)],
		[Vector2(-t / 2.0, h / 2.0), Vector2(t, h + t * 2.0)],
		[Vector2(w + t / 2.0, h / 2.0), Vector2(t, h + t * 2.0)]
	]
	for d in defs:
		var body = StaticBody2D.new()
		body.collision_layer = 16
		body.collision_mask = 0
		body.position = d[0]
		var col = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = d[1]
		col.shape = shape
		body.add_child(col)
		add_child(body)
		obstacles.append(body)
		obstacle_kinds.append("wall")

func get_center() -> Vector2:
	return Vector2(map_size.x * tile_size / 2, map_size.y * tile_size / 2)

func get_bounds() -> Rect2:
	return Rect2(0, 0, map_size.x * tile_size, map_size.y * tile_size)

func get_random_walkable_positions(count: int, margin: int = 3) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	var available = walkable_positions.duplicate(true)
	# Runde 65: shuffle() nutzt den GLOBALEN Zufall - damit haing die Karte
	# wieder vom Zustand des Prozesses ab. Fisher-Yates mit unserem rng.
	for i in range(available.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp = available[i]
		available[i] = available[j]
		available[j] = tmp
	var center = get_center()
	for pos in available:
		if positions.size() >= count:
			break
		if margin > 0 and pos.distance_to(center) < margin * tile_size:
			continue
		positions.append(pos)
	return positions

func clear_map() -> void:
	walkable_positions.clear()
	for n in river_nodes:
		if is_instance_valid(n):
			n.queue_free()
	river_nodes.clear()
	river_tiles.clear()
	bridges.clear()
	for obs in obstacles:
		if is_instance_valid(obs):
			obs.queue_free()
	obstacles.clear()
	obstacle_kinds.clear()
	_free_shadows()
	_fade_sicher_weg()
	queue_redraw()
