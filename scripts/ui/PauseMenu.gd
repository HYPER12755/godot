extends Control

func _ready() -> void:
	visible = false
	EventBus.game_paused.connect(func(paused: bool) -> void: visible = paused)

func _on_resume_pressed() -> void:
	get_tree().paused = false
	EventBus.game_paused.emit(false)

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
