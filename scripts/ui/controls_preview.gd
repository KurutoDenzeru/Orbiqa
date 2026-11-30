class_name ControlsPreview
extends Control

## Controller silhouettes and keycap art from Kenney Input Prompts (CC0).

const CONTROLLERS := {
	"xbox": preload("res://assets/art/prompts/controller_xboxseries.svg"),
	"playstation": preload("res://assets/art/prompts/controller_playstation5.svg"),
	"nintendo": preload("res://assets/art/prompts/controller_switch_pro.svg"),
}

const KEYS := {
	"ESC": preload("res://assets/art/prompts/keyboard_escape.png"),
	"Q": preload("res://assets/art/prompts/keyboard_q.png"),
	"W": preload("res://assets/art/prompts/keyboard_w.png"),
	"E": preload("res://assets/art/prompts/keyboard_e.png"),
	"R": preload("res://assets/art/prompts/keyboard_r.png"),
	"T": preload("res://assets/art/prompts/keyboard_t.png"),
	"Y": preload("res://assets/art/prompts/keyboard_y.png"),
	"U": preload("res://assets/art/prompts/keyboard_u.png"),
	"I": preload("res://assets/art/prompts/keyboard_i.png"),
	"O": preload("res://assets/art/prompts/keyboard_o.png"),
	"P": preload("res://assets/art/prompts/keyboard_p.png"),
	"A": preload("res://assets/art/prompts/keyboard_a.png"),
	"S": preload("res://assets/art/prompts/keyboard_s.png"),
	"D": preload("res://assets/art/prompts/keyboard_d.png"),
	"F": preload("res://assets/art/prompts/keyboard_f.png"),
	"G": preload("res://assets/art/prompts/keyboard_g.png"),
	"H": preload("res://assets/art/prompts/keyboard_h.png"),
	"J": preload("res://assets/art/prompts/keyboard_j.png"),
	"K": preload("res://assets/art/prompts/keyboard_k.png"),
	"L": preload("res://assets/art/prompts/keyboard_l.png"),
	"Z": preload("res://assets/art/prompts/keyboard_z.png"),
	"X": preload("res://assets/art/prompts/keyboard_x.png"),
	"C": preload("res://assets/art/prompts/keyboard_c.png"),
	"V": preload("res://assets/art/prompts/keyboard_v.png"),
	"B": preload("res://assets/art/prompts/keyboard_b.png"),
	"N": preload("res://assets/art/prompts/keyboard_n.png"),
	"M": preload("res://assets/art/prompts/keyboard_m.png"),
	"SPACE": preload("res://assets/art/prompts/keyboard_space.png"),
}

const ROWS := [
	["ESC", "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
	["A", "S", "D", "F", "G", "H", "J", "K", "L"],
	["Z", "X", "C", "V", "B", "N", "M"],
]
const ACTIVE := ["W", "A", "S", "D", "T", "F", "Q", "E", "P", "Z", "ESC", "SPACE"]

var kind := "xbox"
var _regions: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func set_kind(value: String) -> void:
	kind = value
	queue_redraw()


func _draw() -> void:
	if size.x < 48.0 or size.y < 48.0:
		return
	var stage := StyleBoxFlat.new()
	stage.bg_color = Color(0.035, 0.065, 0.16, 0.92)
	stage.set_corner_radius_all(16)
	stage.border_width_left = 1
	stage.border_width_top = 1
	stage.border_width_right = 1
	stage.border_width_bottom = 1
	stage.border_color = Color(0.35, 0.62, 1.0, 0.18)
	draw_style_box(stage, Rect2(Vector2.ZERO, size))
	if kind == "keyboard":
		_draw_keyboard()
	else:
		_draw_controller()


func _draw_controller() -> void:
	var art: Texture2D = CONTROLLERS.get(kind, CONTROLLERS["xbox"])
	if art == null:
		return
	var region := _region(art)
	var box := size - Vector2(size.x * 0.04, size.y * 0.08) * 2.0
	var fit := minf(box.x / region.size.x, box.y / region.size.y)
	var draw_size := region.size * fit
	var pos := (size - draw_size) * 0.5
	draw_texture_rect_region(art, Rect2(pos + Vector2(0, 4), draw_size), region, Color(0.0, 0.0, 0.0, 0.35))
	var tint := Color(0.70, 0.84, 1.0, 0.95)
	if kind == "xbox":
		tint = Color(0.58, 0.90, 0.64, 0.95)
	elif kind == "nintendo":
		tint = Color(1.0, 0.58, 0.60, 0.95)
	draw_texture_rect_region(art, Rect2(pos, draw_size), region, tint)


func _draw_keyboard() -> void:
	var w := size.x
	var h := size.y
	var key := minf(w * 0.062, h * 0.205)
	var gap := key * 0.14
	var row_gap := key * 0.16
	var total := 4.0 * key + 3.0 * row_gap
	var y := (h - total) * 0.5
	for row in ROWS:
		var row_width := float(row.size()) * key + float(row.size() - 1) * gap
		var x := (w - row_width) * 0.5
		for label in row:
			_draw_key(Rect2(x, y, key, key), String(label), ACTIVE.has(label))
			x += key + gap
		y += key + row_gap
	var space_width := key * 5.0 + gap * 4.0
	_draw_key(Rect2((w - space_width) * 0.5, y, space_width, key), "SPACE", true)


func _draw_key(rect: Rect2, label: String, active: bool) -> void:
	var art: Texture2D = KEYS.get(label)
	if art == null:
		return
	var tint := Color(0.45, 0.72, 1.0, 1.0) if active else Color(0.60, 0.70, 0.90, 0.72)
	draw_texture_rect(art, rect, false, tint)


func _region(art: Texture2D) -> Rect2:
	var key := art.resource_path
	if not _regions.has(key):
		var img := art.get_image()
		_regions[key] = img.get_used_rect() if img != null else Rect2(Vector2.ZERO, art.get_size())
	return _regions[key]
