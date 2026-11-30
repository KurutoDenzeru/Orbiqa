class_name GameTextures
extends RefCounted

## Procedural textures for blocks, lights, particles, and the gear icon.

static var _block: ImageTexture
static var _light: ImageTexture
static var _particle: ImageTexture
static var _gear: ImageTexture
static var _shadow: ImageTexture
static var _dot: ImageTexture
static var _play: ImageTexture
static var _gear_small: ImageTexture
static var _powerups := {}
static var _field_powerups := {}
static var _powerup_badge: ImageTexture
static var _arrows := {}
static var _additive: CanvasItemMaterial


static func block_texture() -> ImageTexture:
	if _block != null:
		return _block
	var size := 64
	var margin := 1
	var bevel := 6
	var radius := 10
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var left := x - margin
			var top := y - margin
			var right := size - margin - 1 - x
			var bottom := size - margin - 1 - y
			if left < 0 or top < 0 or right < 0 or bottom < 0:
				continue
			if left < radius and top < radius:
				if Vector2(float(left - radius), float(top - radius)).length() > float(radius):
					continue
			if right < radius and top < radius:
				if Vector2(float(right - radius), float(top - radius)).length() > float(radius):
					continue
			if left < radius and bottom < radius:
				if Vector2(float(left - radius), float(bottom - radius)).length() > float(radius):
					continue
			if right < radius and bottom < radius:
				if Vector2(float(right - radius), float(bottom - radius)).length() > float(radius):
					continue
			var base := 1.02 - 0.12 * (float(y) / float(size))
			if top < 18:
				base += 0.10 * (1.0 - float(top) / 18.0)
			if left < 12:
				base += 0.05 * (1.0 - float(left) / 12.0)
			if left < bevel or top < bevel:
				base += 0.20 * (1.0 - float(mini(left, top)) / float(bevel))
			if right < bevel or bottom < bevel:
				base -= 0.24 * (1.0 - float(mini(right, bottom)) / float(bevel))
			if left == 0 or top == 0 or right == 0 or bottom == 0:
				base *= 0.58
			var shine := Vector2(float(x) - 15.0, float(y) - 11.0)
			shine.x /= 9.0
			shine.y /= 5.0
			if shine.length() < 1.0:
				base += 0.18 * (1.0 - shine.length())
			if bottom < 4:
				base -= 0.05
			base = clampf(base, 0.0, 1.0)
			img.set_pixel(x, y, Color(base, base, base, 1.0))
	_block = ImageTexture.create_from_image(img)
	return _block


static func light_texture() -> ImageTexture:
	if _light != null:
		return _light
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := float(size) * 0.5
	for y in size:
		for x in size:
			var dx := float(x) + 0.5 - center
			var dy := float(y) + 0.5 - center
			var dist := Vector2(dx, dy).length() / center
			var value := clampf(1.0 - dist, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, value * value))
	_light = ImageTexture.create_from_image(img)
	return _light


static func particle_texture() -> ImageTexture:
	if _particle != null:
		return _particle
	var size := 10
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var dx := float(x) + 0.5 - float(size) * 0.5
			var dy := float(y) + 0.5 - float(size) * 0.5
			var dist := Vector2(dx, dy).length() / (float(size) * 0.5)
			var value := clampf(1.0 - dist, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, value))
	_particle = ImageTexture.create_from_image(img)
	return _particle


static func dot_texture() -> ImageTexture:
	if _dot != null:
		return _dot
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var dist := Vector2(float(x) + 0.5 - 16.0, float(y) + 0.5 - 16.0).length()
			var alpha := clampf(1.0 - dist / 2.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha * 0.35))
	_dot = ImageTexture.create_from_image(img)
	return _dot


static func play_texture() -> ImageTexture:
	if _play != null:
		return _play
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var half := (25.0 - float(x)) * 0.58
			if x >= 9 and x <= 25 and absf(float(y) - 16.0) <= half:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 1.0))
	_play = ImageTexture.create_from_image(img)
	return _play


static func key_arrow_texture(direction: String) -> ImageTexture:
	if _arrows.has(direction):
		return _arrows[direction]
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var color := Color(1.0, 1.0, 1.0, 1.0)
	match direction:
		"left":
			_paint_segment(img, Vector2(24, 16), Vector2(9, 16), 3.0, color)
			_paint_segment(img, Vector2(20, 7), Vector2(8, 16), 3.0, color)
			_paint_segment(img, Vector2(20, 25), Vector2(8, 16), 3.0, color)
		"right":
			_paint_segment(img, Vector2(8, 16), Vector2(23, 16), 3.0, color)
			_paint_segment(img, Vector2(12, 7), Vector2(24, 16), 3.0, color)
			_paint_segment(img, Vector2(12, 25), Vector2(24, 16), 3.0, color)
		"up":
			_paint_segment(img, Vector2(16, 24), Vector2(16, 9), 3.0, color)
			_paint_segment(img, Vector2(7, 20), Vector2(16, 8), 3.0, color)
			_paint_segment(img, Vector2(25, 20), Vector2(16, 8), 3.0, color)
		"down":
			_paint_segment(img, Vector2(16, 8), Vector2(16, 23), 3.0, color)
			_paint_segment(img, Vector2(7, 12), Vector2(16, 24), 3.0, color)
			_paint_segment(img, Vector2(25, 12), Vector2(16, 24), 3.0, color)
	var texture := ImageTexture.create_from_image(img)
	_arrows[direction] = texture
	return texture


static func _paint_segment(img: Image, from: Vector2, to: Vector2, width: float, color: Color) -> void:
	var delta := to - from
	var length_squared := delta.length_squared()
	for y in img.get_height():
		for x in img.get_width():
			var point := Vector2(float(x) + 0.5, float(y) + 0.5)
			var t := clampf((point - from).dot(delta) / maxf(length_squared, 0.001), 0.0, 1.0)
			var nearest := from + delta * t
			if point.distance_to(nearest) <= width:
				img.set_pixel(x, y, color)


static func shadow_texture() -> ImageTexture:
	if _shadow != null:
		return _shadow
	var size := 64
	var radius := 12
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var left := x
			var top := y
			var right := size - 1 - x
			var bottom := size - 1 - y
			var inside := true
			if left < radius and top < radius:
				inside = Vector2(float(left - radius), float(top - radius)).length() <= float(radius)
			elif right < radius and top < radius:
				inside = Vector2(float(right - radius), float(top - radius)).length() <= float(radius)
			elif left < radius and bottom < radius:
				inside = Vector2(float(left - radius), float(bottom - radius)).length() <= float(radius)
			elif right < radius and bottom < radius:
				inside = Vector2(float(right - radius), float(bottom - radius)).length() <= float(radius)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 1.0 if inside else 0.0))
	_shadow = ImageTexture.create_from_image(img)
	return _shadow


static func gear_texture() -> ImageTexture:
	if _gear != null:
		return _gear
	var size := 64
	var center := Vector2(32.0, 32.0)
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var point := Vector2(float(x) + 0.5, float(y) + 0.5) - center
			var dist := point.length()
			var angle := atan2(point.y, point.x)
			var teeth := 0.5 + 0.5 * cos(angle * 8.0)
			var outer := 25.0 + teeth * 4.0
			var alpha := 1.0 if dist <= outer and dist >= 11.0 else 0.0
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	_gear = ImageTexture.create_from_image(img)
	return _gear


static func gear_small_texture() -> ImageTexture:
	if _gear_small != null:
		return _gear_small
	var img := gear_texture().get_image()
	if img == null:
		return gear_texture()
	img.resize(24, 24, Image.INTERPOLATE_LANCZOS)
	_gear_small = ImageTexture.create_from_image(img)
	return _gear_small


static func additive_material() -> CanvasItemMaterial:
	if _additive == null:
		_additive = CanvasItemMaterial.new()
		_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _additive


static func powerup_texture(kind: StringName) -> Texture2D:
	if _powerups.has(kind):
		return _powerups[kind]
	var texture := load("res://assets/art/powerups/%s.svg" % String(kind)) as Texture2D
	if texture == null:
		push_error("Missing powerup artwork: %s" % kind)
		var fallback := Image.create(48, 48, false, Image.FORMAT_RGBA8)
		_paint_circle(fallback, Vector2(24, 24), 18.0, Color(0.75, 0.86, 1.0))
		texture = ImageTexture.create_from_image(fallback)
	_powerups[kind] = texture
	return texture


static func field_powerup_texture(kind: StringName) -> Texture2D:
	if _field_powerups.has(kind):
		return _field_powerups[kind]
	var path := "res://assets/art/powerups/disco.svg" if kind == &"color" else "res://assets/art/powerups/%s.svg" % String(kind)
	var texture := load(path) as Texture2D
	if texture == null:
		texture = powerup_texture(kind)
	_field_powerups[kind] = texture
	return texture


static func powerup_badge_texture() -> ImageTexture:
	if _powerup_badge != null:
		return _powerup_badge
	var size := 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(32.0, 32.0)
	for y in size:
		for x in size:
			var dist := Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(center)
			if dist > 30.0:
				continue
			if dist > 27.0:
				img.set_pixel(x, y, Color(0.80, 0.93, 1.0, 0.82))
			else:
				img.set_pixel(x, y, Color(0.025, 0.055, 0.14, 0.94))
	_powerup_badge = ImageTexture.create_from_image(img)
	return _powerup_badge


static func _paint_circle(img: Image, center: Vector2, radius: float, color: Color) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(center) <= radius:
				img.set_pixel(x, y, color)
