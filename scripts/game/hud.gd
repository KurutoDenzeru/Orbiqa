class_name HUD
extends CanvasLayer

signal pause_pressed
signal restart_pressed
signal resume_pressed
signal quit_pressed
signal settings_pressed
signal music_volume_changed(value: float)
signal sfx_volume_changed(value: float)
signal motion_changed(value: bool)
signal color_changed(value: bool)
signal fullscreen_changed(value: bool)
signal haptics_changed(value: bool)
signal undo_pressed
signal quit_confirmed

var score_label: Label
var best_label: Label
var combo_label: Label
var gain_label: Label
var grid_label: Label
var banner_label: Label
var pause_button: TextureButton
var undo_button: Button
var game_over_overlay: CenterContainer
var game_over_stats: Label
var again_button: Button
var pause_overlay: CenterContainer
var resume_button: Button
var combo_pips: ComboPips
var settings: SettingsPanel
var hint_box: HBoxContainer
var pad_hint: HBoxContainer
var key_hint: VBoxContainer
var key_caps := {}
var _hint_action_labels: Array[Label] = []
var text_hint: Label
var pad_icons: Array[TextureRect] = []
var pad_type := "xbox"
var _applied_pad_type := ""

var quit_dialog: ConfirmDialog

const PAD_ICONS := {
	"xbox": ["xbox_dpad_all", "xbox_button_a", "xbox_button_b", "xbox_button_x", "xbox_button_y"],
	"playstation": ["playstation_dpad_all", "playstation_button_cross", "playstation_button_circle", "playstation_button_square", "playstation_button_triangle"],
	"nintendo": ["switch_dpad_all", "switch_button_b", "switch_button_a", "xbox_button_y", "xbox_button_x"],
}

var _gain_tween: Tween
var _banner_tween: Tween
var _gain_y := 198.0
var _font: Font
var _font_bold: Font
var _crown: CrownIcon
var _score_glow: TextureRect
var _score_bg: Panel
var _best_bg: Panel
var _grid_bg: Panel
var _pause_panel: PanelContainer
var _game_over_panel: PanelContainer
var _pause_bg: Panel
var _hint_bg: Panel


func _ready() -> void:
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_font_bold = _font
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	_score_glow = TextureRect.new()
	_score_glow.texture = GameTextures.light_texture()
	_score_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_score_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_score_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_score_glow.modulate = Color(0.25, 0.45, 1.0, 0.18)
	_score_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_score_glow)
	_score_bg = Panel.new()
	_score_bg.add_theme_stylebox_override("panel", _glass_style(Color(0.04, 0.07, 0.18, 0.78), Color(0.42, 0.68, 1.0, 0.30), 22))
	_score_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_score_bg)
	_best_bg = Panel.new()
	_best_bg.add_theme_stylebox_override("panel", _glass_style(Color(0.04, 0.07, 0.18, 0.80), Color(1.0, 0.78, 0.10, 0.38), 22))
	_best_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_best_bg)

	score_label = _label(root, Rect2(0, 58, 540, 80), 56, Palette.TEXT)
	score_label.text = "0"
	if _font_bold != null:
		score_label.add_theme_font_override("font", _font_bold)
	best_label = _label(root, Rect2(58, 14, 220, 36), 23, Palette.GOLD)
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	best_label.text = "0"
	if _font_bold != null:
		best_label.add_theme_font_override("font", _font_bold)

	var crown := CrownIcon.new()
	_crown = crown
	crown.position = Vector2(18, 14)
	crown.size = Vector2(32, 32)
	crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crown)

	combo_label = _label(root, Rect2(0, 146, 540, 34), 22, Palette.GOLD)
	if _font_bold != null:
		combo_label.add_theme_font_override("font", _font_bold)
	combo_label.visible = false
	combo_pips = ComboPips.new()
	combo_pips.position = Vector2(243, 182)
	combo_pips.size = Vector2(54, 12)
	combo_pips.visible = false
	combo_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(combo_pips)
	gain_label = _label(root, Rect2(0, 198, 540, 24), 20, Palette.GOLD)
	gain_label.visible = false

	_grid_bg = Panel.new()
	_grid_bg.add_theme_stylebox_override("panel", _glass_style(Color(0.04, 0.07, 0.18, 0.76), Color(0.42, 0.85, 1.0, 0.28), 12))
	_grid_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_grid_bg)
	grid_label = _label(root, Rect2(18, 58, 170, 24), 20, Color(0.55, 0.90, 1.0, 0.95))
	grid_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	grid_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	grid_label.text = "GRID 8x8"
	if _font_bold != null:
		grid_label.add_theme_font_override("font", _font_bold)

	_hint_bg = Panel.new()
	_hint_bg.add_theme_stylebox_override("panel", _glass_style(Color(0.035, 0.06, 0.16, 0.62), Color(0.40, 0.64, 1.0, 0.18), 18))
	_hint_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_hint_bg)
	_build_hint_bar(root)

	_pause_bg = Panel.new()
	_pause_bg.add_theme_stylebox_override("panel", _glass_style(Color(0.04, 0.07, 0.18, 0.72), Color(0.45, 0.70, 1.0, 0.32), 26))
	_pause_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_pause_bg)
	pause_button = TextureButton.new()
	pause_button.texture_normal = GameTextures.gear_texture()
	pause_button.ignore_texture_size = true
	pause_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pause_button.position = Vector2(478, 12)
	pause_button.size = Vector2(44, 44)
	pause_button.focus_mode = Control.FOCUS_ALL
	pause_button.tooltip_text = "Pause and settings"
	pause_button.modulate = Color(1.0, 1.0, 1.0, 0.9)
	pause_button.pressed.connect(func(): pause_pressed.emit())
	root.add_child(pause_button)

	undo_button = Button.new()
	undo_button.clip_text = false
	undo_button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	undo_button.custom_minimum_size = Vector2(110, 36)
	undo_button.size = Vector2(110, 36)
	undo_button.text = "UNDO"
	undo_button.icon = GameTextures.powerup_texture(&"undo")
	undo_button.expand_icon = true
	undo_button.add_theme_constant_override("icon_max_width", 20)
	undo_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	undo_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	undo_button.focus_mode = Control.FOCUS_NONE
	undo_button.tooltip_text = "Undo the last action (Z)"
	undo_button.add_theme_font_size_override("font_size", 14)
	if _font_bold != null:
		undo_button.add_theme_font_override("font", _font_bold)
	undo_button.add_theme_color_override("font_color", Palette.TEXT)
	undo_button.add_theme_color_override("font_disabled_color", Color(0.55, 0.63, 0.82, 0.55))
	undo_button.add_theme_stylebox_override("normal", _glass_button_style(Color(0.04, 0.07, 0.18, 0.78), Color(0.42, 0.68, 1.0, 0.30), 14))
	undo_button.add_theme_stylebox_override("hover", _glass_button_style(Color(0.10, 0.18, 0.38, 0.92), Color(0.60, 0.82, 1.0, 0.62), 14))
	undo_button.add_theme_stylebox_override("pressed", _glass_button_style(Color(0.03, 0.06, 0.16, 0.92), Color(0.42, 0.68, 1.0, 0.50), 14))
	undo_button.add_theme_stylebox_override("focus", _glass_button_style(Color(0.10, 0.18, 0.38, 0.55), Color(0.65, 0.86, 1.0, 0.95), 14))
	undo_button.add_theme_stylebox_override("disabled", _glass_button_style(Color(0.03, 0.05, 0.12, 0.55), Color(0.30, 0.40, 0.60, 0.18), 14))
	undo_button.disabled = true
	undo_button.pressed.connect(func(): undo_pressed.emit())
	root.add_child(undo_button)

	_build_game_over(root)
	_build_pause(root)
	quit_dialog = ConfirmDialog.new()
	root.add_child(quit_dialog)
	quit_dialog.confirmed.connect(func(): quit_confirmed.emit())
	banner_label = _label(root, Rect2(0, 250, 540, 42), 24, Palette.GOLD)
	banner_label.visible = false
	banner_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.45))
	banner_label.add_theme_constant_override("shadow_offset_y", 3)

	settings = SettingsPanel.new()
	root.add_child(settings)
	settings.music_changed.connect(func(value): music_volume_changed.emit(value))
	settings.sfx_changed.connect(func(value): sfx_volume_changed.emit(value))
	settings.motion_changed.connect(func(value): motion_changed.emit(value))
	settings.color_changed.connect(func(value): color_changed.emit(value))
	settings.fullscreen_changed.connect(func(value): fullscreen_changed.emit(value))
	settings.haptics_changed.connect(func(value): haptics_changed.emit(value))


func layout(viewport: Vector2, landscape: bool, safe: Rect2 = Rect2()) -> void:
	if safe.size.x <= 0.0 or safe.size.y <= 0.0:
		safe = Rect2(Vector2.ZERO, viewport)
	var left := safe.position.x
	var top := safe.position.y
	var width := safe.size.x
	var bottom := safe.position.y + safe.size.y
	score_label.position = Vector2(left, top + (14.0 if landscape else 58.0))
	score_label.size = Vector2(width, 80)
	var score_y := score_label.position.y
	_score_glow.position = Vector2(left + (width - 340.0) * 0.5, score_y - 44.0)
	_score_glow.size = Vector2(340.0, 160.0)
	var score_width := clampf(width * 0.38, 200.0, 300.0)
	_score_bg.position = Vector2(left + (width - score_width) * 0.5, score_y - 6.0)
	_score_bg.size = Vector2(score_width, 86.0)
	_best_bg.position = Vector2(left + 6.0, top + 6.0)
	_best_bg.size = Vector2(150.0, 44.0)
	best_label.position = Vector2(left + 58.0, top + 14.0)
	best_label.size = Vector2(84.0, 36.0)
	_crown.position = Vector2(left + 20.0, top + 13.0)
	combo_label.position = Vector2(left, top + (96.0 if landscape else 146.0))
	combo_label.size = Vector2(width, 34)
	combo_pips.position = Vector2(left + (width - 54.0) * 0.5, top + (132.0 if landscape else 182.0))
	gain_label.position = Vector2(left, top + (146.0 if landscape else 198.0))
	_gain_y = gain_label.position.y
	gain_label.size = Vector2(width, 24)
	pause_button.position = Vector2(left + width - 62.0, top + 12.0)
	_pause_bg.position = Vector2(left + width - 66.0, top + 8.0)
	_pause_bg.size = Vector2(52.0, 52.0)
	var action_width := clampf(width * 0.22, 112.0, 144.0)
	undo_button.position = Vector2(left + width - action_width - 12.0, top + 62.0)
	undo_button.size = Vector2(action_width, 38.0)
	_grid_bg.position = Vector2(left + 6.0, top + 54.0)
	_grid_bg.size = Vector2(136.0, 30.0)
	grid_label.position = Vector2(left + 18.0, top + 57.0)
	grid_label.size = Vector2(116.0, 24.0)
	banner_label.position = Vector2(left, top + (88.0 if landscape else 130.0))
	banner_label.size = Vector2(width, 42.0)
	var hint_width := clampf(width * 0.86, 520.0, 820.0)
	hint_width = minf(hint_width, width - 20.0)
	var hint_scale := clampf(width / 540.0, 1.0, 1.35)
	var hint_height := 64.0 * hint_scale
	_hint_bg.position = Vector2(left + (width - hint_width) * 0.5, bottom - hint_height - 16.0)
	_hint_bg.size = Vector2(hint_width, hint_height)
	hint_box.offset_left = left
	hint_box.offset_right = -(viewport.x - (left + width))
	hint_box.offset_top = bottom - hint_height - 16.0
	hint_box.offset_bottom = bottom - 16.0
	if text_hint != null:
		text_hint.add_theme_font_size_override("font_size", roundi(20.0 * hint_scale))
	for action_label in _hint_action_labels:
		action_label.add_theme_font_size_override("font_size", roundi(19.0 * hint_scale))
	for entry in key_caps.values():
		var cap: PanelContainer = entry["cap"]
		var icon: TextureRect = entry["icon"]
		var key_label: Label = entry["label"]
		cap.custom_minimum_size = Vector2(30.0, 28.0) * hint_scale
		icon.custom_minimum_size = Vector2(20.0, 20.0) * hint_scale
		key_label.add_theme_font_size_override("font_size", roundi(17.0 * hint_scale))
	var dialog_width := clampf(width - 40.0, 260.0, 380.0)
	if _pause_panel != null:
		_pause_panel.custom_minimum_size.x = dialog_width
	if _game_over_panel != null:
		_game_over_panel.custom_minimum_size.x = dialog_width


func _glass_button_style(bg: Color, border: Color, corner: int) -> StyleBoxFlat:
	var style := _glass_style(bg, border, corner)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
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
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.20)
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 2)
	return style


func _build_hint_bar(root: Control) -> void:
	hint_box = HBoxContainer.new()
	hint_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hint_box.add_theme_constant_override("separation", 10)
	hint_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hint_box.offset_top = 914
	hint_box.offset_bottom = 950
	root.add_child(hint_box)

	text_hint = Label.new()
	text_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font != null:
		text_hint.add_theme_font_override("font", _font)
	text_hint.add_theme_font_size_override("font_size", 20)
	text_hint.add_theme_color_override("font_color", Palette.TEXT_DIM)
	text_hint.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.28))
	text_hint.add_theme_constant_override("shadow_offset_x", 0)
	text_hint.add_theme_constant_override("shadow_offset_y", 2)
	text_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_box.add_child(text_hint)

	pad_hint = HBoxContainer.new()
	pad_hint.alignment = BoxContainer.ALIGNMENT_CENTER
	pad_hint.add_theme_constant_override("separation", 12)
	pad_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint_box.add_child(pad_hint)
	_pad_hint_item("Move")
	_pad_hint_item("Place")
	_pad_hint_item("Cancel")
	_pad_hint_item("Rotate")
	_pad_hint_item("Field")
	_apply_pad_icons()

	key_hint = VBoxContainer.new()
	key_hint.alignment = BoxContainer.ALIGNMENT_CENTER
	key_hint.add_theme_constant_override("separation", 4)
	key_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	key_hint.visible = false
	hint_box.add_child(key_hint)
	var first_row := HBoxContainer.new()
	first_row.alignment = BoxContainer.ALIGNMENT_CENTER
	first_row.add_theme_constant_override("separation", 10)
	key_hint.add_child(first_row)
	_key_hint_group(first_row, [&"move_left", &"move_right"], "Move")
	_key_hint_group(first_row, [&"place"], "Place")
	_key_hint_group(first_row, [&"cancel"], "Cancel")
	var second_row := HBoxContainer.new()
	second_row.alignment = BoxContainer.ALIGNMENT_CENTER
	second_row.add_theme_constant_override("separation", 10)
	key_hint.add_child(second_row)
	_key_hint_group(second_row, [&"field_use"], "Field")
	_key_hint_group(second_row, [&"rotate"], "Rotate")
	_key_hint_group(second_row, [&"undo"], "Undo")
	_refresh_key_hint()


func _key_hint_group(parent: HBoxContainer, actions: Array, text: String) -> void:
	var group := HBoxContainer.new()
	group.add_theme_constant_override("separation", 4)
	group.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(group)
	for action in actions:
		group.add_child(_key_cap(StringName(action)))
	var action_label := Label.new()
	action_label.text = text
	action_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font != null:
		action_label.add_theme_font_override("font", _font)
	action_label.add_theme_font_size_override("font_size", 19)
	action_label.add_theme_color_override("font_color", Palette.TEXT_DIM)
	group.add_child(action_label)
	_hint_action_labels.append(action_label)


func _key_cap(action: StringName) -> PanelContainer:
	var cap := PanelContainer.new()
	cap.custom_minimum_size = Vector2(30.0, 28.0)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cap.add_theme_stylebox_override("panel", _keycap_style())
	var content := HBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 0)
	cap.add_child(content)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(20.0, 20.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.visible = false
	content.add_child(icon)
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.visible = false
	if _font_bold != null:
		label.add_theme_font_override("font", _font_bold)
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Palette.TEXT)
	content.add_child(label)
	key_caps[action] = {"cap": cap, "icon": icon, "label": label}
	return cap


func _keycap_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.12, 0.28, 0.96)
	style.set_corner_radius_all(6)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.55, 0.78, 1.0, 0.42)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
	style.shadow_size = 2
	style.shadow_offset = Vector2(0.0, 2.0)
	return style


func _refresh_key_hint() -> void:
	for action in key_caps:
		var state: Dictionary = key_caps[action]
		var icon: TextureRect = state["icon"]
		var label: Label = state["label"]
		icon.visible = false
		label.visible = false
		var code := Bindings.first_key_code(StringName(action))
		match code:
			KEY_LEFT:
				icon.texture = GameTextures.key_arrow_texture("left")
				icon.visible = true
			KEY_RIGHT:
				icon.texture = GameTextures.key_arrow_texture("right")
				icon.visible = true
			KEY_UP:
				icon.texture = GameTextures.key_arrow_texture("up")
				icon.visible = true
			KEY_DOWN:
				icon.texture = GameTextures.key_arrow_texture("down")
				icon.visible = true
			KEY_SPACE:
				label.text = "Space"
				label.visible = true
			KEY_ESCAPE:
				label.text = "Esc"
				label.visible = true
			KEY_BACKSPACE:
				label.text = "Bksp"
				label.visible = true
			KEY_ENTER, KEY_KP_ENTER:
				label.text = "Enter"
				label.visible = true
			_:
				label.text = OS.get_keycode_string(code) if code != 0 else "?"
				label.visible = true


func _pad_hint_item(text: String) -> void:
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(26, 26)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pad_hint.add_child(icon)
	pad_icons.append(icon)
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font != null:
		label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Palette.TEXT_DIM)
	pad_hint.add_child(label)

func set_pad_type(type: String) -> void:
	pad_type = type
	_apply_pad_icons()


func _apply_pad_icons() -> void:
	if _applied_pad_type == pad_type:
		return
	_applied_pad_type = pad_type
	var names: Array = PAD_ICONS.get(pad_type, PAD_ICONS["xbox"])
	for i in mini(pad_icons.size(), names.size()):
		var path := "res://assets/art/prompts/%s.png" % names[i]
		if not ResourceLoader.exists(path):
			path = "res://assets/art/prompts/%s.svg" % names[i]
		pad_icons[i].texture = load(path)



func _label(parent: Control, rect: Rect2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.22))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)
	if _font != null:
		label.add_theme_font_override("font", _font)
	parent.add_child(label)
	return label


func _button(parent: Control, text: String, rect: Rect2) -> Button:
	var button := Button.new()
	button.text = text
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	button.custom_minimum_size = rect.size
	button.position = rect.position
	button.size = rect.size
	if _font_bold != null:
		button.add_theme_font_override("font", _font_bold)
	elif _font != null:
		button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.25, 0.38, 0.72)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.30, 0.45, 0.82)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.18, 0.28, 0.58)))
	button.add_theme_color_override("font_color", Palette.TEXT)
	parent.add_child(button)
	return button


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(10)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Palette.PANEL_BG
	style.set_corner_radius_all(18)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(1.0, 1.0, 1.0, 0.10)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.25)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	return style


func _build_game_over(parent: Node) -> void:
	game_over_overlay = CenterContainer.new()
	game_over_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_over_overlay.visible = false
	game_over_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(game_over_overlay)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	game_over_overlay.add_child(panel)
	_game_over_panel = panel
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := _label(box, Rect2(0, 0, 320, 48), 32, Palette.TEXT)
	title.text = "Game Over"
	if _font_bold != null:
		title.add_theme_font_override("font", _font_bold)
	game_over_stats = _label(box, Rect2(0, 0, 320, 140), 20, Palette.TEXT_DIM)
	game_over_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	again_button = _button(box, "Play Again", Rect2(0, 0, 240, 52))
	again_button.pressed.connect(func(): restart_pressed.emit())
	var quit_button := _button(box, "Quit", Rect2(0, 0, 240, 44))
	quit_button.pressed.connect(func(): quit_pressed.emit())
	for button in [again_button, quit_button]:
		button.custom_minimum_size.x = 0.0
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _build_pause(parent: Node) -> void:
	pause_overlay = CenterContainer.new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(pause_overlay)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	pause_overlay.add_child(panel)
	_pause_panel = panel
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := _label(box, Rect2(0, 0, 320, 48), 32, Palette.TEXT)
	title.text = "Paused"
	if _font_bold != null:
		title.add_theme_font_override("font", _font_bold)
	resume_button = _button(box, "Resume", Rect2(0, 0, 240, 52))
	resume_button.pressed.connect(func(): resume_pressed.emit())
	var restart_button := _button(box, "Restart", Rect2(0, 0, 240, 44))
	restart_button.pressed.connect(func(): restart_pressed.emit())
	var settings_button := _button(box, "Settings", Rect2(0, 0, 240, 44))
	settings_button.pressed.connect(func(): settings_pressed.emit())
	var quit_button := _button(box, "Quit Run", Rect2(0, 0, 240, 44))
	quit_button.pressed.connect(func(): quit_pressed.emit())
	for button in [resume_button, restart_button, settings_button, quit_button]:
		button.custom_minimum_size.x = 0.0
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func set_grid(value: int) -> void:
	if grid_label == null:
		return
	grid_label.text = "GRID %dx%d" % [value, value]
	_pop(grid_label)


func show_banner(text: String, color: Color = Palette.GOLD) -> void:
	if banner_label == null:
		return
	if combo_label != null and combo_label.visible:
		return
	banner_label.text = text
	banner_label.add_theme_color_override("font_color", color)
	banner_label.visible = true
	banner_label.modulate.a = 1.0
	banner_label.scale = Vector2.ONE
	banner_label.pivot_offset = banner_label.size * 0.5
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(1.15)
	_banner_tween.tween_property(banner_label, "modulate:a", 0.0, 0.45)
	_banner_tween.tween_callback(func(): banner_label.visible = false)


func show_quit_confirm(message: String = "Your score, lines, and field powerup use are saved. The current run will end.") -> void:
	if quit_dialog == null:
		return
	quit_dialog.open("Quit this run?", message, "Quit run", "Keep playing")


func hide_quit_confirm() -> void:
	if quit_dialog != null:
		quit_dialog.visible = false


func is_modal_open() -> bool:
	if settings != null and settings.visible:
		return true
	if quit_dialog != null and quit_dialog.visible:
		return true
	return false


func open_settings(data: Dictionary) -> void:
	if settings == null:
		return
	hide_quit_confirm()
	pause_overlay.visible = false
	game_over_overlay.visible = false
	pause_button.focus_mode = Control.FOCUS_NONE
	settings.open(data)


func set_settings(data: Dictionary) -> void:
	if settings != null:
		settings.set_data(data)


func set_fullscreen(value: bool) -> void:
	if settings != null:
		settings.set_fullscreen(value)


func set_undo_available(value: bool) -> void:
	if undo_button != null:
		undo_button.disabled = not value


func set_score(value: int) -> void:
	var next := str(value)
	if score_label.text == next:
		return
	score_label.text = next
	var font_size := clampi(56 - maxi(next.length() - 3, 0) * 5, 34, 56)
	score_label.add_theme_font_size_override("font_size", font_size)
	score_label.pivot_offset = score_label.size * 0.5
	score_label.scale = Vector2.ONE * 1.08
	var tween := create_tween()
	tween.tween_property(score_label, "scale", Vector2.ONE, 0.14)


func set_best(value: int) -> void:
	best_label.text = str(value)
	var font_size := 23 if best_label.text.length() <= 6 else 19
	best_label.add_theme_font_size_override("font_size", font_size)


func set_combo(value: int, non_clear: int = 0, grace: int = 2) -> void:
	if value >= 1:
		if banner_label != null and banner_label.visible:
			if _banner_tween != null and _banner_tween.is_valid():
				_banner_tween.kill()
			banner_label.visible = false
		combo_label.text = "COMBO x%d" % value
		combo_label.visible = true
		combo_pips.visible = true
		combo_pips.set_state(maxi(grace - non_clear, 0), maxi(grace, 1))
		_pop(combo_label)
	else:
		combo_label.visible = false
		combo_pips.visible = false


func show_gain(move: Dictionary) -> void:
	gain_label.position.y = _gain_y
	gain_label.modulate.a = 1.0
	gain_label.text = "+%d" % int(move["gained"])
	gain_label.visible = true
	if _gain_tween != null and _gain_tween.is_valid():
		_gain_tween.kill()
	_gain_tween = create_tween()
	_gain_tween.tween_property(gain_label, "modulate:a", 0.0, 0.7)
	_gain_tween.tween_callback(func(): gain_label.visible = false)


func set_hint(device: String) -> void:
	if hint_box == null:
		return
	pad_hint.visible = device == "pad"
	key_hint.visible = device == "keyboard"
	text_hint.visible = device != "pad" and device != "keyboard"
	text_hint.add_theme_color_override("font_color", Palette.TEXT_DIM)
	if device == "pad":
		_apply_pad_icons()
	elif device == "keyboard":
		_refresh_key_hint()
	else:
		text_hint.text = "Drag a piece. Tap it again to rotate."


func set_placement_hint(valid: bool, dragging: bool = true) -> void:
	if hint_box == null:
		return
	pad_hint.visible = false
	key_hint.visible = false
	text_hint.visible = true
	if not valid:
		text_hint.text = "No room here"
	elif dragging:
		text_hint.text = "Release to place"
	else:
		text_hint.text = "Tap board to place, tap shelf to cancel"
	text_hint.add_theme_color_override("font_color", Palette.PREVIEW_OK if valid else Palette.PREVIEW_BAD)


func show_game_over(stats: Dictionary) -> void:
	game_over_stats.text = "Score %d\nBest %d\nLines %d\nBest Combo x%d\nGrid %dx%d" % [
		int(stats["score"]), int(stats["best"]), int(stats["lines"]), int(stats["combo"]),
		int(stats.get("grid", 8)), int(stats.get("grid", 8)),
	]
	game_over_overlay.visible = true
	again_button.grab_focus()


func show_pause() -> void:
	pause_overlay.visible = true
	pause_button.focus_mode = Control.FOCUS_ALL
	resume_button.grab_focus()


func hide_panels() -> void:
	game_over_overlay.visible = false
	pause_overlay.visible = false
	pause_button.focus_mode = Control.FOCUS_ALL
	hide_quit_confirm()
	if settings != null and settings.visible:
		settings.close()
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null:
		get_viewport().gui_release_focus()


func _pop(label: Label) -> void:
	label.pivot_offset = label.size * 0.5
	label.scale = Vector2.ONE * 1.3
	var tween := create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, 0.18)
