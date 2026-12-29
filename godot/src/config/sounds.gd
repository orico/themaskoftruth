class_name Sounds
extends RefCounted
## The game's sound effects and its music, by name. The files in assets are
## links to the recordings the Python version of the game uses.

const FALL := &"fall"
const LEVEL_COMPLETE := &"level_complete"
const MASK_ON := &"mask_activate"
const MASK_READY := &"mask_ready"
const MASK_RECHARGING := &"mask_recharging"
## The voice that opens every level.
const REACH_THE_EXIT := &"reach_the_exit"

const MUSIC := "res://assets/music/theme.mp3"

const _PATH := "res://assets/sounds/%s.mp3"


static func stream(sound: StringName) -> AudioStream:
	return load(_PATH % sound)
