class_name Ui extends RefCounted
## Peças comuns da interface: fonte Cordel, molduras violeta, teclas e botões de controle.

const CREME := Color("#FFF0CE")
const BRANCO := Color("#FFF9ED")
const OURO := Color("#FFD154")
const LILAS := Color("#C771F5")
const APAGADO := Color("#8f7fa6")
const VERMELHO := Color("#E51F3A")
const TINTA := Color("#100C24")

static var _fontes: Dictionary = {}
static var _tema: Theme

static func fonte(negrito := false) -> Font:
	var n := "res://fontes/cordel%s.fnt" % ("_negrito" if negrito else "")
	if not _fontes.has(n): _fontes[n] = load(n)
	return _fontes[n]

static func tema() -> Theme:
	if _tema: return _tema
	_tema = Theme.new()
	_tema.default_font = fonte()
	_tema.default_font_size = 14
	_tema.set_color("font_color", "Label", CREME)
	_tema.set_constant("line_spacing", "Label", 1)
	return _tema

static func rotulo(texto := "", cor := CREME, negrito := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.theme = tema()
	l.add_theme_color_override("font_color", cor)
	if negrito: l.add_theme_font_override("font", fonte(true))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## rótulo com contorno escuro de 1 px, para ler sobre o mundo
static func rotulo_mundo(texto := "", cor := BRANCO) -> Label:
	var l := rotulo(texto, cor, true)
	l.add_theme_color_override("font_shadow_color", TINTA)
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

static func moldura(nome: String, canto := 8, dentro := 10) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://interfaces/tema/%s.png" % nome)
	s.set_texture_margin_all(canto)
	s.set_content_margin_all(dentro)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return s

static func painel(nome := "painel", canto := 12, dentro := 12) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", moldura(nome, canto, dentro))
	p.theme = tema()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

static func imagem(caminho: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(caminho)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func caixa(vertical := false, espaco := 4) -> BoxContainer:
	var b: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	b.add_theme_constant_override("separation", espaco)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b
