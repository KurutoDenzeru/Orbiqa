class_name FXRing
extends Node2D

## One expanding ring. The FX layer tweens radius and alpha, then frees it.

var ring_color := Color.WHITE
var thickness := 3.0
var radius := 12.0:
	set(value):
		radius = value
		queue_redraw()


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, ring_color, thickness, true)
