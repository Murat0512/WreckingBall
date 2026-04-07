extends Node2D
## Main gameplay scene controller.

const BlockSpawnerScript = preload("res://scripts/BlockSpawner.gd")
const DropZoneScript = preload("res://scripts/DropZone.gd")
const DustScript = preload("res://scripts/Dust.gd")
const LevelGenerator = preload("res://scripts/LevelGenerator.gd")
const FloatingText = preload("res://scripts/FloatingText.gd")

@onready var spawner: BlockSpawner = $BlockSpawner
@onready var drop_zone: DropZone = $DropZone
@onready var camera: Camera2D = $GameCamera
@onready var hud: CanvasLayer = $HUD
@onready var ground: StaticBody2D = $Ground

var data: Dictionary = {}
var charges_remaining: int = 0
var detonated: bool = false
var settle_timer: float = 0.0
var dust_pool: Array = []
const DUST_POOL_SIZE := 12

func _ready() -> void:
	add_to_group("level")
	# Setup dust pool
	for i in DUST_POOL_SIZE:
		var d := DustScript.new()
		add_child(d)
		dust_pool.append(d)

	data = LevelGenerator.load_level(GameManager.current_level)
	if data.is_empty():
		data = { "name": "Sandbox", "type": "tower", "height": 6, "material": "wood", "charges": 3, "drop_zone": {"x": 640, "y": 640, "w": 420, "h": 80}, "target_blocks": 4 }

	charges_remaining = int(data.get("charges", 3))
	LevelGenerator.build(spawner, data)

	var dz: Dictionary = data.get("drop_zone", {})
	drop_zone.position = Vector2(float(dz.get("x", 640)), float(dz.get("y", 640)))
	drop_zone.set_rect(Vector2(float(dz.get("w", 420)), float(dz.get("h", 80))))

	hud.set_level_name(String(data.get("name", "Level")))
	hud.set_charges(charges_remaining)
	hud.set_stars(0)

func _process(delta: float) -> void:
	if detonated:
		settle_timer += delta
		if settle_timer > 4.0:
			_evaluate()
			detonated = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("detonate"):
		_detonate()
	elif event.is_action_pressed("reset"):
		GameManager.goto_level(GameManager.current_level)

# --- Group callbacks from Block ---

func on_block_clicked(block: Block) -> void:
	if detonated:
		return
	if block.has_charge:
		block.toggle_charge()
		charges_remaining += 1
		hud.set_charges(charges_remaining)
		return
	if charges_remaining <= 0:
		return
	block.toggle_charge()
	charges_remaining -= 1
	hud.set_charges(charges_remaining)

func on_explosion(at: Vector2) -> void:
	camera.shake(18.0)
	_spawn_dust(at)
	SoundManager.play_explosion()

func on_block_impact(at: Vector2, speed: float) -> void:
	_spawn_dust(at)
	if speed > 600:
		camera.shake(6.0)
		SoundManager.play_thud()

func _spawn_dust(at: Vector2) -> void:
	for d in dust_pool:
		if not d.is_busy():
			d.play(at)
			return

func _detonate() -> void:
	if detonated:
		return
	detonated = true
	settle_timer = 0.0
	hud.show_status("BOOM!")
	SoundManager.play_explosion()
	camera.shake(20.0)
	for b in spawner.blocks:
		if is_instance_valid(b) and b.has_charge:
			b.detonate()

func detonate_button() -> void:
	_detonate()

func _evaluate() -> void:
	var inside := drop_zone.count_inside()
	var target: int = int(data.get("target_blocks", 4))
	var stars := 0
	if inside >= target: stars = 3
	elif inside >= int(target * 0.66): stars = 2
	elif inside >= int(target * 0.33): stars = 1
	hud.set_stars(stars)
	hud.show_result(stars, inside)
	SaveSystem.record_stars(GameManager.current_level, stars)
	# Floating score
	var ft := FloatingText.new()
	add_child(ft)
	ft.show_at(Vector2(640, 360), "+%d" % (inside * 100), Color(1, 0.9, 0.2))
