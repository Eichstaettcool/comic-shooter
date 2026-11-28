extends Node
# warm187 — B186-6 Geraetetest (headless, drei Prozesse):
#   Ein Sitz trennt sich -> Warm-Fenster (20 s) laeuft ab -> der NAECHSTE
#   Gast bekommt denselben Slot wieder, nicht Slot 3.
#
# Aufruf (Reihenfolge waehrend, Port frei waehlen):
#   COMIC_LANTEST=warm187 COMIC_MPROLLE=host  COMIC_MPPORT=7821 ./Godot.exe --headless --path project
#   COMIC_LANTEST=warm187 COMIC_MPROLLE=gast1 COMIC_MPPORT=7821 ./Godot.exe --headless --path project
#     -> gast1 joined, spielt 4 s, verlaesst den Lauf (ENet-Timeout im Host: peer_disconnected)
#   (im Host-Log abwarten: [MP][WARM] abgelaufen slot=2 sitz_frei=true)
#   COMIC_LANTEST=warm187 COMIC_MPROLLE=gast2 COMIC_MPPORT=7821 ./Godot.exe --headless --path project
#     -> erwarteter Beleg: [MP][CLIENT] welcome slot=2  +  [WARM187][GAST] wiederverwendet=true
#
# Erwartung je Gast-Boot: ~13-20 s bis welcome (Textur-Vorlauf), deshalb
# laeuft der Host standardmaessig 110 s (COMIC_WARMHOST_SEK UEBERSCHREIBBAR).
#
# Interface: lan_diag_tmp ruft start(gm) auf; diese Datei beendet den Prozess selbst.

var gm: Node = null
var rolle := ""
var port := 7821


func start(g: Node) -> void:
	gm = g
	rolle = OS.get_environment("COMIC_MPROLLE")
	if OS.get_environment("COMIC_MPPORT") != "":
		port = int(OS.get_environment("COMIC_MPPORT"))
	print("[WARM187] rolle=%s port=%d" % [rolle, port])
	if rolle == "":
		print("[WARM187][FEHLER] rolle_leer — COMIC_MPROLLE=host|gast1|gast2 setzen (B188-3)")
		get_tree().quit(1)
		return
	if rolle == "host":
		await _host()
	else:
		await _gast()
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
	var sek: float = 110.0
	if OS.get_environment("COMIC_WARMHOST_SEK") != "":
		sek = float(OS.get_environment("COMIC_WARMHOST_SEK"))
	print("[WARM187][HOST] bereit port=%d dauer=%.0fs" % [port, sek])
	var t := 0.0
	while t < sek:
		await get_tree().create_timer(5.0).timeout
		t += 5.0
		var mp = _mp()
		var sitze: Array = []
		var warm: Array = []
		if mp != null:
			for s in (mp.get("spieler") as Dictionary).keys():
				sitze.append(int(s))
			for s2 in (mp.get("_slot_warm") as Dictionary).keys():
				warm.append(int(s2))
		print("[WARM187][HOST] t=%.0fs sitze=%s warm=%s" % [t, str(sitze), str(warm)])
	print("[WARM187][HOST] ende")


func _gast() -> void:
	for _f in range(16):
		await get_tree().physics_frame
	NetManager.ENET_PORT = port
	gm.call("start_lan_join", "127.0.0.1")
	var warte := 0.0
	var slot := 0
	while warte < 55.0:
		await get_tree().create_timer(0.5).timeout
		warte += 0.5
		var mp = _mp()
		if mp != null:
			slot = int(mp.get("mein_slot"))
			if slot > 0:
				break
	if slot <= 0:
		print("[WARM187][GAST] rolle=%s FEHLER kein_welcome nach %.1fs" % [rolle, warte])
		return
	var erwartet: int = 2
	if OS.get_environment("COMIC_WARMERWARTET") != "":
		erwartet = int(OS.get_environment("COMIC_WARMERWARTET"))
	print("[WARM187][GAST] rolle=%s slot=%d erwartet=%d wiederverwendet=%s wartezeit=%.1fs" % [
		rolle, slot, erwartet, str(slot == erwartet), warte])
	# kurz mitspielen, damit der Host einen echten peer_disconnected sieht.
	await get_tree().create_timer(4.0).timeout
