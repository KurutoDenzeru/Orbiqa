class_name ShapeLibrary
extends RefCounted

## The 33 fixed orientations used by the 8x8 Block Blast board.
## Pieces never rotate in play, so each orientation is one entry.
## Families: 1 single, 8 lines, 4 blocks, 4 small L, 8 L/J, 4 S/Z, 4 T.

const DEFS := [
	{"id": "single", "rows": ["X"], "weight": 0.9},
	{"id": "line2_h", "rows": ["XX"], "weight": 1.0},
	{"id": "line2_v", "rows": ["X", "X"], "weight": 1.0},
	{"id": "line3_h", "rows": ["XXX"], "weight": 1.0},
	{"id": "line3_v", "rows": ["X", "X", "X"], "weight": 1.0},
	{"id": "line4_h", "rows": ["XXXX"], "weight": 0.9},
	{"id": "line4_v", "rows": ["X", "X", "X", "X"], "weight": 0.9},
	{"id": "line5_h", "rows": ["XXXXX"], "weight": 0.6},
	{"id": "line5_v", "rows": ["X", "X", "X", "X", "X"], "weight": 0.6},
	{"id": "square2", "rows": ["XX", "XX"], "weight": 1.0},
	{"id": "square3", "rows": ["XXX", "XXX", "XXX"], "weight": 0.35},
	{"id": "rect3w2h", "rows": ["XXX", "XXX"], "weight": 0.8},
	{"id": "rect2w3h", "rows": ["XX", "XX", "XX"], "weight": 0.8},
	{"id": "l3_1", "rows": ["X.", "XX"], "weight": 1.0},
	{"id": "l3_2", "rows": ["XX", "X."], "weight": 1.0},
	{"id": "l3_3", "rows": ["XX", ".X"], "weight": 1.0},
	{"id": "l3_4", "rows": [".X", "XX"], "weight": 1.0},
	{"id": "l4_1", "rows": ["X.", "X.", "XX"], "weight": 0.9},
	{"id": "l4_2", "rows": [".X", ".X", "XX"], "weight": 0.9},
	{"id": "l4_3", "rows": ["XX", "X.", "X."], "weight": 0.9},
	{"id": "l4_4", "rows": ["XX", ".X", ".X"], "weight": 0.9},
	{"id": "l4_5", "rows": ["XXX", "..X"], "weight": 0.9},
	{"id": "l4_6", "rows": ["XXX", "X.."], "weight": 0.9},
	{"id": "l4_7", "rows": ["X..", "XXX"], "weight": 0.9},
	{"id": "l4_8", "rows": ["..X", "XXX"], "weight": 0.9},
	{"id": "s4_1", "rows": [".XX", "XX."], "weight": 0.8},
	{"id": "s4_2", "rows": ["XX.", ".XX"], "weight": 0.8},
	{"id": "s4_3", "rows": ["X.", "XX", ".X"], "weight": 0.8},
	{"id": "s4_4", "rows": [".X", "XX", "X."], "weight": 0.8},
	{"id": "t4_1", "rows": ["XXX", ".X."], "weight": 0.9},
	{"id": "t4_2", "rows": [".X.", "XXX"], "weight": 0.9},
	{"id": "t4_3", "rows": ["X.", "XX", "X."], "weight": 0.9},
	{"id": "t4_4", "rows": [".X", "XX", ".X"], "weight": 0.9},
]


static func default_shapes() -> Array[PieceShape]:
	var out: Array[PieceShape] = []
	for def in DEFS:
		out.append(from_rows(StringName(def["id"]), def["rows"], float(def["weight"])))
	return out


static func from_rows(shape_id: StringName, rows: Array, weight: float) -> PieceShape:
	var cells: Array[Vector2i] = []
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] == "X":
				cells.append(Vector2i(x, y))
	return PieceShape.make(shape_id, cells, weight)
