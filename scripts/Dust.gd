extends Node2D
## Pooled dust particle puff using CPUParticles2D.

var particles: CPUParticles2D
var _busy: bool = false

func _ready() -> void:
	particles = CPUParticles2D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.amount = 18
	particles.lifetime = 0.6
	particles.explosiveness = 0.9
	particles.direction = Vector2(0, -1)
	particles.spread = 60.0
	particles.gravity = Vector2(0, 200)
	particles.initial_velocity_min = 60.0
	particles.initial_velocity_max = 160.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	particles.color = Color(0.85, 0.82, 0.7, 0.8)
	add_child(particles)
	particles.finished.connect(_on_finished)

func play(at: Vector2) -> void:
	global_position = at
	particles.restart()
	particles.emitting = true
	_busy = true

func is_busy() -> bool:
	return _busy

func _on_finished() -> void:
	_busy = false
