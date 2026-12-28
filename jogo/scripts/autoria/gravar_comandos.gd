extends SceneTree
## Grava os comandos padrão no InputMap do projeto (aparecem em Projeto > Configurações > Mapa de entrada).
## Uso: godot --headless --path jogo --script res://scripts/autoria/gravar_comandos.gd

func tecla(k: Key) -> InputEventKey:
	var e := InputEventKey.new(); e.physical_keycode = k; e.device = -1; return e
func botao(b: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new(); e.button_index = b; e.device = -1; return e
func eixo(a: JoyAxis, v: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; e.device = -1; return e

func _init() -> void:
	var m := {
		"esquerda": [tecla(KEY_A), tecla(KEY_LEFT), eixo(JOY_AXIS_LEFT_X, -1), botao(JOY_BUTTON_DPAD_LEFT)],
		"direita": [tecla(KEY_D), tecla(KEY_RIGHT), eixo(JOY_AXIS_LEFT_X, 1), botao(JOY_BUTTON_DPAD_RIGHT)],
		"cima": [tecla(KEY_W), tecla(KEY_UP), eixo(JOY_AXIS_LEFT_Y, -1), botao(JOY_BUTTON_DPAD_UP)],
		"baixo": [tecla(KEY_S), tecla(KEY_DOWN), eixo(JOY_AXIS_LEFT_Y, 1), botao(JOY_BUTTON_DPAD_DOWN)],
		"pular": [tecla(KEY_SPACE), botao(JOY_BUTTON_A)],
		"dash": [tecla(KEY_SHIFT), botao(JOY_BUTTON_X)],
		"lenco": [tecla(KEY_J), eixo(JOY_AXIS_TRIGGER_RIGHT, 1)],
		"interagir": [tecla(KEY_E), botao(JOY_BUTTON_Y)],
		"pausar": [tecla(KEY_ESCAPE), botao(JOY_BUTTON_START)],
		"reiniciar": [tecla(KEY_R), botao(JOY_BUTTON_BACK)],
	}
	for a: String in m:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.4, "events": m[a]})
	print("comandos gravados: ", error_string(ProjectSettings.save()))
	quit()
