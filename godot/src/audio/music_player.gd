class_name MusicPlayer
extends Node
## Plays the background music, which can be paused and muted.

const _VOLUME := 0.3
const _NOT_WAITING := -1.0

var is_muted := false

var _player := AudioStreamPlayer.new()
## Seconds left until the music starts, or _NOT_WAITING.
var _seconds_to_start := _NOT_WAITING


func _init() -> void:
	var music: AudioStreamMP3 = load(Sounds.MUSIC)
	music.loop = true
	_player.stream = music
	_player.volume_linear = _VOLUME
	add_child(_player)


## Stops the music and starts it from the top after a wait, unpaused and
## unmuted. Used at the start of every level, to leave room for the voice.
func restart_after(seconds: float) -> void:
	_player.stop()
	_player.stream_paused = false
	_set_muted(false)
	_seconds_to_start = seconds


func is_playing() -> bool:
	return _player.playing


func is_paused() -> bool:
	return _player.stream_paused


func toggle_pause() -> void:
	_player.stream_paused = not _player.stream_paused


func toggle_mute() -> void:
	_set_muted(not is_muted)


func _process(delta: float) -> void:
	if _seconds_to_start == _NOT_WAITING:
		return
	_seconds_to_start -= delta
	if _seconds_to_start <= 0.0:
		_seconds_to_start = _NOT_WAITING
		_player.play()


func _set_muted(muted: bool) -> void:
	is_muted = muted
	_player.volume_linear = 0.0 if muted else _VOLUME
