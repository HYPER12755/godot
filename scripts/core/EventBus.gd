extends Node

signal game_started
signal game_paused(paused: bool)
signal scene_requested(path: String)
signal player_died
signal score_changed(value: int)
