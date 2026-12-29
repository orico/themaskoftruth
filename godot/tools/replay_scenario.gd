extends SceneTree
## Plays the scripted run in the repository's tools/scenarios.json through the
## game and saves a picture at every "snap" step, printing where the game
## stands. The Python version's tools/reference_frames.py does the same from
## the same script, so the two can be compared line by line and picture by picture.
##
## Usage: tools/replay_scenario.sh OUTPUT_FOLDER

const _MAIN_SCENE := "res://src/app/main.tscn"
const _KEYS := {
	"space": KEY_SPACE, "m": KEY_M, "r": KEY_R, "c": KEY_C, "e": KEY_E, "b": KEY_B,
	"u": KEY_U, "escape": KEY_ESCAPE,
}
const _HELD_ACTIONS := {
	"left": InputActions.MOVE_LEFT, "right": InputActions.MOVE_RIGHT,
	"up": InputActions.MOVE_UP, "down": InputActions.MOVE_DOWN,
}
## What the Python version calls each screen.
const _SCREEN_NAMES := {0: "menu", 1: "playing", 2: "game_over", 3: "level_clear", 4: "level_editor"}

var _main: Control


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	var script: Dictionary = JsonFile.read(arguments[0])
	var output_folder := arguments[1]
	DirAccess.make_dir_recursive_absolute(output_folder)
	_main = (load(_MAIN_SCENE) as PackedScene).instantiate()
	root.add_child(_main)
	await process_frame
	# The script, not the clock, decides when time moves. The game switches
	# its own clock on as it starts, so it is switched off after that.
	_main.set_physics_process(false)
	for step: Dictionary in script["steps"]:
		match step["op"]:
			"frames":
				for frame in int(step["n"]):
					_main.advance(script["dt"])
			"key":
				_press_key(_KEYS[step["key"]])
			"hold":
				Input.action_press(_HELD_ACTIONS[step["key"]])
			"release":
				Input.action_release(_HELD_ACTIONS[step["key"]])
			"mouse":
				_mouse(step)
			"snap":
				await _snap(step["name"], output_folder)
	quit()


func _press_key(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		root.push_input(event)


func _mouse(step: Dictionary) -> void:
	var event: InputEventMouse
	if step["action"] == "move":
		event = InputEventMouseMotion.new()
	else:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = step["action"] == "down"
		click.button_mask = MOUSE_BUTTON_MASK_LEFT if click.pressed else 0
		event = click
	event.position = Vector2(step["x"], step["y"])
	event.global_position = event.position
	root.push_input(event)


func _snap(snap_name: String, output_folder: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output_folder.path_join(snap_name + ".png"))
	print("%s: %s" % [snap_name, _standing()])


## One line saying where the game stands, in the Python version's words.
func _standing() -> String:
	var session: PlaySession = _main.session
	if session == null:
		return "state=menu player=(0, 0) anim=IDLE frame=0"
	var screen: String = _SCREEN_NAMES[_main.showing]
	if screen == "playing" and session.stage == PlaySession.Stage.FALLING:
		screen = "dying"
	var animator := session.player.animator
	var cell := session.player.walker.cell
	return "state=%s player=(%d, %d) anim=%s frame=%d" % [
		screen, cell.x, cell.y, PlayerAnimator.State.keys()[animator.state], animator.playback.position
	]
