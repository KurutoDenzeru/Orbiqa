class_name BoardModel
extends RefCounted

## Pure square grid state. No nodes, no rendering, no input.
## The base board is 8x8. Runs can expand it to 9x9 and 10x10.

const SIZE := 8
const DEFAULT_SIZE := 8
const MIN_SIZE := 4
const MAX_SIZE := 10

var size := DEFAULT_SIZE
var cells: PackedByteArray
var attachments := {}


func _init(p_size: int = DEFAULT_SIZE) -> void:
	size = clampi(p_size, MIN_SIZE, MAX_SIZE)
	reset()


func reset(p_size: int = 0) -> void:
	if p_size > 0:
		size = clampi(p_size, MIN_SIZE, MAX_SIZE)
	cells = PackedByteArray()
	cells.resize(size * size)
	cells.fill(0)
	attachments.clear()


func resize_grid(new_size: int) -> bool:
	var next := clampi(new_size, MIN_SIZE, MAX_SIZE)
	if next == size:
		return false
	var old_cells := cells
	var old_size := size
	size = next
	cells = PackedByteArray()
	cells.resize(size * size)
	cells.fill(0)
	for y in mini(old_size, size):
		for x in mini(old_size, size):
			cells[y * size + x] = old_cells[y * old_size + x]
	for pos in attachments.keys():
		if pos.x >= size or pos.y >= size:
			attachments.erase(pos)
	return true


func in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < size and y >= 0 and y < size


func get_cell(x: int, y: int) -> int:
	if not in_bounds(x, y):
		return 0
	return cells[y * size + x]


func set_cell(x: int, y: int, value: int) -> void:
	if not in_bounds(x, y):
		return
	cells[y * size + x] = value
	if value == 0:
		attachments.erase(Vector2i(x, y))


func cell_at(pos: Vector2i) -> int:
	return get_cell(pos.x, pos.y)


func set_cell_at(pos: Vector2i, value: int) -> void:
	set_cell(pos.x, pos.y, value)


func can_place(shape: PieceShape, origin: Vector2i) -> bool:
	var bounds := shape.bounds()
	if origin.x < 0 or origin.y < 0:
		return false
	if origin.x + bounds.x > size or origin.y + bounds.y > size:
		return false
	for cell in shape.cells:
		var target := origin + cell
		if get_cell(target.x, target.y) != 0:
			return false
	return true


func place(shape: PieceShape, origin: Vector2i) -> bool:
	if not can_place(shape, origin):
		return false
	for cell in shape.cells:
		var target := origin + cell
		attachments.erase(target)
		set_cell(target.x, target.y, shape.color)
	return true


func attach_powerup(pos: Vector2i, kind: StringName) -> bool:
	if kind == &"" or not in_bounds(pos.x, pos.y) or get_cell(pos.x, pos.y) == 0:
		return false
	attachments[pos] = kind
	return true


func attachment_at(pos: Vector2i) -> StringName:
	if not in_bounds(pos.x, pos.y):
		return &""
	return attachments.get(pos, &"")


func remove_attachment(pos: Vector2i) -> void:
	attachments.erase(pos)


func has_attachments() -> bool:
	return not attachments.is_empty()


func attachment_count() -> int:
	return attachments.size()


func attachment_snapshot() -> Dictionary:
	return attachments.duplicate()


func restore_attachments(snap: Dictionary) -> void:
	attachments.clear()
	for pos in snap.keys():
		if not pos is Vector2i:
			continue
		var cell: Vector2i = pos
		if in_bounds(cell.x, cell.y) and get_cell(cell.x, cell.y) != 0:
			attachments[cell] = StringName(snap[pos])


func full_rows() -> Array[int]:
	var rows: Array[int] = []
	for y in size:
		if _row_is_full(y):
			rows.append(y)
	return rows


func full_cols() -> Array[int]:
	var cols: Array[int] = []
	for x in size:
		if _col_is_full(x):
			cols.append(x)
	return cols


func _row_is_full(y: int) -> bool:
	for x in size:
		if get_cell(x, y) == 0:
			return false
	return true


func _col_is_full(x: int) -> bool:
	for y in size:
		if get_cell(x, y) == 0:
			return false
	return true


func clear_lines() -> Dictionary:
	var rows := full_rows()
	var cols := full_cols()
	var cleared: Array[Vector2i] = []
	var field_powerups: Array[Dictionary] = []
	var seen := {}
	for row in rows:
		for x in size:
			_clear_cell(Vector2i(x, row), seen, cleared, field_powerups)
	for col in cols:
		for y in size:
			_clear_cell(Vector2i(col, y), seen, cleared, field_powerups)
	return {
		"rows": rows,
		"cols": cols,
		"line_count": rows.size() + cols.size(),
		"cells": cleared,
		"cleared_cells": cleared.size(),
		"powerups": field_powerups,
	}


func _clear_cell(pos: Vector2i, seen: Dictionary, cleared: Array[Vector2i], field_powerups: Array[Dictionary]) -> void:
	if seen.has(pos):
		return
	seen[pos] = true
	if get_cell(pos.x, pos.y) != 0:
		var kind := attachment_at(pos)
		if kind != &"":
			field_powerups.append({"cell": pos, "kind": kind, "color": get_cell(pos.x, pos.y)})
		set_cell(pos.x, pos.y, 0)
		cleared.append(pos)


func is_empty() -> bool:
	return filled_count() == 0


func filled_count() -> int:
	var count := 0
	for value in cells:
		if value != 0:
			count += 1
	return count


func filled_ratio() -> float:
	return float(filled_count()) / float(size * size)


func has_move(shape: PieceShape) -> bool:
	var orientation := shape
	for i in 4:
		var bounds := orientation.bounds()
		for y in size - bounds.y + 1:
			for x in size - bounds.x + 1:
				if can_place(orientation, Vector2i(x, y)):
					return true
		orientation = orientation.rotated()
	return false


func any_move(shapes: Array[PieceShape]) -> bool:
	for shape in shapes:
		if has_move(shape):
			return true
	return false


func snapshot() -> PackedByteArray:
	return cells.duplicate()


func restore(snap: PackedByteArray) -> void:
	if snap.size() != size * size:
		return
	cells = snap.duplicate()
	for pos in attachments.keys():
		if get_cell(pos.x, pos.y) == 0:
			attachments.erase(pos)


func clone() -> BoardModel:
	var copy := BoardModel.new(size)
	copy.cells = cells.duplicate()
	copy.attachments = attachments.duplicate()
	return copy


func to_array() -> Array[int]:
	var out: Array[int] = []
	for value in cells:
		out.append(value)
	return out
