// post_sonne.gdshader — v1.75: Sonnenlicht statt Filter.
//
// Warum anders als die drei Filter: Der Nutzer will KEINEN Bildfilter, sondern
// Licht. Also eine klar erkennbare Einstrahlungsrichtung (oben links), warmes,
// weiches Licht auf hellen Flaechen und eine kuehle Schattenseite gegenueber.
// Dieselbe Richtung tragen die Propschlagschatten im Spiel (map_generator
// SHADOW_LICHT_VERSATZ), damit Licht und Schatten zusammenpassen.
//
// Was er NICHT tut: kein Blur, kein pauschales Aufhellen dunkler Flaechen
// (das war der milchige Schleier), kein Posterize.
// Kosten: 1 Texture-Tap pro Pixel.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

// Richtung, aus der das Licht kommt (normiert, Bildschirm-Koordinaten).
uniform vec2 licht_von = vec2(-0.72, -0.69);
uniform vec3 licht_farbe : source_color = vec3(1.00, 0.84, 0.55);
uniform vec3 schatten_farbe : source_color = vec3(0.42, 0.50, 0.78);

uniform float licht_staerke : hint_range(0.0, 1.2) = 0.58;
uniform float schatten_staerke : hint_range(0.0, 0.8) = 0.34;
uniform float weichheit : hint_range(0.1, 1.0) = 0.62;
uniform float waerme : hint_range(0.0, 0.5) = 0.07;

void fragment() {
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));

	// Lage entlang der Lichtachse: 0 = Lichtseite (oben links), 1 = Schattenseite.
	vec2 achse = normalize(licht_von);
	float t = clamp(dot(SCREEN_UV - vec2(0.5), achse) + 0.5, 0.0, 1.0);
	// Weiche Verteilung: kein harter Verlauf, aber klar gerichtet.
	float licht = pow(1.0 - t, 1.0 + weichheit);
	float dunkel = pow(t, 1.0 + weichheit);

	// Warmes Licht nur dort, wo schon Helligkeit ist (soft, kein Schleier).
	c += licht_farbe * licht_staerke * licht * (0.35 + 0.65 * l);
	// Kuehle Schattenseite: Farbe Richtung Blau, Helligkeit runter.
	c = mix(c, c * schatten_farbe, schatten_staerke * dunkel);
	// Ganz leichte Waerme auf der Lichtseite (auffaellig, aber nicht orange).
	c += vec3(waerme, waerme * 0.55, 0.0) * licht * (0.4 + 0.6 * l);

	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
