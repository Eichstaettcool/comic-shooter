extends RefCounted

# v1.78 (A/B): Verbrauchsgüter-Automat im Mars-Ort (Sondenstation, Lager).
# Bewusst KEIN Waffenshop: hier gibt es nur Heiltrank, Bombe und Frost - wie vom
# Nutzer entschieden. Die Daten kommen aus ShopLogic.mobile_offers(), damit
# Preisformel und Katalog an einer Stelle bleiben.

var host: Node = null

# Gleicher Wert wie ui_manager.COMIC_YELLOW - als lokale Konstante, weil eine
# RefCounted-Klasse nicht auf die Konstante einer anderen Klasse zugreift.
const COMIC_YELLOW := Color(0.99, 0.80, 0.22)


func open(ort_id: String = "") -> void:
	if host == null:
		return
	_close()
	host.mobile_shop_open = true
	var overlay := Control.new()
	overlay.name = "MobileShop"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(overlay)
	host.mobile_shop_overlay = overlay

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.05, 0.72)
	overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", host._hud_comic_sb(0.97, COMIC_YELLOW, 8, 26))
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title := Label.new()
	title.text = Loc.t("VORRAT") + (" · " + Loc.t("SONDENSTATION") if ort_id == "sondenstation" else "")
	title.label_settings = host._make_label_settings(48, Color(1.0, 0.92, 0.55), 10)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var sub := Label.new()
	sub.text = Loc.t("Nur Verbrauchsgüter - kein Waffenkauf")
	sub.label_settings = host._make_label_settings(20, Color(0.86, 0.90, 0.88), 4)
	sub.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)

	var gold_row := Label.new()
	gold_row.text = Loc.fmt("MÜNZEN: %d", [int(host.game_manager.coins)])
	gold_row.label_settings = host._make_label_settings(26, Color(1.0, 0.85, 0.30), 6)
	gold_row.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(gold_row)

	for e in host.game_manager.call("mobile_offers"):
		var zeile := HBoxContainer.new()
		zeile.add_theme_constant_override("separation", 12)
		box.add_child(zeile)
		var lbl := Label.new()
		var txt: String = Loc.t(str(e["label"]))
		if str(e.get("desc", "")) != "":
			txt += "  ·  " + Loc.t(str(e["desc"]))
		lbl.text = txt
		lbl.label_settings = host._make_label_settings(22, Color(0.92, 0.94, 0.98), 5)
		lbl.custom_minimum_size = Vector2(560, 0)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		zeile.add_child(lbl)
		var b: Button = host._make_pixel_button(Loc.fmt("%d MÜNZEN", [int(e["price"])]), Color(0.28, 0.34, 0.48), 22)
		b.custom_minimum_size = Vector2(220, 62)
		var pid: String = str(e["id"])
		b.pressed.connect(func():
			_kaufen(pid))
		zeile.add_child(b)

	var zu: Button = host._make_pixel_button(Loc.t("ZURÜCK"), Color(0.34, 0.28, 0.34), 26)
	zu.custom_minimum_size = Vector2(340, 74)
	zu.pressed.connect(_close)
	box.add_child(zu)
	print("[SHOP][MOBIL][UI] offen ort=%s angebote=%d gold=%d" % [
		ort_id, int(host.game_manager.call("mobile_offers").size()), int(host.game_manager.coins)])


func _kaufen(id: String) -> void:
	var r: Dictionary = host.game_manager.call("buy_mobile", id)
	if bool(r.get("ok", false)):
		SoundManager.play("pickup")
		host.show_banner(Loc.fmt("%s GEKAUFT", [Loc.t(id)]), Color(0.55, 1.0, 0.65))
		open(str(host.get_meta("mobil_ort", "")))
	else:
		SoundManager.play("hit")
		host.show_banner(Loc.t("ZU WENIG MÜNZEN"), Color(1.0, 0.45, 0.40))
		print("[SHOP][MOBIL][UI] kauf_abgelehnt id=%s grund=%s" % [id, str(r.get("grund", "-"))])


func _close() -> void:
	if host.mobile_shop_overlay != null and is_instance_valid(host.mobile_shop_overlay):
		host.mobile_shop_overlay.queue_free()
	host.mobile_shop_overlay = null
	host.mobile_shop_open = false


func close() -> void:
	_close()
