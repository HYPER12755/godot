extends Node3D

func _ready() -> void:
	if ServiceLocator.has_method("register"):
		ServiceLocator.register("game_root", self)
	EventBus.game_started.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		EventBus.game_paused.emit(get_tree().paused)
