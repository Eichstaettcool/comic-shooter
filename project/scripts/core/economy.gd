class_name Economy
extends RefCounted

# ============================================================
# v1.62 — DIE WIRTSCHAFT AN EINER STELLE (SPEC_V162_WIRTSCHAFT.md, Block E)
# ============================================================
# Alle Betraege sind GOLD. Diamanten sind Zweitwaehrung mit festem Kurs
# (1 Diamant = 200 Gold). Wer eine Zahl aendert, aendert sie HIER - der
# Pruefmodus COMIC_LANTEST=econ162 rechnet die Zielkorridore nach und
# schreibt [ECO][CHECK]-Zeilen. Kein zweiter Ort fuer Wirtschaftszahlen.
#
# Rechnung (v1.62 gemessen: 6 Runden-Laeufe normal/Erde, score/Runde
#   247 / 278,5 / 291 / 316 / 316 / 328,5  ->  MEDIAN 303,5):
#   Gold/Runde = 303,5 * 10.5 = 3 187  ->  4 Runden = 12 748  (Holzkiste 12 000)
# Die Spec rechnete mit 7.0 auf Basis 423 Score/Runde (Recon-Obergrenze).
# Mit dem gemessenen Median ergab 7.0 nur 8 498 Gold fuer 4 Runden - der
# B4-Korridor (12 000..30 000) war damit verfehlt. Streuung der Laeufe:
# 4 Runden = 10 374 .. 13 797 Gold (Score streut +-15 %).
const GOLD_FAKTOR := 10.5
# Schwierigkeit zahlt MEHR, nicht weniger (vorher: hart = weniger Muenzen)
const DIFF_MULT := { "leicht": 0.8, "normal": 1.0, "schwer": 1.4, "hardcore": 1.9 }
# Level-Kurve: need(n) = 6000 + 3000*(n-1)  -> L1->2 nach ~4 Runs, L5->6 nach ~7
const LEVEL_BASE := 6000
const LEVEL_STEP := 3000
# Level-Up-Belohnung: 8 000 Gold + 40 Diamanten = 16 000 Gold = 1,33 Holzkisten
const LEVELUP_GOLD := 8000
const LEVELUP_GEMS := 40
# Kurs: 60 Diamanten (Holzkiste) x 200 = 12 000 Gold
const GOLD_PER_GEM := 200
const KISTE_STANDARD := 12000     # Holzkiste
const KISTE_SILBER := 30000
const KISTE_PREMIUM := 64000
const KISTE_GEMS := { "standard": 60, "silver": 150, "premium": 320 }
# Kartenschalter sind weg (D2/D3) - Preise bleiben Gold
const ZIEL_KISTEN_PRO_4_RUNDEN := 1.0


static func diff_mult(stufe: String) -> float:
	return float(DIFF_MULT.get(stufe, 1.0))


static func gold_for(score: int, lvl: int, coins: int, stufe: String) -> int:
	# EINZIGE Gold-Formel des Spiels (B2).
	var mult: float = diff_mult(stufe)
	var g: int = int(float(score) * GOLD_FAKTOR * mult) + maxi(1, lvl) * 3 + int(float(coins) * 0.25)
	return maxi(0, g)


static func level_need(n: int) -> int:
	return LEVEL_BASE + LEVEL_STEP * maxi(0, n - 1)


static func levelup_wert_gold() -> int:
	return LEVELUP_GOLD + LEVELUP_GEMS * GOLD_PER_GEM


static func levelup_kisten() -> float:
	return float(levelup_wert_gold()) / float(KISTE_STANDARD)


static func gold_in_gems(g: int) -> float:
	return float(g) / float(GOLD_PER_GEM)


static func fmt(n: int) -> String:
	# 12340 -> "12 340" (deutsche Tausendertrennung, schmal)
	var s: String = str(absi(n))
	var out: String = ""
	var c: int = 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = " " + out
	return ("-" if n < 0 else "") + out
