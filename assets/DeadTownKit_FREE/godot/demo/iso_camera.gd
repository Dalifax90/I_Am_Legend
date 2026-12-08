extends Camera2D
## Demo camera: right/middle-drag to pan, mouse wheel or +/- to zoom.


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE)):
		position -= event.relative / zoom
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(1.15)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(1.0 / 1.15)
	elif event is InputEventKey and event.pressed:
		if event.keycode in [KEY_EQUAL, KEY_KP_ADD]:
			_zoom(1.2)
		elif event.keycode in [KEY_MINUS, KEY_KP_SUBTRACT]:
			_zoom(1.0 / 1.2)


func _zoom(f: float) -> void:
	zoom = (zoom * f).clamp(Vector2.ONE * 0.1, Vector2.ONE * 4.0)
