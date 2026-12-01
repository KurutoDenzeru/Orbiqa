class_name Scoring
extends RefCounted

## Turn placements, clears, and combos into score. Pure logic, no nodes.

var rules: Ruleset
var score: int = 0
var combo: int = 0
var non_clear: int = 0
var best_combo: int = 0
var lines_total: int = 0
var pieces_placed: int = 0
var perfects: int = 0
var combo_grace_override := -1


func _init(p_rules: Ruleset = null) -> void:
	rules = p_rules if p_rules != null else Ruleset.new()


func reset() -> void:
	score = 0
	combo = 0
	non_clear = 0
	best_combo = 0
	lines_total = 0
	pieces_placed = 0
	perfects = 0


func apply_move(placed_cells: int, line_count: int, board_empty: bool) -> Dictionary:
	var line_points := 0
	var multiplier := 1
	var perfect := 0
	var grace := current_grace()
	if line_count > 0:
		if combo > 0 and non_clear <= grace:
			combo = mini(combo + 1, rules.combo_cap)
		else:
			combo = 1
		non_clear = 0
		line_points = int(round(rules.line_base * pow(float(line_count), float(rules.line_exponent))))
		multiplier = combo
		if board_empty:
			perfect = rules.perfect_clear_bonus
			perfects += 1
		best_combo = maxi(best_combo, combo)
		lines_total += line_count
	else:
		non_clear += 1
		if non_clear > grace:
			combo = 0
	var gained := placed_cells * rules.points_per_cell + line_points * multiplier + perfect
	score += gained
	pieces_placed += 1
	return {
		"gained": gained,
		"placed_cells": placed_cells,
		"line_points": line_points,
		"multiplier": multiplier,
		"perfect": perfect,
		"combo": combo,
	}


func apply_powerup(cells_cleared: int, board_empty: bool) -> Dictionary:
	var perfect := 0
	if board_empty and cells_cleared > 0:
		perfect = rules.perfect_clear_bonus
		perfects += 1
	var gained := cells_cleared * rules.powerup_points_per_cell + perfect
	score += gained
	return {
		"gained": gained,
		"cleared_cells": cells_cleared,
		"perfect": perfect,
	}


func current_grace() -> int:
	return combo_grace_override if combo_grace_override >= 0 else rules.combo_grace


func snapshot() -> Dictionary:
	return {
		"score": score,
		"combo": combo,
		"non_clear": non_clear,
		"best_combo": best_combo,
		"lines_total": lines_total,
		"pieces_placed": pieces_placed,
		"perfects": perfects,
	}


func restore(snapshot_data: Dictionary) -> void:
	score = int(snapshot_data.get("score", 0))
	combo = int(snapshot_data.get("combo", 0))
	non_clear = int(snapshot_data.get("non_clear", 0))
	best_combo = int(snapshot_data.get("best_combo", 0))
	lines_total = int(snapshot_data.get("lines_total", 0))
	pieces_placed = int(snapshot_data.get("pieces_placed", 0))
	perfects = int(snapshot_data.get("perfects", 0))
