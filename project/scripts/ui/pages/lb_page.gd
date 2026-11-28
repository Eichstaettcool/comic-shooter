class_name LbPage
extends RefCounted

# v1.81 (E5): Bestenliste neu gebaut nach `scratch/lb_ui_v181.md`.
#
# Aufbau von oben nach unten:
#   1. Podest - die drei Sieger, Platz 1 gross und mittig
#   2. Segmentierte Filter - Modus und Grad, je EIN Tap, aktiver Wert markiert
#   3. Dichte Rangliste 4..100 im Scroll (Rang, Level-Abzeichen, Name, Punkte)
#   4. Eigene Zeile fest angeheftet
#   5. ZURUECK unten mittig, getrennt von den Filtern
#
# Vier Zustaende: ok / leer / offline / fehler. Bei "fehler" wird die alte Liste
# GELEERT - der alte Fehler war, dass unter "LISTE NICHT LADBAR" noch die Zeilen
# des vorigen Filters standen.
#
# Behebt aus dem Entwurf:
#   - HARDCORE war im Runden-Modus ein dauerhaft leeres Board -> dort HART
#   - WELLEN war nicht erreichbar, obwohl Scores dafuer abgegeben werden
#   - Filterwechsel kostete bis zu 4 Taps -> jetzt 1 Tap je Achse
#   - Filterknoepfe waren 60 px hoch -> jetzt >= 64 px

var host: Node = null

var _podest: HBoxContainer = null
var _liste: VBoxContainer = null
var _eigene_box: HBoxContainer = null
var _status: Label = null
var _scroll: ScrollContainer = null
var _filter_box: VBoxContainer = null

var _modus: String = "ENDLOS"
var _stufe: String = "NORMAL"
var _eigene_id: String = ""
var _zustand: String = "laden"
var _zeilen: Array = []

# Modus-Achse: ENDLOS / RUNDEN (der Wellen-Modus ist seit v1.85 entfernt)
const MODI := ["ENDLOS", "RUNDEN"]
# Grad-Achse. Der Runden-Modus kennt nur leicht|normal|schwer|hart (rounds.gd:18),
# deshalb heisst der oberste Grad dort HART statt HARDCORE.
const STUFEN_ENDLOS := ["LEICHT", "NORMAL", "SCHWER", "HARDCORE"]
const STUFEN_RUNDEN := ["LEICHT", "NORMAL", "SCHWER", "HART"]

const ZEILEN_MAX: int = 100
const KNOOPF_H: int = 64

var _modus_knoepfe: Array = []
var _stufe_knoepfe: Array = []


func _open_lb_page() -> void:
	if host.lb_page == null:
		_build_lb_page()
	host._close_pages()
	host.lb_page.show()
	host.lb_page.set_meta("offen", true)
	var lb = _lb()
	if lb != null and not lb.rows_ready.is_connected(_on_rows):
		lb.rows_ready.connect(_on_rows)
	if lb != null and not lb.status_changed.is_connected(_on_status):
		lb.status_changed.connect(_on_status)
	print("[LB][SEITE] offen=true modus=%s stufe=%s" % [_modus, _stufe])
	_lade()


# ---------------------------------------------------------------- Signale

func _on_rows(zeilen: Array) -> void:
	if host == null or host.lb_page == null or not host.lb_page.visible:
		return
	_zeilen = zeilen
	_zustand = "ok" if not zeilen.is_empty() else "leer"
	_rendere()


func _on_status(zustand: String, text: String) -> void:
	if host == null or host.lb_page == null or not host.lb_page.visible:
		return
	if zustand == "ok":
		return
	_zustand = zustand
	if zustand == "fehler" or zustand == "offline":
		# v1.81: Liste LEEREN - vorher blieben die alten Zeilen stehen
		_zeilen = []
		_rendere()
	_setze_status(text)


func _lb():
	return Engine.get_main_loop().root.get_node_or_null("Leaderboard")


func _lade() -> void:
	_zustand = "laden"
	_setze_status("LADE BESTENLISTE …")
	var lb = _lb()
	if lb == null:
		_zustand = "fehler"
		_setze_status("KEIN ONLINE-ZUGANG KONFIGURIERT")
		print("[LB][FEHLER] autoload=Leaderboard fehlt")
		return
	lb.call("fetch", _modus, _stufe)
	if str(lb.get("zustand")) == "unkonfiguriert":
		_setze_status("KEIN ONLINE-ZUGANG KONFIGURIERT")


# ---------------------------------------------------------------- Aufbau

func _build_lb_page() -> void:
	var g = host.get("game_manager")
	if g != null:
		_modus = "RUNDEN" if int(g.get("game_mode")) == 2 else "ENDLOS"
		var st: String = str(g.get("round_difficulty")) if int(g.get("game_mode")) == 2 \
			else Balance.stufe_von_index(int(g.get("difficulty")))
		_stufe = st.to_upper()
		print("[LB][FILTER] start=%s/%s (letzter run)" % [_modus, _stufe])

	var page: Control = host._make_page("BESTENLISTE")
	host.lb_page = page
	var box: VBoxContainer = host._page_box(page)
	box.add_theme_constant_override("separation", 10)
	_filter_box = box

	# --- 1. Podest ---------------------------------------------------------
	_podest = HBoxContainer.new()
	_podest.name = "LbPodest"
	_podest.alignment = BoxContainer.ALIGNMENT_CENTER
	_podest.add_theme_constant_override("separation", 14)
	_podest.custom_minimum_size = Vector2(1180, 190)
	_podest.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_podest)

	# --- 2. Filter ---------------------------------------------------------
	box.add_child(_filterreihe("MODUS", MODI, "_on_modus_gewaehlt", _modus_knoepfe))
	print("[LB][MODI] angeboten=%s wellen=false" % str(MODI))
	box.add_child(_filterreihe("GRAD", _stufen(), "_on_stufe_gewaehlt", _stufe_knoepfe))
	_markiere_filter()

	# --- Statuszeile -------------------------------------------------------
	_status = Label.new()
	_status.name = "LbStatus"
	_status.text = "LADE BESTENLISTE …"
	_status.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_status.label_settings = host._make_label_settings(24, Color(0.85, 0.92, 1.0), 4)
	box.add_child(_status)

	# --- 3. Rangliste ------------------------------------------------------
	_scroll = ScrollContainer.new()
	_scroll.name = "LbScroll"
	_scroll.custom_minimum_size = Vector2(1180, 340)
	_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)

	_liste = VBoxContainer.new()
	_liste.name = "LbListe"
	_liste.custom_minimum_size = Vector2(1140, 0)
	_liste.add_theme_constant_override("separation", 3)
	_scroll.add_child(_liste)

	# --- 4. Eigene Zeile, angeheftet ---------------------------------------
	_eigene_box = HBoxContainer.new()
	_eigene_box.name = "LbEigene"
	_eigene_box.custom_minimum_size = Vector2(1180, 56)
	_eigene_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_eigene_box.add_theme_constant_override("separation", 18)
	box.add_child(_eigene_box)

	# --- 5. ZURUECK, getrennt unten mittig ---------------------------------
	var back: Button = host._make_pixel_button("ZURUECK", Color(0.30, 0.34, 0.44), 26)
	back.name = "LbZurueck"
	page.add_child(back)
	back.anchor_left = 0.5
	back.anchor_right = 0.5
	back.anchor_top = 1.0
	back.anchor_bottom = 1.0
	back.offset_left = -190.0
	back.offset_right = 190.0
	back.offset_top = -96.0
	back.offset_bottom = -28.0
	back.z_index = 210
	back.custom_minimum_size = Vector2(380, 68)
	back.pressed.connect(_on_zurueck)

	await host.get_tree().process_frame
	var r: Rect2 = back.get_global_rect()
	print("[LB][LAYOUT] zurueck_rect=(%.0f,%.0f)-(%.0f,%.0f) canvas=(%.0f,%.0f)" % [
		r.position.x, r.position.y, r.end.x, r.end.y,
		host.get_viewport().get_visible_rect().size.x,
		host.get_viewport().get_visible_rect().size.y])


func _filterreihe(titel: String, werte: Array, methode: String, sammlung: Array) -> HBoxContainer:
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 8)
	var lab: Label = Label.new()
	lab.text = titel
	lab.custom_minimum_size = Vector2(120, KNOOPF_H)
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.label_settings = host._make_label_settings(22, Color(0.70, 0.76, 0.88), 4)
	reihe.add_child(lab)
	for w in werte:
		var b: Button = host._make_pixel_button(str(w), Color(0.24, 0.27, 0.36), 22)
		b.custom_minimum_size = Vector2(200, KNOOPF_H)
		var wert: String = str(w)
		b.pressed.connect(Callable(self, methode).bind(wert))
		reihe.add_child(b)
		sammlung.append(b)
	return reihe


func _stufen() -> Array:
	return STUFEN_RUNDEN if _modus == "RUNDEN" else STUFEN_ENDLOS


func _markiere_filter() -> void:
	# Aktiver Wert wird farblich markiert - nicht nur im Knopftext
	for b in _modus_knoepfe:
		var aktiv: bool = str(b.text) == _modus
		b.modulate = Color(1, 1, 1) if aktiv else Color(0.62, 0.66, 0.76)
	var stufen: Array = _stufen()
	for i in range(_stufe_knoepfe.size()):
		var b2 = _stufe_knoepfe[i]
		var aktiv2: bool = i < stufen.size() and str(stufen[i]) == _stufe
		b2.modulate = Color(1, 1, 1) if aktiv2 else Color(0.62, 0.66, 0.76)


# ---------------------------------------------------------------- Filter

func _on_modus_gewaehlt(wert: String) -> void:
	if wert == _modus:
		return
	_modus = wert
	if _modus == "RUNDEN" and _stufe == "HARDCORE":
		_stufe = "HART"
	elif _modus != "RUNDEN" and _stufe == "HART":
		_stufe = "SCHWER"
	_baue_gradreihe_neu()
	print("[LB][UI] filter_modus=%s filter_stufe=%s zustand=wechsel" % [_modus, _stufe])
	_lade()


func _on_stufe_gewaehlt(wert: String) -> void:
	if wert == _stufe:
		return
	_stufe = wert
	_markiere_filter()
	print("[LB][UI] filter_modus=%s filter_stufe=%s zustand=wechsel" % [_modus, _stufe])
	_lade()


func _baue_gradreihe_neu() -> void:
	# Die Grad-Reihe hat je nach Modus andere Werte (HART vs HARDCORE)
	if _stufe_knoepfe.is_empty():
		return
	var alte: Node = _stufe_knoepfe[0].get_parent()
	_stufe_knoepfe.clear()
	var neue: HBoxContainer = _filterreihe("GRAD", _stufen(), "_on_stufe_gewaehlt", _stufe_knoepfe)
	if _filter_box != null and is_instance_valid(_filter_box):
		_filter_box.add_child(neue)
		_filter_box.move_child(neue, 2)
	if alte != null and is_instance_valid(alte):
		alte.queue_free()
	_markiere_filter()


# ---------------------------------------------------------------- Zeichnen

func _rendere() -> void:
	if _liste == null or not is_instance_valid(_liste):
		return
	for c in _liste.get_children():
		c.queue_free()
	if _podest != null and is_instance_valid(_podest):
		for p in _podest.get_children():
			p.queue_free()
	if _eigene_box != null and is_instance_valid(_eigene_box):
		for e in _eigene_box.get_children():
			e.queue_free()

	var lb = _lb()
	_eigene_id = str(lb.get("playfab_id")) if lb != null else ""

	if _zeilen.is_empty():
		_setze_status("NOCH KEINE EINTRAEGE" if _zustand != "offline" else "OFFLINE - DEIN BESTER")
		_baue_eigene_zeile(null)
		print("[LB][UI] filter_modus=%s filter_stufe=%s zustand=%s zeilen=0" % [
			_modus, _stufe, _zustand])
		return

	_setze_status("%d EINTRAEGE" % _zeilen.size())
	var top3: Array = []
	for i in range(mini(3, _zeilen.size())):
		top3.append(_zeilen[i])
	_baue_podest(top3)
	for i in range(3, mini(ZEILEN_MAX, _zeilen.size())):
		_liste.add_child(_zeile(_zeilen[i], false))
	_baue_eigene_zeile(_finde_eigene())
	print("[LB][UI] filter_modus=%s filter_stufe=%s zustand=%s zeilen=%d" % [
		_modus, _stufe, _zustand, _zeilen.size()])


func _finde_eigene():
	if _eigene_id == "":
		return null
	for z in _zeilen:
		if str((z as Dictionary).get("pid", "")) == _eigene_id:
			return z
	return null


func _baue_podest(drei: Array) -> void:
	if _podest == null or not is_instance_valid(_podest):
		return
	# Platz 1 in die Mitte
	var reihenfolge: Array = []
	if drei.size() >= 2:
		reihenfolge.append(drei[1])
	if drei.size() >= 1:
		reihenfolge.append(drei[0])
	if drei.size() >= 3:
		reihenfolge.append(drei[2])
	for idx in range(reihenfolge.size()):
		var z: Dictionary = reihenfolge[idx]
		var platz: int = int(z.get("rang", idx + 1))
		var erster: bool = platz == 1
		var panel: PanelContainer = PanelContainer.new()
		panel.custom_minimum_size = Vector2(380 if erster else 300, 190 if erster else 160)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.22, 0.20, 0.12) if erster else Color(0.16, 0.18, 0.26)
		sb.border_color = Color(1.0, 0.84, 0.25) if erster else Color(0.55, 0.60, 0.75)
		sb.set_border_width_all(4 if erster else 2)
		sb.set_corner_radius_all(8)
		panel.add_theme_stylebox_override("panel", sb)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		var rang_l: Label = Label.new()
		rang_l.text = "#%d" % platz
		rang_l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		rang_l.label_settings = host._make_label_settings(28 if erster else 22,
			Color(1.0, 0.86, 0.2) if erster else Color(0.72, 0.78, 0.9), 4)
		vb.add_child(rang_l)
		var nm: Label = Label.new()
		nm.text = str(z.get("name", "SPIELER"))
		nm.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		nm.label_settings = host._make_label_settings(26 if erster else 21, Color(1, 1, 1), 4)
		vb.add_child(nm)
		var sc: Label = Label.new()
		sc.text = str(int(z.get("score", 0)))
		sc.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		sc.label_settings = host._make_label_settings(30 if erster else 24,
			Color(1.0, 0.90, 0.45), 4)
		vb.add_child(sc)
		panel.add_child(vb)
		_podest.add_child(panel)


func _zeile(z, eigen: bool) -> HBoxContainer:
	var zeile: Dictionary = z
	var h: HBoxContainer = HBoxContainer.new()
	h.custom_minimum_size = Vector2(1140, 46)
	h.add_theme_constant_override("separation", 14)
	_zeile_inhalt(h, zeile, eigen)
	if eigen:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.18, 0.26, 0.20, 0.85)
		sb.set_corner_radius_all(4)
		var pc: PanelContainer = PanelContainer.new()
		pc.add_theme_stylebox_override("panel", sb)
		pc.add_child(h)
		_liste.add_child(pc)
	return h


func _zeile_inhalt(h: HBoxContainer, zeile: Dictionary, eigen: bool) -> void:
	var rang: Label = Label.new()
	rang.text = "%d." % int(zeile.get("rang", 0))
	rang.custom_minimum_size = Vector2(76, 44)
	rang.label_settings = host._make_label_settings(24,
		Color(1.0, 0.86, 0.2) if eigen else Color(0.66, 0.72, 0.84), 4)
	h.add_child(rang)

	var lvl: int = int(zeile.get("level", 0))
	if lvl > 0:
		var badge: Label = Label.new()
		badge.text = "L%d" % lvl
		badge.custom_minimum_size = Vector2(52, 36)
		badge.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.label_settings = host._make_label_settings(18, Color(0.14, 0.16, 0.22), 3)
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(0.62, 0.72, 0.92)
		bs.set_corner_radius_all(4)
		var bp: PanelContainer = PanelContainer.new()
		bp.add_theme_stylebox_override("panel", bs)
		bp.add_child(badge)
		h.add_child(bp)

	var nm: Label = Label.new()
	var n: String = str(zeile.get("name", ""))
	nm.text = n if n != "" else "SPIELER"
	nm.custom_minimum_size = Vector2(540, 44)
	nm.label_settings = host._make_label_settings(23,
		Color(0.60, 1.0, 0.75) if eigen else Color(0.92, 0.95, 1.0), 4)
	h.add_child(nm)

	var sc: Label = Label.new()
	sc.text = str(int(zeile.get("score", 0)))
	sc.custom_minimum_size = Vector2(220, 44)
	sc.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_RIGHT
	sc.label_settings = host._make_label_settings(23,
		Color(1.0, 0.90, 0.45) if eigen else Color(0.84, 0.89, 0.97), 4)
	h.add_child(sc)


func _baue_eigene_zeile(z) -> void:
	if _eigene_box == null or not is_instance_valid(_eigene_box):
		return
	var lab: Label = Label.new()
	lab.text = "DEIN BESTER:"
	lab.custom_minimum_size = Vector2(220, 48)
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.label_settings = host._make_label_settings(21, Color(0.66, 0.72, 0.84), 4)
	_eigene_box.add_child(lab)
	if z == null:
		var leer: Label = Label.new()
		leer.text = "- noch kein Eintrag in dieser Liste -"
		leer.label_settings = host._make_label_settings(21, Color(0.55, 0.60, 0.70), 4)
		_eigene_box.add_child(leer)
		return
	var zeile: Dictionary = z
	var txt: Label = Label.new()
	txt.text = "#%d  %s  -  %d" % [int(zeile.get("rang", 0)),
		str(zeile.get("name", "SPIELER")), int(zeile.get("score", 0))]
	txt.custom_minimum_size = Vector2(900, 48)
	txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	txt.label_settings = host._make_label_settings(24, Color(1.0, 0.92, 0.55), 4)
	_eigene_box.add_child(txt)


func _setze_status(text: String) -> void:
	if _status != null and is_instance_valid(_status):
		_status.text = text


func _on_zurueck() -> void:
	host._close_pages()
	var sichtbar: bool = host.lb_page != null and host.lb_page.visible
	print("[LB][ZURUECK] ok=true seite_sichtbar=%s" % str(sichtbar))
