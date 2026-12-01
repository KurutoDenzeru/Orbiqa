class_name AnnouncementPopup
extends Control

## Large center-screen banner for powerups, combo milestones, and game events.

var title_label: Label
var _panel: PanelContainer
var _glow: TextureRect
var _tween: Tween
var _font: Font


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_font = load("res://assets/fonts/LilitaOne-Regular.ttf")

	_glow = TextureRect.new()
	_glow.texture = GameTextures.light_texture()
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_glow.material = GameTextures.additive_material()
	_glow.modulate = Color(1.0, 0.82, 0.25, 0.0)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glow)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", _panel_style(Palette.GOLD))
	_panel.resized.connect(func(): _panel.pivot_offset = _panel.size * 0.5)
	center.add_child(_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(box)

	title_label = _label("", 54, Palette.GOLD, _font)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_constant_override("outline_size", 10)
	title_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.10, 0.96))
	title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	title_label.add_theme_constant_override("shadow_offset_y", 5)
	box.add_child(title_label)


func set_layout(viewport: Vector2) -> void:
	if _panel == null:
		return
	var width := clampf(viewport.x * 0.62, 360.0, 700.0)
	_panel.custom_minimum_size = Vector2(width, 0.0)
	var font_size := 54 if width >= 520.0 else 44
	title_label.add_theme_font_size_override("font_size", font_size)
	_glow.position = Vector2(viewport.x * 0.18, viewport.y * 0.26)
	_glow.size = Vector2(viewport.x * 0.64, viewport.y * 0.48)


func show_message(text: String, color: Color = Palette.GOLD) -> void:
	if _panel == null:
		return
	visible = true
	title_label.text = text
	title_label.add_theme_color_override("font_color", color)
	_panel.add_theme_stylebox_override("panel", _panel_style(color))
	_glow.modulate = Color(color.r, color.g, color.b, 0.24)
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.55, 0.55)
	_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_glow.modulate.a = 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, "scale", Vector2(1.08, 1.08), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_panel, "modulate:a", 1.0, 0.12)
	_tween.parallel().tween_property(_glow, "modulate:a", 0.24, 0.14)
	_tween.tween_property(_panel, "scale", Vector2.ONE, 0.12)
	_tween.tween_interval(1.25)
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.28)
	_tween.parallel().tween_property(_glow, "modulate:a", 0.0, 0.28)
	_tween.tween_callback(func(): visible = false)


func _panel_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.04, 0.10, 0.94)
	style.set_corner_radius_all(24)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(color.r, color.g, color.b, 0.72)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 5)
	style.content_margin_left = 34.0
	style.content_margin_right = 34.0
	style.content_margin_top = 18.0
	style.content_margin_bottom = 22.0
	return style


func _label(text: String, font_size: int, color: Color, font: Font) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if font != null:
		label.add_theme_font_override("font", font)
	return label
