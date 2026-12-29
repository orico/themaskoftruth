class_name Pictures
extends RefCounted
## The game's pictures, by name. The files in assets/sprites are links to the
## pictures the Python version of the game uses, so both draw the same art.

const PLAYER_IDLE := &"player_idle"
const PLAYER_TRANSITION := &"player_transition"
const PLAYER_RUNNING := &"player_running"
const PLAYER_MASK := &"player_mask"
const PLAYER_DEATH := &"player_death"
const PLAYER_WALK_FORWARD := &"player_walk_forward"
const PLAYER_WALK_BACKWARD := &"player_walk_backward"
const TILE_REAL := &"tile_real"
const TILE_FAKE := &"tile_fake"
const TILE_START := &"tile_start"
const TILE_EXIT := &"tile_exit"
const MASK := &"mask"
const GAME_OVER := &"game_over"
const LEVEL_CLEAR := &"level_clear"
const STAR := &"star"
const MAIN_MENU := &"main_menu"

const _PATH := "res://assets/sprites/%s.png"

## Pictures already loaded, so each file is read once.
static var _loaded: Dictionary[StringName, Texture2D] = {}


static func texture(picture: StringName) -> Texture2D:
	if not _loaded.has(picture):
		_loaded[picture] = load(_PATH % picture)
	return _loaded[picture]
