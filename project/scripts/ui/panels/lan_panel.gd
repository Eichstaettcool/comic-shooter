class_name LanPanelScript
extends RefCounted

# v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht LAN).
# Muster wie pages/*.gd: Zustand bleibt in der Fassade, jeder Zugriff laeuft ueber `host`.
var host: Node = null

const COMIC_YELLOW := Color(0.99, 0.80, 0.22)

func _open_lan_panel() -> void:
	if host.lan_panel == null:
		_build_lan_panel()
	host.lan_panel.visible = true
	if host.lan_status:
		host.lan_status.text = "Suche im WLAN ..."
	# v1.88 (P2): UDP-Lauscher starten, damit die Bildschirme ohne IP-Tippen
	# in der Liste auftauchen. Der alte TCP-Scan laeuft nur als Notnagel.
	NetManager.disco_start()
	if not NetManager.mp_modus:
		NetManager.start_scan()
	_refresh_lan_list()

func _build_lan_panel() -> void:
	host.lan_panel = ColorRect.new()
	host.lan_panel.name = "LanPanel"
	host.lan_panel.color = Color(0.03, 0.04, 0.07, 0.97)
	host.lan_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.lan_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(host.lan_panel)

	# Runde 63: zentriert in einem Comic-Panel wie die Startseite.
	# Vorher sass der Inhalt fest auf (520, 60) mit 960 px Hoehe und ragte
	# auf 720p unten aus dem Bild.
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.lan_panel.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", host._hud_comic_sb(0.97, COMIC_YELLOW, 8, 26))
	center.add_child(panel)

	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(780, 0)
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title = Label.new()
	title.text = "LAN · WLAN-MULTIPLAYER"
	title.label_settings = host._make_label_settings(52, COMIC_YELLOW, 8)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var sub = Label.new()
	# v1.80 (B): sinnloser Kommentar entfernt - der Titel sagt es bereits
	sub.text = ""
	sub.label_settings = host._make_label_settings(26, Color(0.88, 0.9, 0.88), 6)
	sub.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)

	var crow = HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 16)
	box.add_child(crow)

	var cl = Label.new()
	cl.text = "SPIELER:"
	cl.label_settings = host._make_label_settings(30, Color(1.0, 0.85, 0.35), 6)
	crow.add_child(cl)

	host.lan_count_btns.clear()
	for i in range(3):
		var n := i + 2
		var cb2 = host._make_pixel_button("%d" % n, Color(0.26, 0.32, 0.44), 28)
		cb2.custom_minimum_size = Vector2(110, 68)
		cb2.pressed.connect(_on_lan_count_pressed.bind(n))
		crow.add_child(cb2)
		host.lan_count_btns.append(cb2)
	_refresh_lan_count_ui()

	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 40)
	box.add_child(row)

	var host_btn = host._make_pixel_button("HOSTEN", Color(0.2, 0.66, 0.42), 32)
	host_btn.custom_minimum_size = Vector2(300, 84)
	host_btn.pressed.connect(_on_lan_host_pressed)
	row.add_child(host_btn)

	var scan_btn = host._make_pixel_button("NEU SCANNEN", Color(0.25, 0.45, 0.80), 30)
	scan_btn.custom_minimum_size = Vector2(300, 84)
	scan_btn.pressed.connect(_on_lan_scan_pressed)
	row.add_child(scan_btn)

	host.lan_status = Label.new()
	host.lan_status.text = ""
	host.lan_status.label_settings = host._make_label_settings(26, Color(1.0, 0.85, 0.35), 6)
	host.lan_status.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(host.lan_status)

	var list_title = Label.new()
	list_title.text = "Gefundene Spiele im WLAN:"
	list_title.label_settings = host._make_label_settings(28, Color(1, 1, 1), 6)
	box.add_child(list_title)

	host.lan_list = VBoxContainer.new()
	host.lan_list.custom_minimum_size = Vector2(760, 190)
	host.lan_list.add_theme_constant_override("separation", 8)
	box.add_child(host.lan_list)

	var ip_title = Label.new()
	ip_title.text = "Oder IP direkt eingeben (falls Broadcast blockiert wird):"
	ip_title.label_settings = host._make_label_settings(24, Color(0.85, 0.88, 0.85), 5)
	box.add_child(ip_title)

	var ip_row = HBoxContainer.new()
	ip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ip_row.add_theme_constant_override("separation", 20)
	box.add_child(ip_row)

	host.lan_ip_edit = LineEdit.new()
	host.lan_ip_edit.placeholder_text = "IP des Hosts, z. B. 192.168.188.142"
	host.lan_ip_edit.custom_minimum_size = Vector2(420, 76)
	host.lan_ip_edit.add_theme_font_size_override("font_size", 32)
	ip_row.add_child(host.lan_ip_edit)

	var join_btn = host._make_pixel_button("BEITRETEN", Color(0.92, 0.55, 0.14), 30)
	join_btn.custom_minimum_size = Vector2(260, 72)
	join_btn.pressed.connect(_on_lan_join_manual)
	ip_row.add_child(join_btn)

	var back_btn = host._make_pixel_button("ZURUECK", Color(0.32, 0.35, 0.42), 26)
	back_btn.custom_minimum_size = Vector2(240, 64)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.pressed.connect(_on_lan_back_pressed)
	box.add_child(back_btn)

func _refresh_lan_list() -> void:
	# v1.88 (P2): Die Liste kommt aus dem Kern (1,5-s-UDP-Anzeige), nicht mehr
	# aus dem alten NetManager. Antippen verbindet - kein IP-Tippen im Normalfall.
	if host.lan_list == null:
		return
	for c in host.lan_list.get_children():
		c.queue_free()
	var quellen: Dictionary = {}
	quellen = NetManager.anzeigen
	if quellen.is_empty():
		quellen = NetManager.discovered
	if quellen.is_empty():
		var l = Label.new()
		l.text = "Suche im WLAN ...
Laeuft das Spiel auf dem Bildschirm und sind beide im selben WLAN?"
		l.label_settings = host._make_label_settings(24, Color(0.7, 0.72, 0.7), 4)
		l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		host.lan_list.add_child(l)
		print("[DISCO][UI] eintraege=0 hinweis=angezeigt")
		return
	for ip in quellen.keys():
		var d = quellen[ip]
		var txt: String = ""
		if d is Dictionary and (d as Dictionary).has("name"):
			txt = "%s  -  Port %d  -  %d Plaetze frei" % [str(d.get("name", "?")),
				int(d.get("port", 0)), maxi(0, int(d.get("max", 4)) - int(d.get("sitze", 0)))]
		else:
			txt = "%s  -  %s" % [str(d), str(ip)]
		var b = host._make_pixel_button(txt, Color(0.22, 0.52, 0.42), 28)
		b.custom_minimum_size = Vector2(740, 92)
		b.pressed.connect(_on_lan_join_manual.bind(str(ip)))
		host.lan_list.add_child(b)
	print("[DISCO][UI] eintraege=%d" % quellen.size())

func _on_lan_host_pressed() -> void:
	if host.game_manager == null:
		return
	# Lobby (Runde 10): Host warten lassen, Mitspieler joinen, Host drueckt START
	host.game_manager.start_lan_host(host.lan_player_count)

func _on_lan_count_pressed(n: int) -> void:
	host.lan_player_count = clampi(n, 2, 4)
	_refresh_lan_count_ui()

func _refresh_lan_count_ui() -> void:
	for i in range(host.lan_count_btns.size()):
		var b = host.lan_count_btns[i]
		if b == null:
			continue
		var n := i + 2
		b.modulate = Color(1.45, 1.45, 1.35) if n == host.lan_player_count else Color(0.72, 0.74, 0.80)

func _on_lan_scan_pressed() -> void:
	# v1.88 (P2): Die Anzeige kommt per UDP-Broadcast vom Bildschirm.
	if NetManager.mp_ref == null:
		var err: String = NetManager.start_scan()
		host.lan_status.text = err if err != "" else "Suche im WLAN ..."
	else:
		host.lan_status.text = "Suche im WLAN ..."
	_refresh_lan_list()

func _on_lan_join_manual(ip: String = "") -> void:
	var addr := ip
	if addr == "" and host.lan_ip_edit != null:
		addr = host.lan_ip_edit.text
	if host.game_manager:
		host.game_manager.start_lan_join(addr)
		return
	var err: String = NetManager.join_game(addr)
	host.lan_status.text = err if err != "" else ("Verbinde mit %s ..." % addr.strip_edges())

func _on_lan_back_pressed() -> void:
	NetManager.leave()
	if host.lan_panel:
		host.lan_panel.visible = false

func _on_lan_failed(why: String) -> void:
	if host.lan_status:
		host.lan_status.text = why

func _on_lan_run_started() -> void:
	if host.lan_panel:
		host.lan_panel.visible = false
	if host.lobby_panel:
		host.lobby_panel.visible = false

func _on_lan_partner_left() -> void:
	host.clear_partner()

func show_spectator_overlay(on: bool, partner_name: String = "") -> void:
	if host.spec_overlay == null:
		host.spec_overlay = Control.new()
		host.spec_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		host.spec_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(host.spec_overlay)

		var vig := ColorRect.new()
		vig.color = Color(0.02, 0.03, 0.06, 0.55)
		vig.set_anchors_preset(Control.PRESET_FULL_RECT)
		vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.spec_overlay.add_child(vig)

		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_CENTER_TOP)
		vb.offset_left = -420.0
		vb.offset_right = 420.0
		vb.offset_top = 54.0
		vb.offset_bottom = 220.0
		vb.alignment = BoxContainer.ALIGNMENT_BEGIN
		host.spec_overlay.add_child(vb)

		var t1 := Label.new()
		t1.name = "SpecTitle"
		t1.text = "DU BIST AUSGESCHIEDEN"
		t1.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		t1.label_settings = host._make_label_settings(46, Color(1.0, 0.42, 0.42), 10)
		vb.add_child(t1)

		var t2 := Label.new()
		t2.name = "SpecSub"
		t2.text = "ZUSCHAUER — dein Partner kämpft weiter"
		t2.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		t2.label_settings = host._make_label_settings(24, Color(0.85, 0.90, 1.0), 6)
		vb.add_child(t2)
		host.spec_overlay.visible = false

	host.spec_overlay.visible = on
	if on and partner_name != "":
		var sub = host.spec_overlay.find_child("SpecSub", true, false)
		if sub != null:
			sub.text = "ZUSCHAUER — %s kämpft weiter" % partner_name
	print("[SPEC][UI] Overlay %s" % ("AN" if on else "AUS"))
