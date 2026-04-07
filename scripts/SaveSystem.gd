extends Node
## Persistent local save (JSON) — tracks unlocked levels & stars.

const SAVE_PATH := "user://progress.save"

var data: Dictionary = {
	"unlocked": 1,
	"stars": {}, # { "1": 3, "2": 2 }
	"settings": { "sfx": true }
}

func _ready() -> void:
	load_game()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var txt := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		data.merge(parsed, true)

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()

func record_stars(level_id: int, stars: int) -> void:
	var key := str(level_id)
	var prev: int = int(data["stars"].get(key, 0))
	if stars > prev:
		data["stars"][key] = stars
	if stars > 0 and level_id + 1 > int(data["unlocked"]):
		data["unlocked"] = level_id + 1
	save_game()

func get_stars(level_id: int) -> int:
	return int(data["stars"].get(str(level_id), 0))
