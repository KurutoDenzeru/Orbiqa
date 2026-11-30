extends SceneTree

## Headless unit tests for the pure logic layer.

var failures := 0


func _init() -> void:
	_run_all()
	if failures > 0:
		print("TESTS FAILED: ", failures)
		quit(1)
	else:
		print("ALL TESTS PASSED")
		quit(0)


func check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: ", msg)
	else:
		failures += 1
		printerr("FAIL: ", msg)


func _line_h(length: int, color := 1) -> PieceShape:
	var cells: Array[Vector2i] = []
	for x in length:
		cells.append(Vector2i(x, 0))
	return PieceShape.make(StringName("test_h%d" % length), cells, 1.0, color)


func _line_v(length: int, color := 1) -> PieceShape:
	var cells: Array[Vector2i] = []
	for y in length:
		cells.append(Vector2i(0, y))
	return PieceShape.make(StringName("test_v%d" % length), cells, 1.0, color)


func _dot(color := 1) -> PieceShape:
	return PieceShape.make(&"test_dot", [Vector2i(0, 0)], 1.0, color)


func _fill_all_but_one(board: BoardModel) -> void:
	var dot := _dot(1)
	for y in BoardModel.SIZE:
		for x in BoardModel.SIZE:
			if y == 7 and x == 7:
				continue
			board.place(dot, Vector2i(x, y))


func _run_all() -> void:
	_test_board()
	_test_board_growth()
	_test_field_attachments()
	_test_intersection()
	_test_game_over()
	_test_scoring()
	_test_powerups()
	_test_combo_cap()
	_test_custom_rules()
	_test_ruleset_resource()
	_test_shape_catalog()
	_test_powerup_art()
	_test_bindings()
	_test_generator()
	_test_save()
	_test_save_corrupt()


func _test_board() -> void:
	var board := BoardModel.new()
	var domino := _line_h(2, 1)
	check(board.place(domino, Vector2i(0, 0)), "place valid domino")
	check(not board.place(domino, Vector2i(1, 0)), "reject overlapping placement")
	check(not board.place(domino, Vector2i(7, 0)), "reject out of bounds placement")
	check(board.filled_count() == 2, "two cells filled")
	for x in [0, 2, 4, 6]:
		board.place(_line_h(2, 1), Vector2i(x, 1))
	check(board.full_rows() == [1], "row 1 is full")
	var result := board.clear_lines()
	check(result["line_count"] == 1, "one line cleared")
	check(result["cleared_cells"] == 8, "eight cells cleared")
	check(board.filled_count() == 2, "row 1 gone, row 0 remains")


func _test_board_growth() -> void:
	var board := BoardModel.new()
	var dot := _dot(3)
	board.place(dot, Vector2i(0, 0))
	board.place(dot, Vector2i(7, 7))
	check(board.resize_grid(9), "grid expands to 9")
	check(board.size == 9 and board.get_cell(0, 0) == 3 and board.get_cell(7, 7) == 3, "grid keeps existing cells")
	board.place(dot, Vector2i(8, 8))
	check(board.get_cell(8, 8) == 3, "new grid cells accept pieces")
	check(board.resize_grid(10), "grid expands to 10")
	check(board.size == 10 and board.get_cell(8, 8) == 3, "grid keeps 9x9 cells at 10x10")
	board.reset(8)
	check(board.size == 8 and board.filled_count() == 0, "reset returns to 8x8")


func _test_field_attachments() -> void:
	var board := BoardModel.new()
	var dot := _dot(3)
	check(board.place(dot, Vector2i(0, 0)), "field attachment base cell placed")
	check(board.attach_powerup(Vector2i(0, 0), &"color"), "field powerup attaches to a filled cell")
	check(board.attachment_at(Vector2i(0, 0)) == &"color", "field powerup reads back")
	check(not board.attach_powerup(Vector2i(2, 2), &"bomb"), "field powerup refuses an empty cell")
	var copy := board.clone()
	check(copy.attachment_at(Vector2i(0, 0)) == &"color", "field attachment clones")
	for x in BoardModel.SIZE:
		if board.get_cell(x, 0) == 0:
			board.place(dot, Vector2i(x, 0))
	board.attach_powerup(Vector2i(1, 0), &"beam")
	var result := board.clear_lines()
	check(result["powerups"].size() == 2, "line clear reports attached field powerups")
	check(not board.has_attachments(), "line clear removes field attachments")
	board.place(dot, Vector2i(7, 7))
	board.attach_powerup(Vector2i(7, 7), &"bomb")
	board.resize_grid(9)
	check(board.attachment_at(Vector2i(7, 7)) == &"bomb", "grid growth keeps field attachments")


func _test_powerups() -> void:
	var defaults := SaveData.defaults()
	check(int(defaults.get("anti_aliasing", -1)) == 1, "anti-aliasing defaults on")
	check(int(defaults.get("sharpening", -1)) == 1, "sharpening defaults subtle")
	check(int(defaults.get("texture_filter", -1)) == 0, "textures default smooth")
	var stock := PowerupStock.new()
	check(PowerupStock.TYPES.size() == 3, "field powerups are bomb, beam, and color")
	check(PowerupStock.FIELD_TYPES.size() == 3, "field types match the powerup list")
	check(not PowerupStock.LABELS.has(&"rotate") and not PowerupStock.LABELS.has(&"clear"), "inventory-only powerups are gone")
	stock.record_use(&"bomb")
	check(stock.used[&"bomb"] == 1 and stock.total_used() == 1, "field powerup use is recorded")
	var line := _line_h(3, 2)
	var rotated := line.rotated()
	check(rotated.bounds() == Vector2i(1, 3), "pieces rotate clockwise")
	var s := Scoring.new()
	s.score = 120
	s.combo = 4
	var snap := s.snapshot()
	s.score = 0
	s.combo = 0
	s.restore(snap)
	check(s.score == 120 and s.combo == 4, "scoring snapshots restore")
	var result := s.apply_powerup(4, false)
	check(result["gained"] == 16 and s.score == 136, "powerup scoring uses cell value")
	result = s.apply_powerup(2, true)
	check(result["perfect"] == 300 and s.perfects == 1, "powerup perfect clear is counted")


func _test_intersection() -> void:
	var board := BoardModel.new()
	check(board.place(_line_v(4, 2), Vector2i(3, 0)), "vertical top placed")
	check(board.place(_line_v(4, 2), Vector2i(3, 4)), "vertical bottom placed")
	check(board.place(_line_h(3, 1), Vector2i(0, 0)), "left horizontal placed")
	check(board.place(_line_h(4, 1), Vector2i(4, 0)), "right horizontal placed")
	var result := board.clear_lines()
	check(result["line_count"] == 2, "row and column clear together")
	check(result["cleared_cells"] == 15, "intersection cell counted once")
	check(board.is_empty(), "board empty after clear")


func _test_game_over() -> void:
	var board := BoardModel.new()
	_fill_all_but_one(board)
	check(board.filled_count() == 63, "63 cells filled")
	var domino := _line_h(2, 1)
	var dot := _dot(1)
	check(not board.has_move(domino), "no move for domino on 63-cell board")
	check(board.has_move(dot), "dot still fits")
	check(not board.any_move([domino]), "any_move false with domino only")
	check(board.any_move([dot, domino]), "any_move true with dot present")
	var rotated_fit := BoardModel.new()
	for y in 8:
		for x in 8:
			rotated_fit.set_cell(x, y, 1)
	rotated_fit.set_cell(3, 7, 0)
	rotated_fit.set_cell(4, 7, 0)
	check(rotated_fit.has_move(_line_v(2, 1)), "fit checks consider rotated pieces")


func _test_scoring() -> void:
	var s := Scoring.new()
	var r := s.apply_move(4, 0, false)
	check(r["gained"] == 4 and s.score == 4 and s.combo == 0, "placement only scores cells")
	r = s.apply_move(1, 1, false)
	check(r["line_points"] == 10 and r["multiplier"] == 1 and r["gained"] == 11, "first clear scores 10x1 plus cells")
	check(s.combo == 1, "combo starts at 1")
	s.apply_move(3, 0, false)
	s.apply_move(3, 0, false)
	r = s.apply_move(1, 1, false)
	check(r["multiplier"] == 2 and r["gained"] == 21, "combo 2 doubles line points")
	check(s.combo == 2, "combo is 2")
	for i in 3:
		s.apply_move(2, 0, false)
	check(s.combo == 0, "combo resets after three non-clear placements")
	r = s.apply_move(1, 1, false)
	check(r["multiplier"] == 1 and r["gained"] == 11, "clear after reset is combo 1")
	var s2 := Scoring.new()
	s2.apply_move(1, 1, false)
	r = s2.apply_move(2, 2, true)
	check(r["line_points"] == 40 and r["multiplier"] == 2 and r["perfect"] == 300 and r["gained"] == 382, "combo 2, 2 lines, perfect clear")
	check(s2.score == 393, "total score 393")
	var s4 := Scoring.new()
	r = s4.apply_move(3, 3, false)
	check(r["line_points"] == 90, "3 lines score 10x3x3")
	check(s4.lines_total == 3, "lines tracked")


func _test_combo_cap() -> void:
	var s := Scoring.new()
	for i in 10:
		s.apply_move(1, 1, false)
	check(s.combo == 8, "combo caps at 8")
	var r := s.apply_move(1, 1, false)
	check(r["multiplier"] == 8 and r["gained"] == 81, "line points use cap multiplier")
	check(s.best_combo == 8, "best combo tracked")


func _test_custom_rules() -> void:
	var rules := Ruleset.new()
	rules.line_base = 20
	rules.line_exponent = 1
	rules.perfect_clear_bonus = 50
	rules.combo_cap = 3
	rules.combo_grace = 0
	var s := Scoring.new(rules)
	var r := s.apply_move(2, 2, false)
	check(r["line_points"] == 40 and r["multiplier"] == 1 and r["gained"] == 42, "custom rules line points and combo 1")
	s.apply_move(1, 0, false)
	check(s.combo == 0, "custom grace 0 resets after one non-clear")
	r = s.apply_move(1, 1, true)
	check(r["line_points"] == 20 and r["multiplier"] == 1 and r["perfect"] == 50 and r["gained"] == 71, "custom perfect clear bonus")
	var s2 := Scoring.new(rules)
	for i in 5:
		s2.apply_move(1, 1, false)
	check(s2.combo == 3, "custom combo cap 3")


func _test_ruleset_resource() -> void:
	var rules := load("res://resources/ruleset_standard.tres") as Ruleset
	check(rules != null, "standard ruleset loads")
	check(rules != null and rules.line_base == 10 and rules.combo_cap == 8 and rules.perfect_clear_bonus == 300, "standard ruleset values match the defaults")


func _test_shape_catalog() -> void:
	var shapes := ShapeLibrary.default_shapes()
	check(shapes.size() == 33, "catalog has 33 fixed orientations")
	var ids := {}
	var cells_ok := true
	for shape in shapes:
		ids[shape.id] = true
		var count := shape.cell_count()
		if count < 1 or count > 9:
			cells_ok = false
	check(ids.size() == 33, "catalog ids are unique")
	check(cells_ok, "catalog pieces have 1 to 9 cells")
	check(ids.has(&"single") and ids.has(&"line5_h") and ids.has(&"square3"), "catalog has the standard families")
	check(not ids.has(&"plus") and not ids.has(&"u5") and not ids.has(&"l5_a"), "catalog has no custom shapes")


func _test_powerup_art() -> void:
	var art_ok := true
	for kind in PowerupStock.TYPES:
		var texture := GameTextures.powerup_texture(kind)
		if texture == null or texture.get_width() < 32 or texture.get_height() < 32:
			art_ok = false
	check(art_ok, "field powerup artwork sprites load")
	var disco := GameTextures.field_powerup_texture(&"color")
	check(disco != null and disco.get_width() >= 32, "field color powerup uses the disco artwork")
	var badge := GameTextures.powerup_badge_texture()
	check(badge != null and badge.get_width() >= 32, "field powerup badge artwork loads")
	var glyph_ok := true
	for name in ["xbox_button_x", "xbox_button_y", "playstation_button_square", "playstation_button_triangle"]:
		var glyph := load("res://assets/art/prompts/%s.svg" % name) as Texture2D
		if glyph == null or glyph.get_width() < 32:
			glyph_ok = false
	check(glyph_ok, "controller face glyphs load")


func _test_bindings() -> void:
	Bindings.setup()
	Bindings.apply_defaults()
	check(Bindings.ACTIONS.size() == 17, "bindings define 17 actions")
	check(InputMap.has_action(&"undo"), "default undo action registers")
	check(InputMap.has_action(&"move_left") and InputMap.has_action(&"place"), "bindings register actions")
	check(InputMap.has_action(&"field_use"), "field powerup action registers")
	check(_has_joy_button(&"ui_accept", JOY_BUTTON_A), "controller A activates focused UI")
	check(_has_joy_button(&"ui_cancel", JOY_BUTTON_B), "controller B closes UI")
	var field_buttons: Array[int] = []
	for event in InputMap.action_get_events(&"field_use"):
		if event is InputEventJoypadButton:
			field_buttons.append(event.button_index)
	check(field_buttons.has(JOY_BUTTON_Y) and field_buttons.has(JOY_BUTTON_RIGHT_STICK), "field powerup accepts Y and right stick")
	var before := Bindings.describe(&"place")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_X
	Bindings.apply_event(&"place", key)
	var after := Bindings.describe(&"place")
	check(after.contains("X"), "rebind changes the keyboard event")
	check(after.contains("Pad"), "rebind keeps the pad event")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 0.8
	Bindings.apply_event(&"move_left", stick)
	var saved := Bindings.serialized()
	var axes: Array = saved["move_left"]["axes"]
	check(axes.size() == 1 and int(axes[0][0]) == JOY_AXIS_LEFT_X and is_equal_approx(float(axes[0][1]), 1.0), "stick rebind stores a normalized axis")
	check(Bindings.describe(&"move_left").contains("Stick Right"), "stick rebind updates the label")
	Bindings.apply_defaults()
	check(Bindings.describe(&"place").contains("Space"), "defaults restore place")
	var saved_data := {"bindings": {"place": {"keys": [KEY_K], "buttons": [], "axes": []}}}
	Bindings.load_from(saved_data)
	check(Bindings.describe(&"place").contains("K"), "saved bindings apply")
	Bindings.apply_defaults()
	check(before.contains("Pad"), "default description includes the pad")


func _test_generator() -> void:
	var g1 := PieceGenerator.new(42)
	var g2 := PieceGenerator.new(42)
	var tray1 := g1.next_tray()
	var tray2 := g2.next_tray()
	check(tray1.size() == 3 and tray2.size() == 3, "tray has three pieces")
	var same := true
	for i in 3:
		if tray1[i].id != tray2[i].id or tray1[i].color != tray2[i].color:
			same = false
	check(same, "same seed yields same tray")
	var other := PieceGenerator.new(99)
	check(_tray_signature(tray1) != _tray_signature(other.next_tray()), "different seeds deal a different tray")
	var colors_ok := true
	for shape in tray1:
		if shape.color < 1 or shape.color > PieceGenerator.PALETTE_SIZE:
			colors_ok = false
	check(colors_ok, "colors inside palette range")
	var board := BoardModel.new()
	_fill_all_but_one(board)
	for seed_value in 20:
		var g := PieceGenerator.new(1000 + seed_value)
		var tray := g.next_tray(board)
		check(board.any_move(tray), "tray %d keeps a fitting piece" % seed_value)


func _test_save_corrupt() -> void:
	var path := "user://test_bad.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	var loaded := SaveData.load_game(path)
	check(loaded["best_score"] == 0 and loaded["version"] == 1, "corrupt save returns defaults")
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{\"best_score\": 77}")
	file.close()
	loaded = SaveData.load_game(path)
	check(loaded["best_score"] == 77 and loaded["best_combo"] == 0, "partial save merges defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _tray_signature(tray: Array[PieceShape]) -> String:
	var parts: Array[String] = []
	for piece in tray:
		parts.append("%s:%d" % [piece.id, piece.color])
	return "|".join(parts)


func _test_save() -> void:
	var path := "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var loaded := SaveData.load_game(path)
	check(loaded["best_score"] == 0 and loaded["best_combo"] == 0, "defaults on missing file")
	check(not bool(loaded["fullscreen"]), "fullscreen defaults off")
	check(SaveData.save_game({"best_score": 123, "best_combo": 4}, path), "save returns true")
	loaded = SaveData.load_game(path)
	check(loaded["best_score"] == 123 and loaded["best_combo"] == 4, "saved values load back")
	check(SaveData.save_game({"best_score": 200}, path), "second save works")
	loaded = SaveData.load_game(path)
	check(loaded["best_score"] == 200 and loaded["best_combo"] == 4, "merge keeps other fields")
	var bindings := {"place": {"keys": [KEY_K], "buttons": [], "axes": []}}
	check(SaveData.save_game({"bindings": bindings}, path), "bindings save")
	loaded = SaveData.load_game(path)
	check(loaded["bindings"]["place"]["keys"][0] == KEY_K, "bindings load back")
	check(SaveData.save_game({"fullscreen": true}, path), "fullscreen saves")
	loaded = SaveData.load_game(path)
	check(bool(loaded["fullscreen"]), "fullscreen loads back")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _has_joy_button(action: StringName, button: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and event.button_index == button:
			return true
	return false
