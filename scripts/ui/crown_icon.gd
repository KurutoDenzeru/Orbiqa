class_name CrownIcon
extends Control

## Small gold crown for the best-score readout.

func _draw() -> void:
	var w := size.x
	var h := size.y
	var points := PackedVector2Array([
		Vector2(w * 0.06, h * 0.70),
		Vector2(w * 0.06, h * 0.28),
		Vector2(w * 0.28, h * 0.50),
		Vector2(w * 0.50, h * 0.16),
		Vector2(w * 0.72, h * 0.50),
		Vector2(w * 0.94, h * 0.28),
		Vector2(w * 0.94, h * 0.70),
	])
	draw_colored_polygon(points, Palette.GOLD)
	draw_rect(Rect2(w * 0.06, h * 0.70, w * 0.88, h * 0.16), Palette.GOLD.darkened(0.12))
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, Palette.GOLD.darkened(0.35), 1.5)
