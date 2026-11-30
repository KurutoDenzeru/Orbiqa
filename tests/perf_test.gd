extends SceneTree

## Windowed helper: raise the window, run 180 frames, print FPS and draw calls.

var frames := 0


func _init() -> void:
	process_frame.connect(_on_frame)
	change_scene_to_file.call_deferred("res://scenes/game.tscn")


func _on_frame() -> void:
	frames += 1
	if frames == 5:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
		DisplayServer.window_move_to_foreground()
	elif frames == 180:
		print("FPS ", Engine.get_frames_per_second())
		print("DRAW_CALLS ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		quit()
