extends Node
# Drei Prozesse mit COMIC_LANTEST=lan_wechsel und COMIC_MPROLLE=a|b|client.
# COMIC_ENET_PORT bezeichnet bei allen den Basisport. Host B nutzt den Folgeport.

var gm: Node
var basisport: int

func start(manager: Node) -> void:
	gm = manager
	basisport = NetManager.ENET_PORT
	await get_tree().process_frame
	var rolle := OS.get_environment("COMIC_MPROLLE")
	var ok := false
	match rolle:
		"a", "b":
			ok = await _host(rolle)
		"client":
			ok = await _client()
	print("[LAN-WECHSEL] %s %s" % [rolle, "OK" if ok else "FEHLER"])
	get_tree().quit(0 if ok else 1)

func _warte(bedingung: Callable, sekunden: float = 30.0) -> bool:
	var ende := Time.get_ticks_msec() + int(sekunden * 1000)
	while not bedingung.call():
		if Time.get_ticks_msec() >= ende:
			return false
		await get_tree().create_timer(0.1).timeout
	return true

func _host(rolle: String) -> bool:
	if rolle == "b":
		NetManager.ENET_PORT += 1
	gm.role_bildschirm = true
	gm.start_lan_host(2)
	if NetManager.mp_ref == null:
		return false
	if not await _warte(func(): return not gm.lobby.zustand.slots.is_empty(), 95):
		return false
	if rolle == "b":
		if not await _warte(func(): return true in gm.lobby.zustand.bereit.values()):
			return false
		gm.lobby.request_start()
		if not await _warte(func(): return gm.lobby.zustand.slots.is_empty()):
			return false
		if not await _warte(func(): return not gm.lobby.zustand.slots.is_empty()):
			return false
	return await _warte(func(): return gm.lobby.zustand.slots.is_empty())

func _button(port: int) -> Button:
	for node in gm.ui_manager.lan_list.get_children():
		if node is Button and not node.is_queued_for_deletion() and ("Port %d " % port) in node.text:
			return node
	return null

func _client() -> bool:
	var ui: Node = gm.ui_manager
	gm.start_lan_join("  ")
	if NetManager.mp_ref != null or not "IP" in ui.lan_status.text:
		return false
	gm.start_lan_join("127.0.0.1", basisport + 2)
	if not await _warte(func(): return NetManager.mp_ref == null):
		return false
	if not ui.lan_panel.visible or not ("Host" in ui.lan_status.text):
		return false
	if not await _warte(func(): return _button(basisport) != null):
		return false
	gm.start_lan_host(2)
	if NetManager.mp_ref != null or not "konnte nicht starten" in ui.lan_status.text:
		return false
	for port in [basisport, basisport + 1]:
		ui._open_lan_panel()
		if not await _warte(func(): return _button(port) != null):
			return false
		var beitritt_ms := Time.get_ticks_msec()
		_button(port).pressed.emit()
		if not await _warte(func(): return gm.current_state == gm.GameState.LOBBY):
			return false
		print("[LAN-WECHSEL] Beitritt port=%d ms=%d" % [port, Time.get_ticks_msec() - beitritt_ms])
		await get_tree().create_timer(1.5).timeout
		if gm.current_state != gm.GameState.LOBBY or NetManager.mp_ref.port_num != port:
			return false
		if port == basisport:
			gm.couch_ui._overlay._verlassen_btn.pressed.emit()
			if NetManager.mp_ref != null or gm.current_state != gm.GameState.MENU:
				return false
		else:
			gm.lobby.set_bereit(true)
			if not await _warte(func(): return gm.current_state == gm.GameState.PLAYING):
				return false
			gm.leave_lobby()
			await get_tree().process_frame
			gm.start_lan_join("127.0.0.1", port)
			if not await _warte(func(): return gm.current_state == gm.GameState.PLAYING):
				return false
			await get_tree().process_frame
			if TextureManager.run_fertig():
				return false
			gm.leave_lobby()
	return true
