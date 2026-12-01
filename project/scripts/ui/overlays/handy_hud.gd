# handy_hud.gd — Eigenstaendiges CONTROLLER-HUD fuer das HANDY (Querformat).
# Kein umgeschaltetes Bildschirm-Panel: eigene Kopfzeile (Spieler + HP),
# Chips fuer Runde/Score/Muenzen unten die Daumen-Zonen fuer Joystick und
# Feuerknopf. Alles wird in _ready() gebaut - KEINE Szene noetig.
#
# ORIENTIERUNG: QUERFORMAT ZWINGEND (project.godot: Sensor Landscape).
# Skalierung ueber _k() an der kurzen Kante, Anker statt fester Pixel -
# 1920x1080 (Godot-Standard) und 2712x1220 (Handy 20:9) beide abgedeckt.
#
# Steuerung bleibt in scripts/ui/hud.gd (touch_joystick.gd / ShootButton):
# diese Datei liefert NUR Platzhalter mit Position + Groesse (siehe
# joystick_rechteck() / feuer_rechteck()) und die public API unten.
class_name HandyHud
extends CanvasLayer

# v1.88 (P1): Der Sitz fordert eine neue Runde an (Tod -> RUNDE VORBEI).
signal neustart_gewuenscht

const UiStyle = preload("res://scripts/ui/ui_style.gd")

# v1.88 (P0): Alle Werte kommen aus UiStyle — keine eigenen Farben mehr.
const GELB := UiStyle.COMIC_YELLOW
const PAPIER := UiStyle.COMIC_PAPER
const ROT := UiStyle.ROT
const GRUEN := UiStyle.GRUEN
const BLAU := UiStyle.BLAU
const GOLD := UiStyle.GOLD
const CYAN := UiStyle.CYAN

# Platzhalter-Masse (Basis 1920x1080, werden mit _k() skaliert)
const JOYSTICK_SEITE := 340.0     # rund, unten links
const FEUER_SEITE := 220.0        # rund, unten rechts (>= 96 px Mindest-Touch)
const RAND := UiStyle.RAND       # Abstand zum Bildrand (Token)

# Bautueche (wird in _ready() gefuellt)
var wurzel: Control = null
var _name_label: Label = null
var _slot_chip: PanelContainer = null
var _hp_bar: ProgressBar = null
var _hp_label: Label = null
var _waffe_chip: PanelContainer = null
var _runde_chip: PanelContainer = null
var _score_chip: PanelContainer = null
var _muenzen_chip: PanelContainer = null
var _joystick_box: PanelContainer = null
var _feuer_box: PanelContainer = null

var _hp: int = 0
var _hp_max: int = 0


func _ready() -> void:
	layer = 40                      # ueber dem Spiel-HUD, unter Menue-Overlays
	visible = false                 # zeigen(true) schaltet es ein
	_bauen()
	print("[HANDYHUD][SET] bereit=true format=quer k=%.2f layer=40 sichtbar=false" % _k())


# ---------------------------------------------------------------
# Skalierung: Querformat, kurze Kante (wie handy_shop.gd)
# ---------------------------------------------------------------
func _k() -> float:
	var vt: Viewport = get_viewport()
	if vt == null:
		# Frueher Aufruf vor dem Betreten des Baums - Sicherheitswert.
		print("[HANDYHUD][FEHLER] widget=viewport grund=null fallback_k=1.0")
		return 1.0
	var vp: Vector2 = vt.get_visible_rect().size
	return clampf(minf(vp.y / 900.0, vp.x / 1600.0), 0.45, 1.60)


func _gib(name: String, node: Variant) -> bool:
	# Gemeinsamer Fehlerwächter: fehltes/zerstoertes Widget -> [FEHLER]-Log.
	if node != null and is_instance_valid(node) and (node as Node).is_inside_tree():
		return true
	print("[HANDYHUD][FEHLER] widget=%s grund=fehlt_oder_ungueltig" % name)
	return false


# ---------------------------------------------------------------
# Aufbau (alles in _ready(), kein Szenen-File)
# ---------------------------------------------------------------
func _bauen() -> void:
	var k: float = _k()

	wurzel = Control.new()
	wurzel.name = "HandyHudWurzel"
	wurzel.set_anchors_preset(Control.PRESET_FULL_RECT)
	wurzel.set_offsets_preset(Control.PRESET_FULL_RECT)
	# Nur Platzhalter: die echte Bedienung liegt in hud.gd -> kein Klickfang.
	wurzel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wurzel)

	# ---- Durchgehende Kopfleiste -----------------------------------------
	# Keine drei Ecken mehr: Muenzen, Spieler+HP und Runde/Score sitzen in EINER
	# Leiste ueber die volle Breite, mittig ausbalanciert (Nutzerbefund v1.87).
	var leiste := PanelContainer.new()
	leiste.name = "KopfLeiste"
	leiste.set_anchors_preset(Control.PRESET_TOP_WIDE)
	# v1.88: Leiste nicht ueber die volle Breite ziehen - ab 1720 px Grundbreite
	# zentriert begrenzen, sonst reissen die Expander die Gruppen auseinander.
	var vp0: Vector2 = _vp_size()
	var max_b: float = minf(1720.0 * k, vp0.x - 2.0 * RAND * k)
	var seite: float = (vp0.x - max_b) * 0.5
	leiste.offset_left = seite
	leiste.offset_right = -seite
	leiste.offset_top = 10.0 * k
	leiste.add_theme_stylebox_override("panel", UiStyle._hud_comic_sb(0.82, GELB, int(14.0 * k), int(16.0 * k)))
	leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wurzel.add_child(leiste)

	var zeile := HBoxContainer.new()
	zeile.name = "Leiste"
	zeile.alignment = BoxContainer.ALIGNMENT_CENTER
	zeile.add_theme_constant_override("separation", int(18.0 * k))
	zeile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	leiste.add_child(zeile)

	_muenzen_chip = _chip("MUENZEN 0", GOLD, int(30.0 * k))
	_muenzen_chip.name = "MuenzenChip"
	zeile.add_child(_muenzen_chip)

	var platz_links := Control.new()
	platz_links.name = "PlatzLinks"
	platz_links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	platz_links.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.add_child(platz_links)

	# Mitte: Spielername + Slot, darunter HP-Balken mit Zahl
	var kopf := VBoxContainer.new()
	kopf.name = "Kopf"
	kopf.add_theme_constant_override("separation", int(UiStyle.GAP_M * k))
	kopf.alignment = BoxContainer.ALIGNMENT_CENTER
	kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.add_child(kopf)

	var namen_row := HBoxContainer.new()
	namen_row.name = "NamenRow"
	namen_row.add_theme_constant_override("separation", int(14.0 * k))
	namen_row.alignment = BoxContainer.ALIGNMENT_CENTER
	namen_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kopf.add_child(namen_row)

	_name_label = Label.new()
	_name_label.name = "SpielerName"
	_name_label.text = "SPIELER"
	_name_label.label_settings = UiStyle._make_label_settings(int(UiStyle.FS_L * k), UiStyle.TEXT, 9)
	_name_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	namen_row.add_child(_name_label)

	_slot_chip = _chip("HANDY", BLAU, int(30.0 * k))
	_slot_chip.name = "SlotChip"
	namen_row.add_child(_slot_chip)

	# HP: Balken + Zahl daneben (Zahl NIE im Balken - sonst unlesbar)
	var hp_row := HBoxContainer.new()
	hp_row.name = "HpRow"
	hp_row.add_theme_constant_override("separation", int(10.0 * k))
	hp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kopf.add_child(hp_row)

	_hp_bar = ProgressBar.new()
	_hp_bar.name = "HpBar"
	_hp_bar.custom_minimum_size = Vector2(300.0 * k, 30.0 * k)
	_hp_bar.min_value = 0.0
	_hp_bar.max_value = 5.0
	_hp_bar.value = 5.0
	_hp_bar.show_percentage = false
	_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hb_bg := StyleBoxFlat.new()
	hb_bg.bg_color = Color(0.24, 0.26, 0.33, 1.0)
	hb_bg.border_color = Color(0.62, 0.66, 0.76)
	hb_bg.set_border_width_all(int(maxf(2.0, minf(UiStyle.BORDER_M * k, 6.0))))
	hb_bg.set_corner_radius_all(int(7.0 * k))
	_hp_bar.add_theme_stylebox_override("background", hb_bg)
	var hb_fg := StyleBoxFlat.new()
	hb_fg.bg_color = ROT
	hb_fg.set_corner_radius_all(int(6.0 * k))
	_hp_bar.add_theme_stylebox_override("fill", hb_fg)
	hp_row.add_child(_hp_bar)

	_hp_label = Label.new()
	_hp_label.name = "HpZahl"
	_hp_label.text = "5/5"
	_hp_label.label_settings = UiStyle._make_label_settings(int(36.0 * k), GELB, 8)
	_hp_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row.add_child(_hp_label)

	_waffe_chip = _chip("WAFFE: -", CYAN, int(24.0 * k))
	_waffe_chip.name = "WaffeChip"
	_waffe_chip.visible = false
	_waffe_chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kopf.add_child(_waffe_chip)

	var platz_rechts := Control.new()
	platz_rechts.name = "PlatzRechts"
	platz_rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	platz_rechts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.add_child(platz_rechts)

	var info_row := HBoxContainer.new()
	info_row.name = "InfoRow"
	info_row.add_theme_constant_override("separation", int(12.0 * k))
	info_row.alignment = BoxContainer.ALIGNMENT_END
	info_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeile.add_child(info_row)

	_runde_chip = _chip("RUNDE 1", GELB, int(30.0 * k))
	_runde_chip.name = "RundeChip"
	info_row.add_child(_runde_chip)

	_score_chip = _chip("SCORE 0", GRUEN, int(30.0 * k))
	_score_chip.name = "ScoreChip"
	info_row.add_child(_score_chip)

	# KEINE Platzhalter mehr: Joystick und Schuss-Button existieren in hud.gd.
	# Ein zweiter Ring darueber sah doppelt aus (Nutzerbefund v1.87).

	# ---- Hintergrund: damit das Controller-Bild nicht nackt-grau ist --------
	_baue_hintergrund()

	# ---- Overlay "RUNDE VORBEI" (v1.88 P1) ------------------------------
	_over_sp = Control.new()
	_over_sp.name = "OverKarte"
	_over_sp.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over_sp.mouse_filter = Control.MOUSE_FILTER_STOP
	_over_sp.visible = false
	wurzel.add_child(_over_sp)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.06, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over_sp.add_child(dim)

	var box := PanelContainer.new()
	box.name = "OverBox"
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.add_theme_stylebox_override("panel", UiStyle._hud_comic_sb(0.97, GELB, int(18.0 * k), int(28.0 * k)))
	_over_sp.add_child(box)

	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", int(UiStyle.GAP_M * k))
	box.add_child(spalte)

	var titel := Label.new()
	titel.name = "OverTitel"
	titel.text = "RUNDE VORBEI"
	titel.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	titel.label_settings = UiStyle._make_label_settings(int(UiStyle.FS_XXL * k), ROT, 10)
	spalte.add_child(titel)

	var unter := Label.new()
	unter.name = "OverText"
	unter.text = "Alle sind gefallen."
	unter.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	unter.label_settings = UiStyle._make_label_settings(int(UiStyle.FS_S * k), UiStyle.TEXT_DIM, 6)
	spalte.add_child(unter)

	_over_btn = Button.new()
	_over_btn.name = "NeueRunde"
	_over_btn.text = "NEUE RUNDE"
	_over_btn.custom_minimum_size = Vector2(420.0 * k, maxf(UiStyle.TOUCH_MIN * k, 84.0 * k))
	_over_btn.add_theme_font_size_override("font_size", int(UiStyle.FS_L * k))
	_over_btn.add_theme_stylebox_override("normal", UiStyle._comic_button_sb(GRUEN))
	_over_btn.add_theme_stylebox_override("pressed", UiStyle._comic_button_sb(GRUEN, true))
	_over_btn.add_theme_stylebox_override("hover", UiStyle._comic_button_sb(GRUEN))
	_over_btn.pressed.connect(func() -> void:
		print("[HANDYHUD][OVER] knopf=neue_runde gedrueckt")
		neustart_gewuenscht.emit())
	spalte.add_child(_over_btn)

	print("[HANDYHUD][SET] bau=fertig k=%.2f chips=4 platzhalter=0 grund=hud_gd_hat_controls" % k)


# ---------------------------------------------------------------
# Hintergrund (eigener Layer UNTER den echten Controls)
# ---------------------------------------------------------------
var _bg_layer: CanvasLayer = null
var _over_sp: Control = null
var _over_btn: Button = null
var _phase: String = "fight"


func _baue_hintergrund() -> void:
	# v1.88: Gestalteter Comic-Hintergrund statt nacktem Verlauf. Alles
	# prozedural gezeichnet (kein Asset): Halbton-Druckraster, Speed-Lines,
	# zwei schraege Panels und ein dezentes Logo - passend zum Spielstil.
	if _bg_layer != null and is_instance_valid(_bg_layer):
		return
	_bg_layer = CanvasLayer.new()
	_bg_layer.name = "HandyHintergrund"
	_bg_layer.layer = 2          # unter HUD und Controls
	add_child(_bg_layer)
	var kunst := Control.new()
	kunst.name = "ComicBG"
	kunst.set_anchors_preset(Control.PRESET_FULL_RECT)
	kunst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kunst.draw.connect(_zeichne_comic_bg.bind(kunst))
	_bg_layer.add_child(kunst)
	print("[HANDYHUD][HINTERGRUND] layer=%d comic=halbton+speedlines+panels+logo" % _bg_layer.layer)


func _zeichne_comic_bg(c: Control) -> void:
	var vp: Vector2 = _vp_size()
	var k: float = _k()
	var kurz: float = minf(vp.x, vp.y)
	var mitte: Vector2 = vp * 0.5
	# 1) Grundverlauf
	var stufen: int = 40
	for i in range(stufen):
		var t: float = float(i) / float(stufen)
		c.draw_rect(Rect2(0, vp.y * t, vp.x, vp.y / float(stufen) + 2.0),
			UiStyle.BG_OBEN.lerp(UiStyle.BG_UNTEN, pow(t, 0.8)))
	# 2) Speed-Lines: laufen nach aussen aus der Mitte, nur am Rand sichtbar
	var linien: int = 54
	for i in range(linien):
		var w: float = TAU * float(i) / float(linien) + 0.07
		var r0: float = kurz * (0.30 + 0.06 * sin(float(i) * 1.7))
		var r1: float = maxf(vp.x, vp.y) * 1.2
		var d := Vector2(cos(w), sin(w))
		c.draw_line(mitte + d * r0, mitte + d * r1, Color(1, 1, 1, 0.030), 4.0 * k)
	# 3) Halbton: Punkte wachsen zum Rand (Comic-Druckraster)
	var schritt: float = 30.0 * k
	var y: float = 0.0
	while y < vp.y:
		var x: float = 0.0
		while x < vp.x:
			var d2: float = Vector2(x, y).distance_to(mitte) / maxf(1.0, kurz)
			var rad: float = lerpf(0.9, 4.0, clampf(d2, 0.0, 1.0)) * k
			c.draw_circle(Vector2(x, y), rad, Color(1, 1, 1, 0.065))
			x += schritt
		y += schritt
	# 4) Zwei schraege Comic-Panels als Deko
	# Panels vollständig im Bild (vorher lagen sie halb ausserhalb und wirkten
	# wie ein Zufall statt wie Deko).
	var panels: Array = [
		[Vector2(vp.x * 0.17, vp.y * 0.62), Vector2(kurz * 0.24, kurz * 0.24), -6.0],
		[Vector2(vp.x * 0.83, vp.y * 0.62), Vector2(kurz * 0.22, kurz * 0.26), 7.0],
	]
	for p in panels:
		var pos: Vector2 = p[0]
		var gr: Vector2 = p[1]
		c.draw_set_transform(pos, deg_to_rad(float(p[2])), Vector2.ONE)
		var r := Rect2(-gr * 0.5, gr)
		c.draw_rect(r, Color(0, 0, 0, 0.20), true)
		c.draw_rect(r, Color(1.0, 0.80, 0.22, 0.14), false, 5.0 * k)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 5) Dezentes Logo in der Mitte (unter der Kopfleiste, ueber den Daumen)
	var f: Font = ThemeDB.fallback_font
	if f != null:
		var fs: int = int(kurz * 0.095)
		var ylo: float = mitte.y + kurz * 0.04
		c.draw_string(f, Vector2(0, ylo), "COMIC SHOOTER", HORIZONTAL_ALIGNMENT_CENTER,
			vp.x, fs, Color(0, 0, 0, 0.16))
		c.draw_string(f, Vector2(0, ylo), "COMIC SHOOTER", HORIZONTAL_ALIGNMENT_CENTER,
			vp.x, fs, Color(1, 1, 1, 0.060))


# ---------------------------------------------------------------
# Bausteine
# ---------------------------------------------------------------
func _chip(text: String, akzent: Color, size: int) -> PanelContainer:
	var c := PanelContainer.new()
	c.add_theme_stylebox_override("panel",
		UiStyle._hud_comic_sb(0.94, akzent, int(14.0 * maxf(size / 30.0, 1.0)), int(12.0)))
	var l := Label.new()
	l.name = "Text"
	l.text = text
	l.label_settings = UiStyle._make_label_settings(size, Color(1, 1, 1), 6)
	l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(l)
	c.set_meta("label", l)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _chip_text(chip: PanelContainer, text: String) -> void:
	if not _gib(str(chip.name) if chip != null else "chip", chip):
		return
	var l: Variant = chip.get_meta("label", null)
	if l == null or not is_instance_valid(l):
		print("[HANDYHUD][FEHLER] widget=%s grund=label_fehlt text=%s" % [str(chip.name), text])
		return
	(l as Label).text = text


func _kreis(name: String, text: String, seite: float, fuell: Color, rand_farbe: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = name
	var sb := StyleBoxFlat.new()
	sb.bg_color = fuell
	sb.border_color = rand_farbe
	sb.set_border_width_all(int(6.0 * maxf(seite / 220.0, 1.0)))
	# Volle Rundung = echter Kreis
	sb.set_corner_radius_all(int(seite * _k() * 0.5))
	sb.shadow_color = Color(0, 0, 0, 0.40)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(4, 6)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.name = "Text"
	l.text = text
	l.label_settings = UiStyle._make_label_settings(int(30.0 * _k()), rand_farbe, 7)
	l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	p.set_meta("label", l)
	return p


# ---------------------------------------------------------------
# Oeffentliche API fuer die Verdrahtung
# ---------------------------------------------------------------
func setze_spieler(name: String, slot: int) -> void:
	if not _gib("SpielerName", _name_label):
		return
	_name_label.text = name if name != "" else "SPIELER"
	var chip_text: String = "HANDY" if slot <= 0 else "P%d \u00b7 HANDY" % slot
	_chip_text(_slot_chip, chip_text)
	print("[HANDYHUD][SET] spieler=\"%s\" slot=%d chip=\"%s\"" % [name, slot, chip_text])


func setze_hp(hp: int, max_hp: int) -> void:
	# v1.90: Vibration bei Treffer (LP sinkt), nur auf Mobilgeraeten.
	if hp >= 0 and hp < _hp:
		Input.vibrate_handheld(90)
	if max_hp <= 0:
		print("[HANDYHUD][FEHLER] hp=%d max_hp=%d grund=max_hp_nicht_positiv" % [hp, max_hp])
		return
	if not _gib("HpBar", _hp_bar) or not _gib("HpZahl", _hp_label):
		return
	_hp = clampi(hp, 0, max_hp)
	_hp_max = max_hp
	_hp_bar.max_value = float(max_hp)
	_hp_bar.value = float(_hp)
	_hp_label.text = "%d/%d" % [_hp, max_hp]
	# Farbe nach Fuellstand: volle/gute HP rot wie die Herzen, kritisch dunkelrot,
	# Ueberheilung gold. Faerbung am FILL-Stylebox, kein Neuaufbau.
	var fill: StyleBoxFlat = _hp_bar.get_theme_stylebox("fill", "ProgressBar") as StyleBoxFlat
	if fill != null:
		if _hp <= 0:
			fill.bg_color = Color(0.35, 0.05, 0.07)
		elif float(_hp) / float(_hp_max) <= 0.3:
			fill.bg_color = Color(1.0, 0.35, 0.15)
		elif _hp >= _hp_max:
			fill.bg_color = ROT.lightened(0.10)
		else:
			fill.bg_color = ROT
	print("[HANDYHUD][SET] hp=%d max_hp=%d anzeige=\"%s\"" % [_hp, _hp_max, _hp_label.text])


func setze_runde(r: int) -> void:
	if not _gib("RundeChip", _runde_chip):
		return
	var t: String = "RUNDE %d" % maxi(r, 0)
	_chip_text(_runde_chip, t)
	print("[HANDYHUD][SET] runde=%d text=\"%s\"" % [r, t])


func setze_score(s: int) -> void:
	if not _gib("ScoreChip", _score_chip):
		return
	var t: String = "SCORE %d" % s
	_chip_text(_score_chip, t)
	print("[HANDYHUD][SET] score=%d text=\"%s\"" % [s, t])


func setze_muenzen(m: int) -> void:
	if not _gib("MuenzenChip", _muenzen_chip):
		return
	var t: String = "MUENZEN %d" % maxi(m, 0)
	_chip_text(_muenzen_chip, t)
	print("[HANDYHUD][SET] muenzen=%d text=\"%s\"" % [m, t])


func setze_waffe(text: String) -> void:
	if not _gib("WaffeChip", _waffe_chip):
		return
	_waffe_chip.visible = text != ""
	_chip_text(_waffe_chip, "WAFFE: " + text if text != "" else "WAFFE: -")
	print("[HANDYHUD][SET] waffe=\"%s\" sichtbar=%s" % [text, str(text != "")])


func setze_phase(ph: String) -> void:
	# v1.88 (P1): "over" blendet die Neustart-Karte ein, alles andere aus.
	if ph == _phase:
		return
	_phase = ph
	if _over_sp != null and is_instance_valid(_over_sp):
		_over_sp.visible = (ph == "over")
		# v1.97 (B196-7): Nur in "over" darf die Karte Touches schlucken.
		# Im Fight MUSS sie IGNORE sein, sonst friert der Joystick ein,
		# selbst wenn die Karte aus einem Alt-Zustand noch sichtbar ist.
		_over_sp.mouse_filter = Control.MOUSE_FILTER_STOP if ph == "over" else Control.MOUSE_FILTER_IGNORE
		if ph == "over":
			print("[HANDYHUD][OVER] phase=over knopf=neue_runde")
		else:
			print("[HANDYHUD][OVER] phase=%s overlay=aus" % ph)


func zeigen(an: bool) -> void:
	visible = an
	print("[HANDYHUD][SET] sichtbar=%s format=quer" % str(an))


# ---------------------------------------------------------------
# Platzhalter-Rechtecke fuer die Steuerung in hud.gd
# (Werte in VIEWPORT-Pixeln, abgeleitet aus denselben Ankern wie die Boxen)
# ---------------------------------------------------------------
func _vp_size() -> Vector2:
	var vt: Viewport = get_viewport()
	if vt == null:
		return Vector2(1920, 1080)
	return vt.get_visible_rect().size


func joystick_rechteck() -> Rect2:
	var k: float = _k()
	var vp: Vector2 = _vp_size()
	return Rect2(RAND * k, vp.y - (JOYSTICK_SEITE + RAND) * k,
		JOYSTICK_SEITE * k, JOYSTICK_SEITE * k)


func feuer_rechteck() -> Rect2:
	var k: float = _k()
	var vp: Vector2 = _vp_size()
	return Rect2(vp.x - (FEUER_SEITE + RAND) * k, vp.y - (FEUER_SEITE + RAND) * k,
		FEUER_SEITE * k, FEUER_SEITE * k)
