# couch_lobby_ui.gd — Glue zwischen den Couch-Lobby-Overlays und gm_lobby.
# Zeigt je nach Rolle LobbyScreen (Bildschirm/Host) oder LobbyHandy (Client) und
# verdrahtet beide Richtungen: Aktionen der Overlays -> lobby.call(...), Zustand
# des geteilten Lobby-Moduls -> setze_*(...) der Overlays. Reines UI-Glue: kein
# eigener Spielzustand, keine MP-Logik. Alle Fremd-Referenzen (gm, lobby,
# NetManager/mp_ref, Overlay) koennen fehlen und werden ueberall geprueft.
#
# Muster: ui/overlays/lobby_screen.gd, ui/overlays/lobby_handy.gd,
#         core/gm/gm_lobby.gd (Zustands-/Signal-Format).
class_name CouchLobbyUi
extends Node

# ---------------------------------------------------------------------------
# Oeffentliches Interface — gm wird vom Aufrufer (GameManager) gesetzt.
# ---------------------------------------------------------------------------
var gm: Node = null
var lobby: Node = null          # = gm.get("lobby"), kann null sein

var _overlay: Node = null       # LobbyScreen oder LobbyHandy (jeweils CanvasLayer)
var _ist_bildschirm: bool = false

# Indizes passen zu gm_lobby.MODUS / gm_lobby.GRAD und zu den setze_*-APIs.
const MODUS: Array = ["endlos", "runden", "challenge"]
const GRAD: Array = ["leicht", "normal", "schwer", "hardcore"]

# ---------------------------------------------------------------------------
# (1) Anzeigen / Verstecken
# ---------------------------------------------------------------------------
func zeigen(ist_bildschirm: bool) -> void:
    print("[COUCHUI][ZEIGEN] bildschirm=%s" % str(ist_bildschirm))
    _trenne_lobby_signale()     # alte Verdrahtung am alten lobby loesen
    _overlay_freigeben()        # vorhandenes Overlay freigeben
    _ist_bildschirm = ist_bildschirm
    lobby = null
    if gm != null and is_instance_valid(gm):
        var roh: Variant = gm.get("lobby")
        if roh is Node:
            lobby = roh
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt - Overlay ohne Kopf")

    if _ist_bildschirm:
        _overlay = LobbyScreen.new()
    else:
        _overlay = LobbyHandy.new()
    add_child(_overlay)
    _overlay.call("zeigen", true)

    _verdrahte_overlay()
    _verdrahte_lobby()
    _zustand_aus_lobby()        # initialen Zustand in das Overlay spielen


func verstecken() -> void:
    _trenne_lobby_signale()
    _overlay_freigeben()
    print("[COUCHUI][VERSTECKEN] overlay=weg")

# ---------------------------------------------------------------------------
# Signal-Verdrahtung (Overlays -> Lobby)
# ---------------------------------------------------------------------------
func _verdrahte_overlay() -> void:
    if _overlay == null or not is_instance_valid(_overlay):
        return
    _overlay.connect("verlassen", Callable(gm, "leave_lobby"))
    if _ist_bildschirm:
        _overlay_verbinden("start_gewuenscht", "_on_start_gewuenscht")
    else:
        _overlay_verbinden("bereit_gewuenscht", "_on_bereit_gewuenscht")
        _overlay_verbinden("modus_gewuenscht", "_on_modus_gewuenscht")
        _overlay_verbinden("grad_gewuenscht", "_on_grad_gewuenscht")


func _overlay_verbinden(signal_name: String, methode: String) -> void:
    if not _overlay.has_signal(signal_name):
        print("[COUCHUI][FEHLER] overlay-signal fehlt=%s" % signal_name)
        return
    var cb: Callable = Callable(self, methode)
    if not _overlay.is_connected(signal_name, cb):
        _overlay.connect(signal_name, cb)


func _on_start_gewuenscht() -> void:
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt bei request_start")
        return
    lobby.call("request_start")


func _on_bereit_gewuenscht(an: bool) -> void:
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt bei set_bereit")
        return
    lobby.call("set_bereit", an)


func _on_modus_gewuenscht(idx: int) -> void:
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt bei request_set/modus")
        return
    lobby.call("request_set", 0, idx)


func _on_grad_gewuenscht(idx: int) -> void:
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt bei request_set/grad")
        return
    lobby.call("request_set", 1, idx)

# ---------------------------------------------------------------------------
# Signal-Verdrahtung (Lobby -> dieses Glue)
# ---------------------------------------------------------------------------
func _verdrahte_lobby() -> void:
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt - keine Signal-Verdrahtung")
        return
    _lobby_verbinden("lobby_geaendert", "_auf_zustand")
    _lobby_verbinden("phase_gewechselt", "_auf_phase")
    _lobby_verbinden("countdown_tick", "_auf_countdown")


func _lobby_verbinden(signal_name: String, methode: String) -> void:
    if not lobby.has_signal(signal_name):
        print("[COUCHUI][FEHLER] lobby-signal fehlt=%s" % signal_name)
        return
    var cb: Callable = Callable(self, methode)
    if not lobby.is_connected(signal_name, cb):
        lobby.connect(signal_name, cb)


func _trenne_lobby_signale() -> void:
    if not _lobby_ok():
        return
    _lobby_trennen("lobby_geaendert", "_auf_zustand")
    _lobby_trennen("phase_gewechselt", "_auf_phase")
    _lobby_trennen("countdown_tick", "_auf_countdown")


func _lobby_trennen(signal_name: String, methode: String) -> void:
    var cb: Callable = Callable(self, methode)
    if lobby.has_signal(signal_name) and lobby.is_connected(signal_name, cb):
        lobby.disconnect(signal_name, cb)

# ---------------------------------------------------------------------------
# (3) Zustand -> Overlay
# ---------------------------------------------------------------------------
func _auf_zustand(z: Dictionary) -> void:
    var modus_txt: String = str(z.get("modus", "endlos"))
    var grad_txt: String = str(z.get("grad", "normal"))
    var slots: Dictionary = _dict_aus(z, "slots")
    var bereit: Dictionary = _dict_aus(z, "bereit")

    var bereit_n: int = 0
    for key_bereit in bereit.keys():
        if bool(bereit[key_bereit]):
            bereit_n += 1
    var handys: int = 0
    for key_slot in slots.keys():
        if int(key_slot) != 1:
            handys += 1
    print("[COUCHUI][ZUSTAND] modus=%s grad=%s bereit=%d handys=%d" % [
        modus_txt, grad_txt, bereit_n, handys])

    if _overlay == null or not is_instance_valid(_overlay):
        return
    var mi: int = _modus_index(modus_txt)
    var gi: int = _grad_index(grad_txt)

    if _ist_bildschirm:
        # FORMAT aus lobby_screen.gd:setze_slots(daten: Array):
        #   Array mit 4 Dictionaries {name, verbunden, bereit, getrennt, ping}
        # P1..P4 <=> interne Slots 2..5 (E19: Badge = Slot-1; Bildschirm hat keinen Sitz).
        var daten: Array = []
        for i in range(4):
            var slot_nr: int = i + 2
            var sd: Dictionary = _slot_aus(slots, slot_nr)
            var vorhanden: bool = not sd.is_empty()
            var verbunden: bool = false
            var getrennt: bool = false
            if vorhanden:
                verbunden = bool(sd.get("verbunden", false))
                getrennt = not verbunden
            daten.append({
                "name": str(sd.get("name", "")),
                "verbunden": verbunden,
                "bereit": _ist_bereit(bereit, slot_nr),
                "getrennt": getrennt,
                "ping": int(sd.get("ping", 0)),
            })
        _overlay.call("setze_slots", daten)
        _overlay.call("setze_modus", mi)
        _overlay.call("setze_schwierigkeit", gi)
        _overlay.call("setze_status", "%d/%d bereit" % [bereit_n, handys])
    else:
        var mein: int = _mein_slot()
        var sd: Dictionary = _slot_aus(slots, mein)
        var nm: String = str(sd.get("name", ""))
        var farbe: int = int(sd.get("color_idx", 0))
        _overlay.call("setze_modus", mi)
        _overlay.call("setze_schwierigkeit", gi)
        _overlay.call("setze_bereit", _ist_bereit(bereit, mein))
        _overlay.call("setze_slot", mein, nm, farbe)
        # v1.94: echte Mitspieler statt Demo (Ampeln)
        var dt: Array = []
        for i in range(4):
            var sn: int = i + 2
            var s2: Dictionary = _slot_aus(slots, sn)
            var vo: bool = not s2.is_empty() and bool(s2.get("verbunden", false))
            dt.append({"name": str(s2.get("name", "")), "verbunden": vo, "bereit": _ist_bereit(bereit, sn)})
        if _overlay.has_method("setze_mitspieler"):
            _overlay.call("setze_mitspieler", dt)

# ---------------------------------------------------------------------------
# (4) Phase
# ---------------------------------------------------------------------------
func _auf_phase(p: String) -> void:
    print("[COUCHUI][PHASE] %s" % p)
    if p == "RUN":
        verstecken()
        return
    if p == "LOBBY":
        _zustand_aus_lobby()
        return
    if _overlay != null and is_instance_valid(_overlay) and _overlay.has_method("setze_status"):
        _overlay.call("setze_status", "Phase: %s" % p)

# ---------------------------------------------------------------------------
# (5) Countdown
# ---------------------------------------------------------------------------
func _auf_countdown(txt: String) -> void:
    if not _ist_bildschirm:
        return
    if _overlay == null or not is_instance_valid(_overlay):
        return
    if _overlay.has_method("setze_status"):
        _overlay.call("setze_status", txt)

# ---------------------------------------------------------------------------
# Helfer — alle Null-/Typ-Faelle abfangen
# ---------------------------------------------------------------------------
func _lobby_ok() -> bool:
    return lobby != null and is_instance_valid(lobby)


func _overlay_freigeben() -> void:
    if _overlay != null and is_instance_valid(_overlay):
        _overlay.queue_free()
    _overlay = null


func _zustand_aus_lobby() -> void:
    if not _lobby_ok():
        print("[COUCHUI][FEHLER] lobby fehlt - kein Startzustand")
        return
    var roh: Variant = lobby.get("zustand")
    if not (roh is Dictionary):
        print("[COUCHUI][FEHLER] zustand ist kein Dictionary")
        return
    var z: Dictionary = {}
    if roh is Dictionary:
        z = roh
    _auf_zustand(z)


func _dict_aus(z: Dictionary, schluessel: String) -> Dictionary:
    var roh: Variant = z.get(schluessel, {})
    var aus: Dictionary = {}
    if roh is Dictionary:
        aus = roh
    return aus


func _slot_aus(slots: Dictionary, slot: int) -> Dictionary:
    # gm_lobby.beitritt schreibt String-Keys (str(slot)), bereit nutzt Int-Keys.
    # Beide Key-Arten akzeptieren.
    var roh: Variant = null
    if slots.has(slot):
        roh = slots[slot]
    elif slots.has(str(slot)):
        roh = slots[str(slot)]
    var aus: Dictionary = {}
    if roh is Dictionary:
        aus = roh
    return aus


func _ist_bereit(bereit: Dictionary, slot: int) -> bool:
    if bereit.has(slot):
        return bool(bereit[slot])
    if bereit.has(str(slot)):
        return bool(bereit[str(slot)])
    return false


func _modus_index(modus_txt: String) -> int:
    var idx: int = MODUS.find(modus_txt)
    if idx < 0:
        return 0
    return idx


func _grad_index(grad_txt: String) -> int:
    var idx: int = GRAD.find(grad_txt)
    if idx < 0:
        return 1
    return idx


func _mein_slot() -> int:
    # NetManager.mp_ref.mein_slot; NetManager/mp_ref koennen null sein.
    # Bewusst NICHT der globale Autoload-Identifier "NetManager": der ist nur
    # registriert, wenn das Projekt voll geladen ist. Ueber /root aufloesen, dann
    # kompiliert das Skript auch standalone und ein fehlender Autoload ist null.
    var net: Node = null
    if is_inside_tree():
        net = get_node_or_null("/root/NetManager")
    if net == null:
        return 1
    var mp_roh: Variant = net.get("mp_ref")
    if not (mp_roh is Node):
        return 1
    var mp: Node = null
    if mp_roh is Node:
        mp = mp_roh
    var slot_roh: Variant = mp.get("mein_slot")
    if slot_roh == null:
        return 1
    return int(slot_roh)
