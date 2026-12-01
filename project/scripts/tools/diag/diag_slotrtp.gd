extends Node
# slotrtp — RTP und Trefferquote der Glueckswalze nachmessen (headless, ~2 s).
#
# Aufruf:  COMIC_LANTEST=slotrtp ./Godot.exe --headless --path project
# Erwartet: [SLOTRTP] spins=200000 einsatz=100 rtp=..% treffer=..% jackpots=..
#
# Beweist die Zahl, die im README steht. Reine Mathematik, keine UI:
# SlotMachine.simulate() wuerfelt mit festem Seed (20261101) -> reproduzierbar.

const SlotMachine = preload("res://scripts/slot_machine.gd")


func start(g: Node) -> void:
	var spins: int = 200000
	var bet: int = 100
	if OS.get_environment("COMIC_SLOTRTP_SPINS") != "":
		spins = int(OS.get_environment("COMIC_SLOTRTP_SPINS"))
	var r: Dictionary = SlotMachine.simulate(spins, bet)
	print("[SLOTRTP] spins=%d einsatz=%d rtp=%.2f%% treffer=%.2f%% jackpots=%d gewonnen=%d gesetzt=%d" % [
		int(r["spins"]), bet, float(r["rtp"]), float(r["hitrate"]),
		int(r["jackpots"]), int(r["won"]), int(r["wagered"])])
	get_tree().quit()