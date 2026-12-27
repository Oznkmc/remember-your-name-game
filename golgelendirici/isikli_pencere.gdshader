shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D oda : source_color, filter_linear_mipmap;
varying float hangi;
void vertex() { hangi = INSTANCE_CUSTOM.x; }
void fragment() { ALBEDO = texture(oda, vec2((UV.x * 0.96 + 0.02) * 0.25 + hangi, UV.y)).rgb * COLOR.rgb * 1.25; }
