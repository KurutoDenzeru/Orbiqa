class_name PieceShape
extends Resource

## One block piece: cells, spawn weight, and a palette color index.

@export var id: StringName = &""
@export var cells: Array[Vector2i] = []
@export var weight: float = 1.0
@export var color: int = 0


static func make(p_id: StringName, p_cells: Array, p_weight: float = 1.0, p_color: int = 0) -> PieceShape:
	var typed: Array[Vector2i] = []
	for cell in p_cells:
		typed.append(Vector2i(cell))
	var shape := PieceShape.new()
	shape.id = p_id
	shape.cells = typed
	shape.weight = p_weight
	shape.color = p_color
	return shape


func cell_count() -> int:
	return cells.size()


func bounds() -> Vector2i:
	var max_x := 0
	var max_y := 0
	for cell in cells:
		max_x = maxi(max_x, cell.x)
		max_y = maxi(max_y, cell.y)
	return Vector2i(max_x + 1, max_y + 1)


func width() -> int:
	return bounds().x


func height() -> int:
	return bounds().y


func normalized() -> PieceShape:
	var min_x := 2147483647
	var min_y := 2147483647
	for cell in cells:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	var out: Array[Vector2i] = []
	for cell in cells:
		out.append(Vector2i(cell.x - min_x, cell.y - min_y))
	return make(id, out, weight, color)


func rotated() -> PieceShape:
	var b := bounds()
	var out: Array[Vector2i] = []
	for cell in cells:
		out.append(Vector2i(b.y - 1 - cell.y, cell.x))
	return make(id, out, weight, color).normalized()


func duplicate_for_color(color_index: int) -> PieceShape:
	var copy := duplicate(true) as PieceShape
	copy.color = color_index
	return copy


func key() -> String:
	return String(id)
