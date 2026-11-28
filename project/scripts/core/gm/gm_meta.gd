# gm_state.gd — v1.88 (A3-Split): der ZUSTAND des Spiels (Daten der Kette).
# Alle Variablen, Konstanten und Tabellen des Controllers, unveraendert aus
# game_manager.gd hierher gestellt. dazu: die statische Tabelle _build_difficulty
# (statische Methoden sind NICHT virtuell, die bleiben besser in der Datei, die
# sie braucht).
# Kette: gm_api -> gm_state -> gm_mp_events -> ... -> game_manager.gd (Blett).
extends "res://scripts/core/gm/gm_handy_shop.gd"


func _maps_aktiv() -> Array:
	# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - sperrt nur den Pfad,
	# loescht keine Daten (Preis, Pool, Biom, Jahreszeiten bleiben im Profil).
	var out: Array = []
	var gesperrt: int = 0
	for m in MAPS_ALLE:
		if str(m["id"]) == "jungle" and not SeasonsModule.JUNGLE_AKTIV:
			gesperrt += 1
			continue
		out.append(m)
	print("[MAP][LISTE] planets=%d jungle_aktiv=%s gesperrt=%d ids=%s" % [
		out.size(), str(SeasonsModule.JUNGLE_AKTIV), gesperrt,
		str(out.map(func(m): return str(m["id"])))])
	return out

func rarity_color(r: String) -> Color:
	# Runde 37: einheitliche Seltenheitsfarben (grau / blau / lila / gold)
	match r:
		"rare":
			return Color(0.36, 0.68, 1.0)
		"epic":
			return Color(0.78, 0.45, 1.0)
		"legendary":
			return Color(1.0, 0.82, 0.25)
	return Color(0.82, 0.85, 0.88)

func get_chests_since_rare() -> int:
	# Runde 36: fuer die Pity-Regel im chest_system
	return chests_since_rare

func map_data(mid: String = "") -> Dictionary:
	var want := mid if mid != "" else active_map
	# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - letzte Sperre vor dem Weltaufbau.
	# Jeder Weg (Wahl, Spielstand, Koop-Init, Diag) landet hier; deshalb reicht dieser
	# eine Test, damit keine gesperrte Karte gebaut wird.
	if want == "jungle" and not SeasonsModule.JUNGLE_AKTIV:
		print("[MAP][JUNGLE] gesperrt=true ersatz=earth quelle=map_data want=%s" % want)
		if active_map == "jungle":
			active_map = "earth"
		want = "earth"
	for m in MAPS:
		if str(m["id"]) == want:
			return m
	return MAPS[0]

func is_map_unlocked(mid: String) -> bool:
	return unlocked_maps.has(mid)

func set_active_map(mid: String) -> void:
	# v1.77: JUNGLE STILLGELEGT (Rueckkehr moeglich) - die Karte ist nicht waehlbar,
	# auch wenn ein alter Spielstand sie noch in unlocked_maps hat.
	if str(mid) == "jungle" and not SeasonsModule.JUNGLE_AKTIV:
		print("[MAP][JUNGLE] gesperrt=true ersatz=earth quelle=wahl abgewiesen=true")
		return
	if not is_map_unlocked(mid):
		return
	active_map = mid
	_save_profile()
	ui_manager.refresh_maps_ui()

func buy_map(mid: String) -> bool:
	var d := map_data(mid)
	var price := int(d.get("price", 600))
	var gate: Dictionary = d.get("gate", {})
	# v1.62 (D2/D3): kein XP-Schalter, keine prereq-Kette - nur Gold.
	print("[KARTE][PREIS] planet=%s preis=%d" % [mid, price])
	print("[KARTE][GATE] planet=%s gate=%s blockiert=%s" % [mid, str(gate.keys()), str(not gate.is_empty())])
	if price <= 0 or is_map_unlocked(mid):
		print("[KARTE][KAUF] planet=%s preis=%d bereits_frei=%s ok=false" % [mid, price, str(is_map_unlocked(mid))])
		return false
	if gold < price:
		print("[KARTE][KAUF] planet=%s preis=%d gold=%d ok=false grund=zu_wenig_gold gold_nachher=%d" % [
			mid, price, gold, gold])
		return false
	var gold_vor: int = gold
	gold -= price
	_unlock_map(mid)
	# v1.44 (K2): Kartenkauf schaltet NUR die Startjahreszeit frei.
	if not season_unlocks.has(mid):
		season_unlocks[mid] = ["spring"]
	var frei: Array = season_unlocks[mid]
	print("[KARTE][KAUF] planet=%s frei=true preis=%d gold_vorher=%d gold_nachher=%d saison=%s" % [
		mid, price, gold_vor, gold, str(frei)])
	_save_profile()
	ui_manager.show_banner("KARTE FREIGESCHALTET: " + str(d["name"]), Color(0.55, 0.95, 1.0))
	ui_manager.refresh_level_ui()
	return true

func _unlock_map(mid: String) -> bool:
	if unlocked_maps.has(mid):
		return false
	unlocked_maps.append(mid)
	return true

func _unlock_color(i: int) -> bool:
	if unlocked_colors.has(i):
		return false
	unlocked_colors.append(i)
	return true

func is_color_unlocked(i: int) -> bool:
	return unlocked_colors.has(i)

func gold_diff_name() -> String:
	# v1.62 (B3): Welche Stufe zahlt fuer das Account-Gold?
	if game_mode == 2:
		# RUNDEN kennt leicht|normal|hart - hart ist die schwerste Stufe.
		match round_difficulty:
			"leicht":
				return "leicht"
			"hart":
				return "hardcore"
			_:
				return "normal"
	var i: int = clampi(difficulty, 0, Balance.STUFEN.size() - 1)
	return str(Balance.STUFEN[i])

func level_need(n: int = 0) -> int:
	# v1.62 (C3): need(n) = 6000 + 3000*(n-1); ohne Argument das aktuelle Level.
	var lvl: int = p_level if n <= 0 else n
	return Economy.level_need(lvl)

func award_run_gold() -> int:
	# v1.62 (B1-B3, C2-C5): Gold + XP + Level-Ups an EINER Stelle.
	var lvl: int = maxi(1, level)
	var stufe: String = gold_diff_name()
	var mult: float = Economy.diff_mult(stufe)
	var g: int = Economy.gold_for(score, lvl, coins, stufe)
	gold += g
	xp_total += score
	print("[GOLD][FORMEL] faktor=%.2f diff=%s mult=%.2f" % [Economy.GOLD_FAKTOR, stufe, mult])
	print("[GOLD][RUN] score=%d lvl=%d coins=%d stufe=%s mult=%.2f gold=+%d stand=%d xp_total=%d gold_pro_score=%.1f" % [
		score, lvl, coins, stufe, mult, g, gold, xp_total, float(g) / maxf(1.0, float(score))])
	# --- XP auf das KONTO (C2): Buchen, dann Level-Up-Schleife (C5) ---
	p_xp += score
	print("[XP][RUN] score=%d p_xp=%d level=%d naechste=%d" % [score, p_xp, p_level, level_need()])
	var ups: int = 0
	while p_xp >= level_need():
		p_xp -= level_need()
		p_level += 1
		ups += 1
		# v1.71 (D1): NICHT mehr sofort gutschreiben - als pendent merken,
		# Abholung auf der Startseite (genau einmal, im Profil).
		pending_levelups += 1
		print("[XP][LEVELUP] level=%d pending=1 gold_wartend=+%d gems_wartend=+%d kontostand=unveraendert wert=%d kisten=%.2f" % [
			p_level, Economy.LEVELUP_GOLD, Economy.LEVELUP_GEMS,
			Economy.levelup_wert_gold(), Economy.levelup_kisten()])
	ach_stats["runs"] = int(ach_stats.get("runs", 0)) + 1
	_ach_check("run_ende")
	last_run_levelups = ups
	if ups > 0:
		print("[XP][ENDE] levelups=%d pending=%d p_level=%d p_xp=%d ziel=%d" % [
			ups, pending_levelups, p_level, p_xp, level_need()])
	_save_profile()
	if ui_manager != null and ui_manager.has_method("refresh_levelup_claim"):
		ui_manager.call("refresh_levelup_claim")
	ui_manager.set_start_gold(gold)
	ui_manager.refresh_level_ui()
	# v1.71 (D1): nur das Run-Gold ist schon gebucht; Level-Loehne kommen mit
	# der Abholung (claim_pending_levelups) auf das Konto.
	return g

func claim_pending_levelups() -> Dictionary:
	# v1.71 (D2/D3): Gutschrift ALLER pendent Level-Up-Loehne. Wird beim
	# Oeffnen der Abhol-Animation gerufen (BEVOR sie abspielt) - damit ist die
	# Bezahlung genau einmal, auch wenn die App mitten in der Animation stirbt.
	var vor: int = maxi(0, pending_levelups)
	if vor <= 0:
		return { "ups": 0, "gold": 0, "gems": 0 }
	var gold_aus: int = vor * Economy.LEVELUP_GOLD
	var gems_aus: int = vor * Economy.LEVELUP_GEMS
	gold += gold_aus
	gems += gems_aus
	pending_levelups = 0
	_save_profile()
	print("[LEVELUP][CLAIM] vor=%d nach=0 gutgeschrieben=gold+%d gems+%d stand_gold=%d stand_gems=%d gesichert=true" % [
		vor, gold_aus, gems_aus, gold, gems])
	return { "ups": vor, "gold": gold_aus, "gems": gems_aus }

# ---------------- Kisten ----------------
func _locked_colors() -> Array:
	var out: Array = []
	for i in range(TextureManager.COLOR_NAMES.size()):
		if not unlocked_colors.has(i):
			out.append(i)
	return out

func _locked_rigs() -> Array:
	# Runde 38: noch nicht freigeschaltete Rigs
	var out: Array = []
	for i in range(1, TextureManager.RIG_NAMES.size()):
		if not unlocked_rigs.has(i):
			out.append(i)
	return out

func _locked_hats(filter: Array) -> Array:
	var out: Array = []
	for i in filter:
		if not unlocked_hats.has(i):
			out.append(int(i))
	return out

func _locked_of_rarity(kind: String, rarity: String) -> Array:
	# Runde 42: nur die noch gesperrten Items einer Seltenheitsstufe
	var out: Array = []
	match kind:
		"color":
			for i in range(TextureManager.COLOR_NAMES.size()):
				if not unlocked_colors.has(i):
					var r: String = str(COLOR_RARITY[i]) if i < COLOR_RARITY.size() else "common"
					if r == rarity:
						out.append(i)
		"hat":
			for i in range(TextureManager.HAT_NAMES.size()):
				if not unlocked_hats.has(i):
					var r2: String = str(HAT_RARITY[i]) if i < HAT_RARITY.size() else "common"
					if r2 == rarity:
						out.append(i)
		"rig":
			for i in range(1, TextureManager.RIG_NAMES.size()):
				if not unlocked_rigs.has(i):
					var r3: String = str(RIG_RARITY[i]) if i < RIG_RARITY.size() else "rare"
					if r3 == rarity:
						out.append(i)
	return out

func _any_cosmetic_of_rarity(rarity: String) -> Array:
	# Runde 42: erst die "schoensten" Klassen probieren: Skins, dann Huete, dann Farben
	for kind in ["rig", "hat", "color"]:
		var lst := _locked_of_rarity(kind, rarity)
		if not lst.is_empty():
			return [kind, lst]
	return []

func _locked_maps() -> Array:
	var out: Array = []
	for m in MAPS:
		if int(m.get("price", 0)) > 0 and not unlocked_maps.has(str(m["id"])):
			out.append(str(m["id"]))
	return out

func _chest_pool(tier: Dictionary) -> Array:
	# Nicht mehr moegliche Eintraege (alles besessen) herausfiltern
	var out: Array = []
	for e in tier["pool"]:
		var tag := str(e[0])
		var ok := true
		match tag:
			"color":
				ok = not _locked_colors().is_empty()
			"rig":
				ok = not _locked_rigs().is_empty()
			"hat_low":
				ok = not _locked_hats([2, 5]).is_empty()
			"hat_high":
				ok = not _locked_hats([3, 4]).is_empty()
			"map":
				ok = not _locked_maps().is_empty()
		if ok:
			out.append(e)
	return out

func chest_contents(tier: Dictionary) -> Array:
	# Runde 42: Anzeige zeigt den SELTENHEITS-MIX der Kiste, nicht die rohe Pool-Liste.
	# Das ist aussagekraeftiger und der Shop laesst sich so lesen.
	var out: Array = []
	out.append("+ Verbrauchsgueter & Gold")
	return out

func chest_mix_label(tier: Dictionary) -> String:
	# Runde 42: kurze Mischung fuer die Karten-Ueberschrift
	var mix: Dictionary = tier.get("mix", { "common": 100 })
	var parts: Array = []
	for r in ["common", "rare", "epic"]:
		var pct: int = int(mix.get(r, 0))
		if pct > 0:
			parts.append("%d%% %s" % [pct, str(RARITY_NAMES.get(r, r))])
	return " \u00b7 ".join(parts)

func chest_price(tier_id: String) -> int: return _shopl_p().chest_price(tier_id)

func open_chest(tier_id: String) -> Dictionary:
	var tier: Dictionary = {}
	for c in CHESTS:
		if str(c["id"]) == tier_id:
			tier = c
	if tier.is_empty():
		return { "ok": false }
	var price := int(tier["price"])
	if gold < price:
		return { "ok": false, "reason": "zu wenig Gold" }
	gold -= price
	var res := _roll_chest(tier)
	if bool(res.get("ok", false)):
		res = _apply_chest_bonus(res)
	ach_stats["kisten"] = int(ach_stats.get("kisten", 0)) + 1
	_ach_check("kiste")
	_save_profile()
	ui_manager.animate_gold(gold + price, gold)
	return res

func _apply_chest_bonus(res: Dictionary) -> Dictionary:
	# v1.52: Bonus je Seltenheit auf Gold/Edelsteine, direkt gebucht - die
	# Karte im UI zeigt nur noch an, was schon gutgeschrieben ist.
	var rar: String = str(res.get("rarity", ""))
	if not CHEST_RARITY_BONUS.has(rar):
		res["bonus"] = { "gold": 0, "gems": 0 }
		return res
	var b: Dictionary = CHEST_RARITY_BONUS[rar]
	var g: int = int(b["gold"])
	var m: int = int(b["gems"])
	gold += g
	gems += m
	res["bonus"] = { "gold": g, "gems": m }
	print("[CHEST][BONUS] rarity=%s gold=+%d gems=+%d gold_stand=%d gems_stand=%d" % [
		rar, g, m, gold, gems])
	return res

func _roll_chest(tier: Dictionary) -> Dictionary:
	# Runde 41: eine Kiste liefert MEHRERE Gegenstaende (Anzahl je Raritaet).
	# Vorher war es immer genau einer -> "die 3 teuren geben immer das Gleiche".
	var want_items: int = maxi(1, int(tier.get("items", 1)))
	var got: Array = []
	for _n in range(want_items):
		var one := _roll_one_chest_item(tier)
		if not bool(one.get("ok", false)):
			# nichts mehr zu vergeben -> Rest in Gold
			if got.is_empty():
				return one
			break
		got.append(one)
	if got.is_empty():
		return { "ok": false, "kind": "gold", "label": "Nichts Neues", "icon": "icon_coin" }
	# Haupt-Item = erstes Cosmetic, Rest = Boosts/sonstiges
	var main_item: Dictionary = got[0]
	for g in got:
		if str(g.get("kind", "")) in ["color", "rig", "hat", "map"]:
			main_item = g
			break
	var labels: Array = []
	for g in got:
		labels.append(str(g.get("label", "")))
	main_item["items"] = got
	main_item["label"] = " + ".join(labels)
	return main_item

func _roll_one_chest_item(tier: Dictionary) -> Dictionary:
	var pool := _chest_pool(tier)
	# Runde 42: Seltenheit IMMER ziehen (auch im "alles besessen"-Zweig),
	# damit "rar" ueberall definiert ist.
	var mix0: Dictionary = tier.get("mix", { "common": 100 })
	var rar: String = "common"
	var rsum0: int = 0
	for k0 in mix0.keys():
		rsum0 += int(mix0[k0])
	var rr0 := randi() % maxi(1, rsum0)
	for k0 in mix0.keys():
		rr0 -= int(mix0[k0])
		if rr0 < 0:
			rar = str(k0)
			break
	if pool.is_empty():
		# alles besessen -> Gold zurueck
		var fb := int(tier.get("fallback", 20))
		gold += fb
		return { "ok": true, "kind": "gold", "label": "%d Gold (alles besessen)" % fb, "rarity": rar, "icon": "icon_coin" }
	# Runde 42: "rar" ist oben schon gezogen -> jetzt ein passendes Cosmetic dazu.
	# Faellt kein Cosmetic der Seltenheit uebrig, greift der gewoehnliche Pool.
	# Cosmetics dieser Seltenheit suchen
	# Runde 42: die gezogene Seltenheit gilt fuer JEDES Ergebnis dieser Kiste
	var cands := _any_cosmetic_of_rarity(rar)
	if not cands.is_empty():
		var kind: String = str(cands[0])
		var lst: Array = cands[1]
		var pick_idx: int = int(lst[randi() % lst.size()])
		match kind:
			"color":
				_unlock_color(pick_idx)
				return { "ok": true, "kind": "color", "label": "FARBE " + str(TextureManager.COLOR_NAMES[pick_idx]), "icon": "player_c%d_h0" % pick_idx, "color": pick_idx, "rarity": rar }
			"hat":
				unlock_hat(pick_idx)
				return { "ok": true, "kind": "hat", "label": "HUT " + str(TextureManager.HAT_NAMES[pick_idx]), "icon": "player_c%d_h%d" % [0, pick_idx], "hat": pick_idx, "rarity": rar }
			"rig":
				unlock_rig(pick_idx)
				return { "ok": true, "kind": "rig", "label": "SKIN " + str(TextureManager.RIG_NAMES[pick_idx]), "icon": "player_rig%d" % pick_idx, "rig": pick_idx, "rarity": rar }
	# keine Cosmetics uebrig -> gewoehnlicher Pool (Boosts/Gold)
	var total := 0
	for e in pool:
		total += int(e[1])
	var r := randi() % maxi(1, total)
	var pick := str(pool[0][0])
	for e in pool:
		r -= int(e[1])
		if r < 0:
			pick = str(e[0])
			break
	match pick:
		"gold":
			var fb2 := int(tier["fallback"])
			gold += fb2
			return { "ok": true, "kind": "gold", "label": "%d Gold" % fb2, "icon": "icon_coin", "rarity": rar }
		"gems":
			var gg: int = 3 + (randi() % 6)
			gems += gg
			return { "ok": true, "kind": "gems", "label": "+%d DIAMANTEN" % gg, "rarity": rar, "icon": "icon_coin" }
		"color":
			var lc := _locked_colors()
			var ci := int(lc[randi() % lc.size()])
			_unlock_color(ci)
			return { "ok": true, "kind": "color", "label": "FARBE " + str(TextureManager.COLOR_NAMES[ci]), "icon": "player_c%d_h0" % ci, "color": ci }
		"rig":
			var lrg := _locked_rigs()
			if lrg.is_empty():
				return { "ok": false, "kind": "rig", "label": "SKIN", "icon": "player_rig1" }
			var rgi := int(lrg[randi() % lrg.size()])
			unlock_rig(rgi)
			return { "ok": true, "kind": "rig", "label": "SKIN " + str(TextureManager.RIG_NAMES[rgi]), "icon": "player_rig%d" % rgi, "rig": rgi }
		"hat_low":
			var lh := _locked_hats([2, 5])
			var hi := int(lh[randi() % lh.size()])
			unlock_hat(hi)
			return { "ok": true, "kind": "hat", "label": "HUT " + str(TextureManager.HAT_NAMES[hi]), "icon": "player_c0_h%d" % hi, "hat": hi }
		"hat_high":
			var lh2 := _locked_hats([3, 4])
			var hi2 := int(lh2[randi() % lh2.size()])
			unlock_hat(hi2)
			return { "ok": true, "kind": "hat", "label": "HUT " + str(TextureManager.HAT_NAMES[hi2]), "icon": "player_c0_h%d" % hi2, "hat": hi2 }
		"map":
			var lm := _locked_maps()
			var mid := str(lm[randi() % lm.size()])
			_unlock_map(mid)
			return { "ok": true, "kind": "map", "label": "KARTE " + str(map_data(mid)["name"]), "icon": str(map_data(mid)["icon"]), "map": mid }
	return { "ok": true, "kind": "gold", "label": "%d Gold" % int(tier["fallback"]), "rarity": rar, "icon": "icon_coin" }

func unlock_hat(i: int) -> void: _prof_p().unlock_hat(i)
