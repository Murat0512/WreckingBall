extends Label
## Tiny animated floating score number.

func show_at(pos: Vector2, text_value: String, color: Color = Color.WHITE) -> void:
	text = text_value
	add_theme_color_override("font_color", color)
	add_theme_font_size_override("font_size", 32)
	global_position = pos
	modulate.a = 1.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "global_position", pos + Vector2(0, -80), 0.9)
	tw.tween_property(self, "modulate:a", 0.0, 0.9)
	await tw.finished
	queue_free()
