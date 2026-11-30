class_name LogoMark
extends Control

## Small floating block emblem for the title screen.

var motion := true
var _time := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(190.0, 150.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(motion)
	queue_redraw()


func set_motion(value: bool) -> void:
	motion = value
	set_process(motion)
	queue_redraw()


func _process(delta: float) -> void:
	if not motion:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var glow := GameTextures.light_texture()
	draw_texture_rect(glow, Rect2(center - Vector2(105.0, 100.0), Vector2(210.0, 200.0)), false, Color(0.30, 0.60, 1.0, 0.30))
	var block := GameTextures.block_texture()
	var slots := [
		{"offset": Vector2(-43.0, -22.0), "color": Palette.COLORS[0], "phase": 0.2},
		{"offset": Vector2(3.0, -22.0), "color": Palette.COLORS[2], "phase": 1.1},
		{"offset": Vector2(-23.0, 24.0), "color": Palette.COLORS[3], "phase": 2.0},
		{"offset": Vector2(23.0, 24.0), "color": Palette.COLORS[4], "phase": 2.8},
	]
	for slot in slots:
		var offset: Vector2 = slot["offset"]
		var phase: float = slot["phase"]
		var bob := sin(_time * 1.2 + phase) * 3.0
		var angle := sin(_time * 0.8 + phase) * 0.06
		var color: Color = slot["color"]
		draw_set_transform(center + offset + Vector2(0.0, bob), angle, Vector2(0.86, 0.86))
		draw_texture_rect(block, Rect2(-32.0, -32.0, 64.0, 64.0), false, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var sparkle := 0.5 + 0.5 * sin(_time * 2.2)
	var sparkle_color := Color(1.0, 0.86, 0.40, 0.45 + sparkle * 0.35)
	var sparkle_pos := center + Vector2(62.0, -46.0)
	draw_line(sparkle_pos - Vector2(6.0, 0.0), sparkle_pos + Vector2(6.0, 0.0), sparkle_color, 1.5)
	draw_line(sparkle_pos - Vector2(0.0, 6.0), sparkle_pos + Vector2(0.0, 6.0), sparkle_color, 1.5)
