extends Camera2D
## Smooth follow + screen shake.

@export var follow_targets_group: String = "blocks"
var _shake_amount: float = 0.0
var _shake_decay: float = 5.0
var _base_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	make_current()
	_base_offset = offset

func shake(amount: float = 12.0) -> void:
	_shake_amount = max(_shake_amount, amount)

func _process(delta: float) -> void:
	if _shake_amount > 0.01:
		offset = _base_offset + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake_amount
		_shake_amount = max(_shake_amount - _shake_decay * delta * 10, 0.0)
	else:
		offset = offset.lerp(_base_offset, 0.2)
