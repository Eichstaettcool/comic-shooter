// post_kontur.gdshader — v1.74 (B): Variante 2 "KONTUR" (Comic).
//
// Was er tut: duenne dunkle Kontur an Helligkeitskanten (4 Nachbarn) und
// Farb-Posterize in Stufen -> gedruckter Comic-Look, passend zu den
// prozedural gezeichneten Figuren mit 2-px-Kontur.
// Was er NICHT tut: kein Blur, kein Weiss-Anteil. Kanten werden nur dort
// gesetzt, wo wirklich ein Helligkeitsunterschied ist (Boden bleibt ruhig).
// Kosten: 5 Texture-Taps pro Pixel.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float kanten : hint_range(0.0, 1.5) = 0.85;
uniform float kanten_dicke : hint_range(1.0, 4.0) = 1.6;
// Posterize ist standardmaessig AUS (0): auf den weichen Bodenverlaeufen
// erzeugt es harte Stufenkanten, die wie Fehler aussehen. Nur die Kontur
// traegt den Comic-Look.
uniform float posterize : hint_range(0.0, 1.0) = 0.0;
uniform float stufen : hint_range(4.0, 24.0) = 12.0;
uniform vec3 kontur_farbe = vec3(0.06, 0.06, 0.09);
uniform float saettigung : hint_range(0.5, 1.6) = 1.10;

float lum(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * kanten_dicke;
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	float l = lum(c);
	float lx1 = lum(texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb);
	float lx2 = lum(texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).rgb);
	float ly1 = lum(texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb);
	float ly2 = lum(texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).rgb);
	float kante = clamp(abs(lx1 - lx2) + abs(ly1 - ly2), 0.0, 1.0);

	float ls = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(ls), c, saettigung);
	vec3 q = floor(c * stufen + vec3(0.5)) / stufen;
	c = mix(c, q, posterize);
	vec3 col = mix(c, kontur_farbe, smoothstep(0.02, 0.16, kante) * kanten);
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
