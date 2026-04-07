extends Control

@onready var play_btn: Button = $VBox/Play
@onready var settings_btn: Button = $VBox/Settings
@onready var exit_btn: Button = $VBox/Exit
@onready var info: Label = $VBox/Info

func _ready() -> void:
	play_btn.pressed.connect(_on_play)
	settings_btn.pressed.connect(_on_settings)
	exit_btn.pressed.connect(func(): get_tree().quit())
	_refresh_info()

func _on_play() -> void:
	SoundManager.play_click()
	GameManager.goto_level(1)

func _on_settings() -> void:
	SoundManager.play_click()
	SaveSystem.data["settings"]["sfx"] = not SaveSystem.data["settings"].get("sfx", true)
	SaveSystem.save_game()
	_refresh_info()

func _refresh_info() -> void:
	var sfx: bool = SaveSystem.data["settings"].get("sfx", true)
	var total := 0
	for k in SaveSystem.data["stars"].keys():
		total += int(SaveSystem.data["stars"][k])
	info.text = "Total Stars: %d/9    SFX: %s" % [total, "ON" if sfx else "OFF"]
