class_name GenCharactersB
extends TexDraw
# v1.88 (SPEC A9): Rig-Koerper-Zeichner (_rig_body) aus gen_characters.gd
# uebernommen (Zeilenidentisch; Querverweise klassenqualifiziert).

static var _rig_body_cache: Dictionary = {}

# v1.44 (X1): Rig-Koerper ohne Hut, einmal je (Rig, Farbe, Waffe).
static func _rig_body(idx: int, shirt: Color, pants: Color, noweapon: bool, bare_head: bool = false) -> Image:
	var key := "%d_%d_%d_%s_%s" % [idx, shirt.to_rgba32(), pants.to_rgba32(), str(noweapon), str(bare_head)]
	if _rig_body_cache.has(key):
		return (_rig_body_cache[key] as Image).duplicate()
	GenCharacters._eye_last = []
	# Runde 42: SKINS sind komplette Charakter-Looks UND nehmen die gewaehlte
	# Spielerfarbe an - Farbe x Haut x Skin sind frei kombinierbar.
	_aa = true
	var img = _new_img(64, 64)
	var skin := Color(0.95, 0.75, 0.55)
	var hair := Color(0.45, 0.25, 0.10)
	var gun := Color(0.25, 0.25, 0.30)
	match idx:
		1:
			# PANZERHELD: Panzerung in der Spielerfarbe, Helm mit Visier
			var armor := shirt.lerp(Color(0.45, 0.50, 0.60), 0.28)
			var armor_dark := armor.darkened(0.30)
			_outlined_ellipse(img, 32, 36, 15, 14, armor, 3)
			_outlined_ellipse(img, 17, 30, 7, 9, armor_dark, 3)
			_outlined_ellipse(img, 47, 30, 7, 9, armor_dark, 3)
			if not bare_head:
				# Helm + Visier: weichen dem gewaehlten Hut
				_outlined_disc(img, 32, 21, 11, armor_dark, 3)
				_rect(img, 23, 18, 18, 6, Color(0.12, 0.16, 0.24))
			else:
				_outlined_disc(img, 32, 21, 10, skin, 3)
			_disc(img, 27, 21, 2, Color(1.0, 0.86, 0.30))
			_disc(img, 37, 21, 2, Color(1.0, 0.86, 0.30))
			GenCharacters._eye_last = [Vector2(27, 21), Vector2(37, 21)]
			_disc(img, 32, 36, 4, Color(1.0, 0.82, 0.22))
			_outlined_ellipse(img, 26, 47, 4, 8, pants, 2)
			_outlined_ellipse(img, 38, 47, 4, 8, pants, 2)
			_rect(img, 40, 28, 20, 8, OUTLINE)
			_rect(img, 41, 29, 18, 6, gun)
			_rect(img, 55, 27, 5, 10, OUTLINE)
			_rect(img, 56, 28, 3, 8, gun)
			# v1.68 (C1): Details INNEN in der vorhandenen Panzerung - Brustfuge, Riemen,
			# Schuppen-Andeutung auf den Platten, Sohlenkante, Pupillen in den Leuchtaugen.
			_rect(img, 20, 32, 19, 1, armor.darkened(0.35))          # Fuge quer ueber der Brust
			_thick_line(img, Vector2(24.0, 28.0), Vector2(41.0, 39.0), 1.0, armor.darkened(0.45))  # Riemen
			_rect(img, 22, 40, 2, 1, armor.lightened(0.18))          # Schuppen (versetzt)
			_rect(img, 26, 40, 2, 1, armor.darkened(0.30))
			_rect(img, 30, 40, 2, 1, armor.lightened(0.18))
			_rect(img, 34, 40, 2, 1, armor.darkened(0.30))
			_rect(img, 38, 40, 2, 1, armor.lightened(0.18))
			_rect(img, 24, 42, 2, 1, armor.darkened(0.30))
			_rect(img, 28, 42, 2, 1, armor.lightened(0.18))
			_rect(img, 36, 42, 2, 1, armor.darkened(0.30))
			_rect(img, 40, 42, 2, 1, armor.lightened(0.18))
			_rect(img, 26, 44, 2, 1, armor.lightened(0.18))
			_rect(img, 32, 44, 2, 1, armor.darkened(0.30))
			_rect(img, 38, 44, 2, 1, armor.lightened(0.18))
			_rect(img, 25, 54, 3, 1, pants.darkened(0.55))            # Sohle links
			_rect(img, 37, 54, 3, 1, pants.darkened(0.55))            # Sohle rechts
			_px(img, 27, 21, Color(1.0, 0.86, 0.30).darkened(0.45))  # Pupille ins Leuchtauge
			_px(img, 37, 21, Color(1.0, 0.86, 0.30).darkened(0.45))
		2:
			# NINJA: dunkle Stoffe, Schal in der Spielerfarbe
			var ninja := shirt.darkened(0.62)
			_outlined_ellipse(img, 32, 36, 12, 14, ninja, 3)
			_outlined_ellipse(img, 26, 47, 4, 8, pants.darkened(0.5), 2)
			_outlined_ellipse(img, 38, 47, 4, 8, pants.darkened(0.5), 2)
			_outlined_disc(img, 32, 22, 11, Color(0.18, 0.20, 0.28), 3)
			_rect(img, 22, 21, 20, 5, Color(0.92, 0.92, 0.96))
			_tri(img, Vector2(48.0, 26.0), Vector2(61.0, 42.0), Vector2(46.0, 33.0), shirt)
			_rect(img, 21, 29, 22, 5, shirt)
			_rect(img, 20, 30, 3, 3, shirt.darkened(0.15))
			_tri(img, Vector2(24, 33), Vector2(30, 33), Vector2(26, 38), shirt.darkened(0.10))
			_rect(img, 40, 30, 20, 4, OUTLINE)
			_rect(img, 41, 31, 18, 2, Color(0.82, 0.86, 0.92))
			# v1.68 (C2): Schattenkante unter dem Schal, Steppnaht auf dem Schal,
			# Mittelnaht am Rock, Sohlenkante. Stoff ist fast schwarz -> Naht als heller Faden.
			_rect(img, 23, 34, 17, 1, shirt.darkened(0.55))          # Kante unter dem Schal
			for k in range(4):
				_rect(img, 24 + k * 4, 32, 2, 1, ninja.darkened(0.10))  # Steppnaht
			_rect(img, 32, 35, 1, 7, ninja.lightened(0.22))          # Mittelnaht
			_rect(img, 25, 54, 3, 1, pants.darkened(0.72))           # Sohle links
			_rect(img, 37, 54, 3, 1, pants.darkened(0.72))           # Sohle rechts
		3:
			# ROBOTER: Metall mit Leuchtkern in der Spielerfarbe
			var metal := Color(0.68, 0.72, 0.80).lerp(shirt, 0.40)
			_outlined_ellipse(img, 32, 36, 13, 14, shirt, 3)
			_outlined_ellipse(img, 26, 47, 4, 8, pants.lerp(metal, 0.15), 2)
			_outlined_ellipse(img, 38, 47, 4, 8, pants.lerp(metal, 0.15), 2)
			_outlined_disc(img, 32, 21, 12, metal.lightened(0.12), 3)
			_rect(img, 24, 18, 16, 6, shirt)
			# v1.61 (D5): Der Roboter hatte gar keine Augen - im Visier zwei
			# Leuchtpunkte, damit das Hutgate "Augen sichtbar" messen kann.
			_disc(img, 27, 21, 2.0, Color(0.55, 0.95, 1.0))
			_disc(img, 37, 21, 2.0, Color(0.55, 0.95, 1.0))
			_px(img, 27, 21, Color(1, 1, 1))
			_px(img, 37, 21, Color(1, 1, 1))
			GenCharacters._eye_last = [Vector2(27, 21), Vector2(37, 21)]
			# v1.54: Antenne 2 px tiefer - die Kugel lag bei y=3 mit Radius 4
			# ueber den Bildrand und war oben abgeschnitten.
			_rect(img, 31, 5, 3, 8, Color(0.45, 0.50, 0.60))
			_disc(img, 32, 5, 3.6, shirt.lightened(0.3))
			_disc(img, 32, 36, 6, shirt.lightened(0.25))
			_disc(img, 30, 34, 2, Color(1, 1, 1))
			_outlined_ellipse(img, 20, 32, 5, 8, metal.darkened(0.15), 3)
			_outlined_ellipse(img, 44, 32, 5, 8, metal.darkened(0.15), 3)
			_rect(img, 40, 28, 20, 8, OUTLINE)
			_rect(img, 41, 29, 18, 6, gun)
			_rect(img, 55, 27, 5, 10, OUTLINE)
			_rect(img, 56, 28, 3, 8, gun)
			# v1.68 (C3): Plattenfugen, Plattenkanten am Rumpf, Armfugen, Sohlenkante, Iris.
			_rect(img, 22, 29, 17, 1, shirt.darkened(0.40))          # Fuge ueber dem Leuchtkern
			_rect(img, 24, 43, 14, 1, metal.darkened(0.35))          # Fuge unter dem Leuchtkern
			_rect(img, 18, 28, 5, 1, metal.darkened(0.35))           # Fuge am Arm links
			_rect(img, 42, 28, 5, 1, metal.darkened(0.35))           # Fuge am Arm rechts
			_rect(img, 21, 32, 2, 1, metal.lightened(0.15))          # Plattenkante
			_rect(img, 41, 32, 2, 1, metal.darkened(0.20))
			_rect(img, 21, 34, 2, 1, metal.darkened(0.20))
			_rect(img, 41, 34, 2, 1, metal.lightened(0.15))
			_rect(img, 25, 54, 3, 1, pants.lerp(metal, 0.15).darkened(0.55))   # Sohle links
			_rect(img, 37, 54, 3, 1, pants.lerp(metal, 0.15).darkened(0.55))   # Sohle rechts
			_px(img, 26, 22, Color(0.55, 0.95, 1.0).darkened(0.45))            # Iris im Leuchtauge
			_px(img, 36, 22, Color(0.55, 0.95, 1.0).darkened(0.45))
		6:
			# v1.46 (G2): GEIST neu - schwebender Saum (keine Beine),
			# transparenter Unterkoerper (Alpha-Verlauf), leuchtende Augen,
			# Kette am Arm. Erkennbar auch ohne Farbe.
			var sheet := shirt.lerp(Color(0.88, 0.94, 1.0), 0.30)
			var sheet_d := sheet.darkened(0.22)
			# Schultern / Oberkoerper
			_outlined_ellipse(img, 32, 30, 14, 12, sheet, 3)
			# Kopf mit Kapuze, leicht nach vorn geneigt
			_outlined_ellipse(img, 32, 21, 10, 10, sheet.lightened(0.08), 3)
			# Gesichtsöffnung
			_ellipse(img, 32, 22, 6, 6, Color(0.07, 0.08, 0.13), true)
			# leuchtende Augen (Kerne + Hof)
			_disc(img, 29, 21, 2.6, Color(0.45, 0.95, 1.0, 0.45), true)
			_disc(img, 35, 21, 2.6, Color(0.45, 0.95, 1.0, 0.45), true)
			_px(img, 29, 21, Color(0.85, 1.0, 1.0))
			_px(img, 35, 21, Color(0.85, 1.0, 1.0))
			GenCharacters._eye_last = [Vector2(29, 21), Vector2(35, 21)]
			_px(img, 28, 21, Color(0.55, 0.98, 1.0))
			_px(img, 34, 21, Color(0.55, 0.98, 1.0))
			# Arme als Zipfel
			_outlined_ellipse(img, 18, 32, 4, 7, sheet, 2)
			_outlined_ellipse(img, 46, 32, 4, 7, sheet, 2)
			# Kette am linken Arm (dunkle Glieder)
			for k in range(4):
				_disc(img, 15 - k, 39 + k, 1.6, Color(0.55, 0.58, 0.66), true)
				_px(img, 15 - k, 39 + k, Color(0.72, 0.76, 0.84))
			# schwebender Saum: Unterkoerper laeuft nach unten aus (Alpha-Verlauf)
			for y in range(35, 59):
				var p: float = float(y - 35) / 24.0
				var a: float = clampf(0.92 - p * 0.92, 0.0, 0.92)
				var halb: float = 13.0 + p * 6.0 - (p * p) * 5.0
				var wob: float = sin(p * 9.0) * 1.6
				for x in range(32 - int(halb + wob), 32 + int(halb + wob) + 1):
					_px_blend(img, x, y, Color(sheet.r, sheet.g, sheet.b, a))
			# welliger Saum als Silhouette (unten dunkler Rand)
			for k in range(5):
				var sx: int = 20 + k * 6
				var sy: int = 54 + int(sin(float(k) * 1.4) * 2.0)
				_px_blend(img, sx, sy, Color(sheet_d.r, sheet_d.g, sheet_d.b, 0.55))
				_px_blend(img, sx + 1, sy + 1, Color(sheet_d.r, sheet_d.g, sheet_d.b, 0.35))
			# v1.68 (C6): Stofffalten im deckenden Oberkoerper (nicht im
			# Alpha-Saum) und Pupillen in den Leuchtaugen.
			_rect(img, 27, 33, 1, 6, sheet.darkened(0.32))           # Falte links
			_rect(img, 37, 33, 1, 6, sheet.darkened(0.32))           # Falte rechts
			_rect(img, 32, 36, 1, 3, sheet.darkened(0.26))           # Mittelfalte
			_px(img, 31, 21, Color(0.06, 0.22, 0.28))                # Pupille (blickt nach innen)
			_px(img, 33, 21, Color(0.06, 0.22, 0.28))
		4:
			# COMIC-HELD: Umhang + Muskel in der Spielerfarbe
			_tri(img, Vector2(20.0, 26.0), Vector2(44.0, 26.0), Vector2(40.0, 50.0), shirt.darkened(0.22))
			_tri(img, Vector2(44.0, 26.0), Vector2(20.0, 26.0), Vector2(24.0, 50.0), shirt.darkened(0.22))
			_outlined_ellipse(img, 32, 36, 13, 13, shirt, 3)
			_disc(img, 32, 34, 4, Color(1.0, 0.88, 0.25))
			_outlined_ellipse(img, 26, 47, 4, 8, pants, 2)
			_outlined_ellipse(img, 38, 47, 4, 8, pants, 2)
			_outlined_disc(img, 32, 22, 10, skin, 3)
			_ellipse(img, 32, 16, 11, 6, Color(0.95, 0.78, 0.28), true)
			_rect(img, 34, 27, 7, 2, OUTLINE)
			_outlined_ellipse(img, 19, 32, 4, 7, skin, 2)
			_outlined_ellipse(img, 45, 32, 4, 7, skin, 2)
			_rect(img, 40, 28, 20, 8, OUTLINE)
			_rect(img, 41, 29, 18, 6, gun)
			_rect(img, 55, 27, 5, 10, OUTLINE)
			_rect(img, 56, 28, 3, 8, gun)
			# v1.68 (C4): Brustnaht, zwei Gurte neben dem Emblem, Sohlenkante, Kinnlinie.
			_rect(img, 24, 29, 17, 1, shirt.darkened(0.35))          # Fuge ueber der Brust
			_thick_line(img, Vector2(25.0, 28.0), Vector2(28.0, 32.0), 1.0, shirt.darkened(0.45))
			_thick_line(img, Vector2(36.0, 32.0), Vector2(39.0, 35.0), 1.0, shirt.darkened(0.45))
			_rect(img, 25, 54, 3, 1, pants.darkened(0.55))           # Sohle links
			_rect(img, 37, 54, 3, 1, pants.darkened(0.55))           # Sohle rechts
			_rect(img, 30, 29, 5, 1, skin.darkened(0.25))            # Kinnlinie
		5:
			# MARS-MARSCHALL: weisser Anzug mit Farbakzenten
			var suit := Color(0.90, 0.92, 0.96).lerp(shirt, 0.68)
			_outlined_ellipse(img, 32, 36, 13, 14, suit, 3)
			_outlined_ellipse(img, 26, 47, 4, 8, pants, 2)
			_outlined_ellipse(img, 38, 47, 4, 8, pants, 2)
			_outlined_disc(img, 32, 21, 12, suit, 3)
			_ellipse(img, 35, 22, 8, 6, Color(0.35, 0.72, 0.88), true)
			_px(img, 33, 22, Color(1, 1, 1, 0.85))
			# v1.61 (D5): Augen fehlten komplett (Gesicht war eine Flaeche).
			GenCharacters._eye_pair(img, 28.0, 36.0, 22.0, "normal", Color(0.14, 0.30, 0.55))
			_rect(img, 31, 5, 3, 8, Color(0.60, 0.64, 0.72))
			_disc(img, 32, 5, 3, shirt)
			_rect(img, 16, 26, 7, 16, OUTLINE)
			_rect(img, 17, 27, 5, 14, Color(0.55, 0.80, 0.92))
			_rect(img, 26, 30, 12, 3, shirt)
			_rect(img, 40, 28, 20, 8, OUTLINE)
			_rect(img, 41, 29, 18, 6, gun)
			_rect(img, 55, 27, 5, 10, OUTLINE)
			_rect(img, 56, 28, 3, 8, gun)
			# v1.68 (C5): Anzugnaht, Riemen mit Schnalle, Nieten am Schulterpanel,
			# Sohlenkante, Braue ueber dem linken Auge.
			_rect(img, 22, 31, 18, 1, suit.darkened(0.30))           # Fuge ueber der Brust
			_thick_line(img, Vector2(24.0, 28.0), Vector2(40.0, 41.0), 1.0, suit.darkened(0.35))
			_rect(img, 31, 34, 2, 2, shirt)                          # Schnalle auf dem Riemen
			_rect(img, 19, 30, 1, 1, Color(0.55, 0.80, 0.92).darkened(0.35))   # Niete
			_rect(img, 19, 37, 1, 1, Color(0.55, 0.80, 0.92).darkened(0.35))   # Niete
			_rect(img, 25, 54, 3, 1, pants.darkened(0.55))           # Sohle links
			_rect(img, 37, 54, 3, 1, pants.darkened(0.55))           # Sohle rechts
			_rect(img, 24, 19, 4, 1, suit.darkened(0.20))            # Braue
		7:
			# v1.46 (G1): WIKINGER neu gezeichnet - Helm mit Hoernern, Bart als
			# eigene Silhouette (nicht als Fleck), Schulterfell, Axt am Guertel.
			# Der Helm bleibt unten offen genug, dass Huete weiter passen.
			var fur := shirt.lerp(Color(0.46, 0.34, 0.22), 0.45)
			var wood := Color(0.62, 0.42, 0.20)
			var wood_d := Color(0.38, 0.24, 0.10)
			var helm := Color(0.66, 0.70, 0.78)
			var helm_d := Color(0.40, 0.44, 0.52)
			var bart := Color(0.74, 0.36, 0.14)
			# Holzschild auf dem Ruecken (hinter dem Koerper)
			_outlined_disc(img, 50, 40, 9.0, wood, 3)
			_draw_ring(img, 50.0, 40.0, 7.4, 7.4, wood_d, 1.2)
			_disc(img, 50, 40, 2.0, Color(0.80, 0.82, 0.86))
			# breite Schultern
			_outlined_ellipse(img, 32, 40, 15, 9, shirt, 3)
			# Schulterfell (zottelig, als Silhouette ueber den Schultern)
			_ellipse(img, 32, 33, 16, 6, fur.darkened(0.18), true)
			for i in range(7):
				var fx: int = 18 + i * 5
				_disc(img, fx, 31 + (i % 2), 2.6, fur, true)
				_thick_line(img, Vector2(fx, 31), Vector2(fx - 1, 35), 1.2, fur.darkened(0.10))
			# Arme
			_outlined_ellipse(img, 17, 41, 4, 7, shirt.darkened(0.15), 2)
			_outlined_ellipse(img, 47, 41, 4, 7, shirt.darkened(0.15), 2)
			# Beine (breit, fest)
			_outlined_ellipse(img, 26, 52, 5, 7, pants.darkened(0.2), 2)
			_outlined_ellipse(img, 38, 52, 5, 7, pants.darkened(0.2), 2)
			_rect(img, 21, 57, 8, 4, OUTLINE)
			_rect(img, 35, 57, 8, 4, OUTLINE)
			# Axt am Guertel (Griff schraeg, Kopf links)
			_rect(img, 44, 40, 3, 12, Color(0.42, 0.28, 0.14))
			_tri(img, Vector2(40, 40), Vector2(50, 38), Vector2(47, 47), Color(0.78, 0.80, 0.86))
			_tri(img, Vector2(50, 38), Vector2(42, 41), Vector2(49, 46), Color(0.58, 0.60, 0.68))
			# Kopf
			_outlined_disc(img, 32, 24, 10, Color(0.90, 0.72, 0.54), 3)
			# Bart als Silhouette: breit unter dem Gesicht, zulaufend
			_tri(img, Vector2(22, 24), Vector2(42, 24), Vector2(32, 40), bart)
			_tri(img, Vector2(24, 27), Vector2(40, 27), Vector2(32, 36), bart.lightened(0.12))
			# Schnauzer ueber dem Bart
			_rect(img, 27, 23, 10, 2, bart.darkened(0.18))
			# v1.54: Helm + Hoerner weichen dem gewaehlten Hut
			if not bare_head:
				_ellipse(img, 32, 15, 11, 6.5, helm, true)
				_draw_ring(img, 32.0, 15.0, 11.0, 6.5, helm_d, 1.4)
				_rect(img, 31, 15, 3, 6, helm_d)
				_rect(img, 24, 19, 17, 2, helm_d)
				_thick_line(img, Vector2(21, 13), Vector2(13, 8), 2.6, Color(0.94, 0.92, 0.84))
				_thick_line(img, Vector2(13, 8), Vector2(10, 3), 2.0, Color(0.94, 0.92, 0.84))
				_thick_line(img, Vector2(43, 13), Vector2(51, 8), 2.6, Color(0.94, 0.92, 0.84))
				_thick_line(img, Vector2(51, 8), Vector2(54, 3), 2.0, Color(0.94, 0.92, 0.84))
				_disc(img, 10, 3, 1.6, Color(0.86, 0.84, 0.76))
				_disc(img, 54, 3, 1.6, Color(0.86, 0.84, 0.76))
			else:
				_ellipse(img, 32, 17, 10, 5.5, hair, true)
			# v1.68 (C7): Guertel mit Schnalle, Riemen quer ueber Fell und Brust,
			# Holzmaserung am Schild, Sohlenkante an den Stiefeln.
			_rect(img, 24, 47, 16, 1, shirt.darkened(0.40))          # Guertel
			_rect(img, 31, 47, 3, 2, wood_d)                         # Guertelschnalle
			_thick_line(img, Vector2(24.0, 38.0), Vector2(42.0, 45.0), 1.0, shirt.darkened(0.45))  # Riemen
			_rect(img, 52, 44, 5, 1, wood.darkened(0.35))            # Maserung
			_rect(img, 51, 36, 4, 1, wood.darkened(0.25))            # Maserung
			_rect(img, 22, 59, 6, 1, pants.darkened(0.45))           # Sohlenkante links
			_rect(img, 36, 59, 6, 1, pants.darkened(0.45))           # Sohlenkante rechts
		8:
			# v1.41 (S3): ALIEN neu - Birnenkopf (Breite 20 px, Oberkante y=14),
			# zwei grosse ovale Augen (asymmetrisch), EINE Antenne, schlanker
			# Koerper, 3-Finger-Haende, digitigrade Beine. Keine Fluigel.
			var al := shirt
			var al_d := shirt.darkened(0.22)
			var al_akz := shirt.lerp(Color(0.40, 0.78, 0.46), 0.55)
			# digitigrade Beine (Knick nach hinten)
			_thick_line(img, Vector2(28, 44), Vector2(24, 52), 3.0, al_d)
			_thick_line(img, Vector2(24, 52), Vector2(27, 60), 3.0, al_d)
			_thick_line(img, Vector2(36, 44), Vector2(40, 52), 3.0, al_d)
			_thick_line(img, Vector2(40, 52), Vector2(37, 60), 3.0, al_d)
			_rect(img, 23, 58, 7, 3, OUTLINE)
			_rect(img, 34, 58, 7, 3, OUTLINE)
			# schlanker Koerper
			_outlined_ellipse(img, 32, 40, 8, 12, shirt, 3)
			_ellipse(img, 32, 42, 5, 8, shirt.lightened(0.10), true)
			# Arme mit drei Fingern
			_thick_line(img, Vector2(26, 34), Vector2(18, 42), 2.6, shirt.darkened(0.30))
			_thick_line(img, Vector2(38, 34), Vector2(46, 42), 2.6, shirt.darkened(0.30))
			for k in range(3):
				_disc(img, 16 + k * 2, 45 - k, 1.4, al, true)
				_disc(img, 48 - k * 2, 45 - k, 1.4, al, true)
			# Birnenkopf: unten schmal, oben breit
			_outlined_ellipse(img, 32, 26, 10, 11, al, 3)
			_ellipse(img, 32, 20, 9, 6, al.lightened(0.08), true)
			_rect(img, 26, 17, 12, 2, al_akz)      # Art-Akzent (gruener Streifen)
			# zwei grosse ovale Augen, absichtlich asymmetrisch
			_ellipse(img, 27, 24, 4.2, 5.4, Color(0.06, 0.06, 0.10))
			_ellipse(img, 37, 23, 3.4, 4.4, Color(0.06, 0.06, 0.10))
			GenCharacters._eye_last = [Vector2(27, 24), Vector2(37, 23)]
			_disc(img, 26, 22, 1.4, Color(0.95, 0.98, 0.55), true)
			_disc(img, 36, 21, 1.1, Color(0.95, 0.98, 0.55), true)
			# EINE Antenne
			_thick_line(img, Vector2(32, 15), Vector2(34, 6), 1.8, al_d)
			_disc(img, 34, 5, 2.4, Color(0.95, 0.80, 0.30))
			# v1.68 (C8): Rumpffuge, Gurt, Hautschuppen am Kopf, Iris um die Leuchtpunkte,
			# Sohlenkante an den Fuessen.
			_rect(img, 26, 35, 12, 1, al_d.darkened(0.15))           # Fuge am Rumpf
			_thick_line(img, Vector2(27.0, 34.0), Vector2(37.0, 46.0), 1.0, al_d.darkened(0.20))  # Gurt
			_rect(img, 26, 30, 2, 1, al.darkened(0.18))              # Schuppen-Andeutung
			_rect(img, 37, 31, 2, 1, al.darkened(0.18))
			_px(img, 25, 22, Color(0.95, 0.98, 0.55).darkened(0.50))  # Iris um den Leuchtpunkt
			_px(img, 35, 21, Color(0.95, 0.98, 0.55).darkened(0.50))
			_rect(img, 24, 60, 5, 1, al_d)                           # Sohle links
			_rect(img, 35, 60, 5, 1, al_d)                           # Sohle rechts
		9:
			# v1.41 (S3): SPINNENMANN neu - geduckt, vier Beine aus dem Rumpf,
			# zwei Arme, Hinterleib nach hinten. Kopf frei und klar getrennt.
			# Kopf: Breite 18 px, Oberkante y=14.
			var spin := shirt.lerp(Color(0.62, 0.12, 0.18), 0.35)
			var spin_d := shirt.darkened(0.40)
			var spin_l := shirt.lerp(Color(0.82, 0.28, 0.30), 0.30)
			# vier Spinnenbeine (aus dem Rumpf, nach unten ausgestellt)
			_thick_line(img, Vector2(28, 32), Vector2(8, 42), 3.0, spin_d)
			_thick_line(img, Vector2(8, 42), Vector2(4, 56), 3.0, spin_d)
			_thick_line(img, Vector2(28, 38), Vector2(12, 52), 3.0, spin_d)
			_thick_line(img, Vector2(12, 52), Vector2(14, 62), 3.0, spin_d)
			_thick_line(img, Vector2(38, 38), Vector2(52, 52), 3.0, spin_d)
			_thick_line(img, Vector2(52, 52), Vector2(50, 62), 3.0, spin_d)
			# v1.54: rechtes Bein 3 px eingerueckt - lag mit 3 px Strichstärke
			# ueber den rechten Bildrand (x=63) und wurde abgeschnitten.
			_thick_line(img, Vector2(38, 32), Vector2(55, 44), 3.0, spin_d)
			_thick_line(img, Vector2(55, 44), Vector2(59, 56), 3.0, spin_d)
			# Hinterleib nach hinten (rechts)
			_outlined_ellipse(img, 46, 46, 8, 7, shirt, 3)
			_ellipse(img, 46, 46, 4, 3, shirt.lightened(0.12), true)
			# Rumpf (geduckt, breiter als hoch)
			_outlined_ellipse(img, 31, 42, 9, 8, shirt, 3)
			# zwei Arme
			_outlined_ellipse(img, 20, 40, 3.4, 6, spin_l, 2)
			_outlined_ellipse(img, 40, 40, 3.4, 6, spin_l, 2)
			# Kopf (frei, vom Rumpf getrennt)
			_outlined_disc(img, 31, 24, 9, spin_l, 3)
			_ellipse(img, 28, 23, 3.0, 4.0, Color(0.98, 0.98, 1.0))
			_ellipse(img, 35, 23, 3.0, 4.0, Color(0.98, 0.98, 1.0))
			_disc(img, 28, 24, 1.2, OUTLINE)
			_disc(img, 35, 24, 1.2, OUTLINE)
			# v1.68 (C9): Fuge am Rumpf, Gurt, Panzerplatten am Hinterleib, Fussspitzen.
			_rect(img, 24, 45, 14, 1, spin.darkened(0.35))           # Fuge am Rumpf
			_thick_line(img, Vector2(25.0, 39.0), Vector2(35.0, 45.0), 1.0, spin_d)   # Gurt
			_rect(img, 42, 44, 3, 1, spin.darkened(0.28))            # Plattenkante
			_rect(img, 49, 44, 3, 1, spin.darkened(0.28))
			_rect(img, 41, 48, 3, 1, shirt.lightened(0.12))          # Plattenkante (hell)
			_rect(img, 50, 48, 3, 1, shirt.lightened(0.12))
			_disc(img, 4, 56, 1.6, spin_d.darkened(0.30), true)      # Fussspitze
			_disc(img, 14, 62, 1.6, spin_d.darkened(0.30), true)
			_disc(img, 50, 62, 1.6, spin_d.darkened(0.30), true)
			_disc(img, 59, 56, 1.6, spin_d.darkened(0.30), true)
		10:
			# v1.41 (S3): ZOMBIE neu - aufrechter Gang, Kopf frei und MITTIG
			# (kein Haar-Klumpen, keine offene Schaedeldecke), Arme haengen
			# seitlich, zerrissenes Hemd, ein Bein nachgezogen.
			# Kopf: Breite 20 px, Oberkante y=13.
			var zskin := Color(0.56, 0.72, 0.42)
			var zcloth := shirt.lerp(Color(0.44, 0.42, 0.32), 0.30)
			# Beine: eines normal, eines nachgezogen (laenger, schraeg)
			_outlined_ellipse(img, 28, 52, 4.4, 8, pants, 2)
			_thick_line(img, Vector2(38, 44), Vector2(41, 56), 4.0, pants.darkened(0.20))
			_rect(img, 38, 57, 8, 3, OUTLINE)
			_rect(img, 24, 59, 8, 3, OUTLINE)
			# Arme haengen seitlich (nicht nach vorn)
			_outlined_ellipse(img, 19, 40, 3.6, 9, zskin, 2)
			_outlined_ellipse(img, 45, 40, 3.6, 9, zskin.darkened(0.10), 2)
			_disc(img, 19, 50, 3.2, zskin)
			_disc(img, 45, 50, 3.2, zskin.darkened(0.10))
			# Rumpf im zerrissenen Hemd (ausgefranste Unterkante)
			_outlined_ellipse(img, 32, 36, 12, 13, zcloth, 3)
			for k in range(5):
				_tri(img, Vector2(21 + k * 5, 44), Vector2(24 + k * 5, 44), Vector2(22 + k * 5, 50), zcloth)
			_rect(img, 27, 32, 4, 3, zskin)      # Loch im Hemd
			_rect(img, 35, 38, 5, 3, zskin)
			# Kopf: frei, mittig, ohne Haare
			_outlined_disc(img, 32, 23, 10, zskin, 3)
			_rect(img, 28, 27, 9, 1, OUTLINE)
			_px(img, 32, 26, zskin.darkened(0.3))
			# v1.68 (C10): Fadennaht am Hemd, Riemen ueber die Schulter, Narbe am Kopf,
			# Sohlenkante an den Schuhen.
			_rect(img, 22, 41, 2, 1, zcloth.darkened(0.45))          # Steppnaht
			_rect(img, 27, 41, 2, 1, zcloth.darkened(0.45))
			_rect(img, 32, 41, 2, 1, zcloth.darkened(0.45))
			_rect(img, 37, 41, 2, 1, zcloth.darkened(0.45))
			_thick_line(img, Vector2(25.0, 33.0), Vector2(37.0, 40.0), 1.0, zcloth.darkened(0.40))  # Riemen
			_rect(img, 33, 18, 1, 4, zskin.darkened(0.40))           # Narbe (Naht) am Kopf
			_rect(img, 39, 59, 6, 1, pants.darkened(0.55))           # Sohle links
			_rect(img, 25, 61, 6, 1, pants.darkened(0.55))           # Sohle rechts
		11:
			# v1.41 (N5): EISENKARDINAL / Templer - weisse Surcoate in Spielerfarbe,
			# rotes Wappen, Kettenkapuze, Streitkolben.
			img.blit_rect(GenConcepts._make_concept({
				"cloth": shirt, "legs_col": pants, "metal": Color(0.72, 0.74, 0.80),
				"accent": Color(0.78, 0.12, 0.14), "face": "human", "gear": ("none" if bare_head else "hood"),
				"torso": "plate", "shoulder": "pads", "weapon": ("none" if noweapon else "mace"), "legs": "normal"}).get_image(),
				Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		12:
			# v1.41 (N5): ONI-FELDHERR / Blauer Oni - Maske mit Hauern, Platte,
			# Stachelschultern, breiter Stand, keine Waffe (Klauen).
			img.blit_rect(GenConcepts._make_concept({
				"cloth": shirt, "legs_col": pants, "metal": Color(0.56, 0.66, 0.86),
				"accent": Color(0.34, 0.56, 0.86), "face": "oni", "gear": ("none" if bare_head else "horns"),
				"torso": "plate", "shoulder": "spikes", "weapon": "none", "legs": "wide"}).get_image(),
				Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		13:
			# v1.41 (N5): EWIGER HERRSCHER / Anubis-Priester - Schakelkopf,
			# dunkle Robe, goldener Stab.
			img.blit_rect(GenConcepts._make_concept({
				"cloth": shirt, "legs_col": pants, "metal": Color(0.90, 0.75, 0.25),
				"accent": Color(0.55, 0.88, 1.0), "skin": Color(0.32, 0.30, 0.38), "face": "grim", "gear": "anubis",
				"torso": "robe", "weapon": ("none" if noweapon else "staff"), "legs": "robe"}).get_image(),
				Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		14:
			# v1.41 (N5): KAPITAEN ROST / Klassisch - Dreispitz, Umhang, Saeber.
			img.blit_rect(GenConcepts._make_concept({
				"cloth": shirt, "legs_col": pants, "metal": Color(0.80, 0.83, 0.88),
				"accent": Color(0.92, 0.75, 0.20), "face": "human", "gear": ("none" if bare_head else "tricorn"),
				"torso": "normal", "cloak": true, "weapon": ("none" if noweapon else "sabre"), "legs": "normal"}).get_image(),
				Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		15:
			# v1.41 (N5): FROSTBEIL / Fellkapuze - Fellkragen, Eisaxt, breiter Stand.
			img.blit_rect(GenConcepts._make_concept({
				"cloth": shirt, "legs_col": pants, "metal": Color(0.82, 0.86, 0.90),
				"accent": Color(0.55, 0.80, 1.0), "face": "human", "gear": ("none" if bare_head else "hood"),
				"torso": "plate", "shoulder": "fur", "weapon": ("none" if noweapon else "axe"), "legs": "wide"}).get_image(),
				Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		16:
			# v1.41 (N5): GRINSER / Joker-Maske - weiss geschminkt, gruenes
			# Grinsen, Robe, Spielkarten.
			img.blit_rect(GenConcepts._make_concept({
				"cloth": shirt, "legs_col": pants, "metal": Color(0.10, 0.85, 0.35),
				"accent": Color(0.10, 0.85, 0.35), "face": "paint", "gear": "none",
				"torso": "robe", "weapon": ("none" if noweapon else "cards"), "legs": "robe"}).get_image(),
				Rect2i(0, 0, 64, 64), Vector2i(0, 0))
		17, 18, 19:
			# v1.64 (Skin-Redesign nach Recherche, SPEC_SKINS_V164):
			#  - Silhouette zuerst: jede Variante hat eine ANDERE Formensprache
			#    (17 eckig/breit, 18 schmal/dreieckig, 19 rund).
			#  - Wert vor Farbton: 17 hell, 18 fast schwarz, 19 mittel - die drei
			#    lesen sich auch in Graustufen auseinander.
			#  - 3 Shades je Material (Basis, Schatten, Licht), Licht von links oben.
			#  - Ein Signatur-Detail mit dem hoechsten Kontrast, das in der
			#    schwarzen Silhouette bleibt (Fahne bei 17, Klingen bei 18, Blitz bei 19).
			var base_c := Color(0.76, 0.82, 0.64)     # 17 Panzerschild (hell)
			var dark_c := Color(0.58, 0.64, 0.47)
			var licht_c := Color(0.89, 0.93, 0.80)
			var akzent_c := Color(0.84, 0.23, 0.19)   # rotes Stirnband
			var auge_c := Color(0.16, 0.14, 0.10)
			var leder_c := Color(0.42, 0.36, 0.28)
			if idx == 18:
				base_c = Color(0.16, 0.14, 0.22)     # Schattenklinge (fast schwarz)
				dark_c = Color(0.09, 0.08, 0.13)
				licht_c = Color(0.26, 0.23, 0.34)
				akzent_c = Color(0.56, 0.18, 0.43)
				auge_c = Color(0.94, 0.48, 1.00)
				leder_c = Color(0.10, 0.09, 0.14)
			elif idx == 19:
				base_c = Color(0.18, 0.51, 0.56)     # Sturm-Panzer (mittel)
				dark_c = Color(0.11, 0.34, 0.38)
				licht_c = Color(0.35, 0.72, 0.76)
				akzent_c = Color(0.94, 0.77, 0.20)   # goldener Blitz
				auge_c = Color(0.66, 0.94, 1.00)
				leder_c = Color(0.09, 0.28, 0.32)
			if idx == 17:
				# --- 17 PANZERSCHILD: ECKIG (Rechteck-Koerper, quadratische Stiefel)
				# Formensprache "Quadrat" = schwer und stabil. Die Silhouette ist
				# bewusst KEIN Ei - sonst ist sie von 19 nicht zu trennen.
				_rect(img, 21, 43, 10, 12, OUTLINE)
				_rect(img, 22, 44, 8, 10, leder_c)
				_rect(img, 33, 43, 10, 12, OUTLINE)
				_rect(img, 34, 44, 8, 10, leder_c)
				# rechteckiger Torso
				_rect(img, 16, 26, 33, 21, OUTLINE)
				_rect(img, 18, 28, 29, 17, base_c)
				# Brustplatte + zwei Baender (blockig, keine Zacken)
				_rect(img, 18, 29, 29, 4, base_c.lightened(0.10))
				_rect(img, 18, 35, 29, 3, dark_c)
				_rect(img, 18, 41, 29, 3, dark_c)
				# grosse Schulterplatte links, MIT dem Torso verbunden
				_rect(img, 8, 26, 13, 14, OUTLINE)
				_rect(img, 9, 27, 11, 12, dark_c)
				_rect(img, 9, 27, 11, 2, base_c)
				# rechte Schulterplatte kleiner (Asymmetrie = starke Silhouette)
				_rect(img, 46, 27, 9, 10, OUTLINE)
				_rect(img, 47, 28, 7, 8, dark_c)
				# Arm zur Waffe (vorher schwebte die Waffe)
				_thick_line(img, Vector2(52.0, 33.0), Vector2(57.0, 35.0), 3.0, OUTLINE)
				_thick_line(img, Vector2(52.0, 33.0), Vector2(57.0, 35.0), 1.8, dark_c)
				# Kopf, Stirnband mit breiter Fahne
				if bare_head:
					_outlined_disc(img, 32, 19, 10, Color(0.95, 0.75, 0.55), 3)
					_rect(img, 22, 15, 20, 4, akzent_c)
				else:
					_outlined_disc(img, 32, 19, 10, licht_c, 3)
					_rect(img, 21, 14, 22, 5, OUTLINE)
					_rect(img, 22, 15, 20, 3, akzent_c)
					_rect(img, 22, 16, 20, 1, akzent_c.lightened(0.25))
					# Fahne: breites Dreieck, im Raster gefuellt (kein Draht)
					_tri(img, Vector2(22, 18), Vector2(9, 30), Vector2(23, 27), OUTLINE)
					_tri(img, Vector2(22, 19), Vector2(11, 29), Vector2(22, 26), akzent_c)
				_rect(img, 27, 21, 3, 2, auge_c)
				_rect(img, 35, 21, 3, 2, auge_c)
				GenCharacters._eye_last = [Vector2(28, 22), Vector2(36, 22)]
				if not noweapon:
					_rect(img, 40, 33, 19, 6, OUTLINE)
					_rect(img, 41, 34, 17, 4, Color(0.30, 0.31, 0.36))
					_rect(img, 41, 34, 17, 1, Color(0.52, 0.54, 0.60))
			elif idx == 18:
				# --- 18 SCHATTENKLINGE: DREIECK / X (Klingen kreuzen hinter dem Koerper)
				_rect(img, 27, 44, 5, 11, OUTLINE)
				_rect(img, 28, 45, 3, 9, leder_c)
				_rect(img, 33, 44, 5, 11, OUTLINE)
				_rect(img, 34, 45, 3, 9, leder_c)
				_thick_line(img, Vector2(44.0, 45.0), Vector2(58.0, 16.0), 2.6, OUTLINE)
				_thick_line(img, Vector2(44.0, 45.0), Vector2(58.0, 16.0), 1.6, Color(0.72, 0.76, 0.86))
				_thick_line(img, Vector2(20.0, 45.0), Vector2(6.0, 20.0), 2.6, OUTLINE)
				_thick_line(img, Vector2(20.0, 45.0), Vector2(6.0, 20.0), 1.6, Color(0.72, 0.76, 0.86))
				_outlined_ellipse(img, 32, 36, 10, 13, base_c, 3)
				_ellipse(img, 29, 34, 5, 9, licht_c)
				_rect(img, 26, 29, 13, 3, akzent_c)
				# Arm zur Waffe
				_thick_line(img, Vector2(41.0, 34.0), Vector2(43.0, 36.0), 3.0, OUTLINE)
				_thick_line(img, Vector2(41.0, 34.0), Vector2(43.0, 36.0), 1.8, base_c)
				if bare_head:
					_outlined_disc(img, 32, 20, 10, Color(0.92, 0.74, 0.56), 3)
					_rect(img, 24, 20, 17, 3, akzent_c)
				else:
					_outlined_disc(img, 32, 20, 10, base_c, 3)
					_tri(img, Vector2(40, 16), Vector2(57, 20), Vector2(40, 27), OUTLINE)
					_tri(img, Vector2(41, 17), Vector2(54, 20), Vector2(41, 26), base_c)
					_rect(img, 23, 18, 19, 4, dark_c)
				_rect(img, 27, 21, 4, 2, auge_c)
				_rect(img, 34, 21, 4, 2, auge_c)
				GenCharacters._eye_last = [Vector2(29, 22), Vector2(36, 22)]
				if not noweapon:
					_rect(img, 40, 33, 17, 5, OUTLINE)
					_rect(img, 41, 34, 15, 3, Color(0.58, 0.62, 0.72))
			else:
				# --- 19 STURM-PANZER: RUND + Trapez (Rock aus zwei Platten)
				_rect(img, 25, 45, 6, 9, OUTLINE)
				_rect(img, 26, 46, 4, 7, dark_c)
				_rect(img, 33, 45, 6, 9, OUTLINE)
				_rect(img, 34, 46, 4, 7, dark_c)
				# Trapez-Rock: breiter Fuss, damit die Silhouette nicht das Ei ist
				_tri(img, Vector2(18, 40), Vector2(46, 40), Vector2(52, 53), OUTLINE)
				_tri(img, Vector2(18, 40), Vector2(52, 53), Vector2(12, 53), OUTLINE)
				_tri(img, Vector2(20, 41), Vector2(44, 41), Vector2(49, 51), dark_c)
				_tri(img, Vector2(20, 41), Vector2(49, 51), Vector2(15, 51), dark_c)
				_outlined_ellipse(img, 32, 33, 12, 11, base_c, 3)
				_ellipse(img, 32, 36, 8, 6, licht_c)
				_thick_line(img, Vector2(24.0, 26.0), Vector2(31.0, 31.0), 2.0, akzent_c)
				_thick_line(img, Vector2(31.0, 31.0), Vector2(25.0, 34.0), 2.0, akzent_c)
				_thick_line(img, Vector2(25.0, 34.0), Vector2(31.0, 39.0), 2.0, akzent_c)
				# runde Schultergeneratoren, mit Goldrand
				_outlined_disc(img, 17, 29, 6.0, licht_c, 2)
				_ellipse(img, 17, 25, 5.0, 1.6, akzent_c)
				_outlined_disc(img, 47, 29, 6.0, licht_c, 2)
				_ellipse(img, 47, 25, 5.0, 1.6, akzent_c)
				_thick_line(img, Vector2(52.0, 32.0), Vector2(57.0, 35.0), 3.0, OUTLINE)
				_thick_line(img, Vector2(52.0, 32.0), Vector2(57.0, 35.0), 1.8, dark_c)
				if bare_head:
					_outlined_disc(img, 32, 19, 10, Color(0.95, 0.77, 0.58), 3)
					_rect(img, 23, 15, 18, 3, akzent_c)
				else:
					_outlined_disc(img, 32, 19, 10, base_c, 3)
					_ellipse(img, 32, 15, 9, 4, licht_c)
					_rect(img, 22, 14, 20, 4, OUTLINE)
					_rect(img, 23, 15, 18, 2, akzent_c)
				_rect(img, 27, 20, 3, 3, auge_c)
				_rect(img, 35, 20, 3, 3, auge_c)
				GenCharacters._eye_last = [Vector2(28, 21), Vector2(36, 21)]
				if not noweapon:
					_rect(img, 40, 33, 18, 6, OUTLINE)
					_rect(img, 41, 34, 16, 4, Color(0.30, 0.34, 0.40))
					_rect(img, 41, 34, 16, 1, Color(0.50, 0.55, 0.62))
		_:
			_outlined_ellipse(img, 32, 36, 12, 14, shirt, 3)
			_outlined_ellipse(img, 26, 47, 4, 8, pants, 2)
			_outlined_ellipse(img, 38, 47, 4, 8, pants, 2)
			_outlined_disc(img, 32, 22, 10, skin, 3)
			_ellipse(img, 32, 16, 11, 6, hair, true)
			_rect(img, 40, 28, 20, 8, OUTLINE)
			_rect(img, 41, 29, 18, 6, gun)
			_rect(img, 55, 27, 5, 10, OUTLINE)
			_rect(img, 56, 28, 3, 8, gun)
			# v1.68 (C0): Brustnaht, Riemen quer ueber die Brust, Sohlenkante, Haaransatz.
			_rect(img, 23, 33, 17, 1, shirt.darkened(0.35))          # Fuge ueber der Brust
			_thick_line(img, Vector2(25.0, 29.0), Vector2(39.0, 39.0), 1.0, shirt.darkened(0.45))  # Riemen
			_rect(img, 25, 54, 3, 1, pants.darkened(0.55))           # Sohle links
			_rect(img, 37, 54, 3, 1, pants.darkened(0.55))           # Sohle rechts
			_rect(img, 27, 20, 3, 1, hair.darkened(0.35))            # Haaransatz links
			_rect(img, 35, 20, 3, 1, hair.darkened(0.35))            # Haaransatz rechts
	# v1.41 (S3b): Gesichter und Koerper-Shading vor der Hut-Montage
	GenCharacters._face_pass(img, idx)
	# v1.61: Konzept-Skins (11-16) zeichnen ihr Gesicht in GenConcepts._face.
	if idx >= 11 and idx <= 16 and GenConcepts.LAST_EYES.size() == 2:
		GenCharacters._eye_last = GenConcepts.LAST_EYES.duplicate()
	GenCharacters._shade_body(img, shirt, pants)
	if GenCharacters._eye_last.size() == 2:
		GenCharacters.EYE_REG[idx] = GenCharacters._eye_last.duplicate()
	_rig_body_cache[key] = img.duplicate()
	return img

