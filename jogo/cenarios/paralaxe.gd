class_name Paralaxe extends Node2D
## Planos de fundo com deslocamento inteiro: cada plano arredonda uma única vez, sem cintilar.

const PLANOS := [["ceu", 0.0, 0.0, 0.0], ["nuvens_longe", 0.05, 0.03, 2.2], ["nuvens_perto", 0.09, 0.05, 4.6], ["serra_longe", 0.16, 0.07, 0.0], ["casario", 0.30, 0.13, 0.0], ["ruinas", 0.48, 0.2, 0.0]]
var fase := 1
var _tex: Array = []
var _ceu_agua: Texture2D
var _mistura := 0.0
var _t := 0.0
var camera := Vector2.ZERO
var altura_max := 0.0
var nevoa := 0.0
var luzes := 0.0             # fase 19: vilas acesas no horizonte depois do sinal
var _tex_luzes: Texture2D

func montar(f: int) -> void:
	fase = f
	_tex.clear()
	for p: Array in PLANOS:
		_tex.append(load("res://cenarios/fase%02d/fundo/%s.png" % [f, p[0]]))
	_ceu_agua = load("res://cenarios/fase02/fundo/ceu_agua.png") if f == 2 else null
	_tex_luzes = load("res://cenarios/fase19/fundo/luzes.png") if f == 19 else null
	queue_redraw()

func dia(v: float) -> void: _mistura = v

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	var ox := camera.x - 320.0
	var desce := maxf(0.0, altura_max - camera.y)
	for i in _tex.size():
		var t: Texture2D = _tex[i]
		if t == null: continue
		var p: Array = PLANOS[i]
		if i == 0:
			draw_texture(t, Vector2.ZERO)
			if _ceu_agua and _mistura > 0.0: draw_texture(_ceu_agua, Vector2.ZERO, Color(1, 1, 1, _mistura))
			continue
		var w := float(t.get_width())
		# caverna: o que seriam nuvens são estalactites; não andam sozinhas
		var anda: float = 0.0 if fase in [4, 18] else p[3]
		if fase == 13: anda += p[1] * 420.0       # vista de cima do trem em movimento
		var passo := 1.0 / maxf(1.0, Config.escala_efetiva())
		var x := -fposmod(snappedf(ox * p[1] + _t * anda, passo), w)
		var y := snappedf(desce * p[2], passo)
		while x < 640.0:
			draw_texture(t, Vector2(x, y))
			if i == 5 and fase == 19 and y > 0.0: draw_texture(t, Vector2(x, y - 360.0))      # o andaime continua até o alto da torre
			if i == 3 and _tex_luzes and luzes > 0.0:
				# as casas acendem da esquerda para a direita
				draw_texture_rect_region(_tex_luzes, Rect2(x, y, w * luzes, 360), Rect2(0, 0, w * luzes, 360), Color(1, 1, 1, 0.82 + 0.18 * sin(_t * 5.0)))
			x += w
