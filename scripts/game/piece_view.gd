class_name PieceView
extends Node2D

## Renders one piece as a set of block sprites.

var shape: PieceShape
var cell_size: float = 40.0
var color: int = 0
var drop_shadow := false
var sprites: Array[Sprite2D] = []
var shadows: Array[Sprite2D] = []


func set_piece(p_shape: PieceShape, p_cell_size: float, p_color: int) -> void:
	if shape != p_shape or cell_size != p_cell_size or color != p_color:
		shape = p_shape
		cell_size = p_cell_size
		color = p_color
		_rebuild()


func clear_piece() -> void:
	if shape == null and sprites.is_empty():
		return
	shape = null
	_rebuild()


func _rebuild() -> void:
	for sprite in sprites:
		sprite.queue_free()
	for shadow in shadows:
		shadow.queue_free()
	sprites.clear()
	shadows.clear()
	if shape == null:
		return
	if drop_shadow:
		for cell in shape.cells:
			var shadow := Sprite2D.new()
			shadow.texture = GameTextures.shadow_texture()
			shadow.scale = Vector2(cell_size / 64.0, cell_size / 64.0)
			shadow.position = Vector2(cell) * cell_size + Vector2.ONE * (cell_size * 0.5) + Vector2(3, 5)
			shadow.modulate = Color(0.0, 0.0, 0.0, 0.32)
			add_child(shadow)
			shadows.append(shadow)
	for cell in shape.cells:
		var sprite := Sprite2D.new()
		sprite.texture = GameTextures.block_texture()
		sprite.scale = Vector2(cell_size / 64.0, cell_size / 64.0)
		sprite.position = Vector2(cell) * cell_size + Vector2.ONE * (cell_size * 0.5)
		sprite.modulate = Palette.color_for(color) * 1.05
		add_child(sprite)
		sprites.append(sprite)


func refresh_color() -> void:
	var tint := Palette.color_for(color) * 1.05
	for sprite in sprites:
		sprite.modulate = tint


func center_local() -> Vector2:
	if shape == null:
		return Vector2.ZERO
	return Vector2(shape.bounds()) * cell_size * 0.5
