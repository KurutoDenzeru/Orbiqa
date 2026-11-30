class_name Bindings
extends RefCounted

## Action map with keyboard, gamepad button, and stick defaults.
## The settings panel rewrites these actions at runtime.

const ACTIONS := [
	{"id": "move_left", "label": "Move Left", "keys": [KEY_LEFT, KEY_A], "buttons": [JOY_BUTTON_DPAD_LEFT], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
	{"id": "move_right", "label": "Move Right", "keys": [KEY_RIGHT, KEY_D], "buttons": [JOY_BUTTON_DPAD_RIGHT], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
	{"id": "move_up", "label": "Move Up", "keys": [KEY_UP, KEY_W], "buttons": [JOY_BUTTON_DPAD_UP], "axes": [[JOY_AXIS_LEFT_Y, -1.0]]},
	{"id": "move_down", "label": "Move Down", "keys": [KEY_DOWN, KEY_S], "buttons": [JOY_BUTTON_DPAD_DOWN], "axes": [[JOY_AXIS_LEFT_Y, 1.0]]},
	{"id": "place", "label": "Place", "keys": [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER], "buttons": [JOY_BUTTON_A], "axes": []},
	{"id": "cancel", "label": "Cancel", "keys": [KEY_ESCAPE, KEY_BACKSPACE], "buttons": [JOY_BUTTON_B], "axes": []},
	{"id": "cycle_next", "label": "Next Piece", "keys": [KEY_E], "buttons": [JOY_BUTTON_RIGHT_SHOULDER], "axes": []},
	{"id": "cycle_prev", "label": "Previous Piece", "keys": [KEY_Q], "buttons": [JOY_BUTTON_LEFT_SHOULDER], "axes": []},
	{"id": "pause", "label": "Pause", "keys": [KEY_P], "buttons": [JOY_BUTTON_START], "axes": []},
	{"id": "fullscreen", "label": "Fullscreen", "keys": [KEY_F11], "buttons": [], "axes": []},
	{"id": "restart", "label": "Restart", "keys": [KEY_R], "buttons": [], "axes": []},
	{"id": "slot_1", "label": "Slot 1", "keys": [KEY_1], "buttons": [], "axes": []},
	{"id": "slot_2", "label": "Slot 2", "keys": [KEY_2], "buttons": [], "axes": []},
	{"id": "slot_3", "label": "Slot 3", "keys": [KEY_3], "buttons": [], "axes": []},
	{"id": "rotate", "label": "Rotate Piece", "keys": [KEY_T], "buttons": [JOY_BUTTON_X], "axes": []},
	{"id": "undo", "label": "Undo", "keys": [KEY_Z], "buttons": [JOY_BUTTON_BACK], "axes": []},
	{"id": "field_use", "label": "Field Powerup", "keys": [KEY_F], "buttons": [JOY_BUTTON_Y, JOY_BUTTON_RIGHT_STICK], "axes": []},
]

static var _ready := false


static func setup() -> void:
	if _ready:
		return
	_ready = true
	for def in ACTIONS:
		var action := StringName(def["id"])
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.35)
		else:
			InputMap.action_set_deadzone(action, 0.35)
		InputMap.action_erase_events(action)
		_add_defaults(action, def)
	_setup_ui_actions()
	load_from(SaveData.load_game())


static func _setup_ui_actions() -> void:
	for action in [&"ui_accept", &"ui_cancel", &"ui_up", &"ui_down", &"ui_left", &"ui_right"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_add_ui_button(&"ui_accept", JOY_BUTTON_A)
	_add_ui_button(&"ui_cancel", JOY_BUTTON_B)
	_add_ui_button(&"ui_up", JOY_BUTTON_DPAD_UP)
	_add_ui_button(&"ui_down", JOY_BUTTON_DPAD_DOWN)
	_add_ui_button(&"ui_left", JOY_BUTTON_DPAD_LEFT)
	_add_ui_button(&"ui_right", JOY_BUTTON_DPAD_RIGHT)
	_add_ui_axis(&"ui_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_ui_axis(&"ui_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_ui_axis(&"ui_left", JOY_AXIS_LEFT_X, -1.0)
	_add_ui_axis(&"ui_right", JOY_AXIS_LEFT_X, 1.0)


static func _add_ui_button(action: StringName, button: int) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and event.button_index == button:
			return
	var added := InputEventJoypadButton.new()
	added.button_index = button as JoyButton
	InputMap.action_add_event(action, added)


static func _add_ui_axis(action: StringName, axis: int, value: float) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadMotion:
			var motion := event as InputEventJoypadMotion
			if motion.axis == axis and (motion.axis_value < 0.0) == (value < 0.0):
				return
	var added := InputEventJoypadMotion.new()
	added.axis = axis as JoyAxis
	added.axis_value = value
	InputMap.action_add_event(action, added)


static func has_pad() -> bool:
	return not Input.get_connected_joypads().is_empty()


static func load_from(data: Dictionary) -> void:
	var saved = data.get("bindings", {})
	if saved is not Dictionary:
		return
	for action in saved.keys():
		var name := StringName(action)
		if InputMap.has_action(name):
			_apply_serialized(name, saved[action])


static func apply_defaults() -> void:
	for def in ACTIONS:
		var action := StringName(def["id"])
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.35)
		InputMap.action_erase_events(action)
		_add_defaults(action, def)


static func serialized() -> Dictionary:
	var out := {}
	for def in ACTIONS:
		var action := StringName(def["id"])
		if not InputMap.has_action(action):
			continue
		var keys: Array[int] = []
		var buttons: Array[int] = []
		var axes: Array = []
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				keys.append(_key_code(event as InputEventKey))
			elif event is InputEventJoypadButton:
				buttons.append(event.button_index)
			elif event is InputEventJoypadMotion:
				axes.append([event.axis, event.axis_value])
		if keys.is_empty() and buttons.is_empty() and axes.is_empty():
			continue
		out[String(action)] = {"keys": keys, "buttons": buttons, "axes": axes}
	return out


static func apply_event(action: StringName, event: InputEvent) -> void:
	if not InputMap.has_action(action):
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		var code := _key_code(key)
		if code == 0:
			return
		for old in InputMap.action_get_events(action):
			if old is InputEventKey:
				InputMap.action_erase_event(action, old)
		var clean := InputEventKey.new()
		clean.physical_keycode = code as Key
		InputMap.action_add_event(action, clean)
	elif event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		for old in InputMap.action_get_events(action):
			if old is InputEventJoypadButton:
				InputMap.action_erase_event(action, old)
		var clean := InputEventJoypadButton.new()
		clean.button_index = button.button_index
		InputMap.action_add_event(action, clean)
	elif event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if absf(motion.axis_value) < 0.6:
			return
		for old in InputMap.action_get_events(action):
			if old is InputEventJoypadMotion:
				InputMap.action_erase_event(action, old)
		var clean := InputEventJoypadMotion.new()
		clean.axis = motion.axis
		clean.axis_value = 1.0 if motion.axis_value > 0.0 else -1.0
		InputMap.action_add_event(action, clean)


static func describe(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "Unbound"
	var parts: Array[String] = []
	var pad := active_pad_type()
	for event in InputMap.action_get_events(action):
		var label := ""
		if event is InputEventKey:
			label = OS.get_keycode_string(_key_code(event as InputEventKey))
		elif event is InputEventJoypadButton:
			label = _button_name(event.button_index, pad)
		elif event is InputEventJoypadMotion:
			label = _axis_name(event.axis, event.axis_value)
		if label != "" and not parts.has(label):
			parts.append(label)
	return " / ".join(parts) if not parts.is_empty() else "Unbound"


static func first_key_label(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "?"
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(_key_code(event as InputEventKey))
	return "?"


static func first_key_code(action: StringName) -> int:
	if not InputMap.has_action(action):
		return 0
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return _key_code(event as InputEventKey)
	return 0


static func label_for(action: StringName) -> String:
	for def in ACTIONS:
		if StringName(def["id"]) == action:
			return String(def["label"])
	return String(action)


static func is_movement(action: StringName) -> bool:
	return action == &"move_left" or action == &"move_right" or action == &"move_up" or action == &"move_down"


static func conflict(action: StringName, event: InputEvent) -> StringName:
	for def in ACTIONS:
		var other := StringName(def["id"])
		if other == action or not InputMap.has_action(other):
			continue
		for existing in InputMap.action_get_events(other):
			if _same_event(event, existing):
				return other
	return &""


static func _same_event(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		var ka := _key_code(a as InputEventKey)
		return ka != 0 and ka == _key_code(b as InputEventKey)
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	if a is InputEventJoypadMotion and b is InputEventJoypadMotion:
		var ma := a as InputEventJoypadMotion
		var mb := b as InputEventJoypadMotion
		return ma.axis == mb.axis and (ma.axis_value < 0.0) == (mb.axis_value < 0.0)
	return false


static func _key_code(event: InputEventKey) -> int:
	return event.physical_keycode if event.physical_keycode != 0 else event.keycode


static func _add_defaults(action: StringName, def: Dictionary) -> void:
	for code in def["keys"]:
		var key := InputEventKey.new()
		key.physical_keycode = int(code) as Key
		InputMap.action_add_event(action, key)
	for button in def["buttons"]:
		var pad := InputEventJoypadButton.new()
		pad.button_index = int(button) as JoyButton
		InputMap.action_add_event(action, pad)
	for axis in def["axes"]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = int(axis[0]) as JoyAxis
		motion.axis_value = float(axis[1])
		InputMap.action_add_event(action, motion)


static func _apply_serialized(action: StringName, data: Dictionary) -> void:
	if not data is Dictionary:
		return
	InputMap.action_erase_events(action)
	var keys = data.get("keys", [])
	if keys is Array:
		for code in keys:
			var key := InputEventKey.new()
			key.physical_keycode = int(code) as Key
			InputMap.action_add_event(action, key)
	var buttons = data.get("buttons", [])
	if buttons is Array:
		for button in buttons:
			var pad := InputEventJoypadButton.new()
			pad.button_index = int(button) as JoyButton
			InputMap.action_add_event(action, pad)
	var axes = data.get("axes", [])
	if axes is Array:
		for axis in axes:
			if axis is not Array or axis.size() < 2:
				continue
			var motion := InputEventJoypadMotion.new()
			motion.axis = int(axis[0]) as JoyAxis
			motion.axis_value = float(axis[1])
			InputMap.action_add_event(action, motion)


static func pad_type_for_device(index: int) -> String:
	var pad_name := Input.get_joy_name(index).to_lower()
	if pad_name.contains("xbox") or pad_name.contains("xinput") or pad_name.contains("microsoft") or pad_name.contains("045e"):
		return "xbox"
	if pad_name.contains("playstation") or pad_name.contains("dualsense") or pad_name.contains("dualshock") or pad_name.contains("ps4") or pad_name.contains("ps5") or pad_name.contains("sony") or pad_name.contains("wireless controller") or pad_name.contains("054c"):
		return "playstation"
	if pad_name.contains("nintendo") or pad_name.contains("switch") or pad_name.contains("joy-con") or pad_name.contains("pro controller") or pad_name.contains("057e"):
		return "nintendo"
	return "xbox"


static func active_pad_type() -> String:
	for device in Input.get_connected_joypads():
		var pad := pad_type_for_device(device)
		if pad != "xbox" or Input.get_joy_name(device).to_lower().contains("xbox") or Input.get_joy_name(device).to_lower().contains("xinput") or Input.get_joy_name(device).to_lower().contains("microsoft"):
			return pad
	return "xbox"


static func _button_name(index: int, pad := "xbox") -> String:
	if index >= JOY_BUTTON_A and index <= JOY_BUTTON_Y:
		match pad:
			"playstation":
				match index:
					JOY_BUTTON_A:
						return "Pad Cross"
					JOY_BUTTON_B:
						return "Pad Circle"
					JOY_BUTTON_X:
						return "Pad Square"
					JOY_BUTTON_Y:
						return "Pad Triangle"
			"nintendo":
				match index:
					JOY_BUTTON_A:
						return "Pad B"
					JOY_BUTTON_B:
						return "Pad A"
					JOY_BUTTON_X:
						return "Pad Y"
					JOY_BUTTON_Y:
						return "Pad X"
	match index:
		JOY_BUTTON_A:
			return "Pad A"
		JOY_BUTTON_B:
			return "Pad B"
		JOY_BUTTON_X:
			return "Pad X"
		JOY_BUTTON_Y:
			return "Pad Y"
		JOY_BUTTON_LEFT_SHOULDER:
			return "Pad LB"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "Pad RB"
		JOY_BUTTON_DPAD_UP:
			return "D-pad Up"
		JOY_BUTTON_DPAD_DOWN:
			return "D-pad Down"
		JOY_BUTTON_DPAD_LEFT:
			return "D-pad Left"
		JOY_BUTTON_DPAD_RIGHT:
			return "D-pad Right"
		JOY_BUTTON_START:
			return "Pad Start"
	return "Pad %d" % index


static func _axis_name(axis: int, value: float) -> String:
	if axis == JOY_AXIS_LEFT_X:
		return "Stick Left" if value < 0.0 else "Stick Right"
	if axis == JOY_AXIS_LEFT_Y:
		return "Stick Up" if value < 0.0 else "Stick Down"
	return "Stick %d" % axis
