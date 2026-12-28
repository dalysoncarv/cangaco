class_name Telha extends StaticBody2D
## Telha solta: range, cede e reaparece. A silenciosa não range nem cai e guarda a matriz.

@export var silenciosa := false
@export var espera := 0.55
@export var retorno := 2.2
signal pisada
var _sprite: AnimatedSprite2D
var _forma: CollisionShape2D
var _t := 0.0
var _estado := 0      # 0 firme, 1 rangendo, 2 caída
var _peso := 0.0

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	add_to_group("telha")
	set_meta("superficie", "telha")
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = load("res://cenarios/objetos/telha.tres")
	_sprite.centered = false
	_sprite.position = Vector2(-17, -1)
	_sprite.play("firme")
	add_child(_sprite)
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(32, 10)
	_forma.shape = r
	_forma.position = Vector2(0, 5)
	add_child(_forma)

## chamado por Severino a cada quadro em que pisa aqui
func pisar(dt: float) -> void:
	if silenciosa:
		_peso += dt
		if _peso > 0.35 and _peso - dt <= 0.35:
			pisada.emit()
		return
	if _estado == 0:
		_estado = 1
		_t = 0.0
		_sprite.play("range")
		Som.tocar_em("telha_range", global_position)

func _physics_process(dt: float) -> void:
	if _estado == 0:
		return
	_t += dt
	if _estado == 1 and _t >= espera * Jogo_janela():
		_estado = 2
		_t = 0.0
		_forma.set_deferred("disabled", true)
		Som.tocar_em("telha_quebra", global_position)
		Efeito.estilhacos(get_parent(), global_position + Vector2(0, 5), Color("#B94846"), 7)
		_sprite.visible = false
	elif _estado == 2 and _t >= retorno:
		var sev := get_tree().get_first_node_in_group("severino") as Node2D
		if sev and Rect2(global_position - Vector2(24, 6), Vector2(48, 40)).has_point(sev.global_position):
			return      # nunca reaparece em cima de alguém
		_estado = 0
		_forma.set_deferred("disabled", false)
		_sprite.visible = true
		_sprite.play("firme")
		Efeito.poeira(get_parent(), global_position + Vector2(0, 8))

func Jogo_janela() -> float:
	return 1.5 if Config.obter("assistida") else 1.0
