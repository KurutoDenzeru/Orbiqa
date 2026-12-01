class_name TutorialCard
extends Control

## Guided prompts for the interactive How to Play run.

signal continued
signal skipped

const POWERUPS := [
	{"kind": &"bomb", "title": "Bomb", "text": "Clears a 3 × 3 area."},
	{"kind": &"beam", "title": "Triple Beam", "text": "Clears its row plus the rows above and below."},
	{"kind": &"color", "title": "Color Blast", "text": "Clears every block of that color."},
	{"kind": &"cross", "title": "Cross Blast", "text": "Clears its row and column."},
	{"kind": &"hammer", "title": "Hammer", "text": "Clears a 2 × 2 area."},
]

var _font: Font
var _prompt: PanelContainer
var _step_label: Label
var _title: Label
var _body: Label
var _hint: Label
var _gallery: Control
var _gallery_panel: PanelContainer
var _powerup_step: Label
var _powerup_icon: TextureRect
var _powerup_title: Label
var _powerup_body: Label
var _powerup_grid: GridContainer
var _powerup_cells: Array[ColorRect] = []
var _powerup_back: Button
var _powerup_next: Button
var _powerup_index := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_build_prompt()
	_build_gallery()
	visible = false
	resized.connect(_layout)


func show_prompt(step: int, total: int, title: String, body: String, hint: String) -> void:
	if _powerup_next != null and _powerup_next.has_focus():
		_powerup_next.release_focus()
	_gallery.visible = false
	_prompt.visible = true
	visible = true
	_step_label.text = "STEP %d OF %d" % [step, total]
	_title.text = title
	_body.text = body
	_hint.text = hint
	_layout.call_deferred()


func show_powerups() -> void:
	_prompt.visible = false
	_gallery.visible = true
	visible = true
	_powerup_index = 0
	_show_powerup(0)
	_powerup_next.grab_focus()
	_layout.call_deferred()


func hide_all() -> void:
	visible = false
	_prompt.visible = false
	_gallery.visible = false


func is_modal_open() -> bool:
	return visible and _gallery.visible


func _build_prompt() -> void:
	_prompt = PanelContainer.new()
	_prompt.mouse_filter = Control.MOUSE_FILTER_STOP
	_prompt.add_theme_stylebox_override("panel", _glass_style(Color(0.035, 0.06, 0.16, 0.96), Color(1.0, 0.78, 0.10, 0.62), 16))
	add_child(_prompt)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	_prompt.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	box.add_child(top)
	_step_label = _label("STEP 1 OF 3", 13, Palette.GOLD, true)
	_step_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_step_label)
	var skip := _small_button("SKIP")
	skip.custom_minimum_size = Vector2(72, 40)
	skip.pressed.connect(func(): skipped.emit())
	top.add_child(skip)
	_title = _label("", 23, Palette.TEXT, true)
	box.add_child(_title)
	_body = _label("", 16, Palette.TEXT_DIM, false)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_body)
	_hint = _label("", 15, Color(0.55, 0.90, 1.0, 0.95), false)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_hint)


func _build_gallery() -> void:
	_gallery = Control.new()
	_gallery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gallery.mouse_filter = Control.MOUSE_FILTER_STOP
	_gallery.visible = false
	add_child(_gallery)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.07, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_gallery.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gallery.add_child(center)
	_gallery_panel = PanelContainer.new()
	_gallery_panel.custom_minimum_size = Vector2(360, 0)
	_gallery_panel.add_theme_stylebox_override("panel", _glass_style(Color(0.05, 0.08, 0.20, 0.99), Color(0.55, 0.78, 1.0, 0.48), 20))
	center.add_child(_gallery_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_gallery_panel.add_child(box)
	var heading := _label("POWERUPS", 28, Palette.TEXT, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	var intro := _label("Earn one every 3 lines. Tap the marked block or clear its line.", 16, Palette.TEXT_DIM, false)
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	var step_row := HBoxContainer.new()
	step_row.add_theme_constant_override("separation", 8)
	box.add_child(step_row)
	_powerup_step = _label("1 OF 5", 14, Palette.GOLD, true)
	_powerup_step.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	step_row.add_child(_powerup_step)
	var skip := _small_button("SKIP")
	skip.custom_minimum_size = Vector2(72, 36)
	skip.pressed.connect(func(): skipped.emit())
	step_row.add_child(skip)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	box.add_child(head)
	_powerup_icon = TextureRect.new()
	_powerup_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_powerup_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_powerup_icon.custom_minimum_size = Vector2(54, 54)
	_powerup_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(_powerup_icon)
	var text_box := VBoxContainer.new()
	text_box.add_theme_constant_override("separation", 0)
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(text_box)
	_powerup_title = _label("", 22, Palette.TEXT, true)
	text_box.add_child(_powerup_title)
	_powerup_body = _label("", 16, Palette.TEXT_DIM, false)
	_powerup_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_box.add_child(_powerup_body)
	_powerup_grid = GridContainer.new()
	_powerup_grid.columns = 8
	_powerup_grid.add_theme_constant_override("h_separation", 2)
	_powerup_grid.add_theme_constant_override("v_separation", 2)
	_powerup_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_powerup_grid)
	for i in 64:
		var cell := ColorRect.new()
		cell.custom_minimum_size = Vector2(20, 20)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_powerup_grid.add_child(cell)
		_powerup_cells.append(cell)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	_powerup_back = _small_button("BACK")
	_powerup_back.custom_minimum_size.y = 44
	_powerup_back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_powerup_back.focus_mode = Control.FOCUS_ALL
	_powerup_back.pressed.connect(_previous_powerup)
	buttons.add_child(_powerup_back)
	_powerup_next = _small_button("NEXT")
	_powerup_next.custom_minimum_size.y = 44
	_powerup_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_powerup_next.focus_mode = Control.FOCUS_ALL
	_powerup_next.pressed.connect(_next_powerup)
	buttons.add_child(_powerup_next)


func _show_powerup(index: int) -> void:
	_powerup_index = clampi(index, 0, POWERUPS.size() - 1)
	var info: Dictionary = POWERUPS[_powerup_index]
	var kind: StringName = info["kind"]
	_powerup_step.text = "%d OF %d" % [_powerup_index + 1, POWERUPS.size()]
	_powerup_icon.texture = GameTextures.powerup_texture(kind)
	_powerup_title.text = String(info["title"])
	_powerup_title.add_theme_color_override("font_color", PowerupStock.ACCENTS[kind])
	_powerup_body.text = String(info["text"])
	_powerup_back.disabled = _powerup_index == 0
	_powerup_next.text = "GOT IT" if _powerup_index == POWERUPS.size() - 1 else "NEXT"
	_preview_powerup(kind)


func _next_powerup() -> void:
	if _powerup_index >= POWERUPS.size() - 1:
		continued.emit()
		return
	_show_powerup(_powerup_index + 1)
	_powerup_next.grab_focus()


func _previous_powerup() -> void:
	if _powerup_index <= 0:
		return
	_show_powerup(_powerup_index - 1)
	_powerup_next.grab_focus()


func _preview_powerup(kind: StringName) -> void:
	var accent: Color = PowerupStock.ACCENTS[kind]
	var target_color := 5
	for y in 8:
		for x in 8:
			var index := 1 + ((x * 2 + y * 3) % 8)
			var affected := false
			match kind:
				&"bomb":
					affected = absi(x - 3) <= 1 and absi(y - 3) <= 1
				&"beam":
					affected = y >= 2 and y <= 4
				&"color":
					affected = index == target_color
				&"cross":
					affected = x == 3 or y == 3
				&"hammer":
					affected = x >= 3 and x <= 4 and y >= 3 and y <= 4
			var cell: ColorRect = _powerup_cells[y * 8 + x]
			if affected:
				cell.color = accent
			elif index == 0:
				cell.color = Color(0.10, 0.15, 0.31)
			else:
				cell.color = Palette.color_for(index).darkened(0.58)


func _layout() -> void:
	if _prompt == null:
		return
	var width := minf(size.x - 24.0, 560.0)
	_prompt.position = Vector2((size.x - width) * 0.5, 106.0 if size.x > size.y else 188.0)
	_prompt.size = Vector2(width, 156.0 if width > 420.0 else 196.0)
	_gallery_panel.custom_minimum_size.x = minf(size.x - 32.0, 420.0)


func _label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	var font := _font if not bold else _font
	if font != null:
		label.add_theme_font_override("font", font)
	return label


func _small_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	button.custom_minimum_size = Vector2(64, 30)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 16)
	if _font != null:
		button.add_theme_font_override("font", _font)
	button.add_theme_color_override("font_color", Palette.TEXT)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.26, 0.54)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.38, 0.72)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.10, 0.18, 0.40)))
	return button


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(8)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


func _glass_style(bg: Color, border: Color, corner: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(corner)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = border
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.26)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	return style
