extends SceneTree

## Headless integration test for the Game node wiring.

var frames := 0
var done := false


func _init() -> void:
	process_frame.connect(_on_frame)
	change_scene_to_file.call_deferred("res://scenes/game.tscn")


func _on_frame() -> void:
	frames += 1
	if frames < 30 or done:
		return
	var game := _game()
	if game == null:
		return
	done = true
	game.save_path = "user://test_game_save.json"
	game.save_data = SaveData.defaults()
	game.best_score = 0
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	_test_place(game)
	_test_refill(game)
	_test_restart(game)
	_test_restart_action(game)
	_test_mobile_dock(game)
	_test_tutorial(game)
	_test_slot_switch(game)
	_test_tap_selected_rotates(game)
	_test_free_rotation(game)
	_test_undo_with_selected_piece(game)
	_test_pause_drops_selection(game)
	_test_settings_roundtrip(game)
	_test_best_persists(game)
	_test_ghost_clamp(game)
	_test_game_over(game)
	_test_game_over_quit(game)
	_test_grid_growth(game)
	_test_field_acquire(game)
	_test_field_trigger(game)
	_test_field_line_trigger(game)
	_test_field_undo(game)
	_test_field_game_over(game)
	_test_powerup_queue(game)
	_test_powerup_shapes(game)
	_test_difficulty(game)
	_test_quit_confirm(game)
	_test_stats_persistence(game)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	quit()


func _game() -> Game:
	if current_scene == null:
		return null
	for child in current_scene.get_children():
		if child is Game:
			return child
	return null


func _dot(id: StringName) -> PieceShape:
	return PieceShape.make(id, [Vector2i(0, 0)], 1.0, 1)


func _test_place(game: Game) -> void:
	var dot := _dot(&"t_dot")
	for x in 7:
		game.board.place(dot, Vector2i(x, 0))
	var tray: Array[PieceShape] = [dot, null, null]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.selected_index = 0
	game.ghost_view.set_piece(dot, BoardView.CELL, dot.color)
	game._set_ghost_origin(Vector2i(7, 0))
	game._place()
	var cell := game.board.get_cell(0, 0)
	if cell != 0 or game.scoring.score != 311:
		printerr("FAIL place/clear score %d cell %d" % [game.scoring.score, cell])
	else:
		print("PASS place/clear score and board")


func _test_refill(game: Game) -> void:
	var dot := _dot(&"t_refill_dot")
	var tray: Array[PieceShape] = [dot, dot, dot]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	for slot in 3:
		game.selected_index = slot
		game.ghost_view.set_piece(dot, BoardView.CELL, dot.color)
		game._set_ghost_origin(Vector2i(slot * 2, 5))
		game._place()
	var refilled: bool = game.tray.size() == 3 and game.tray[0] != null and game.tray[1] != null and game.tray[2] != null
	if refilled:
		print("PASS tray refills after three placements")
	else:
		printerr("FAIL tray refill")


func _test_restart(game: Game) -> void:
	game.start_run()
	var reset_ok: bool = game.scoring.score == 0 and not game.game_over and not game.paused and game.tray.size() == 3
	if reset_ok:
		print("PASS restart resets the run")
	else:
		printerr("FAIL restart state score %d over %s paused %s tray %d" % [game.scoring.score, game.game_over, game.paused, game.tray.size()])


func _test_restart_action(game: Game) -> void:
	game.scoring.score = 99
	var event := InputEventAction.new()
	event.action = &"restart"
	event.pressed = true
	game._handle_command(event)
	var shown: bool = game.hud.restart_dialog.visible and game.scoring.score == 99
	if not shown:
		printerr("FAIL restart confirmation missing")
		return
	game.hud.restart_dialog.confirm()
	if game.scoring.score == 0 and not game.game_over and game.tray.size() == 3:
		print("PASS restart action asks first and then starts a new run")
	else:
		printerr("FAIL restart action score=%d over=%s tray=%d" % [game.scoring.score, game.game_over, game.tray.size()])


func _test_mobile_dock(game: Game) -> void:
	game.hud.set_mobile_options(true, true, false)
	game.hud._layout_mobile_dock(0.0, 540.0, 960.0)
	var right_handed: bool = game.hud.rotate_button.visible and game.hud.rotate_button.position.x > game.hud.undo_button.position.x
	var near_bottom: bool = game.hud.undo_button.position.y > 800.0 and game.hud.rotate_button.position.y > 800.0
	game.hud.set_mobile_options(true, true, true)
	game.hud._layout_mobile_dock(0.0, 540.0, 960.0)
	var left_handed: bool = game.hud.rotate_button.position.x < game.hud.undo_button.position.x
	if right_handed and near_bottom and left_handed:
		print("PASS mobile dock places Undo and Rotate near the thumbs")
	else:
		printerr("FAIL mobile dock right=%s bottom=%s left=%s" % [right_handed, near_bottom, left_handed])
	game.hud.set_mobile_options(true, true, false)
	game._layout()


func _test_tutorial(game: Game) -> void:
	game.start_tutorial()
	var setup_ok: bool = game.tutorial_active and game.tutorial_step == 1 and game.tray.size() == 1 and game.board.filled_count() == 0
	game.select_piece(0)
	game._set_ghost_origin(Vector2i(0, 0))
	game._place()
	var first_ok: bool = game.tutorial_step == 2 and game.board.filled_count() == 4
	game._setup_tutorial_rotate()
	game.tray[0] = game.tray[0].rotated()
	game.tray_view.set_pieces(game.tray)
	game.select_piece(0)
	game._set_ghost_origin(Vector2i(5, 7))
	game._place()
	var clear_ok: bool = game.tutorial_step == 3 and game.scoring.lines_total == 1
	game._show_tutorial_powerups()
	var gallery_ok := game.hud.is_modal_open()
	for _i in 4:
		game.hud.tutorial._next_powerup()
	var held := game.tutorial_step == 3
	game.hud.tutorial._next_powerup()
	var undo_ready: bool = game.tutorial_step == 4 and not game.hud.undo_button.disabled
	game._use_undo()
	var done_ok: bool = not game.tutorial_active and bool(game.save_data.get("tutorial_seen", false))
	game._tutorial_finish_pending = false
	if setup_ok and first_ok and clear_ok and gallery_ok and held and undo_ready and done_ok:
		print("PASS tutorial places, rotates, clears, shows powerups one by one, and undoes")
	else:
		printerr("FAIL tutorial setup=%s first=%s clear=%s gallery=%s held=%s undo=%s done=%s" % [setup_ok, first_ok, clear_ok, gallery_ok, held, undo_ready, done_ok])


func _test_slot_switch(game: Game) -> void:
	var dot := _dot(&"t_switch_dot")
	var tray: Array[PieceShape] = [dot, dot, dot]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.select_piece(0)
	game.select_piece(1)
	var ok: bool = game.tray_view.views[0].visible and not game.tray_view.views[1].visible
	if ok:
		print("PASS slot switch restores the old tray piece")
	else:
		printerr("FAIL slot switch old=%s new=%s" % [game.tray_view.views[0].visible, game.tray_view.views[1].visible])
	game._drop_selection()


func _test_tap_selected_rotates(game: Game) -> void:
	game.start_run()
	var line := PieceShape.make(&"t_tap_rotate", [Vector2i(0, 0), Vector2i(1, 0)], 1.0, 2)
	var tray: Array[PieceShape] = [line, null, null]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.select_piece(0)
	game._pointer_down(game.tray_view.piece_center_global(0))
	var bounds := game.tray[0].bounds() if game.tray[0] != null else Vector2i.ZERO
	if game.selected_index == 0 and bounds == Vector2i(1, 2):
		print("PASS tapping the selected tray piece rotates it")
	else:
		printerr("FAIL tap rotate selected=%d bounds=%s" % [game.selected_index, bounds])
	game._drop_selection()


func _test_free_rotation(game: Game) -> void:
	game.start_run()
	var line := PieceShape.make(&"t_free_rotate", [Vector2i(0, 0), Vector2i(1, 0)], 1.0, 3)
	var tray: Array[PieceShape] = [line, null, null]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.select_piece(0)
	var event := InputEventAction.new()
	event.action = &"rotate"
	event.pressed = true
	game._handle_command(event)
	var bounds := game.tray[0].bounds() if game.tray[0] != null else Vector2i.ZERO
	if bounds == Vector2i(1, 2) and game.selected_index == 0:
		print("PASS keyboard rotation turns the selected piece")
	else:
		printerr("FAIL free rotation bounds=%s selected=%d" % [bounds, game.selected_index])
	game._drop_selection()


func _test_undo_with_selected_piece(game: Game) -> void:
	game.start_run()
	var dot := _dot(&"t_undo_seed")
	var tray: Array[PieceShape] = [dot, null, null]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.select_piece(0)
	game._set_ghost_origin(Vector2i(0, 0))
	game._place()
	var tshape := ShapeLibrary.from_rows(&"t4_1", ["XXX", ".X."], 0.9).duplicate_for_color(3)
	game.tray = [tshape, null, null]
	game.tray_view.set_pieces(game.tray)
	game.select_piece(0)
	game._rotate_piece(0)
	game._use_undo()
	var ok: bool = game.board.filled_count() == 0 and game.selected_index == -1
	ok = ok and not game.ghost_view.visible and game.tray[0] == dot
	if ok:
		print("PASS undo drops the active rotated piece")
	else:
		printerr("FAIL undo selected=%d ghost=%s tray=%s" % [game.selected_index, game.ghost_view.visible, game.tray[0]])
	game.start_run()


func _test_pause_drops_selection(game: Game) -> void:
	var dot := _dot(&"t_pause_dot")
	var tray: Array[PieceShape] = [dot, null, null]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.selected_index = 0
	game.pointer_dragging = true
	game.active_pointer = 0
	game.toggle_pause()
	var ok: bool = game.paused and game.selected_index == -1 and not game.pointer_dragging and game.active_pointer == -1
	if ok:
		print("PASS pause drops the active selection")
	else:
		printerr("FAIL pause state paused=%s selected=%d dragging=%s pointer=%d" % [game.paused, game.selected_index, game.pointer_dragging, game.active_pointer])
	var score_before := game.scoring.score
	game.selected_index = 0
	game._place()
	if game.scoring.score == score_before:
		print("PASS pause blocks placement")
	else:
		printerr("FAIL pause allowed placement")
	game.selected_index = -1
	game.toggle_pause()


func _test_settings_roundtrip(game: Game) -> void:
	game.toggle_pause()
	game._on_settings_pressed()
	var opened: bool = game.settings_open and game.hud.settings.visible and not game.hud.pause_overlay.visible
	game.hud.settings.close()
	var closed: bool = not game.settings_open and game.hud.pause_overlay.visible and game.hud.pause_button.focus_mode == Control.FOCUS_ALL
	if opened and closed:
		print("PASS settings open and close restores pause")
	else:
		printerr("FAIL settings opened=%s closed=%s pause=%s focus=%d" % [opened, closed, game.hud.pause_overlay.visible, game.hud.pause_button.focus_mode])
	game.toggle_pause()


func _test_best_persists(game: Game) -> void:
	var loaded := SaveData.load_game(game.save_path)
	var best := int(loaded.get("best_score", 0))
	if best >= 311:
		print("PASS best score persists on resume")
	else:
		printerr("FAIL best score persisted %d" % best)


func _test_ghost_clamp(game: Game) -> void:
	game.board.reset()
	var cells: Array[Vector2i] = []
	for y in 3:
		for x in 3:
			cells.append(Vector2i(x, y))
	var big := PieceShape.make(&"t_square3", cells, 1.0, 2)
	var tray: Array[PieceShape] = [big, null, null]
	game.tray = tray
	game.tray_view.set_pieces(tray)
	game.selected_index = 0
	game.ghost_view.set_piece(big, BoardView.CELL, big.color)
	game._set_ghost_origin(Vector2i(7, 7))
	var expected := Vector2i(5, 5)
	if game.ghost_origin == expected and game.ghost_valid:
		print("PASS ghost clamps to the board")
	else:
		printerr("FAIL ghost origin=%s valid=%s" % [game.ghost_origin, game.ghost_valid])
	game._drop_selection()


func _test_game_over(game: Game) -> void:
	game.board.reset()
	var dot := _dot(&"t_dot2")
	for y in 8:
		for x in 8:
			if y == 7 and x == 7:
				continue
			game.board.place(dot, Vector2i(x, y))
	var big := PieceShape.make(&"t_big", [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)], 1.0, 1)
	var tray2: Array[PieceShape] = [big, big, big]
	game.tray = tray2
	game._check_game_over()
	if game.game_over:
		print("PASS game over triggers")
	else:
		printerr("FAIL game over not triggered")



func _test_game_over_quit(game: Game) -> void:
	game.start_run()
	game.game_over = true
	game.hud.show_game_over({"score": 10, "best": 10, "lines": 1, "combo": 1, "grid": 8})
	game._on_quit()
	var opened: bool = game.hud.quit_dialog.visible
	game.hud.quit_dialog.cancel()
	if opened:
		print("PASS game-over Quit opens confirmation")
	else:
		printerr("FAIL game-over Quit did not open confirmation")
	game.start_run()


func _test_grid_growth(game: Game) -> void:
	game.start_run()
	var dot := _dot(&"t_grow_dot")
	game.board.place(dot, Vector2i(0, 0))
	game.scoring.score = 1500
	game._check_grid_growth()
	var nine_ok: bool = game.board.size == 9 and game.board.get_cell(0, 0) != 0
	game.scoring.score = 5000
	game._check_grid_growth()
	var ten_ok: bool = game.board.size == 10 and game.board.get_cell(0, 0) != 0
	if nine_ok and ten_ok:
		print("PASS grid grows from 8 to 10 and preserves cells")
	else:
		printerr("FAIL grid growth size=%d cell=%d" % [game.board.size, game.board.get_cell(0, 0)])
	game.start_run()


func _test_field_acquire(game: Game) -> void:
	game.start_run()
	game.board.place(_dot(&"t_field_dot"), Vector2i(0, 0))
	game.scoring.lines_total = 5
	game._check_powerup_milestone()
	var cell := Vector2i(0, 0)
	var icon_index := cell.y * game.board.size + cell.x
	var ok: bool = game.board.has_attachments() and game.board.attachment_at(cell) != &""
	ok = ok and game.powerups.granted == 1
	ok = ok and game.board_view.powerup_icons[icon_index].visible
	var field_event := InputEventAction.new()
	field_event.action = &"field_use"
	field_event.pressed = true
	game._handle_command(field_event)
	ok = ok and not game.board.has_attachments() and game.scoring.score > 0
	if ok:
		print("PASS a five-line milestone attaches and F triggers a field powerup")
	else:
		printerr("FAIL field acquire attached=%s granted=%d" % [game.board.has_attachments(), game.powerups.granted])


func _test_field_trigger(game: Game) -> void:
	game.start_run()
	var red := _dot(&"t_field_red")
	var blue := PieceShape.make(&"t_field_blue", [Vector2i.ZERO], 1.0, 2)
	game.board.place(red, Vector2i(0, 0))
	game.board.place(red, Vector2i(1, 0))
	game.board.place(red, Vector2i(2, 0))
	game.board.place(blue, Vector2i(0, 1))
	game.board.attach_powerup(Vector2i(0, 0), &"color")
	game.board_view.refresh()
	var icon_index := 0
	var visible_before := game.board_view.powerup_icons[icon_index].visible
	game._pointer_down(game.board_view.cell_to_global(Vector2i(0, 0)))
	var ok: bool = visible_before
	ok = ok and game.board.filled_count() == 1 and game.board.get_cell(0, 1) != 0
	ok = ok and not game.board.has_attachments() and game.scoring.score > 0
	ok = ok and game.powerups.used[&"color"] == 1
	if ok:
		print("PASS tapping a disco field block clears its color")
	else:
		printerr("FAIL field trigger filled=%d score=%d used=%d" % [game.board.filled_count(), game.scoring.score, game.powerups.used[&"color"]])


func _test_field_line_trigger(game: Game) -> void:
	game.start_run()
	var dot := _dot(&"t_field_line")
	for x in game.board.size:
		game.board.place(dot, Vector2i(x, 0))
	game.board.place(dot, Vector2i(1, 1))
	game.board.place(dot, Vector2i(2, 2))
	game.board.attach_powerup(Vector2i(0, 0), &"bomb")
	game.board_view.refresh()
	var result := game.board.clear_lines()
	game._resolve_field_entries(result["powerups"])
	var ok: bool = result["powerups"].size() == 1
	ok = ok and game.board.get_cell(1, 1) == 0 and game.board.get_cell(2, 2) != 0
	if ok:
		print("PASS a line clear triggers an attached bomb")
	else:
		printerr("FAIL field line trigger powerups=%d center=%d outside=%d" % [result["powerups"].size(), game.board.get_cell(1, 1), game.board.get_cell(2, 2)])


func _test_field_undo(game: Game) -> void:
	game.start_run()
	game.board.place(_dot(&"t_field_undo"), Vector2i(0, 0))
	game.board.attach_powerup(Vector2i(0, 0), &"color")
	game.board_view.refresh()
	game._trigger_field_powerup(Vector2i(0, 0))
	var undo_enabled := not game.hud.undo_button.disabled
	var focus_ok := game.hud.undo_button.focus_mode == Control.FOCUS_NONE
	game._use_undo()
	var ok: bool = undo_enabled and focus_ok and game.board.attachment_at(Vector2i(0, 0)) == &"color"
	ok = ok and game.scoring.score == 0 and game._undo_state.is_empty()
	ok = ok and game.hud.undo_button.disabled
	if ok:
		print("PASS default undo restores an attached field powerup")
	else:
		printerr("FAIL field undo attached=%s score=%d enabled=%s" % [game.board.attachment_at(Vector2i(0, 0)), game.scoring.score, undo_enabled])


func _test_field_game_over(game: Game) -> void:
	game.start_run()
	var dot := _dot(&"t_field_over")
	for y in 8:
		for x in 8:
			if y == 7 and x == 7:
				continue
			game.board.place(dot, Vector2i(x, y))
	game.board.attach_powerup(Vector2i(0, 0), &"bomb")
	var big := PieceShape.make(&"t_field_big", [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)], 1.0, 1)
	var tray: Array[PieceShape] = [big, big, big]
	game.tray = tray
	game._check_game_over()
	var kept_alive := not game.game_over and game.board.has_attachments()
	game.board.remove_attachment(Vector2i(0, 0))
	game._check_game_over()
	var ended := game.game_over
	if kept_alive and ended:
		print("PASS a field powerup prevents an early game over")
	else:
		printerr("FAIL field game over kept=%s ended=%s" % [kept_alive, ended])
	game.start_run()



func _test_powerup_queue(game: Game) -> void:
	game.start_run()
	var dot := _dot(&"t_queue_dot")
	for i in 4:
		var cell := Vector2i(i, 0)
		game.board.place(dot, cell)
		game.board.attach_powerup(cell, &"bomb")
	game.scoring.lines_total = 3
	game._check_powerup_milestone()
	var queued_at_cap: bool = game._powerup_queue.size() == 1 and game.board.attachment_count() == 4
	game.board.remove_attachment(Vector2i(0, 0))
	game._drain_powerup_queue()
	var drained: bool = game._powerup_queue.is_empty() and game.board.attachment_count() == 4
	game.start_run()
	game.scoring.lines_total = 3
	game._check_powerup_milestone()
	var queued_empty: bool = game._powerup_queue.size() == 1
	game.board.place(dot, Vector2i(0, 0))
	game._drain_powerup_queue()
	var attached_later: bool = game._powerup_queue.is_empty() and game.board.attachment_count() == 1
	if queued_at_cap and drained and queued_empty and attached_later:
		print("PASS powerup queue survives the four-token cap and empty boards")
	else:
		printerr("FAIL powerup queue cap=%s drained=%s empty=%s later=%s" % [queued_at_cap, drained, queued_empty, attached_later])


func _test_powerup_shapes(game: Game) -> void:
	game.start_run()
	var cross_cells: Array[Vector2i] = game._field_powerup_cells(&"cross", Vector2i(3, 3), 0)
	var hammer_cells: Array[Vector2i] = game._field_powerup_cells(&"hammer", Vector2i(3, 3), 0)
	if cross_cells.size() == 15 and hammer_cells.size() == 4:
		print("PASS cross and hammer powerups report their cells")
	else:
		printerr("FAIL powerup shapes cross=%d hammer=%d" % [cross_cells.size(), hammer_cells.size()])


func _test_difficulty(game: Game) -> void:
	game.start_run()
	game.scoring.score = 8000
	game._check_difficulty()
	var mid: bool = game.difficulty_tier == 3 and game.generator.difficulty_tier == 3
	game.scoring.score = 18000
	game._check_difficulty()
	var high: bool = game.difficulty_tier == 5 and game.scoring.combo_grace_override == 1
	game.scoring.score = 0
	game._check_difficulty()
	var normal: bool = game.difficulty_tier == 0 and game.scoring.combo_grace_override == -1
	if mid and high and normal:
		print("PASS difficulty tiers and combo pressure apply")
	else:
		printerr("FAIL difficulty mid=%s high=%s normal=%s" % [mid, high, normal])


func _test_quit_confirm(game: Game) -> void:
	game.start_run()
	game._on_quit()
	var opened: bool = game.hud.quit_dialog.visible
	game.hud.quit_dialog.cancel()
	var closed: bool = not game.hud.quit_dialog.visible
	if opened and closed:
		print("PASS quit asks before ending a run")
	else:
		printerr("FAIL quit confirm opened=%s closed=%s" % [opened, closed])


func _test_stats_persistence(game: Game) -> void:
	game.start_run()
	game.save_data = SaveData.defaults()
	game.scoring.lines_total = 7
	game.scoring.best_combo = 5
	game.scoring.perfects = 2
	game.powerups.used[&"bomb"] = 2
	game.powerups.granted = 3
	game.board.resize_grid(9)
	game._record_run_stats()
	var saved := SaveData.load_game(game.save_path)
	var used: Dictionary = saved.get("powerups_used", {})
	var ok: bool = int(saved.get("total_lines", 0)) == 7
	ok = ok and int(saved.get("best_combo", 0)) == 5
	ok = ok and int(saved.get("best_grid", 8)) == 9
	ok = ok and int(saved.get("perfect_clears", 0)) == 2
	ok = ok and int(used.get("bomb", 0)) == 2
	ok = ok and int(saved.get("powerups_earned", 0)) == 3
	if ok:
		print("PASS run statistics persist")
	else:
		printerr("FAIL statistics save %s" % saved)
	game.start_run()