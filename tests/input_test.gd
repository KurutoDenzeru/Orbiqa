extends SceneTree

## Windowed-input integration test: drives the touch, keyboard, and gamepad
## paths through Godot's real input pipeline with injected events.

var frames := 0
var stage := 0
var filled_before := 0
var nudge_origin := Vector2i(-99, -99)
var start_pos := Vector2.ZERO
var target_pos := Vector2.ZERO


func _init() -> void:
	DisplayServer.window_set_size(Vector2i(540, 960))
	process_frame.connect(_on_frame)
	change_scene_to_file.call_deferred("res://scenes/game.tscn")


func _on_frame() -> void:
	frames += 1
	if frames == 240:
		printerr("FAIL input test timed out at stage ", stage)
		quit(1)
		return
	if frames < 30:
		return
	match stage:
		-1:
			if frames >= 42:
				quit()
		0:
			if frames == 30:
				Bindings.apply_defaults()
				var game := _game()
				if game != null:
					game.pause_on_focus_loss = false
					if game.paused:
						game.toggle_pause()
					start_pos = game.tray_view.to_global(Vector2(90, 0))
					target_pos = game.board_view.to_global(Vector2(196, 196))
				filled_before = _filled()
				_touch(0, true, start_pos)
				stage = 1
		1:
			if frames >= 31 and frames <= 40:
				var t := float(frames - 30) / 10.0
				_touch_drag(0, start_pos.lerp(target_pos, t))
			elif frames == 41:
				_touch(0, false, target_pos)
			elif frames == 55:
				var game := _game()
				if game != null and game.board.filled_count() > filled_before and game.selected_index == -1:
					print("PASS pointer drag placed a piece")
				else:
					printerr("FAIL pointer drag filled=%d selected=%s" % [_filled(), _selected()])
					stage = -1
					return
				stage = 2
		2:
			if frames == 62:
				_key(KEY_2)
			elif frames == 66:
				var game := _game()
				var hints_ok := false
				if game != null:
					if not game.hud.key_hint.visible:
						game._last_input("keyboard")
					var place_cap: Dictionary = game.hud.key_caps.get(&"place", {})
					var left_cap: Dictionary = game.hud.key_caps.get(&"move_left", {})
					var undo_cap: Dictionary = game.hud.key_caps.get(&"undo", {})
					hints_ok = game.hud.key_hint.visible and not game.hud.text_hint.visible
					hints_ok = hints_ok and not place_cap.is_empty() and place_cap["label"].text == "Space"
					hints_ok = hints_ok and not left_cap.is_empty() and left_cap["icon"].visible
					hints_ok = hints_ok and not undo_cap.is_empty() and undo_cap["label"].text == "Z"
				if game != null and game.selected_index == 1 and game.ghost_view.visible and hints_ok:
					print("PASS keyboard select shows the ghost and keycaps")
				else:
					printerr("FAIL keyboard select=%s visible=%s origin=%s device=%s hints=%s" % [_selected(), _ghost_visible(), _origin(), _device(), hints_ok])
					stage = -1
					return
				nudge_origin = _origin()
				stage = 3
		3:
			if frames == 68:
				_key(KEY_RIGHT)
			elif frames == 70:
				var game := _game()
				if game != null and game.ghost_origin == nudge_origin + Vector2i(1, 0):
					print("PASS keyboard arrow nudges the ghost")
				else:
					printerr("FAIL keyboard nudge origin=%s expected=%s" % [_origin(), nudge_origin + Vector2i(1, 0)])
					stage = -1
					return
				_key_up(KEY_RIGHT)
				stage = 4
		4:
			if frames == 72:
				_pad_button(JOY_BUTTON_RIGHT_SHOULDER)
			elif frames == 74:
				var game := _game()
				if game != null and game.selected_index >= 0:
					print("PASS gamepad shoulder selects")
				else:
					printerr("FAIL gamepad shoulder selected=%s" % _selected())
					stage = -1
					return
				nudge_origin = _origin()
				stage = 5
		5:
			if frames == 76:
				_pad_button(JOY_BUTTON_DPAD_DOWN)
			elif frames == 78:
				var game := _game()
				if game != null and game.ghost_origin == nudge_origin + Vector2i(0, 1):
					print("PASS gamepad dpad nudges the ghost")
				else:
					printerr("FAIL gamepad nudge origin=%s expected=%s" % [_origin(), nudge_origin + Vector2i(0, 1)])
					stage = -1
					return
				stage = 6
		6:
			if frames == 80:
				_pad_button(JOY_BUTTON_B)
			elif frames == 82:
				var game := _game()
				if game != null and game.selected_index == -1:
					print("PASS gamepad cancel")
				else:
					printerr("FAIL gamepad cancel selected=%s" % _selected())
					stage = -1
					return
				stage = 7
		7:
			if frames == 84:
				var focused := _game()
				if focused != null:
					focused.hud.pause_button.grab_focus()
				_pad_button(JOY_BUTTON_A)
			elif frames == 86:
				var game := _game()
				if game != null and game.selected_index >= 0:
					print("PASS gamepad A selects")
				else:
					printerr("FAIL gamepad A select=%s" % _selected())
					stage = -1
					return
				stage = 8
		8:
			if frames == 88:
				_pad_button(JOY_BUTTON_B)
			elif frames == 90:
				var game := _game()
				if game != null and game.selected_index == -1:
					print("PASS gamepad final cancel")
				else:
					printerr("FAIL gamepad final cancel=%s" % _selected())
					stage = -1
					return
				stage = 9
		9:
			if frames == 92:
				var game := _game()
				if game != null:
					var line := PieceShape.make(&"t_input_rotate", [Vector2i(0, 0), Vector2i(1, 0)], 1.0, 2)
					var tray: Array[PieceShape] = [line, null, null]
					game.tray = tray
					game.tray_view.set_pieces(tray)
					game.select_piece(0)
					_pad_button(JOY_BUTTON_X)
			elif frames == 94:
				var game := _game()
				var bounds := game.tray[0].bounds() if game != null and game.tray[0] != null else Vector2i.ZERO
				if game != null and game.selected_index == 0 and bounds == Vector2i(1, 2):
					print("PASS gamepad X rotates the selected piece")
				else:
					printerr("FAIL gamepad rotate selected=%s bounds=%s" % [_selected(), bounds])
					stage = -1
					return
				stage = 10
		10:
			if frames == 96:
				var game := _game()
				if game != null:
					game.start_run()
					var line := PieceShape.make(&"t_mouse_rotate", [Vector2i(0, 0), Vector2i(1, 0)], 1.0, 2)
					var tray: Array[PieceShape] = [line, null, null]
					game.tray = tray
					game.tray_view.set_pieces(tray)
					var point := game.tray_view.to_global(Vector2(90, 0))
					game.select_piece(0, point)
					game.pointer_dragging = true
					game.active_pointer = -2
					game.last_pointer = point
					_mouse_right(point)
			elif frames == 100:
				var game := _game()
				var bounds := game.tray[0].bounds() if game != null and game.tray[0] != null else Vector2i.ZERO
				if game != null and game.selected_index == 0 and game.pointer_dragging and bounds == Vector2i(1, 2):
					print("PASS right-click rotates a dragged piece")
				else:
					printerr("FAIL right-click drag selected=%s dragging=%s bounds=%s" % [_selected(), game.pointer_dragging if game != null else false, bounds])
					stage = -1
					return
				stage = 11
		11:
			if frames == 102:
				var game := _game()
				if game != null:
					game.start_run()
					var line := PieceShape.make(&"t_double_tap", [Vector2i(0, 0), Vector2i(0, 1)], 1.0, 2)
					var tray: Array[PieceShape] = [line, null, null]
					game.tray = tray
					game.tray_view.set_pieces(tray)
					start_pos = game.tray_view.to_global(Vector2(90, 0))
			elif frames == 104:
				_touch(0, true, start_pos)
			elif frames == 106:
				_touch(0, false, start_pos)
			elif frames == 108:
				_touch(0, true, start_pos)
			elif frames == 110:
				_touch(0, false, start_pos)
			elif frames == 114:
				var game := _game()
				var bounds := game.tray[0].bounds() if game != null and game.tray[0] != null else Vector2i.ZERO
				if game != null and game.board.filled_count() == 0 and game.selected_index == 0 and bounds == Vector2i(2, 1):
					print("PASS double-tapping the tray rotates without placing")
				else:
					printerr("FAIL double tap filled=%d selected=%s bounds=%s" % [_filled(), _selected(), bounds])
					stage = -1
					return
				quit()
				return

func _game() -> Game:
	if current_scene == null:
		return null
	for child in current_scene.get_children():
		if child is Game:
			return child
	return null


func _filled() -> int:
	var game := _game()
	return 0 if game == null else game.board.filled_count()


func _selected() -> int:
	var game := _game()
	return -99 if game == null else game.selected_index


func _ghost_visible() -> bool:
	var game := _game()
	return game != null and game.ghost_view.visible


func _origin() -> Vector2i:
	var game := _game()
	return Vector2i(-99, -99) if game == null else game.ghost_origin


func _device() -> String:
	var game := _game()
	return "none" if game == null else game.device


func _mouse_right(pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = true
	event.position = _to_window(pos)
	Input.parse_input_event(event)


func _touch(index: int, pressed: bool, pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = _to_window(pos)
	Input.parse_input_event(event)


func _touch_drag(index: int, pos: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = _to_window(pos)
	Input.parse_input_event(event)


func _to_window(pos: Vector2) -> Vector2:
	var game := _game()
	if game == null:
		return pos
	return game.get_viewport().get_final_transform() * pos


func _key(keycode: int) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode as Key
	event.physical_keycode = keycode as Key
	event.pressed = true
	Input.parse_input_event(event)


func _key_up(keycode: int) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode as Key
	event.physical_keycode = keycode as Key
	event.pressed = false
	Input.parse_input_event(event)


func _pad_button(button_index: int) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index as JoyButton
	event.pressed = true
	Input.parse_input_event(event)
