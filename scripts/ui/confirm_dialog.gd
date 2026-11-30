class_name ConfirmDialog
extends Control

## Modal yes/no prompt for destructive or irreversible actions.

signal confirmed
signal cancelled

var title_label: Label
var message_label: Label
var confirm_button: Button
var cancel_button: Button
var _box: VBoxContainer
var _font: Font
var _font_bold: Font


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_font_bold = _font
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.08, 0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(360, 0)
	panel.add_child(box)
	_box = box
	title_label = _label("Quit?", 28, Palette.TEXT, true)
	box.add_child(title_label)
	message_label = _label("", 19, Palette.TEXT_DIM, false)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(message_label)
	cancel_button = _button("Keep Playing", Color(0.22, 0.36, 0.72))
	cancel_button.pressed.connect(cancel)
	box.add_child(cancel_button)
	confirm_button = _button("Quit", Color(0.52, 0.18, 0.22))
	confirm_button.pressed.connect(confirm)
	box.add_child(confirm_button)
	for button in [cancel_button, confirm_button]:
		button.custom_minimum_size.x = 0.0
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resized.connect(_layout_panel)
	_layout_panel()
	visible = false


func _layout_panel() -> void:
	if _box == null:
		return
	_box.custom_minimum_size.x = clampf(size.x - 60.0, 240.0, 360.0)


func open(title: String, message: String, confirm_text: String = "Quit", cancel_text: String = "Keep Playing") -> void:
	title_label.text = title
	message_label.text = message
	confirm_button.text = confirm_text
	cancel_button.text = cancel_text
	visible = true
	cancel_button.grab_focus()


func confirm() -> void:
	if not visible:
		return
	visible = false
	confirmed.emit()


func cancel() -> void:
	if not visible:
		return
	visible = false
	cancelled.emit()


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("cancel")):
		get_viewport().set_input_as_handled()
		cancel()


func _label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	var font := _font_bold if bold else _font
	if font != null:
		label.add_theme_font_override("font", font)
	return label


func _button(text: String, color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	button.custom_minimum_size = Vector2(320, 46)
	button.add_theme_font_size_override("font_size", 21)
	if _font_bold != null:
		button.add_theme_font_override("font", _font_bold)
	button.add_theme_stylebox_override("normal", _button_style(color))
	button.add_theme_stylebox_override("hover", _button_style(color.lightened(0.16)))
	button.add_theme_stylebox_override("pressed", _button_style(color.darkened(0.18)))
	button.add_theme_stylebox_override("focus", _button_style(color.lightened(0.30)))
	button.add_theme_color_override("font_color", Palette.TEXT)
	return button


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.085, 0.20, 0.99)
	style.set_corner_radius_all(20)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.55, 0.70, 1.0, 0.38)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.26)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	return style

