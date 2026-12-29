class_name InputActions
extends RefCounted
## The things a player can ask for, and the keys that ask for them. Touch
## buttons press these same actions.

const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const MOVE_UP := &"move_up"
const MOVE_DOWN := &"move_down"
const MASK := &"mask"
const RESTART := &"restart"
const EDITOR := &"editor"
const PAUSE_MUSIC := &"pause_music"
const MUTE_MUSIC := &"mute_music"
## A shortcut for testing: jump to the exit.
const SKIP_LEVEL := &"skip_level"
const BACK := &"back"

const _KEYS := {
	MOVE_LEFT: [KEY_LEFT, KEY_A],
	MOVE_RIGHT: [KEY_RIGHT, KEY_D],
	MOVE_UP: [KEY_UP, KEY_W],
	MOVE_DOWN: [KEY_DOWN, KEY_S],
	MASK: [KEY_M],
	RESTART: [KEY_R],
	EDITOR: [KEY_E],
	PAUSE_MUSIC: [KEY_B],
	MUTE_MUSIC: [KEY_U],
	SKIP_LEVEL: [KEY_C],
	BACK: [KEY_ESCAPE],
}
## When several directions are held, the first of these that is held wins.
const _DIRECTIONS := {
	MOVE_LEFT: Vector2i.LEFT,
	MOVE_RIGHT: Vector2i.RIGHT,
	MOVE_UP: Vector2i.UP,
	MOVE_DOWN: Vector2i.DOWN,
}


## Tells Godot about the actions and their keys. Safe to call more than once.
static func register() -> void:
	for action: StringName in _KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in _KEYS[action]:
			var event := InputEventKey.new()
			event.keycode = key
			InputMap.action_add_event(action, event)


## The direction held, as one step on the grid, or zero for none.
static func steering() -> Vector2i:
	for action: StringName in _DIRECTIONS:
		if Input.is_action_pressed(action):
			return _DIRECTIONS[action]
	return Vector2i.ZERO


## Presses and lets go of an action at once, as a tap on a key does.
static func tap(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
