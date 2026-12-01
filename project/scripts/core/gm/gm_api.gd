extends Node2D


# gm_api.gd — v1.88 (A3): Signatur-Liste des Spiel-Controllers, Wurzel der Kette.
#
# Diese Datei enthaelt NUR Ein-Zeilen-Stubs. Sie existiert, weil eine Basis-
# Datei in Godot keine Funktion aufrufen darf, die erst in einer abgeleiteten
# Datei steht (Parse Error: 'Could not resolve class'). Mit den Stubs kennt der
# Compiler jede Signatur, und die echten Koenper weiter unten in der Kette
# ueberschreiben sie — GDScript-Methoden sind virtuell.
#
# Zwei Variablen-Initialisierer rufen Funktionen (var MAPS = _maps_aktiv(),
# var DIFFICULTY = _build_difficulty()) — eine Datei sieht aber nur ihre Basen,
# darum liegt diese Signaturliste VOR gm_state.gd, nicht danach.
#
# NEUE FUNKTION: Signatur hier nur noetig, wenn sie aus einer Basis-Datei
# (gm_state oder einer frueheren Slice) gerufen wird. Werkzeug:
#   python tools/split_gd.py stubs project/scripts/game_manager.gd

func _load_role() -> void: pass
func set_role(bildschirm: bool) -> void: pass
func _mp_starten(als_server: bool, port: int) -> int: return FAILED
func _on_mp_shop_geaendert(slot: int, daten: Dictionary) -> void: pass
func _on_mp_snapshot(snap: Dictionary) -> void: pass
func _kern_neustart(grund: String) -> void: pass
func _handy_hud_bauen() -> void: pass
func _handy_hud_aktualisieren() -> void: pass
func _on_handy_neustart() -> void: pass
func _slot_waffe_text(slot: int) -> String: return ""
func _start_couch_client() -> void: pass
func _on_mp_spieler_verbunden(slot: int, name: String) -> void: pass
func _on_mp_profil(slot: int, prof: Dictionary) -> void: pass
func _on_mp_ereignis(art: int, daten: Dictionary) -> void: pass
func _open_chest_bei(pos: Vector2, slot: int) -> void: pass
func _kamera_ziel() -> Vector2: return Vector2.ZERO
func _mp_sync() -> void: pass
func _alive_real_monsters() -> int: return 0
func _wave_spawn_pos(center: Vector2, far: bool = false) -> Vector2: return Vector2.ZERO
func _start_wave() -> void: pass
func diff_data() -> Dictionary: return {}
func set_difficulty(d: int) -> void: pass
func set_aim_assist(a: int) -> void: pass
func request_chest_open(pos: Vector2) -> void: pass
func _on_chest_open_request(pos: Vector2) -> void: pass
func _on_net_wave_state(w: int, shop: bool, t: float, remaining: int, c_v: int, mode: int) -> void: pass
func refresh_utility_hud() -> void: pass
func toggle_pause() -> void: pass
func restart_run() -> void: pass
func _clear_run() -> void: pass
func quit_to_menu() -> void: pass
func can_shoot_now() -> bool: return false
func _open_shop() -> void: pass
func _send_shop_offers() -> void: pass
func _next_wave(force: bool = false) -> void: pass
func _all_players_ready() -> bool: return false
func _orte_abraeumen() -> void: pass
func _volt_felder_aufbauen() -> void: pass
func _volt_felder_abraeumen() -> void: pass
func volt_generator_treffer(body: Node) -> void: pass
func volt_monster_ladung() -> float: return 0.0
func apply_boss_biome_stats(b: Node) -> void: pass
func _orte_aufbauen() -> void: pass
func ort_gesperrt(welt_pos: Vector2) -> bool: return false
func spieler_aus_ort_setzen() -> void: pass
func spawn_grenade(von: Vector2, nach: Vector2) -> void: pass
func spawn_schusslinie(von: Vector2, nach: Vector2, schaden: int, tempo: float, ladezeit: float) -> void: pass
func spawn_ortseffekt(pos: Vector2, modus: String, radius: float, schaden: int, zuend: float) -> void: pass
func mobile_offers(ort_id: String = "") -> Array: return []
func _mobile_shop_p(): pass
func open_mobile_shop(ort_id: String = "") -> void: pass
func close_mobile_shop() -> void: pass
func buy_mobile(id: String) -> Dictionary: return {}
func buy_shop_item(id: String) -> void: pass
func _apply_shop_purchase(id: String, slot: int) -> Dictionary: return {}
func mp_phase() -> String: return ""
func mp_leben() -> int: return 0
func mp_aktiv() -> bool: return false
func _kern_aktiv() -> bool: return false
func _kern_lobby_neu() -> void: pass
func endlos_muenz(punkte: int) -> int: return 0
func _muenz_bilanz() -> void: pass
func _billigster_mobilpreis() -> int: return 0
func _mp_slots() -> Array: return []
func _mp_sitze_am_tisch() -> Array: return []
func _on_mp_spieler_getrennt(slot: int, grund: int) -> void: pass
func mp_mein_slot() -> int: return 0
func mp_slot_im_shop(slot: int) -> bool: return false
func mp_shop_daten(slot: int) -> Dictionary: return {}
func _mp_sitz_waffe_id(slot: int) -> String: return ""
func mp_kauf(slot: int, item: String) -> Dictionary: return {}
func mp_weiter(slot: int) -> void: pass
func mp_shop_empfangen(slot: int, d: Dictionary) -> void: pass
func _handy_shop_p(): pass
func _on_handy_kauf(id: String) -> void: pass
func _on_handy_weiter() -> void: pass
func shop_item_label(id: String) -> String: return ""
func shop_icon_key(id: String) -> String: return ""
func _mp_runden_karten(r: int) -> Array: return []
func _mp_runden_preis(id: String, rabatt: bool) -> int: return 0
func _mp_runden_art(id: String) -> String: return ""
func _mp_shop_daten_runden(slot: int) -> Dictionary: return {}
func mp_shop_phase_starten() -> void: pass
func _mp_runden_kauf(slot: int, item: String) -> Dictionary: return {}
func _rounds_shop(): pass
func _tick_shop_offen(delta: float) -> void: pass
func _player_for_slot(slot: int) -> Node: return null
func _apply_purchase(id: String, p: Node, fuer_slot: int = -1) -> void: pass
func set_game_mode(m: int) -> void: pass
func cycle_game_mode() -> void: pass
func mode_name(m: int = -1) -> String: return ""
func set_round_difficulty(d: String) -> void: pass
func _rm(): pass
func start_round() -> void: pass
func next_round() -> void: pass
func rounds_round_no() -> int: return 0
func rounds_lives() -> int: return 0
func open_rounds_shop() -> void: pass
func set_rounds_shop_open(open: bool) -> void: pass
func _send_round_shop_state() -> void: pass
func _send_lobby_settings() -> void: pass
func _on_lobby_settings(mode: int, diff: int, rdiff: String, season: String, map_id: String) -> void: pass
func lobby_settings_text() -> String: return ""
func _on_net_pause(an: bool) -> void: pass
func _on_round_shop_open(offen: bool) -> void: pass
func _on_round_shop_state(sk: PackedStringArray, sv: PackedInt32Array, herzen: int, leben: int, schild: int, muenzen: int) -> void: pass
func _on_round_buy_request(peer_id: int, kind: String, id: String, rar: String, rabatt: bool) -> void: pass
func buy_revive_available() -> bool: return false
func _maps_aktiv() -> Array: return []
func rarity_color(r: String) -> Color: return Color()
func get_chests_since_rare() -> int: return 0
func map_data(mid: String = "") -> Dictionary: return {}
func is_map_unlocked(mid: String) -> bool: return false
func set_active_map(mid: String) -> void: pass
func buy_map(mid: String) -> bool: return false
func _unlock_map(mid: String) -> bool: return false
func _unlock_color(i: int) -> bool: return false
func is_color_unlocked(i: int) -> bool: return false
func gold_diff_name() -> String: return ""
func level_need(n: int = 0) -> int: return 0
func award_run_gold() -> int: return 0
func claim_pending_levelups() -> Dictionary: return {}
func _locked_colors() -> Array: return []
func _locked_rigs() -> Array: return []
func _locked_hats(filter: Array) -> Array: return []
func _locked_of_rarity(kind: String, rarity: String) -> Array: return []
func _any_cosmetic_of_rarity(rarity: String) -> Array: return []
func _locked_maps() -> Array: return []
func _chest_pool(tier: Dictionary) -> Array: return []
func chest_contents(tier: Dictionary) -> Array: return []
func chest_mix_label(tier: Dictionary) -> String: return ""
func chest_price(tier_id: String) -> int: return 0
func open_chest(tier_id: String) -> Dictionary: return {}
func _apply_chest_bonus(res: Dictionary) -> Dictionary: return {}
func _roll_chest(tier: Dictionary) -> Dictionary: return {}
func _roll_one_chest_item(tier: Dictionary) -> Dictionary: return {}
func unlock_hat(i: int) -> void: pass
func seasons_enabled(planet: String = "") -> bool: return false
func season_ids() -> Array: return []
func season_data(sid: String = "") -> Dictionary: return {}
func season_name(sid: String) -> String: return ""
func planet_season(planet: String) -> String: return ""
func volt_seasons() -> Array: return []
func season_biome(planet: String, sid: String) -> String: return ""
func mars_states() -> Array: return []
func season_display_name(planet: String, sid: String) -> String: return ""
func is_season_unlocked(planet: String, sid: String) -> bool: return false
func set_active_season(planet: String, sid: String) -> void: pass
func season_gate_need(planet: String, sid: String) -> int: return 0
func season_price(sid: String) -> int: return 0
func season_price_for(planet: String, sid: String) -> int: return 0
func season_price_log() -> void: pass
func season_migrate() -> void: pass
func buy_season(planet: String, sid: String) -> bool: return false
func _num_dots_local(v: int) -> String: return ""
func season_mode_of(planet: String) -> String: return ""
func set_season_mode(planet: String, mode: String) -> void: pass
func season_pool(planet: String) -> Array: return []
func season_entries(planet: String) -> Array: return []
func season_progress_text(planet: String) -> String: return ""
func _check_season_gates() -> void: pass
func _season_label(sid: String) -> String: return ""
func _update_season_hud() -> void: pass
func _check_season() -> void: pass
func get_loot_mult() -> float: return 0.0
func season_summary() -> String: return ""
func get_monster_speed_mult() -> float: return 0.0
func get_monster_damage_mult() -> float: return 0.0
func get_ground_slow() -> float: return 0.0
func get_drift() -> float: return 0.0
func get_vegetation() -> float: return 0.0
func _check_map_gates() -> void: pass
func _switch_need() -> int: return 0
func _switch_hint_text() -> String: return ""
func gate_progress_text() -> String: return ""
func _load_profile() -> void: pass
func is_protected(slot: int) -> bool: return false
func _should_pause_for_cards() -> bool: return false
func _on_busy_received(slot: int, busy: bool) -> void: pass
func slot_odds() -> Array: return []
func slot_hit_rate() -> float: return 0.0
func slot_spin(bet: int) -> Dictionary: return {}
func _save_profile() -> void: pass
func _chal_p() -> Challenges: return null
func chal_defs() -> Array: return []
func chal_ensure() -> void: pass
func chal_state(id: String) -> String: return ""
func chal_progress(id: String) -> int: return 0
func chal_set_state(id: String, state: String) -> void: pass
func chal_set_progress(id: String, n: int) -> void: pass
func chal_claim(id: String) -> Dictionary: return {}
func chal_counts() -> Dictionary: return {}
func chal_reset() -> void: pass
func chal_anim_seen(id: String) -> bool: return false
func chal_mark_anim(id: String) -> void: pass
func chal_reset_anim(id: String) -> void: pass
func chal_start(id: String, stufe: String) -> void: pass
func chal_stop() -> void: pass
func chal_run_finished(gewonnen: bool, gems: int, fortschritt: int, runden_max: int, grund: String, id: String, stufe: String) -> void: pass
func _chal_save_progress(fortschritt: int, gewonnen: bool, gems: int) -> void: pass
func chal_current() -> Dictionary: return {}
func chal_regel(sperre: String) -> bool: return false
func chal_damage_taken(amount: int) -> void: pass
func set_muted(m: bool) -> void: pass
func set_player_name(n: String) -> void: pass
func set_profile_color(i: int) -> void: pass
func unlock_rig(i: int) -> void: pass
func set_profile_rig(i: int) -> void: pass
func set_profile_hat(i: int) -> void: pass
func _apply_profile() -> void: pass
func skin_preview_texture(skin_idx: int, color_idx: int = -1) -> Texture2D: return null
func notify_profile_changed() -> void: pass
func _try_unlock_hat() -> void: pass
func _input(event: InputEvent) -> void: pass
func boss_heilung_durch_generator() -> void: pass
func debug_toggle() -> void: pass
func debug_unlock_all() -> void: pass
func _lan_diag_hook() -> void: pass
func _boot_show() -> void: pass
func _boot_hide() -> void: pass
func _boot_set(frac: float, txt: String) -> void: pass
func _boot_all() -> Dictionary: return {}
func _ready(): pass
func _kamera_aspect_pflegen() -> void: pass
func _process(delta: float) -> void: pass
func is_corrupted(p: Vector2) -> bool: return false
func _load_scenes() -> void: pass
func _setup_initial_state(): pass
func start_game_deferred() -> void: pass
func start_game(duo: bool = false, lan: bool = false): pass
func _spawn_slot_player(slot: int, is_remote_driven: bool, is_remote_ctrl: bool) -> Node: return null
func _on_slot_health(new_health: int, slot: int) -> void: pass
func _place_chests(): pass
func _on_run_chest_opened() -> void: pass
func _on_p1_health(new_health: int): pass
func _on_p2_health(new_health: int): pass
func get_nearest_target(from: Vector2) -> Node2D: return null
func player_nodes() -> Array: return []
func local_player() -> Node: return null
func player_for_slot(s: int) -> Node: return null
func player_centroid() -> Vector2: return Vector2.ZERO
func _slot_texture_profile(slot: int) -> Dictionary: return {}
func _on_lan_run_start() -> void: pass
func start_lan_host(wanted_players: int = 2) -> void: pass
func start_lan_join(ip: String, port: int = 0) -> void: pass
func leave_lobby() -> void: pass
func _build_slot_profiles() -> void: pass
func _on_lobby_changed() -> void: pass
func _on_peer_left(_id: int) -> void: pass
func _apply_slot_profiles() -> void: pass
func start_lobby_from_menu(wanted_players: int) -> void: pass
func start_lan_run_as_host() -> void: pass
func _on_net_connected() -> void: pass
func _on_peer_joined_coop(peer_id: int) -> void: pass
func _on_coop_profile(peer_id: int, peer_name: String, color: int, hat: int, rig: int = 0) -> void: pass
func _send_coop_init() -> void: pass
func _on_net_hit_request(monster_id: int, damage: int) -> void: pass
func _on_coop_init(net_seed: int, chests: PackedFloat32Array, zone_data: PackedFloat32Array, biome: String, map_id: String = "", mode: int = 0, diff: int = 1, rdiff: String = "normal", season: String = "") -> void: pass
func _try_start_coop_client() -> void: pass
func _start_coop_client() -> void: pass
func _send_round_state() -> void: pass
func _on_round_synced(runde: int, am_leben: int, gesamt: int, getoetet: int, phase: String, muenzen: int) -> void: pass
func _coop_host_tick(delta: float) -> void: pass
func _send_players_snapshot() -> void: pass
func _refresh_partner_hud() -> void: pass
func _on_players_synced(data: PackedFloat32Array, weapons: PackedStringArray) -> void: pass
func _make_light_ghost(mtype: int) -> StaticBody2D: return null
func _send_mob_snapshot() -> void: pass
func _send_item_snapshot() -> void: pass
func _on_remote_input(peer_id: int, dx: float, dy: float, shoot: bool, angle: float) -> void: pass
func notify_shot(p: Node2D, angle_rad: float) -> void: pass
func _slot_of_player(p: Node) -> int: return 0
func _coop_client_tick(delta: float) -> void: pass
func _on_revive_hold(held: bool) -> void: pass
func _on_revive_request(slot: int, active: bool) -> void: pass
func _on_downed_state(slot: int, is_downed: bool, hp: int, progress: float) -> void: pass
func _on_mobs_synced(data: PackedByteArray) -> void: pass
func _mob_lerp_to(target_ms: float) -> void: pass
func _on_items_synced(data: PackedFloat32Array, types: PackedStringArray, rarities: PackedStringArray) -> void: pass
func _on_world_synced(score_v: int, combo_v: int, wbiome: String, frz: float, rap: float, gold: float, bhp: int, bmx: int) -> void: pass
func _on_shot_synced(x: float, y: float, angle_deg: float, slot: int = -1) -> void: pass
func _on_enemy_shot(x: float, y: float, angle: float, speed: float) -> void: pass
func _spawn_cosmetic_projectile(pos: Vector2, angle: float) -> void: pass
func _on_coop_game_over() -> void: pass
func _ensure_partner_node() -> void: pass
func _on_partner_state(x: float, y: float, hp: int, mx: int, weapon_name: String, angle_deg: float, shield: int) -> void: pass
func _on_partner_gone() -> void: pass
func clear_partner() -> void: pass
func _on_player_died(): pass
func _float_item_label(pos: Vector2, item_type: String, rarity: String) -> void: pass
func _on_chest_item_spawned(item_type: String, position: Vector2, rarity: String = "common"): pass
func _on_item_picked_up(item_type: String, who: Node2D, rarity: String = "common"): pass
func wave_balance() -> Dictionary: return {}
func xp_multiplier() -> float: return 0.0
func shop_price_mult() -> float: return 0.0
func shop_price(base: int) -> int: return 0
func _build_shop_offers() -> Array: return []
func _spawn_force_field() -> void: pass
func _tick_force_fields(delta: float) -> void: pass
func _spawn_wave_monsters() -> void: pass
func _level_ups_gained() -> int: return 0
func _spawn_reinforcement() -> void: pass
func _map_type_weights() -> Dictionary: return {}
func _wave_monster_count() -> int: return 0
func _send_shop_state() -> void: pass
func _on_net_shop_offers(ids: PackedStringArray, prices: PackedInt32Array, bought: PackedByteArray, buys_left: int, buys_max: int) -> void: pass
func _on_net_shop_state(coins_by_slot: PackedInt32Array, ready_flags: PackedByteArray, level_v: int, xp_v: int, xp_need: int, level_need: int) -> void: pass
func _on_net_shop_buy(item_id: String) -> void: pass
func _on_net_shop_ready() -> void: pass
func _tick_downed(delta: float) -> void: pass
func _alive_slots() -> Array: return []
func _make_spectator(sl: int) -> void: pass
func _on_net_spectator(slot: int) -> void: pass
func _update_downed_ring(slot: int, dp: Node2D) -> void: pass
func _revive_player(slot: int) -> void: pass
func _game_over_multiplayer() -> void: pass
func send_ping() -> void: pass
func _on_net_ping(x: float, y: float) -> void: pass
func _show_ping_marker(x: float, y: float) -> void: pass
func _on_server_disconnected() -> void: pass
func abort_run_to_start() -> void: pass
func _clear_all_monsters() -> void: pass
func _recount_wave() -> void: pass
func _update_target_arrow() -> void: pass
func spawn_monster_at(position: Vector2, mtype: int = -1, as_mini: bool = false): pass
func _boss_phase_tick() -> void: pass
func _on_boss_hp(cur: int, mx: int): pass
func spawn_projectile(position: Vector2, dir: Vector2, dmg: int, spd: float, chain: int = 0) -> void: pass
func spawn_banana(position: Vector2, dir: Vector2, dmg: int, spd: float) -> void: pass
func spawn_splitter_children(position: Vector2) -> void: pass
func _xp_factor() -> float: return 0.0
func _mini_boss_type() -> int: return 0
func _biome_boss_type() -> int: return 0
func _biome_boss_name() -> String: return ""
func _spawn_boss() -> void: pass
func _mini_boss_display_name(t: int) -> String: return ""
func name_miniboss(monster: Node) -> void: pass
func spawn_run_chest_at(pos: Vector2, rarity: String = "rare") -> void: pass
func on_miniboss_killed(dt: float, pos: Vector2 = Vector2.ZERO) -> void: pass
func save_lang() -> void: pass
func on_weapon_pickup(key: String, rar: String, st: Dictionary) -> void: pass
func _pick_random_monster_type() -> int: return 0
func _ldiag(tag: String, msg: String) -> void: pass
func _ldiag_th(tag: String, iv: float, msg: String) -> bool: return false
func _sdiag(tag: String, msg: String) -> void: pass
func _shop_offer_ids() -> Array: return []
func _bdiag(tag: String, msg: String) -> void: pass
func _upgrade_options() -> Array: return []
func _open_upgrade_ui() -> void: pass
func _on_upgrade_earned() -> void: pass
func _on_upgrade_toast_tapped() -> void: pass
func _on_upgrade_chosen(id: String) -> void: pass
func _apply_upgrade_local(id: String) -> void: pass
func _on_net_upgrade_applied(slot: int, id: String) -> void: pass
func _on_net_upgrade_options(opts: Array) -> void: pass
func _on_monster_killed(points: int, owner_slot: int = 0, monster_pos: Vector2 = Vector2.ZERO): pass
func _biome_progressive() -> bool: return false
func _biome_plan_text() -> String: return ""
func _int_list(a: Array) -> Array: return []
func _round_no_now() -> int: return 0
func _log_biome_state(tag: String) -> void: pass
func _check_biome() -> void: pass
func _biome_transition(want: String, runde: int) -> void: pass
func _biome_flash_in() -> void: pass
func _biome_flash_out(sofort: bool) -> void: pass
func _free_flash() -> void: pass
func set_biome_flash(on: bool) -> void: pass
func _biome_name(id: String) -> String: return ""
func _biome_color(id: String) -> Color: return Color()
func get_biome() -> String: return ""
func get_biome_tint() -> Color: return Color()
func is_frozen() -> bool: return false
func spawn_boss_minions(pos: Vector2) -> void: pass
func apply_player_slow_to(who: Node, dur: float) -> void: pass
func get_map_bounds() -> Rect2: return Rect2()
func _apply_quality() -> void: pass
func cycle_quality() -> void: pass
func set_quality(i: int) -> void: pass
func get_quality() -> int: return 0
func toggle_fps() -> void: pass
func _trigger_random_event() -> void: pass
func _karten_typ(rolle: String = "") -> int: return 0
func _spawn_random_loot(pos: Vector2) -> void: pass
func fx_variante() -> String: return ""
func set_fx_variante(v: String) -> void: pass
func _setup_post_process() -> void: pass
func _on_monster_damage_player(damage: int): pass
func _bal_treffer(n: int) -> void: pass
func _bal_dmg(n: int) -> void: pass
func spieler_dps_gemessen(fenster: float = -1.0) -> float: return 0.0
func dps_fenster_reset() -> void: pass
func monster_abstossen(von: Vector2, radius: float = 110.0, dist: float = 46.0) -> int: return 0
func schutz_ms() -> int: return 0
func ach_wert(id: String) -> int: return 0
func _ach_check(quelle: String) -> void: pass
func bal_reset_zaehler() -> void: pass
func restart_game(direct_start: bool = false): pass
func exit_game(): pass
func get_player_position() -> Vector2: return Vector2.ZERO
func _load_high_score(): pass
func _save_high_score(): pass
func _cosmetic_catalog() -> Array: return []
func _owned_map() -> Dictionary: return {}
func exchange_gold_for_gems(pkg_index: int) -> bool: return false
func buy_chest(chest_id: String) -> Dictionary: return {}
func set_music_setting(on: bool) -> void: pass
func set_sfx_setting(on: bool) -> void: pass
func _on_net_upgrade_choice(slot: int, id: String) -> void: pass
func _on_net_game_over_data(score_v: int, best_v: int, gold_gain: int, gold_total: int) -> void: pass
func _on_net_downed_state(slot: int, is_downed: bool, hp: int, progress: float) -> void: pass
func _prof_p() -> ProfileModule: return null
func _seas_p() -> SeasonsModule: return null
func _upg_p() -> UpgradesModule: return null
func _waves_p() -> WavesModule: return null
func _boss_p() -> BossesModule: return null
func _spawn_p() -> SpawnApi: return null
func _shopl_p() -> ShopLogic: return null
