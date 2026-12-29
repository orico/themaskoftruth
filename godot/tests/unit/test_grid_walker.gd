extends TestCase
## Walking the board one square at a time.

const _STEP := 0.016


func test_a_walker_starts_in_the_middle_of_its_square() -> void:
	var walker := GridWalker.new(Vector2i(1, 1), Player.SPEED)
	check_equal(walker.position, Vector2(120, 120), "position")
	check(walker.is_ready_for_step and not walker.is_moving, "standing and ready")


func test_a_step_takes_a_fifth_of_a_second() -> void:
	var walker := GridWalker.new(Vector2i(0, 0), Player.SPEED)
	walker.step_to(Vector2i(1, 0))
	check(walker.is_moving and not walker.is_ready_for_step, "busy during the step")
	var updates := 0
	while walker.is_moving and updates < 100:
		walker.update(_STEP)
		updates += 1
	check_equal(updates, 13, "updates needed for one square")
	check_equal(walker.position, Vector2(120, 40), "ends in the middle of the square")
	check_equal(walker.cell, Vector2i(1, 0), "square")
	check(walker.is_ready_for_step, "ready for the next step")


func test_the_square_changes_half_way_through_a_step() -> void:
	var walker := GridWalker.new(Vector2i(0, 0), Player.SPEED)
	walker.step_to(Vector2i(1, 0))
	for update in 6:
		walker.update(_STEP)
	check_equal(walker.cell, Vector2i(0, 0), "before half way")
	walker.update(_STEP)
	check_equal(walker.cell, Vector2i(1, 0), "after half way")


func test_a_long_pause_does_not_carry_the_walker_past_its_square() -> void:
	var walker := GridWalker.new(Vector2i(0, 0), Player.SPEED)
	walker.step_to(Vector2i(0, 1))
	walker.update(1.0)
	check_equal(walker.position, Vector2(40, 120), "stops at the goal")
