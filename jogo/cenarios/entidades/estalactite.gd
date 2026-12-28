class_name Estalactite extends Node2D
## Pedra do teto: treme quando alguém passa embaixo, cai, quebra e renasce.

const AVISO := 0.5
var _s: Sprite2D
var _t := 0.0
var _estado := 0         # 0 firme, 1 tremendo, 2 caindo, 3 quebrada
var _v := 0.0
var _casa := Vector2.ZERO
var _area: Area2D

func _ready() -> void:
	add_to_group("estalactite")
	z_index = 3
	_s = Sprite2D.new()
	_s.texture = load("res://cenarios/objetos/estalactite.png")
	_s.centered = false
	_s.offset = Vector2(-9, -3)
	add_child(_s)
	_casa = position
	_area = Area2D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(9, 30)
	f.shape = r
	f.position = Vector2(0, 19)
	_area.add_child(f)
	add_child(_area)

func _physics_process(dt: float) -> void:
	_t += dt
	match _estado:
		0:
			var s := get_tree().get_first_node_in_group("severino") as Severino
			if s == null or not s.no_controle(): return
			var d := s.global_position - global_position
			# conta com a corrida: começa a tremer um pouco antes
			if absf(d.x + s.velocity.x * 0.35) < 26.0 and d.y > 20.0 and d.y < 300.0:
				_ir(1)
				Som.tocar_em("telha_range", global_position, 0.0, true)
		1:
			_s.position.x = roundf(sin(_t * 70.0) * 1.4)
			if _t >= AVISO * (1.5 if Config.obter("assistida") else 1.0):
				_s.position.x = 0
				_v = 40.0
				_ir(2)
		2:
			_v = minf(_v + 900.0 * dt, 430.0)
			var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, 30), global_position + Vector2(0, 38 + _v * dt), 17)
			var b := get_world_2d().direct_space_state.intersect_ray(q)
			for c in _area.get_overlapping_bodies():
				if c is Severino: c.sofrer(global_position)
			if not b.is_empty() or _t > 3.0:
				Som.tocar_em("gelo_quebra", global_position, -2.0)
				Efeito.estilhacos(get_parent(), position + Vector2(0, 30), Color("#8878B8"), 10, 120.0)
				if Jogo.mundo and Jogo.mundo.na_tela(global_position): Jogo.mundo.tremer(2.0, 0.12)
				_s.visible = false
				_ir(3)
			else: position.y += _v * dt
		3:
			if _t > 3.5:
				position = _casa
				_s.visible = true
				_s.modulate.a = 0.0
				create_tween().tween_property(_s, "modulate:a", 1.0, 0.5)
				_ir(0)

func _ir(e: int) -> void:
	_estado = e
	_t = 0.0
