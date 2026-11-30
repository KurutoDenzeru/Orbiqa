class_name PieceGenerator
extends RefCounted

## Seeded tray generation with an optional fairness rule.

const PALETTE_SIZE := 8

var shapes: Array[PieceShape] = []
var guarantee_fit := true
var rng := RandomNumberGenerator.new()
var seed_value := 0


func _init(p_seed: int = 0, p_shapes: Array = []) -> void:
	var typed: Array[PieceShape] = []
	for shape in p_shapes:
		typed.append(shape)
	if typed.is_empty():
		shapes = ShapeLibrary.default_shapes()
	else:
		shapes = typed
	set_seed(p_seed)


func set_seed(value: int) -> void:
	seed_value = value
	if value == 0:
		rng.randomize()
		seed_value = int(rng.seed)
	else:
		rng.seed = value


func next_tray(board: BoardModel = null) -> Array[PieceShape]:
	var tray: Array[PieceShape] = []
	for i in 3:
		tray.append(_pick_shape().duplicate_for_color(rng.randi_range(1, PALETTE_SIZE)))
	if guarantee_fit and board != null and not board.any_move(tray):
		var fit := _find_fitting(board)
		if fit != null:
			var slot := rng.randi_range(0, tray.size() - 1)
			tray[slot] = fit.duplicate_for_color(rng.randi_range(1, PALETTE_SIZE))
	return tray


func _pick_shape() -> PieceShape:
	var total := 0.0
	for shape in shapes:
		total += shape.weight
	var roll := rng.randf_range(0.0, total)
	var acc := 0.0
	for shape in shapes:
		acc += shape.weight
		if roll <= acc:
			return shape
	return shapes.back()


func _find_fitting(board: BoardModel) -> PieceShape:
	var fits: Array[PieceShape] = []
	for shape in shapes:
		if board.has_move(shape):
			fits.append(shape)
	if fits.is_empty():
		return null
	return fits[rng.randi_range(0, fits.size() - 1)]


