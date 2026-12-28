shader_type canvas_item;
// prévia local: o HUD e os menus não passam pela curva de tons, então a moldura repete brilho e contraste aqui
global uniform float previa_brilho;
global uniform float previa_contraste;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(clamp(((c.rgb - 0.5) * previa_contraste + 0.5) * previa_brilho, 0.0, 1.0), 1.0);
}
