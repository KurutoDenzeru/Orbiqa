class_name SettingsPanel
extends Control

signal closed
signal music_changed(value: float)
signal sfx_changed(value: float)
signal motion_changed(value: bool)
signal color_changed(value: bool)
signal fullscreen_changed(value: bool)
signal haptics_changed(value: bool)
signal touch_targets_changed(value: bool)
signal rotate_button_changed(value: bool)
signal left_handed_changed(value: bool)
signal anti_aliasing_changed(value: int)
signal sharpening_changed(value: int)
signal texture_filter_changed(value: int)
signal bindings_changed

var music_slider: HSlider
var sfx_slider: HSlider
var motion_check: CheckBox
var color_check: CheckBox
var haptics_check: CheckBox
var large_touch_check: CheckBox
var rotate_button_check: CheckBox
var left_handed_check: CheckBox
var fullscreen_check: CheckBox
var aa_option: OptionButton
var sharpen_option: OptionButton
var filter_option: OptionButton
var back_button: Button
var status_label: Label
var _tabs: TabContainer

var _data: Dictionary = {}
var _binding_buttons: Dictionary = {}
var _listening: StringName = &""
var _panel: PanelContainer
var _controls_preview: ControlsPreview
var _control_selector: HBoxContainer
var _controller_note: Label
var _controls_title: Label
var _stick_note: Label
var _control_legend: VBoxContainer
var _control_buttons := {}
var _control_kind := "keyboard"
var _font: Font
var _font_bold: Font


func _ready() -> void:
	Bindings.setup()
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_font_bold = _font
	visible = false
	set_process_input(false)
	_build()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	resized.connect(_layout_panel)
	_layout_panel()


func open(data: Dictionary) -> void:
	_data = data if not data.is_empty() else SaveData.load_game()
	_listening = &""
	if status_label != null:
		status_label.text = ""
	visible = true
	set_process_input(true)
	_refresh()
	_rebuild_control_options()
	if _tabs != null:
		_tabs.current_tab = 0
	if music_slider != null:
		music_slider.grab_focus()
	else:
		back_button.grab_focus()


func set_data(data: Dictionary) -> void:
	_data = data
	if visible:
		_refresh()


func set_fullscreen(value: bool) -> void:
	if fullscreen_check != null:
		fullscreen_check.set_pressed_no_signal(value)


func close() -> void:
	if not visible:
		return
	visible = false
	set_process_input(false)
	if _listening != &"":
		_update_binding_text(_listening)
	_listening = &""
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _listening == &"":
		if event.is_action_pressed("cycle_next"):
			_tabs.current_tab = (_tabs.current_tab + 1) % _tabs.get_tab_count()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("cycle_prev"):
			_tabs.current_tab = (_tabs.current_tab - 1 + _tabs.get_tab_count()) % _tabs.get_tab_count()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
			close()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		status_label.text = ""
		_cancel_listen()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo:
			_commit_binding(key)
	elif event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		if button.pressed:
			_commit_binding(button)
	elif event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if absf(motion.axis_value) >= 0.6:
			_commit_binding(motion)


func _cancel_listen() -> void:
	var action := _listening
	_listening = &""
	_update_binding_text(action)


func _reset_bindings() -> void:
	Bindings.apply_defaults()
	_data["bindings"] = Bindings.serialized()
	_listening = &""
	status_label.text = ""
	for action in _binding_buttons.keys():
		_update_binding_text(action)
	bindings_changed.emit()


func _commit_binding(event: InputEvent) -> void:
	var action := _listening
	if event is InputEventJoypadMotion and not Bindings.is_movement(action):
		status_label.text = "Use a button for this action"
		get_viewport().set_input_as_handled()
		return
	var conflict := Bindings.conflict(action, event)
	if conflict != &"":
		status_label.text = "In use by %s" % Bindings.label_for(conflict)
		_cancel_listen()
		get_viewport().set_input_as_handled()
		return
	Bindings.apply_event(action, event)
	_data["bindings"] = Bindings.serialized()
	_listening = &""
	status_label.text = ""
	_update_binding_text(action)
	bindings_changed.emit()
	get_viewport().set_input_as_handled()


func _start_listen(action: StringName, button: Button) -> void:
	if _listening != &"":
		_update_binding_text(_listening)
	_listening = action
	status_label.text = ""
	button.text = "Press a key, pad button, or stick"
	if _tabs != null:
		_tabs.current_tab = _tabs.get_tab_count() - 1
	button.grab_focus()
	set_process_input(true)


func _update_binding_text(action: StringName) -> void:
	if not _binding_buttons.has(action):
		return
	var button: Button = _binding_buttons[action]
	button.text = Bindings.describe(action)
	button.tooltip_text = button.text


func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(512, 520)
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)
	_panel = panel

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := _label("Settings", 32, Palette.TEXT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(460, 230)
	tabs.clip_tabs = false
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_tabs(tabs)
	box.add_child(tabs)
	_tabs = tabs

	var audio := _tab(tabs, "Audio")
	audio.add_child(_label("Music and effects mix", 18, Palette.TEXT_DIM, false))
	music_slider = _slider_row(audio, "Music", 0.8, func(value): _set_music(value))
	sfx_slider = _slider_row(audio, "SFX", 1.0, func(value): _set_sfx(value))
	var preview_row := HBoxContainer.new()
	preview_row.add_theme_constant_override("separation", 8)
	audio.add_child(preview_row)
	var preview_place := Button.new()
	preview_place.text = "Preview place"
	preview_place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_place.custom_minimum_size = Vector2(0, 34)
	if _font != null:
		preview_place.add_theme_font_override("font", _font)
	preview_place.add_theme_font_size_override("font_size", 17)
	preview_place.add_theme_stylebox_override("normal", _button_style(Color(0.18, 0.28, 0.58)))
	preview_place.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.38, 0.72)))
	preview_place.add_theme_stylebox_override("pressed", _button_style(Color(0.12, 0.20, 0.44)))
	preview_place.add_theme_color_override("font_color", Palette.TEXT)
	preview_place.pressed.connect(func(): _preview("place"))
	preview_row.add_child(preview_place)
	var preview_clear := Button.new()
	preview_clear.text = "Preview clear"
	preview_clear.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_clear.custom_minimum_size = Vector2(0, 34)
	if _font != null:
		preview_clear.add_theme_font_override("font", _font)
	preview_clear.add_theme_font_size_override("font_size", 17)
	preview_clear.add_theme_stylebox_override("normal", _button_style(Color(0.18, 0.28, 0.58)))
	preview_clear.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.38, 0.72)))
	preview_clear.add_theme_stylebox_override("pressed", _button_style(Color(0.12, 0.20, 0.44)))
	preview_clear.add_theme_color_override("font_color", Palette.TEXT)
	preview_clear.pressed.connect(func(): _preview("clear"))
	preview_row.add_child(preview_clear)
	audio.add_child(_label("The mix saves when you close Settings.", 18, Palette.TEXT_DIM, false))

	var display := _tab(tabs, "Display")
	if not OS.has_feature("mobile"):
		fullscreen_check = _check_row(display, "Fullscreen", func(value):
			_data["fullscreen"] = value
			fullscreen_changed.emit(value)
		)
	else:
		display.add_child(_label("The device controls display mode.", 18, Palette.TEXT_DIM, false))
	display.add_child(_label("Crisp edges and a subtle finish.", 18, Palette.TEXT_DIM, false))
	aa_option = _option_row(display, "Anti-aliasing", ["Off", "2x MSAA", "4x MSAA"], func(value):
		_data["anti_aliasing"] = value
		anti_aliasing_changed.emit(value)
	)
	sharpen_option = _option_row(display, "Sharpening", ["Off", "Subtle", "Crisp"], func(value):
		_data["sharpening"] = value
		sharpening_changed.emit(value)
	)
	filter_option = _option_row(display, "Textures", ["Smooth", "Crisp"], func(value):
		_data["texture_filter"] = value
		texture_filter_changed.emit(value)
	)
	var display_note := _label("Sharpening uses a light screen-space pass. Textures stay smooth by default.", 18, Palette.TEXT_DIM, false)
	display_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	display.add_child(display_note)

	var access := _tab(tabs, "Accessibility")
	motion_check = _check_row(access, "Reduced motion", func(value):
		_data["reduced_motion"] = value
		motion_changed.emit(value)
	)
	color_check = _check_row(access, "Colorblind palette", func(value):
		_data["colorblind"] = value
		color_changed.emit(value)
	)
	haptics_check = _check_row(access, "Haptics", func(value):
		_data["haptics"] = value
		haptics_changed.emit(value)
	)
	access.add_child(_label("Reduced motion softens shake and screen flashes.", 18, Palette.TEXT_DIM, false))

	if OS.has_feature("mobile"):
		var touch := _tab(tabs, "Touch")
		large_touch_check = _check_row(touch, "Large touch buttons", func(value):
			_data["large_touch_targets"] = value
			touch_targets_changed.emit(value)
		)
		rotate_button_check = _check_row(touch, "Show rotate button", func(value):
			_data["show_rotate_button"] = value
			rotate_button_changed.emit(value)
		)
		left_handed_check = _check_row(touch, "Left-handed dock", func(value):
			_data["left_handed"] = value
			left_handed_changed.emit(value)
		)
		touch.add_child(_label("Undo and Rotate stay in the bottom dock near your thumbs.", 18, Palette.TEXT_DIM, false))

	var controls := _tab(tabs, "Controls")
	_controls_title = _label("Controller and keyboard map", 20, Palette.TEXT, true)
	controls.add_child(_controls_title)
	_control_selector = HBoxContainer.new()
	_control_selector.add_theme_constant_override("separation", 6)
	controls.add_child(_control_selector)
	_controller_note = _label("Connect a controller to view its map.", 17, Palette.TEXT_DIM, false)
	controls.add_child(_controller_note)
	_controls_preview = ControlsPreview.new()
	_controls_preview.custom_minimum_size = Vector2(0, 168)
	_controls_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(_controls_preview)
	_control_legend = VBoxContainer.new()
	_control_legend.add_theme_constant_override("separation", 3)
	controls.add_child(_control_legend)
	_stick_note = _label("Sticks bind to movement only.", 18, Palette.TEXT_DIM, false)
	controls.add_child(_stick_note)
	controls.add_child(_section("Rebind controls"))
	for def in Bindings.ACTIONS:
		if OS.has_feature("mobile") and String(def["id"]) == "fullscreen":
			continue
		var action := StringName(def["id"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		controls.add_child(row)
		var name_label := _label(String(def["label"]), 18, Palette.TEXT_DIM, false)
		name_label.custom_minimum_size = Vector2(108, 0)
		row.add_child(name_label)
		var bind_button := Button.new()
		bind_button.custom_minimum_size = Vector2(0, 34)
		bind_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bind_button.clip_text = false
		bind_button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		if _font != null:
			bind_button.add_theme_font_override("font", _font)
		bind_button.add_theme_font_size_override("font_size", 16)
		bind_button.add_theme_stylebox_override("normal", _button_style(Color(0.25, 0.38, 0.72)))
		bind_button.add_theme_stylebox_override("hover", _button_style(Color(0.30, 0.45, 0.82)))
		bind_button.add_theme_stylebox_override("pressed", _button_style(Color(0.18, 0.28, 0.58)))
		bind_button.add_theme_color_override("font_color", Palette.TEXT)
		bind_button.text = Bindings.describe(action)
		bind_button.tooltip_text = bind_button.text
		bind_button.pressed.connect(_ui_click)
		bind_button.pressed.connect(_start_listen.bind(action, bind_button))
		row.add_child(bind_button)
		_binding_buttons[action] = bind_button

	var reset := Button.new()
	reset.text = "Reset Controls"
	reset.custom_minimum_size = Vector2(0, 36)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _font != null:
		reset.add_theme_font_override("font", _font)
	reset.add_theme_font_size_override("font_size", 20)
	reset.add_theme_stylebox_override("normal", _button_style(Color(0.20, 0.24, 0.36)))
	reset.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.30, 0.44)))
	reset.add_theme_stylebox_override("pressed", _button_style(Color(0.16, 0.19, 0.30)))
	reset.add_theme_color_override("font_color", Palette.TEXT_DIM)
	reset.pressed.connect(_ui_click)
	reset.pressed.connect(_reset_bindings)
	controls.add_child(reset)
	_rebuild_control_options()

	tabs.tab_changed.connect(func(_index): _ui_click())

	status_label = _label("", 18, Palette.PREVIEW_BAD, false)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.custom_minimum_size = Vector2(0, 20)
	box.add_child(status_label)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	box.add_child(spacer)

	back_button = Button.new()
	back_button.text = "Back"
	back_button.custom_minimum_size = Vector2(220, 48)
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if _font_bold != null:
		back_button.add_theme_font_override("font", _font_bold)
	back_button.add_theme_font_size_override("font_size", 22)
	back_button.add_theme_stylebox_override("normal", _button_style(Color(0.25, 0.38, 0.72)))
	back_button.add_theme_stylebox_override("hover", _button_style(Color(0.30, 0.45, 0.82)))
	back_button.add_theme_stylebox_override("pressed", _button_style(Color(0.18, 0.28, 0.58)))
	back_button.add_theme_color_override("font_color", Palette.TEXT)
	back_button.pressed.connect(_ui_click)
	back_button.pressed.connect(close)
	box.add_child(back_button)


func _tab(parent: TabContainer, title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)
	return content


func _style_tabs(tabs: TabContainer) -> void:
	tabs.add_theme_stylebox_override("panel", _tab_panel_style())
	tabs.add_theme_stylebox_override("tab_selected", _tab_style(Color(0.20, 0.33, 0.66, 0.96), Color(0.60, 0.82, 1.0, 0.70)))
	tabs.add_theme_stylebox_override("tab_unselected", _tab_style(Color(0.06, 0.10, 0.23, 0.88), Color(0.35, 0.50, 0.90, 0.20)))
	tabs.add_theme_stylebox_override("tab_hovered", _tab_style(Color(0.13, 0.22, 0.44, 0.94), Color(0.50, 0.75, 1.0, 0.50)))
	tabs.add_theme_color_override("font_selected_color", Palette.TEXT)
	tabs.add_theme_color_override("font_unselected_color", Palette.TEXT_DIM)
	tabs.add_theme_color_override("font_hovered_color", Palette.TEXT)
	tabs.add_theme_font_size_override("font_size", 17)
	if _font_bold != null:
		tabs.add_theme_font_override("font", _font_bold)


func _tab_style(bg: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(9)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = border
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 11.0 if OS.has_feature("mobile") else 7.0
	style.content_margin_bottom = 11.0 if OS.has_feature("mobile") else 7.0
	return style


func _tab_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.06, 0.15, 1.0)
	style.set_corner_radius_all(12)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.35, 0.50, 0.90, 0.18)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style


func _ui_click() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.play("button")


func _preview(sound_name: String) -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.play(sound_name)


func _set_music(value: float) -> void:
	_data["music_volume"] = value
	music_changed.emit(value)


func _set_sfx(value: float) -> void:
	_data["sfx_volume"] = value
	sfx_changed.emit(value)


func _refresh() -> void:
	if music_slider == null:
		return
	music_slider.set_value_no_signal(float(_data.get("music_volume", 0.8)))
	sfx_slider.set_value_no_signal(float(_data.get("sfx_volume", 1.0)))
	motion_check.set_pressed_no_signal(bool(_data.get("reduced_motion", false)))
	color_check.set_pressed_no_signal(bool(_data.get("colorblind", false)))
	haptics_check.set_pressed_no_signal(bool(_data.get("haptics", true)))
	if large_touch_check != null:
		large_touch_check.set_pressed_no_signal(bool(_data.get("large_touch_targets", true)))
	if rotate_button_check != null:
		rotate_button_check.set_pressed_no_signal(bool(_data.get("show_rotate_button", true)))
	if left_handed_check != null:
		left_handed_check.set_pressed_no_signal(bool(_data.get("left_handed", false)))
	if aa_option != null:
		aa_option.select(clampi(int(_data.get("anti_aliasing", 1)), 0, 2))
	if sharpen_option != null:
		sharpen_option.select(clampi(int(_data.get("sharpening", 1)), 0, 2))
	if filter_option != null:
		filter_option.select(clampi(int(_data.get("texture_filter", 0)), 0, 1))
	if fullscreen_check != null:
		fullscreen_check.set_pressed_no_signal(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	for action in _binding_buttons.keys():
		_update_binding_text(action)


func _slider_row(parent: VBoxContainer, text: String, value: float, on_change: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var label := _label(text, 19, Palette.TEXT, false)
	label.custom_minimum_size = Vector2(80, 0)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(0, 32)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	return slider


func _option_row(parent: VBoxContainer, text: String, items: Array, on_change: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var label := _label(text, 19, Palette.TEXT_DIM, false)
	label.custom_minimum_size = Vector2(132, 0)
	row.add_child(label)
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(0, 34)
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _font != null:
		option.add_theme_font_override("font", _font)
	option.add_theme_font_size_override("font_size", 19)
	option.add_theme_stylebox_override("normal", _button_style(Color(0.18, 0.28, 0.58)))
	option.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.38, 0.72)))
	option.add_theme_stylebox_override("pressed", _button_style(Color(0.12, 0.20, 0.44)))
	option.add_theme_color_override("font_color", Palette.TEXT)
	for item in items:
		option.add_item(String(item))
	option.item_selected.connect(func(index):
		_ui_click()
		on_change.call(index)
	)
	row.add_child(option)
	return option


func _check_row(parent: VBoxContainer, text: String, on_change: Callable) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	if _font != null:
		check.add_theme_font_override("font", _font)
	check.add_theme_font_size_override("font_size", 19)
	check.toggled.connect(on_change)
	check.toggled.connect(func(_value): _ui_click())
	parent.add_child(check)
	return check


func _section(text: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var label := _label(text, 18, Palette.GOLD, true)
	box.add_child(label)
	var line := HSeparator.new()
	box.add_child(line)
	return box


func _rebuild_control_options() -> void:
	if _control_selector == null:
		return
	for child in _control_selector.get_children():
		_control_selector.remove_child(child)
		child.queue_free()
	_control_buttons.clear()
	var kinds: Array[String] = []
	for device in Input.get_connected_joypads():
		var kind := Bindings.pad_type_for_device(device)
		if not kinds.has(kind):
			kinds.append(kind)
	kinds.append("keyboard")
	for kind in kinds:
		_add_control_button(kind)
	var has_pad := Bindings.has_pad()
	_control_selector.visible = has_pad
	if _controller_note != null:
		_controller_note.visible = not has_pad
	if _controls_title != null:
		_controls_title.text = "Controller and keyboard map" if has_pad else "Keyboard map"
	if _stick_note != null:
		_stick_note.visible = has_pad
	_set_control_kind(Bindings.active_pad_type() if has_pad else "keyboard")


func _add_control_button(kind: String) -> void:
	var labels := {
		"xbox": "Xbox",
		"playstation": "PlayStation",
		"nintendo": "Switch",
		"keyboard": "Keyboard",
	}
	var button := Button.new()
	button.text = String(labels.get(kind, kind))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 34)
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	if _font != null:
		button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Palette.TEXT)
	button.pressed.connect(_ui_click)
	button.pressed.connect(_set_control_kind.bind(kind))
	_control_selector.add_child(button)
	_control_buttons[kind] = button


func _set_control_kind(kind: String) -> void:
	if not _control_buttons.has(kind):
		return
	_control_kind = kind
	if _controls_preview != null:
		_controls_preview.set_kind(kind)
	for key in _control_buttons.keys():
		var button: Button = _control_buttons[key]
		var active: bool = String(key) == kind
		button.add_theme_stylebox_override("normal", _button_style(Color(0.24, 0.40, 0.78) if active else Color(0.10, 0.15, 0.30)))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.30, 0.48, 0.90) if active else Color(0.16, 0.24, 0.44)))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.18, 0.30, 0.62)))
		button.add_theme_color_override("font_color", Color.WHITE if active else Palette.TEXT_DIM)
	_refresh_control_legend()


func _refresh_control_legend() -> void:
	if _control_legend == null:
		return
	for child in _control_legend.get_children():
		_control_legend.remove_child(child)
		child.queue_free()
	var rows: Array = []
	if _control_kind == "keyboard":
		rows = [
			["Move", "WASD / Arrow keys"],
			["Place", "Space / Enter"],
			["Cancel", "Esc / Backspace"],
			["Rotate", "T"],
			["Field powerup", "F"],
			["Cycle piece", "Q / E"],
			["Pause", "P"],
			["Undo", "Z"],
		]
	else:
		var labels := _controller_labels(_control_kind)
		rows = [
			["Move", "D-pad / Left stick"],
			["Place", labels[0]],
			["Cancel", labels[1]],
			["Rotate", labels[2]],
			["Field powerup", labels[3]],
			["Cycle piece", "LB / RB" if _control_kind == "xbox" else ("L1 / R1" if _control_kind == "playstation" else "L / R")],
			["Pause", "Start / Options / +"],
			["Undo", "Back / Share / -"],
		]
	for row in rows:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		_control_legend.add_child(line)
		var action := _label(String(row[0]), 17, Palette.TEXT, false)
		action.autowrap_mode = TextServer.AUTOWRAP_OFF
		action.custom_minimum_size = Vector2(120, 0)
		line.add_child(action)
		var value := _label(String(row[1]), 17, Palette.TEXT_DIM, false)
		value.autowrap_mode = TextServer.AUTOWRAP_OFF
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(value)


func _controller_labels(kind: String) -> Array[String]:
	match kind:
		"playstation":
			return ["Cross", "Circle", "Square", "Triangle"]
		"nintendo":
			return ["B", "A", "Y", "X"]
		_:
			return ["A", "B", "X", "Y"]


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	if _control_selector == null:
		return
	_rebuild_control_options()


func _layout_panel() -> void:
	if _panel == null or _tabs == null:
		return
	var mobile := OS.has_feature("mobile")
	var panel_width: float
	var panel_height: float
	if mobile:
		panel_width = maxf(size.x - 16.0, 320.0)
		panel_height = maxf(size.y - 16.0, 480.0)
	elif size.x > size.y:
		panel_width = clampf(size.x * 0.66, 760.0, 1040.0)
		panel_height = clampf(size.y * 0.88, 520.0, 760.0)
	else:
		panel_width = clampf(size.x - 24.0, 320.0, 560.0)
		panel_height = clampf(size.y - 24.0, 520.0, 800.0)
	_panel.custom_minimum_size = Vector2(panel_width, panel_height)
	_tabs.custom_minimum_size = Vector2(maxf(panel_width - 52.0, 236.0), maxf(panel_height - 230.0, 230.0) if mobile else 230.0)
	var compact := panel_width < 430.0
	_tabs.add_theme_font_size_override("font_size", 15 if compact else (18 if mobile else 17))
	var titles: Array[String]
	if compact:
		titles = ["Audio", "Display", "Access", "Touch", "Ctrl"] if mobile else ["Audio", "Display", "Access", "Bind"]
	else:
		titles = ["Audio", "Display", "Accessibility", "Controls"]
	if not compact and mobile:
		titles = ["Audio", "Display", "Accessibility", "Touch", "Controls"]
	for i in mini(_tabs.get_tab_count(), titles.size()):
		_tabs.set_tab_title(i, titles[i])
	if mobile:
		_apply_mobile_targets()


func _apply_mobile_targets() -> void:
	for button in _binding_buttons.values():
		button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, 46.0)
	for check in [motion_check, color_check, haptics_check, large_touch_check, rotate_button_check, left_handed_check, fullscreen_check]:
		if check != null:
			check.custom_minimum_size.y = maxf(check.custom_minimum_size.y, 44.0)
	for option in [aa_option, sharpen_option, filter_option]:
		if option != null:
			option.custom_minimum_size.y = maxf(option.custom_minimum_size.y, 44.0)
	if music_slider != null:
		music_slider.custom_minimum_size.y = maxf(music_slider.custom_minimum_size.y, 44.0)
	if sfx_slider != null:
		sfx_slider.custom_minimum_size.y = maxf(sfx_slider.custom_minimum_size.y, 44.0)
	if back_button != null:
		back_button.custom_minimum_size.y = maxf(back_button.custom_minimum_size.y, 56.0)


func _label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	var font := _font_bold if bold else _font
	if font != null:
		label.add_theme_font_override("font", font)
	return label


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Palette.PANEL_BG
	style.set_corner_radius_all(18)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(1.0, 1.0, 1.0, 0.10)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.26)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	return style


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

