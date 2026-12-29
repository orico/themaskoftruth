class_name SoundPlayer
extends Node
## Plays the sound effects.

const _VOLUME := 0.7

## One player per sound, made the first time the sound is asked for.
var _players: Dictionary[StringName, AudioStreamPlayer] = {}


func play(sound: StringName) -> void:
	if not _players.has(sound):
		var player := AudioStreamPlayer.new()
		player.stream = Sounds.stream(sound)
		player.volume_linear = _VOLUME
		add_child(player)
		_players[sound] = player
	_players[sound].play()
