extends TestCase
## The touch buttons, driven by the touches a phone sends.

const _STEP := 0.016
const _MAIN_SCENE := "res://src/app/main.tscn"


## Puts a part on the screen and lets a frame's number pass, as happens
## before a player can touch it.
func _show(part: Control) -> void:
	tree.root.add_child(part)
	part._frame_shown = -1


func _touch(at: Vector2, pressed: bool, finger := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = pressed
	tree.root.push_input(event, true)


func _drag(to: Vector2, finger := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = to
	tree.root.push_input(event, true)


func _new_pad() -> DirectionPad:
	InputActions.register()
	var pad := DirectionPad.new()
	pad.position = Vector2(100, 100)
	_show(pad)
	return pad


func test_an_arrow_is_held_only_while_the_finger_is_down() -> void:
	var pad := _new_pad()
	_touch(Vector2(350, 250), true)
	check_equal(InputActions.steering(), Vector2i.RIGHT, "right arrow held")
	_touch(Vector2(350, 250), false)
	check_equal(InputActions.steering(), Vector2i.ZERO, "let go when the finger lifts")
	pad.free()


func test_sliding_the_finger_changes_the_arrow() -> void:
	var pad := _new_pad()
	_touch(Vector2(350, 250), true)
	_drag(Vector2(250, 350))
	check_equal(InputActions.steering(), Vector2i.DOWN, "down after sliding")
	_drag(Vector2(900, 250))
	check_equal(InputActions.steering(), Vector2i.RIGHT, "still steering when the finger slides off the pad")
	_touch(Vector2(900, 250), false)
	check_equal(InputActions.steering(), Vector2i.ZERO, "let go")
	pad.free()


func test_a_second_finger_elsewhere_does_not_disturb_the_arrows() -> void:
	var pad := _new_pad()
	_touch(Vector2(350, 250), true, 0)
	_touch(Vector2(900, 500), true, 1)
	_touch(Vector2(900, 500), false, 1)
	check_equal(InputActions.steering(), Vector2i.RIGHT, "still held by the first finger")
	_touch(Vector2(350, 250), false, 0)
	check_equal(InputActions.steering(), Vector2i.ZERO, "let go")
	pad.free()


func test_an_arrow_is_let_go_when_the_pad_goes_out_of_view() -> void:
	var pad := _new_pad()
	_touch(Vector2(350, 250), true)
	pad.visible = false
	check_equal(InputActions.steering(), Vector2i.ZERO, "let go")
	pad.free()


func test_the_touch_that_brings_a_button_up_does_not_press_it() -> void:
	InputActions.register()
	var pad := DirectionPad.new()
	pad.position = Vector2(100, 100)
	tree.root.add_child(pad)
	_touch(Vector2(350, 250), true)
	check_equal(InputActions.steering(), Vector2i.ZERO, "not pressed in the frame it appeared")
	_touch(Vector2(350, 250), false)
	pad.free()


func test_one_touch_of_the_mask_button_puts_the_mask_on_once() -> void:
	var main: Control = (load(_MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	main.start_level(0)
	var key := TouchKey.new("MASK", InputActions.MASK, 40)
	key.position = Vector2(20, 20)
	key.size = Vector2(100, 100)
	_show(key)
	_touch(Vector2(50, 50), true)
	Input.flush_buffered_events()
	check(main.session.player.mask.is_on, "the mask is on")
	_touch(Vector2(50, 50), false)
	Input.flush_buffered_events()
	for update in 60:
		main.advance(_STEP)
	check(main.session.player.mask.is_on, "still on a second later")
	check_equal(main.session.score.mask_uses, 1, "used once")
	key.free()
	main.free()
