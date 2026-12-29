extends TestCase
## Small parts of the screens: fitting pictures, the readouts, the colour
## cycle and the touch buttons.


func test_a_picture_is_fitted_into_a_box_without_stretching() -> void:
	var rect := Layout.fit_inside(Vector2(200, 100), Rect2(10, 10, 50, 50))
	check_equal(rect, Rect2(10, 22, 50, 25), "wide picture in a square box")
	check_equal(Layout.fit_inside(Vector2(1024, 1024), Layout.STAGE), Rect2(175, 0, 850, 850), "the mask on the stage")


func test_the_mask_readout_follows_the_mask() -> void:
	var mask := Mask.new(2.0, 5.0)
	check_equal(Hud.mask_text(mask), "Mask: Ready", "ready")
	mask.toggle()
	mask.update(0.3)
	check_equal(Hud.mask_text(mask), "Mask: Active (1.7s)", "on")
	mask.toggle()
	mask.update(0.4)
	check_equal(Hud.mask_text(mask), "Mask: Recharging (4.6s)", "recharging")


func test_the_colour_cycle_starts_light_blue_and_comes_round() -> void:
	check_equal(Rainbow.colour_at(0.0), Color(0, 1, 1), "start")
	check_equal(Rainbow.colour_at(Rainbow.CYCLE), Color(0, 1, 1), "after one cycle")
	check_equal(Rainbow.colour_at(Rainbow.CYCLE / 12.0), Color(0.5, 1, 0.5), "half-way through the first stretch")


func test_the_arrows_follow_the_way_the_thumb_leans_most() -> void:
	InputActions.register()
	var pad := DirectionPad.new()
	check_equal(pad.action_towards(Vector2(100, 20)), InputActions.MOVE_RIGHT, "right")
	check_equal(pad.action_towards(Vector2(-100, 20)), InputActions.MOVE_LEFT, "left")
	check_equal(pad.action_towards(Vector2(10, -90)), InputActions.MOVE_UP, "up")
	check_equal(pad.action_towards(Vector2(10, 90)), InputActions.MOVE_DOWN, "down")
	check_equal(pad.action_towards(Vector2(5, 5)), &"", "the middle is no direction")
	pad.free()


func test_a_held_direction_steers_and_left_wins_over_the_others() -> void:
	InputActions.register()
	Input.action_press(InputActions.MOVE_DOWN)
	check_equal(InputActions.steering(), Vector2i.DOWN, "down")
	Input.action_press(InputActions.MOVE_LEFT)
	check_equal(InputActions.steering(), Vector2i.LEFT, "left wins")
	Input.action_release(InputActions.MOVE_DOWN)
	Input.action_release(InputActions.MOVE_LEFT)
	check_equal(InputActions.steering(), Vector2i.ZERO, "nothing held")


func test_touch_buttons_stay_on_the_screen_on_narrow_and_wide_screens() -> void:
	for screen_size: Vector2 in [Vector2(1200, 850), Vector2(1842, 850), Vector2(1200, 900)]:
		var controls := TouchControls.new()
		var stage := Rect2(((screen_size - Layout.STAGE_SIZE) / 2.0).floor(), Layout.STAGE_SIZE)
		controls.lay_out(stage, screen_size)
		var board := Rect2(stage.position, Vector2(880, 800))
		var placed: Array[Rect2] = []
		for button: Control in controls.get_children():
			var rect := Rect2(button.position, button.size)
			check(Rect2(Vector2.ZERO, screen_size).encloses(rect), "%s is on a %s screen" % [button, screen_size])
			check(not board.intersects(rect), "%s is off the board on a %s screen" % [button, screen_size])
			for other in placed:
				check(not other.intersects(rect), "buttons do not overlap on a %s screen" % screen_size)
			placed.append(rect)
		controls.free()
