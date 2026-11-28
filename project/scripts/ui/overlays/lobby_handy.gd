# lobby_handy.gd — REDUZIERTE Handy-Lobby (Controller-Ansicht), Couch-Modus.
# Umsetzungsvorlage KONZEPT_MERGED.md:
#   §3   (Handy-Lobby, reduziert — keine Karte/Saison, kein Spieler-Raster,
#         kein Netz-Chrome; eine Ampel-Reihe + ein dominanter BEREIT-Knopf),
#   §8.2 (Farben-Hex), §8.4 (Koordinaten Designflaeche 1600x900),
#   §8.6 (Zustandsmatrix der Controls), §10 (Regel-Konformitaet).
#
# Reines UI-Overlay im 1600x900-Designraum, uniform skaliert + zentriert wie
# lobby_screen.gd / rolescreen.gd (_fit, 16:9..20:9). KEINE MP-Sync-Logik,
# KEIN eigener Spielzustand: alle Daten kommen ueber die Public API (setze_*),
# alle Aktionen gehen ueber Signale nach draussen (Kopf = gm_lobby, spaeter).
# Deutsche Labels sind absichtlich literal (kein Loc.t) wie in lobby_screen.gd.
#
# Bewusst REDUZIERT: keine Mini-Map / Karten-Pfeile, keine Bildschirm-Footer-
# Buttons (START / ROLLE WECHSELN / LOBBY VERLASSEN / SITZUNG BEENDEN),
# keine Wirkungs-Messwerte. Das kleine VERLASSEN (§3.4 H10 / §8.4) und der
# "?"-Button sind Handy-eigene Elemente, KEINE Bildschirm-Footer-Buttons.
# Transiente Overlays (Namens-Editor, Onboarding-Tafel, Willkommens-Toast,
# Countdown) bleiben dem Kopf ueberlassen und sind hier NICHT gebaut.
#
# Muster: ui/overlays/lobby_screen.gd (Technik, Helfer, Farben, Stubs)
#         ui/rolescreen.gd (_world, _fit, UiStyle._make_label_settings)
class_name LobbyHandy
extends CanvasLayer

# ---------------------------------------------------------------------------
# Signale — verdrahtet spaeter der Kopf (§4.10 / §3.7)
# ---------------------------------------------------------------------------
signal bereit_gewuenscht(an: bool)
signal modus_gewuenscht(idx: int)
signal grad_gewuenscht(idx: int)

# ---------------------------------------------------------------------------
# Farben — exakte Hex-Werte aus §8.2 (E2: eine Quelle, hier als Konstanten)
# ---------------------------------------------------------------------------
const C_PAPER := Color(0.09, 0.12, 0.21)          # #171F36 COMIC_PAPER
const C_PANEL := Color(0.09, 0.12, 0.21, 0.98)    # Panel-Fuellung @0.98
const C_INK := Color(0.06, 0.05, 0.10)            # #0F0D1A INK
const C_BG := Color(0.03, 0.04, 0.07)              # #080A12 BG_UNTEN
const C_YELLOW := Color(0.99, 0.80, 0.22)          # #FCCC38 COMIC_YELLOW
const C_GOLD := Color(1.00, 0.85, 0.30)            # #FAD12E GOLD
const C_GRUEN := Color(0.24, 0.78, 0.42)            # #3DC76B GRUEN
const C_ROT := Color(0.92, 0.23, 0.30)              # #EB3B4D ROT
const C_ROT_KRIT := Color(0.62, 0.10, 0.14)        # #9E1A24 ROT_KRITISCH
const C_BLAU := Color(0.36, 0.62, 0.98)             # #5C9EFA BLAU
const C_CYAN := Color(0.55, 0.95, 1.00)             # #8CF2FF CYAN
const C_DIM := Color(0.78, 0.82, 0.90)              # #C7D1E6 TEXT_DIM
const C_WHITE := Color(1.00, 1.00, 1.00)            # #FFFFFF TEXT

# Slotfarben P1..P4 (§8.2 / tex_draw.gd PLAYER_COLORS, E3/E19)
const C_P1 := Color(0.90, 0.24, 0.22)              # #E63D38
const C_P2 := Color(0.28, 0.78, 0.32)              # #47C752
const C_P3 := Color(0.98, 0.82, 0.18)              # #FAD12E
const C_P4 := Color(0.68, 0.30, 0.92)              # #AD4DEB

# BEREIT-Zustaende (§3.5 / §8.6)
const BEREIT_NICHT := 0
const BEREIT_JA := 1
const BEREIT_GESPERRT := 2
const BEREIT_COUNTDOWN := 3
const BEREIT_GETRENNT := 4

# Ampel-Zustaende (§8.4: ● gefuellt / ○ Kontur / ∅ gestrichelt)
const AMPEL_FREI := 0
const AMPEL_WARTET := 1
const AMPEL_BEREIT := 2

# Designflaeche (§8.1 / §8.4) und Touch-Mindestmass
const DESIGN_W := 1600.0
const DESIGN_H := 900.0
const TOUCH_MIN := 96.0                            # UiStyle.TOUCH_MIN (§8.1)

# farbe:int in setze_slot indexiert diese 4 Couch-Farben (0..3).
var SLOT_FARBEN: Array = [C_P1, C_P2, C_P3, C_P4]

# ---------------------------------------------------------------------------
# Innere Klassen — _draw-Geometrie (Technik wie rolescreen.gd:Pikto)
# ---------------------------------------------------------------------------
class Avatar extends Control:
    # 120x120 Avatar-Platzhalter: Slotfarbe + #0F0D1A 5 px Kontur (§8.4 H1),
    # ohne Texturen gezeichnet (_draw statt Assets). Nicht interaktiv.
    var farbe: Color = C_P2

    func _init(p_farbe: Color) -> void:
        farbe = p_farbe
        mouse_filter = Control.MOUSE_FILTER_IGNORE

    func _draw() -> void:
        var r := Rect2(Vector2.ZERO, size)
        draw_rect(r, Color(farbe, 0.35), true)
        draw_rect(r, C_INK, false, 5.0)
        # einfache Figur-Silhouette als Platzhalter
        draw_circle(Vector2(size.x * 0.5, size.y * 0.36), size.x * 0.16, Color(farbe, 0.85))
        draw_rect(Rect2(size.x * 0.28, size.y * 0.56, size.x * 0.44, size.y * 0.30), Color(farbe, 0.85), true)


class AmpelPunkt extends Control:
    # Ein Ampel-Kreis Ø72 + Name darunter (§8.4 H8). Nicht interaktiv.
    var zustand: int = AMPEL_FREI
    var farbe: Color = C_P1
    var eigen: bool = false
    var lbl_name: Label = null

    func _init(p_zustand: int, p_farbe: Color, p_name: String, p_eigen: bool) -> void:
        zustand = p_zustand
        farbe = p_farbe
        eigen = p_eigen
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        lbl_name = Label.new()
        lbl_name.position = Vector2(-14, 76)
        lbl_name.size = Vector2(100, 36)
        lbl_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        lbl_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
        lbl_name.text = p_name
        var nc: Color = C_WHITE
        if zustand == AMPEL_FREI:
            nc = C_DIM
        lbl_name.label_settings = UiStyle._make_label_settings(28, nc, 3)
        add_child(lbl_name)

    func setze(p_zustand: int, p_farbe: Color, p_name: String, p_eigen: bool) -> void:
        zustand = p_zustand
        farbe = p_farbe
        eigen = p_eigen
        lbl_name.text = p_name
        var nc: Color = C_WHITE
        if zustand == AMPEL_FREI:
            nc = C_DIM
        lbl_name.label_settings = UiStyle._make_label_settings(28, nc, 3)
        queue_redraw()

    func _draw() -> void:
        var m := Vector2(36.0, 36.0)
        var r := 34.0
        if zustand == AMPEL_FREI:
            _dashed_circle(m, r, C_DIM, 3.0)
        elif zustand == AMPEL_WARTET:
            draw_arc(m, r, 0.0, TAU, 32, farbe, 5.0, true)
        else:
            draw_circle(m, r, farbe)
            draw_arc(m, r, 0.0, TAU, 32, C_INK, 3.0, true)
        if eigen:
            # DU-Marker ueber dem eigenen Punkt (§2.5)
            draw_circle(Vector2(m.x, 6.0), 8.0, C_YELLOW)
            draw_arc(Vector2(m.x, 6.0), 8.0, 0.0, TAU, 16, C_INK, 2.0, true)

    func _dashed_circle(m: Vector2, r: float, col: Color, w: float) -> void:
        var segs := 24
        for i in range(segs):
            if i % 2 == 0:
                var a0: float = TAU * float(i) / float(segs)
                var a1: float = TAU * float(i + 1) / float(segs)
                draw_arc(m, r, a0, a1, 4, col, w, true)

# ---------------------------------------------------------------------------
# Zustand / Node-Referenzen (wie lobby_screen.gd)
# ---------------------------------------------------------------------------
var _root: Control = null
var _scrim: ColorRect = null
var _world: Control = null

var _avatar: Avatar = null
var _name_lbl: Label = null
var _kopf_info: Label = null
var _status_chip: Label = null
var _hilfe_btn: Button = null
var _blitz: Label = null
var _mini_status: Label = null
var _fussnote: Label = null

var _modus_btns: Array = []
var _modus_lbls: Array = []
var _grad_btns: Array = []
var _grad_lbls: Array = []

var _bereit_btn: Button = null
var _bereit_lbl: Label = null
var _verlassen_btn: Button = null

var _ampel: Array = []

var _modus_idx: int = 0
var _grad_idx: int = 1
var _bereit: bool = false
var _eigener_index: int = 1

# ---------------------------------------------------------------------------
# Aufbau (§8.4 — alle Koordinaten absolute Design-px im 1600x900-Raum)
# ---------------------------------------------------------------------------
func _ready() -> void:
    layer = 50

    _root = Control.new()
    _root.set_anchors_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)

    _scrim = ColorRect.new()
    _scrim.color = Color(C_INK, 0.96)            # Hintergrund #0F0D1A @0.96 (§8.4)
    _scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
    _scrim.mouse_filter = Control.MOUSE_FILTER_STOP
    _root.add_child(_scrim)

    _world = Control.new()
    _world.size = Vector2(DESIGN_W, DESIGN_H)
    _world.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _root.add_child(_world)

    # --- KOPF: eigener Slot / Name / Status (§3.3 / §8.4) ---
    _avatar = Avatar.new(C_P2)
    _avatar.position = Vector2(20, 20)
    _avatar.size = Vector2(120, 120)
    _world.add_child(_avatar)

    _name_lbl = _label("MAX ▾", 54, C_YELLOW, 4, Vector2(160, 28), Vector2(620, 76))
    _kopf_info = _label("P2 · DEIN HANDY", 28, C_P2, 3, Vector2(160, 112), Vector2(470, 44))
    _status_chip = _label("○ wartet", 28, C_GOLD, 3, Vector2(640, 112), Vector2(320, 44))

    var hilfe := _baue_button(Vector2(1484, 20), Vector2(96, 96), "?", 40, C_YELLOW, C_PAPER, C_INK, 5)
    _hilfe_btn = hilfe[0]
    _hilfe_btn.tooltip_text = "Hilfe / Onboarding (spaeter vom Kopf verdrahtet)"

    # --- Blitz-Zeile + Trennlinie 1 (§8.4) ---
    _blitz = _label("⚡ MAX → SCHWER · vor 2 s", 32, C_GOLD, 4, Vector2(20, 176), Vector2(1560, 56))
    _rect(Vector2(20, 240), Vector2(1560, 3), Color(C_YELLOW, 0.25))

    # --- MODUS: Label + 3 grosse Toggles (je 450x104 >= TOUCH_MIN) ---
    _label("MODUS", 30, C_DIM, 4, Vector2(20, 316), Vector2(170, 44))
    var modus_x := [200.0, 662.0, 1124.0]
    var modus_txt := ["ENDLOS", "RUNDEN", "CHALLENGE 🔒"]
    for i in range(3):
        var t := _baue_button(Vector2(modus_x[i], 290), Vector2(450, 104), modus_txt[i], 32, C_WHITE, C_PAPER, C_INK, 5)
        _modus_btns.append(t[0])
        _modus_lbls.append(t[1])
    # CHALLENGE gesperrt (E15 / §8.6): @0.4 + 🔒 + Tooltip
    var ch: Button = _modus_btns[2]
    ch.disabled = true
    ch.modulate = Color(1, 1, 1, 0.4)
    ch.tooltip_text = "Challenge-Multiplayer folgt (v1.1)"

    # --- GRAD: Label + 4 grosse Toggles (je 330x104 >= TOUCH_MIN) ---
    _label("GRAD", 30, C_DIM, 4, Vector2(20, 486), Vector2(170, 44))
    var grad_x := [200.0, 542.0, 884.0, 1226.0]
    var grad_txt := ["LEICHT", "NORMAL", "SCHWER", "HARDCORE"]
    for i in range(4):
        var t := _baue_button(Vector2(grad_x[i], 460), Vector2(330, 104), grad_txt[i], 30, C_WHITE, C_PAPER, C_INK, 5)
        _grad_btns.append(t[0])
        _grad_lbls.append(t[1])
    _rect(Vector2(20, 580), Vector2(1560, 3), Color(C_YELLOW, 0.25))

    # --- AMPEL-REIHE + Mini-Status (§8.4) ---
    var ampel_x := [20.0, 220.0, 420.0, 620.0]
    var demo := [
        [AMPEL_BEREIT, C_P1, "LENA"],
        [AMPEL_WARTET, C_P2, "MAX"],
        [AMPEL_WARTET, C_P3, "TOM"],
        [AMPEL_FREI, C_P4, "FREI"],
    ]
    for i in range(4):
        var d: Array = demo[i]
        var z: int = int(d[0])
        var col: Color = d[1]
        var nm: String = str(d[2])
        var eigen: bool = (i == _eigener_index)
        var p := AmpelPunkt.new(z, col, nm, eigen)
        p.position = Vector2(ampel_x[i], 600)
        p.size = Vector2(72, 72)
        _world.add_child(p)
        _ampel.append(p)
    _mini_status = _label("", 24, C_DIM, 3, Vector2(1100, 620), Vector2(480, 40))
    _mini_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

    # --- Fussbereich: VERLASSEN / BEREIT / Fussnote (§3.3 / §8.4) ---
    var verl := _baue_button(Vector2(20, 770), Vector2(240, 96), "VERLASSEN", 28, C_WHITE, C_PAPER, C_ROT, 5)
    _verlassen_btn = verl[0]
    _verlassen_btn.tooltip_text = "Trennt nur dieses Geraet (spaeter vom Kopf verdrahtet)"

    var bereit := _baue_button(Vector2(1060, 720), Vector2(520, 148), "BEREIT?", 44, C_YELLOW, C_PAPER, C_YELLOW, 6)
    _bereit_btn = bereit[0]
    _bereit_lbl = bereit[1]

    _fussnote = _label("START kommt vom BILDSCHIRM", 22, C_DIM, 3, Vector2(20, 872), Vector2(700, 28))

    # --- Signal-Verdrahtung (eine Stelle, §3.7) ---
    for i in range(_modus_btns.size()):
        var mb: Button = _modus_btns[i]
        mb.pressed.connect(Callable(self, "_on_modus_gewuenscht").bind(i))
    for i in range(_grad_btns.size()):
        var gb: Button = _grad_btns[i]
        gb.pressed.connect(Callable(self, "_on_grad_gewuenscht").bind(i))
    _bereit_btn.pressed.connect(Callable(self, "_on_bereit_gewuenscht"))

    _fit()
    if not get_viewport().size_changed.is_connected(_fit):
        get_viewport().size_changed.connect(_fit)

    # --- Anfangszustand (Demo; der Kopf ueberschreibt per setze_*) ---
    setze_modus(0)
    setze_schwierigkeit(1)
    setze_slot(3, "MAX", 1)       # interner Slot 3 -> Anzeige P2 · DEIN HANDY (E19)
    setze_bereit(false)
    _root.visible = true

# ---------------------------------------------------------------------------
# Bau-Helfer (Stil/Technik aus lobby_screen.gd / rolescreen.gd)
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
    # Button mit zentriertem Label-Kind (wie lobby_screen.gd:_baue_button).
    # Alle hier erzeugten Buttons sind >= 96 px in beiden Achsen (TOUCH_MIN).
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


func _style_bereit(z: int) -> void:
    # BEREIT-Knopf Zustaende §3.5 / §8.6 (Fuellung, Kontur, Text, Farbe).
    if _bereit_btn == null:
        return
    var bg: Color = C_PAPER
    var fg: Color = C_YELLOW
    var border: Color = C_YELLOW
    var bw: int = 6
    var txt: String = "BEREIT?"
    var fs: int = 44
    match z:
        BEREIT_JA:
            bg = C_GRUEN
            fg = C_INK
            border = C_INK
            bw = 6
            txt = "BEREIT ✓"
            fs = 44
        BEREIT_GESPERRT:
            bg = Color(C_INK, 0.6)
            fg = C_DIM
            border = C_DIM
            bw = 3
            txt = "RUN LÄUFT"
            fs = 36
        BEREIT_COUNTDOWN:
            bg = Color(C_INK, 0.6)
            fg = C_DIM
            border = C_INK
            bw = 3
            txt = "3 · 2 · 1 · LOS!"
            fs = 36
        BEREIT_GETRENNT:
            bg = Color(C_INK, 0.8)
            fg = C_DIM
            border = C_ROT
            bw = 6
            txt = "Verbindung weg… 3…2…1"
            fs = 32
        _:
            pass   # BEREIT_NICHT = Defaults oben
    _bereit_btn.add_theme_stylebox_override("normal", _sb(bg, border, bw))
    _bereit_btn.add_theme_stylebox_override("hover", _sb(bg.lightened(0.08), border, bw))
    _bereit_btn.add_theme_stylebox_override("pressed", _sb(bg.darkened(0.12), border, bw))
    _bereit_btn.add_theme_stylebox_override("disabled", _sb(bg, border, bw))
    _bereit_btn.disabled = (z != BEREIT_NICHT and z != BEREIT_JA)
    _bereit_btn.modulate = Color(1, 1, 1, 1)
    _bereit_lbl.text = txt
    _bereit_lbl.label_settings = UiStyle._make_label_settings(fs, fg, 5)


func _aktualisiere_mini_status() -> void:
    # "2/4 SPIELER · 1 BEREIT" (§8.4) aus der Ampel-Reihe abgeleitet.
    var spieler := 0
    var bereit := 0
    for i in range(_ampel.size()):
        var p: AmpelPunkt = _ampel[i]
        if p.zustand != AMPEL_FREI:
            spieler += 1
        if p.zustand == AMPEL_BEREIT:
            bereit += 1
    if _mini_status != null:
        _mini_status.text = "%d/4 SPIELER · %d BEREIT" % [spieler, bereit]


func _fit() -> void:
    # 1600x900 uniform in den echten Viewport skalieren + zentrieren
    # (Technik wie rolescreen.gd:_fit / lobby_screen.gd:_fit, 16:9..20:9),
    # mit dem Handy-Faktor k aus §8.1 / handy_hud.gd:69 (clamp 0.45..1.60).
    if _world == null:
        return
    var vp: Vector2 = get_viewport().get_visible_rect().size
    var k: float = clampf(minf(vp.y / DESIGN_H, vp.x / DESIGN_W), 0.45, 1.60)
    _world.scale = Vector2(k, k)
    _world.position = Vector2((vp.x - DESIGN_W * k) * 0.5, (vp.y - DESIGN_H * k) * 0.5)

# ---------------------------------------------------------------------------
# Signal-Weiterleitung (Buttons -> Signale, §3.7)
# ---------------------------------------------------------------------------
func _on_modus_gewuenscht(idx: int) -> void:
    modus_gewuenscht.emit(idx)


func _on_grad_gewuenscht(idx: int) -> void:
    grad_gewuenscht.emit(idx)


func _on_bereit_gewuenscht() -> void:
    print("[HANDY][BEREIT-DBG] _bereit=%s" % str(_bereit))
    bereit_gewuenscht.emit(not _bereit)

# ---------------------------------------------------------------------------
# PUBLIC API — Stubs, verdrahtet spaeter der Kopf (gm_lobby)
# ---------------------------------------------------------------------------
func zeigen(on: bool) -> void:
    if _root == null:
        return
    _root.visible = on
    if on:
        _fit()


func setze_slot(slot: int, name: String, farbe: int) -> void:
    # slot  = interner Sitz (2..5, vgl. mp_net.gd:683) -> Anzeige-Badge
    #         P1..P4 = slot - 1 (E19). Kopf zeigt "P? · DEIN HANDY".
    # name  = eigener Spielername.
    # farbe = Index 0..3 auf SLOT_FARBEN (Couch-Slotfarben §8.2).
    var badge: int = clampi(slot - 1, 1, 4)
    var col: Color = SLOT_FARBEN[clampi(farbe, 0, 3)]
    _eigener_index = badge - 1
    if _name_lbl != null:
        _name_lbl.text = name + " ▾"
    if _kopf_info != null:
        _kopf_info.text = "P%d · DEIN HANDY" % badge
        _kopf_info.label_settings = UiStyle._make_label_settings(28, col, 3)
    if _avatar != null:
        _avatar.farbe = col
        _avatar.queue_redraw()
    if _eigener_index >= 0 and _eigener_index < _ampel.size():
        var p: AmpelPunkt = _ampel[_eigener_index]
        p.setze(AMPEL_BEREIT if _bereit else AMPEL_WARTET, col, name, true)
    _aktualisiere_mini_status()


func setze_mitspieler(daten: Array) -> void:
    # daten: 4x {name, verbunden, bereit} fuer P1..P4 (interne Slots 2..5) -> Ampeln echt.
    var farben := [C_P1, C_P2, C_P3, C_P4]
    for i in range(mini(4, _ampel.size())):
        var d: Dictionary = (daten[i] if i < daten.size() else {})
        var nm: String = str(d.get("name", ""))
        var verb: bool = bool(d.get("verbunden", false))
        var ber: bool = bool(d.get("bereit", false))
        var z: int = AMPEL_FREI
        if verb:
            z = AMPEL_BEREIT if ber else AMPEL_WARTET
        if nm == "":
            nm = "FREI"
        _ampel[i].setze(z, farben[i], nm, i == _eigener_index)

func setze_modus(idx: int) -> void:
    # 0 = ENDLOS, 1 = RUNDEN, 2 = CHALLENGE (in v1 gesperrt, E15).
    _modus_idx = clampi(idx, 0, 2)
    for i in range(_modus_btns.size()):
        if i == 2:
            continue   # CHALLENGE bleibt gesperrt
        var b: Button = _modus_btns[i]
        var l: Label = _modus_lbls[i]
        _style_toggle(b, l, (i == _modus_idx), false, 32)


func setze_schwierigkeit(idx: int) -> void:
    # 0..3 = LEICHT / NORMAL / SCHWER / HARDCORE (Balance.STUFEN, E4).
    _grad_idx = clampi(idx, 0, 3)
    for i in range(_grad_btns.size()):
        var b: Button = _grad_btns[i]
        var l: Label = _grad_lbls[i]
        _style_toggle(b, l, (i == _grad_idx), (i == 3), 30)


func setze_bereit(an: bool) -> void:
    # BEREIT-Button (§3.5), Kopf-Status-Chip und eigener Ampel-Punkt.
    _bereit = an
    _style_bereit(BEREIT_JA if an else BEREIT_NICHT)
    if _status_chip != null:
        if an:
            _status_chip.text = "● BEREIT"
            _status_chip.label_settings = UiStyle._make_label_settings(28, C_GRUEN, 3)
        else:
            _status_chip.text = "○ wartet"
            _status_chip.label_settings = UiStyle._make_label_settings(28, C_GOLD, 3)
    if _eigener_index >= 0 and _eigener_index < _ampel.size():
        var p: AmpelPunkt = _ampel[_eigener_index]
        p.setze(AMPEL_BEREIT if an else AMPEL_WARTET, p.farbe, p.lbl_name.text, true)
    _aktualisiere_mini_status()
