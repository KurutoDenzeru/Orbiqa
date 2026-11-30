class_name BoardView
extends Node2D

## Draws the 8x8 board, block sprites, and the placement preview.

const CELL := 56.0

var board: BoardModel
var cell_sprites: Array[Sprite2D] = []
var powerup_badges: Array[Sprite2D] = []
var powerup_icons: Array[Sprite2D] = []
var preview: Dictionary = {}

var _panel_box: StyleBoxFlat
var _inner_box: StyleBoxFlat
var _rim_box: StyleBoxFlat
var _cell_box: StyleBoxFlat
var _cell_alt: StyleBoxFlat
var _preview_ok: StyleBoxFlat
var _preview_bad: StyleBoxFlat
var _filled: Array[bool] = []
var _flash_rows: Array[int] = []
var _flash_cols: Array[int] = []
var _flash_color := Color.WHITE
var _flash_alpha := 0.0
var _flash_tween: Tween


func _ready() -> void:
	_panel_box = StyleBoxFlat.new()
	_panel_box.bg_color = Color(0.075, 0.12, 0.30)
	_panel_box.set_corner_radius_all(18)
	_panel_box.border_width_left = 2
	_panel_box.border_width_top = 2
	_panel_box.border_width_right = 2
	_panel_box.border_width_bottom = 2
	_panel_box.border_color = Palette.BOARD_BORDER
	_panel_box.shadow_color = Color(0.0, 0.0, 0.0, 0.24)
	_panel_box.shadow_size = 5
	_panel_box.shadow_offset = Vector2(0, 3)
	_inner_box = StyleBoxFlat.new()
	_inner_box.bg_color = Color(0.11, 0.17, 0.40, 0.82)
	_inner_box.set_corner_radius_all(14)
	_inner_box.border_width_left = 1
	_inner_box.border_width_top = 1
	_inner_box.border_width_right = 1
	_inner_box.border_width_bottom = 1
	_inner_box.border_color = Color(0.34, 0.52, 1.0, 0.22)
	_rim_box = StyleBoxFlat.new()
	_rim_box.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	_rim_box.set_corner_radius_all(23)
	_rim_box.border_width_left = 1
	_rim_box.border_width_top = 1
	_rim_box.border_width_right = 1
	_rim_box.border_width_bottom = 1
	_rim_box.border_color = Color(0.38, 0.64, 1.0, 0.28)
	_cell_box = StyleBoxFlat.new()
	_cell_box.bg_color = Color(0.15, 0.23, 0.50)
	_cell_box.set_corner_radius_all(6)
	_cell_box.border_width_left = 1
	_cell_box.border_width_top = 1
	_cell_box.border_width_right = 1
	_cell_box.border_width_bottom = 1
	_cell_box.border_color = Color(0.35, 0.52, 0.95, 0.16)
	_cell_alt = StyleBoxFlat.new()
	_cell_alt.bg_color = Color(0.13, 0.20, 0.45)
	_cell_alt.set_corner_radius_all(6)
	_cell_alt.border_width_left = 1
	_cell_alt.border_width_top = 1
	_cell_alt.border_width_right = 1
	_cell_alt.border_width_bottom = 1
	_cell_alt.border_color = Color(0.35, 0.52, 0.95, 0.12)
	_preview_ok = StyleBoxFlat.new()
	_preview_ok.bg_color = Color(Palette.PREVIEW_OK.r, Palette.PREVIEW_OK.g, Palette.PREVIEW_OK.b, 0.28)
	_preview_ok.border_width_left = 2
	_preview_ok.border_width_top = 2
	_preview_ok.border_width_right = 2
	_preview_ok.border_width_bottom = 2
	_preview_ok.border_color = Color(Palette.PREVIEW_OK.r, Palette.PREVIEW_OK.g, Palette.PREVIEW_OK.b, 0.85)
	_preview_ok.set_corner_radius_all(7)
	_preview_bad = StyleBoxFlat.new()
	_preview_bad.bg_color = Color(Palette.PREVIEW_BAD.r, Palette.PREVIEW_BAD.g, Palette.PREVIEW_BAD.b, 0.28)
	_preview_bad.border_width_left = 2
	_preview_bad.border_width_top = 2
	_preview_bad.border_width_right = 2
	_preview_bad.border_width_bottom = 2
	_preview_bad.border_color = Color(Palette.PREVIEW_BAD.r, Palette.PREVIEW_BAD.g, Palette.PREVIEW_BAD.b, 0.85)
	_preview_bad.set_corner_radius_all(7)
	if board == null:
		board = BoardModel.new()
	_ensure_cells()
	refresh()


func setup(board_model: BoardModel) -> void:
	board = board_model


func _ensure_cells() -> void:
	var count := board.size * board.size
	if cell_sprites.size() == count and powerup_badges.size() == count and _filled.size() == count:
		return
	for sprite in cell_sprites:
		sprite.queue_free()
	for badge in powerup_badges:
		badge.queue_free()
	for icon in powerup_icons:
		icon.queue_free()
	cell_sprites.clear()
	powerup_badges.clear()
	powerup_icons.clear()
	_filled.clear()
	_filled.resize(count)
	_filled.fill(false)
	for i in count:
		var sprite := Sprite2D.new()
		sprite.texture = GameTextures.block_texture()
		sprite.scale = Vector2(CELL / 64.0, CELL / 64.0)
		sprite.visible = false
		add_child(sprite)
		cell_sprites.append(sprite)
		var badge := Sprite2D.new()
		badge.texture = GameTextures.powerup_badge_texture()
		badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		badge.scale = Vector2(0.68, 0.68)
		badge.z_index = 2
		badge.visible = false
		add_child(badge)
		powerup_badges.append(badge)
		var icon := Sprite2D.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.scale = Vector2(0.25, 0.25)
		icon.z_index = 3
		icon.visible = false
		add_child(icon)
		powerup_icons.append(icon)


func refresh() -> void:
	_ensure_cells()
	for y in board.size:
		for x in board.size:
			var index := y * board.size + x
			var value := board.get_cell(x, y)
			var sprite := cell_sprites[index]
			sprite.position = cell_to_local(Vector2i(x, y))
			var now_filled := value != 0
			sprite.visible = now_filled
			if now_filled:
				sprite.modulate = Palette.color_for(value) * 1.05
				if not _filled[index]:
					_pop_cell(sprite)
			_filled[index] = now_filled
			var kind := board.attachment_at(Vector2i(x, y))
			var badge := powerup_badges[index]
			var icon := powerup_icons[index]
			var show_powerup := now_filled and kind != &""
			badge.visible = show_powerup
			icon.visible = show_powerup
			if show_powerup:
				badge.position = cell_to_local(Vector2i(x, y))
				icon.texture = GameTextures.field_powerup_texture(kind)
				icon.position = cell_to_local(Vector2i(x, y))
	queue_redraw()


func _pop_cell(sprite: Sprite2D) -> void:
	var rest := Vector2(CELL / 64.0, CELL / 64.0)
	sprite.scale = rest * 0.82
	var tween := create_tween()
	tween.tween_property(sprite, "scale", rest, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func flash_lines(rows: Array, cols: Array, color: Color) -> void:
	_flash_rows.clear()
	_flash_cols.clear()
	for row in rows:
		_flash_rows.append(int(row))
	for col in cols:
		_flash_cols.append(int(col))
	_flash_color = color
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_alpha = 1.0
	queue_redraw()
	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash_alpha, 1.0, 0.0, 0.36)
	_flash_tween.tween_callback(_clear_flash)


func _set_flash_alpha(value: float) -> void:
	_flash_alpha = value
	queue_redraw()


func _clear_flash() -> void:
	_flash_rows.clear()
	_flash_cols.clear()
	queue_redraw()


func cell_to_local(pos: Vector2i) -> Vector2:
	return Vector2(pos) * CELL + Vector2.ONE * (CELL * 0.5)


func local_to_cell(point: Vector2) -> Vector2i:
	return Vector2i(int(floor(point.x / CELL)), int(floor(point.y / CELL)))


func cell_to_global(pos: Vector2i) -> Vector2:
	return to_global(cell_to_local(pos))


func global_to_cell(point: Vector2) -> Vector2i:
	return local_to_cell(to_local(point))


func set_preview(origin: Vector2i, shape: PieceShape, valid: bool) -> void:
	preview = {"origin": origin, "shape": shape, "valid": valid}
	queue_redraw()


func clear_preview() -> void:
	preview = {}
	queue_redraw()


func _draw() -> void:
	var size := board.size
	var side := CELL * size
	draw_style_box(_rim_box, Rect2(Vector2(-18, -18), Vector2(side + 36, side + 36)))
	draw_style_box(_panel_box, Rect2(Vector2(-12, -12), Vector2(side + 24, side + 24)))
	draw_style_box(_inner_box, Rect2(Vector2(-6, -6), Vector2(side + 12, side + 12)))
	draw_rect(Rect2(Vector2.ZERO, Vector2(side, 12)), Color(1.0, 1.0, 1.0, 0.022))
	var sheen := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(side * 0.58, 0.0),
		Vector2(side * 0.16, side),
		Vector2(0.0, side),
	])
	draw_colored_polygon(sheen, Color(0.45, 0.70, 1.0, 0.018))
	for y in size:
		for x in size:
			var rect := Rect2(Vector2(x, y) * CELL + Vector2(2, 2), Vector2(CELL - 4, CELL - 4))
			draw_style_box(_cell_alt if (x + y) % 2 == 1 else _cell_box, rect)
	if preview.has("origin"):
		var origin: Vector2i = preview["origin"]
		var shape: PieceShape = preview["shape"]
		var valid: bool = preview["valid"]
		var overlay := _preview_ok if valid else _preview_bad
		for cell in shape.cells:
			var target := origin + cell
			draw_style_box(overlay, Rect2(Vector2(target) * CELL + Vector2(2, 2), Vector2(CELL - 4, CELL - 4)))
	if _flash_alpha > 0.0:
		var wash := Color(_flash_color.r, _flash_color.g, _flash_color.b, _flash_alpha * 0.22)
		var core := Color(1.0, 1.0, 1.0, _flash_alpha * 0.45)
		for row in _flash_rows:
			var y := float(row) * CELL
			draw_rect(Rect2(0.0, y, side, CELL), wash)
			draw_rect(Rect2(0.0, y + CELL * 0.5 - 2.0, side, 4.0), core)
		for col in _flash_cols:
			var x := float(col) * CELL
			draw_rect(Rect2(x, 0.0, CELL, side), wash)
			draw_rect(Rect2(x + CELL * 0.5 - 2.0, 0.0, 4.0, side), core)
