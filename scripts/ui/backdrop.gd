class_name Backdrop
extends Control

## Animated gradient, glow, floating blocks, and sparks for menus and gameplay.

var motion := true
var intensity := 1.0
var focus := Vector2(0.5, 0.40)

var _time := 0.0
var _energy := 0.0
var _blocks: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _lights: Array[Dictionary] = []
var _streaks: Array[Dictionary] = []
var _block_tex: Texture2D
var _glow_tex: Texture2D
var _dot_tex: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_block_tex = GameTextures.block_texture()
	_glow_tex = GameTextures.light_texture()
	_dot_tex = GameTextures.dot_texture()
	_build_decor()
	resized.connect(queue_redraw)
	set_process(motion)
	queue_redraw()


func set_motion(value: bool) -> void:
	motion = value
	set_process(motion)
	queue_redraw()


func pulse(amount: float = 0.25) -> void:
	_energy = minf(_energy + amount, 1.5)
	queue_redraw()


func _build_decor() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7319
	var slots := [
		Vector2(0.08, 0.20), Vector2(0.88, 0.18), Vector2(0.14, 0.72),
		Vector2(0.86, 0.68), Vector2(0.30, 0.88), Vector2(0.72, 0.88),
	]
	for i in slots.size():
		_blocks.append({
			"pos": slots[i],
			"size": rng.randf_range(0.58, 1.02),
			"color": Palette.COLORS[i % Palette.COLORS.size()],
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.18, 0.36),
			"angle": rng.randf_range(-0.30, 0.30),
			"alpha": rng.randf_range(0.10, 0.18),
		})
	for i in 18:
		_sparks.append({
			"pos": Vector2(rng.randf_range(0.04, 0.96), rng.randf_range(0.04, 0.96)),
			"radius": rng.randf_range(1.0, 2.4),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.8, 1.8),
			"alpha": rng.randf_range(0.25, 0.65),
		})
	for i in 4:
		_lights.append({
			"pos": Vector2(rng.randf_range(0.12, 0.88), rng.randf_range(0.10, 0.86)),
			"color": Palette.COLORS[(i + 2) % Palette.COLORS.size()],
			"size": rng.randf_range(0.45, 0.85),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.10, 0.24),
			"orbit": rng.randf_range(14.0, 38.0),
		})
	for i in 5:
		_streaks.append({
			"pos": Vector2(rng.randf_range(0.0, 1.0), rng.randf_range(0.02, 0.7)),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.12, 0.30),
			"length": rng.randf_range(0.035, 0.10),
		})


func _process(delta: float) -> void:
	if not motion:
		return
	_time += delta
	_energy = maxf(_energy - delta * 1.6, 0.0)
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	for i in 24:
		var t := float(i) / 23.0
		var color := Palette.BG_TOP.lerp(Palette.BG_BOTTOM, t)
		var band := Rect2(0.0, size.y * t, size.x, size.y / 23.0 + 1.0)
		draw_rect(band, color)
	var focus_point := Vector2(size.x * focus.x, size.y * focus.y)
	var glow_size := Vector2(size.x * 1.45, size.y * 1.10)
	var glow_color := Palette.BG_GLOW
	glow_color.a = (0.22 + 0.10 * _energy) * intensity
	draw_texture_rect(_glow_tex, Rect2(focus_point - glow_size * 0.5, glow_size), false, glow_color)
	for i in 3:
		var phase := _time * 0.035 + float(i) * 2.35
		var band_y := size.y * (0.16 + 0.08 * sin(phase))
		var band_h := size.y * (0.10 + 0.025 * sin(phase * 1.4))
		var tilt := size.y * 0.05 * sin(phase * 0.7)
		var band_color := Color(0.22, 0.54, 1.0, maxf(0.006 + 0.006 * sin(phase), 0.0) * intensity)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-size.x * 0.1, band_y),
			Vector2(size.x * 1.1, band_y + tilt),
			Vector2(size.x * 1.1, band_y + tilt + band_h),
			Vector2(-size.x * 0.1, band_y + band_h),
		]), band_color)
	if _energy > 0.01:
		var ring_radius := size.y * (0.20 + 0.22 * _energy)
		draw_arc(focus_point, ring_radius, 0.0, TAU, 64, Color(0.55, 0.80, 1.0, 0.08 * _energy), 2.0)
	draw_texture_rect(_dot_tex, Rect2(Vector2.ZERO, size), true, Color(1.0, 1.0, 1.0, 0.035 * intensity))
	for light in _lights:
		var light_base: Vector2 = light["pos"]
		var light_phase: float = light["phase"]
		var light_speed: float = light["speed"]
		var orbit: float = light["orbit"]
		var center := Vector2(light_base.x * size.x, light_base.y * size.y) + Vector2(cos(_time * light_speed + light_phase), sin(_time * light_speed * 1.2 + light_phase)) * orbit
		var light_size := Vector2.ONE * size.x * float(light["size"])
		var light_color: Color = light["color"]
		light_color.a = (0.055 + 0.035 * sin(_time * light_speed * 1.7 + light_phase) + _energy * 0.04) * intensity
		draw_texture_rect(_glow_tex, Rect2(center - light_size * 0.5, light_size), false, light_color)
	var beam := PackedVector2Array([
		Vector2(size.x * 0.06, 0.0),
		Vector2(size.x * 0.32, 0.0),
		Vector2(size.x * 0.58, size.y),
		Vector2(size.x * 0.20, size.y),
	])
	draw_colored_polygon(beam, Color(0.35, 0.62, 1.0, 0.030 * intensity))
	for block in _blocks:
		var base: Vector2 = block["pos"]
		var phase: float = block["phase"]
		var speed: float = block["speed"]
		var wobble := sin(_time * speed + phase)
		var center := Vector2(base.x * size.x, base.y * size.y) + Vector2(wobble * 12.0, cos(_time * speed * 0.8 + phase) * 8.0)
		var color: Color = block["color"]
		color.a = float(block["alpha"]) * intensity
		draw_set_transform(center, float(block["angle"]) + wobble * 0.06, Vector2.ONE * float(block["size"]))
		draw_texture_rect(_block_tex, Rect2(-32.0, -32.0, 64.0, 64.0), false, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for spark in _sparks:
		var base: Vector2 = spark["pos"]
		var twinkle := 0.5 + 0.5 * sin(_time * float(spark["speed"]) + float(spark["phase"]))
		var color := Color(1.0, 0.90, 0.62, float(spark["alpha"]) * twinkle * intensity)
		draw_circle(Vector2(base.x * size.x, base.y * size.y), float(spark["radius"]), color)
	for streak in _streaks:
		var base: Vector2 = streak["pos"]
		var phase: float = streak["phase"]
		var travel := fmod(_time * float(streak["speed"]) + phase, 1.6)
		if travel > 1.0:
			continue
		var streak_length := float(streak["length"])
		var start := Vector2((base.x + travel * 0.7) * size.x, (base.y + travel * 0.12) * size.y)
		var finish := start - Vector2(streak_length * size.x, streak_length * size.y * 0.32)
		var alpha := sin(travel * PI) * 0.22 * intensity
		draw_line(start, finish, Color(0.76, 0.90, 1.0, alpha), 1.4, true)
