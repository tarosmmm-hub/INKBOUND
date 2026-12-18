## Escribe el Input Map de INKBOUND en project.godot.
## Uso: godot --headless --path . --script res://tools/setup_input_map.gd
## Se mantiene como script para que los controles por defecto estén documentados en código.
extends SceneTree


func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e


func _joy_button(button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	return e


func _joy_axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e


func _initialize() -> void:
	var actions: Dictionary[String, Array] = {
		# Mover: WASD + stick izquierdo.
		"move_up": [_key(KEY_W), _joy_axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_down": [_key(KEY_S), _joy_axis(JOY_AXIS_LEFT_Y, 1.0)],
		"move_left": [_key(KEY_A), _joy_axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [_key(KEY_D), _joy_axis(JOY_AXIS_LEFT_X, 1.0)],
		# Lanzar kunai: flechas + botones de cara (como en el documento de arte).
		"shoot_up": [_key(KEY_UP), _joy_button(JOY_BUTTON_Y)],
		"shoot_down": [_key(KEY_DOWN), _joy_button(JOY_BUTTON_A)],
		"shoot_left": [_key(KEY_LEFT), _joy_button(JOY_BUTTON_X)],
		"shoot_right": [_key(KEY_RIGHT), _joy_button(JOY_BUTTON_B)],
		# Dash-charco: Espacio / Shift / gatillos superiores.
		"dash": [_key(KEY_SPACE), _key(KEY_SHIFT), _joy_button(JOY_BUTTON_RIGHT_SHOULDER), _joy_button(JOY_BUTTON_LEFT_SHOULDER)],
		# Objetos (Fase 2): activo con E / gatillo derecho; sello de lacre con Q / gatillo izquierdo.
		"use_item": [_key(KEY_E), _joy_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"use_seal": [_key(KEY_Q), _joy_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		"pause": [_key(KEY_ESCAPE), _joy_button(JOY_BUTTON_START)],
		"restart": [_key(KEY_R), _joy_button(JOY_BUTTON_BACK)],
		"debug_toggle": [_key(KEY_F3)],
	}
	for action: String in actions:
		var events: Array = actions[action]
		ProjectSettings.set_setting("input/" + action, {"deadzone": 0.25, "events": events})
	var err := ProjectSettings.save()
	print("Input map guardado: ", error_string(err))
	quit(0 if err == OK else 1)
