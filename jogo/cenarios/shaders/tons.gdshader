shader_type canvas_item;
// 12 · Mapeamento de tons: aproximação artística inspirada em ACES (ombro suave nos realces, pé nas sombras),
// aplicada uma vez, no espaço de saída do perfil Compatibility. NÃO é a transformação ACES oficial. O HUD fica fora.
uniform sampler2D tela : hint_screen_texture, filter_nearest, repeat_disable;
uniform float brilho = 1.0;
uniform float contraste = 1.0;
uniform float curva : hint_range(0.0, 1.0) = 0.8;
vec3 ombro(vec3 x) {
	vec3 c = clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
	return c;
}
void fragment() {
	vec3 c = texture(tela, SCREEN_UV).rgb;
	vec3 lin = pow(c, vec3(2.2));
	vec3 t = pow(ombro(lin * 0.92), vec3(1.0 / 2.2));
	c = mix(c, t, curva * 0.55);
	c = (c - 0.5) * contraste + 0.5;
	c *= brilho;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
