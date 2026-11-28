extends RefCounted
# v1.76 — EINE Quelle für alle Lichtzahlen.
#
# Warum eine eigene Datei: Shader-Uniforms, Schattenversatz und Messlauf müssen
# dieselbe Richtung und dieselben Werte benutzen. Zwei Zahlenquellen (eine für
# die Optik, eine für den Beleg) sind genau der Fehler, der schon einmal dazu
# geführt hat, dass eine „Messung" eine andere Formel belegte als die Zeichnung.
#
# Keine class_name-Deklaration: wird über preload eingebunden (der Klassen-Cache
# wird nur vom Editor geschrieben, `--headless` würde die Klasse nicht finden).
#
# Werte und Begründungen: scratch/licht_design.md §4.

# Himmelslicht im Schatten (kühler Grundton, multipliziert das Albedo der Welt).
const AMBIENT := Color(0.78, 0.78, 0.80, 1.0)      # neutraler Schatten-Grundton (war zu blau)

# Sonne: #FFD199 entspricht ca. 3800 K (Nachmittagssonne, kein Orange-Filter).
const SONNE_FARBE := Color(1.0, 0.76, 0.48, 1.0)
const SONNE_ENERGIE := 0.55
const SONNE_WINKEL_GRAD := -45.0                  # +Y der Basis zeigt nach rechts unten

# Ausbreitungsrichtung des Lichts (Bildschirm-/Weltachsen, y zeigt nach unten).
# Licht läuft nach rechts unten -> die Sonne steht oben links.
const RICHTUNG := Vector2(0.70710678, 0.70710678)

# Schlagschatten: eine prozedurale Ellipse pro Prop, auf derselben Achse wie
# RICHTUNG gedreht, entlang der Achse gestreckt und vom Fuß weg versetzt.
const SCHATTEN_WINKEL := PI / 4.0
const SCHATTEN_LAENGE := 0.85                     # x Prop-Höhe
const SCHATTEN_BREITE := 0.40                     # x Prop-Breite
const SCHATTEN_ABSTAND := 0.28                    # x Länge, Versatz vom Fußpunkt weg
const SCHATTEN_ALPHA := 0.24                      # Alphapeak der Schatten-Textur

# Objektformung im light() der Props.
const KANTE := 0.95                               # Kantenlicht zur Sonne hin (v1.76c: verdoppelt)
const OBEN := 0.30                                # höher liegende Pixel heller
const GRUND := 0.95                               # Sockel; kein Prop fällt auf 0
const KANTE_BREITE := 5.0                         # Abtastweite der Silhouette in Texeln
