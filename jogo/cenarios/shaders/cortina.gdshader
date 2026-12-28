shader_type canvas_item;
// Cortina em grãos de xilogravura: varredura diagonal quantizada por Bayer 4x4 na grade de 640x360.
uniform float progresso : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tinta : source_color = vec4(0.0627, 0.0471, 0.1412, 1.0);
float bayer(ivec2 p) {
	int m[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(m[(p.y & 3) * 4 + (p.x & 3)]) + 0.5) / 16.0;
}
void fragment() {
	ivec2 p = ivec2(UV * vec2(640.0, 360.0)) / 2;
	float v = progresso * 1.7 - (UV.x * 0.55 + UV.y * 0.15);
	COLOR = vec4(tinta.rgb, step(bayer(p), v));
}
