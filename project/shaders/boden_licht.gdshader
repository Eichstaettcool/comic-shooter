// boden_licht.gdshader — v1.76: gerichtetes Licht auf dem BODEN-Sprite.
//
// Warum nicht als Bildschirm-Ebene: Ein Screen-Pass sieht nur Pixel und wirkt
// als Schleier. Dieser Shader liegt auf dem Boden-Sprite selbst (eine Textur
// über die ganze Karte) und rechnet mit dessen UV - also mit der Lage IM BILD,
// nicht mit einer Kopie des Bildschirms. Es entsteht ein echter Verlauf:
// Sonnenseite oben links warm, Schattenseite unten rechts kuehl.
//
// Kein Blur, kein Bloom, kein "lift" (die drei Dinge, die den milchigen
// Schleier erzeugt haben). Nur Multiplikation + additive Waerme.
shader_type canvas_item;

// Ausbreitungsrichtung des Lichts (Bildschirm-/Weltachsen, y zeigt nach unten).
uniform vec2 licht_von = vec2(0.70710678, 0.70710678);
// Achtung: Das ist die Richtung, in die das Licht LAEUFT. Die Sonne steht
// gegenueber (oben links). Wird von map_generator aus derselben Zahl gesetzt
// wie der Schattenversatz.
uniform vec3 warm : source_color = vec3(1.30, 1.10, 0.82);
uniform vec3 kuehl : source_color = vec3(0.66, 0.74, 0.96);
uniform float staerke : hint_range(0.0, 1.4) = 1.15;
uniform float weichheit : hint_range(1.0, 4.0) = 1.2;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	// Lage entlang der Lichtachse: 0 = Sonnenseite, 1 = Schattenseite.
	// v1.76: SCREEN_UV statt UV. Bei einer Sonne ist die Lichtquelle unendlich
	// weit weg - der Verlauf bleibt deshalb am Bildschirm stehen und wandert
	// nicht mit der Karte. Der Boden ist weiterhin das einzige Objekt, das
	// diesen Verlauf traegt (Props/Figuren bekommen ihr Licht in light()).
	vec2 achse = normalize(licht_von);
	float t = clamp(dot(SCREEN_UV - vec2(0.5), achse) + 0.5, 0.0, 1.0);
	// Weiche Verteilung: kein harter Verlauf, aber klar gerichtet.
	float s = pow(clamp(t, 0.0, 1.0), weichheit * 0.5);
	vec3 farbe = mix(warm, kuehl, s);
	// Auf die Mittelloene normiert, damit die Karte nicht insgesamt heller wird:
	// nur die Richtung soll sichtbar sein, nicht ein Schleier.
	vec3 faktor = mix(vec3(1.0), farbe, staerke);
	c.rgb = clamp(c.rgb * faktor, 0.0, 1.0);
	COLOR = c;
}
