extends SceneTree

## Windowed responsive-layout test: landscape side-by-side, then portrait stack.

var frames := 0
var stage := 0


func _init() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	process_frame.connect(_on_frame)
	change_scene_to_file.call_deferred("res://scenes/game.tscn")


func _on_frame() -> void:
	frames += 1
	if frames < 30:
		return
	var game := _game()
	if game == null:
		return
	if stage == 0:
		game.pause_on_focus_loss = false
		if game.paused:
			game.toggle_pause()
		var size := game.get_viewport_rect().size
		var board := game.board_view.global_position
		var tray := game.tray_view.global_position
		print("viewport ", size, " board ", board, " tray ", tray)
		if size.x <= size.y:
			_fail("viewport stayed portrait at 1280x720")
			return
		var safe := Game.safe_virtual_rect(
			Vector2i(1080, 2400),
			Vector2(540, 1200),
			Rect2i(0, 80, 1080, 2280),
			Vector2i.ZERO
		)
		if not is_equal_approx(safe.position.y, 40.0) or not is_equal_approx(safe.size.y, 1140.0):
			_fail("safe area does not map to viewport units")
			return
		game.hud.layout(Vector2(540, 1200), true, safe)
		if not is_equal_approx(game.hud.score_label.position.y, 54.0):
			_fail("safe area does not shift the score")
			return
		if not is_equal_approx(game.hud.pause_button.position.x, 478.0):
			_fail("safe area does not shift the pause button")
			return
		if not is_equal_approx(game.hud.hint_box.offset_top, 1100.0):
			_fail("safe area does not shift the hint bar")
			return
		if not is_equal_approx(game.hud.hint_box.offset_bottom, 1164.0):
			_fail("safe area does not size the hint bar")
			return
		game._layout()
		if tray.x < board.x + 300.0:
			_fail("landscape tray is not beside the board")
			return
		if not _hint_aligned(game):
			_fail("hint content is not centered in the hint pill")
			return
		_capture("user://layout_landscape.png")
		DisplayServer.window_set_size(Vector2i(540, 960))
		stage = 1
		frames = 0
		return
	if stage == 1 and frames >= 30:
		var size := game.get_viewport_rect().size
		var board := game.board_view.global_position
		var tray := game.tray_view.global_position
		print("viewport ", size, " board ", board, " tray ", tray)
		if size.y <= size.x:
			_fail("viewport stayed landscape at 540x960")
			return
		if tray.y < board.y + 300.0:
			_fail("portrait tray is not below the board")
			return
		game._layout()
		if not _hint_aligned(game):
			_fail("portrait hint content is not centered in the hint pill")
			return
		_capture("user://layout_portrait.png")
		print("LAYOUT PASSED")
		quit()


func _game() -> Game:
	if current_scene == null:
		return null
	for child in current_scene.get_children():
		if child is Game:
			return child
	return null


func _capture(path: String) -> void:
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png(path)
		print("SHOT ", path)


func _hint_aligned(game: Game) -> bool:
	var hud := game.hud
	return is_equal_approx(hud.hint_box.position.y, hud._hint_bg.position.y) \
		and is_equal_approx(hud.hint_box.size.y, hud._hint_bg.size.y)


func _fail(message: String) -> void:
	printerr("FAIL ", message)
	quit(1)
