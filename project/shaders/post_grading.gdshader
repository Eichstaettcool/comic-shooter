// post_grading.gdshader — v1.74 (B): Variante 1 "GRADING".
//
// Was er tut: Farbe, nicht Weichzeichnen. Saettigung, Kontrast als Kurve um
// 0,5, kuehle Schatten / warme Lichter, sehr leichte Vignette.
// Was er NICHT tut: kein Blur, kein "lift" (kein Anheben der Schwarztiefe),
// kein Vollflaechiger Weiss-Anteil. Genau diese drei haben den alten
// Soft-Look auf der Winterkarte als milchigen Schleier sichtbar gemacht.
// Kosten: 1 Texture-Tap pro Pixel.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float saettigung : hint_range(0.5, 1.6) = 1.12;
uniform float kontrast : hint_range(0.90, 1.30) = 1.02;
uniform vec3 schatten_tint = vec3(0.020, 0.032, 0.060);
uniform vec3 licht_tint = vec3(0.030, 0.020, 0.000);
uniform float vignette : hint_range(0.0, 0.6) = 0.18;

void fragment() {
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saettigung);
	// Kontrast als Mischung (nicht voll): eine reine Multiplikation um 0,5
	// hebt auf einer fast weissen Winterflaeche (228/255) die Helligkeit um
	// +7 - genau der Schleier-Effekt, den die Abnahme B5 verbietet.
	c = mix(c, (c - vec3(0.5)) * kontrast + vec3(0.5), 0.5);
	c += schatten_tint * (1.0 - l) * 0.6;
	c += licht_tint * l * 0.4;
	float vig = smoothstep(0.35, 1.05, length(SCREEN_UV - vec2(0.5)) * 1.40);
	c *= 1.0 - vignette * vig;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
