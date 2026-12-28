shader_type canvas_item;
// 09 · contorno rasante: 1 px claro só na borda voltada para a luz. A direção é do mundo, então vale também espelhado.
uniform vec2 direcao_luz = vec2(1.0, -1.0);
uniform vec4 cor_luz : source_color = vec4(1.0, 0.85, 0.6, 1.0);
uniform float forca = 0.75;
uniform float clarao : hint_range(0.0, 1.0) = 0.0;
varying vec4 modulacao;     // em fragment() COLOR já vem multiplicada pela textura; guarda só a modulação
void vertex() { modulacao = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE;
	// o contorno escuro ocupa 1 px: procura o vazio a 2 px na direção da luz
	vec2 d = vec2(sign(direcao_luz.x), sign(direcao_luz.y));
	vec2 dudx = vec2(dFdx(UV.x), dFdy(UV.y));
	d *= vec2(sign(dudx.x + 1e-9), sign(dudx.y + 1e-9));
	float vazio = max(1.0 - texture(TEXTURE, UV + vec2(d.x * 2.0, 0.0) * px).a, 1.0 - texture(TEXTURE, UV + vec2(0.0, d.y * 2.0) * px).a);
	float borda = vazio * step(0.5, c.a) * step(0.13, dot(c.rgb, vec3(0.4)));
	c.rgb = mix(c.rgb, mix(c.rgb, cor_luz.rgb, 0.8), borda * forca);
	c.rgb = mix(c.rgb, vec3(1.0, 0.98, 0.93), clarao);
	COLOR = c * modulacao;
}
