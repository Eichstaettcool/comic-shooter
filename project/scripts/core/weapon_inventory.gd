class_name WeaponInventory
extends RefCounted
# v1.88 (SPEC A3): Waffen-Inventar aus player_controller.gd herausgeschnitten —
# Muster wie RoundsShop/WeaponsModule: Modul traegt die Logik, der Spieler bleibt
# duenner Wrapper (game_manager und Diags rufen weiterhin pc.add_weapon(...) u.a.).
# host = PlayerController (owned_weapons, weapon_rarity, current_weapon, ammo,
# reloading, reload_timer, weapon_sprite, gm, roll_weapon_rarity, _wd,
# effective_stats, get_weapon_key).

# Reihenfolge MUSS zur enum WeaponType in player_controller.gd:157 passen
# (PISTOL, SHOTGUN, MACHINE, LASER, REVOLVER).
const WT := {
	"weapon_pistol": 0,
	"weapon_shotgun": 1,
	"weapon_machine": 2,
	"weapon_laser": 3,
	"weapon_revolver": 4,
}
const PISTOL_ID := 0
var host: Node = null


func add_weapon(weapon_name: String) -> bool:
	# Runde 15: Waffe nur INS INVENTAR, kein Zwangswechsel.
	if host.owned_weapons.has(weapon_name):
		return false
	host.owned_weapons.append(weapon_name)
	# Runde 136 (J1): Seltenheitsstufe beim AUFNEHMEN rollen
	if not host.weapon_rarity.has(weapon_name):
		host.weapon_rarity[weapon_name] = host.roll_weapon_rarity()
	if WT.has(weapon_name):
		var st: Dictionary = host.effective_stats(int(WT[weapon_name]))
		print("[WPN][DROP] waffe=%s seltenheit=%s schaden=%d tempo=%.2f mag=%d" % [
			str(st["waffe"]), str(st["stufe"]), int(st["schaden"]), float(st["tempo"]), int(st["mag"])])
		if host.gm != null and host.gm.has_method("on_weapon_pickup"):
			host.gm.call("on_weapon_pickup", weapon_name, str(st["stufe"]), st)
	if int(host.current_weapon) == PISTOL_ID and weapon_name != "weapon_pistol":
		switch_weapon(weapon_name)
	return true


func weapon_count() -> int:
	return host.owned_weapons.size()


func switch_to_index(i: int) -> void:
	if i >= 0 and i < host.owned_weapons.size():
		switch_weapon(str(host.owned_weapons[i]))


func switch_weapon(weapon_name: String) -> void:
	if not WT.has(weapon_name):
		return
	if not host.owned_weapons.has(weapon_name):
		host.owned_weapons.append(weapon_name)
	host.current_weapon = int(WT[weapon_name])
	# Runde 136 (J1): auch die Startpistole bekommt eine Stufe
	if not host.weapon_rarity.has(weapon_name):
		host.weapon_rarity[weapon_name] = host.roll_weapon_rarity()
	# Runde 49: Beim Waffenwechsel ist das Magazin voll
	var weapon: Dictionary = host._wd()
	host.ammo = int(weapon.get("mag", 0))
	if host.ammo == 0:
		host.ammo = -1
	host.reloading = false
	host.reload_timer = 0.0
	update_visual()


func update_visual() -> void:
	if host.weapon_sprite == null:
		return
	host.weapon_sprite.texture = TextureManager.get_texture(host.get_weapon_key())


func get_owned_weapons() -> Array:
	return host.owned_weapons
