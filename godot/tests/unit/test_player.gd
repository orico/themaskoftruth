extends TestCase
## The player: steering, the mask and the choice of animation.

const _STEP := 0.016
const _RIGHT := Vector2i.RIGHT
const _NO_DIRECTION := Vector2i.ZERO

## Start in the top-left corner, a hole below it, floor to the right.
const _LEVEL := {"grid": [["start", "real", "real", "exit"], ["empty", "real", "real", "real"]]}


func _new_level() -> Level:
	return Level.from_dictionary(_LEVEL)


func _new_player(level: Level) -> Player:
	return Player.new(level.start, level.settings)


## Runs the player for a number of updates while one direction is held.
func _run(player: Player, level: Level, direction: Vector2i, updates: int) -> void:
	for update in updates:
		player.update(_STEP)
		player.steer(direction, level)


func test_holding_a_direction_walks_square_after_square() -> void:
	var level := _new_level()
	var player := _new_player(level)
	_run(player, level, _RIGHT, 40)
	check_equal(player.walker.cell, Vector2i(3, 0), "three squares to the right")


func test_the_player_does_not_walk_into_a_hole_or_off_the_board() -> void:
	var level := _new_level()
	var player := _new_player(level)
	_run(player, level, Vector2i.DOWN, 20)
	check_equal(player.walker.cell, Vector2i(0, 0), "a hole below")
	_run(player, level, Vector2i.LEFT, 20)
	check_equal(player.walker.cell, Vector2i(0, 0), "the edge of the board")


func test_the_player_turns_to_face_the_way_held() -> void:
	var level := _new_level()
	var player := _new_player(level)
	_run(player, level, Vector2i.LEFT, 1)
	check(not player.faces_right, "faces left even when the way is blocked")
	_run(player, level, _RIGHT, 1)
	check(player.faces_right, "faces right")


func test_running_sideways_goes_through_setting_off_and_stopping() -> void:
	var level := _new_level()
	var player := _new_player(level)
	_settle(player, level)
	_run(player, level, _RIGHT, 1)
	player.update(_STEP)
	check_equal(player.animator.state, PlayerAnimator.State.TRANSITIONING_TO_RUN, "setting off")
	_run(player, level, _RIGHT, 20)
	check_equal(player.animator.state, PlayerAnimator.State.RUNNING, "running")
	_run(player, level, _NO_DIRECTION, 25)
	check_equal(player.animator.state, PlayerAnimator.State.TRANSITIONING_TO_IDLE, "stopping")
	_run(player, level, _NO_DIRECTION, 30)
	check_equal(player.animator.state, PlayerAnimator.State.IDLE, "standing")


func test_walking_down_uses_the_walk_animation_with_no_setting_off() -> void:
	var level := _new_level()
	var player := _new_player(level)
	player.jump_to(Vector2i(1, 0))
	_settle(player, level)
	_run(player, level, Vector2i.DOWN, 1)
	player.update(_STEP)
	check_equal(player.animator.state, PlayerAnimator.State.RUNNING, "moving at once")
	check_equal(player.animator.playback.spec, PlayerClips.walk_down, "walk-down animation")


func test_the_player_stands_still_while_handling_the_mask() -> void:
	var level := _new_level()
	var player := _new_player(level)
	_settle(player, level)
	player.mask.toggle()
	check_equal(player.animator.state, PlayerAnimator.State.MASK_ACTIVATING, "putting the mask on")
	_run(player, level, _RIGHT, 60)
	check_equal(player.walker.cell, Vector2i(0, 0), "did not move")
	check_equal(player.animator.state, PlayerAnimator.State.MASK_ACTIVE, "holding the mask")
	_run(player, level, _RIGHT, 80)
	check_equal(player.animator.state, PlayerAnimator.State.MASK_DEACTIVATING, "taking the mask off")
	_run(player, level, _RIGHT, 80)
	check(player.walker.cell != Vector2i(0, 0), "moves again once the mask is off")


func test_a_mask_put_on_while_running_does_not_stop_the_player() -> void:
	var level := _new_level()
	var player := _new_player(level)
	_run(player, level, _RIGHT, 5)
	player.mask.toggle()
	_run(player, level, _RIGHT, 30)
	check(player.mask.is_on, "the mask is on")
	check(player.walker.cell.x >= 2, "kept running")


func test_falling_plays_the_fall_once() -> void:
	var level := _new_level()
	var player := _new_player(level)
	player.fall_into(Vector2i(0, 1))
	check_equal(player.walker.position, Vector2(40, 108), "drawn a little above the middle of the square")
	check(not player.animator.has_finished_falling(), "the fall has just begun")
	_run(player, level, _NO_DIRECTION, 36 * 6)
	check(player.animator.has_finished_falling(), "the fall is over")


## Lets the short setting-off animation that plays at the start of a level pass.
func _settle(player: Player, level: Level) -> void:
	_run(player, level, _NO_DIRECTION, 60)
	check_equal(player.animator.state, PlayerAnimator.State.IDLE, "standing before the test begins")
