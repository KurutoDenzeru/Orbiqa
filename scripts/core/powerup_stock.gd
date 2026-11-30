class_name PowerupStock
extends RefCounted

## Field powerup definitions and per-run usage counts. No inventory or charges.

const TYPES: Array[StringName] = [&"bomb", &"beam", &"color"]
const FIELD_TYPES: Array[StringName] = TYPES

const LABELS := {
	&"bomb": "Bomb",
	&"beam": "Triple Beam",
	&"color": "Color Blast",
}
const ACCENTS := {
	&"bomb": Color(1.0, 0.52, 0.30),
	&"beam": Color(0.35, 0.82, 1.0),
	&"color": Color(1.0, 0.78, 0.18),
}

var used := {}
var granted := 0


func _init() -> void:
	reset()


func reset() -> void:
	used.clear()
	for kind in TYPES:
		used[kind] = 0
	granted = 0


func record_use(kind: StringName) -> void:
	if not used.has(kind):
		return
	used[kind] = int(used[kind]) + 1


func total_used() -> int:
	var total := 0
	for kind in TYPES:
		total += int(used.get(kind, 0))
	return total


func label(kind: StringName) -> String:
	return String(LABELS.get(kind, kind))
