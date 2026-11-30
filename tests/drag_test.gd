extends SceneTree

## Windowed input test: inject a pointer drag from tray slot 0 to a board cell
## that fits every shape, then capture user://shot.png.

var frames := 0
var pressed := false
var start_pos := Vector2.ZERO
var target_pos := Vector2.ZERO


func _init() -> void:
	DisplayServer.window_set_size(Vector2i(540, 960))
	process_frame.connect(_on_frame)
	change_scene_to_file.call_deferred("res://scenes/game.tscn")


func _on_frame() -> void:
	frames += 1
	if frames == 30:
		var game := _game()
		if game != null:
			game.pause_on_focus_loss = false
			if game.paused:
				game.toggle_pause()
			start_pos = game.tray_view.to_global(Vector2(90, 0))
			target_pos = game.board_view.to_global(Vector2(196, 364))
	elif frames == 60:
		_touch(0, true, start_pos)
		pressed = true
	elif frames > 60 and frames <= 70 and pressed:
		var t := float(frames - 60) / 10.0
		_touch_drag(0, start_pos.lerp(target_pos, t))
	elif frames == 71 and pressed:
		_touch(0, false, target_pos)
		pressed = false
	elif frames == 120:
		var game := _game()
		if game != null and game.board.filled_count() > 0:
			print("PASS pointer drag placed a piece, score ", game.scoring.score)
		else:
			printerr("FAIL pointer drag placed nothing")
		var img := root.get_texture().get_image()
		if img != null:
			img.save_png("user://shot.png")
			print("SHOT saved")
		quit()


func _game() -> Game:
	if current_scene == null:
		return null
	for child in current_scene.get_children():
		if child is Game:
			return child
	return null


func _touch(index: int, down: bool, pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = down
	event.position = pos
	Input.parse_input_event(event)


func _touch_drag(index: int, pos: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = pos
	Input.parse_input_event(event)
