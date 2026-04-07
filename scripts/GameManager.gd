extends Node
## Tracks current level + transitions.

var current_level: int = 1
const MAX_LEVEL := 3

func goto_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func goto_level(id: int) -> void:
	current_level = id
	get_tree().change_scene_to_file("res://scenes/Level.tscn")

func next_level() -> void:
	if current_level < MAX_LEVEL:
		goto_level(current_level + 1)
	else:
		goto_menu()
