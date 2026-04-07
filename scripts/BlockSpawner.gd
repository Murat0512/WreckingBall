extends Node2D
class_name BlockSpawner
## Spawns stacks/structures of physics blocks connected by PinJoint2D.

const BlockScript = preload("res://scripts/Block.gd")

@export var origin: Vector2 = Vector2(640, 560)
@export var block_size: Vector2 = Vector2(60, 60)
@export var spacing: float = 0.0

var blocks: Array[Block] = []

func clear() -> void:
	for b in blocks:
		if is_instance_valid(b):
			b.queue_free()
	blocks.clear()

# --- Public structure builders ---

func spawn_tower(height: int, color: Color = Color(0.78, 0.55, 0.32)) -> void:
	clear()
	var step := block_size.y + spacing
	var prev: Block = null
	for i in height:
		var b := _make_block(origin + Vector2(0, -i * step), color)
		add_child(b)
		blocks.append(b)
		if prev:
			_join(prev, b, Vector2(0, -block_size.y * 0.5))
		prev = b

func spawn_wall(width: int, height: int, color: Color = Color(0.7, 0.7, 0.78)) -> void:
	clear()
	var step := block_size.y + spacing
	var stepx := block_size.x + spacing
	var grid: Array = []
	for y in height:
		var row: Array = []
		for x in width:
			var pos := origin + Vector2((x - width * 0.5 + 0.5) * stepx, -y * step)
			var b := _make_block(pos, color)
			add_child(b)
			blocks.append(b)
			row.append(b)
		grid.append(row)
	# Join horizontally + vertically
	for y in height:
		for x in width:
			var b: Block = grid[y][x]
			if x + 1 < width:
				_join(b, grid[y][x + 1], Vector2(block_size.x * 0.5, 0))
			if y + 1 < height:
				_join(b, grid[y + 1][x], Vector2(0, -block_size.y * 0.5))

func spawn_bridge(span: int, color: Color = Color(0.55, 0.4, 0.25)) -> void:
	clear()
	var stepx := block_size.x + spacing
	var prev: Block = null
	for x in span:
		var pos := origin + Vector2((x - span * 0.5 + 0.5) * stepx, -block_size.y)
		var b := _make_block(pos, color)
		add_child(b)
		blocks.append(b)
		if prev:
			_join(prev, b, Vector2(block_size.x * 0.5, 0))
		# Lock the two ends to the world
		if x == 0 or x == span - 1:
			b.freeze = true
		prev = b

# --- Internals ---

func _make_block(pos: Vector2, color: Color) -> Block:
	var b: Block = BlockScript.new()
	b.position = pos
	b.block_size = block_size
	b.block_color = color
	return b

func _join(a: Block, b: Block, local_offset: Vector2) -> void:
	var j := PinJoint2D.new()
	j.node_a = a.get_path()
	j.node_b = b.get_path()
	j.softness = 0.5
	j.bias = 0.3
	j.position = local_offset
	a.add_child(j)
