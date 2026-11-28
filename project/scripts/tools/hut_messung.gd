extends SceneTree

# hut_messung.gd - v1.80 (D)
# Nutzerbefund: "Die Skins sind teilweise immer noch mit den Hueten verbuggt."
# 20 Rigs x 25 Huete sind 500 Kombinationen - die kann man nicht ansehen.
# Dieses Werkzeug MISST stattdessen: fuer jede Kombi wird der Hut vom Koerper
# getrennt gezeichnet und die Unterkante des Hutes gegen die Oberkante des
# Kopfes gehalten. Schwebt der Hut oder steckt er im Kopf, ist die Kombi kaputt.
#
# Aufruf:  ./Godot.exe --headless --path project --script scripts/tools/hut_messung.gd

const TOLERANZ_SCHWEBEN := 6.0     # unveraendert streng
const TOLERANZ_EINSINKEN := 8.0   # px Ueberdeckung mehr als normal = steckt drin
# v1.80: Diese drei "Huete" sind keine Kopfbedeckungen. Rucksack und
# Schulterplatten sitzen am Koerper, die Drohne schwebt daneben - ein Vergleich
# gegen die Kopfoberkante ist bei ihnen sinnlos und wuerde 60 Falschmeldungen
# erzeugen (gemessen: genau diese drei ueber alle 20 Rigs).
const KOERPER_DEKO := [15, 16, 21, 22]   # 15=ABZEICHEN: FIXED_HAT, Anstecker am Kragen


func _init() -> void:
	print("[HUT180][START] messung=true")
	var gc = load("res://scripts/texture/gen_characters.gd")
	var td = load("res://scripts/texture/tex_draw.gd")
	var rigs: Array = td.RIG_NAMES
	var huete: Array = td.HAT_NAMES
	print("[HUT180][UMFANG] rigs=%d huete=%d kombis=%d" % [
		rigs.size(), huete.size(), rigs.size() * huete.size()])

	var kaputt: Array = []
	var geprueft: int = 0
	var deko: int = 0
	var fehlt: Array = []
	var fehlt_pro_rig: Array = []
	# Referenz: wie viel Luft liegt bei Rig 0 im Mittel? Alles, was deutlich
	# davon abweicht, ist ein Kandidat.
	var abst_werte: Array = []
	var zeilen: Array = []

	for r in range(rigs.size()):
		var farbe: Dictionary = td.PLAYER_COLORS[0]
		# Koerper ohne Hut
		var ohne = gc._make_player_rig(r, farbe["shirt"], farbe["pants"], 0, true)
		var img_ohne: Image = ohne.get_image()
		var kopf_oben: int = _oberste_zeile(img_ohne, 1, 63)
		# v1.80: die Zahlen, mit denen _hat_place() rechnet, mitprotokollieren -
		# ohne sie ist jede Korrektur Raten.
		if r in [3, 5, 7, 8, 12]:
			var hd: Dictionary = gc._head_metrics(img_ohne, r)
			print("[HUT180][KOPF] rig=%d top=%.1f eye_top=%.1f w=%.1f cx=%.1f sil_top=%.1f" % [
				r, float(hd.get("top", -1.0)), float(hd.get("eye_top", -1.0)),
				float(hd.get("w", -1.0)), float(hd.get("cx", -1.0)),
				float(hd.get("sil_top", -1.0))])
		for h in range(1, huete.size()):
			var mit = gc._make_player_rig(r, farbe["shirt"], farbe["pants"], h, true)
			var img_mit: Image = mit.get_image()
			# Hut-Pixel = Pixel, die im Bild MIT Hut dazugekommen sind
			var hut_unten: int = _hut_unterkante(img_ohne, img_mit)
			if hut_unten < 0:
				if r == 0:
					fehlt.append(h)
				continue
			if KOERPER_DEKO.has(h):
				deko += 1
				continue
			geprueft += 1
			var abst: float = float(hut_unten - kopf_oben)
			# horizontaler Schwerpunkt des Hutes gegen die Kopfmitte
			var dx: float = _hut_mitte_x(img_ohne, img_mit) - float(_kopf_mitte_x(img_ohne))
			abst_werte.append(abst)
			zeilen.append([r, h, abst, kopf_oben, hut_unten, dx])
		if fehlt_pro_rig.size() > 0:
			pass

	# Mittelwert und Streuung als Bezugsgroesse
	var summe: float = 0.0
	for a in abst_werte:
		summe += float(a)
	var mittel: float = summe / maxf(1.0, float(abst_werte.size()))
	var var_ := 0.0
	for a in abst_werte:
		var_ += pow(float(a) - mittel, 2.0)
	var streuung: float = sqrt(var_ / maxf(1.0, float(abst_werte.size())))
	print("[HUT180][MITTE] kombis=%d mittel_px=%.2f streuung=%.2f" % [geprueft, mittel, streuung])

	for z in zeilen:
		var r: int = int(z[0])
		var h: int = int(z[1])
		var abst: float = float(z[2])
		var diff: float = abst - mittel
		var status: String = "ok"
		if diff > TOLERANZ_SCHWEBEN:
			status = "zu_tief"
		elif diff < -TOLERANZ_EINSINKEN:
			status = "schwebt"
		if status != "ok":
			kaputt.append({"rig": r, "rig_name": str(rigs[r]), "hut": h,
				"hut_name": str(huete[h]), "abstand": abst, "diff": diff, "status": status})
			print("[HUT180][KAPUTT] rig=%d (%s) hut=%d (%s) abstand=%.1f diff=%+.1f dx=%+.1f status=%s" % [
				r, str(rigs[r]), h, str(huete[h]), abst, diff, float(z[5]), status])

	if fehlt.size() > 0:
		print("[HUT180][FEHLT] huete ohne jede Zeichnung auf rig0: %s" % str(fehlt))
	print("[HUT180][SUM] geprueft=%d kaputt=%d schwebt=%d steckt=%d koerperdeko_ausgenommen=%d" % [
		geprueft, kaputt.size(),
		kaputt.filter(func(k): return str(k["status"]) == "schwebt").size(),
		kaputt.filter(func(k): return str(k["status"]) == "steckt").size(), deko])
	quit()


func _hut_mitte_x(ohne: Image, mit: Image) -> float:
	var summe: float = 0.0
	var n: int = 0
	for y in range(mini(ohne.get_height(), mit.get_height())):
		for x in range(mini(ohne.get_width(), mit.get_width())):
			if mit.get_pixel(x, y).a > 0.15 and ohne.get_pixel(x, y).a <= 0.15:
				summe += float(x)
				n += 1
	return summe / maxf(1.0, float(n))


func _kopf_mitte_x(img: Image) -> float:
	# Kopfbereich ist die oberste zusammenhaengende Flaeche - hier genuegt der
	# Schwerpunkt der obersten 12 Pixelzeilen.
	var summe: float = 0.0
	var n: int = 0
	for y in range(0, mini(12, img.get_height())):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a > 0.15:
				summe += float(x)
				n += 1
	return summe / maxf(1.0, float(n))


func _oberste_zeile(img: Image, x0: int, x1: int) -> int:
	# oberste Zeile mit einem deckenden Pixel im Kopfbereich
	for y in range(img.get_height()):
		for x in range(x0, mini(x1, img.get_width())):
			if img.get_pixel(x, y).a > 0.15:
				return y
	return -1


func _hut_unterkante(ohne: Image, mit: Image) -> int:
	# Unterste Zeile, in der das Bild MIT Hut einen Pixel hat, den das Bild OHNE
	# nicht hat. Das ist die Auflagekante des Hutes.
	var unten: int = -1
	for y in range(mini(ohne.get_height(), mit.get_height())):
		for x in range(mini(ohne.get_width(), mit.get_width())):
			var a: Color = mit.get_pixel(x, y)
			var b: Color = ohne.get_pixel(x, y)
			if a.a > 0.15 and b.a <= 0.15:
				unten = y
	return unten
