shader_type canvas_item;
// Vento compartilhado (uniforme global de mundo) e 06 · transmissão nas partes finas por máscara de espessura.
uniform sampler2D espessura : filter_nearest, hint_default_black;
uniform float transmissao = 0.0;
uniform vec4 cor_transmissao : source_color = vec4(1.0, 0.72, 0.35, 1.0);
uniform float amplitude = 1.0;
uniform float fase = 0.0;
uniform float ligado = 1.0;
global uniform float vento_mundo;
varying vec4 modulacao;     // em fragment() COLOR já vem multiplicada pela textura; guarda só a modulação
void vertex() { modulacao = COLOR; }
void fragment() {
	vec2 tam = 1.0 / TEXTURE_PIXEL_SIZE;
	float alto = 1.0 - UV.y;
	float o = sin(TIME * 2.1 + fase + floor(UV.y * tam.y / 4.0) * 0.35) * 0.6 + vento_mundo * 1.6;
	float dx = round(o * amplitude * alto * alto * 1.8);
	vec2 uv = UV - vec2(dx * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec4 c = uv.x < 0.0 || uv.x > 1.0 ? vec4(0.0) : texture(TEXTURE, uv);
	float fino = texture(espessura, uv).r * transmissao * ligado;
	fino = floor(fino * 4.0 + 0.5) / 4.0;
	c.rgb = mix(c.rgb, c.rgb * 0.5 + cor_transmissao.rgb * 0.75, fino * step(0.15, dot(c.rgb, vec3(0.4))));
	COLOR = c * modulacao;
}
