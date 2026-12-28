shader_type canvas_item;
// 02 e 03 em peças de metal: relevo revisado a partir da luminância do próprio desenho (rebite claro = saliente, fenda escura = funda)
// e rugosidade baixa, que concentra o realce. A pedra usa terreno.gdshader com rugosidade alta. Aproximação 2D de material.
uniform float relevo = 1.6;
uniform float rugosidade : hint_range(0.0, 1.0) = 0.18;
float alt(vec4 c) { return dot(c.rgb, vec3(0.3, 0.59, 0.11)) * c.a; }
varying vec4 modulacao;     // em fragment() COLOR já vem multiplicada pela textura; guarda só a modulação
void vertex() { modulacao = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE;
	float dx = alt(texture(TEXTURE, UV + vec2(px.x, 0.0))) - alt(texture(TEXTURE, UV - vec2(px.x, 0.0)));
	float dy = alt(texture(TEXTURE, UV + vec2(0.0, px.y))) - alt(texture(TEXTURE, UV - vec2(0.0, px.y)));
	NORMAL = normalize(vec3(-dx * relevo, -dy * relevo, 1.0));
	COLOR = c * modulacao;
}
void light() {
	float d = max(dot(NORMAL, LIGHT_DIRECTION), 0.0);
	vec3 meio = normalize(LIGHT_DIRECTION + vec3(0.0, 0.0, 1.0));
	float brilho = pow(max(dot(NORMAL, meio), 0.0), mix(3.0, 42.0, 1.0 - rugosidade)) * (1.0 - rugosidade) * 1.1;
	LIGHT = vec4(LIGHT_COLOR.rgb * LIGHT_ENERGY * (COLOR.rgb * d + brilho * step(0.12, dot(COLOR.rgb, vec3(0.4)))), LIGHT_COLOR.a);
}
