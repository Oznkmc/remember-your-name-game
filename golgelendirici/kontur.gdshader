shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// Ters yüzey konturu; kalınlık 1080p ekranda piksel cinsindendir.

uniform float kalinlik = 2.5;
uniform float geri = 0.008; // iç kıvrımlarda noktalanmayı önler (metre)
uniform vec3 kontur_rengi : source_color = vec3(0.035, 0.032, 0.05);

void vertex() {
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 yon = n.xy / max(length(n.xy), 0.35);
	float px = kalinlik * VIEWPORT_SIZE.y / 1080.0;
	float azami = 0.0045 * PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y * 0.5 / max(p.w, 0.01); // yakında şişmesin, uzakta boğmasın
	px = min(px, azami * max(kalinlik / 2.5, 0.4));
	vec4 q = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0) - vec4(0.0, 0.0, geri, 0.0));
	p.z = q.z / q.w * p.w;
	p.xy += yon * px * 2.0 / VIEWPORT_SIZE * p.w;
	POSITION = p;
}

void fragment() {
	ALBEDO = kontur_rengi;
}
