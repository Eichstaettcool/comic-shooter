extends Node
# waffe187 — v1.87-Rest 1 Geraetetest (headless): Handys HUD zeigt die WAFFE
# des Sitzes aus dem Snapshot-Shop. Beweis ist der neue Link-Pfad des Harness.
#
# Aufruf (zwei Prozesse, Reihenfolge waehrend, freier Port):
#   COMIC_LANTEST=waffe187 COMIC_MPROLLE=host  COMIC_MPPORT=7824 ./Godot.exe --headless --path project
#   COMIC_LANTEST=waffe187 COMIC_MPROLLE=handy COMIC_MPPORT=7824 ./Godot.exe --headless --path project
#
# Erwartete Belegzeilen (Gast-Log):
#   [DIAG][LINK] modus=waffe187 ...           -> verlinkter Modus, nicht der Wurm
#   [HANDYHUD][BAU] overlay=an panels=aus slot=2
#   [HANDYHUD][WAFFE] slot=2 text=PISTOLE quelle=snapshot_shop
# Host-Log zusaetzlich: [SPEC][BILDSCHIRM] overlay=aus (kein Zuschauer-Overlay).
#
# Der Host wartet bis 70 s auf ein Handy (Vorlauf des Gastes ist ~30 s),
# startet dann den echten Run und laesst ihn 50 s laufen.

var gm: Node = null
var rolle := ""
var port := 7824


func start(g: Node) -> void:
	gm = g
	rolle = OS.get_environment("COMIC_MPROLLE")
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	print("[WAFFE187] rolle=%s port=%d" % [rolle, port])
	if rolle == "":
		print("[WAFFE187][FEHLER] rolle_leer — COMIC_MPROLLE=host|handy setzen (B188-3: ohne Rolle laufen beide Prozesse als Handy, kein Welcome)")
		get_tree().quit(1)
		return
	if rolle == "host":
		await _host()
	else:
		await _handy()
	get_tree().quit()


func _mp():
	var mp = NetManager.mp_ref
	if mp != null and is_instance_valid(mp):
		return mp
	return null


func _host() -> void:
	for _f in range(16):
		await get_tree().physics_frame
	gm.call("set_game_mode", 2)
	gm.set("role_bildschirm", true)
	NetManager.ENET_PORT = port
	gm.call("start_lan_host", 2)
	print("[WAFFE187][HOST] wartet auf handy port=%d" % port)
	var warte := 0.0
	while warte < 70.0:
		await get_tree().create_timer(0.5).timeout
		warte += 0.5
		var mp = _mp()
		if mp == null:
			continue
		var handys: int = 0
		for s in (mp.get("spieler") as Dictionary).keys():
			if int(s) != 1:
				handys += 1
		if handys >= 1:
			break
	var mp2 = _mp()
	if mp2 == null or (mp2.get("spieler") as Dictionary).is_empty():
		print("[WAFFE187][HOST] FEHLER kein_handys_da wartezeit=%.1fs" % warte)
		return
	if OS.get_environment("COMIC_WAFFE_OHNE_RUN") == "1":
		print("[WAFFE187][HOST] run_start UEBERSPRUNGEN (Diagnose Bisekt) wartezeit=%.1fs" % warte)
		await get_tree().create_timer(50.0).timeout
		print("[WAFFE187][HOST] ende")
		return
	gm.call("start_lan_run_as_host")
	print("[WAFFE187][HOST] run_gestartet wartezeit=%.1fs zustand=%d" % [warte, int(gm.get("current_state"))])
	await get_tree().create_timer(50.0).timeout
	print("[WAFFE187][HOST] ende")


func _handy() -> void:
	for _f in range(16):
		await get_tree().physics_frame
	NetManager.ENET_PORT = port
	gm.call("start_lan_join", "127.0.0.1")
	var warte := 0.0
	var slot := 0
	while warte < 70.0:
		await get_tree().create_timer(0.5).timeout
		warte += 0.5
		var mp = _mp()
		if mp != null:
			slot = int(mp.get("mein_slot"))
			if slot > 0:
				break
	if slot <= 0:
		print("[WAFFE187][HANDY] FEHLER kein_welcome nach %.1fs" % warte)
		return
	print("[WAFFE187][HANDY] willkommen slot=%d wartezeit=%.1fs" % [slot, warte])
	# Der Host startet den Run erst, wenn ALLE Prozesse bereit sind - die Figur
	# (und damit der Waffen-Key) existiert erst danach. Also polling statt Wartezeit.
	var txt := ""
	var warte2 := 0.0
	while warte2 < 45.0:
		txt = str(gm.call("_slot_waffe_text", slot))
		if txt != "":
			break
		await get_tree().create_timer(0.5).timeout
		warte2 += 0.5
	print("[WAFFE187][HANDY] waffe_text=%s nach=%.1fs zustand=%d" % [
		txt if txt != "" else "leer", warte2, int(gm.get("current_state"))])
	# Dranbleiben: der Host startet den Run oft erst NACH der ersten Antwort -
	# die prove-Phase haelt den Client 12 s lang am Leben, damit Snapstream,
	# RUNSTEPs und ein Texturfehlgriff ([TEX][FEHLT]) sicher sichtbar werden.
	await get_tree().create_timer(12.0).timeout
	var txt2 := str(gm.call("_slot_waffe_text", slot))
	print("[WAFFE187][HANDY] nachlauf waffe_text=%s zustand=%d" % [txt2, int(gm.get("current_state"))])
