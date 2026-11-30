class_name StatisticsPanel
extends Control

## Read-only player statistics with a single back action.

signal closed

var values := {}
var powerup_label: Label
var back_button: Button
var _panel: PanelContainer
var _box: VBoxContainer
var _grid: GridContainer
var _font: Font
var _font_bold: Font


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_font_bold = _font
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.045, 0.12, 0.86)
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
	box.custom_minimum_size = Vector2(450, 0)
	_panel.add_child(box)
	_box = box

	var title := _label("STATISTICS", 32, Palette.TEXT, true)
	box.add_child(title)
	var subtitle := _label("Your best runs and powerup use", 18, Palette.TEXT_DIM, false)
	box.add_child(subtitle)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 7)
	box.add_child(grid)
	_grid = grid
	for key in ["best_score", "best_combo", "best_grid", "perfect_clears", "total_lines", "total_runs", "powerups_earned"]:
		var name_label := _label(_stat_name(key), 20, Palette.TEXT_DIM, false)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(name_label)
		var value_label := _label("0", 23, Palette.GOLD, true)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(value_label)
		values[key] = value_label

	var divider := HSeparator.new()
	box.add_child(divider)
	powerup_label = _label("", 19, Palette.TEXT_DIM, false)
	powerup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	powerup_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(powerup_label)

	back_button = Button.new()
	back_button.text = "Back"
	back_button.clip_text = false
	back_button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.custom_minimum_size = Vector2(220, 46)
	back_button.add_theme_font_size_override("font_size", 22)
	if _font_bold != null:
		back_button.add_theme_font_override("font", _font_bold)
	back_button.add_theme_stylebox_override("normal", _button_style(Color(0.18, 0.30, 0.68)))
	back_button.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.42, 0.82)))
	back_button.add_theme_stylebox_override("pressed", _button_style(Color(0.12, 0.22, 0.52)))
	back_button.add_theme_stylebox_override("focus", _button_style(Color(0.30, 0.50, 0.90)))
	back_button.add_theme_color_override("font_color", Palette.TEXT)
	back_button.pressed.connect(close)
	box.add_child(back_button)
	resized.connect(_layout_panel)
	_layout_panel()
	visible = false


func _layout_panel() -> void:
	if _box == null:
		return
	var panel_width := clampf(size.x - 56.0, 260.0, 450.0)
	_box.custom_minimum_size.x = panel_width
	if _grid != null:
		_grid.add_theme_constant_override("h_separation", 24 if panel_width < 360.0 else 40)
	if back_button != null:
		back_button.custom_minimum_size.x = panel_width


func open(data: Dictionary) -> void:
	var powerups: Dictionary = data.get("powerups_used", {})
	var used_total := 0
	for kind in PowerupStock.TYPES:
		used_total += int(powerups.get(String(kind), powerups.get(kind, 0)))
	values["best_score"].text = _number(data.get("best_score", 0))
	values["best_combo"].text = "x%d" % int(data.get("best_combo", 0))
	values["best_grid"].text = "%dx%d" % [int(data.get("best_grid", 8)), int(data.get("best_grid", 8))]
	values["perfect_clears"].text = _number(data.get("perfect_clears", 0))
	values["total_lines"].text = _number(data.get("total_lines", 0))
	values["total_runs"].text = _number(data.get("total_runs", 0))
	values["powerups_earned"].text = _number(data.get("powerups_earned", 0))
	var lines: Array[String] = []
	for kind in PowerupStock.TYPES:
		var count := int(powerups.get(String(kind), powerups.get(kind, 0)))
		lines.append("%s  %d" % [String(PowerupStock.LABELS[kind]), count])
	powerup_label.text = "POWERUPS USED  %d\n%s" % [used_total, "\n".join(lines)]
	visible = true
	back_button.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("cancel")):
		get_viewport().set_input_as_handled()
		close()


func _stat_name(key: String) -> String:
	match key:
		"best_score": return "Best score"
		"best_combo": return "Best combo"
		"best_grid": return "Largest grid"
		"perfect_clears": return "Perfect clears"
		"total_lines": return "Lines cleared"
		"total_runs": return "Runs played"
		"powerups_earned": return "Powerups earned"
	return key.capitalize()


func _number(value: Variant) -> String:
	return "%d" % int(value)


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
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.26)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	return style


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

