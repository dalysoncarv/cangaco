shader_type canvas_item;
// 10 · Névoa: planos translúcidos recortados em degraus, com paralaxe própria e feixes de luar. Aproximação 2D.
uniform vec2 camera = vec2(0.0);
uniform int planos = 3;
uniform vec4 cor : source_color = vec4(0.51, 0.6, 0.86, 1.0);
uniform float densidade = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.31, 289.17))) * 7853.17); }
float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float bayer(ivec2 p) {
	int m[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(m[(p.y & 3) * 4 + (p.x & 3)]) + 0.5) / 16.0;
}
void fragment() {
	vec2 tela = floor(UV * vec2(640.0, 360.0));
	float a = 0.0;
	for (int k = 0; k < planos; k++) {
		float fk = float(k);
		vec2 q = tela + vec2(floor(camera.x * (0.12 + 0.13 * fk) + TIME * (3.0 + 4.0 * fk)), 0.0);
		float alt = ruido(vec2(q.x / (90.0 + 30.0 * fk), fk * 7.0)) * 46.0 + ruido(vec2(q.x / 26.0, fk * 3.0 + 9.0)) * 12.0;
		float topo = 250.0 + fk * 26.0 - alt;
		float d = clamp((tela.y - topo) / 60.0, 0.0, 1.0) * (0.17 + 0.03 * fk);
		a += floor(d * 24.0 + bayer(ivec2(tela))) / 24.0;
	}
	// feixes de luar
	float f = fract((tela.x + tela.y * 0.55 + camera.x * 0.1) / 170.0);
	float faixa = step(0.62, f) * step(f, 0.80) + 0.6 * step(0.86, f) * step(f, 0.92);
	a += planos > 1 ? faixa * 0.05 * (1.0 - tela.y / 420.0) : 0.0;
	COLOR = vec4(cor.rgb, clamp(a * densidade, 0.0, 0.6));
}
