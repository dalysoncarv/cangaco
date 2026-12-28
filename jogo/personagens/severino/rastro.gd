class_name Rastro extends Node2D
## Riscos claros do dash e silhuetas que somem em passos, sem transparência suave.

var _dir := Vector2.RIGHT
var _dono: Node2D
var _pontos: Array[Vector2] = []
var _t := 0.0
const VIDA := 0.34

static func criar(pai: Node, dono: Node2D, dir: Vector2) -> void:
	var r := Rastro.new()
	r._dir = dir
	r._dono = dono
	r.z_index = -1
	pai.add_child(r)

static func fantasma(pai: Node, s: AnimatedSprite2D) -> void:
	var f := Sprite2D.new()
	f.texture = s.sprite_frames.get_frame_texture(s.animation, s.frame)
	f.flip_h = s.flip_h
	f.position = s.global_position
	f.modulate = Color(0.78, 0.45, 1.0, 0.55)
	f.z_index = -1
	pai.add_child(f)
	var t := f.create_tween()
	t.tween_interval(0.06)
	t.tween_callback(func() -> void: f.modulate.a = 0.3)
	t.tween_interval(0.07)
	t.tween_callback(f.queue_free)

func _physics_process(dt: float) -> void:
	_t += dt
	if _t < 0.15 and is_instance_valid(_dono):
		_pontos.append(_dono.global_position + Vector2(0, -17))
	if _t > VIDA:
		queue_free()
	queue_redraw()

func _draw() -> void:
	if _pontos.size() < 2: return
	var a := _pontos[0] - _dir * 12.0
	var b := _pontos[-1] - _dir * 10.0
	var n := _dir.orthogonal()
	var some := clampf((_t - 0.12) / (VIDA - 0.12), 0.0, 1.0)
	for k in 6:
		var lado := (k - 2.5) * 3.6
		var ini := lerpf(0.0, 0.85, some) + (k * 37 % 10) * 0.02
		var fim := 1.0 - (k * 53 % 10) * 0.045
		if ini >= fim: continue
		var p0 := a.lerp(b, ini) + n * lado
		var p1 := a.lerp(b, fim) + n * lado * 0.55
		var c := [Color("#D4D9FF"), Color("#FFF9ED"), Color("#8198DA")][k % 3] as Color
		var m := int(p0.distance_to(p1))
		for i in m:
			var u := float(i) / m
			var g := 1 if u < 0.35 or u > 0.9 else 2
			draw_rect(Rect2((p0.lerp(p1, u) + n * sin(u * 9.0 + k) * 0.8).round() - global_position, Vector2(g, g)), c)
