class_name LoadScreenPanel
extends RefCounted

# v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht LOAD).
# Muster wie pages/*.gd: Zustand bleibt in der Fassade, jeder Zugriff laeuft ueber `host`.
var host: Node = null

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

const LOAD_FADE: float = 0.25        # v1.45 (L4): ein Ausblenden fuer Boot und Run

const LOAD_MIN_TIME: float = 3.2

const LOAD_MODE_INFO := {
	"runden": { "name": "RUNDEN-MODUS", "desc": "Wellen laufen in Gruppen ein, nach jeder Runde gibt es den Shop - regelmaessig ein Boss." },
	"endlos": { "name": "ENDLOS-MODUS", "desc": "Ein Run ohne Ende: Level-Up-Karten, Bosse alle 120 Sekunden, mehr Monster mit der Zeit." },
	"coop": { "name": "COOP (LAN)", "desc": "Zwei Spieler in einer Welt: einer hostet, der andere steigt ein und hilft mit." },
}

const LOAD_QUOTES := [
	"BEREIT FUER ACTION!",
	"LETZTER SCHUSS GEFAHR!",
	"DEINE WAFFEN SIND LADEN!",
	"MONSTER AUF DEM PLAN!",
	"DEIN HELD IST BEREIT!",
]

const LOAD_TIPPS := {
	"runden": "TIPP: In der Runden-Pause kaufst du Upgrades - Gold fuer den Shop ansparen lohnt sich.",
	"endlos": "TIPP: Karten waehlen, die zusammenpassen - Schild und Herzen frueh, Tempo spaeter.",
}

func _apply_load_design() -> void:
	if host.load_screen == null:
		return
	var d: Dictionary = LOAD_DESIGN_INFO[clampi(host._load_design, 0, LOAD_DESIGN_INFO.size() - 1)]
	if host.load_bg != null:
		host.load_bg.color = d["bg"]
	if host.load_burst != null:
		host.load_burst.modulate = d["burst"]
		host.load_burst.visible = bool(d["burst_an"])
	if host.load_title != null:
		host.load_title.label_settings = host._make_label_settings(96, d["titel"], 14)
	if host.load_panel != null:
		host.load_panel.add_theme_stylebox_override("panel",
			host._comic_panel_sb(Color(0.10, 0.10, 0.18, 0.95), d["panel"], 5, 14))
	if host.load_bubble != null:
		host.load_bubble.add_theme_stylebox_override("panel",
			host._comic_panel_sb(Color(0.96, 0.96, 0.99, 0.95), d["bubble"], 6, 22))
	if host.load_bar != null:
		host.load_bar.color = d["bar"]
	print("[LOAD][DESIGN] nr=%d name=%s titel=%s panel=%s" % [
		host._load_design, str(d["name"]), str(d["titel"]), str(d["panel"])])

func _build_load_screen() -> void:
	# Runde 45: Ladeschildschirm ueber allem, mit Helden + Spruch
	if host.load_screen != null:
		return
	host.load_screen = Control.new()
	host.load_screen.name = "LoadScreen"
	host.load_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.load_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.load_screen.z_index = 100
	host.add_child(host.load_screen)

	# Hintergrund: dunkel + Burst
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.04, 0.09)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.load_bg = bg
	host.load_screen.add_child(host.load_bg)
	var burst := TextureRect.new()
	burst.texture = host._make_burst_texture(512)
	burst.set_anchors_preset(Control.PRESET_FULL_RECT)
	burst.stretch_mode = TextureRect.STRETCH_SCALE
	burst.modulate = Color(1.0, 0.94, 0.66, 0.55)
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.load_burst = burst
	host.load_screen.add_child(burst)

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.load_screen.add_child(col)

	host.load_title = Label.new()
	host.load_title.text = "COMIC SHOOTER"
	host.load_title.label_settings = host._make_label_settings(96, Color(1.0, 0.86, 0.12), 14)
	host.load_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(host.load_title)

	# v1.42 (P14): Modus-Vorschau (Bild + Name + Ein-Satz-Beschreibung)
	var mode_panel := PanelContainer.new()
	host.load_panel = mode_panel
	mode_panel.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.10, 0.10, 0.18, 0.95), Color(0.45, 0.72, 0.98), 5, 14))
	mode_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(mode_panel)
	var mode_col := VBoxContainer.new()
	mode_col.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_col.add_theme_constant_override("separation", 6)
	mode_panel.add_child(mode_col)
	# Fester Rahmen, Bild darin vollflaechig (ein TextureRect allein ignoriert
	# in einem VBox seine Mindestgroesse und wurde auf Briefmarkengroesse gezogen)
	var icon_holder := Control.new()
	host.load_icon_holder = icon_holder
	icon_holder.custom_minimum_size = Vector2(132, 132)
	icon_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mode_col.add_child(icon_holder)
	host.load_mode_icon = TextureRect.new()
	host.load_mode_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.load_mode_icon.offset_left = 0.0
	host.load_mode_icon.offset_top = 0.0
	host.load_mode_icon.offset_right = 0.0
	host.load_mode_icon.offset_bottom = 0.0
	host.load_mode_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	host.load_mode_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.load_mode_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_holder.add_child(host.load_mode_icon)
	host.load_mode_name = Label.new()
	host.load_mode_name.label_settings = host._make_label_settings(44, Color(1.0, 0.90, 0.42), 8)
	# v1.45 (L-Nacharbeit): der Text stand linksbuendig im Kasten - jetzt mittig,
	# inkl. Zeilenumbruch, damit Name und Beschreibung dieselbe Achse haben.
	host.load_mode_name.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	host.load_mode_name.size_flags_horizontal = Control.SIZE_FILL
	mode_col.add_child(host.load_mode_name)
	host.load_mode_desc = Label.new()
	host.load_mode_desc.label_settings = host._make_label_settings(24, Color(0.86, 0.92, 0.98), 4)
	host.load_mode_desc.custom_minimum_size = Vector2(560, 0)
	host.load_mode_desc.size_flags_horizontal = Control.SIZE_FILL
	host.load_mode_desc.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	host.load_mode_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mode_col.add_child(host.load_mode_desc)

	# Der Held
	var actor_frame := PanelContainer.new()
	actor_frame.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.08, 0.08, 0.14, 0.9), Color(0.98, 0.80, 0.20), 6, 14))
	actor_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(actor_frame)
	host.load_actor = TextureRect.new()
	host.load_actor.custom_minimum_size = Vector2(220, 220)
	host.load_actor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	host.load_actor.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.load_actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor_frame.add_child(host.load_actor)

	# Der Spruch in einer Sprechblase
	var bubble := PanelContainer.new()
	host.load_bubble = bubble
	bubble.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.96, 0.96, 0.99, 0.95), Color(0.06, 0.05, 0.10), 6, 22))
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(bubble)
	host.load_quote = Label.new()
	host.load_quote.text = ""
	host.load_quote.label_settings = host._make_label_settings(30, Color(0.10, 0.09, 0.16), 0)
	host.load_quote.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	host.load_quote.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	host.load_quote.custom_minimum_size = Vector2(760, 0)
	host.load_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.add_child(host.load_quote)

	# Ladebalken (v1.45 L3: 720 x 28, Gold auf Dunkel)
	var bar_bg := PanelContainer.new()
	host.load_bar_bg = bar_bg
	bar_bg.add_theme_stylebox_override("panel", host._comic_panel_sb(Color(0.10, 0.10, 0.16, 0.9), Color(0.30, 0.34, 0.44), 4, 5))
	bar_bg.custom_minimum_size = Vector2(720, 28)
	bar_bg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(bar_bg)
	host.load_bar = ColorRect.new()
	host.load_bar.color = Color(0.98, 0.80, 0.20)
	host.load_bar.custom_minimum_size = Vector2(0, 18)
	host.load_bar.size = Vector2(0, 18)
	bar_bg.add_child(host.load_bar)

	# Helden-Texturen: v1.43 (S6.2) NUR die Liste der Varianten vorbereiten.
	# Vorher wurden hier 42 Kombittexturen am Stueck gezeichnet (~2,2 s Block).
	# Jetzt entsteht jede Figur erst, wenn sie im Ladebildschirm erscheint.
	host.load_specs = []
	for i in range(TextureManager.RIG_NAMES.size()):
		host.load_specs.append(["skin", i])
	for i in range(TextureManager.HAT_NAMES.size()):
		host.load_specs.append(["hat", i])
	host.load_tex = []
	_next_load_actor()

func _load_tex_at(i: int) -> Texture2D:
	while host.load_tex.size() <= i:
		host.load_tex.append(null)
	if host.load_tex[i] != null:
		return host.load_tex[i]
	if i < 0 or i >= host.load_specs.size():
		return null
	var s: Array = host.load_specs[i]
	var t: Texture2D = null
	if str(s[0]) == "skin":
		t = TextureManager.get_skin_texture(0, int(s[1]))
	else:
		t = TextureManager.get_player_texture(3, int(s[1]))
	host.load_tex[i] = t
	return t

func _next_load_actor() -> void:
	# Runde 45: naechster Held + passender Spruch
	if host.load_actor == null or host.load_specs.is_empty():
		return
	host.load_idx = (host.load_idx + 1) % host.load_specs.size()
	var tex: Texture2D = _load_tex_at(host.load_idx)
	if tex != null:
		host.load_actor.texture = tex
	var qi: int = randi() % LOAD_QUOTES.size()
	host.load_quote.text = "\u201e" + str(LOAD_QUOTES[qi]) + "\u201c"
	# Weiches Einblenden
	host.load_actor.modulate.a = 0.0
	host.load_quote.modulate.a = 0.0
	var tw = host.load_actor.create_tween()
	tw.set_parallel(true)
	tw.tween_property(host.load_actor, "modulate:a", 1.0, 0.22)
	tw.tween_property(host.load_quote, "modulate:a", 1.0, 0.22)

func _update_load_screen(delta: float) -> void:
	# Runde 45: Ladebildschirm-Logik (Aufruf aus _process)
	if host.load_screen == null or not host.load_screen.visible:
		return
	if host.load_is_boot:
		return      # v1.45 (L): beim Boot kommt der Fortschritt aus dem Boot-Loader
	host.load_time += delta
	# Balken waechst
	if host.load_bar != null:
		var w: float = minf(1.0, host.load_time / LOAD_MIN_TIME)
		host.load_bar.size.x = 720.0 * w
	# Alle 1.6 s ein neuer Held
	if host.load_time >= host.load_next:
		host.load_next += 1.6
		_next_load_actor()
	# Fertig -> ausblenden
	if host.load_is_run:
		return
	if host.load_time >= LOAD_MIN_TIME and host.load_screen.visible:
		_hide_load_screen()

func build_boot_screen() -> void:
	# Baut (falls noetig) die gemeinsame Flaeche und schaltet sie in den
	# Boot-Zustand: Modus-Panel zeigt den zuletzt gespielten Modus, das
	# Icon-Feld bleibt NICHT als leerer Kasten stehen (es wird ausgeblendet,
	# bis die Modus-Grafik wirklich da ist), Balken + Status sind sichtbar.
	if host.load_screen == null:
		_build_load_screen()
	if host.load_screen == null:
		return
	host.load_is_boot = true
	host.load_is_run = false
	# Das Zahnrad der Startseite darf nicht ueber dem Ladebildschirm stehen
	if host.start_screen != null:
		host.start_screen.hide()
	host.load_time = 0.0
	host.load_screen.modulate.a = 1.0
	host.load_screen.visible = true
	host.load_shown_ms = Time.get_ticks_msec()
	# v1.71 (E1): je Anzeige ein Design (Zufall), dann Modus-Vorschau
	host._load_design = randi() % LOAD_DESIGN_INFO.size()
	_apply_load_design()
	var modus: String = _boot_mode_key()
	if host.load_mode_name != null:
		host.load_mode_name.text = Loc.t(str(LOAD_MODE_INFO[modus]["name"]))
	if host.load_mode_desc != null:
		host.load_mode_desc.text = Loc.t(str(LOAD_MODE_INFO[modus]["desc"]))
	# v1.45 (L-Nacharbeit): Der Kasten war leer, weil nur das Bild ausgeblendet
	# wurde - der 132-px-Platzhalter blieb stehen. Jetzt zeigt der Boot den
	# Modus mit Bild (aus demselben Bauweg), Name und Text mittig.
	if host.load_icon_holder != null:
		host.load_icon_holder.visible = true
	if host.load_mode_icon != null:
		host.load_mode_icon.visible = true
		host.load_mode_icon.texture = _mode_preview_texture(modus)
	# Statuszeile statt des langen Spruchs: schmalere Blase beim Start
	if host.load_bubble != null and host.load_quote != null:
		host.load_quote.custom_minimum_size = Vector2(520, 0)
	if host.load_bar != null:
		host.load_bar.custom_minimum_size = Vector2(0, 18)
		host.load_bar.size = Vector2(0, 18)
	# Messung erst nach dem Layout-Durchlauf (sonst sind alle Rechtecke noch 0)
	host._report_boot_layout(modus)

func _boot_mode_key() -> String:
	# Zuletzt gewaehlter Modus aus dem Profil (game_manager.game_mode), sonst ENDLOS
	var m: int = 0
	if host.game_manager != null:
		m = int(host.game_manager.get("game_mode"))
	match m:
		2:
			return "runden"
		1:
			return "wellen"
		_:
			return "endlos"

func boot_progress(frac: float, txt: String) -> void:
	if host.load_screen == null:
		return
	if host.load_bar != null:
		var w: float = 720.0 * clampf(frac, 0.0, 1.0)
		host.load_bar.custom_minimum_size = Vector2(w, 18)
		host.load_bar.size = Vector2(w, 18)
	if host.load_quote != null:
		host.load_quote.text = txt

func load_layout_probe() -> Dictionary:
	# v1.45 (L-Nacharbeit): misst, ob der Text wirklich mittig im Kasten steht.
	# Grundlage sind die echten Rechtecke (global_rect) nach dem Layout -
	# keine angenommenen Zahlen.
	var kasten := Rect2()
	var name_r := Rect2()
	var desc_r := Rect2()
	var balken := Rect2()
	var blase := Rect2()
	if host.load_panel != null and is_instance_valid(host.load_panel):
		kasten = host.load_panel.get_global_rect()
	if host.load_mode_name != null and is_instance_valid(host.load_mode_name):
		name_r = host.load_mode_name.get_global_rect()
	if host.load_mode_desc != null and is_instance_valid(host.load_mode_desc):
		desc_r = host.load_mode_desc.get_global_rect()
	if host.load_bar_bg != null and is_instance_valid(host.load_bar_bg):
		balken = host.load_bar_bg.get_global_rect()
	if host.load_bubble != null and is_instance_valid(host.load_bubble):
		blase = host.load_bubble.get_global_rect()
	var text_mitte: float = name_r.position.x + name_r.size.x * 0.5
	var kasten_mitte: float = kasten.position.x + kasten.size.x * 0.5
	var in_flaeche: bool = false
	if host.load_screen != null and is_instance_valid(host.load_screen):
		var lr: Rect2 = host.load_screen.get_global_rect()
		in_flaeche = lr.encloses(balken) and is_instance_valid(host.load_bar_bg) and host.load_bar_bg.is_visible_in_tree()
	return {
		"kasten": kasten, "name": name_r, "desc": desc_r, "balken": balken.size,
		"blase": blase, "text_mitte": text_mitte, "kasten_mitte": kasten_mitte,
		"abweichung": absf(text_mitte - kasten_mitte),
		"beschreibung_abweichung": absf((desc_r.position.x + desc_r.size.x * 0.5) - kasten_mitte),
		"in_flaeche": in_flaeche,
	}

func hide_boot_screen() -> void:
	host.load_is_boot = false
	_hide_load_screen()

func show_load_for_run() -> void:
	# v1.42 (P14): Ladebildschirm mit Modus-Vorschau vor dem Run-Start.
	if host.load_screen == null:
		return
	host.load_is_run = true
	host.load_time = 0.0
	host.load_next = 1.6
	host.load_screen.modulate.a = 1.0
	host.load_screen.visible = true
	host.load_shown_ms = Time.get_ticks_msec()
	host.load_is_boot = false
	var modus: String = load_mode_key()
	# v1.71 (E1): Design je Anzeige waehlen
	host._load_design = randi() % LOAD_DESIGN_INFO.size()
	_apply_load_design()
	if host.load_icon_holder != null:
		host.load_icon_holder.visible = true
	if host.load_mode_icon != null:
		host.load_mode_icon.visible = true
		host.load_mode_icon.texture = _mode_preview_texture(modus)
	# Spruch braucht die breite Blase, der Start-Status die schmale
	if host.load_quote != null:
		host.load_quote.custom_minimum_size = Vector2(760, 0)
	# v1.71 (E2): Modus-Tipp statt Spruch - bleibt die ganze Ladezeit stehen,
	# der Held wechselt trotzdem (_next_load_actor berschreibt erst spaeter).
	if host.load_quote != null and LOAD_TIPPS.has(modus):
		host.load_quote.text = Loc.t(str(LOAD_TIPPS[modus]))
		host.load_next = LOAD_MIN_TIME + 1.0
	host.load_mode_name.text = Loc.t(str(LOAD_MODE_INFO[modus]["name"]))
	host.load_mode_desc.text = Loc.t(str(LOAD_MODE_INFO[modus]["desc"]))
	if host.load_bar != null:
		host.load_bar.custom_minimum_size = Vector2(0, 18)
		host.load_bar.size = Vector2(0, 18)
	print("[LOAD][BILD] modus=%s bild=load_%s dauer=%.1fs" % [
		modus, modus, LOAD_MIN_TIME])
	var instanzen: int = 1
	if host.game_manager != null and (bool(host.game_manager.get("duo_mode")) or bool(host.game_manager.get("lan_mode"))):
		instanzen = 2
		print("[LOAD][BILD] instanzen=%d modus=coop geteilt=true" % instanzen)

func load_mode_key() -> String:
	if host.game_manager != null:
		if bool(host.game_manager.get("duo_mode")) or bool(host.game_manager.get("lan_mode")):
			return "coop"
		var m: int = int(host.game_manager.get("game_mode"))
		if m == 2:
			return "runden"
		if m == 1:
			return "wellen"
	return "endlos"

func hide_load_after_run() -> void:
	# v1.42 (P14.2): mindestens 0,8 s sichtbar, dann ausblenden.
	if host.load_screen == null or not host.load_screen.visible:
		return
	var sichtbar: float = float(Time.get_ticks_msec() - host.load_shown_ms) / 1000.0
	var rest: float = maxf(0.0, 0.8 - sichtbar)
	var leer: int = 0
	print("[LOAD][UEBERGANG] frames_leer=%d" % leer)
	if rest > 0.01:
		await host.get_tree().create_timer(rest).timeout
	var gesamt: float = float(Time.get_ticks_msec() - host.load_shown_ms) / 1000.0
	print("[LOAD][BILD] sichtbar=%.2fs" % gesamt)
	host.load_is_run = false
	_hide_load_screen()

func _mode_preview_texture(modus: String) -> Texture2D:
	# Ein Bild je Modus, aus vorhandenen Sprites zusammengesetzt:
	#   runden = Monster + Krone (Wellen + Boss), endlos = Schadel-Monster + Uhr,
	#   wellen = drei Monster als Welle, coop = zwei Figuren.
	var img := Image.create(160, 160, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.06, 0.07, 0.12, 0.0))
	var pl_a: Image = _tex_img_safe(TextureManager.get_player_texture(0, 0))
	var pl_b: Image = _tex_img_safe(TextureManager.get_player_texture(1, 0))
	var mon: Image = _tex_img_safe(TextureManager.get_texture("monster_green"))
	var boss: Image = _tex_img_safe(TextureManager.get_texture("monster_orange"))
	match modus:
		"runden":
			_blit_scaled(img, mon, 96, Rect2i(0, 54, 96, 96))
			_blit_scaled(img, mon, 84, Rect2i(24, 76, 84, 84))
			_blit_scaled(img, boss, 134, Rect2i(40, 0, 134, 134))
		"endlos":
			_blit_scaled(img, mon, 158, Rect2i(0, 2, 158, 158))
		"wellen":
			_blit_scaled(img, mon, 62, Rect2i(0, 90, 62, 62))
			_blit_scaled(img, mon, 78, Rect2i(40, 40, 78, 78))
			_blit_scaled(img, mon, 62, Rect2i(96, 90, 62, 62))
		"coop":
			_blit_scaled(img, pl_a, 104, Rect2i(0, 40, 104, 104))
			_blit_scaled(img, pl_b, 104, Rect2i(56, 40, 104, 104))
		_:
			_blit_scaled(img, mon, 128, Rect2i(16, 16, 128, 128))
	return ImageTexture.create_from_image(img)

func _tex_img_safe(t: Texture2D) -> Image:
	if t == null:
		return null
	var im: Image = t.get_image()
	if im == null:
		return null
	if im.is_compressed():
		im.decompress()
	return im

func _blit_scaled(dst: Image, src: Image, size: int, at: Rect2i) -> void:
	if src == null:
		return
	var im: Image = src.duplicate()
	im.resize(size, size, Image.INTERPOLATE_NEAREST)
	dst.blend_rect(im, Rect2i(0, 0, size, size), at.position)

func _hide_load_screen() -> void:
	if host.load_screen == null:
		return
	var tw = host.load_screen.create_tween()
	tw.tween_property(host.load_screen, "modulate:a", 0.0, LOAD_FADE)
	tw.tween_callback(func():
		if host.load_screen != null:
			host.load_screen.visible = false)
