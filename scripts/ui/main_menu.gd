extends Control

## Animated title screen with a brand mark, score badge, and styled actions.

var _font: Font
var _font_bold: Font
var _data: Dictionary = {}
var settings: SettingsPanel
var statistics: StatisticsPanel
var leaderboard: LeaderboardPanel
var _menu_box: VBoxContainer
var _play_button: Button
var _footer: Label
var _quit_hint: Label
var _quit_hint_tween: Tween
var _backdrop: Backdrop
var _logo: LogoMark
var _button_tweens: Dictionary = {}
var _buttons: Array[Button] = []
var _reduced_motion := false


func _ready() -> void:
	Bindings.setup()
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_font_bold = _font
	_data = SaveData.load_game()
	_reduced_motion = bool(_data.get("reduced_motion", false))
	if not OS.has_feature("mobile") and not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		_apply_fullscreen(bool(_data.get("fullscreen", false)), false)

	_backdrop = Backdrop.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.focus = Vector2(0.5, 0.38)
	_backdrop.motion = not _reduced_motion
	add_child(_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	_menu_box = box

	_logo = LogoMark.new()
	_logo.motion = not _reduced_motion
	box.add_child(_logo)

	var wordmark := _label("ORBIQA", 26, Color(0.78, 0.87, 1.0), true)
	wordmark.add_theme_constant_override("outline_size", 0)
	box.add_child(wordmark)

	var title := _label("BLAST", 72, Palette.GOLD, true)
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.30))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 3)
	title.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.15, 0.9))
	title.add_theme_constant_override("outline_size", 6)
	box.add_child(title)

	var subtitle := _label("B L O C K   P U Z Z L E", 18, Color(0.60, 0.72, 1.0, 0.85), true)
	box.add_child(subtitle)

	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", _badge_style())
	box.add_child(badge)
	var badge_row := HBoxContainer.new()
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.add_theme_constant_override("separation", 8)
	badge.add_child(badge_row)
	var crown := CrownIcon.new()
	crown.custom_minimum_size = Vector2(22.0, 22.0)
	crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_child(crown)
	badge_row.add_child(_label("BEST", 14, Color(0.78, 0.84, 1.0, 0.75), true))
	badge_row.add_child(_label("%d" % int(_data.get("best_score", 0)), 20, Palette.GOLD, true))

	var play := _create_button("PLAY", Vector2(280.0, 64.0), true, GameTextures.play_texture())
	play.pressed.connect(_on_play)
	box.add_child(play)
	_play_button = play

	var tutorial_button := _create_button("HOW TO PLAY", Vector2(280.0, 48.0), false)
	tutorial_button.pressed.connect(_on_how_to_play)
	box.add_child(tutorial_button)

	var stats_button := _create_button("STATISTICS", Vector2(280.0, 48.0), false)
	stats_button.pressed.connect(_open_statistics)
	box.add_child(stats_button)

	var leaderboard_button := _create_button("LEADERBOARD", Vector2(280.0, 48.0), false)
	leaderboard_button.pressed.connect(_open_leaderboard)
	box.add_child(leaderboard_button)

	var settings_button := _create_button("SETTINGS", Vector2(280.0, 48.0), false, GameTextures.gear_small_texture())
	settings_button.pressed.connect(_open_settings)
	box.add_child(settings_button)

	var quit := _create_button("QUIT", Vector2(280.0, 48.0), false)
	quit.pressed.connect(_request_quit)
	box.add_child(quit)

	_quit_hint = _label("Your save is safe. Close this tab to leave.", 15, Color(0.78, 0.87, 1.0, 0.92), false)
	_quit_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_quit_hint.offset_top = -76.0
	_quit_hint.offset_bottom = -48.0
	_quit_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_hint.visible = false
	add_child(_quit_hint)

	_footer = _label("v1.0.0   ORIGINAL ART AND SOUND", 15, Color(0.55, 0.66, 0.92, 0.70), false)
	_footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_footer.offset_top = -34.0
	_footer.offset_bottom = -12.0
	_footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_footer)

	settings = SettingsPanel.new()
	add_child(settings)
	settings.music_changed.connect(_on_music)
	settings.sfx_changed.connect(_on_sfx)
	settings.motion_changed.connect(_on_motion)
	settings.color_changed.connect(_on_color)
	settings.fullscreen_changed.connect(_set_fullscreen)
	settings.anti_aliasing_changed.connect(_on_anti_aliasing)
	settings.sharpening_changed.connect(_on_sharpening)
	settings.texture_filter_changed.connect(_on_texture_filter)
	settings.bindings_changed.connect(_on_bindings)
	settings.closed.connect(_on_settings_closed)

	statistics = StatisticsPanel.new()
	add_child(statistics)
	statistics.closed.connect(_on_statistics_closed)

	leaderboard = LeaderboardPanel.new()
	add_child(leaderboard)
	leaderboard.closed.connect(_on_leaderboard_closed)

	resized.connect(_layout_menu)
	_layout_menu()
	play.grab_focus()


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


func _layout_menu() -> void:
	if _menu_box == null:
		return
	var button_width := clampf(size.x * 0.74, 240.0, 360.0)
	_menu_box.custom_minimum_size = Vector2(button_width, 0.0)
	for button in _buttons:
		button.custom_minimum_size.x = button_width


func _create_button(text: String, min_size: Vector2, primary: bool, icon: Texture2D = null) -> Button:
	var button := Button.new()
	button.text = text
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	button.custom_minimum_size = min_size
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buttons.append(button)
	button.add_theme_font_size_override("font_size", 24 if primary else 20)
	if _font_bold != null:
		button.add_theme_font_override("font", _font_bold)
	elif _font != null:
		button.add_theme_font_override("font", _font)
	button.add_theme_color_override("font_color", Palette.TEXT)
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.88, 0.92, 1.0, 1.0))
	if primary:
		button.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.29, 0.68), Color(1.0, 0.78, 0.10, 0.80), 2, 16, 12))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.23, 0.41, 0.86), Color(1.0, 0.84, 0.30, 0.95), 2, 16, 16))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.11, 0.20, 0.50), Color(1.0, 0.72, 0.10, 0.80), 2, 16, 5))
	else:
		button.add_theme_stylebox_override("normal", _button_style(Color(0.07, 0.12, 0.28, 0.90), Color(0.40, 0.62, 1.0, 0.30), 1, 12, 8))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.11, 0.20, 0.42, 0.96), Color(0.52, 0.75, 1.0, 0.65), 1, 12, 12))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.05, 0.09, 0.22, 0.95), Color(0.35, 0.55, 0.95, 0.55), 1, 12, 5))
	button.add_theme_stylebox_override("focus", _button_style(Color(0.10, 0.18, 0.40, 0.40), Color(0.55, 0.80, 1.0, 0.95), 2, 13, 10))
	if icon != null:
		button.icon = icon
	button.mouse_entered.connect(_hover_button.bind(button, true))
	button.mouse_exited.connect(_hover_button.bind(button, false))
	button.focus_entered.connect(_hover_button.bind(button, true))
	button.focus_exited.connect(_hover_button.bind(button, false))
	button.pressed.connect(_ui_click)
	return button


func _ui_click() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.play("button")


func _button_style(bg: Color, border: Color, border_width: int, corner: int, shadow: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(corner)
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.border_color = border
	style.content_margin_left = 20.0
	style.content_margin_right = 20.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
	style.shadow_size = mini(shadow, 4)
	style.shadow_offset = Vector2(0.0, 2.0)
	return style


func _badge_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.18, 0.78)
	style.set_corner_radius_all(20)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(1.0, 0.78, 0.10, 0.40)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.18)
	style.shadow_size = 3
	style.shadow_offset = Vector2(0.0, 2.0)
	return style


func _hover_button(button: Button, active: bool) -> void:
	if _reduced_motion:
		return
	button.pivot_offset = button.size * 0.5
	if _button_tweens.has(button):
		var old: Tween = _button_tweens[button]
		if old.is_valid():
			old.kill()
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2(1.035, 1.035) if active else Vector2.ONE, 0.10)
	_button_tweens[button] = tween


func _open_settings() -> void:
	if statistics != null and statistics.visible:
		statistics.close()
	if leaderboard != null and leaderboard.visible:
		leaderboard.close()
	_quit_hint.visible = false
	_menu_box.visible = false
	_footer.visible = false
	settings.open(_data)


func _open_statistics() -> void:
	if statistics == null:
		return
	if leaderboard != null and leaderboard.visible:
		leaderboard.close()
	if settings != null and settings.visible:
		settings.close()
	_quit_hint.visible = false
	_menu_box.visible = false
	_footer.visible = false
	statistics.open(_data)


func _on_statistics_closed() -> void:
	_menu_box.visible = true
	_footer.visible = true
	_play_button.grab_focus()


func _open_leaderboard() -> void:
	if leaderboard == null:
		return
	if statistics != null and statistics.visible:
		statistics.close()
	if settings != null and settings.visible:
		settings.close()
	_quit_hint.visible = false
	_menu_box.visible = false
	_footer.visible = false
	leaderboard.open()


func _on_leaderboard_closed() -> void:
	_menu_box.visible = true
	_footer.visible = true
	_play_button.grab_focus()


func _request_quit() -> void:
	if _is_web():
		_show_quit_hint()
	else:
		get_tree().quit()


func _show_quit_hint() -> void:
	_quit_hint.visible = true
	_quit_hint.modulate.a = 1.0
	if _quit_hint_tween != null and _quit_hint_tween.is_valid():
		_quit_hint_tween.kill()
	_quit_hint_tween = create_tween()
	_quit_hint_tween.tween_interval(2.4)
	_quit_hint_tween.tween_property(_quit_hint, "modulate:a", 0.0, 0.5)
	_quit_hint_tween.tween_callback(func(): _quit_hint.visible = false)


func _is_web() -> bool:
	return OS.has_feature("web") or OS.get_name() == "Web"


func _on_music(value: float) -> void:
	_data["music_volume"] = value
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.set_music_volume(value)


func _on_sfx(value: float) -> void:
	_data["sfx_volume"] = value
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.set_sfx_volume(value)


func _on_motion(value: bool) -> void:
	_data["reduced_motion"] = value
	_reduced_motion = value
	_backdrop.set_motion(not value)
	_logo.set_motion(not value)


func _on_color(value: bool) -> void:
	_data["colorblind"] = value
	Palette.colorblind = value


func _on_anti_aliasing(value: int) -> void:
	_data["anti_aliasing"] = value
	_apply_graphics()


func _on_sharpening(value: int) -> void:
	_data["sharpening"] = value
	_apply_graphics()


func _on_texture_filter(value: int) -> void:
	_data["texture_filter"] = value
	_apply_graphics()


func _apply_graphics() -> void:
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.apply(_data)


func _on_bindings() -> void:
	_data["bindings"] = Bindings.serialized()


func _on_settings_closed() -> void:
	SaveData.save_game(_data)
	_menu_box.visible = true
	_footer.visible = true
	_play_button.grab_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if leaderboard != null and leaderboard.visible:
			leaderboard.close()
		elif statistics != null and statistics.visible:
			statistics.close()
		elif settings != null and settings.visible:
			settings.close()
		else:
			_request_quit()


func _unhandled_input(event: InputEvent) -> void:
	if leaderboard != null and leaderboard.visible:
		return
	if statistics != null and statistics.visible:
		return
	if settings != null and settings.visible:
		return
	if event.is_action_pressed("fullscreen"):
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		_set_fullscreen(not full)
		get_viewport().set_input_as_handled()


func _set_fullscreen(value: bool) -> void:
	_apply_fullscreen(value, true)


func _apply_fullscreen(value: bool, persist: bool) -> void:
	_data["fullscreen"] = value
	if OS.has_feature("mobile"):
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode as DisplayServer.WindowMode)
	if persist:
		SaveData.save_game(_data)



func _on_play() -> void:
	Game.request_tutorial = not bool(_data.get("tutorial_seen", false))
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_how_to_play() -> void:
	Game.request_tutorial = true
	get_tree().change_scene_to_file("res://scenes/game.tscn")
