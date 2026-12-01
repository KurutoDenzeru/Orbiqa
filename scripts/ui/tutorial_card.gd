class_name TutorialCard
extends Control

## Guided prompts for the interactive How to Play run.

signal continued
signal skipped

const POWERUPS := [
	{"kind": &"bomb", "title": "Bomb", "text": "Clears a 3 x 3 area."},
	{"kind": &"beam", "title": "Triple Beam", "text": "Clears its row plus the rows above and below."},
	{"kind": &"color", "title": "Color Blast", "text": "Clears every block of that color."},
	{"kind": &"cross", "title": "Cross Blast", "text": "Clears its row and column."},
	{"kind": &"hammer", "title": "Hammer", "text": "Clears a 2 x 2 area."},
]

var _font: Font
var _prompt: PanelContainer
var _step_label: Label
var _title: Label
var _body: Label
var _hint: Label
var _gallery: Control
var _gallery_panel: PanelContainer
var _continue_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_build_prompt()
	_build_gallery()
	visible = false
	resized.connect(_layout)


func show_prompt(step: int, total: int, title: String, body: String, hint: String) -> void:
	if _continue_button != null and _continue_button.has_focus():
		_continue_button.release_focus()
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
	_continue_button.grab_focus()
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
	dim.color = Color(0.01, 0.02, 0.07, 0.78)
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
	box.add_theme_constant_override("separation", 9)
	_gallery_panel.add_child(box)
	var heading := _label("POWERUPS", 28, Palette.TEXT, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	var intro := _label("Clear 3 lines to earn one. Tap a marked block or clear its line.", 16, Palette.TEXT_DIM, false)
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	for info in POWERUPS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		box.add_child(row)
		var icon := TextureRect.new()
		icon.texture = GameTextures.powerup_texture(info["kind"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(40, 40)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
		var text_box := VBoxContainer.new()
		text_box.add_theme_constant_override("separation", 0)
		text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text_box)
		var name_label := _label(String(info["title"]), 18, PowerupStock.ACCENTS[info["kind"]], true)
		text_box.add_child(name_label)
		var desc := _label(String(info["text"]), 15, Palette.TEXT_DIM, false)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_box.add_child(desc)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	var skip := _small_button("SKIP")
	skip.custom_minimum_size.y = 46
	skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skip.pressed.connect(func(): skipped.emit())
	buttons.add_child(skip)
	_continue_button = _small_button("GOT IT")
	_continue_button.custom_minimum_size.y = 46
	_continue_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_continue_button.focus_mode = Control.FOCUS_ALL
	_continue_button.pressed.connect(func(): continued.emit())
	buttons.add_child(_continue_button)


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
