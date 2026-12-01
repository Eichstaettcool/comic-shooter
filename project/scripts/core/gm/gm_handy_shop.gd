# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_difficulty.gd"


# ============================================================
# v1.84 (S1-S5): Handy-Shop. Der Bildschirm haelt die Kassen; jedes Handy sieht
# nur seinen Sitz. Gekauft wird per Ereignis (MP_EV_KAUF), "WEITER" per
# MP_EV_WEITER. Kein get_tree().paused mehr - die Welt laeuft weiter.
# ============================================================
func mp_phase() -> String:
	# v1.88 (P1): Phase fuer den Snapshot - "over" ist der Ausloeser fuer den
	# Neustart-Knopf auf dem Handy.
	if current_state == GameState.MENU or current_state == GameState.LOBBY:
		return "lobby"
	if current_state == GameState.DEAD:
		return "over"
	if in_shop:
		return "shop"
	return "fight"

func mp_leben() -> int:
	# Lebende Sitze (nicht downed, nicht Zuschauer) fuer den Snapshot.
	if not mp_aktiv():
		return 0
	return _alive_slots().size()

func mp_aktiv() -> bool:
	return NetManager.mp_modus and NetManager.mp_ref != null and is_instance_valid(NetManager.mp_ref)

func _kern_aktiv() -> bool:
	# v1.86: Der neue Kern ist Standard. Alter Pfad nur mit COMIC_NET=alt.
	return OS.get_environment("COMIC_NET") != "alt"

func _kern_lobby_neu() -> void:
	# Lobby-Anzeige aus dem Kern speisen (NetManager.lobby ist nur noch Anzeige-Daten).
	if not mp_aktiv():
		return
	NetManager.lobby.clear()
	NetManager.lobby[1] = { "slot": 1, "name": p_name, "color": p_color, "hat": p_hat,
		"ready": true, "host": true }
	var mp = NetManager.mp_ref
	var namen: Dictionary = mp.get("_namen")
	for s in (mp.get("spieler") as Dictionary).keys():
		if int(s) == 1:
			continue
		NetManager.lobby[int(s)] = { "slot": int(s), "name": str(namen.get(int(s), "Handy")),
			"color": int(s) % 6, "hat": 0, "ready": true, "host": false }
	ui_manager.update_lobby(NetManager.lobby, 6, true)
	print("[KERN][LOBBY] sitze=%d handys=%d" % [NetManager.lobby.size(), NetManager.lobby.size() - 1])

func endlos_muenz(punkte: int) -> int:
	var d: Dictionary = diff_data()
	var f: float = float(d.get("coins", 1.0)) * ENDLOS_MUENZ_FAKTOR
	return maxi(1, int(round(float(maxi(1, punkte)) * f)))

func _muenz_bilanz() -> void:
	# Ein Beleg pro Welle: verdiente Muenzen gegen den billigsten Artikel im
	# Karten-Shop. Ohne diese Zeile ist "Shop ist bezahlbar" nicht messbar.
	print("[ECO][BILANZ] welle=%d muenzen_welle=%d kasse=%d billigster=%d bezahlbar=%s" % [
		wave, _wave_muenz_summe, coins, _billigster_mobilpreis(),
		str(coins >= _billigster_mobilpreis())])
	_wave_muenz_summe = 0

func _billigster_mobilpreis() -> int:
	# Mars-Lager/Sondenstation/Rover-Wrack: billigster Artikel des aktuellen Orts.
	var sl = _shopl_p()
	var preise: Array = []
	for e in sl.call("mobile_offers", ""):
		preise.append(int(e.get("price", 0)))
	if preise.is_empty():
		return 999999
	preise.sort()
	return int(preise[0])

func _mp_slots() -> Array:
	# Sitze des neuen Kerns (Bildschirm = 1). Ohne Kern die lokale Sicht.
	var out: Array = []
	var mp = NetManager.mp_ref
	if mp != null and is_instance_valid(mp):
		var sp: Dictionary = mp.get("spieler")
		for s in sp.keys():
			out.append(int(s))
	if out.is_empty():
		for s2 in players.keys():
			out.append(int(s2))
	out.sort()
	return out

func _mp_sitze_am_tisch() -> Array:
	# Wer muss "WEITER" druecken? Der Bildschirm-Sitz nicht, wenn die Rolle
	# "Bildschirm" ist (kein lokaler Spieler).
	var out: Array = []
	for s in _mp_slots():
		if int(s) == 1 and role_bildschirm:
			continue
		out.append(int(s))
	return out

func _on_mp_spieler_getrennt(slot: int, grund: int) -> void:
	# v1.85 (C3): Ein weggegangenes Handy darf die Runde nicht blockieren.
	# Es gilt als "fertig", der Slot bleibt 20 s fuer Reconnect warm.
	shop_ready[int(slot)] = true
	print("[MP][TRENNUNG] slot=%d grund=%d gilt_als_fertig=true" % [slot, grund])
	# v1.93: geteilte Couch-Lobby ueber den Austritt informieren (Server).
	if lobby != null and bool(lobby.get("ist_server")):
		lobby.call("austritt", slot)

func mp_mein_slot() -> int:
	# Im neuen Kern ist mein_slot die Wahrheit - gm.my_slot gehoert zum alten Pfad.
	var mp = NetManager.mp_ref
	if mp != null and is_instance_valid(mp) and int(mp.get("mein_slot")) > 0:
		return int(mp.get("mein_slot"))
	return int(my_slot)

func mp_slot_im_shop(slot: int) -> bool:
	if not mp_aktiv():
		return false
	if int(game_mode) == 2:
		# Runden-Shop: die Phase gilt fuer alle Sitze (Rundenpause = Einkauf).
		return bool(_rm().intermission)
	return in_shop and not bool(shop_ready.get(int(slot), true))

func mp_shop_daten(slot: int) -> Dictionary:
	# S1: Was das Handy fuer DIESEN Sitz anzeigen soll. Der Snapshot schickt es
	# als shop[slot] mit; angebote-Tupel = [id, preis, rabatt, gekauft].
	# RUNDEN-Modus (der Shop, der im Spiel wirklich aufgeht): drei Karten je Runde.
	if int(game_mode) == 2:
		return _mp_shop_daten_runden(slot)
	var angebote: Array = []
	var gekauft: Dictionary = slot_bought.get(slot, {})
	for o in shop_offers:
		var iid: String = str(o.get("id", "?"))
		var rabatt: int = int(o.get("rabatt", 0))
		angebote.append([iid, shop_price(int(o.get("price", 0))), rabatt,
			1 if bool(gekauft.get(iid, false)) else 0])
	var d: Dictionary = {
		"offen": mp_slot_im_shop(slot),
		"angebote": angebote,
		"muenzen": int(slot_coins.get(slot, 0)),
		"kaeufe": int(slot_purchases_left.get(slot, SHOP_BUY_LIMIT)),
		"waffe": _mp_sitz_waffe_id(slot),
	}
	return d

func _mp_sitz_waffe_id(slot: int) -> String:
	# v1.87-Rest 1: aktueller Waffen-Key (weapon_xxx) des Sitzes. Sitz-Figur ist
	# die einzige Wahrheit - dieselbe, die RoundsShop bei einem Kauf umbiegt.
	var p = _player_for_slot(slot)
	if p != null and is_instance_valid(p) and p.has_method("get_weapon_key"):
		return str(p.call("get_weapon_key"))
	return ""

func mp_kauf(slot: int, item: String) -> Dictionary:
	# S3: Kauf eines Handy-Sitzes. Erst die Phase, dann Deckung/Belegung des Sitzes.
	if int(game_mode) == 2:
		return _mp_runden_kauf(slot, item)
	var phase_offen: bool = in_shop and not bool(shop_ready.get(slot, true))
	if not phase_offen:
		print("[MP][KAUF] slot=%d item=%s grund=shop_zu muenzen=%d" % [
			slot, item, int(slot_coins.get(slot, 0))])
		return { "ok": false, "grund": "shop_zu" }
	var r: Dictionary = _apply_shop_purchase(item, slot)
	if bool(r.get("ok", false)):
		print("[MP][KAUF] slot=%d item=%s ausgefuehrt=true preis=%d muenzen=%d kaeufe=%d" % [
			slot, item, int(r.get("preis", 0)), int(r.get("muenzen", 0)), int(r.get("kaeufe", 0))])
	else:
		print("[MP][KAUF] slot=%d item=%s grund=%s muenzen=%d preis=%s" % [
			slot, item, str(r.get("grund", "?")), int(slot_coins.get(slot, 0)), str(r.get("preis", "-"))])
	return r

func mp_weiter(slot: int) -> void:
	# S2/S4: "WEITER" auf dem Handy. Der Sitz ist fertig, die Welt laeuft weiter.
	if int(game_mode) == 2:
		# v1.85 (C3): Runden-Modus wartet auf ALLE Sitze - wie der Wellen-Shop.
		shop_ready[slot] = true
		var fertig: Array = []
		var offen: Array = []
		for s in _mp_sitze_am_tisch():
			if bool(shop_ready.get(s, false)):
				fertig.append(s)
			else:
				offen.append(s)
		print("[MP][WEITER] slot=%d modus=runden runde=%d fertig=%s offen=%s" % [
			slot, rounds_round_no(), str(fertig), str(offen)])
		if offen.is_empty():
			print("[MP][WEITER] alle_fertig=true -> naechste Runde")
			_rm().next_round()
		return
	if not in_shop:
		print("[MP][WEITER] slot=%d ignoriert grund=kein_shop" % slot)
		return
	shop_ready[slot] = true
	var fertig: Array = []
	var offen: Array = []
	for s in _mp_slots():
		if bool(shop_ready.get(s, false)):
			fertig.append(s)
		else:
			offen.append(s)
	print("[MP][WEITER] slot=%d fertig=%s offen=%s" % [slot, str(fertig), str(offen)])
	if offen.is_empty():
		print("[MP][WEITER] alle_fertig=true -> naechste Welle")
		_next_wave(true)

func mp_shop_empfangen(slot: int, d: Dictionary) -> void:
	# S2: Snapshot-Stand fuer den eigenen Sitz an das Handy-Overlay geben.
	if slot != mp_mein_slot():
		return
	_mp_shop_letzte = d
	var p = _handy_shop_p()
	var offen: bool = bool(d.get("offen", false))
	if offen:
		if not bool(p.call("ist_offen")):
			p.call("open", d)
			# Das grosse Bildschirm-Overlay hat auf dem Handy nichts zu suchen.
			ui_manager.hide_shop()
		else:
			p.call("aktualisieren", d)
	else:
		if bool(p.call("ist_offen")):
			p.call("schliessen")

func _handy_shop_p():
	if _handy_shop == null or not is_instance_valid(_handy_shop):
		_handy_shop = HANDY_SHOP_SKRIPT.new()
		_handy_shop.host = self
		ui_manager.add_child(_handy_shop)
		_handy_shop.kauf_gewuenscht.connect(_on_handy_kauf)
		_handy_shop.weiter_gedrueckt.connect(_on_handy_weiter)
		print("[HANDYSHOP][BAU] overlay angelegt karten=3")
	return _handy_shop

func _on_handy_kauf(id: String) -> void:
	var slot: int = mp_mein_slot()
	if mp_aktiv() and bool(NetManager.mp_ref.call("ist_client")):
		NetManager.mp_ref.call("ereignis_senden", MP_EV_KAUF, { "item": id })
		# Muenzstand aus dem Snapshot (die eigene Kasse fuehrt der Bildschirm).
		print("[MP][KAUF] anfrage slot=%d item=%s muenzen=%d" % [
			slot, id, int(_mp_shop_letzte.get("muenzen", 0))])
		return
	# Bildschirm mit eigenem Sitz kauft direkt.
	mp_kauf(slot, id)

func _on_handy_weiter() -> void:
	var slot: int = mp_mein_slot()
	if mp_aktiv() and bool(NetManager.mp_ref.call("ist_client")):
		NetManager.mp_ref.call("ereignis_senden", MP_EV_WEITER, { "fertig": 1 })
		print("[MP][WEITER] anfrage slot=%d" % slot)
		return
	mp_weiter(slot)

func shop_item_label(id: String) -> String:
	for it in SHOP_ITEMS:
		if str(it["id"]) == id:
			return str(it.get("label", id))
	for it2 in SHOP_RARE_ITEMS:
		if str(it2["id"]) == id:
			return str(it2.get("label", id))
	return id.to_upper()

func shop_icon_key(id: String) -> String:
	# v1.84 (S2): Icon je Artikel - Handy-Shop zeigt dieselben Bilder wie der
	# Bildschirm. Reihenfolge: Runden-Shop-Katalog, dann Wellen-Shop-Tabelle,
	# dann Waffen-id selbst, sonst "chest" als neutraler Ersatz.
	var key: String = str(WSHOP_SKRIPT.icon_key_of(id))
	if key != "":
		return key
	key = str(SHOP_ICON_FALLBACK.get(id, ""))
	if key != "":
		return key
	if id.begins_with("weapon_"):
		return id
	return "chest"

func _mp_runden_karten(r: int) -> Array:
	var aus: Array = []
	var ws: Array = WSHOP_SKRIPT.WEAPONS
	var ls: Array = WSHOP_SKRIPT.LIFE
	var ps: Array = WSHOP_SKRIPT.POTIONS
	aus.append({ "id": str(ws[absi(r) % ws.size()]["id"]), "art": "waffe" })
	aus.append({ "id": str(ls[absi(r) % ls.size()]["id"]), "art": "leben" })
	aus.append({ "id": str(ps[absi(r) % ps.size()]["id"]), "art": "trank" })
	var offer: String = str(_rm().offer_id)
	for e in aus:
		if str(e["id"]) == offer:
			e["rabatt"] = 25
	return aus

func _mp_runden_preis(id: String, rabatt: bool) -> int:
	# v1.85 (C1): derselbe Preis wie beim Kauf - eine Quelle (RoundsShop).
	return int(_rounds_shop().preis_von(_mp_runden_art(id), id, "common", rabatt))

func _mp_runden_art(id: String) -> String:
	return "waffe" if id.begins_with("weapon_") else "artikel"

func _mp_shop_daten_runden(slot: int) -> Dictionary:
	var angebote: Array = []
	var gekauft: Dictionary = slot_bought.get(slot, {})
	for k in _mp_runden_karten(rounds_round_no()):
		var iid: String = str(k["id"])
		var rabatt: int = int(k.get("rabatt", 0))
		angebote.append([iid, _mp_runden_preis(iid, rabatt > 0), rabatt,
			1 if bool(gekauft.get(iid, false)) else 0])
	return {
		"offen": bool(_rm().intermission),
		"angebote": angebote,
		"muenzen": int(slot_coins.get(slot, 0)),
		"kaeufe": int(slot_purchases_left.get(slot, SHOP_BUY_LIMIT)),
		"waffe": _mp_sitz_waffe_id(slot),
	}

func mp_shop_phase_starten() -> void:
	# Beim Rundenwechsel: neue Karten, neue Belegung, eigene Kaeufe je Sitz.
	if not mp_aktiv():
		return
	for s in _mp_slots():
		slot_bought[s] = {}
		slot_purchases_left[s] = SHOP_BUY_LIMIT
		shop_ready[s] = false
		if not slot_coins.has(int(s)):
			slot_coins[int(s)] = 0        # Kasse anlegen, Einnahmen kommen aus Kills
		if int(s) == int(my_slot):
			slot_coins[s] = coins
	var ids: Array = []
	for k in _mp_runden_karten(rounds_round_no()):
		ids.append("%s:%d" % [str(k["id"]), _mp_runden_preis(str(k["id"]), int(k.get("rabatt", 0)) > 0)])
	print("[MP][SHOP][RUNDE] runde=%d karten=%s kassen=%s" % [
		rounds_round_no(), str(ids), str(slot_coins)])

func _mp_runden_kauf(slot: int, item: String) -> Dictionary:
	# C3 (v1.85): Phase, Belegung und Kartenzugehoerigkeit pruefen - bezahlt und
	# angewendet wird dann in RoundsShop (dieselbe Logik wie das Bildschirm-Panel).
	if not bool(_rm().intermission):
		print("[MP][KAUF] slot=%d item=%s grund=shop_zu" % [slot, item])
		return { "ok": false, "grund": "shop_zu" }
	var karte: Dictionary = {}
	for k in _mp_runden_karten(rounds_round_no()):
		if str(k["id"]) == item:
			karte = k
	if karte.is_empty():
		print("[MP][KAUF] slot=%d item=%s grund=nicht_angeboten" % [slot, item])
		return { "ok": false, "grund": "nicht_angeboten" }
	var gekauft: Dictionary = slot_bought.get(slot, {})
	if bool(gekauft.get(item, false)):
		print("[MP][KAUF] slot=%d item=%s grund=bereits_gekauft" % [slot, item])
		return { "ok": false, "grund": "bereits_gekauft" }
	var frei: int = int(slot_purchases_left.get(slot, SHOP_BUY_LIMIT))
	if frei <= 0:
		print("[MP][KAUF] slot=%d item=%s grund=keine_kaeufe" % [slot, item])
		return { "ok": false, "grund": "keine_kaeufe" }
	var rabatt: bool = int(karte.get("rabatt", 0)) > 0
	var kind: String = "waffe" if str(karte.get("art", "")) == "waffe" else "artikel"
	var r: Dictionary = _rounds_shop().kauf_fuer_sitz(slot, kind, item, "common", rabatt)
	if not bool(r.get("ok", false)):
		print("[MP][KAUF] slot=%d item=%s grund=%s muenzen=%d" % [
			slot, item, str(r.get("grund", "?")), int(r.get("muenzen", slot_coins.get(slot, 0)))])
		return r
	slot_purchases_left[slot] = frei - 1
	gekauft[item] = true
	slot_bought[slot] = gekauft
	print("[MP][KAUF] slot=%d item=%s art=%s preis=%d rabatt=%s ausgefuehrt=true muenzen=%d kaeufe=%d" % [
		slot, item, str(karte.get("art", "?")), int(r.get("preis", 0)), str(rabatt),
		int(r.get("muenzen", 0)), frei - 1])
	return r

func _rounds_shop():
	# v1.85 (C1): eine Kauf-Logik fuer Panel und Handy.
	if _rounds_shop_ref == null:
		_rounds_shop_ref = ROUNDS_SHOP_SKRIPT.new()
		_rounds_shop_ref.host = self
	return _rounds_shop_ref

func _tick_shop_offen(delta: float) -> void:
	# v1.84 (S4): Shop-Uhr laeuft OHNE globales Pause. Der einkaufende Sitz steht
	# (Eingabe wird im Kern genullt) und ist unverwundbar (is_protected).
	shop_time -= delta
	_shop_pause_log_t += delta
	if _shop_pause_log_t >= 1.0:
		_shop_pause_log_t = 0.0
		for s in _mp_slots():
			if bool(shop_ready.get(s, true)):
				continue
			print("[SHOP][PAUSE] global=%s slot=%d steht=true wellenuhr=weiter shop_rest=%.1f wellen_rest=%d" % [
				str(get_tree().paused), int(s), shop_time, wave_remaining])
	if shop_time <= 0.0:
		_sdiag("TIMEOUT", "Shop-Zeit abgelaufen -> naechste Welle")
		_next_wave(true)

func _player_for_slot(slot: int) -> Node:
	if slot == my_slot and is_instance_valid(player):
		return player
	var p = players.get(slot, null)
	if is_instance_valid(p):
		return p
	return player

func _apply_purchase(id: String, p: Node, fuer_slot: int = -1) -> void:
	# v1.84: fuer_slot = der Sitz, der bezahlt hat (gold_plus schrieb vorher
	# immer auf my_slot - im Handy-Shop waere das Gold beim falschen Spieler gelandet).
	var ziel_slot: int = fuer_slot if fuer_slot >= 0 else int(my_slot)
	# Runde 34: Rare-Items
	match id:
		"heal_plus":
			p.call("heal", 99)
			if p.has_method("add_max_health"):
				p.call("add_max_health", 3)
			return
		"shield_plus":
			p.call("add_shield", 3)
			return
		"maxhp2":
			if p.has_method("add_max_health"):
				p.call("add_max_health", 2)
			return
		"bomb_stash":
			p.call("add_utility", "bomb", 3)
			return
		"damage_plus":
			if p.has_method("add_damage_mult"):
				p.call("add_damage_mult", 0.35)
			return
		"speed_plus":
			if p.has_method("add_speed_mult"):
				p.call("add_speed_mult", 0.20)
			return
		"rapid_plus":
			rapid_time = maxf(rapid_time, 12.0)
			return
		"gold_plus":
			slot_coins[ziel_slot] = int(slot_coins.get(ziel_slot, 0)) + 60
			if ziel_slot == int(my_slot):
				coins = int(slot_coins.get(ziel_slot, coins))
			print("[SHOP][GOLD] slot=%d +60 -> %d" % [ziel_slot, int(slot_coins.get(ziel_slot, 0))])
			return
		"freeze_plus":
			freeze_time = maxf(freeze_time, 10.0)
			return
		"combo_plus":
			combo_count = combo_count + 1
			combo_timer = COMBO_WINDOW * 2.0
			return
	match id:
		"heal":
			p.call("heal", 99)
		"shield":
			p.call("add_shield", 2)
		"weapon":
			var ws := ["weapon_pistol", "weapon_shotgun", "weapon_machine", "weapon_laser", "weapon_revolver"]
			p.call("switch_weapon", ws[randi() % ws.size()])
		"maxhp":
			p.call("add_max_health")
		"speed":
			p.speed_mult = minf(1.6, p.speed_mult + 0.08)
		"damage":
			p.damage_mult = minf(3.0, p.damage_mult + 0.20)
		"potion":
			p.call("add_utility", "potion", 1)
		"bomb":
			p.call("add_utility", "bomb", 1)

func set_game_mode(m: int) -> void:
	# v1.63 (E1/E3): Der Wellen+Shop-Modus (1) ist entfernt. Alte Profile und
	# alte Aufrufe landen ohne Fehler auf ENDLOS.
	if m == 1:
		print("[PROFILE][MIGR] modus=1 -> endlos grund=entfernt ok=true")
		m = 0
	game_mode = clampi(m, 0, 2)
	ui_manager.set_mode_label(game_mode)
	print("[MODE] wahl=%d %s" % [game_mode, mode_name(game_mode)])
	_save_profile()

func cycle_game_mode() -> void:
	# v1.63 (E1): Zyklus der Startseite ist nur noch ENDLOS -> RUNDEN.
	set_game_mode(2 if game_mode == 0 else 0)

func mode_name(m: int = -1) -> String:
	match (game_mode if m < 0 else m):
		2: return "RUNDEN"
	# v1.85 (L1): keinen Wellen-Modus mehr - Modus 1 faellt auf ENDLOS.
	return "ENDLOS"

func set_round_difficulty(d: String) -> void:
	round_difficulty = d if Rounds.DIFFICULTY.has(d) else "normal"
	print("[WAVE][DIFF] grad=%s herzen_start=%d hp_mult=%.2f preis_mult=%.2f" % [
		round_difficulty, int(Rounds.DIFFICULTY[round_difficulty]["herzen"]),
		float(Rounds.DIFFICULTY[round_difficulty]["hp"]),
		float(Rounds.DIFFICULTY[round_difficulty]["preis"])])

func _rm():
	# Modul lazy anlegen (Fassade bleibt schlank, Modul kennt nur `host`)
	if rounds_mode == null:
		rounds_mode = RoundsMode.new()
		rounds_mode.host = self
	return rounds_mode

# --- Fassade fuer den RUNDEN-Modus (W2/W3) ---
func start_round() -> void: _rm().start_round()

func next_round() -> void: _rm().next_round()

func rounds_round_no() -> int: return int(_rm().round_no)

func rounds_lives() -> int: return int(_rm().lives)

func open_rounds_shop() -> void:
	# W2.3: Shop oeffnen pausiert das Spiel (Overlay liegt in der UI)
	if game_mode != 2:
		return
	if get_tree().paused:
		return
	if mp_aktiv():
		# v1.84 (S4): Der Bildschirm zeigt weiter das Spiel. Kein Pause, und in
		# der Bildschirm-Rolle auch kein eigenes Panel - gekauft wird auf dem Handy.
		mp_shop_phase_starten()
		if role_bildschirm:
			set_rounds_shop_open(false)
			print("[MP][SHOP] bildschirm=true panel=false grund=handy_shop modus=runden")
			return
		set_rounds_shop_open(false)
		ui_manager.open_rounds_shop()
		print("[WAVE][UI] shop_offen=true runde=%d pausiert=false quelle=mp" % rounds_round_no())
		return
	set_rounds_shop_open(true)
	ui_manager.open_rounds_shop()
	print("[WAVE][UI] shop_offen=true runde=%d" % rounds_round_no())
	# v1.70 (E6): Der Client oeffnet denselben Shop (sonst lief er weiter,
	# waehrend der Host pausiert war) und bekommt den Stand.
	if coop_host and lan_mode:
		NetManager.h_send_round_shop_open(true)
		_send_round_shop_state()

func set_rounds_shop_open(open: bool) -> void:
	_rm().set_shop_open(open)
	if not open:
		print("[WAVE][UI] shop_offen=false")
		if coop_host and lan_mode:
			NetManager.h_send_round_shop_open(false)

func _send_round_shop_state() -> void:
	# v1.70 (E6): Fertigkeiten, Herzen, Versicherungen, Schild und Muenzen.
	if not (coop_host and lan_mode):
		return
	var rm = _rm()
	var sk := PackedStringArray()
	var sv := PackedInt32Array()
	var stacks: Dictionary = rm.skill_stacks
	for k in stacks.keys():
		sk.append(str(k))
		sv.append(int(stacks[k]))
	NetManager.h_send_round_shop_state(sk, sv, int(rm.hearts_bought), int(rm.lives),
		int(rm.shield_extra), int(coins))
	print("[WSHOP][NET] state out skills=%d herzen=%d leben=%d schild=%d muenzen=%d" % [
		sk.size(), int(rm.hearts_bought), int(rm.lives), int(rm.shield_extra), int(coins)])

func _send_lobby_settings() -> void:
	# v1.70 (E12): Host schickt seine Einstellungen schon in der Lobby.
	# WICHTIG: lan_mode ist zu diesem Zeitpunkt noch false (kommt erst mit
	# start_game) - deshalb zaehlt hier NetManager.active.
	if not (NetManager.is_host and NetManager.active):
		return
	NetManager.h_send_lobby_settings(int(game_mode), int(difficulty), str(round_difficulty),
		str(season_id), str(active_map))

func _on_lobby_settings(mode: int, diff: int, rdiff: String, season: String, map_id: String) -> void:
	if NetManager.is_host:
		return
	_lobby_mode = int(mode)
	_lobby_diff = int(diff)
	_lobby_rdiff = str(rdiff)
	_lobby_season = str(season)
	_lobby_map = str(map_id)
	print("[LOBBY][EINST] in mode=%d grad=%d runden_grad=%s season=%s karte=%s quelle=host" % [
		_lobby_mode, _lobby_diff, _lobby_rdiff, _lobby_season, _lobby_map])
	if ui_manager != null and ui_manager.get("lobby_info") != null:
		ui_manager.show_lobby_settings_text(lobby_settings_text())

func lobby_settings_text() -> String:
	# Text fuer die Lobby (Host: eigene Werte, Client: Werte vom Host).
	var mode_txt: String = "ENDLOS" if int(game_mode) == 0 else "RUNDEN"
	var grad_txt: String = str(round_difficulty).to_upper() if int(game_mode) == 2 else str(Balance.stufe_von_index(int(difficulty))).to_upper()
	if NetManager.is_host:
		return "HOST: %s · %s · %s · %s" % [mode_txt, grad_txt, str(season_id).to_upper(), str(active_map).to_upper()]
	var m2: String = "ENDLOS" if _lobby_mode == 0 else "RUNDEN"
	var g2: String = _lobby_rdiff.to_upper() if _lobby_mode == 2 else str(Balance.stufe_von_index(clampi(_lobby_diff, 0, 3))).to_upper()
	return "HOST: %s · %s · %s · %s" % [m2, g2, _lobby_season.to_upper(), _lobby_map.to_upper()]

func _on_net_pause(an: bool) -> void:
	# Client: Pause des Hosts uebernehmen (Anzeige + Baum anhalten).
	if not coop_client:
		return
	paused = an
	get_tree().paused = an
	if ui_manager != null:
		if an:
			ui_manager.show_pause()
		else:
			ui_manager.hide_pause()
	print("[PAUSE][NET] host_pause=%s uebernommen=true" % str(an))

func _on_round_shop_open(offen: bool) -> void:
	# Client: Shop des Hosts oeffnen/schliessen (gleiches Overlay).
	if not coop_client:
		return
	_lan_shop_offen = offen
	if offen:
		set_rounds_shop_open(true)
		ui_manager.open_rounds_shop()
		print("[WSHOP][NET] state in offen=true pause=true")
	else:
		set_rounds_shop_open(false)
		if is_instance_valid(ui_manager.wave_shop):
			ui_manager.wave_shop.call("close")
		print("[WSHOP][NET] state in offen=false pause=false")

func _on_round_shop_state(sk: PackedStringArray, sv: PackedInt32Array, herzen: int, leben: int, schild: int, muenzen: int) -> void:
	if not coop_client:
		return
	var rm = _rm()
	rm.skill_stacks.clear()
	for i in range(sk.size()):
		rm.skill_stacks[str(sk[i])] = int(sv[i]) if i < sv.size() else 0
	rm.hearts_bought = herzen
	rm.lives = leben
	rm.shield_extra = schild
	coins = muenzen
	print("[WSHOP][NET] state in skills=%d herzen=%d leben=%d schild=%d muenzen=%d" % [
		sk.size(), herzen, leben, schild, muenzen])
	if is_instance_valid(ui_manager.wave_shop):
		ui_manager.wave_shop.call("_rebuild")

func _on_round_buy_request(peer_id: int, kind: String, id: String, rar: String, rabatt: bool) -> void:
	# Host: Client-Kauf ausfuehren (Preise/Effekte identisch zum eigenen Klick).
	if not coop_host:
		return
	print("[WSHOP][NET] kauf von peer=%d kind=%s id=%s rar=%s rabatt=%s" % [
		peer_id, kind, id, rar, str(rabatt)])
	if is_instance_valid(ui_manager.wave_shop):
		ui_manager.wave_shop.call("ausfuehren", kind, id, rar, rabatt)
	else:
		print("[WSHOP][NET][FEHLER] kauf ohne offenen Shop (peer=%d)" % peer_id)
	_send_round_shop_state()
	_send_round_state()

func buy_revive_available() -> bool: return _rm().can_buy_revive()
