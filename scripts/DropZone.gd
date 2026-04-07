extends Area2D
class_name DropZone
## Counts blocks resting inside the polygon.

@export var rect_size: Vector2 = Vector2(420, 80)
var visual: ColorRect

func _ready() -> void:
	monitoring = true
	var shape := RectangleShape2D.new()
	shape.size = rect_size
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)

	visual = ColorRect.new()
	visual.color = Color(0.2, 1.0, 0.4, 0.25)
	visual.size = rect_size
	visual.position = -rect_size * 0.5
	add_child(visual)

	# Pulsing border feedback
	var tw := create_tween().set_loops()
	tw.tween_property(visual, "modulate:a", 0.6, 0.8)
	tw.tween_property(visual, "modulate:a", 1.0, 0.8)

func set_rect(size: Vector2) -> void:
	rect_size = size
	if get_child_count() > 0:
		var col := get_child(0) as CollisionShape2D
		(col.shape as RectangleShape2D).size = size
		visual.size = size
		visual.position = -size * 0.5

func count_inside() -> int:
	var n := 0
	for b in get_overlapping_bodies():
		if b is Block:
			n += 1
	return n
