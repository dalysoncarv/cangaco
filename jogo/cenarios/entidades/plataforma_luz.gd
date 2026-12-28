class_name PlataformaLuz extends StaticBody2D
## Degrau feito de luz: acende e apaga em ritmo fixo. Pisca antes de sumir e mostra o contorno antes de voltar.

@export var ciclo := 3.0
@export var fase := 0.0              # 0 a 1: em que ponto do ciclo começa
@export var acesa := 0.62            # parte do ciclo em que segura gente
const AVISO := 0.5
var _t := 0.0
var _firme := true
var _s: Sprite2D
var _forma: CollisionShape2D
var _halo: Sprite2D

func _ready() -> void:
	add_to_group("apoio_solto")
	collision_layer = 16
	collision_mask = 0
	set_meta("superficie", "rocha")
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/plataforma_luz.png")
	_s.hframes = 3
	_s.position = Vector2(0, 8)
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_s.material = m
	add_child(_s)
	_halo = Luz.halo(Color("#A8E0FF"), 1.0, 0.9)
	_halo.scale.y = 0.4
	add_child(_halo)
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(46, 6)
	_forma.shape = r
	_forma.position = Vector2(0, 3)
	_forma.one_way_collision = true
	add_child(_forma)
	_t = fase * ciclo
	_mostrar()

func _physics_process(dt: float) -> void:
	_t = fposmod(_t + dt, ciclo)
	_mostrar()

func _mostrar() -> void:
	var fim := ciclo * acesa
	var firme := _t < fim
	if firme != _firme:
		_firme = firme
		_forma.set_deferred("disabled", not firme)
		if is_inside_tree(): Som.tocar_em("luz_liga" if firme else "luz_pisca", global_position, -12.0)
	if firme: _s.frame = 2 if fim - _t > AVISO or int(_t * 14.0) % 2 == 0 else 1
	else: _s.frame = 1 if ciclo - _t < AVISO and int(_t * 14.0) % 2 == 0 else 0
	_s.modulate.a = 1.0 if firme else 0.75
	_halo.visible = firme

## vai estar firme daqui a tantos segundos? usado pelo robô de testes
func acesa_em(seg: float) -> bool:
	return fposmod(_t + seg, ciclo) < ciclo * acesa
