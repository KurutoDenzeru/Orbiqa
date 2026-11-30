class_name Ruleset
extends Resource

## Tunable game rules. The later twist extends this class.

@export var points_per_cell: int = 1
@export var line_base: int = 10
@export var line_exponent: int = 2
@export var perfect_clear_bonus: int = 300
@export var combo_cap: int = 8
@export var combo_grace: int = 2
@export var powerup_points_per_cell: int = 4
