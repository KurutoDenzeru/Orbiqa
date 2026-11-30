extends SceneTree

## Debug helper: print a coarse ASCII map of the board and tray areas.

func _init() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path("user://shot.png"))
	if img == null:
		print("no image")
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	print("BOARD")
	_print_region(img, Rect2i(46, 230, 448, 448), 28, 28)
	print("TRAY")
	_print_region(img, Rect2i(0, 680, 540, 180), 54, 18)
	quit(0)


func _print_region(img: Image, rect: Rect2i, cols: int, rows: int) -> void:
	var chars := " .:-=+*#%@"
	for row in rows:
		var line := ""
		for col in cols:
			var x := rect.position.x + int(col * rect.size.x / float(cols))
			var y := rect.position.y + int(row * rect.size.y / float(rows))
			var c := img.get_pixel(x, y)
			var value := (c.r + c.g + c.b) / 3.0
			var index := int(clampf(value, 0.0, 1.0) * float(chars.length() - 1))
			line += chars[index]
		print(line)
