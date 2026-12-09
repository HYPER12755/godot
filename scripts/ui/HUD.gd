extends CanvasLayer

func set_speed(kmh: float) -> void:
	var label := get_node_or_null("SpeedLabel") as Label
	if label:
		label.text = "Speed: %.1f km/h" % kmh

func set_health(value: int) -> void:
	var label := get_node_or_null("HealthLabel") as Label
	if label:
		label.text = "Health: %d" % value
