# AdsService.gd - Autoload: Werbung (vorbereitet, standardmaessig aus)
# Ziel: eine einzige Stelle, an der spaeter echte Werbe-SDKs angebunden werden.
# Der Aufrufer (Spielcode) spricht nur mit diesem Autoload an und weiss nicht,
# welcher Anbieter dahinter haengt. Solange `enabled` aus ist, passiert nichts -
# die Spiellogik bleibt exakt wie heute.
#
# Warum ein eigener Autoload statt Direktaufrufe im UI:
#   - Anbieterwechsel (AdMob -> Unity -> AppLovin) wird nur hier angefasst.
#   - Das Stundenlimit muss zentral sein, sonst umgeht eine Stelle es und der
#     Spieler sieht Werbung ohne Ende.
#   - Der Aufrufer darf nicht auf ein SDK warten (kein await in oeffentlichen
#     Funktionen), deshalb kommen Ergebnis-Meldungen ueber Signale.
extends Node

# Ergebnis der Belohnungsanzeige. Der Aufrufer lauscht hier und vergibt dann
# z.B. den Bonus, den der Spieler gerade gesehen hat.
signal reward_gewaehrt(platz: String)
signal reward_abgebrochen(platz: String)
signal werbung_fehler(platz: String, grund: String)

# Hoechstzahl der Anzeigen je Platz und Stunde. Zu niedrig waere fuer den
# Spieler frustrierend, zu hoch nervt das Publikum - 5 ist ein Kompromiss.
const MAX_PRO_STUNDE := 5

# Der Fake-Anbieter simuliert eine Anzeige ueber diese Zeit, damit der
# komplette Ablauf (Start -> gesehen -> Belohnung) ohne SDK testbar ist.
const FAKER_DAUER_SEK := 1.5

# Erlaubte Anbieter. "fake" ist eingebaut, die anderen sind nur Platzhalter.
const ANBIETER_FAKE := "fake"
const ANBIETER_ADMOB := "admob"
const ANBIETER_UNITY := "unity"
const ANBIETER_APPLOVIN := "applovin"

# Hauptschalter. Standardmaessig AUS: Werbung darf niemals ungefragt aktiv
# werden, das Spiel muss ohne Werbung vollstaendig spielbar bleiben.
var enabled: bool = false

# Welcher Anbieter benutzt wird. "fake" ist der eingebaute Testanbieter.
var anbieter: String = ANBIETER_FAKE

# platz -> Array[Float] der Unix-Zeitstempel aller Anzeigen im laufenden Fenster.
# Ein Dictionary pro Platz, weil das Limit je Platz (z.B. "doppelt") gilt.
var _zeiten: Dictionary = {}


func _ready() -> void:
	# Beim Start einmal den Zustand ausgeben, damit in Logdateien nachvollziehbar
	# ist, ob ueberhaupt Werbung aktiv war.
	print("[ADS][INIT] aktiv=%s anbieter=%s" % [str(enabled), anbieter])
	if anbieter != ANBIETER_FAKE:
		print("[ADS][INIT] anbieter=%s ist nur ein Stub (SDK kommt spaeter)" % anbieter)


# Kann derzeit eine Belohnungsanzeige gestartet werden?
# Der Aufrufer fragt das synchron, um z.B. den Button deaktiviert zu lassen.
func ist_verfuegbar() -> bool:
	if not enabled:
		return false
	# Nur der Fake-Anbieter ist wirklich einsatzbereit; die echten Anbieter
	# sind Stubs und koennen noch nichts anzeigen.
	return anbieter == ANBIETER_FAKE


# Startet eine Belohnungsanzeige fuer den angegebenen Platz.
# Rueckgabe true = die Anzeige wurde tatsaechlich gestartet (nicht, dass sie
# fertig ist - das Ergebnis kommt spaeter per Signal).
func zeige_reward(platz: String) -> bool:
	if not enabled:
		# Kein Fehler, kein Absturz: Werbung ist ein Feature, kein Muss.
		print("[ADS][REWARD] verfuegbar=false grund=aus")
		return false

	if not tages_limit_ok(platz):
		print("[ADS][REWARD] platz=%s starten=false" % platz)
		werbung_fehler.emit(platz, "stundenlimit_erreicht")
		return false

	if anbieter == ANBIETER_FAKE:
		_start_fake_anzeige(platz)
		print("[ADS][REWARD] platz=%s starten=true" % platz)
		return true

	# Stub-Pfad: echte SDKs folgen spaeter, hier gibt es nur eine klare Meldung,
	# damit klar ist, warum nichts passiert ist.
	print("[ADS][REWARD] platz=%s starten=false (anbieter=%s ist Stub)" % [platz, anbieter])
	reward_abgebrochen.emit(platz)
	werbung_fehler.emit(platz, "anbieter_stub")
	return false


# Darf fuer diesen Platz jetzt eine Anzeige gestartet werden?
# Wir zaehlen nur Anzeigen der letzten Stunde, damit ein alter Zaehler nach
# einer Pause das Limit nicht ewig blockiert.
func tages_limit_ok(platz: String) -> bool:
	var jetzt: float = Time.get_unix_time_from_system()
	var zeiten: Array = _zeiten.get(platz, [])

	# Alte Zeitstempel aus dem Fenster werfen.
	var frisch: Array = []
	for t in zeiten:
		if jetzt - float(t) < 3600.0:
			frisch.append(t)

	print("[ADS][LIMIT] platz=%s anzahl=%d" % [platz, frisch.size()])
	if frisch.size() >= MAX_PRO_STUNDE:
		return false

	_zeiten[platz] = frisch
	return true


# Fake-Anzeige: nach fester Zeit melden wir "gesehen", ohne echtes Fenster.
# Der Aufrufer kann so den kompletten Belohnungsablauf testen.
func _start_fake_anzeige(platz: String) -> void:
	var start_ms: int = Time.get_ticks_msec()
	var zeiten: Array = _zeiten.get(platz, [])
	zeiten.append(Time.get_unix_time_from_system())
	_zeiten[platz] = zeiten

	if not is_inside_tree():
		# Ohne SceneTree gibt es keinen Timer - dann bleibt es beim Signal.
		return

	var timer: SceneTreeTimer = get_tree().create_timer(FAKER_DAUER_SEK)
	timer.timeout.connect(_fake_fertig.bind(platz, start_ms))


# Callback des Fake-Timers.
func _fake_fertig(platz: String, start_ms: int) -> void:
	var dauer_ms: int = Time.get_ticks_msec() - start_ms
	print("[ADS][REWARD] gesehen=true platz=%s dauer_ms=%d" % [platz, dauer_ms])
	reward_gewaehrt.emit(platz)
