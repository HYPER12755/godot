extends Node

func _ready() -> void:
	var test := preload("res://scripts/tests/TemplateSmokeTest.gd").new()
	add_child(test)
	var ok: bool = test.run()
	test.queue_free()
	get_tree().quit(0 if ok else 1)
