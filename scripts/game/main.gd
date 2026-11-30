extends Node2D

## Entry point. Builds the game scene.

func _ready() -> void:
	var game := Game.new()
	add_child(game)
