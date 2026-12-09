extends Control

func _ready() -> void:
	var start := get_node_or_null("Center/StartButton") as Button
	var quit := get_node_or_null("Center/QuitButton") as Button
	if start:
		start.pressed.connect(_on_start)
	if quit:
		quit.pressed.connect(_on_quit)

func _on_start() -> void:
	EventBus.scene_requested.emit("res://scenes/main.tscn")
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_quit() -> void:
	get_tree().quit()
