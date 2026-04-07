extends Node
## Reads JSON level definitions and configures the BlockSpawner.

static func load_level(id: int) -> Dictionary:
	var path := "res://levels/level_%d.json" % id
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var txt := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}

static func material_color(mat: String) -> Color:
	match mat:
		"wood": return Color(0.78, 0.55, 0.32)
		"stone": return Color(0.65, 0.65, 0.7)
		"brick": return Color(0.74, 0.32, 0.22)
		_: return Color(0.8, 0.8, 0.8)

static func build(spawner: BlockSpawner, data: Dictionary) -> void:
	var t: String = data.get("type", "tower")
	var mat: String = data.get("material", "wood")
	var col := material_color(mat)
	match t:
		"tower":
			spawner.spawn_tower(int(data.get("height", 6)), col)
		"wall":
			spawner.spawn_wall(int(data.get("width", 4)), int(data.get("height", 4)), col)
		"bridge":
			spawner.spawn_bridge(int(data.get("span", 7)), col)
