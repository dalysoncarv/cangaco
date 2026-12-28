shader_type canvas_item;
// 07 · reflexo planar: amostra espelhada da tela já desenhada, recortada por este retângulo de água, ondulação de 1–2 px.
// 08 · cáusticas: dois padrões lentos em dois níveis, só na faixa submersa. Aproximações 2D.
uniform sampler2D tela : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D caustica : filter_nearest, repeat_enable;
uniform vec2 tamanho = vec2(160.0, 48.0);
uniform vec2 origem = vec2(0.0);
uniform float reflexo = 1.0;
uniform float forca_caustica = 1.0;
uniform vec4 clara : source_color = vec4(0.53, 0.85, 0.73, 1.0);
uniform vec4 media : source_color = vec4(0.26, 0.61, 0.56, 1.0);
uniform vec4 funda : source_color = vec4(0.10, 0.21, 0.25, 1.0);
void fragment() {
	vec2 p = floor(UV * tamanho);
	vec2 px = SCREEN_PIXEL_SIZE;
	float prof = p.y;
	vec3 baixo = texture(tela, SCREEN_UV).rgb;
	float onda = round(sin(p.y * 0.55 + TIME * 2.3) * 1.2 + sin(p.x * 0.11 + TIME * 1.1) * 0.8);
	vec2 esp = vec2(SCREEN_UV.x + onda * px.x, SCREEN_UV.y + (2.0 * prof + 1.0) * px.y);
	// no perfil Compatibility o eixo Y da textura de tela já acompanha SCREEN_UV: subir na tela é diminuir UV.y
	esp.y = SCREEN_UV.y - (2.0 * prof + 1.0) * px.y;
	vec3 ref = texture(tela, clamp(esp, vec2(0.0), vec2(1.0))).rgb;
	float k = clamp(prof / 46.0, 0.0, 1.0);
	vec3 agua = mix(media.rgb, funda.rgb, floor(k * 4.0 + 0.5) / 4.0);
	vec3 c = mix(baixo * vec3(0.55, 0.8, 0.85), agua, 0.55);
	c = mix(c, ref * vec3(0.72, 0.9, 0.95), reflexo * (1.0 - k) * 0.55);
	vec2 m = (p + origem);
	float a = texture(caustica, floor(m + vec2(TIME * 5.0, TIME * 2.0)) / 64.0).r;
	float b = texture(caustica, floor(m * vec2(1.0, 1.0) + vec2(-TIME * 4.0, 23.0 + TIME * 1.5)) / 64.0).r;
	float ca = step(0.55, a) * step(0.55, b) + 0.5 * step(0.55, max(a, b)) * step(0.35, min(a, b));
	c += forca_caustica * ca * vec3(0.16, 0.22, 0.17) * step(5.0, prof);
	if (prof < 1.0) c = clara.rgb;
	else if (prof < 2.0) c = mix(c, clara.rgb, 0.45);
	else if (prof < 14.0 && mod(p.x + floor(TIME * 9.0) + prof * 13.0, 47.0) < 9.0 && mod(prof, 5.0) < 1.0) c = mix(c, clara.rgb, 0.6);
	COLOR = vec4(c, 1.0);
}
