class_name TrayView
extends Node2D

## Three tray slots with floating piece previews.

const CELL := 44.0
const SLOTS_X := [90.0, 270.0, 450.0]

var pieces: Array[PieceShape] = []
var views: Array[PieceView] = []
var hover_index := -1

var _shelf_box: StyleBoxFlat
var _well_box: StyleBoxFlat
var _hover_box: StyleBoxFlat


func _ready() -> void:
	_shelf_box = StyleBoxFlat.new()
	_shelf_box.bg_color = Color(0.06, 0.10, 0.26, 0.84)
	_shelf_box.set_corner_radius_all(20)
	_shelf_box.border_width_left = 1
	_shelf_box.border_width_top = 1
	_shelf_box.border_width_right = 1
	_shelf_box.border_width_bottom = 1
	_shelf_box.border_color = Color(0.35, 0.58, 1.0, 0.20)
	_shelf_box.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
	_shelf_box.shadow_size = 4
	_shelf_box.shadow_offset = Vector2(0, 2)
	_well_box = StyleBoxFlat.new()
	_well_box.bg_color = Color(0.10, 0.16, 0.36, 0.52)
	_well_box.set_corner_radius_all(14)
	_well_box.border_width_left = 1
	_well_box.border_width_top = 1
	_well_box.border_width_right = 1
	_well_box.border_width_bottom = 1
	_well_box.border_color = Color(1.0, 1.0, 1.0, 0.055)
	_hover_box = StyleBoxFlat.new()
	_hover_box.bg_color = Color(0.16, 0.28, 0.58, 0.30)
	_hover_box.set_corner_radius_all(14)
	_hover_box.border_width_left = 1
	_hover_box.border_width_top = 1
	_hover_box.border_width_right = 1
	_hover_box.border_width_bottom = 1
	_hover_box.border_color = Color(0.55, 0.80, 1.0, 0.30)
	for i in 3:
		var view := PieceView.new()
		view.drop_shadow = true
		add_child(view)
		views.append(view)


func _draw() -> void:
	draw_style_box(_shelf_box, Rect2(-10.0, -86.0, 560.0, 172.0))
	draw_line(Vector2(4.0, -84.0), Vector2(536.0, -84.0), Color(1.0, 1.0, 1.0, 0.055), 1.0)
	for i in 3:
		var center := Vector2(float(SLOTS_X[i]), 0.0)
		var well := Rect2(center - Vector2(80.0, 68.0), Vector2(160.0, 136.0))
		draw_style_box(_well_box, well)
		if i == hover_index:
			draw_style_box(_hover_box, well)


func set_pieces(list: Array[PieceShape]) -> void:
	var typed: Array[PieceShape] = []
	for piece in list:
		typed.append(piece)
	pieces = typed
	hover_index = -1
	for i in 3:
		var view := views[i]
		view.visible = true
		if i < pieces.size() and pieces[i] != null:
			view.set_piece(pieces[i], _cell_for(pieces[i]), pieces[i].color)
		else:
			view.clear_piece()
		_layout_piece(i)
	queue_redraw()


func clear_slot(index: int) -> void:
	if index < 0 or index >= pieces.size():
		return
	pieces[index] = null
	if hover_index == index:
		hover_index = -1
	views[index].clear_piece()
	_layout_piece(index)
	queue_redraw()


func refresh_colors() -> void:
	for view in views:
		view.refresh_color()


func set_hover(index: int) -> void:
	if index >= 0 and (index >= pieces.size() or pieces[index] == null or not views[index].visible):
		index = -1
	if index == hover_index:
		return
	hover_index = index
	for i in 3:
		_layout_piece(i)
	queue_redraw()


func hide_piece(index: int) -> void:
	views[index].visible = false
	queue_redraw()


func show_piece(index: int) -> void:
	views[index].visible = true
	queue_redraw()


func piece_center_global(index: int) -> Vector2:
	var view := views[index]
	return view.global_position + view.center_local()


func slot_at(point: Vector2) -> int:
	var local := to_local(point)
	for i in 3:
		var center := Vector2(SLOTS_X[i], 0)
		var rect := Rect2(center - Vector2(85, 70), Vector2(170, 140))
		if rect.has_point(local):
			return i
	return -1


func contains_shelf(point: Vector2) -> bool:
	return Rect2(-10.0, -86.0, 560.0, 172.0).has_point(to_local(point))


func _cell_for(shape: PieceShape) -> float:
	var size := shape.bounds()
	return minf(CELL, minf(150.0 / float(size.x), 125.0 / float(size.y)))


func _layout_piece(index: int) -> void:
	var view := views[index]
	view.position = Vector2(SLOTS_X[index], 0) - view.center_local()
	if index == hover_index and view.visible:
		view.position.y -= 6.0
		view.modulate = Color(1.08, 1.08, 1.08, 1.0)
	else:
		view.modulate = Color(1.0, 1.0, 1.0, 1.0)
