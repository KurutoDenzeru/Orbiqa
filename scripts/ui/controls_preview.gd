class_name ControlsPreview
extends Control

## Controller and keyboard art. Pixlyee pack assets are local additions.
## Kenney Input Prompts remain as the redistributable fallback.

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
const PACK := "res://assets/art/control_pack/"

var kind := "xbox"
var _regions: Dictionary = {}
var _packed: Dictionary = {}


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


func _draw_keyboard() -> void:
	var art := _pack_texture(PACK + "keyboard.png")
	if art != null:
		var region := _region(art)
		var box := size - Vector2(size.x * 0.03, size.y * 0.10) * 2.0
		var fit := minf(box.x / region.size.x, box.y / region.size.y)
		var draw_size := region.size * fit
		draw_texture_rect_region(art, Rect2((size - draw_size) * 0.5, draw_size), region, Color.WHITE)
		return
	_draw_keyboard_fallback()


func _draw_controller() -> void:
	if _pack_controller_ready():
		_draw_pack_controller()
		return
	_draw_controller_fallback()


func _pack_controller_ready() -> bool:
	if kind == "nintendo":
		return false
	var prefix := PACK + ("ps5" if kind == "playstation" else kind) + "/"
	var names := ["dpad.png", "a.png", "b.png", "x.png", "y.png"]
	if kind == "playstation":
		names = ["dpad.png", "cross.png", "circle.png", "square.png", "triangle.png"]
	for file in names:
		if _pack_texture(prefix + file) == null:
			return false
	for file in ["joystick.png", "menu.png"]:
		if _pack_texture(PACK + "common/" + file) == null:
			return false
	return true


func _draw_pack_controller() -> void:
	var w := size.x
	var h := size.y
	var body_w := minf(w * 0.62, h * 2.35)
	var body_h := h * 0.80
	var bx := (w - body_w) * 0.5
	var by := (h - body_h) * 0.5
	var body := StyleBoxFlat.new()
	body.bg_color = Color(0.17, 0.21, 0.31, 1.0)
	body.set_corner_radius_all(int(body_h * 0.46))
	body.border_width_left = 2
	body.border_width_top = 2
	body.border_width_right = 2
	body.border_width_bottom = 2
	body.border_color = Color(0.58, 0.72, 1.0, 0.58)
	body.shadow_color = Color(0, 0, 0, 0.50)
	body.shadow_size = 9
	body.shadow_offset = Vector2(0, 5)
	draw_style_box(body, Rect2(bx, by, body_w, body_h))
	var grip := StyleBoxFlat.new()
	grip.bg_color = body.bg_color
	grip.set_corner_radius_all(int(body_h * 0.24))
	grip.border_width_left = 2
	grip.border_width_top = 2
	grip.border_width_right = 2
	grip.border_width_bottom = 2
	grip.border_color = body.border_color
	draw_style_box(grip, Rect2(bx + body_w * 0.015, by + body_h * 0.34, body_h * 0.44, body_h * 0.72))
	draw_style_box(grip, Rect2(bx + body_w - body_h * 0.455, by + body_h * 0.34, body_h * 0.44, body_h * 0.72))
	var prefix := PACK + ("ps5" if kind == "playstation" else kind) + "/"
	var dpad_size := body_h * 0.50
	_draw_pack_icon(prefix + "dpad.png", Rect2(bx + body_w * 0.10, by + body_h * 0.38, dpad_size, dpad_size))
	var face := body_h * 0.27
	var face_center := Vector2(bx + body_w * 0.79, by + body_h * 0.47)
	var gap := face * 0.98
	var face_names := ["y.png", "a.png", "x.png", "b.png"] if kind == "xbox" else ["triangle.png", "cross.png", "square.png", "circle.png"]
	var spots := [Vector2(0, -gap), Vector2(0, gap), Vector2(-gap, 0), Vector2(gap, 0)]
	for i in 4:
		_draw_pack_icon(prefix + face_names[i], Rect2(face_center + spots[i] - Vector2(face, face) * 0.5, Vector2(face, face)))
	var stick := body_h * 0.34
	for x_ratio in [0.40, 0.60]:
		_draw_pack_icon(PACK + "common/joystick.png", Rect2(bx + body_w * x_ratio - stick * 0.5, by + body_h * 0.66 - stick * 0.5, stick, stick))
	var menu := body_h * 0.15
	_draw_pack_icon(PACK + "common/menu.png", Rect2(bx + body_w * 0.5 - menu * 0.5, by + body_h * 0.12, menu, menu))
	var bumper_size := body_h * 0.28
	_draw_pack_icon(prefix + ("l1.png" if kind == "playstation" else "lb.png"), Rect2(bx + body_w * 0.23, by + body_h * 0.02, bumper_size, bumper_size))
	_draw_pack_icon(prefix + ("r1.png" if kind == "playstation" else "rb.png"), Rect2(bx + body_w * 0.77 - bumper_size, by + body_h * 0.02, bumper_size, bumper_size))


func _draw_pack_icon(path: String, rect: Rect2) -> void:
	var art := _pack_texture(path)
	if art != null:
		draw_texture_rect_region(art, rect, _region(art), Color.WHITE)


func _draw_controller_fallback() -> void:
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


func _draw_keyboard_fallback() -> void:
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


func _pack_texture(path: String) -> Texture2D:
	if _packed.has(path):
		return _packed[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_packed[path] = tex
	return tex


func _region(art: Texture2D) -> Rect2:
	var key := art.resource_path
	if not _regions.has(key):
		var img := art.get_image()
		if img != null:
			var used := img.get_used_rect()
			_regions[key] = Rect2(Vector2(used.position), Vector2(used.size))
		else:
			_regions[key] = Rect2(Vector2.ZERO, art.get_size())
	return _regions[key]
