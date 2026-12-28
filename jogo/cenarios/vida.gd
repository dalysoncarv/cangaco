extends CanvasLayer
## Pássaros em bando, folhas no vento e vaga-lumes.

var _t := 0.0
var _tela := Node2D.new()

func _ready() -> void:
	layer = 1
	add_child(_tela)
	_tela.draw.connect(_pintar)

func _process(dt: float) -> void:
	_t += dt
	_tela.visible = int(Config.obter("vida")) == 1
	_tela.queue_redraw()

func _pintar() -> void:
	var fase := int(Jogo.sala_atual.substr(0, 2))
	var noite := fase in [3, 4, 6, 18]
	for i in (0 if fase in [4, 18] else 5):
		var p := Vector2(fposmod(_t * 26.0 + i * 17.0, 900.0) - 60.0, 60.0 + i % 3 * 9 + sin(_t * 2.0 + i) * 6.0)
		var asa := sin(_t * 9.0 + i) * 4.0
		_tela.draw_polyline(PackedVector2Array([p + Vector2(-5, -asa), p, p + Vector2(5, -asa)]), Color(0.12, 0.06, 0.18, 0.85), 1.0)
	for i in 34:
		var x := fposmod(i * 97.0 + _t * (14.0 + i % 5 * 9.0), 660.0) - 10.0
		var y := fposmod(i * 53.0 + _t * (4.0 + i % 3 * 7.0), 300.0) + 30.0 + sin(_t * 1.7 + i) * 8.0
		if fase in [5, 17]: _tela.draw_rect(Rect2(x, y, 2, 2), Color(0.85, 0.92, 1.0, 0.8))
		elif noite: _tela.draw_rect(Rect2(x, y, 1, 1), Color(0.8, 1.0, 0.5, 0.3 + 0.5 * absf(sin(_t * 2.0 + i))))
		else: _tela.draw_rect(Rect2(x, y, 3 if i % 2 else 2, 1), Color(0.55, 0.3, 0.16, 0.75))
