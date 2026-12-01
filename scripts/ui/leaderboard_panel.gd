class_name LeaderboardPanel
extends Control

## Local top-runs board. No network and no account.

signal closed

var back_button: Button
var _list: VBoxContainer
var _empty: Label
var _font: Font
var _font_bold: Font
var _panel: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_font_bold = _font
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.045, 0.12, 0.90)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size = Vector2(460.0, 0.0)
	_panel.add_child(box)

	var title := _label("LEADERBOARD", 32, Palette.TEXT, true)
	box.add_child(title)
	box.add_child(_label("Local top runs on this device", 18, Palette.TEXT_DIM, false))

	_empty = _label("No runs yet. Play a run to claim the first spot.", 19, Palette.TEXT_DIM, false)
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_empty)

	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 5)
	box.add_child(_list)

	back_button = Button.new()
	back_button.text = "Back"
	back_button.custom_minimum_size = Vector2(220.0, 46.0)
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.add_theme_font_size_override("font_size", 22)
	if _font_bold != null:
		back_button.add_theme_font_override("font", _font_bold)
	back_button.add_theme_stylebox_override("normal", _style(Color(0.18, 0.30, 0.68)))
	back_button.add_theme_stylebox_override("hover", _style(Color(0.25, 0.42, 0.82)))
	back_button.add_theme_stylebox_override("pressed", _style(Color(0.12, 0.22, 0.52)))
	back_button.add_theme_color_override("font_color", Palette.TEXT)
	back_button.pressed.connect(close)
	box.add_child(back_button)
	visible = false
	resized.connect(_layout_panel)
	_layout_panel()


func open() -> void:
	_refresh()
	visible = true
	back_button.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _refresh() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var entries := LeaderboardStore.top(LeaderboardStore.TOP_LIMIT)
	_empty.visible = entries.is_empty()
	for index in entries.size():
		var entry: Dictionary = entries[index]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_list.add_child(row)
		var rank := _label("%d" % (index + 1), 17, Palette.GOLD, true)
		rank.custom_minimum_size = Vector2(24.0, 0.0)
		rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(rank)
		var name_label := _label(String(entry["name"]), 19, Palette.TEXT, false)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.clip_text = true
		row.add_child(name_label)
		var score := _label("%d" % int(entry["score"]), 19, Palette.GOLD, true)
		score.custom_minimum_size = Vector2(86.0, 0.0)
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(score)
		var detail := _label("L%d" % int(entry["lines"]), 16, Palette.TEXT_DIM, false)
		detail.custom_minimum_size = Vector2(38.0, 0.0)
		detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(detail)


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("cancel")):
		get_viewport().set_input_as_handled()
		close()


func _layout_panel() -> void:
	if _panel == null:
		return
	_panel.custom_minimum_size.x = clampf(size.x - 56.0, 300.0, 460.0)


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


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.085, 0.20, 0.98)
	style.set_corner_radius_all(22)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.42, 0.64, 1.0, 0.40)
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 26
	style.content_margin_bottom = 26
	return style


func _style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style
