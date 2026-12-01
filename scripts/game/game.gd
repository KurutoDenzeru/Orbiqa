class_name Game
extends Node2D

## Owns the rules, the views, and all input. Views never call the rules.

const BOARD_POS := Vector2(46, 240)
const TRAY_POS := Vector2(0, 785)
const GHOST_LIFT := 64.0
const MOVE_REPEAT_DELAY := 0.22
const MOVE_REPEAT_RATE := 0.08

var board := BoardModel.new()
var scoring := Scoring.new()
var generator := PieceGenerator.new()
var powerups := PowerupStock.new()
var ruleset: Ruleset

var board_view: BoardView
var tray_view: TrayView
var ghost_view: PieceView
var fx: FXLayer
var hud: HUD
var layout_root: Node2D
var shake_root: Node2D
var _board_glow: Sprite2D
var _rim_glow: Sprite2D
var _backdrop: Backdrop

var tray: Array[PieceShape] = []
var selected_index := -1
var ghost_origin := Vector2i.ZERO
var ghost_valid := false
var cursor_cell := Vector2i(4, 4)

var pointer_dragging := false
var active_pointer := -1
var last_pointer := Vector2.ZERO
var drag_moved := false
var drag_start := Vector2.ZERO

var device := "pointer"
var pad_device := 0
var pad_type := "xbox"
var move_repeat := 0.0
var move_dir := Vector2i.ZERO

var best_score := 0
var save_data := {}
var save_path := SaveData.PATH

var paused := false
var game_over := false
var pause_on_focus_loss := true
var settings_open := false
var _powerup_line_milestone := 0
var _powerup_queue: Array[StringName] = []
var difficulty_tier := 0
var _run_recorded := false
var _undo_state: Dictionary = {}
var _drop_animating := false
var _drop_tween: Tween

const GRID_STEPS := [1500, 5000]
const DIFFICULTY_STEPS := [0, 1500, 5000, 8000, 12000, 18000]
const POWERUP_LINE_STEP := 3
const MAX_ACTIVE_POWERUPS := 4

static var request_tutorial := false
var tutorial_active := false
var tutorial_step := 0
var tutorial_tray: Array[PieceShape] = []
var _tutorial_finish_pending := false


func _ready() -> void:
	Bindings.setup()
	ruleset = load("res://resources/ruleset_standard.tres") as Ruleset
	if ruleset == null:
		ruleset = Ruleset.new()
	scoring = Scoring.new(ruleset)
	var backdrop_layer := CanvasLayer.new()
	backdrop_layer.layer = -10
	_backdrop = Backdrop.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.intensity = 0.70
	_backdrop.focus = Vector2(0.5, 0.44)
	backdrop_layer.add_child(_backdrop)
	add_child(backdrop_layer)

	layout_root = Node2D.new()
	add_child(layout_root)
	_board_glow = Sprite2D.new()
	_board_glow.texture = GameTextures.light_texture()
	_board_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_board_glow.modulate = Color(0.30, 0.55, 1.0, 0.30)
	_board_glow.material = GameTextures.additive_material()
	_board_glow.z_index = -1
	layout_root.add_child(_board_glow)
	_rim_glow = Sprite2D.new()
	_rim_glow.texture = GameTextures.light_texture()
	_rim_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_rim_glow.modulate = Color(0.35, 0.70, 1.0, 0.16)
	_rim_glow.material = GameTextures.additive_material()
	_rim_glow.z_index = -1
	layout_root.add_child(_rim_glow)
	shake_root = Node2D.new()
	layout_root.add_child(shake_root)

	board_view = BoardView.new()
	board_view.board = board
	board_view.position = BOARD_POS
	shake_root.add_child(board_view)

	tray_view = TrayView.new()
	tray_view.position = TRAY_POS
	shake_root.add_child(tray_view)

	ghost_view = PieceView.new()
	ghost_view.cell_size = BoardView.CELL
	ghost_view.drop_shadow = true
	ghost_view.modulate.a = 0.85
	ghost_view.visible = false
	shake_root.add_child(ghost_view)

	fx = FXLayer.new()
	shake_root.add_child(fx)

	hud = HUD.new()
	hud.layer = 2
	add_child(hud)
	hud.pause_pressed.connect(toggle_pause)
	hud.restart_pressed.connect(_on_restart_requested)
	hud.restart_confirmed.connect(start_run)
	hud.rotate_pressed.connect(_on_rotate_pressed)
	hud.resume_pressed.connect(toggle_pause)
	hud.quit_pressed.connect(_on_quit)
	hud.undo_pressed.connect(_use_undo)
	hud.tutorial_continued.connect(_on_tutorial_continued)
	hud.tutorial_skipped.connect(_on_tutorial_skipped)
	hud.quit_confirmed.connect(_on_quit_confirmed)
	hud.summary_quit.connect(_on_summary_quit)
	hud.music_volume_changed.connect(_on_music_volume)
	hud.sfx_volume_changed.connect(_on_sfx_volume)
	hud.motion_changed.connect(_on_motion)
	hud.color_changed.connect(_on_color)
	hud.fullscreen_changed.connect(_on_fullscreen)
	hud.haptics_changed.connect(_on_haptics)
	hud.settings_pressed.connect(_on_settings_pressed)
	hud.settings.closed.connect(_on_settings_closed)
	hud.settings.bindings_changed.connect(_on_bindings_changed)
	hud.settings.anti_aliasing_changed.connect(_on_anti_aliasing)
	hud.settings.sharpening_changed.connect(_on_sharpening)
	hud.settings.texture_filter_changed.connect(_on_texture_filter)
	hud.settings.touch_targets_changed.connect(_on_large_touch_targets)
	hud.settings.rotate_button_changed.connect(_on_show_rotate_button)
	hud.settings.left_handed_changed.connect(_on_left_handed)

	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		_set_pad_device(int(pads[0]))
	get_viewport().size_changed.connect(_layout)
	_layout()
	_load_save()
	if request_tutorial:
		request_tutorial = false
		start_tutorial()
	else:
		start_run()


func _layout() -> void:
	if layout_root == null or board_view == null or tray_view == null or hud == null:
		return
	var size := get_viewport_rect().size
	var landscape := size.x > size.y
	var safe := _safe_rect(size)
	var origin := Vector2.ZERO
	var layout_scale := 1.0
	var board_side := BoardView.CELL * float(board.size)
	if landscape:
		var tray_x := board_side + 40.0
		var comp := Vector2(tray_x + 560.0, maxf(448.0, board_side + 36.0))
		var top := 190.0
		var bottom := 70.0
		layout_scale = minf((safe.size.x - 80.0) / comp.x, (safe.size.y - top - bottom) / comp.y)
		layout_scale = clampf(layout_scale, 0.60, 1.8)
		origin = Vector2(
			safe.position.x + (safe.size.x - comp.x * layout_scale) * 0.5,
			safe.position.y + top + (safe.size.y - top - bottom - comp.y * layout_scale) * 0.5
		)
		board_view.position = Vector2.ZERO
		tray_view.position = Vector2(tray_x, 224.0)
	else:
		origin = Vector2(safe.position.x + (safe.size.x - 540.0) * 0.5, safe.position.y)
		board_view.position = BOARD_POS
		tray_view.position = TRAY_POS
		if board.size > 8:
			var available := TRAY_POS.y - 86.0 - BOARD_POS.y - 8.0
			layout_scale = clampf(available / (board_side + 36.0), 0.55, 1.0)
	layout_root.position = origin
	layout_root.scale = Vector2(layout_scale, layout_scale)
	var board_center := Vector2(board_side * 0.5, board_side * 0.5)
	_board_glow.position = board_view.position + board_center
	_board_glow.scale = Vector2(3.0 * float(board.size) / 8.0, 3.0 * float(board.size) / 8.0)
	_rim_glow.position = board_view.position + Vector2(board_side * 0.86, board_side * 0.20)
	_rim_glow.scale = Vector2(1.9, 1.9)
	hud.layout(size, landscape, safe)
	if ghost_view.visible and selected_index >= 0:
		if device == "pointer":
			_update_ghost_at(last_pointer)
		else:
			_set_ghost_origin(cursor_cell)


func _safe_rect(viewport: Vector2) -> Rect2:
	if not OS.has_feature("mobile"):
		return Rect2(Vector2.ZERO, viewport)
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return Rect2(Vector2.ZERO, viewport)
	return safe_virtual_rect(DisplayServer.window_get_size(), viewport, safe, DisplayServer.window_get_position())


static func safe_virtual_rect(window_size: Vector2i, viewport: Vector2, safe_area: Rect2i, window_position: Vector2i) -> Rect2:
	if window_size.x <= 0 or window_size.y <= 0:
		return Rect2(Vector2.ZERO, viewport)
	if safe_area.size.x <= 0 or safe_area.size.y <= 0:
		return Rect2(Vector2.ZERO, viewport)
	var safe_end := safe_area.position + safe_area.size
	var left := maxf(0.0, float(safe_area.position.x - window_position.x))
	var top := maxf(0.0, float(safe_area.position.y - window_position.y))
	var right := maxf(0.0, float(window_position.x + window_size.x - safe_end.x))
	var bottom := maxf(0.0, float(window_position.y + window_size.y - safe_end.y))
	var scale_x := viewport.x / float(window_size.x)
	var scale_y := viewport.y / float(window_size.y)
	var rect := Rect2(
		Vector2(left * scale_x, top * scale_y),
		Vector2(viewport.x - (left + right) * scale_x, viewport.y - (top + bottom) * scale_y)
	)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return Rect2(Vector2.ZERO, viewport)
	return rect


func _load_save() -> void:
	save_data = SaveData.load_game(save_path)
	best_score = int(save_data.get("best_score", 0))
	device = String(save_data.get("last_device", "pointer"))
	_apply_settings()


func _apply_settings() -> void:
	var music := float(save_data.get("music_volume", 0.8))
	var sfx := float(save_data.get("sfx_volume", 1.0))
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.set_music_volume(music)
		audio.set_sfx_volume(sfx)
	fx.reduced_motion = bool(save_data.get("reduced_motion", false))
	if _backdrop != null:
		_backdrop.set_motion(not fx.reduced_motion)
	Palette.colorblind = bool(save_data.get("colorblind", false))
	if board_view != null:
		board_view.refresh()
	if tray_view != null and not tray.is_empty():
		tray_view.set_pieces(tray)
	_apply_mobile_options()
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.apply(save_data)


func _on_music_volume(value: float) -> void:
	save_data["music_volume"] = value
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.set_music_volume(value)


func _on_sfx_volume(value: float) -> void:
	save_data["sfx_volume"] = value
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.set_sfx_volume(value)


func _on_motion(value: bool) -> void:
	save_data["reduced_motion"] = value
	fx.reduced_motion = value
	if _backdrop != null:
		_backdrop.set_motion(not value)


func _on_color(value: bool) -> void:
	save_data["colorblind"] = value
	Palette.colorblind = value
	board_view.refresh()
	tray_view.refresh_colors()
	ghost_view.refresh_color()


func _on_anti_aliasing(value: int) -> void:
	save_data["anti_aliasing"] = value
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.apply(save_data)


func _on_sharpening(value: int) -> void:
	save_data["sharpening"] = value
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.apply(save_data)


func _on_texture_filter(value: int) -> void:
	save_data["texture_filter"] = value
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.apply(save_data)


func _on_large_touch_targets(value: bool) -> void:
	save_data["large_touch_targets"] = value
	_apply_mobile_options()


func _on_show_rotate_button(value: bool) -> void:
	save_data["show_rotate_button"] = value
	_apply_mobile_options()


func _on_left_handed(value: bool) -> void:
	save_data["left_handed"] = value
	_apply_mobile_options()


func _apply_mobile_options() -> void:
	if hud == null:
		return
	hud.set_mobile_options(
		bool(save_data.get("large_touch_targets", true)),
		bool(save_data.get("show_rotate_button", true)),
		bool(save_data.get("left_handed", false))
	)
	_layout()


func _on_restart_requested() -> void:
	if hud != null:
		hud.show_restart_confirm()


func _on_rotate_pressed() -> void:
	if selected_index >= 0:
		_rotate_piece(selected_index)
	else:
		hud.show_banner("SELECT A PIECE TO ROTATE", Palette.TEXT_DIM)
		_play_sound("invalid")


func start_run() -> void:
	tutorial_active = false
	tutorial_step = 0
	tutorial_tray.clear()
	_tutorial_finish_pending = false
	if hud != null:
		hud.hide_tutorial()
	board.reset(8)
	scoring.reset()
	powerups.reset()
	generator.set_seed(0)
	game_over = false
	paused = false
	settings_open = false
	_powerup_line_milestone = 0
	_powerup_queue.clear()
	difficulty_tier = 0
	generator.set_difficulty(0)
	scoring.combo_grace_override = -1
	_run_recorded = false
	_undo_state = {}
	_cancel_drop_animation()
	hud.set_undo_available(false)
	hud.set_rotate_available(false)
	_stop_combo_audio()
	_drop_selection()
	_deal_tray()
	board_view.refresh()
	hud.hide_panels()
	hud.set_score(0)
	hud.set_best(best_score)
	hud.set_combo(0)
	hud.set_grid(board.size)
	hud.set_difficulty(0)
	hud.set_powerup_status(POWERUP_LINE_STEP, 0, 0)
	_update_hint()
	_layout()


func _deal_tray() -> void:
	if tutorial_active:
		tray = tutorial_tray.duplicate()
		tray_view.set_pieces(tray)
		return
	tray = generator.next_tray(board)
	tray_view.set_pieces(tray)


func start_tutorial() -> void:
	start_run()
	tutorial_active = true
	tutorial_step = 1
	_run_recorded = true
	scoring.reset()
	powerups.reset()
	_powerup_queue.clear()
	_powerup_line_milestone = 0
	_undo_state = {}
	board.reset(8)
	var square := PieceShape.make(
		&"tutorial_square",
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
		1.0,
		4
	)
	tray = [square]
	tutorial_tray = tray.duplicate()
	tray_view.set_pieces(tray)
	tray_view.set_hover(0)
	board_view.refresh()
	selected_index = -1
	game_over = false
	paused = false
	hud.hide_panels()
	hud.set_score(0)
	hud.set_best(best_score)
	hud.set_combo(0)
	hud.set_grid(board.size)
	hud.set_powerup_status(0, 0, 0)
	hud.set_undo_available(false)
	hud.set_rotate_available(false)
	hud.show_tutorial_prompt(1, 4, "Place a piece", "Tap the piece, then tap a cell. Or drag it into place.", "Any open space works.")
	_layout()
	_update_hint()


func _tutorial_on_first_place() -> void:
	if not tutorial_active or tutorial_step != 1:
		return
	tutorial_step = 2
	tutorial_tray.clear()
	_undo_state = {}
	hud.set_undo_available(false)
	hud.show_banner("NICE!", Color(0.55, 0.90, 1.0))
	get_tree().create_timer(0.55).timeout.connect(_setup_tutorial_rotate)


func _setup_tutorial_rotate() -> void:
	if not tutorial_active or tutorial_step != 2:
		return
	board.reset(8)
	for y in 7:
		for x in 8:
			if x != y:
				board.set_cell(x, y, 1 + ((x + y * 2) % 6))
	board.set_cell(7, 0, 0)
	for x in 5:
		board.set_cell(x, 7, 1 + ((x + 2) % 6))
	var line := PieceShape.make(
		&"tutorial_line",
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
		1.0,
		6
	)
	tray = [line]
	tutorial_tray = tray.duplicate()
	tray_view.set_pieces(tray)
	tray_view.set_hover(0)
	board_view.refresh()
	selected_index = -1
	_undo_state = {}
	hud.set_undo_available(false)
	hud.set_rotate_available(false)
	hud.show_tutorial_prompt(2, 4, "Rotate and clear", "Select the piece, rotate it, then fill the bottom gap.", "Press T, tap the piece again, or use ROTATE. Fill a full row to clear it.")
	_layout()
	_update_hint()


func _tutorial_on_line_clear() -> void:
	if not tutorial_active or tutorial_step != 2:
		return
	tutorial_step = 3
	tutorial_tray.clear()
	hud.set_undo_available(false)
	hud.show_banner("LINE CLEAR!", Color(0.55, 0.90, 1.0))
	get_tree().create_timer(0.75).timeout.connect(_show_tutorial_powerups)


func _show_tutorial_powerups() -> void:
	if tutorial_active and tutorial_step == 3:
		hud.show_tutorial_powerups()


func _on_tutorial_continued() -> void:
	if not tutorial_active or tutorial_step != 3:
		return
	tutorial_step = 4
	hud.show_tutorial_prompt(4, 4, "Undo a move", "Tap UNDO to take back the line clear.", "Undo restores the board, tray, and score.")
	hud.set_undo_available(not _undo_state.is_empty())


func _on_tutorial_skipped() -> void:
	if tutorial_active:
		_finish_tutorial(true)


func _finish_tutorial(skipped: bool) -> void:
	tutorial_active = false
	tutorial_step = 0
	tutorial_tray.clear()
	save_data["tutorial_seen"] = true
	SaveData.save_game(save_data, save_path)
	hud.hide_tutorial()
	if skipped:
		start_run()
		hud.show_banner("TUTORIAL SKIPPED", Color(0.55, 0.90, 1.0))
		return
	hud.show_banner("TUTORIAL COMPLETE", Color(0.55, 0.90, 1.0))
	_tutorial_finish_pending = true
	await get_tree().create_timer(1.25).timeout
	if _tutorial_finish_pending:
		start_run()


func select_piece(index: int, pointer: Vector2 = Vector2.ZERO) -> void:
	if game_over or paused:
		return
	if index < 0 or index >= tray.size() or tray[index] == null:
		return
	if selected_index != index:
		if selected_index >= 0 and selected_index < tray.size() and tray[selected_index] != null:
			tray_view.show_piece(selected_index)
		tray_view.hide_piece(index)
	tray_view.set_hover(-1)
	selected_index = index
	var shape := tray[index]
	ghost_view.set_piece(shape, BoardView.CELL, shape.color)
	ghost_view.visible = true
	hud.set_rotate_available(true)
	_play_sound("select")
	if device == "pointer":
		_update_ghost_at(pointer)
		_update_hint()
	else:
		_center_cursor()
		_set_ghost_origin(cursor_cell)


func _center_cursor() -> void:
	var shape := tray[selected_index]
	var size := shape.bounds()
	cursor_cell = Vector2i(floori(float(board.size - size.x) / 2.0), floori(float(board.size - size.y) / 2.0))


func _update_ghost_at(point: Vector2, lift: float = GHOST_LIFT) -> void:
	if selected_index < 0 or selected_index >= tray.size() or tray[selected_index] == null:
		return
	var shape := tray[selected_index]
	var desired_center := point + Vector2(0, -lift)
	var board_scale := board_view.get_global_transform().get_scale().x
	var half := Vector2(shape.bounds()) * BoardView.CELL * board_scale * 0.5
	var local := board_view.to_local(desired_center - half)
	var origin := Vector2i(roundi(local.x / BoardView.CELL), roundi(local.y / BoardView.CELL))
	_set_ghost_origin(origin)
	if pointer_dragging and ghost_view != null:
		ghost_view.position = board_view.position + board_view.to_local(desired_center - half)


func _set_ghost_origin(origin: Vector2i) -> void:
	if selected_index < 0 or selected_index >= tray.size() or tray[selected_index] == null:
		return
	var shape := tray[selected_index]
	var size := shape.bounds()
	var max_origin := Vector2i(board.size - size.x, board.size - size.y)
	origin.x = clampi(origin.x, 0, maxi(max_origin.x, 0))
	origin.y = clampi(origin.y, 0, maxi(max_origin.y, 0))
	ghost_origin = origin
	ghost_valid = board.can_place(shape, origin)
	ghost_view.position = board_view.position + Vector2(origin) * BoardView.CELL
	ghost_view.modulate = Color(1.0, 1.0, 1.0, 0.85) if ghost_valid else Color(1.0, 0.55, 0.55, 0.75)
	board_view.set_preview(origin, shape, ghost_valid)
	if device == "pointer" and hud != null:
		hud.set_placement_hint(ghost_valid, pointer_dragging)


func _clear_ghost() -> void:
	ghost_view.visible = false
	ghost_view.clear_piece()
	board_view.clear_preview()
	if hud != null:
		_update_hint()


func _drop_selection() -> void:
	_cancel_drop_animation()
	if selected_index >= 0 and selected_index < tray.size() and tray[selected_index] != null:
		tray_view.show_piece(selected_index)
	_clear_ghost()
	selected_index = -1
	pointer_dragging = false
	active_pointer = -1
	if hud != null:
		hud.set_rotate_available(false)


func _cancel() -> void:
	if selected_index >= 0:
		_play_sound("invalid")
		_haptic(20)
	_drop_selection()


func _rotate_piece(index: int) -> void:
	if game_over or paused or settings_open or _drop_animating:
		return
	if index < 0 or index >= tray.size() or tray[index] == null:
		return
	tray[index] = tray[index].rotated()
	tray_view.set_pieces(tray)
	if selected_index >= 0:
		tray_view.hide_piece(selected_index)
		ghost_view.set_piece(tray[selected_index], BoardView.CELL, tray[selected_index].color)
		ghost_view.visible = true
		_set_ghost_origin(ghost_origin)
	_play_sound("select")
	_play_sound("whoosh", 1.08)
	_update_hint()


func _place() -> void:
	if game_over or paused:
		return
	if selected_index < 0 or selected_index >= tray.size() or tray[selected_index] == null:
		return
	var shape := tray[selected_index]
	var origin := ghost_origin
	if not board.can_place(shape, origin):
		return
	_take_undo_snapshot()
	if not board.place(shape, origin):
		return
	var dust_points: Array[Vector2] = []
	for cell in shape.cells:
		dust_points.append(board_view.cell_to_global(origin + cell))
	tray_view.clear_slot(selected_index)
	tray[selected_index] = null
	tray_view.show_piece(selected_index)
	_clear_ghost()
	selected_index = -1

	var placed_cells := shape.cell_count()
	var result := board.clear_lines()
	var line_count := int(result["line_count"])
	if tutorial_active:
		if tutorial_step == 1:
			_tutorial_on_first_place()
		elif tutorial_step == 2 and line_count > 0:
			_tutorial_on_line_clear()
	var field_powerups: Array = result.get("powerups", [])
	var board_empty := board.is_empty()
	var move := scoring.apply_move(placed_cells, line_count, board_empty)
	var piece_color := Palette.color_for(shape.color)
	fx.dust_global(dust_points, piece_color)
	_play_sound("place")
	if line_count > 0:
		_play_sound("clear", 1.0 + 0.08 * float(scoring.combo - 1))
		_play_sound("whoosh", 0.95 + 0.04 * float(line_count))
		if scoring.combo > 1:
			_play_sound("combo_up", 1.0 + 0.03 * float(mini(scoring.combo - 1, 6)))
		_haptic(20 + 10 * line_count)
	if board_empty:
		_play_sound("perfect")
		_play_sound("sparkle")
	board_view.refresh()
	if scoring.score > best_score:
		if not tutorial_active:
			best_score = scoring.score
			save_data["best_score"] = best_score
	hud.set_score(scoring.score)
	hud.set_best(best_score)
	hud.set_combo(scoring.combo, scoring.non_clear, scoring.current_grace())
	_check_difficulty()
	hud.show_gain(move)
	_sync_combo_audio()
	if line_count > 0:
		_fx_clear(result, shape.color, line_count, board_empty)
		if not field_powerups.is_empty():
			_resolve_field_entries(field_powerups)
		_check_powerup_milestone()
	_drain_powerup_queue()
	_refresh_powerup_status()
	_check_grid_growth()
	if tray.all(func(piece): return piece == null):
		_deal_tray()
		if not tutorial_active:
			hud.show_banner("NEW TRAY", Color(0.55, 0.85, 1.0))
			_play_sound("whoosh")
	_check_game_over()


func _fx_clear(result: Dictionary, color_index: int, line_count: int, board_empty: bool) -> void:
	var points: Array[Vector2] = []
	var center := Vector2.ZERO
	for cell in result["cells"]:
		var point := board_view.cell_to_global(cell)
		points.append(point)
		center += point
	if not points.is_empty():
		center /= float(points.size())
	var color := Palette.color_for(color_index)
	board_view.flash_lines(result["rows"], result["cols"], color)
	fx.flash(Color(0.70, 0.84, 1.0), 0.055 + 0.012 * float(line_count), 0.30)
	fx.ring_global(center, color, 24.0, 190.0 + 30.0 * float(line_count))
	fx.burst_global(points, color)
	var amount := 6.0 + float(line_count) * 2.0
	if board_empty:
		amount = 14.0
		fx.flash(Color(1.0, 0.88, 0.45), 0.14, 0.48)
		fx.ring_global(center, Color(1.0, 0.88, 0.45), 36.0, 320.0)
	fx.shake(amount)
	fx.pulse(board_view.cell_to_global(Vector2i(3, 3)), color)
	if _backdrop != null:
		_backdrop.pulse(0.22 + 0.06 * float(line_count))


func _check_powerup_milestone() -> void:
	var milestone := floori(float(scoring.lines_total) / float(POWERUP_LINE_STEP))
	var earned := false
	while _powerup_line_milestone < milestone:
		_powerup_line_milestone += 1
		_powerup_queue.append(_roll_powerup())
		earned = true
	if earned:
		_drain_powerup_queue()
	_refresh_powerup_status()


func _roll_powerup() -> StringName:
	return PowerupStock.FIELD_TYPES[generator.rng.randi_range(0, PowerupStock.FIELD_TYPES.size() - 1)]


func _drain_powerup_queue() -> void:
	var attached: Array[StringName] = []
	while not _powerup_queue.is_empty() and board.attachment_count() < MAX_ACTIVE_POWERUPS:
		var candidates: Array[Vector2i] = _attachment_candidates()
		if candidates.is_empty():
			break
		var kind: StringName = _powerup_queue.pop_front()
		var cell: Vector2i = candidates[generator.rng.randi_range(0, candidates.size() - 1)]
		if not _attach_field_powerup_at(kind, cell):
			_powerup_queue.push_front(kind)
			break
		attached.append(kind)
	if not attached.is_empty():
		board_view.refresh()
		var last: StringName = attached.back()
		hud.show_banner("%s ATTACHED - TAP IT" % powerups.label(last), PowerupStock.ACCENTS[last])


func _attachment_candidates() -> Array[Vector2i]:
	var candidates: Array[Vector2i] = []
	for y in board.size:
		for x in board.size:
			var pos := Vector2i(x, y)
			if board.get_cell(x, y) != 0 and board.attachment_at(pos) == &"":
				candidates.append(pos)
	return candidates


func _attach_field_powerup_at(kind: StringName, cell: Vector2i) -> bool:
	if board.attachment_count() >= MAX_ACTIVE_POWERUPS:
		return false
	if board.get_cell(cell.x, cell.y) == 0 or board.attachment_at(cell) != &"":
		return false
	if not board.attach_powerup(cell, kind):
		return false
	powerups.granted += 1
	board_view.refresh()
	fx.ring_global(board_view.cell_to_global(cell), PowerupStock.ACCENTS[kind], 10.0, 42.0)
	return true


func _refresh_powerup_status() -> void:
	if hud == null:
		return
	var until_next := POWERUP_LINE_STEP - (scoring.lines_total % POWERUP_LINE_STEP)
	hud.set_powerup_status(until_next, _powerup_queue.size(), board.attachment_count())


func _check_grid_growth() -> void:
	var target := board.size
	for i in GRID_STEPS.size():
		if scoring.score >= int(GRID_STEPS[i]):
			target = 9 + i
	if target <= board.size:
		return
	board.resize_grid(target)
	board_view.refresh()
	_layout()
	hud.set_grid(board.size)
	hud.show_banner("GRID %dx%d" % [board.size, board.size], Color(0.52, 0.90, 1.0))
	save_data["best_grid"] = maxi(int(save_data.get("best_grid", 8)), board.size)
	_play_sound("expand")
	_play_sound("sparkle")
	fx.flash(Color(0.55, 0.85, 1.0), 0.14, 0.55)
	fx.ring_global(board_view.cell_to_global(_center_cell()), Color(0.55, 0.90, 1.0), 30.0, 340.0)
	fx.shake(10.0)
	if _backdrop != null:
		_backdrop.pulse(0.55)
	_haptic(50)


func _check_difficulty() -> void:
	var target := 0
	for i in DIFFICULTY_STEPS.size():
		if scoring.score >= int(DIFFICULTY_STEPS[i]):
			target = i
	if target == difficulty_tier:
		return
	var rising := target > difficulty_tier
	difficulty_tier = target
	generator.set_difficulty(target)
	scoring.combo_grace_override = 1 if target >= 5 else -1
	if hud != null:
		hud.set_difficulty(target)
		if rising and target >= 3:
			hud.show_banner("PRESSURE %d" % target, Color(1.0, 0.62, 0.42))


func _center_cell() -> Vector2i:
	var half := floori(float(board.size) * 0.5)
	return Vector2i(half, half)


func _powerup_cells(kind: StringName, cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	match kind:
		&"bomb":
			for y in range(cell.y - 1, cell.y + 2):
				for x in range(cell.x - 1, cell.x + 2):
					if board.in_bounds(x, y):
						cells.append(Vector2i(x, y))
		&"beam":
			for y in range(cell.y - 1, cell.y + 2):
				if y < 0 or y >= board.size:
					continue
				for x in board.size:
					cells.append(Vector2i(x, y))
	return cells


func _take_undo_snapshot() -> void:
	_undo_state = {
		"board_cells": board.snapshot(),
		"board_size": board.size,
		"attachments": board.attachment_snapshot(),
		"tray": tray.duplicate(),
		"scoring": scoring.snapshot(),
		"used": powerups.used.duplicate(true),
		"granted": powerups.granted,
		"milestone": _powerup_line_milestone,
		"queue": _powerup_queue.duplicate(),
		"best": best_score,
	}
	if hud != null:
		hud.set_undo_available(true)


func _use_undo() -> void:
	if paused or game_over or settings_open or (hud != null and hud.is_modal_open()):
		return
	if tutorial_active and tutorial_step != 4:
		return
	if _undo_state.is_empty():
		_play_sound("invalid")
		hud.show_banner("NOTHING TO UNDO", Palette.PREVIEW_BAD)
		hud.set_undo_available(false)
		return
	var snapshot := _undo_state
	_undo_state = {}
	hud.set_undo_available(false)
	_drop_selection()
	var restored_size := int(snapshot["board_size"])
	if board.size != restored_size:
		board.resize_grid(restored_size)
	board.restore(snapshot["board_cells"])
	board.restore_attachments(snapshot.get("attachments", {}))
	var restored_tray: Array[PieceShape] = []
	for piece in snapshot["tray"]:
		restored_tray.append(piece)
	tray = restored_tray
	tray_view.set_pieces(tray)
	scoring.restore(snapshot["scoring"])
	powerups.used = snapshot["used"].duplicate(true)
	powerups.granted = int(snapshot["granted"])
	_powerup_line_milestone = int(snapshot["milestone"])
	_powerup_queue.clear()
	for queued in snapshot.get("queue", []):
		_powerup_queue.append(StringName(queued))
	best_score = int(snapshot["best"])
	_drain_powerup_queue()
	save_data["best_score"] = best_score
	board_view.refresh()
	hud.set_score(scoring.score)
	hud.set_best(best_score)
	hud.set_combo(scoring.combo, scoring.non_clear, scoring.current_grace())
	_check_difficulty()
	hud.set_grid(board.size)
	_refresh_powerup_status()
	hud.show_banner("UNDONE", Color(0.68, 0.66, 1.0))
	_sync_combo_audio()
	_layout()
	_play_sound("whoosh")
	_play_sound("sparkle")
	_haptic(30)
	_update_hint()
	if tutorial_active and tutorial_step == 4:
		_finish_tutorial(false)


func _check_game_over() -> void:
	if tutorial_active:
		return
	var remaining: Array[PieceShape] = []
	for piece in tray:
		if piece != null:
			remaining.append(piece)
	if remaining.is_empty():
		return
	if not board.any_move(remaining):
		if board.has_attachments():
			hud.show_banner("USE A MARKED BLOCK", Color(0.70, 1.0, 0.82))
			return
		_end_run()


func _trigger_field_powerup(cell: Vector2i) -> void:
	if game_over or paused or settings_open or (hud != null and hud.is_modal_open()):
		return
	var kind := board.attachment_at(cell)
	if kind == &"":
		return
	var color_index := board.get_cell(cell.x, cell.y)
	_drop_selection()
	_take_undo_snapshot()
	_resolve_field_entries([{"cell": cell, "kind": kind, "color": color_index}])
	_check_game_over()


func _trigger_first_field_powerup() -> void:
	if board.has_attachments() == false:
		_play_sound("invalid")
		return
	for y in board.size:
		for x in board.size:
			var cell := Vector2i(x, y)
			if board.attachment_at(cell) != &"":
				_trigger_field_powerup(cell)
				return


func _resolve_field_entries(entries: Array) -> void:
	var queue: Array = entries.duplicate()
	var triggered: Array[Dictionary] = []
	var cleared_points: Array[Vector2] = []
	var total_gained := 0
	var perfect_count := 0
	var guard := 0
	while not queue.is_empty() and guard < 64:
		guard += 1
		var entry: Dictionary = queue.pop_front()
		var kind := StringName(entry.get("kind", &""))
		if kind == &"":
			continue
		var cell := Vector2i(entry["cell"])
		var color_index := int(entry.get("color", 0))
		board.remove_attachment(cell)
		var targets := _field_powerup_cells(kind, cell, color_index)
		var cleared := 0
		for target in targets:
			if board.get_cell(target.x, target.y) == 0:
				continue
			var chained := board.attachment_at(target)
			if chained != &"":
				queue.append({"cell": target, "kind": chained, "color": board.get_cell(target.x, target.y)})
			board.set_cell(target.x, target.y, 0)
			cleared += 1
			cleared_points.append(board_view.cell_to_global(target))
		powerups.record_use(kind)
		triggered.append({"kind": kind, "cell": cell})
		if cleared > 0:
			var result := scoring.apply_powerup(cleared, board.is_empty())
			total_gained += int(result["gained"])
			if int(result["perfect"]) > 0:
				perfect_count += 1
	if triggered.is_empty():
		board_view.refresh()
		return
	board_view.refresh()
	if scoring.score > best_score:
		best_score = scoring.score
		save_data["best_score"] = best_score
	hud.set_score(scoring.score)
	hud.set_best(best_score)
	hud.set_combo(scoring.combo, scoring.non_clear, scoring.current_grace())
	_check_difficulty()
	if total_gained > 0:
		hud.show_gain({"gained": total_gained})
	_check_grid_growth()
	var last_kind := StringName(triggered.back()["kind"])
	var banner := "%s TRIGGERED" % powerups.label(last_kind)
	if triggered.size() > 1:
		banner = "FIELD CHAIN  x%d" % triggered.size()
	hud.show_banner(banner + ("  +%d" % total_gained if total_gained > 0 else ""), PowerupStock.ACCENTS[last_kind])
	_play_sound("powerup")
	_play_sound("sparkle")
	if perfect_count > 0:
		_play_sound("perfect")
	_haptic(45)
	var accent: Color = PowerupStock.ACCENTS[last_kind]
	for entry in triggered:
		fx.ring_global(board_view.cell_to_global(Vector2i(entry["cell"])), accent, 18.0, 190.0)
	fx.burst_global(cleared_points, accent)
	fx.flash(accent, 0.08, 0.30)
	fx.shake(8.0 + float(mini(triggered.size(), 4)) * 2.0)
	_drain_powerup_queue()
	_refresh_powerup_status()
	_update_hint()


func _field_powerup_cells(kind: StringName, cell: Vector2i, color_index: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	match kind:
		&"bomb", &"beam":
			return _powerup_cells(kind, cell)
		&"color":
			if color_index == 0:
				return cells
			for y in board.size:
				for x in board.size:
					if board.get_cell(x, y) == color_index:
						cells.append(Vector2i(x, y))
		&"cross":
			for x in board.size:
				cells.append(Vector2i(x, cell.y))
			for y in board.size:
				var target := Vector2i(cell.x, y)
				if not cells.has(target):
					cells.append(target)
		&"hammer":
			for y in range(cell.y, cell.y + 2):
				for x in range(cell.x, cell.x + 2):
					if board.in_bounds(x, y):
						cells.append(Vector2i(x, y))
	return cells


func _end_run() -> void:
	game_over = true
	_stop_combo_audio()
	_play_sound("game_over")
	best_score = maxi(best_score, scoring.score)
	_record_run_stats()
	hud.show_game_over(_run_stats_payload())


func _record_run_stats() -> void:
	if _run_recorded:
		return
	_run_recorded = true
	best_score = maxi(best_score, scoring.score)
	save_data["best_score"] = best_score
	save_data["best_combo"] = maxi(int(save_data.get("best_combo", 0)), scoring.best_combo)
	save_data["best_grid"] = maxi(int(save_data.get("best_grid", 8)), board.size)
	save_data["total_lines"] = int(save_data.get("total_lines", 0)) + scoring.lines_total
	save_data["total_runs"] = int(save_data.get("total_runs", 0)) + 1
	save_data["perfect_clears"] = int(save_data.get("perfect_clears", 0)) + scoring.perfects
	var used: Dictionary = save_data.get("powerups_used", {}).duplicate(true)
	for kind in PowerupStock.TYPES:
		used[String(kind)] = int(used.get(String(kind), 0)) + int(powerups.used.get(kind, 0))
	save_data["powerups_used"] = used
	save_data["powerups_earned"] = int(save_data.get("powerups_earned", 0)) + powerups.granted
	SaveData.save_game(save_data, save_path)


func toggle_pause() -> void:
	if tutorial_active or game_over or settings_open:
		return
	paused = not paused
	_play_sound("button")
	if paused:
		SaveData.save_game(save_data, save_path)
		_stop_combo_audio()
		_drop_selection()
		hud.set_settings(save_data)
		hud.show_pause()
	else:
		SaveData.save_game(save_data, save_path)
		hud.hide_panels()
		_sync_combo_audio()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and pause_on_focus_loss and not game_over and not paused:
		toggle_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if hud != null and hud.quit_dialog != null and hud.quit_dialog.visible:
			hud.quit_dialog.cancel()
			return
		if hud != null and hud.restart_dialog != null and hud.restart_dialog.visible:
			hud.restart_dialog.cancel()
			return
		if settings_open:
			if hud.settings != null and hud.settings.visible:
				hud.settings.close()
			return
		if game_over:
			_on_quit()
		else:
			toggle_pause()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		if paused and not settings_open and not game_over and event.is_action_pressed("pause"):
			toggle_pause()
			get_viewport().set_input_as_handled()
		elif not paused and not settings_open and not game_over and not (hud != null and hud.is_modal_open()):
			_on_pad_event(event)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadMotion:
		_on_pad_motion(event)
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if active_pointer == -1:
				_last_input("pointer")
				active_pointer = touch.index
				_pointer_down(touch.position)
		elif touch.index == active_pointer:
			active_pointer = -1
			_pointer_up(touch.position)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == active_pointer:
			_pointer_move(drag.position)
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mouse.button_index == MOUSE_BUTTON_RIGHT:
			if mouse.pressed:
				_last_input("pointer")
				if pointer_dragging and selected_index >= 0:
					_rotate_piece(selected_index)
					_update_ghost_at(mouse.position, 0.0 if active_pointer == -2 else GHOST_LIFT)
				else:
					var slot := tray_view.slot_at(mouse.position)
					if slot >= 0:
						_rotate_piece(slot)
			return
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				if active_pointer == -1:
					_last_input("pointer")
					active_pointer = -2
					_pointer_down(mouse.position)
			elif active_pointer == -2:
				active_pointer = -1
				_pointer_up(mouse.position)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if motion.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if active_pointer == -2 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			active_pointer = -1
		if active_pointer == -2:
			_pointer_move(motion.position)
		elif active_pointer == -1:
			_last_input("pointer")
			_pointer_hover(motion.position)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		_on_key_event(event as InputEventKey)


func _pointer_down(pos: Vector2) -> void:
	if game_over or paused or settings_open or _drop_animating or (hud != null and hud.is_modal_open()):
		return
	var field_cell := board_view.global_to_cell(pos)
	if board.in_bounds(field_cell.x, field_cell.y) and board.attachment_at(field_cell) != &"":
		_drop_selection()
		_trigger_field_powerup(field_cell)
		return
	last_pointer = pos
	tray_view.set_hover(-1)
	drag_start = pos
	drag_moved = false
	if selected_index >= 0:
		var cell := board_view.global_to_cell(pos)
		if cell.x >= 0 and cell.x < board.size and cell.y >= 0 and cell.y < board.size:
			var shape := tray[selected_index]
			var size := shape.bounds()
			var origin := cell - Vector2i(floori(float(size.x - 1) / 2.0), floori(float(size.y - 1) / 2.0))
			_set_ghost_origin(origin)
			if ghost_valid:
				_place()
			return
	var slot := tray_view.slot_at(pos)
	if slot >= 0:
		if selected_index == slot:
			_rotate_piece(slot)
			return
		pointer_dragging = tray[slot] != null
		select_piece(slot, pos)
		if tray[slot] == null:
			pointer_dragging = false
	elif selected_index >= 0 and tray_view.contains_shelf(pos):
		_cancel()


func _pointer_move(pos: Vector2) -> void:
	if selected_index < 0 or not pointer_dragging or _drop_animating:
		return
	last_pointer = pos
	tray_view.set_hover(-1)
	if drag_start.distance_to(pos) > 8.0:
		drag_moved = true
	var lift := 0.0 if active_pointer == -2 else GHOST_LIFT
	_update_ghost_at(pos, lift)


func _pointer_hover(pos: Vector2) -> void:
	last_pointer = pos
	if game_over or paused or settings_open or _drop_animating or (hud != null and hud.is_modal_open()):
		tray_view.set_hover(-1)
		return
	if selected_index >= 0:
		var cell := board_view.global_to_cell(pos)
		if cell.x >= 0 and cell.x < board.size and cell.y >= 0 and cell.y < board.size:
			tray_view.set_hover(-1)
			_update_ghost_at(pos, 0.0)
			return
	tray_view.set_hover(tray_view.slot_at(pos))


func _pointer_up(_pos: Vector2) -> void:
	tray_view.set_hover(-1)
	if not pointer_dragging or _drop_animating:
		return
	pointer_dragging = false
	if selected_index < 0:
		return
	if drag_moved:
		if ghost_valid:
			_begin_drop()
		else:
			_cancel()


func _begin_drop() -> void:
	if _drop_animating or selected_index < 0:
		return
	_drop_animating = true
	pointer_dragging = false
	if ghost_view == null or not ghost_view.visible:
		_finish_drop()
		return
	var target := board_view.position + Vector2(ghost_origin) * BoardView.CELL
	var duration := 0.0 if (fx != null and fx.reduced_motion) else 0.055
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(ghost_view, "position", target, duration)
	tween.tween_callback(_finish_drop)
	_drop_tween = tween


func _finish_drop() -> void:
	_drop_animating = false
	_drop_tween = null
	if not paused and not game_over and selected_index >= 0:
		_place()


func _cancel_drop_animation() -> void:
	if _drop_tween != null and _drop_tween.is_valid():
		_drop_tween.kill()
	_drop_tween = null
	_drop_animating = false


func _on_key_event(event: InputEventKey) -> void:
	if not event.pressed or event.echo:
		return
	_last_input("keyboard")
	_handle_command(event)


func _on_pad_event(event: InputEventJoypadButton) -> void:
	if not event.pressed:
		return
	_set_pad_device(event.device)
	_last_input("pad")
	_handle_command(event)


func _on_pad_motion(event: InputEventJoypadMotion) -> void:
	if absf(event.axis_value) < 0.35:
		return
	_set_pad_device(event.device)
	_last_input("pad")


func _handle_command(event: InputEvent) -> void:
	if settings_open or _drop_animating or (hud != null and hud.is_modal_open()):
		return
	if event.is_action_pressed("fullscreen"):
		_toggle_fullscreen()
		return
	if event.is_action_pressed("restart"):
		if not tutorial_active:
			_on_restart_requested()
		return
	if game_over:
		return
	if event.is_action_pressed("undo"):
		_use_undo()
		return
	if event.is_action_pressed("field_use"):
		_trigger_first_field_powerup()
		return
	if event.is_action_pressed("rotate"):
		if selected_index >= 0:
			_rotate_piece(selected_index)
		else:
			hud.show_banner("SELECT A PIECE TO ROTATE", Palette.TEXT_DIM)
			_play_sound("invalid")
		return
	if event.is_action_pressed("pause"):
		toggle_pause()
		return
	if event.is_action_pressed("cancel"):
		if selected_index >= 0:
			_cancel()
		else:
			toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("place"):
		if selected_index >= 0:
			if ghost_valid:
				_place()
		else:
			_select_slot(_focus_slot())
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("cycle_next"):
		_cycle(1)
		return
	if event.is_action_pressed("cycle_prev"):
		_cycle(-1)
		return
	if event.is_action_pressed("slot_1"):
		_select_slot(0)
	elif event.is_action_pressed("slot_2"):
		_select_slot(1)
	elif event.is_action_pressed("slot_3"):
		_select_slot(2)


func _set_pad_device(index: int) -> void:
	var next_type := Bindings.pad_type_for_device(index)
	var changed := index != pad_device or next_type != pad_type
	pad_device = index
	pad_type = next_type
	if changed and hud != null:
		hud.set_pad_type(pad_type)


func _on_joy_connection_changed(pad_index: int, connected: bool) -> void:
	if connected:
		_set_pad_device(pad_index)
		return
	if pad_index != pad_device:
		return
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		_set_pad_device(int(pads[0]))
	else:
		pad_device = -1


func _select_slot(index: int) -> void:
	if game_over or paused:
		return
	if index < 0 or index >= tray.size() or tray[index] == null:
		return
	select_piece(index, tray_view.piece_center_global(index))


func _focus_slot() -> int:
	if selected_index >= 0 and tray[selected_index] != null:
		return selected_index
	for i in tray.size():
		if tray[i] != null:
			return i
	return -1


func _cycle(direction: int) -> void:
	if game_over or paused or tray.is_empty():
		return
	var index := _focus_slot()
	if index < 0:
		return
	for i in tray.size():
		index = (index + direction + tray.size()) % tray.size()
		if tray[index] != null:
			_select_slot(index)
			return


func _nudge(direction: Vector2i) -> void:
	if game_over or paused or settings_open:
		return
	if selected_index < 0 or selected_index >= tray.size() or tray[selected_index] == null:
		return
	var shape := tray[selected_index]
	var size := shape.bounds()
	var min_origin := Vector2i.ZERO
	var max_origin := Vector2i(board.size - size.x, board.size - size.y)
	var target := ghost_origin + direction
	if target.x < min_origin.x or target.y < min_origin.y:
		return
	if target.x > max_origin.x or target.y > max_origin.y:
		return
	_set_ghost_origin(target)


func _last_input(device_name: String) -> void:
	if device == device_name:
		return
	device = device_name
	_update_hint()


func _update_hint() -> void:
	if hud == null:
		return
	hud.set_hint(device)


func _on_fullscreen(value: bool) -> void:
	save_data["fullscreen"] = value
	if OS.has_feature("mobile"):
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode as DisplayServer.WindowMode)
	hud.set_fullscreen(value)
	SaveData.save_game(save_data, save_path)


func _toggle_fullscreen() -> void:
	if OS.has_feature("mobile"):
		return
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_on_fullscreen(not full)


func _on_settings_pressed() -> void:
	settings_open = true
	hud.open_settings(save_data)


func _on_settings_closed() -> void:
	settings_open = false
	SaveData.save_game(save_data, save_path)
	if paused:
		hud.show_pause()


func _on_bindings_changed() -> void:
	save_data["bindings"] = Bindings.serialized()
	_update_hint()


func _sync_combo_audio() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio == null:
		return
	if scoring.combo > 0:
		audio.combo_set(scoring.combo)
	else:
		audio.combo_stop()


func _stop_combo_audio() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.combo_stop()


func _on_quit() -> void:
	if hud == null:
		return
	if hud.is_modal_open() and not game_over:
		return
	_play_sound("button")
	var message := "Your score, lines, and powerup use are saved. The current run will end."
	if _is_web():
		message += " On the web, Quit returns to the main menu. Close the tab to leave."
	hud.show_quit_confirm(message)


func _on_quit_confirmed() -> void:
	_stop_combo_audio()
	_record_run_stats()
	SaveData.save_game(save_data, save_path)
	if game_over:
		_quit_now()
		return
	paused = true
	hud.show_run_summary(_run_stats_payload())


func _on_summary_quit() -> void:
	SaveData.save_game(save_data, save_path)
	_quit_now()


func _quit_now() -> void:
	if _is_web():
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		get_tree().quit()


func _run_stats_payload() -> Dictionary:
	return {
		"score": scoring.score,
		"best": best_score,
		"lines": scoring.lines_total,
		"combo": scoring.best_combo,
		"grid": board.size,
	}


func _is_web() -> bool:
	return OS.has_feature("web") or OS.get_name() == "Web"


func _on_haptics(value: bool) -> void:
	save_data["haptics"] = value
	if not value and pad_device >= 0:
		Input.stop_joy_vibration(pad_device)


func _haptic(milliseconds: int) -> void:
	if not bool(save_data.get("haptics", true)):
		return
	Input.vibrate_handheld(milliseconds)
	if device == "pad" and Input.has_joy_vibration(pad_device):
		var strength := clampf(float(milliseconds) / 60.0, 0.15, 1.0)
		Input.start_joy_vibration(pad_device, strength * 0.4, strength, float(milliseconds) / 1000.0)


func _play_sound(sound_name: String, pitch: float = 1.0) -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null:
		audio.play(sound_name, pitch)


func _process(delta: float) -> void:
	if paused or game_over or settings_open or _drop_animating or (hud != null and hud.is_modal_open()):
		return
	_handle_movement(delta)


func _handle_movement(delta: float) -> void:
	var axis := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if axis.length() < 0.5:
		move_dir = Vector2i.ZERO
		move_repeat = 0.0
		return
	var direction := Vector2i.ZERO
	if absf(axis.x) > absf(axis.y):
		direction.x = 1 if axis.x > 0.0 else -1
	else:
		direction.y = 1 if axis.y > 0.0 else -1
	if direction == Vector2i.ZERO:
		return
	if selected_index >= 0:
		if direction != move_dir:
			move_dir = direction
			_nudge(direction)
			move_repeat = MOVE_REPEAT_DELAY
		else:
			move_repeat -= delta
			if move_repeat <= 0.0:
				_nudge(direction)
				move_repeat = MOVE_REPEAT_RATE
	else:
		if direction.x == 0:
			move_dir = Vector2i.ZERO
			return
		if direction != move_dir:
			move_dir = direction
			_cycle(direction.x)
			move_repeat = MOVE_REPEAT_DELAY
		else:
			move_repeat -= delta
			if move_repeat <= 0.0:
				_cycle(direction.x)
				move_repeat = MOVE_REPEAT_RATE


