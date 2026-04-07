extends CanvasLayer

@onready var level_label: Label = $Root/Top/LevelName
@onready var charges_label: Label = $Root/Top/Charges
@onready var stars_label: Label = $Root/Top/Stars
@onready var status_label: Label = $Root/Center/Status
@onready var result_panel: Panel = $Root/Result
@onready var result_label: Label = $Root/Result/VBox/ResultLabel
@onready var boom_btn: Button = $Root/Bottom/BoomButton
@onready var reset_btn: Button = $Root/Bottom/ResetButton
@onready var menu_btn: Button = $Root/Bottom/MenuButton
@onready var next_btn: Button = $Root/Result/VBox/NextButton
@onready var replay_btn: Button = $Root/Result/VBox/ReplayButton

func _ready() -> void:
	result_panel.visible = false
	status_label.text = ""
	boom_btn.pressed.connect(func(): get_parent().detonate_button())
	reset_btn.pressed.connect(func(): GameManager.goto_level(GameManager.current_level))
	menu_btn.pressed.connect(func(): GameManager.goto_menu())
	next_btn.pressed.connect(func(): GameManager.next_level())
	replay_btn.pressed.connect(func(): GameManager.goto_level(GameManager.current_level))

func set_level_name(n: String) -> void:
	level_label.text = n

func set_charges(c: int) -> void:
	charges_label.text = "Charges: %d" % c

func set_stars(s: int) -> void:
	var fill := "★".repeat(s) + "☆".repeat(3 - s)
	stars_label.text = fill

func show_status(msg: String) -> void:
	status_label.text = msg
	var tw := create_tween()
	tw.tween_property(status_label, "modulate:a", 1.0, 0.1)
	tw.tween_interval(1.0)
	tw.tween_property(status_label, "modulate:a", 0.0, 0.4)

func show_result(stars: int, inside: int) -> void:
	result_panel.visible = true
	result_panel.modulate.a = 0.0
	result_label.text = "%s\n%d blocks in zone" % ["★".repeat(stars) + "☆".repeat(3 - stars), inside]
	var tw := create_tween()
	tw.tween_property(result_panel, "modulate:a", 1.0, 0.4)
