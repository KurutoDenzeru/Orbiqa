class_name FXLayer
extends Node2D

## Particles, clear pulses, rings, flashes, and camera-less screen shake.

var _burst: CPUParticles2D
var _dust: CPUParticles2D
var _flash_layer: CanvasLayer
var _flash: ColorRect
var _flash_tween: Tween
var shake_amount := 0.0
var reduced_motion := false


func _ready() -> void:
	_burst = CPUParticles2D.new()
	_burst.one_shot = true
	_burst.emitting = false
	_burst.amount = 200
	_burst.lifetime = 0.6
	_burst.explosiveness = 1.0
	_burst.texture = GameTextures.particle_texture()
	_burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	_burst.spread = 180.0
	_burst.initial_velocity_min = 120.0
	_burst.initial_velocity_max = 280.0
	_burst.gravity = Vector2(0, 460)
	_burst.scale_amount_min = 0.5
	_burst.scale_amount_max = 1.0
	add_child(_burst)

	_dust = CPUParticles2D.new()
	_dust.one_shot = true
	_dust.emitting = false
	_dust.amount = 36
	_dust.lifetime = 0.38
	_dust.explosiveness = 0.85
	_dust.texture = GameTextures.particle_texture()
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	_dust.spread = 180.0
	_dust.initial_velocity_min = 35.0
	_dust.initial_velocity_max = 120.0
	_dust.gravity = Vector2(0, 180)
	_dust.scale_amount_min = 0.35
	_dust.scale_amount_max = 0.75
	add_child(_dust)

	_flash_layer = CanvasLayer.new()
	_flash_layer.layer = 1
	add_child(_flash_layer)
	_flash = ColorRect.new()
	_flash.color = Color(0.4, 0.7, 1.0, 0.0)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_layer.add_child(_flash)


func burst_global(points: Array[Vector2], color: Color) -> void:
	if points.is_empty():
		return
	var local_points := PackedVector2Array()
	for point in points:
		local_points.append(to_local(point))
	_burst.emission_points = local_points
	_burst.color = color
	_burst.restart()
	_burst.emitting = true
	shake(6.0)


func dust_global(points: Array[Vector2], color: Color) -> void:
	if points.is_empty():
		return
	var local_points := PackedVector2Array()
	for point in points:
		local_points.append(to_local(point))
	_dust.emission_points = local_points
	_dust.color = color
	_dust.amount = 24 if reduced_motion else 36
	_dust.restart()
	_dust.emitting = true


func ring_global(global_pos: Vector2, color: Color, start_radius: float = 18.0, end_radius: float = 130.0) -> void:
	if reduced_motion:
		return
	var ring := FXRing.new()
	ring.position = to_local(global_pos)
	ring.ring_color = color
	ring.radius = start_radius
	ring.thickness = 3.0
	add_child(ring)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(ring, "radius", end_radius, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(ring, "modulate:a", 0.0, 0.42)
	tween.chain().tween_callback(ring.queue_free)


func flash(color: Color, strength: float, duration: float) -> void:
	if reduced_motion or _flash == null:
		return
	_flash.color = Color(color.r, color.g, color.b, strength)
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.0, duration)


func pulse(global_pos: Vector2, color: Color) -> void:
	var glow := Sprite2D.new()
	glow.texture = GameTextures.light_texture()
	glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glow.material = GameTextures.additive_material()
	glow.modulate = Color(color.r, color.g, color.b, 0.32)
	glow.scale = Vector2(2.0, 2.0)
	glow.position = to_local(global_pos)
	add_child(glow)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(glow, "modulate:a", 0.0, 0.5)
	tween.tween_property(glow, "scale", Vector2(2.6, 2.6), 0.5)
	tween.chain().tween_callback(glow.queue_free)


func shake(amount: float) -> void:
	if reduced_motion:
		return
	shake_amount = maxf(shake_amount, amount)


func _process(delta: float) -> void:
	var parent := get_parent() as Node2D
	if parent == null:
		return
	if shake_amount > 0.0:
		shake_amount = maxf(shake_amount - delta * 24.0, 0.0)
		var offset := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_amount
		parent.position = offset
	else:
		parent.position = Vector2.ZERO
