extends TestCase
## The whole game from the title on: which screen is up after what.

const _MAIN_SCENE := "res://src/app/main.tscn"
const _STEP := 0.016
const _Showing := preload("res://src/app/main.gd").Showing


func _new_game() -> Control:
	var main: Control = (load(_MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	return main


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		tree.root.push_input(event)


func _run(main: Control, updates: int) -> void:
	for update in updates:
		main.advance(_STEP)


func test_any_key_on_the_title_starts_the_first_level() -> void:
	var main := _new_game()
	check_equal(main.showing, _Showing.TITLE, "starts on the title")
	_press(KEY_SPACE)
	check_equal(main.showing, _Showing.PLAY, "playing")
	check_equal(main.level_index, 0, "first level")
	main.free()


func test_reaching_the_exit_shows_level_clear_and_any_key_goes_on() -> void:
	var main := _new_game()
	_press(KEY_SPACE)
	_press(KEY_C)
	_run(main, 1)
	check_equal(main.showing, _Showing.LEVEL_CLEAR, "level clear")
	_press(KEY_SPACE)
	check_equal(main.showing, _Showing.PLAY, "playing again")
	check_equal(main.level_index, 1, "second level")
	main.free()


func test_after_the_last_level_comes_the_first() -> void:
	var main := _new_game()
	main.start_level(4)
	_press(KEY_C)
	_run(main, 1)
	_press(KEY_SPACE)
	check_equal(main.level_index, 0, "back at the first level")
	main.free()


func test_falling_shows_game_over_and_r_tries_again() -> void:
	var main := _new_game()
	_press(KEY_SPACE)
	Input.action_press(InputActions.MOVE_DOWN)
	_run(main, 10)
	Input.action_release(InputActions.MOVE_DOWN)
	check_equal(main.session.stage, PlaySession.Stage.FALLING, "falling through the fake floor below the start")
	_press(KEY_R)
	check_equal(main.session.stage, PlaySession.Stage.FALLING, "no restart during the fall")
	_run(main, 36 * 6)
	check_equal(main.showing, _Showing.GAME_OVER, "game over")
	_press(KEY_R)
	check_equal(main.showing, _Showing.PLAY, "playing again")
	check_equal(main.session.stage, PlaySession.Stage.PLAYING, "a fresh attempt")
	main.free()


func test_the_mask_key_puts_the_mask_on() -> void:
	var main := _new_game()
	_press(KEY_SPACE)
	_press(KEY_M)
	check(main.session.player.mask.is_on, "mask on")
	check_equal(main.session.score.mask_uses, 1, "counted")
	main.free()


func test_leaving_the_editor_without_changes_carries_on_the_attempt() -> void:
	var main := _new_game()
	_press(KEY_SPACE)
	_run(main, 30)
	var attempt: PlaySession = main.session
	_press(KEY_E)
	check_equal(main.showing, _Showing.EDITOR, "editor")
	_run(main, 30)
	_press(KEY_ESCAPE)
	check_equal(main.showing, _Showing.PLAY, "playing")
	check(main.session == attempt, "the same attempt")
	check_near(attempt.score.seconds, 30 * _STEP, 0.001, "the clock stood still in the editor")
	main.free()
