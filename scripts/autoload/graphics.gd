extends Node

## Applies global display settings: AA, texture filtering, sharpening, vignette.

const SHARPEN_AMOUNTS := [0.0, 0.12, 0.27]
const AA_VALUES := [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X]

var _sharpen_layer: CanvasLayer
var _sharpen_copy: BackBufferCopy
var _sharpen_rect: ColorRect
var _sharpen_material: ShaderMaterial
var _vignette_layer: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlays()
	apply(SaveData.load_game())


func _build_overlays() -> void:
	_vignette_layer = CanvasLayer.new()
	_vignette_layer.layer = 1
	add_child(_vignette_layer)
	var vignette := ColorRect.new()
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vignette_material := ShaderMaterial.new()
	vignette_material.shader = load("res://shaders/vignette.gdshader")
	vignette.material = vignette_material
	_vignette_layer.add_child(vignette)

	_sharpen_layer = CanvasLayer.new()
	_sharpen_layer.layer = 100
	add_child(_sharpen_layer)
	_sharpen_copy = BackBufferCopy.new()
	_sharpen_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_sharpen_layer.add_child(_sharpen_copy)
	_sharpen_rect = ColorRect.new()
	_sharpen_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sharpen_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sharpen_material = ShaderMaterial.new()
	_sharpen_material.shader = load("res://shaders/sharpen.gdshader")
	_sharpen_rect.material = _sharpen_material
	_sharpen_layer.add_child(_sharpen_rect)
	_sharpen_layer.visible = false


func apply(data: Dictionary) -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	var aa := clampi(int(data.get("anti_aliasing", 1)), 0, AA_VALUES.size() - 1)
	viewport.msaa_2d = AA_VALUES[aa]
	var texture_filter := clampi(int(data.get("texture_filter", 0)), 0, 1)
	viewport.canvas_item_default_texture_filter = (1 - texture_filter) as Viewport.DefaultCanvasItemTextureFilter
	var sharpen := clampi(int(data.get("sharpening", 1)), 0, SHARPEN_AMOUNTS.size() - 1)
	if _sharpen_layer != null:
		_sharpen_layer.visible = sharpen > 0
		if sharpen > 0:
			_sharpen_material.set_shader_parameter("amount", SHARPEN_AMOUNTS[sharpen])
