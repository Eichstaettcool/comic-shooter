class_name Economy
extends RefCounted

# ============================================================
# v1.62 — DIE WIRTSCHAFT AN EINER STELLE (SPEC_V162_WIRTSCHAFT.md, Block E)
# ============================================================
# ZWEI Waehrungen, klar getrennt:
#   GOLD       = Progression. Kommt aus jedem Run, geht in Karten (25/50/75k)
#                und in den Umtausch Gold -> Diamanten.
#   DIAMANTEN  = Kisten. Kistenpreise bleiben UNVERAENDERT (12 / 18 / 28 im
#                Shop), Diamanten kommen aus Level-Ups, Kisten-Trostpreisen,
#                Challenges und der Glueckswalze.
#
# Rechnung (gemessen 10.11.2026: 9 Runden-Laeufe normal/Erde, score/Runde
#   247 / 278,5 / 291 / 316 / 316 / 328,5 / 196 / 341 / 351,75 -> MEDIAN 316):
#   Gold/Runde  = 316 * 2.625 = 829
#   Holzkiste 12 Dia = 12 000 Gold = 14,5 Runden (vorher 10.5 -> 3,3 Runden)
#   Mars 25 000 = 30 Runden · Volt 75 000 = 90 Runden
# v1.63 (SPEC_V163 Block A1): Faktor von 10.5 auf 2.625 (minus 75 %). Die
# Gold-Formel selbst bleibt unveraendert - eine Zahl, eine Stelle.
const GOLD_FAKTOR := 2.625
# Schwierigkeit zahlt MEHR, nicht weniger (vorher: hart = weniger Muenzen)
const DIFF_MULT := { "leicht": 0.8, "normal": 1.0, "schwer": 1.4, "hardcore": 1.9 }
# Level-Kurve: need(n) = 6000 + 3000*(n-1)
const LEVEL_BASE := 6000
const LEVEL_STEP := 3000
# Level-Up: 6 000 Gold + 12 Diamanten (= 1 Holzkiste) = 18 000 Gold-Wert
# bei Kurs 1 000 -> 1,5 Holzkisten, also mittig im Korridor "1-2 Kisten".
const LEVELUP_GOLD := 6000
const LEVELUP_GEMS := 12
# Kurs unveraendert: 1 Diamant = 1 000 Gold (GEM_PACKAGES 1000 -> 1, 10000 -> 12)
const GOLD_PER_GEM := 1000
# Kistenpreise in DIAMANTEN - wie vor v1.62, hier nur als Referenz fuer die
# Pruefzeilen (die echte Quelle ist LootTable.CHESTS).
const KISTE_GEMS := { "standard": 12, "silver": 18, "premium": 28 }
const KISTE_NAMEN := { "standard": "HOLZKISTE", "silver": "SILBERKISTE", "premium": "GOLDKISTE" }


static func diff_mult(stufe: String) -> float:
	return float(DIFF_MULT.get(stufe, 1.0))


static func gold_for(score: int, lvl: int, coins: int, stufe: String) -> int:
	# EINZIGE Gold-Formel des Spiels (B2).
	var mult: float = diff_mult(stufe)
	var g: int = int(float(score) * GOLD_FAKTOR * mult) + maxi(1, lvl) * 3 + int(float(coins) * 0.25)
	return maxi(0, g)


static func level_need(n: int) -> int:
	return LEVEL_BASE + LEVEL_STEP * maxi(0, n - 1)


static func kiste_gold_wert(k: String) -> int:
	# Was eine Kiste in Gold wert ist (Kurs 1 000) - nur fuer die Pruefzeilen.
	return int(KISTE_GEMS.get(k, 12)) * GOLD_PER_GEM


static func levelup_wert_gold() -> int:
	return LEVELUP_GOLD + LEVELUP_GEMS * GOLD_PER_GEM


static func levelup_kisten() -> float:
	# 1,5 Holzkisten: 12 Diamanten = 1 Kiste + 6 000 Gold = halbe Kiste
	return float(LEVELUP_GEMS) / float(KISTE_GEMS["standard"]) + float(LEVELUP_GOLD) / float(kiste_gold_wert("standard"))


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
