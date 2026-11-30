class_name ComboPips
extends Control

## Small dots that show how many safe placements remain in the combo.

var remaining := 0
var total := 2


func set_state(p_remaining: int, p_total: int) -> void:
	remaining = maxi(p_remaining, 0)
	total = maxi(p_total, 1)
	queue_redraw()


func _draw() -> void:
	var gap := 8.0
	var bar_width := (size.x - gap * float(total - 1)) / float(total)
	bar_width = minf(bar_width, 20.0)
	var used_width := bar_width * float(total) + gap * float(total - 1)
	var start_x := (size.x - used_width) * 0.5
	var bar_height := 6.0
	for i in total:
		var rect := Rect2(start_x + float(i) * (bar_width + gap), size.y * 0.5 - bar_height * 0.5, bar_width, bar_height)
		var color := Palette.GOLD if i < remaining else Color(1.0, 1.0, 1.0, 0.18)
		draw_rect(rect, color)
