// v1.72 (A1): Jahreszeit-Farbe fuer Welt-Props (Baeume, Buesche, Blueten).
//
// Warum ein Shader: modulate kann nur MULTIPLIZIEREN. Damit laesst sich eine
// gruene Palme nicht "beschneien" - ein Multiplikator macht sie dunkler, nicht
// heller/entfaerbt. Der Shader mischt zusaetzlich Richtung Schneefarbe
// (additiver Weiss-Anteil), bleibt aber genauso billig wie modulate.
//
// Ein EINZIGES Material wird von allen Props geteilt: ein Wechsel setzt nur die
// Uniforms um, keine Knoten, keine Texturen, keine Positionsaenderung.
shader_type canvas_item;

uniform float snow : hint_range(0.0, 1.0) = 0.0;
// v1.74 (F): Props waren je Biom unterschiedlich dunkel (gemessen: Erde 0,39 /
// Dschungel 0,36 / Mars 0,37 / Elektro 0,30 mittlere Luminanz). Ein GAMMA < 1
// hebt die Mitttoene an, ohne Farben zu entsaettigen (kein Weiss-Anteil, kein
// Schleier) - die Konturen bleiben dunkel.
uniform float helligkeit : hint_range(0.5, 1.0) = 1.0;
uniform vec4 snow_color : source_color = vec4(0.93, 0.96, 1.0, 1.0);

// --- Sonne (v1.76) -------------------------------------------------------
// Ausbreitungsrichtung des Lichts (Welt-/Bildschirmachsen, y zeigt nach unten).
// Wird von map_generator._season_material() aus LichtWerte.RICHTUNG gesetzt -
// dieselbe Zahl benutzt der Schattenversatz, damit Licht und Schatten passen.
uniform vec2 sonne_richtung = vec2(0.70710678, 0.70710678);
uniform float sonne_kante : hint_range(0.0, 1.0) = 0.45;   // Kantenlicht zur Sonne
uniform float sonne_oben : hint_range(0.0, 1.0) = 0.30;    // hoehere Pixel heller
uniform float sonne_grund : hint_range(0.0, 1.0) = 0.75;   // Sockel, nie ganz dunkel
uniform float kante_breite : hint_range(1.0, 8.0) = 4.0;   // Silhouetten-Abtastung in Texeln

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;          // COLOR = modulate des Sprites
	if (helligkeit < 0.999) {
		c.rgb = pow(max(c.rgb, vec3(0.0)), vec3(helligkeit));
	}
	float m = snow * c.a;                            // Randpixel nicht ausbleichen
	c.rgb = mix(c.rgb, snow_color.rgb, m);
	COLOR = c;
}


void light() {
	// v1.76: Das Licht wird AN DER SILHOUETTE DIESES SPRITES geformt, nicht am
	// Bildschirm. 4 Taps auf den Alpha-Kanal der eigenen Textur ergeben eine
	// Flaechennormale; Licht von oben links beleuchtet dann Kanten oben links
	// und laesst den Sockel unten rechts im Ambient.
	// Laeuft nur im Licht-Durchlauf und nur fuer Props (der Boden hat dieses
	// Material nicht).
	vec2 t = TEXTURE_PIXEL_SIZE * kante_breite;
	float al = texture(TEXTURE, UV - vec2(t.x, 0.0)).a;
	float ar = texture(TEXTURE, UV + vec2(t.x, 0.0)).a;
	float au = texture(TEXTURE, UV - vec2(0.0, t.y)).a;
	float ad = texture(TEXTURE, UV + vec2(0.0, t.y)).a;

	vec2 g = vec2(ar - al, ad - au);                 // Gradient zeigt ins Innere
	float gl = length(g);
	vec2 n = gl > 0.0001 ? -g / gl : vec2(0.0);      // Flaechennormale zeigt nach aussen
	// sonne_richtung zeigt, wohin das Licht LAEUFT -> zur Sonne ist die Gegenrichtung.
	vec2 zur_sonne = -sonne_richtung / max(length(sonne_richtung), 0.0001);

	float kante = clamp(dot(n, zur_sonne), 0.0, 1.0);
	float hoehe = 1.0 - UV.y;                       // oben = 1, unten = 0
	float form = clamp(sonne_grund + sonne_kante * kante + sonne_oben * hoehe, 0.0, 1.6);
	// v1.76b: Lage im Lichtfeld. SCREEN_UV ist auch in light() verfuegbar -
	// damit steht ein Objekt oben links im Hellen und unten rechts im Schatten,
	// genau wie der Boden. Ohne diesen Anteil blieben die Props eine eigene,
	// unbeleuchtete Insel im warmen Bild.
	vec2 achse = normalize(sonne_richtung);
	float feld = clamp(dot(SCREEN_UV - vec2(0.5), achse) + 0.5, 0.0, 1.0);
	float im_licht = mix(1.25, 0.72, pow(feld, 0.8));
	// Zwei Anteile: diffus (unabhaengig vom Albedo, damit auch dunkle Objekte
	// Licht bekommen) + albedo-gebunden (Farbe bleibt erhalten).
	vec3 diffus = LIGHT_COLOR.rgb * (0.30 + 0.70 * COLOR.rgb);
	// v1.76c: Die sonnenzugewandte Kante bekommt zusaetzlich reine Sonnenfarbe -
	// das ist der warme Rand, an dem man die Lichtrichtung am Objekt selbst sieht.
	vec3 kantenlicht = LIGHT_COLOR.rgb * kante * kante * 0.55;
	LIGHT = vec4(diffus * LIGHT_ENERGY * form * im_licht + kantenlicht * LIGHT_ENERGY,
		LIGHT_COLOR.a);
}
