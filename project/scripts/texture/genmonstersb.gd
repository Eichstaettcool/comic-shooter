class_name GenMonstersB
extends TexDraw
# v1.88 (SPEC A3): 20 statische Erzeuger aus gen_monsters.gd uebernommen
# (Zeilenidentisch; quertreffende Helfer werden klassenqualifiziert aufgerufen).

static func _make_mars_guard() -> ImageTexture:
	var img = _new_img(64, 64)
	var rock := Color(0.58, 0.30, 0.24)
	var plate := Color(0.78, 0.76, 0.72)
	var eye := Color(1.0, 0.55, 0.20)
	_ellipse(img, 32, 57, 20, 5, SHADOW, true)
	_outlined_ellipse(img, 22, 50, 8, 8, rock, 2)
	_outlined_ellipse(img, 42, 50, 8, 8, rock, 2)
	_outlined_ellipse(img, 32, 34, 17, 17, rock, 3)
	_outlined_ellipse(img, 41, 33, 11, 15, plate, 3)
	_rect(img, 37, 22, 8, 20, OUTLINE)
	_outlined_disc(img, 26, 17, 9, rock, 3)
	_outlined_disc(img, 25, 16, 3, eye, 1)
	return ImageTexture.create_from_image(img)



static func _make_robo_ape() -> ImageTexture:
	# Runde 18: echter Gorilla-Umriss (breite Schultern, lange Arme im
	# Knoechelgang, Schnauze, Ohren) + Robo-Teile + Banane in der Hand
	var img = _new_img(80, 80)
	var fur := Color(0.40, 0.32, 0.28)
	var fur_d := Color(0.26, 0.20, 0.18)
	var metal := Color(0.72, 0.76, 0.82)
	var face := Color(0.80, 0.68, 0.56)
	var eye := Color(0.95, 0.35, 0.30)
	var banana := Color(0.98, 0.85, 0.30)
	_ellipse(img, 40, 75, 22, 5, SHADOW, true)
	# Beine (kurz)
	_outlined_ellipse(img, 29, 65, 7, 8, fur_d, 2)
	_outlined_ellipse(img, 51, 65, 7, 8, fur_d, 2)
	# Rumpf: breite Schultern, schmaler unten
	_outlined_ellipse(img, 40, 46, 18, 16, fur, 3)
	_outlined_ellipse(img, 40, 50, 13, 12, fur_d, 2)
	# Metall-Brustplatte
	_outlined_ellipse(img, 40, 44, 10, 10, metal, 2)
	_disc(img, 40, 44, 3, Color(0.55, 0.95, 1.0))
	# lange Arme bis zum Boden
	_outlined_ellipse(img, 19, 55, 7, 16, fur, 2)
	_outlined_ellipse(img, 61, 55, 7, 16, fur, 2)
	_outlined_disc(img, 17, 71, 7, fur_d, 2)
	_outlined_disc(img, 63, 71, 7, fur_d, 2)
	# Kopf + Schnauze + Ohren
	_outlined_disc(img, 40, 28, 14, fur, 3)
	_outlined_ellipse(img, 40, 33, 9, 6, face, 2)
	_px(img, 37, 30, OUTLINE)
	_px(img, 43, 30, OUTLINE)
	_rect(img, 36, 35, 8, 2, OUTLINE)
	_outlined_disc(img, 25, 25, 4, fur_d, 2)
	_outlined_disc(img, 55, 25, 4, fur_d, 2)
	# Robo-Auge + Antenne
	_outlined_disc(img, 40, 23, 3, eye, 1)
	_rect(img, 39, 12, 2, 5, OUTLINE)
	_disc(img, 40, 11, 3, eye)
	# Banane in der rechten Hand
	_tri(img, Vector2(63, 62), Vector2(77, 70), Vector2(64, 77), banana)
	_tri(img, Vector2(64, 68), Vector2(75, 72), Vector2(65, 78), Color(0.86, 0.72, 0.24))
	return ImageTexture.create_from_image(img)



static func _make_robo_tiger() -> ImageTexture:
	# Runde 49: ROBOTER-KATZE - eine klar erkennbare Katzen-Silhouette:
	# hoher Koerper auf vier Beinen, Brust aufrecht, runder Kopf mit
	# zwei spitzen Ohren, Schnauze, leuchtendes Auge und ein Schweif
	# nach oben. Vorher war es ein flacher, gestreckter Block, der
	# eher wie ein Kabel las.
	var img = _new_img(64, 64)
	var metal := Color(0.82, 0.80, 0.72)
	var metal2 := Color(0.62, 0.60, 0.54)
	var metal3 := Color(0.94, 0.93, 0.88)
	var stripe := Color(0.16, 0.17, 0.22)
	var glow := Color(0.35, 0.95, 1.0)
	_ellipse(img, 30, 55, 17, 4, SHADOW, true)
	# --- Schweif (nach oben gebogen) ---
	_tri(img, Vector2(14, 40), Vector2(4, 22), Vector2(12, 42), OUTLINE)
	_tri(img, Vector2(13, 39), Vector2(7, 26), Vector2(12, 39), metal2)
	_rect(img, 9, 26, 3, 3, glow)
	# --- Hintere Beine ---
	for lx in [20, 34]:
		_rect(img, lx, 38, 6, 16, OUTLINE)
		_rect(img, lx + 1, 39, 4, 14, metal2)
		_rect(img, lx, 51, 7, 3, OUTLINE)
	# --- Vorderbeine (heller, naeher) ---
	for lx in [15, 29]:
		_rect(img, lx, 36, 7, 18, OUTLINE)
		_rect(img, lx + 1, 37, 5, 16, metal)
		_rect(img, lx, 50, 8, 4, OUTLINE)
		_rect(img, lx + 1, 51, 6, 2, metal2)
	# --- Koerper (hoch, Brust aufrecht) ---
	_outlined_ellipse(img, 28, 32, 15, 12, metal, 3)
	# Brustpartie heller
	_ellipse(img, 24, 30, 8, 8, metal3)
	# --- Tigerstreifen ---
	_rect(img, 22, 21, 3, 11, stripe)
	_rect(img, 28, 20, 3, 13, stripe)
	_rect(img, 34, 22, 3, 9, stripe)
	# --- Kopf (rund, gross) ---
	_outlined_disc(img, 48, 24, 12, metal, 3)
	# Backenzeichnung
	_ellipse(img, 45, 27, 7, 5, metal3)
	# --- Ohren (spitz, mit Innen) ---
	_tri(img, Vector2(40, 15), Vector2(42, 3), Vector2(47, 13), OUTLINE)
	_tri(img, Vector2(41, 14), Vector2(43, 6), Vector2(46, 13), metal)
	_tri(img, Vector2(42, 13), Vector2(43, 8), Vector2(45, 12), stripe)
	_tri(img, Vector2(50, 13), Vector2(55, 3), Vector2(57, 15), OUTLINE)
	_tri(img, Vector2(51, 13), Vector2(54, 6), Vector2(56, 14), metal)
	_tri(img, Vector2(52, 12), Vector2(54, 8), Vector2(55, 13), stripe)
	# --- Auge (leuchtend) ---
	_outlined_disc(img, 51, 21, 4, glow, 2)
	_px(img, 50, 20, Color(1, 1, 1, 0.9))
	# --- Schnauze + Nase ---
	_ellipse(img, 55, 27, 5, 4, metal3)
	_px(img, 57, 25, OUTLINE)
	_px(img, 56, 26, OUTLINE)
	# --- Zaehne ---
	_tri(img, Vector2(52, 29), Vector2(54, 33), Vector2(55, 29), Color(0.96, 0.96, 0.90))
	# --- Halsband mit Antenne ---
	_rect(img, 38, 31, 6, 3, OUTLINE)
	_rect(img, 39, 32, 4, 1, glow)
	_rect(img, 41, 26, 2, 6, OUTLINE)
	_disc(img, 42, 25, 2, glow)
	return ImageTexture.create_from_image(img)



static func _make_vine_trap() -> ImageTexture:
	var img = _new_img(64, 64)
	var stem := Color(0.18, 0.46, 0.22)
	var maw := Color(0.62, 0.18, 0.32)
	var tooth := Color(0.96, 0.96, 0.90)
	_ellipse(img, 32, 57, 16, 5, SHADOW, true)
	_rect(img, 29, 34, 6, 24, OUTLINE)
	_rect(img, 30, 36, 4, 22, stem)
	_disc(img, 22, 48, 7, stem)
	_disc(img, 42, 44, 6, stem)
	_outlined_ellipse(img, 32, 26, 16, 12, maw, 3)
	_tri(img, Vector2(18, 20), Vector2(24, 8), Vector2(30, 20), maw)
	_tri(img, Vector2(34, 20), Vector2(40, 8), Vector2(46, 20), maw)
	for i in range(5):
		var x := 20 + i * 6
		_tri(img, Vector2(x, 20), Vector2(x + 3, 13), Vector2(x + 6, 20), tooth)
	_disc(img, 32, 27, 6, Color(0.30, 0.06, 0.14))
	return ImageTexture.create_from_image(img)



static func _make_projectile() -> ImageTexture:
	var img = _new_img(20, 20)
	_disc(img, 10, 10, 7, OUTLINE)
	_disc(img, 10, 10, 5, Color(0.95, 0.90, 0.2))
	_disc(img, 9, 9, 2.5, Color(1, 1, 0.9))
	return ImageTexture.create_from_image(img)



static func _make_enemy_ball() -> ImageTexture:
	var img = _new_img(20, 20)
	_disc(img, 10, 10, 7, OUTLINE)
	_disc(img, 10, 10, 5, Color(0.95, 0.30, 0.25))
	_disc(img, 9, 9, 2.5, Color(1.0, 0.75, 0.7))
	return ImageTexture.create_from_image(img)



static func _make_muzzle_flash() -> ImageTexture:
	var img = _new_img(48, 48)
	# Sternform (4 Zipfel)
	_tri(img, Vector2(24, 2), Vector2(16, 24), Vector2(32, 24), OUTLINE)
	_tri(img, Vector2(46, 24), Vector2(24, 16), Vector2(24, 32), OUTLINE)
	_tri(img, Vector2(24, 46), Vector2(16, 24), Vector2(32, 24), OUTLINE)
	_tri(img, Vector2(2, 24), Vector2(24, 16), Vector2(24, 32), OUTLINE)
	_tri(img, Vector2(24, 5), Vector2(18, 24), Vector2(30, 24), Color(1.0, 0.55, 0.1))
	_tri(img, Vector2(43, 24), Vector2(24, 18), Vector2(24, 30), Color(1.0, 0.55, 0.1))
	_tri(img, Vector2(24, 43), Vector2(18, 24), Vector2(30, 24), Color(1.0, 0.55, 0.1))
	_tri(img, Vector2(5, 24), Vector2(24, 18), Vector2(24, 30), Color(1.0, 0.55, 0.1))
	_disc(img, 24, 24, 10, Color(1.0, 0.85, 0.2))
	_disc(img, 24, 24, 5, Color(1, 1, 0.95))
	return ImageTexture.create_from_image(img)


# ================================================================
# v1.41 (M5): drei Unterstuetzungs-Monster + Spore
# Jede Art hat eine eigene Silhouette (nicht nur eine andere Farbe).
# ================================================================


static func _make_sporenbrut() -> ImageTexture:
	# SPORENBRUT: klein, schnell, vier duenne Beine, Pilzkappe mit
	# drei Sporenballen auf dem Ruecken. Farbton 165 (Teal-Gruen).
	var img = _new_img(64, 64)
	var body := Color(0.14, 0.76, 0.28)
	var body_d := Color(0.10, 0.45, 0.17)
	var cap := Color(0.54, 0.87, 0.61)
	var spore := Color(0.86, 0.96, 0.55)
	_ellipse(img, 32, 58, 15, 5, SHADOW, true)
	# vier Beine
	_thick_line(img, Vector2(26, 42), Vector2(16, 58), 2.6, body_d)
	_thick_line(img, Vector2(30, 44), Vector2(28, 60), 2.6, body_d)
	_thick_line(img, Vector2(36, 44), Vector2(38, 60), 2.6, body_d)
	_thick_line(img, Vector2(40, 42), Vector2(50, 58), 2.6, body_d)
	# Koerper (klein, gedrungen)
	_outlined_ellipse(img, 32, 40, 12, 9, body, 3)
	# Pilzkappe
	_outlined_ellipse(img, 32, 29, 15, 8, cap, 3)
	_ellipse(img, 32, 31, 11, 4, Color(0.22, 0.56, 0.50), true)
	# drei Sporenballen auf dem Ruecken
	_disc(img, 24, 24, 3.4, OUTLINE)
	_disc(img, 24, 24, 2.4, spore)
	_disc(img, 34, 21, 3.8, OUTLINE)
	_disc(img, 34, 21, 2.8, spore)
	_disc(img, 43, 25, 3.0, OUTLINE)
	_disc(img, 43, 25, 2.1, spore)
	# schmale Augen (schnell, fiebrig)
	_rect(img, 25, 36, 5, 2, Color(1.0, 0.98, 0.65))
	_rect(img, 35, 36, 5, 2, Color(1.0, 0.98, 0.65))
	_disc(img, 27, 37, 1.0, OUTLINE)
	_disc(img, 37, 37, 1.0, OUTLINE)
	return ImageTexture.create_from_image(img)



static func _make_schild() -> ImageTexture:
	# SCHILDTRÄGER: hoher Turmschild vor dem Koerper, Kopf lugt oben
	# drueber, kurze breite Beine. Farbton 245 (Blau-Violett).
	var img = _new_img(64, 64)
	var body := Color(0.14, 0.76, 0.53)
	var body_d := Color(0.10, 0.45, 0.32)
	var pl := Color(0.24, 0.80, 0.62)
	var pl_l := Color(0.54, 0.87, 0.74)
	var gold := Color(0.98, 0.80, 0.25)
	_ellipse(img, 32, 59, 18, 4, SHADOW, true)
	# kurze breite Beine
	_outlined_ellipse(img, 24, 54, 6, 5, body_d, 2)
	_outlined_ellipse(img, 40, 54, 6, 5, body_d, 2)
	# Koerper dahinter
	_outlined_ellipse(img, 30, 38, 13, 14, body, 3)
	# Kopf lugt oben drueber
	_outlined_disc(img, 32, 20, 8, Color(0.70, 0.74, 0.92), 3)
	_rect(img, 26, 18, 13, 3, body_d)
	_disc(img, 29, 21, 1.6, Color(1.0, 0.45, 0.35))
	_disc(img, 36, 21, 1.6, Color(1.0, 0.45, 0.35))
	# Turmschild vor der Brust
	_rect(img, 30, 24, 24, 30, OUTLINE)
	_rect(img, 32, 26, 20, 26, pl)
	_rect(img, 34, 28, 16, 10, pl_l)
	_rect(img, 40, 30, 4, 20, pl_l)
	_disc(img, 42, 40, 4.2, OUTLINE)
	_disc(img, 42, 40, 3.0, gold)
	_rect(img, 30, 47, 24, 3, body_d)
	# Schildkante links (Silhouette)
	_tri(img, Vector2(30, 24), Vector2(24, 30), Vector2(30, 40), pl)
	return ImageTexture.create_from_image(img)



static func _make_herold() -> ImageTexture:
	# HEROLD: hoch aufgerichtet, Robe, Bannerstange mit Fahne, offener
	# Mund (er schreit Befehle - kein Kontaktschaden). Farbton 90.
	var img = _new_img(64, 64)
	var robe := Color(0.14, 0.73, 0.76)
	var robe_d := Color(0.10, 0.43, 0.45)
	var skin := Color(0.92, 0.84, 0.62)
	var pole := Color(0.42, 0.30, 0.18)
	var flag := Color(0.96, 0.96, 0.92)
	var flag2 := Color(0.95, 0.35, 0.30)
	_ellipse(img, 30, 61, 14, 3, SHADOW, true)
	# duenne Beine
	_thick_line(img, Vector2(27, 48), Vector2(24, 61), 2.6, robe_d)
	_thick_line(img, Vector2(35, 48), Vector2(38, 61), 2.6, robe_d)
	# Robe (lang, schmal)
	_outlined_ellipse(img, 31, 40, 11, 14, robe, 3)
	_rect(img, 21, 44, 20, 4, robe_d)
	# Bannerstange + Fahne
	_thick_line(img, Vector2(48, 12), Vector2(50, 56), 2.2, pole)
	_rect(img, 34, 10, 15, 13, OUTLINE)
	_rect(img, 35, 11, 13, 11, flag)
	_rect(img, 35, 16, 13, 3, flag2)
	_tri(img, Vector2(34, 23), Vector2(49, 23), Vector2(41, 30), flag)
	# Kopf mit offenem Mund
	_outlined_disc(img, 29, 20, 8, skin, 3)
	_rect(img, 24, 16, 4, 2, OUTLINE)
	_rect(img, 32, 16, 4, 2, OUTLINE)
	_ellipse(img, 29, 24, 3.2, 2.4, Color(0.30, 0.10, 0.16))
	# ausgestreckter Arm zur Stange
	_thick_line(img, Vector2(40, 34), Vector2(48, 22), 2.6, robe)
	_disc(img, 48, 21, 2.6, skin)
	return ImageTexture.create_from_image(img)



static func _make_spore() -> ImageTexture:
	# SPORE: winzige, halb durchsichtige Sporenkugel mit Tentakeln.
	var img = _new_img(32, 32)
	var c := Color(0.78, 0.94, 0.52, 0.92)
	var c_d := Color(0.42, 0.70, 0.32, 0.92)
	_ellipse(img, 16, 26, 9, 3, SHADOW, true)
	for i in range(4):
		var x := 9.0 + float(i) * 4.6
		_thick_line(img, Vector2(x, 18), Vector2(x - 2.0 + float(i), 27), 1.4, c_d)
	_disc(img, 16, 15, 9.0, OUTLINE)
	_disc(img, 16, 15, 7.6, c)
	_disc(img, 13, 12, 2.4, Color(1.0, 1.0, 0.88, 0.9))
	_disc(img, 19, 13, 1.6, Color(0.30, 0.50, 0.20))
	_disc(img, 14, 18, 1.4, Color(0.30, 0.50, 0.20))
	return ImageTexture.create_from_image(img)


# ================================================================
# v1.78 (C2): drei weitere Mars-Monster + der schwere Brocken
# Konzept: scratch/mars_monster.md
# ================================================================


static func _make_mars_wurm() -> ImageTexture:
	# TERRA-WURM: taucht halb aus dem Regolith, drei Ringsegmente, Sandkegel davor.
	var img = _new_img(64, 64)
	var seg := Color(0.86, 0.76, 0.58)
	var seg_d := Color(0.62, 0.52, 0.38)
	var sand := Color(0.92, 0.72, 0.42)
	_ellipse(img, 32, 58, 20, 5, SHADOW, true)
	# aufgeworfener Sandkegel
	_tri(img, Vector2(10, 58), Vector2(32, 44), Vector2(54, 58), sand)
	# drei Ringsegmente von hinten nach vorn, kleiner werdend
	_outlined_disc(img, 32, 50, 15, seg_d, 3)
	_outlined_disc(img, 32, 40, 12, seg, 3)
	_outlined_disc(img, 32, 28, 9, seg, 3)
	# Fugen zwischen den Ringen
	_rect(img, 20, 47, 24, 3, seg_d)
	_rect(img, 23, 37, 18, 3, seg_d)
	# Mund: dunkler Schlitz mit zwei Zahnreihen
	_ellipse(img, 32, 30, 6, 3.4, Color(0.28, 0.14, 0.10))
	_px(img, 28, 29, Color(1, 0.98, 0.9))
	_px(img, 36, 29, Color(1, 0.98, 0.9))
	# Sandspritzer
	_px(img, 44, 40, sand)
	_px(img, 20, 34, sand)
	_px(img, 48, 50, sand)
	return ImageTexture.create_from_image(img)



static func _make_mars_polyp() -> ImageTexture:
	# SAUG-POLYP: flacher Teller mit rosa Kappe, zahnigem Maul und sechs Wurzeln.
	var img = _new_img(64, 64)
	var cap := Color(0.88, 0.52, 0.62)
	var cap_d := Color(0.64, 0.34, 0.46)
	var root := Color(0.46, 0.32, 0.30)
	var mouth := Color(0.22, 0.10, 0.14)
	_ellipse(img, 32, 56, 24, 6, SHADOW, true)
	# Wurzeln (sechs kurze Strahlen nach aussen)
	for i in range(6):
		var a: float = TAU * float(i) / 6.0
		_thick_line(img, Vector2(32, 42) + Vector2(cos(a), sin(a)) * 12.0,
			Vector2(32, 42) + Vector2(cos(a), sin(a)) * (22.0 + float(i % 2) * 4.0), 2.6, root)
	# Teller / Kappe
	_outlined_ellipse(img, 32, 38, 22, 13, cap, 3)
	_ellipse(img, 32, 34, 18, 8, cap_d)
	# Maul in der Mitte
	_ellipse(img, 32, 39, 8, 5.5, mouth)
	for k in range(4):
		_px(img, 27 + k * 3, 36, Color(1, 0.96, 0.9))
		_px(img, 27 + k * 3, 42, Color(1, 0.96, 0.9))
	# Saugringe als helle Linien
	_thick_line(img, Vector2(14, 44), Vector2(50, 44), 1.6, Color(1.0, 0.75, 0.80, 0.8))
	return ImageTexture.create_from_image(img)



static func _make_mars_zieler() -> ImageTexture:
	# ZIELER: duenner Teleskop-Roboter auf drei Stelzen, langes rotes Auge.
	var img = _new_img(64, 64)
	var leg := Color(0.34, 0.32, 0.36)
	var body := Color(0.58, 0.58, 0.64)
	var eye := Color(1.0, 0.28, 0.24)
	var glow := Color(1.0, 0.72, 0.60)
	_ellipse(img, 32, 58, 16, 4, SHADOW, true)
	# drei Stelzen
	_thick_line(img, Vector2(32, 40), Vector2(20, 60), 3.0, leg)
	_thick_line(img, Vector2(32, 40), Vector2(44, 60), 3.0, leg)
	_thick_line(img, Vector2(32, 40), Vector2(32, 61), 3.0, leg)
	# Gitterfassung
	_rect(img, 24, 20, 16, 22, OUTLINE)
	_rect(img, 26, 22, 12, 18, body)
	# langes Auge in der Fassung
	_rect(img, 27, 28, 10, 7, OUTLINE)
	_rect(img, 28, 29, 8, 5, eye)
	_rect(img, 29, 30, 3, 2, glow)
	# Zielkreuz ueber dem Auge
	_thick_line(img, Vector2(32, 12), Vector2(32, 18), 1.6, eye)
	_thick_line(img, Vector2(26, 15), Vector2(38, 15), 1.6, eye)
	return ImageTexture.create_from_image(img)



static func _make_mars_titan() -> ImageTexture:
	# BRUCHWERKER: massiger Koerper in Eisenrot, riesiger Betonhammer als rechter Arm.
	var img = _new_img(64, 64)
	var body := Color(0.56, 0.26, 0.22)
	var body_d := Color(0.38, 0.17, 0.15)
	var hammer := Color(0.62, 0.60, 0.58)
	var hammer_d := Color(0.40, 0.38, 0.38)
	_ellipse(img, 30, 60, 22, 5, SHADOW, true)
	# Beine
	_outlined_ellipse(img, 22, 54, 7, 6, body_d, 2)
	_outlined_ellipse(img, 36, 54, 7, 6, body_d, 2)
	# Rumpf
	_outlined_ellipse(img, 30, 38, 16, 15, body, 3)
	# Schulterplatten
	_tri(img, Vector2(16, 28), Vector2(28, 26), Vector2(27, 40), body_d)
	_tri(img, Vector2(44, 28), Vector2(32, 26), Vector2(33, 40), body_d)
	# Kopf klein und tief
	_outlined_disc(img, 31, 22, 7, Color(0.72, 0.70, 0.74), 2)
	_rect(img, 27, 21, 3, 2, Color(1.0, 0.40, 0.30))
	_rect(img, 33, 21, 3, 2, Color(1.0, 0.40, 0.30))
	# Hammerarm rechts
	_thick_line(img, Vector2(44, 34), Vector2(52, 24), 4.0, body_d)
	_rect(img, 46, 10, 14, 14, OUTLINE)
	_rect(img, 48, 12, 10, 10, hammer)
	_rect(img, 48, 18, 10, 3, hammer_d)
	# Staubkringel am Boden
	_ellipse(img, 18, 58, 8, 2.4, Color(0.80, 0.62, 0.42, 0.55), true)
	_ellipse(img, 46, 59, 7, 2.2, Color(0.80, 0.62, 0.42, 0.55), true)
	return ImageTexture.create_from_image(img)


# ================================================================
# v1.80: Volt-Monster (Konzept scratch/volt_kampagne.md)
# Palette aus BIOMES["volt"]: Stahlblau, Gelb, helles Blau - keine neuen Farben.
# ================================================================


static func _make_volt_grinder() -> ImageTexture:
	# GRINDER: kantiger Kaefer mit Schleifscheibe vorn, laesst eine Spur aus Funken.
	var img = _new_img(64, 64)
	var stahl := Color(0.45, 0.50, 0.70)
	var stahl_d := Color(0.24, 0.28, 0.42)
	var funke := Color(1.0, 0.85, 0.25)
	_ellipse(img, 32, 56, 18, 4, SHADOW, true)
	# Panzer in drei Segmenten
	_outlined_ellipse(img, 32, 40, 15, 11, stahl, 3)
	_rect(img, 18, 38, 28, 3, stahl_d)
	_rect(img, 22, 30, 20, 3, stahl_d)
	# Schleifscheibe vorn
	_outlined_disc(img, 42, 44, 9, stahl_d, 2)
	for i in range(6):
		var a: float = TAU * float(i) / 6.0
		_thick_line(img, Vector2(42, 44), Vector2(42, 44) + Vector2(cos(a), sin(a)) * 8.0, 2.0, funke)
	# Beine
	for k in range(3):
		_thick_line(img, Vector2(20 - k * 3, 40 + k * 5), Vector2(12, 48 + k * 4), 2.4, stahl_d)
		_thick_line(img, Vector2(44 + k * 2, 40 + k * 5), Vector2(52, 48 + k * 4), 2.4, stahl_d)
	_px(img, 24, 36, Color(0.55, 0.90, 1.0))
	return ImageTexture.create_from_image(img)



static func _make_volt_kondensator() -> ImageTexture:
	# KONDENSATOR: Zylinder mit Blitzsymbol, laedt sich auf und entlaedt einen Ring.
	var img = _new_img(64, 64)
	var stahl := Color(0.40, 0.45, 0.62)
	var stahl_d := Color(0.22, 0.25, 0.38)
	var strom := Color(1.0, 0.88, 0.30)
	_ellipse(img, 32, 58, 17, 4, SHADOW, true)
	# Sockel
	_rect(img, 18, 50, 28, 8, OUTLINE)
	_rect(img, 20, 51, 24, 6, stahl_d)
	# Zylinder
	_rect(img, 21, 18, 22, 34, OUTLINE)
	_rect(img, 23, 20, 18, 30, stahl)
	# zwei Ringe um den Zylinder
	_rect(img, 21, 28, 22, 3, stahl_d)
	_rect(img, 21, 40, 22, 3, stahl_d)
	# Blitzsymbol
	_tri(img, Vector2(34, 22), Vector2(27, 36), Vector2(34, 36), strom)
	_tri(img, Vector2(30, 46), Vector2(38, 31), Vector2(31, 31), strom)
	# Klemme oben
	_rect(img, 28, 12, 8, 7, OUTLINE)
	_rect(img, 30, 14, 4, 4, Color(1.0, 0.55, 0.25))
	return ImageTexture.create_from_image(img)



static func _make_volt_waechter() -> ImageTexture:
	# WAECHTER: breiter Krieger mit Spiegelschild vor dem Koerper.
	var img = _new_img(64, 64)
	var stahl := Color(0.46, 0.50, 0.66)
	var stahl_d := Color(0.24, 0.27, 0.40)
	var schild := Color(0.55, 0.90, 1.00)
	_ellipse(img, 30, 60, 20, 5, SHADOW, true)
	# Beine
	_outlined_ellipse(img, 24, 54, 7, 6, stahl_d, 2)
	_outlined_ellipse(img, 40, 54, 7, 6, stahl_d, 2)
	# Rumpf
	_outlined_ellipse(img, 32, 38, 15, 14, stahl, 3)
	# Kopf mit Visier
	_outlined_disc(img, 32, 22, 8, stahl_d, 2)
	_rect(img, 27, 21, 10, 3, Color(1.0, 0.45, 0.30))
	# Spiegelschild vorn links
	_outlined_ellipse(img, 16, 40, 8, 16, Color(0.16, 0.18, 0.28), 3)
	_ellipse(img, 15, 40, 5.5, 13, schild)
	_thick_line(img, Vector2(13, 30), Vector2(17, 38), 1.6, Color(1, 1, 1, 0.85))
	# Schulterplatte
	_tri(img, Vector2(44, 28), Vector2(54, 32), Vector2(45, 44), stahl_d)
	return ImageTexture.create_from_image(img)



static func _make_volt_geist() -> ImageTexture:
	# GEIST: schwebende Funkenkugel mit Schweif, springt zwischen Pylonen.
	var img = _new_img(64, 64)
	var kern := Color(0.75, 0.92, 1.00)
	var aussen := Color(0.40, 0.70, 1.00, 0.7)
	# Schweif nach unten
	_tri(img, Vector2(32, 46), Vector2(24, 62), Vector2(40, 62), Color(0.45, 0.65, 1.0, 0.35))
	_disc(img, 32, 30, 15, aussen, true)
	_disc(img, 32, 30, 10, kern, true)
	_disc(img, 32, 30, 4.5, Color(1, 1, 1, 0.95), true)
	# drei Funken ringsum
	for i in range(3):
		var a: float = TAU * float(i) / 3.0 + 0.4
		var p: Vector2 = Vector2(32, 30) + Vector2(cos(a), sin(a)) * 19.0
		_disc(img, int(p.x), int(p.y), 2.2, Color(1.0, 0.90, 0.35), true)
	return ImageTexture.create_from_image(img)



static func _make_volt_ueberlader() -> ImageTexture:
	# UEBERLADER: Turm mit Ziellinse, setzt ein Fadenkreuz auf den Spieler.
	var img = _new_img(64, 64)
	var stahl := Color(0.38, 0.42, 0.58)
	var stahl_d := Color(0.20, 0.23, 0.34)
	var linse := Color(1.0, 0.42, 0.28)
	_ellipse(img, 32, 60, 18, 4, SHADOW, true)
	# Standfuss
	_tri(img, Vector2(20, 60), Vector2(44, 60), Vector2(32, 44), stahl_d)
	# Turm
	_rect(img, 22, 20, 20, 26, OUTLINE)
	_rect(img, 24, 22, 16, 22, stahl)
	# Ziellinse in der Mitte
	_disc(img, 32, 32, 7, OUTLINE, true)
	_disc(img, 32, 32, 5, linse, true)
	_disc(img, 32, 32, 1.8, Color(1, 1, 1, 0.9), true)
	# Antenne mit Funke
	_thick_line(img, Vector2(32, 20), Vector2(32, 8), 2.2, OUTLINE)
	_disc(img, 32, 7, 3.0, Color(1.0, 0.88, 0.30), true)
	# Kabel seitlich
	_thick_line(img, Vector2(42, 34), Vector2(52, 44), 2.0, stahl_d)
	return ImageTexture.create_from_image(img)
