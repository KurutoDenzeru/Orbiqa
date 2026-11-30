extends SceneTree

## Debug helper: capture the viewport to user://shot.png after 90 frames.

var frames := 0


func _init() -> void:
	process_frame.connect(_on_frame)
	change_scene_to_file.call_deferred("res://scenes/game.tscn")


func _on_frame() -> void:
	frames += 1
	if frames == 90:
		var img := root.get_texture().get_image()
		if img == null:
			printerr("SHOT failed: headless has no rendered frame. Run without --headless.")
		else:
			img.save_png("user://shot.png")
			print("SHOT saved")
		quit()
