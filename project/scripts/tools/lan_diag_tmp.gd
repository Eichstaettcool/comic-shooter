extends Node
# Diagnose-Harness. Aktiv nur mit COMIC_LANTEST=<mode>.
#
#   ringe   -> Kontaktblatt der Skin/Ring-Texturen (alt)
#   chest   -> Kisten-Reveal echt rendern und als PNG sichern
#              (D1-Beleg: geschlossen / Deckel auf mit Spitzen / Reveal)
#   spikes  -> nur die Spitzen-Texturen als Blatt sichern
#
# Screenshots landen in C:/Users/vince/Games/comic-shooter/screenshots/.

var t := 0.0
var done := false
var gm: Node = null
var mode := ""

const SHOT_DIR := "C:/Users/vince/Games/comic-shooter/screenshots/"
const WM = preload("res://scripts/wheel_machine.gd")



const MASTER_CEILING_DB_176 := -0.5

func start(g: Node) -> void:
	gm = g
	mode = OS.get_environment("COMIC_LANTEST")
	print("[DIAG] start mode=%s" % mode)
	set_process(true)
	_run()


func _run() -> void:
	# v1.88: NIE mehr neue Modi hier einkleben. Neuer Modus = eine neue Datei
	# res://scripts/tools/diag/diag_<modus>.gd (Interface: start(gm), ruft
	# selbst get_tree().quit()). Dieser Block verlinkt sie nur.
	# Siehe scripts/tools/diag/README.md.
	# v1.88 (A2): Modus -> Gruppen-Modul (checks = 15x-18x-Prueflaeufe).
	var gruppen: Dictionary = {
		"ach163": "checks",
		"achcheck163": "checks",
		"bal151": "checks",
		"balbot": "checks",
		"balmodel": "checks",
		"balshot": "checks",
		"baltab": "checks",
		"biom163": "checks",
		"bosshp163": "checks",
		"chestbuy152": "checks",
		"chestepic": "checks",
		"chestfx1": "checks",
		"chestfx2": "checks",
		"chestfx3": "checks",
		"chestkauf162": "checks",
		"chestmov1": "checks",
		"chestmov2": "checks",
		"chestmov3": "checks",
		"chestshop152": "checks",
		"chesttouch": "checks",
		"chesttouch2": "checks",
		"chestvar": "checks",
		"collcross162": "checks",
		"econ162": "checks",
		"gold163": "checks",
		"goldmedian162": "checks",
		"goldrun162": "checks",
		"hatfit155": "checks",
		"hatgate": "checks",
		"hatmatrix": "checks",
		"hatsheet154": "checks",
		"lanhost": "checks",
		"mapkauf162": "checks",
		"profilecheck162": "checks",
		"profreset162": "checks",
		"prop168": "checks",
		"result162": "checks",
		"rundenshop151": "checks",
		"seasfix": "checks",
		"shoppreis162": "checks",
		"shots158": "checks",
		"skin163": "checks",
		"skin164": "checks",
		"skin168": "checks",
		"skindump168": "checks",
		"welt168": "checks",
		"wheel163": "checks",
		"xp162": "checks",
		"xp163": "checks",
		"ab180": "checks18",
		"boden180": "checks18",
		"boden188": "checks18",
		"bombe178": "checks18",
		"boot178": "checks18",
		"boss182": "checks18",
		"couch183": "checks18",
		"couch186": "checks18",
		"lobbyui": "checks18",
		"lobbylogic": "checks18",
		"lobbysync": "checks18",
		"disco188": "checks18",
		"en177": "checks18",
		"endlos185": "checks18",
		"gear180": "checks18",
		"handyshop184": "checks18",
		"handyshopbild184": "checks18",
		"hud177": "checks18",
		"kachel177": "checks18",
		"lb185": "checks18",
		"maps177": "checks18",
		"monster178": "checks18",
		"mpfigur183": "checks18",
		"mpgegner183": "checks18",
		"mplast183": "checks18",
		"mptest183": "checks18",
		"musik182": "checks18",
		"neustart188": "checks18",
		"solo196": "checks18",
		"orte178": "checks18",
		"rolle183": "checks18",
		"saison180": "checks18",
		"shop184": "checks18",
		"shopreg184": "checks18",
		"shopreg185": "checks18",
		"uiblatt": "checks18",
		"veg182": "checks18",
		"vegi188": "checks18",
		"vis188": "checks18",
		"volt180": "checks18",
		"volt182": "checks18",
		"wandkarte183": "checks18",
		"audit143": "alt141",
		"biom142": "alt141",
		"chal144": "alt141",
		"chest144": "alt141",
		"concepts": "alt141",
		"dbg144": "alt141",
		"hand142": "alt141",
		"hat142": "alt141",
		"hatcmp144": "alt141",
		"leichtrun": "alt141",
		"load142": "alt141",
		"map142": "alt141",
		"migr141": "alt141",
		"mksetup": "alt141",
		"musik142": "alt141",
		"pause142": "alt141",
		"pruef143": "alt141",
		"runde142": "alt141",
		"shop144": "alt141",
		"skinsbig": "alt141",
		"tap143": "alt141",
		"trank142": "alt141",
		"ui142": "alt141",
		"walk143": "alt141",
		"wasser143": "alt141",
		"wpn142": "alt141",
		"audio171": "c148",
		"audiotest": "c148",
		"bootmenu171": "c148",
		"chal148": "c148",
		"chal170": "c148",
		"coll_scroll148": "c148",
		"crates": "c148",
		"grad170": "c148",
		"icon146c": "c148",
		"info148": "c148",
		"lang171": "c148",
		"level171": "c148",
		"load171": "c148",
		"proffix171": "c148",
		"shadow173": "c148",
		"shop148": "c148",
		"upg148": "c148",
		"v148shot": "c148",
		"v148ui": "c148",
		"v148winter": "c148",
		"wheel148": "c148",
		"wheel170": "c148",
		"chalicons": "c148",
		"boss141": "tex",
		"bossbanner": "tex",
		"bossperf": "tex",
		"bossrun": "tex",
		"char": "tex",
		"chestskip": "tex",
		"cheststrip": "tex",
		"coll": "tex",
		"coll2": "tex",
		"dcheck": "tex",
		"hatfit": "tex",
		"hatsheet": "tex",
		"hatsheets": "tex",
		"headmeas": "tex",
		"iou": "tex",
		"lang": "tex",
		"loc141": "tex",
		"loc2": "tex",
		"menu141": "tex",
		"modecheck": "tex",
		"monbehave": "tex",
		"monperf": "tex",
		"monsheet": "tex",
		"rigsheet": "tex",
		"roundecon": "tex",
		"roundperf": "tex",
		"roundrun": "tex",
		"rounds": "tex",
		"shop141": "tex",
		"skin141": "tex",
		"stats141": "tex",
		"ringe": "rest",
		"spikes": "rest",
		"chest": "rest",
		"slot": "rest",
		"downed": "rest",
		"snd": "rest",
		"chestfull": "rest",
		"chestseq": "rest",
		"dur10": "rest",
		"upg": "rest",
		"mini": "rest",
		"shop": "rest",
		"seasons": "rest",
		"wpn": "rest",
		"wpn2": "rest",
		"perf": "rest",
		"load145": "rest",
		"chest161": "rest",
		"chest145": "rest",
		"hat146": "rest",
		"musik146": "rest",
		"icon145": "rest",
		"chal_run145": "rest",
		"scroll146": "rest",
		"chal_run146": "rest",
		"icon146": "rest",
		"icon146b": "rest",
		"bosscadence": "rest",
		"rig146": "rest",
		"set146": "rest",
		"name146": "rest",
		"wheel145": "rest",
		"snd145": "rest",
		"karte144": "rest",
		"mprobe144": "rest",
		"hit50": "rest",
		"seasons172": "rest",
		"licht174": "rest",
		"hell174": "rest",
		"tint174": "rest",
		"effekt174": "rest",
		"fade174": "rest",
		"fx174": "rest",
		"overlay173": "rest",
		"audio173": "rest",
		"lb173": "rest",
		"lb172": "rest",
	}
	var pfad: String = "res://scripts/tools/diag/diag_%s.gd" % mode
	if gruppen.has(mode):
		pfad = "res://scripts/tools/diag/diag_%s.gd" % gruppen[mode]
		print("[DIAG][GRUPPE] modus=%s datei=%s" % [mode, pfad])
		if ResourceLoader.exists(pfad):
			var gsk = load(pfad)
			if gsk != null:
				var ginst = gsk.new()
				add_child(ginst)
				ginst.call("start", gm, mode)
				return
	if ResourceLoader.exists(pfad):
		var sk = load(pfad)
		if sk != null:
			var inst = sk.new()
			add_child(inst)
			print("[DIAG][LINK] modus=%s datei=%s" % [mode, pfad])
			inst.call("start", gm)
			return


	# ---------------------------------------------------------------
	# v1.39 — Messnetz
	#   hatsheet -> M1: 29 Huete x 4 Rigs (Standard/Alien/Roboter/Wikinger)
	#   rigsheet -> M2: alle 25 Skins in Standardfarbe, ohne Hut
	#   iou      -> M3: Silhouetten-IoU aller Skin-Paare -> tools/rig_iou.md
	#   coll     -> M4: interaktiver Weg der Sammlung (Menue -> Kachel)
	# ---------------------------------------------------------------





	# v1.39 B2/B4: Skip-Beleg. COMIC_CHEST_SKIP=0 laesst die Animation durchlaufen.

	# v1.39 B5: Laufband-Inhalt muss bei jeder Oeffnung neu gewuerfelt sein.

	# v1.39 C: Kopfform je Rig messen und Hut-Sitz pruefen


	# v1.39 C2/C3/C4: Beleg-Kontaktblaetter (Kappe x 25, Alien, Roboter/Mars)

	# v1.40: Runden-Tabelle + kompletter Durchlauf des RUNDEN-Modus





	# v1.39 D: Migration, Verdrahtung, Debug-Unlock pruefen


















	# ---------------------------------------------------------------
	# v1.41 — Belege fuer F2 (Startseite), F3 (Shop-Symbole), F4 (Stats im Spiel)
	# ---------------------------------------------------------------























	# ---- v1.63/v1.64/v1.67: Modi dieser Spec ----
	# v1.62 A: Ketten-Kreuz in der Sammlung (Kontaktblatt + echte Seite)
	# v1.62 E/B: Wirtschaftspruefung + Formel-Stichproben
	# v1.62 C: XP, Level-Up-Schleife, Migration, Neustart
	# v1.62 D: Kartenpreise + Gate raus (mit Seitenbild)
	# v1.62: Shop-Preise als Bild (Diamanten)
	# v1.62: Dev-Profil auf den bekannten Stand zuruecksetzen
	# v1.62 E: Kisten mit Diamanten kaufen (echter Shop-Pfad)
	# v1.62 B5: Ergebnis-Fenster mit Gold + Level-Up
	# v1.62 B1/B4: Median aus drei Runden-Laeufen
	# v1.62 B1/B4/B5: echter Runden-Lauf je Stufe, Ergebnis-Fenster
	# v1.56 A1: Modell-Tabelle 3 Modi x 4 Stufen (Single Source of Truth)

	# v1.69 (A1): Tabellen-Dump fuer den schnellen Simulator (tools/bal_sim.py)
	# v1.70 (C): Grad-Wahl nur auf der Startseite
	# v1.70 (D): Preisrad - Tabelle, Simulation, Anzeige-Zuordnung
	# v1.70 (C1/C2): Musik - nie doppelt, Reihe im Endlos-Modus
	# v1.71 (A1): Grad-Knopf in beiden Sprachen
	# v1.71 (B1): Track-Dump + Klangmessung
	# v1.71 (D): Level-Up pendent + Abholung + Animation
	# v1.71 (E1): drei Ladescreen-Designs
	# v1.71 (E3): Menue-Rundgang - darf keine Ladescreens ausloesen
	# v1.71: Profil-Restaurierung nach Messlaeufen
	# v1.70 (A2/A3): Aufgaben-Seite + Belohnungs-Animation
	# v1.70 (A1): Kontaktblatt aller Aufgaben-Icons
	# v1.69 (B1): Kisten-Zaehlung je Modus (Bug RUNDEN-Modus)
	# v1.56 D1: Kiting-Bot (Anfaenger/Erfahren) spielt echte Laeufe

















	# v1.72 (A2): 50 Kontakttreffer, Sprungmessung je Frame
	# v1.72 (A1): 10 Saisonwechsel im Dschungel + Kontaktblatt

	# v1.76: Licht A/B - aus / nur Ambient / Ambient+Sonne, mit Richtungsmessung
	# v1.75: Stufenblatt der Prop-Helligkeit (welche Stufe will der Nutzer?)
	# v1.74 (F): Prop-Helligkeit je Biom/Saison (Baeume/Objekte zu dunkel)
	# v1.74 (C/D/E): Heilung, Bombe, Freeze - echter Pfad, Frame-Folgen
	# v1.74 (A4): Uebergangs-Schleier im pausierten Baum (Vorher/Nachher)
	# v1.74 (B): die drei Shader-Varianten in derselben Szene abbilden
	# v1.74 (A): Overlay-/Schleier-Recon - was liegt ueber dem Boden?
	# v1.73 (A/B/C): Schatten, Raster, Schleier als Beleg
	# v1.73 (D): Lautstaerke messen (headless ok)
	# v1.73 (E): Leaderboard live (ntfy/PlayFab) - Abgabe + Abruf + Seite
	# v1.72 (A3): Leaderboard - echter Run-Ende-Pfad, Abgabe, Seite, Screenshot

	# v1.77: Belege fuer Jungle-Aus, Kacheln, Waffen-HUD, Englisch, Rundenzahl
	# v1.82 (C): Boden-Deko zaehlen - Beweis fuer den Blumen-/Bueschel-Fix
	# v1.82 (A): Volt-Generatoren, Schalter und Blackout pruefen
	# v1.82 (D): Musikreihe und Boss-Rueckkehr pruefen (ohne Gehoer)
	# v1.82 (B): Phase-2-Muster je Biom durchlaufen lassen
	# v1.83 (Couch): Bildschirm-Rolle ohne lokalen Spieler
	# v1.83 (Couch): Rollen-Screen + Uebergang in die Lobby
	# v1.83 (Couch): Karte in die Kollisionsliste des neuen Kerns uebersetzen
	# v1.83: MpNet-Messstand (Handshake, Snapshots, Ereignisse, Reconnect)
	# v1.83: echte Spielfigur auf dem neuen Kern
	# v1.83: Gegner-Puppen und Delta auf dem Handy
	# v1.83: Lastmessung - 30 bewegte Gegner
	# v1.84 (S1-S5): Handy-Shop - Kauf je Sitz, Deckung, Konflikt, Schutz
	# v1.84 (S1/S2): Handy sieht den Satz des eigenen Sitzes und kauft per Ereignis
	# v1.84 (S2): Layoutbeleg des Handy-Shops
	# v1.84: Regression - Runden-Shop ohne neuen Kern pausiert weiter
	# v1.85 (C1): Panel-Kauf laeuft ueber RoundsShop
	# v1.85 (E1/E2): Endlos-Muenzen und Karten-Shop
	# v1.88: Bodenbild je Biom
	# v1.88 (P2): UDP-Anzeige / Geraeteliste
	# v1.88: Boden-Deko je Biom zaehlen
	# v1.88 (P1): Tod -> Neustart
	# v1.88 (P0): Kontaktblatt der Controller-HUD-Zustaende
	# v1.88 (B188-7/8/9): Visueller In-Game-Nachweis der Nutzer-Fixes (Fenster)
	# v1.86: echter Couch-Startpfad (nur Kern)
	# v1.85 (L1): Leaderboard ohne Wellen

	print("[DIAG] FEHLER: unbekannter mode '%s'" % mode)
	get_tree().quit()


