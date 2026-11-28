class_name DeathOverlay
extends RefCounted

# Runde 138: aus ui_manager.gd ausgelagert.
# Zustand bleibt in der Fassade - jeder Zugriff laeuft ueber `host`.
var host: Node = null


func _create_death_screen():
	host.death_screen = Control.new()
	host.death_screen.name = "DeathScreen"
	host.death_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.death_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(host.death_screen)

	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.25, 0.08, 0.08)
	host.death_screen.add_child(bg)

	var box = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 24)
	host.death_screen.add_child(box)

	var title = Label.new()
	title.text = "GAME OVER"
	title.label_settings = host._make_label_settings(100, Color(0.95, 0.25, 0.2), 14)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var score_lbl = Label.new()
	score_lbl.name = "ScoreLabel"
	score_lbl.text = "Score: 0"
	score_lbl.label_settings = host._make_label_settings(56, Color(1, 1, 1), 10)
	score_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(score_lbl)

	var best_lbl = Label.new()
	best_lbl.name = "BestScoreLabel"
	best_lbl.text = "Best: 0"
	best_lbl.label_settings = host._make_label_settings(40, Color(1.0, 0.85, 0.3), 8)
	best_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(best_lbl)

	var buttons = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 40)
	box.add_child(buttons)

	var restart_btn = host._make_styled_button("NOCHMAL SPIELEN", Color(0.2, 0.7, 0.3), 34)
	restart_btn.custom_minimum_size = Vector2(420, 80)
	restart_btn.pressed.connect(host._on_restart_pressed)
	buttons.add_child(restart_btn)

	var menu_btn = host._make_styled_button("HAUPTMENUE", Color(0.25, 0.5, 0.9), 34)
	menu_btn.custom_minimum_size = Vector2(380, 80)
	menu_btn.pressed.connect(host._on_menu_pressed)
	buttons.add_child(menu_btn)

	var exit_btn = host._make_styled_button("BEENDEN", Color(0.45, 0.45, 0.5), 34)
	exit_btn.custom_minimum_size = Vector2(320, 80)
	exit_btn.pressed.connect(host._on_exit_pressed)
	buttons.add_child(exit_btn)

	host.death_screen.hide()


func show_death_screen(current_score: int, best_score: int, gold_gain: int = 0, gold_total: int = 0) -> void:
	# Runde 49: Die Action-Musik endet mit dem Tod - zurueck auf
	# den ruhigen Loop, bis wieder ein Run startet.
	SoundManager.play_music("menu")
	if host.death_screen:
		host.death_screen.show()
	if host.hud:
		host.hud.hide()
	if host.start_screen:
		host.start_screen.hide()
	
	var score_label = host.death_screen.find_child("ScoreLabel", true, false)
	var best_label = host.death_screen.find_child("BestScoreLabel", true, false)
	# v1.62 (C7/B5): Level-Ups des Runs mit anzeigen
	var ups: int = 0
	var plvl: int = 1
	if host.game_manager != null:
		ups = int(host.game_manager.get("last_run_levelups"))
		plvl = int(host.game_manager.get("p_level"))
	if score_label:
		if gold_gain > 0:
			# v1.71 (D1): gold_gain enthaelt NUR das Run-Gold; Level-Loehne
			# stehen als pendent und werden mit der Abhol-Animation gebucht.
			var run_gold: int = gold_gain
			var anzeige: String = "+%s GOLD" % Economy.fmt(run_gold)
			if ups > 0:
				anzeige += "  ·  +%d LEVEL ABHOLEN" % ups
			score_label.text = "SCORE  %d\n%s   ·   KONTO  %s" % [
				current_score, anzeige, Economy.fmt(gold_total)]
			print("[GOLD][ANZEIGE] text=\"%s\" sichtbar=%s level=%d konto=%s" % [
				anzeige, str(score_label.is_visible_in_tree()), plvl, Economy.fmt(gold_total)])
		else:
			score_label.text = "SCORE  %d" % current_score
	if best_label:
		best_label.text = "Best: %d" % best_score


# ============ v1.88 (A4): aus ui_manager.gd ausgelagert (Schicht DEATH) ===========
func _on_restart_pressed() -> void:
	if host.game_manager:
		host.game_manager.restart_game(true)

func _on_menu_pressed() -> void:
	if host.game_manager:
		host.game_manager.restart_game(false)

func _on_exit_pressed() -> void:
	if host.game_manager:
		host.game_manager.exit_game()

func hide_death_screen() -> void:
	# v1.88 (P1): Nach "NEUE RUNDE" muss der Todesbildschirm weg.
	if host.death_screen != null and is_instance_valid(host.death_screen):
		host.death_screen.hide()
		print("[UI][TOD] bildschirm=aus")
	if host.hud != null and is_instance_valid(host.hud):
		host.hud.show()
