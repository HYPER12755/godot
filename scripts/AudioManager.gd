extends Node
class_name AudioManager

signal music_changed(track_name: String)
signal volume_changed(bus: String, volume: float)

@export var master_volume: float = 1.0
@export var music_volume: float = 0.7
@export var sfx_volume: float = 1.0
@export var voice_volume: float = 1.0

var _current_track: String = ""
var _music_player: AudioStreamPlayer = null

func _ready() -> void:
	for bus_name in ["Master", "Music", "SFX", "Voice", "Ambient", "UI"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var index: int = AudioServer.get_bus_count()
			AudioServer.add_bus(index)
			AudioServer.set_bus_name(index, bus_name)
	set_master_volume(master_volume)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)

func play_music(stream: AudioStream, track_name: String = "") -> void:
	if _music_player == null:
		_music_player = AudioStreamPlayer.new()
		_music_player.bus = "Music"
		add_child(_music_player)
	_music_player.stream = stream
	_music_player.volume_db = linear_to_db(music_volume)
	_music_player.play()
	_current_track = track_name
	music_changed.emit(_current_track)

func stop_music() -> void:
	if _music_player:
		_music_player.stop()
	_current_track = ""

func play_sfx(stream: AudioStream, volume: float = 1.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "SFX"
	player.volume_db = linear_to_db(sfx_volume * volume)
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func set_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))
	volume_changed.emit("Master", master_volume)

func set_music_volume(volume: float) -> void:
	music_volume = clampf(volume, 0.0, 1.0)
	if _music_player:
		_music_player.volume_db = linear_to_db(music_volume)
	volume_changed.emit("Music", music_volume)

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(sfx_volume))
	volume_changed.emit("SFX", sfx_volume)

func linear_to_db(linear: float) -> float:
	if linear <= 0.0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)
