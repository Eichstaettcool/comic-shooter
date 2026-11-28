# lobby_screen.gd — Bildschirm-Lobby (Couch-Modus), Umsetzungsvorlage KONZEPT_MERGED.md
# §2 (Elemente), §8.2 (Farben), §8.3 (Koordinaten 1920x1080), §8.5 (Slot-Karte),
# §8.6 (Zustaende), §10 (Bau-Reihenfolge, Schritt 2: Bildschirm-Lobby).
#
# Reines UI-Overlay: ein Comic-Panel im 1920x1080-Designraum, uniform skaliert und
# zentriert wie rolescreen.gd:_fit. KEINE MP-Sync-Logik, KEIN eigener Spielzustand —
# alle Daten kommen ueber die Public API (setze_*) vom "Kopf" (gm_lobby), alle Aktionen
# gehen ueber Signale nach draussen. Deutsche Labels sind absichtlich literal (kein
# Loc.t), damit die exakten Strings aus dem Konzept erhalten bleiben.
#
# Muster: ui/rolescreen.gd (CanvasLayer, _world, _fit, UiStyle._make_label_settings)
#         ui/overlays/pause.gd / lobby.gd (host-Referenz)
class_name LobbyScreen
extends CanvasLayer

# ---------------------------------------------------------------------------
# Signale — verdrahtet spaeter der Kopf (§4.10 / §2.7)
# ---------------------------------------------------------------------------
signal start_gewuenscht
signal rolle_wechsel
signal verlassen

# ---------------------------------------------------------------------------
# Farben — exakte Hex-Werte aus §8.2 (E2: eine Quelle, hier als Datei-Konstanten)
# ---------------------------------------------------------------------------
const C_PAPER := Color(0.09, 0.12, 0.21)          # #171F36 COMIC_PAPER
const C_PANEL := Color(0.09, 0.12, 0.21, 0.98)    # Panel-Fuellung @0.98
const C_INK := Color(0.06, 0.05, 0.10)            # #0F0D1A INK
const C_BG := Color(0.03, 0.04, 0.07)              # #080A12 BG_UNTEN
const C_YELLOW := Color(0.99, 0.80, 0.22)          # #FCCC38 COMIC_YELLOW
const C_GOLD := Color(1.00, 0.85, 0.30)            # #FAD12E GOLD
const C_GRUEN := Color(0.24, 0.78, 0.42)           # #3DC76B GRUEN
const C_ROT := Color(0.92, 0.23, 0.30)              # #EB3B4D ROT
const C_ROT_KRIT := Color(0.62, 0.10, 0.14)       # #9E1A24 ROT_KRITISCH
const C_BLAU := Color(0.36, 0.62, 0.98)             # #5C9EFA BLAU
const C_CYAN := Color(0.55, 0.95, 1.00)             # #8CF2FF CYAN
const C_DIM := Color(0.78, 0.82, 0.90)              # #C7D1E6 TEXT_DIM
const C_WHITE := Color(1.00, 1.00, 1.00)            # #FFFFFF TEXT

# Slotfarben P1..P4 (§8.2 / tex_draw.gd PLAYER_COLORS, E3/E19)
const C_P1 := Color(0.90, 0.24, 0.22)              # #E63D38
const C_P2 := Color(0.28, 0.78, 0.32)              # #47C752
const C_P3 := Color(0.98, 0.82, 0.18)              # #FAD12E
const C_P4 := Color(0.68, 0.30, 0.92)              # #AD4DEB

# Zustaende der Slot-Karte (§8.5)
const Z_FREI := 0
const Z_VERBUNDEN := 1
const Z_BEREIT := 2
const Z_GETRENNT := 3

# ---------------------------------------------------------------------------
# Innere Klassen — _draw-Geometrie (Technik wie rolescreen.gd:Pikto)
# ---------------------------------------------------------------------------
class PanelRahmen extends Control:
    # Comic-Panel: Fuellung #171F36 @0.98, Kontur #0F0D1A 7 px, Radius 4,
    # Schatten (5,6)/10 px — alles aus UiStyle._comic_panel_sb (§8.3 / S2).
    func _draw() -> void:
        var sb := UiStyle._comic_panel_sb(C_PANEL, C_INK, 7, 14)
        draw_style_box(sb, Rect2(Vector2.ZERO, size))


class SlotKarte extends Control:
    # Eine Slot-Karte 340x150 (§8.5). Farbleiste, Avatar-Platzhalter, Badge,
    # Name, Status-Chip und Ping werden als Kinder angelegt; Grund/Kontur
    # (inkl. gestrichelter Stempelrand) zeichnet _draw.
    var zustand: int = Z_FREI
    var farbe: Color = C_P1
    var badge_text: String = "P1"
    var leiste: ColorRect
    var avatar: ColorRect
    var lbl_badge: Label
    var lbl_ping: Label
    var lbl_name: Label
    var chip: ColorRect
    var lbl_chip: Label

    func _init(p_farbe: Color, p_badge: String) -> void:
        farbe = p_farbe
        badge_text = p_badge
        mouse_filter = Control.MOUSE_FILTER_IGNORE

        leiste = ColorRect.new()
        leiste.color = farbe
        leiste.position = Vector2(0, 0)
        leiste.size = Vector2(10, 150)
        leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(leiste)

        avatar = ColorRect.new()
        avatar.color = Color(farbe, 0.35)
        avatar.position = Vector2(24, 27)
        avatar.size = Vector2(96, 96)
        avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(avatar)

        lbl_badge = Label.new()
        lbl_badge.position = Vector2(140, 12)
        lbl_badge.size = Vector2(180, 40)
        lbl_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(lbl_badge)

        lbl_ping = Label.new()
        lbl_ping.position = Vector2(250, 12)
        lbl_ping.size = Vector2(80, 36)
        lbl_ping.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        lbl_ping.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(lbl_ping)

        lbl_name = Label.new()
        lbl_name.position = Vector2(140, 52)
        lbl_name.size = Vector2(180, 44)
        lbl_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(lbl_name)

        chip = ColorRect.new()
        chip.position = Vector2(140, 100)
        chip.size = Vector2(170, 36)
        chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(chip)

        lbl_chip = Label.new()
        lbl_chip.position = Vector2(140, 100)
        lbl_chip.size = Vector2(170, 36)
        lbl_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        lbl_chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        lbl_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(lbl_chip)

    func _draw() -> void:
        var bg: Color = C_PAPER
        var rand_col: Color = C_INK
        var bw: float = 5.0
        var gestrichelt: bool = false
        if zustand == Z_FREI:
            bg = Color(C_PAPER, 0.5)
            rand_col = C_YELLOW
            bw = 4.0
            gestrichelt = true
        elif zustand == Z_VERBUNDEN:
            bg = C_PAPER
            rand_col = C_INK
            bw = 5.0
        elif zustand == Z_BEREIT:
            bg = C_PAPER
            rand_col = farbe
            bw = 6.0
        elif zustand == Z_GETRENNT:
            bg = Color(C_PAPER, 0.6)
            rand_col = C_ROT
            bw = 4.0
            gestrichelt = true
        var r := Rect2(Vector2.ZERO, size)
        draw_rect(r, bg, true)
        if gestrichelt:
            _dashed(r, rand_col, bw)
        else:
            draw_rect(r, rand_col, false, bw)

    func _dashed(r: Rect2, col: Color, w: float) -> void:
        _dash_line(Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), col, w)
        _dash_line(Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), col, w)
        _dash_line(Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), col, w)
        _dash_line(Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), col, w)

    func _dash_line(von: Vector2, bis: Vector2, col: Color, w: float) -> void:
        var d := bis - von
        var laenge := d.length()
        if laenge <= 0.0:
            return
        var richtung := d / laenge
        var t: float = 0.0
        while t < laenge:
            var seg := minf(14.0, laenge - t)
            draw_line(von + richtung * t, von + richtung * (t + seg), col, w)
            t += 14.0 + 9.0

    # Daten vom Kopf (Dictionary je Slot, §4.2): name, verbunden, bereit,
    # getrennt, ping. Fehlende Keys => FREI. Namen auf 12 Zeichen ellipsiert.
    func setze(d: Dictionary) -> void:
        var verbunden: bool = bool(d.get("verbunden", false))
        var getrennt: bool = bool(d.get("getrennt", false))
        var bereit: bool = bool(d.get("bereit", false))
        var nm: String = str(d.get("name", ""))
        var ping: int = int(d.get("ping", 0))
        if not verbunden and not getrennt:
            zustand = Z_FREI
        elif getrennt:
            zustand = Z_GETRENNT
        elif bereit:
            zustand = Z_BEREIT
        else:
            zustand = Z_VERBUNDEN
        if nm.length() > 12:
            nm = nm.substr(0, 11) + "…"

        lbl_badge.label_settings = UiStyle._make_label_settings(28, farbe, 4)
        lbl_badge.text = badge_text
        lbl_name.label_settings = UiStyle._make_label_settings(36, C_WHITE, 4)
        lbl_name.text = "—" if nm == "" else nm
        lbl_ping.label_settings = UiStyle._make_label_settings(20, C_DIM, 3)
        lbl_ping.text = ("%d ms" % ping) if (verbunden and not getrennt) else ""
        avatar.visible = (zustand != Z_FREI)

        if zustand == Z_FREI:
            chip.color = Color(C_PAPER, 0.5)
            lbl_chip.text = "HIER FREI"
            lbl_chip.label_settings = UiStyle._make_label_settings(24, C_YELLOW, 3)
        elif zustand == Z_VERBUNDEN:
            chip.color = C_GOLD
            lbl_chip.text = "○ wartet"
            lbl_chip.label_settings = UiStyle._make_label_settings(22, C_INK, 0)
        elif zustand == Z_BEREIT:
            chip.color = C_GRUEN
            lbl_chip.text = "● BEREIT ✓"
            lbl_chip.label_settings = UiStyle._make_label_settings(22, C_INK, 0)
        else:
            chip.color = C_ROT
            lbl_chip.text = "getrennt…"
            lbl_chip.label_settings = UiStyle._make_label_settings(22, C_WHITE, 0)
        queue_redraw()


class Meter extends Control:
    # 8-Segment-Meter (§8.3): 8 x 44 px, Luecke 4 px, gefuellt #FCCC38,
    # Segmente 7-8 #9E1A24, leer #0F0D1A @0.6. 2 Segmente je Gradstufe.
    var gefuellt: int = 4

    func _draw() -> void:
        var seg_w := 44.0
        var luecke := 4.0
        for i in range(8):
            var x: float = float(i) * (seg_w + luecke)
            var r := Rect2(Vector2(x, 0.0), Vector2(seg_w, size.y))
            var col: Color
            if i < gefuellt:
                col = C_ROT_KRIT if i >= 6 else C_YELLOW
            else:
                col = Color(C_INK, 0.6)
            draw_rect(r, col, true)


class KartenVorschau extends Control:
    # Mini-Map-Platzhalter 16:9 (430x242) mit Kontur #0F0D1A 5 px und vier
    # farbigen Spieler-Punkten (§8.3 / S6, Idee 4). Echte SubViewport-Topdown-
    # Ansicht folgt im Kopf; hier nur Geometrie ohne Assets.
    var dot_farben: Array = []

    func _draw() -> void:
        var r := Rect2(Vector2.ZERO, size)
        draw_rect(r, Color(0.12, 0.20, 0.15), true)
        draw_rect(Rect2(Vector2(30, 26), Vector2(size.x - 60, size.y - 52)), Color(0.20, 0.32, 0.22), true)
        for gx in range(1, 8):
            var lx: float = float(gx) * size.x / 8.0
            draw_line(Vector2(lx, 0), Vector2(lx, size.y), Color(1, 1, 1, 0.06), 1.0)
        for gy in range(1, 5):
            var ly: float = float(gy) * size.y / 5.0
            draw_line(Vector2(0, ly), Vector2(size.x, ly), Color(1, 1, 1, 0.06), 1.0)
        var pos := [
            Vector2(70, 70), Vector2(size.x - 70, 70),
            Vector2(70, size.y - 70), Vector2(size.x - 70, size.y - 70),
        ]
        for i in range(mini(4, dot_farben.size())):
            draw_circle(pos[i], 9.0, dot_farben[i])
            draw_arc(pos[i], 9.0, 0.0, TAU, 24, C_INK, 2.0, true)
        draw_rect(r, C_INK, false, 5.0)


# ---------------------------------------------------------------------------
# Zustand / Node-Referenzen (host-Referenz wie pause.gd / lobby.gd)
# ---------------------------------------------------------------------------
var host: Node = null          # optional, vom Kopf gesetzt; die UI nutzt sie nicht

var _root: Control = null
var _world: Control = null
var _scrim: ColorRect = null
var _panel: PanelRahmen = null

var _netz_chip: Label = null
var _feed: Label = null
var _modus_badge_lbl: Label = null
var _karten_name: Label = null
var _saison_biom: Label = null
var _meter: Meter = null
var _vorschau: KartenVorschau = null
var _letzte_aend_text: Label = null
var _hinweis: Label = null
var _status_label: Label = null
var _start_btn: Button = null
var _start_lbl: Label = null
var _rolle_btn: Button = null
var _verlassen_btn: Button = null

var _start_aktiv: bool = true
var _modus_idx: int = 0
var _grad_idx: int = 1

var _slots: Array = []
var _modus_btns: Array = []
var _modus_lbls: Array = []
var _grad_btns: Array = []
var _grad_lbls: Array = []
var _wert_labels: Array = []

# ---------------------------------------------------------------------------
# Aufbau (§8.3 — alle Koordinaten sind absolute Design-px im 1920x1080-Raum)
# ---------------------------------------------------------------------------
func _ready() -> void:
    layer = 50

    _root = Control.new()
    _root.set_anchors_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)

    _scrim = ColorRect.new()
    _scrim.color = Color(C_BG, 0.92)            # Dim-Scrim #080A12 @0.92 (S1)
    _scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
    _scrim.mouse_filter = Control.MOUSE_FILTER_STOP
    _root.add_child(_scrim)

    _world = Control.new()
    _world.size = Vector2(1920, 1080)
    _world.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _root.add_child(_world)

    # --- Panel + Trennlinien (Hintergrund) ---
    _panel = PanelRahmen.new()
    _panel.position = Vector2(90, 54)
    _panel.size = Vector2(1690, 972)
    _panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _world.add_child(_panel)
    _rect(Vector2(130, 190), Vector2(1620, 4), Color(C_YELLOW, 0.35))   # Kopf-Linie
    _rect(Vector2(130, 920), Vector2(1620, 4), Color(C_YELLOW, 0.35))    # Fuss-Linie

    # --- Kopfzeile ---
    _label("LOBBY", 76, C_YELLOW, 12, Vector2(130, 70), Vector2(600, 104))
    _netz_chip = _label("IP %s · Port %d · %d/4 BELEGT" % [str(NetManager.get_local_ip()), int(NetManager.ENET_PORT), 0], 26, C_CYAN, 4, Vector2(1150, 100), Vector2(600, 44))
    _netz_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

    # --- Spalten-Ueberschriften ---
    _label("SPIELER", 30, C_DIM, 4, Vector2(130, 210), Vector2(400, 44))
    _label("KARTE", 30, C_DIM, 4, Vector2(870, 210), Vector2(400, 44))
    _label("WIRKUNG", 30, C_DIM, 4, Vector2(1370, 210), Vector2(400, 44))

    # --- SPIELER: 2x2 Slot-Karten (§8.3 / §8.5) ---
    var farben := [C_P1, C_P2, C_P3, C_P4]
    var badges := ["P1", "P2", "P3", "P4"]
    var slot_xy := [Vector2(130, 264), Vector2(490, 264), Vector2(130, 434), Vector2(490, 434)]
    for i in range(4):
        var k := SlotKarte.new(farben[i], badges[i])
        k.position = slot_xy[i]
        k.size = Vector2(340, 150)
        _world.add_child(k)
        _slots.append(k)

    # --- MODUS ---
    _label("MODUS", 26, C_DIM, 4, Vector2(130, 602), Vector2(400, 36))
    var modus_x := [130.0, 362.0, 594.0]
    var modus_txt := ["ENDLOS", "RUNDEN", "CHALLENGE 🔒"]
    for i in range(3):
        var t := _baue_button(Vector2(modus_x[i], 640), Vector2(220, 88), modus_txt[i], 30, C_WHITE, C_PAPER, C_INK, 5)
        _modus_btns.append(t[0])
        _modus_lbls.append(t[1])
    # CHALLENGE bleibt gesperrt (E15 / §8.6): @0.4 + 🔒 + Tooltip
    var ch: Button = _modus_btns[2]
    ch.disabled = true
    ch.modulate = Color(1, 1, 1, 0.4)
    ch.tooltip_text = "Challenge-Multiplayer folgt (v1.1)"

    # --- SCHWIERIGKEIT (§8.3: Label + 4 Toggles) ---
    _label("SCHWIERIGKEIT", 26, C_DIM, 4, Vector2(130, 736), Vector2(600, 36))
    var grad_x := [130.0, 308.0, 486.0, 664.0]
    var grad_txt := ["LEICHT", "NORMAL", "SCHWER", "HARDCORE"]
    for i in range(4):
        var t := _baue_button(Vector2(grad_x[i], 774), Vector2(166, 88), grad_txt[i], 28, C_WHITE, C_PAPER, C_INK, 5)
        _grad_btns.append(t[0])
        _grad_lbls.append(t[1])

    # --- Feed-Zeile (S10) ---
    _feed = _label("⚡ Letzte Änderung: MAX → SCHWER · vor 3 s", 26, C_GOLD, 4, Vector2(130, 874), Vector2(700, 36))

    # --- KARTE: Vorschau + Badge + Pfeile + Name (S6) ---
    _vorschau = KartenVorschau.new()
    _vorschau.position = Vector2(870, 264)
    _vorschau.size = Vector2(430, 242)
    _vorschau.dot_farben = [C_P1, C_P2, C_P3, C_P4]
    _vorschau.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _world.add_child(_vorschau)

    _rect(Vector2(1140, 274), Vector2(150, 40), C_GOLD)         # Modus-Badge Grund (S6b)
    _modus_badge_lbl = _label("∞ ENDLOS", 24, C_INK, 0, Vector2(1140, 274), Vector2(150, 40))
    _modus_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _modus_badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

    _baue_button(Vector2(870, 520), Vector2(48, 48), "◀", 32, C_YELLOW, C_PAPER, C_INK, 3)
    _baue_button(Vector2(1252, 520), Vector2(48, 48), "▶", 32, C_YELLOW, C_PAPER, C_INK, 3)
    # Pfeile sind rein visuell: Karten-/Saison-Wahl wird spaeter vom Kopf verdrahtet
    # (gm_lobby.request_set("karte"/"saison"), §2.7). Kein Signal in dieser Stufe.

    _karten_name = _label("ERDE · FRÜHLING", 40, C_WHITE, 6, Vector2(870, 580), Vector2(430, 56))
    _saison_biom = _label("FRÜHLING · Biom: Wiese", 26, C_DIM, 4, Vector2(870, 634), Vector2(430, 40))

    # --- WIRKUNG: Meter + 4 Wertzeilen + Panels (S9) ---
    _meter = Meter.new()
    _meter.position = Vector2(1370, 264)
    _meter.size = Vector2(380, 32)
    _meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _world.add_child(_meter)

    var wert_y := [320.0, 360.0, 400.0, 440.0]
    var wert_name := ["Gegner", "Herzen", "Tempo", "Münzen"]
    var wert_val := ["1.0×", "5", "1.0×", "1.0×"]
    for i in range(4):
        _label(wert_name[i], 28, C_DIM, 4, Vector2(1370, wert_y[i]), Vector2(200, 32))
        var wl := _label(wert_val[i], 28, C_WHITE, 4, Vector2(1560, wert_y[i]), Vector2(190, 32))
        wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        _wert_labels.append(wl)
    # Ist-Werte aus Balance (§8.3 / §9.3) kommen spaeter vom Kopf — hier Beispieltexte.

    _rect(Vector2(1370, 500), Vector2(380, 140), Color(C_INK, 0.5))   # LETZTE ÄNDERUNG
    _label("LETZTE ÄNDERUNG", 24, C_GOLD, 4, Vector2(1386, 512), Vector2(348, 40))
    _letzte_aend_text = _label("⚡ MAX → SCHWER", 28, C_GOLD, 4, Vector2(1386, 556), Vector2(348, 64))

    _rect(Vector2(1370, 660), Vector2(380, 202), Color(C_INK, 0.5))   # Hinweis-Panel
    _hinweis = _label("START kommt vom BILDSCHIRM.\nMindestens 1 Handy muss bereit sein.\nKarte & Saison wechseln nur hier.", 26, C_CYAN, 4, Vector2(1386, 676), Vector2(348, 170))
    _hinweis.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

    # --- Fussleiste ---
    var rolle := _baue_button(Vector2(130, 940), Vector2(280, 72), "ROLLE WECHSELN", 28, C_WHITE, C_PAPER, C_INK, 5)
    _rolle_btn = rolle[0]
    var verl := _baue_button(Vector2(430, 940), Vector2(300, 72), "LOBBY VERLASSEN", 28, C_WHITE, C_PAPER, C_ROT, 5)
    _verlassen_btn = verl[0]

    var sitzung := _baue_button(Vector2(130, 1016), Vector2(300, 24), "SITZUNG BEENDEN", 20, C_DIM, Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0)
    sitzung[0].flat = true
    sitzung[0].tooltip_text = "Alle Handys trennen? (Modal folgt im Kopf, §5.5)"
    # SITZUNG BEENDEN: Modal + gm_lobby.sitzung_beenden() verdrahtet spaeter der Kopf.

    _status_label = _label("● 2/4 bereit — LOS GEHT'S ist frei!", 26, C_GRUEN, 4, Vector2(760, 944), Vector2(560, 72))
    _status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

    var start := _baue_button(Vector2(1370, 936), Vector2(380, 88), "▶ LOS GEHT'S", 36, C_INK, C_GRUEN, C_INK, 6)
    _start_btn = start[0]
    _start_lbl = start[1]

    # --- Signal-Verdrahtung (eine Stelle, §2.7) ---
    _start_btn.pressed.connect(func() -> void: start_gewuenscht.emit())
    _rolle_btn.pressed.connect(func() -> void: rolle_wechsel.emit())
    _verlassen_btn.pressed.connect(func() -> void: verlassen.emit())

    _fit()
    if not get_viewport().size_changed.is_connected(_fit):
        get_viewport().size_changed.connect(_fit)

    # --- Anfangszustand (Platzhalter / Demo; der Kopf ueberschreibt per setze_*) ---
    setze_modus(0)
    setze_schwierigkeit(1)
    var demo := [
        {"name": "MAX", "verbunden": true, "bereit": true, "ping": 24},
        {"name": "LENA", "verbunden": true, "bereit": true, "ping": 31},
        {"name": "TOM", "verbunden": true, "bereit": false, "ping": 42},
        {},
    ]
    setze_slots(demo)
    _root.visible = true

# ---------------------------------------------------------------------------
# Bau-Helfer (Stil/Technik aus rolescreen.gd)
# ---------------------------------------------------------------------------
func _label(text: String, groesse: int, farbe: Color, outline: int, pos: Vector2, sz: Vector2) -> Label:
    var l := Label.new()
    l.text = text
    l.label_settings = UiStyle._make_label_settings(groesse, farbe, outline)
    l.position = pos
    l.size = sz
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _world.add_child(l)
    return l


func _rect(pos: Vector2, sz: Vector2, col: Color) -> ColorRect:
    var r := ColorRect.new()
    r.color = col
    r.position = pos
    r.size = sz
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _world.add_child(r)
    return r


func _sb(bg: Color, border: Color, bw: int) -> StyleBoxFlat:
    var sb := StyleBoxFlat.new()
    sb.bg_color = bg
    sb.border_color = border
    sb.set_border_width_all(bw)
    sb.set_corner_radius_all(4)
    return sb


func _baue_button(pos: Vector2, sz: Vector2, text: String, fs: int, fg: Color, bg: Color, border: Color, bw: int) -> Array:
    # Button mit zentriertem Label-Kind (wie rolescreen.gd:_karte) — so bleiben
    # Schriftgroesse/Farbe exakt ueber UiStyle._make_label_settings steuerbar.
    var b := Button.new()
    b.position = pos
    b.size = sz
    b.custom_minimum_size = sz
    b.flat = false
    b.focus_mode = Control.FOCUS_ALL
    b.mouse_filter = Control.MOUSE_FILTER_STOP
    b.add_theme_stylebox_override("normal", _sb(bg, border, bw))
    b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.08), border, bw))
    b.add_theme_stylebox_override("pressed", _sb(bg.darkened(0.12), border, bw))
    b.add_theme_stylebox_override("disabled", _sb(bg, border, bw))
    var foc := StyleBoxFlat.new()
    foc.bg_color = Color(0, 0, 0, 0)
    foc.border_color = C_YELLOW
    foc.set_border_width_all(4)
    foc.set_corner_radius_all(4)
    b.add_theme_stylebox_override("focus", foc)

    var lbl := Label.new()
    lbl.text = text
    lbl.label_settings = UiStyle._make_label_settings(fs, fg, 4)
    lbl.position = Vector2.ZERO
    lbl.size = sz
    lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
    b.add_child(lbl)

    _world.add_child(b)
    return [b, lbl]


func _style_toggle(b: Button, lbl: Label, aktiv: bool, hardcore: bool, fs: int) -> void:
    # Zustandsmatrix §8.6: inaktiv #171F36/#FFFFFF, aktiv #FCCC38/#0F0D1A,
    # HARDCORE aktiv #9E1A24/#FFFFFF.
    var bg: Color
    var fg: Color
    if aktiv and hardcore:
        bg = C_ROT_KRIT
        fg = C_WHITE
    elif aktiv:
        bg = C_YELLOW
        fg = C_INK
    else:
        bg = C_PAPER
        fg = C_WHITE
    b.add_theme_stylebox_override("normal", _sb(bg, C_INK, 5))
    b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.08), C_INK, 5))
    b.add_theme_stylebox_override("pressed", _sb(bg.darkened(0.12), C_INK, 5))
    b.add_theme_stylebox_override("disabled", _sb(bg, C_INK, 5))
    lbl.label_settings = UiStyle._make_label_settings(fs, fg, 4)


func _style_start(aktiv: bool) -> void:
    # START §8.3 / §8.6: aktiv #3DC76B + #0F0D1A, inaktiv #171F36 @0.6 + #C7D1E6.
    if _start_btn == null:
        return
    _start_aktiv = aktiv
    _start_btn.disabled = not aktiv
    var bg: Color = C_GRUEN if aktiv else Color(C_PAPER, 0.6)
    var fg: Color = C_INK if aktiv else C_DIM
    _start_btn.add_theme_stylebox_override("normal", _sb(bg, C_INK, 6))
    _start_btn.add_theme_stylebox_override("hover", _sb(bg.lightened(0.08), C_INK, 6))
    _start_btn.add_theme_stylebox_override("pressed", _sb(bg.darkened(0.12), C_INK, 6))
    _start_btn.add_theme_stylebox_override("disabled", _sb(bg, C_INK, 6))
    _start_btn.modulate = Color(1, 1, 1, 1)
    _start_lbl.label_settings = UiStyle._make_label_settings(36, fg, 6)


func _fit() -> void:
    # 1920x1080 uniform in den echten Viewport skalieren + zentrieren
    # (Letterbox #080A12 = Scrim). Deckt 16:9 .. 20:9 ab (§8.1 / rolescreen.gd).
    if _world == null:
        return
    var vp: Vector2 = get_viewport().get_visible_rect().size
    var k: float = minf(vp.x / 1920.0, vp.y / 1080.0)
    _world.scale = Vector2(k, k)
    _world.position = Vector2((vp.x - 1920.0 * k) * 0.5, (vp.y - 1080.0 * k) * 0.5)

# ---------------------------------------------------------------------------
# PUBLIC API — Stubs, verdrahtet spaeter der Kopf (gm_lobby)
# ---------------------------------------------------------------------------
func zeigen(on: bool) -> void:
    if _root == null:
        return
    _root.visible = on
    if on:
        _fit()


func setze_slots(daten: Array) -> void:
    # daten: Array mit bis zu 4 Dictionaries je Slot (§4.2):
    #   {"name": String, "verbunden": bool, "bereit": bool,
    #    "getrennt": bool, "ping": int}
    # Fehlende Eintraege => FREI. Leitet START-Aktivierung (E6) + Belegt-Zaehler ab.
    var verbunden := 0
    var bereit := 0
    for i in range(_slots.size()):
        var d: Dictionary = {}
        if i < daten.size() and daten[i] is Dictionary:
            d = daten[i]
        var k = _slots[i]
        k.setze(d)
        if bool(d.get("verbunden", false)) and not bool(d.get("getrennt", false)):
            verbunden += 1
            if bool(d.get("bereit", false)):
                bereit += 1
    if _netz_chip != null:
        _netz_chip.text = "IP %s · Port %d · %d/4 BELEGT" % [str(NetManager.get_local_ip()), int(NetManager.ENET_PORT), verbunden]
    _style_start(verbunden >= 1 and bereit >= 1)


func setze_modus(idx: int) -> void:
    # 0 = ENDLOS, 1 = RUNDEN, 2 = CHALLENGE (in v1 gesperrt, E15).
    _modus_idx = clampi(idx, 0, 2)
    for i in range(_modus_btns.size()):
        if i == 2:
            continue   # CHALLENGE bleibt gesperrt
        _style_toggle(_modus_btns[i], _modus_lbls[i], (i == _modus_idx), false, 30)
    var badge := "∞ ENDLOS"
    if _modus_idx == 1:
        badge = "30 RUNDEN"
    elif _modus_idx == 2:
        badge = "CHALLENGE"
    if _modus_badge_lbl != null:
        _modus_badge_lbl.text = badge


func setze_schwierigkeit(idx: int) -> void:
    # 0..3 = LEICHT / NORMAL / SCHWER / HARDCORE (Balance.STUFEN, E4).
    # Meter = 2 Segmente je Stufe (§5.3).
    _grad_idx = clampi(idx, 0, 3)
    for i in range(_grad_btns.size()):
        _style_toggle(_grad_btns[i], _grad_lbls[i], (i == _grad_idx), (i == 3), 28)
    if _meter != null:
        _meter.gefuellt = (_grad_idx + 1) * 2
        _meter.queue_redraw()


func setze_status(text: String) -> void:
    # Statuszeile (§2.6). Die zustandsabhaengige Farbe setzt spaeter der Kopf
    # ueber _status_label.label_settings; hier bleibt der Text massgeblich.
    if _status_label != null:
        _status_label.text = text
