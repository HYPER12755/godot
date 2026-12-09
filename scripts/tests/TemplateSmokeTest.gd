extends Node

func run() -> bool:
	var required := [
		"res://project.godot",
		"res://scenes/main.tscn",
		"res://scenes/ui/main_menu.tscn",
		"res://scripts/core/EventBus.gd",
		"res://scripts/core/ServiceLocator.gd",
		"res://scripts/core/GameRoot.gd",
		"res://scripts/gameplay/PlayerController.gd",
		"res://scripts/net/NakamaClient.gd",
		"res://studio/packages/rust-core/Cargo.toml",
		"res://studio/server/nakama/go.mod",
		"res://studio/server/fastpath/go.mod",
		"res://addons/fastpath/FastPathClient.gd",
	]
	var ok := true
	for path in required:
		if not FileAccess.file_exists(path):
			push_error("Template smoke test: missing " + path)
			ok = false
	print("Template smoke test: ", "PASS" if ok else "FAIL")
	return ok
