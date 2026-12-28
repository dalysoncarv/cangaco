shader_type canvas_item;
// 01 Ruído procedural preso à coordenada do mundo (semente fixa, Bayer 4x4, poucos tons)
// 02 Normais: vêm do CanvasTexture do atlas. 03 Rugosidade: máscara especular modula largura e força do realce.
uniform float forca_ruido : hint_range(0.0, 1.0) = 0.5;
uniform float rugosidade : hint_range(0.0, 1.0) = 0.8;
varying vec2 mundo;
float bayer(ivec2 p) {
	int m[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(m[(p.y & 3) * 4 + (p.x & 3)]) + 0.5) / 16.0;
}
float h(vec2 p) { return fract(sin(dot(p, vec2(41.31, 289.17))) * 7853.17); }
float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	ivec2 p = ivec2(floor(mundo));
	float n = ruido(vec2(p) / 23.0) * 0.65 + ruido(vec2(p) / 7.0) * 0.35;
	float passo = step(bayer(p), clamp((n - 0.42) * 3.2, 0.0, 1.0));
	float fundo = step(bayer(p + ivec2(1, 2)), clamp((0.34 - n) * 3.2, 0.0, 1.0));
	COLOR.rgb *= 1.0 + forca_ruido * (0.16 * passo - 0.2 * fundo);
}
void light() {
	float d = max(dot(NORMAL, LIGHT_DIRECTION), 0.0);
	float polido = SPECULAR_SHININESS.r * (1.0 - rugosidade);
	vec3 meio = normalize(LIGHT_DIRECTION + vec3(0.0, 0.0, 1.0));
	float brilho = pow(max(dot(NORMAL, meio), 0.0), mix(3.0, 42.0, 1.0 - rugosidade)) * polido * 2.4;
	LIGHT = vec4(LIGHT_COLOR.rgb * LIGHT_ENERGY * (COLOR.rgb * d + brilho), LIGHT_COLOR.a);
}
