extends Node

## must be in autoloads/globals, obviously
## heavily based on audio manager singleton by Mark Arneman / bearlikelion
## https://gist.github.com/bearlikelion/48a2e8e6fd1cd3d55d1ceaabe4fba1f2
const sfx_bus = 3
const sfx_reverb_bus = 4

@export var ui_button_click_uid: String = "uid://chgfl7rl3xflg"

var _max_players: int = 8
var _initial_bus: String = "SFX"
var _available = []  # The available players.
var _queue = []  # The queue of sounds to play.
var _music: AudioStreamPlayer = AudioStreamPlayer.new() # player for BGM
var _ambiance: AudioStreamPlayer = AudioStreamPlayer.new() # player for ambiance
var _pitch_effect


func _ready():
	_pitch_effect = AudioServer.get_bus_effect(sfx_bus, 0)
	add_child(_music) # add the music player
	add_child(_ambiance)  # add the ambiance player
	_music.bus = "Music"
# Create the pool of AudioStreamPlayer nodes.
	for i: int in _max_players:
		var player = AudioStreamPlayer.new()
		add_child(player)
		_available.append(player)
		player.finished.connect(_on_stream_finished.bind(player))
		player.bus = _initial_bus


func _process(_delta):
	# Play a queued sound if any players are available.
	if not _queue.is_empty() and not _available.is_empty():
		var soundToPlay: Array = _queue.pop_front()
		_available[0].stream = load(soundToPlay[0])
		_available[0].bus = soundToPlay[1]
		# change pitch of sfx slightly for variety
		_pitch_effect.pitch_scale = randf_range(
			0.99,
			1.001,
		)
		_available[0].play()
		_available.pop_front()


func _on_stream_finished(player: AudioStreamPlayer) -> void:
	# When finished playing a stream, make the player available again
	_available.append(player)


func play_sound(sound_file_UID: String, bus_name: String = "SFX") -> void:
	_queue.append([sound_file_UID, bus_name])


func play_ambiance(sound_uid: String) -> void:
	_ambiance.stream = load(sound_uid)
	_ambiance.play()


func play_music(soundUid: String) -> void:
	_music.stream = load(soundUid)
	_music.stream_paused = false
	_music.play()


func pause_music() -> void:
	_music.stream_paused = true


func resume_music() -> void:
	_music.stream_paused = false


func ui_button_clicked()-> void:
	play_sound(ui_button_click_uid)
