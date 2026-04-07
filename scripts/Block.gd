extends RigidBody2D
class_name Block
## A single structural block. Wood-themed by default.

const MAX_SPEED := 1400.0
const DUST_THRESHOLD := 250.0

@export var block_size: Vector2 = Vector2(60, 60)
@export var block_color: Color = Color(0.78, 0.55, 0.32)

var has_charge: bool = false
var charge_marker: ColorRect
var rect: ColorRect
var _last_dust_time: float = 0.0

func _ready() -> void:
	mass = 1.5
	contact_monitor = true
	max_contacts_reported = 4
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.9
	physics_material_override.bounce = 0.05

	var shape := RectangleShape2D.new()
	shape.size = block_size
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)

	rect = ColorRect.new()
	rect.color = block_color
	rect.size = block_size
	rect.position = -block_size * 0.5
	add_child(rect)

	# Outline
	var outline := ColorRect.new()
	outline.color = Color(0, 0, 0, 0.35)
	outline.size = Vector2(block_size.x, 2)
	outline.position = Vector2(-block_size.x * 0.5, -block_size.y * 0.5)
	add_child(outline)

	body_entered.connect(_on_body_entered)
	input_pickable = true
	input_event.connect(_on_input_event)

func toggle_charge() -> void:
	if has_charge:
		_remove_charge()
	else:
		_add_charge()

func _add_charge() -> void:
	has_charge = true
	charge_marker = ColorRect.new()
	charge_marker.color = Color(0.9, 0.15, 0.15)
	var s := Vector2(block_size.x * 0.6, block_size.y * 0.6)
	charge_marker.size = s
	charge_marker.position = -s * 0.5
	add_child(charge_marker)
	# blink tween
	var tw := create_tween().set_loops()
	tw.tween_property(charge_marker, "modulate:a", 0.4, 0.4)
	tw.tween_property(charge_marker, "modulate:a", 1.0, 0.4)
	SoundManager.play_click()

func _remove_charge() -> void:
	has_charge = false
	if is_instance_valid(charge_marker):
		charge_marker.queue_free()
		charge_marker = null

func detonate() -> void:
	if not has_charge:
		return
	# Outward impulse from self
	var dir := Vector2(randf_range(-1, 1), -1).normalized()
	apply_impulse(dir * 900.0)
	# Break joints attached to this body
	for child in get_children():
		if child is Joint2D:
			child.queue_free()
	# Notify level for VFX
	get_tree().call_group("level", "on_explosion", global_position)

func _physics_process(_delta: float) -> void:
	# Clamp runaway velocities so physics don't explode
	if linear_velocity.length() > MAX_SPEED:
		linear_velocity = linear_velocity.normalized() * MAX_SPEED

func _on_body_entered(_body: Node) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	if t - _last_dust_time < 0.1:
		return
	_last_dust_time = t
	var speed := linear_velocity.length()
	if speed > DUST_THRESHOLD:
		get_tree().call_group("level", "on_block_impact", global_position, speed)

func _on_input_event(_viewport: Node, event: InputEvent, _idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_tree().call_group("level", "on_block_clicked", self)
