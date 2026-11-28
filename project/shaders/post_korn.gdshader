// post_korn.gdshader — v1.74 (B): Variante 3 "KORN" (Druck/Film).
//
// Was er tut: minimaler Glow auf sehr hellen Flaechen (4 Nachbarn, nur Anteil
// ueber 0,62) und feines, zeitlich bewegtes Korn. Gibt der flaechigen
// Comic-Grafik Struktur, ohne Farbe zu verschieben.
// Was er NICHT tut: kein globaler Weiss-Anteil, keine Unschaerfe. Der Glow
// greift nur auf Highlights, die Winterflaeche (0,90) bekommt +0,03 - weit
// unter der Sichtgrenze (Abnahme B5).
// Kosten: 5 Texture-Taps pro Pixel.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float bloom : hint_range(0.0, 0.3) = 0.08;
uniform float bloom_radius : hint_range(1.0, 4.0) = 2.0;
uniform float korn : hint_range(0.0, 0.20) = 0.030;
uniform float korn_skala : hint_range(400.0, 2400.0) = 1100.0;
uniform float zeit_skala : hint_range(0.0, 30.0) = 8.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * bloom_radius;
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	vec3 b = texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb
		+ texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).rgb
		+ texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb
		+ texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).rgb;
	b *= 0.25;
	// Schwelle 0,88: die Winterflaeche liegt bei 0,90 - mit der alten Schwelle
	// 0,62 bekam die GANZE Karte Bloom (+10,2 Helligkeit) und war wieder ein
	// Schleier. Jetzt gluehen nur echte Highlights (Spiellicht, Funken).
	vec3 hell = max(b - vec3(0.88), vec3(0.0)) * 3.0;
	c += hell * bloom;
	float n = hash(floor(SCREEN_UV * korn_skala) + vec2(floor(TIME * zeit_skala))) - 0.5;
	c += n * korn;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
