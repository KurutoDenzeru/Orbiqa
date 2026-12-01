extends SceneTree

## Headless test for the settings panel capture flow and its close action.

var frames := 0
var stage := 0
var panel: SettingsPanel
var closed := false
var failures: Array[String] = []


func _init() -> void:
	process_frame.connect(_on_frame)


func _on_frame() -> void:
	frames += 1
	if frames > 120:
		printerr("FAIL settings panel test timed out at stage %d" % stage)
		quit(1)
		return
	match stage:
		0:
			if frames == 2:
				Bindings.setup()
				Bindings.apply_defaults()
				panel = SettingsPanel.new()
				root.add_child(panel)
				panel.closed.connect(func(): closed = true)
				panel.open({"music_volume": 0.5, "sfx_volume": 0.7})
				stage = 1
		1:
			if frames == 4:
				_expect(panel.visible, "panel opens")
				_expect(panel.music_slider.has_focus(), "panel focuses the first setting")
				var titles: Array[String] = []
				for index in panel._tabs.get_tab_count():
					titles.append(panel._tabs.get_tab_title(index))
				_expect(panel._tabs.get_tab_count() == 4, "settings use four tabs")
				_expect(titles == ["Audio", "Display", "Accessibility", "Controls"], "tabs keep the planned order")
				if Bindings.has_pad():
					_expect(panel._control_selector.visible, "controller selector shows with a pad")
					_expect(panel._controls_preview.kind == Bindings.active_pad_type(), "connected pad preview is selected")
				else:
					_expect(not panel._control_selector.visible, "controller selector stays hidden without a pad")
					_expect(panel._controls_preview.kind == "keyboard", "keyboard preview shows without a pad")
				_expect(panel.aa_option != null and panel.sharpen_option != null and panel.filter_option != null, "graphics controls exist")
				if panel.fullscreen_check != null:
					panel.fullscreen_check.button_pressed = true
					_expect(bool(panel._data.get("fullscreen")), "fullscreen setting updates")
				panel._tabs.current_tab = 3
				_expect(panel._tabs.current_tab == 3, "tabs switch")
				panel._tabs.current_tab = 0
				panel.haptics_check.button_pressed = false
				panel._start_listen(&"place", panel._binding_buttons[&"place"])
				_key(KEY_K)
				stage = 2
		2:
			if frames == 6:
				_expect(not bool(panel._data.get("haptics", true)), "haptics setting updates")
				_expect(Bindings.describe(&"place").contains("K"), "keyboard rebind applies")
				panel._start_listen(&"place", panel._binding_buttons[&"place"])
				_key(KEY_RIGHT)
				stage = 3
		3:
			if frames == 8:
				_expect(Bindings.describe(&"place").contains("K"), "conflicting key is refused")
				_expect(panel.status_label.text.contains("Move Right"), "conflict names the other action")
				panel._start_listen(&"place", panel._binding_buttons[&"place"])
				_stick(JOY_AXIS_LEFT_X, 1.0)
				stage = 4
		4:
			if frames == 10:
				_expect(Bindings.describe(&"place").contains("K"), "stick is refused for a command")
				_expect(panel.status_label.text.contains("Use a button"), "stick refusal explains the limit")
				panel._start_listen(&"move_up", panel._binding_buttons[&"move_up"])
				_stick(JOY_AXIS_LEFT_Y, -1.0)
				stage = 5
		5:
			if frames == 12:
				var saved := Bindings.serialized()
				var axes: Array = saved["move_up"]["axes"]
				var axis_ok: bool = axes.size() == 1 and int(axes[0][0]) == JOY_AXIS_LEFT_Y and is_equal_approx(float(axes[0][1]), -1.0)
				_expect(axis_ok, "stick rebind applies to movement")
				panel._reset_bindings()
				_expect(Bindings.describe(&"place").contains("Space"), "reset restores defaults")
				_key(KEY_ESCAPE)
				stage = 6
		6:
			if frames == 14:
				_expect(not panel.visible, "cancel closes the panel")
				_expect(closed, "close signal fires")
				Bindings.apply_defaults()
				panel.queue_free()
				if failures.is_empty():
					print("SETTINGS PANEL PASSED")
					quit()
				else:
					quit(1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		printerr("FAIL: " + label)
		failures.append(label)


func _key(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code as Key
	event.physical_keycode = code as Key
	event.pressed = true
	Input.parse_input_event(event)


func _stick(axis: int, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis as JoyAxis
	event.axis_value = value
	Input.parse_input_event(event)
