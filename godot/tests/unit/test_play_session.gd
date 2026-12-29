extends TestCase
## One attempt at a level: winning, falling and counting.

const _STEP := 0.016
const _LEVEL := {"grid": [["start", "real", "exit"], ["fake", "real", "real"]]}


func _new_session() -> PlaySession:
	return PlaySession.new(Level.from_dictionary(_LEVEL))


func _run(session: PlaySession, direction: Vector2i, updates: int) -> void:
	for update in updates:
		session.update(_STEP, direction)


func test_reaching_the_exit_wins_and_scores() -> void:
	var session := _new_session()
	var heard: Array[String] = []
	session.won.connect(heard.append.bind("won"))
	_run(session, Vector2i.RIGHT, 40)
	check_equal(session.stage, PlaySession.Stage.WON, "won")
	check_equal(heard, ["won"] as Array[String], "said so once")
	check_equal(session.score.stars, 3, "a quick win earns three stars")


func test_stepping_on_fake_floor_starts_a_fall_and_then_loses() -> void:
	var session := _new_session()
	var heard: Array = []
	session.fell.connect(heard.append)
	session.lost.connect(heard.append.bind("lost"))
	_run(session, Vector2i.DOWN, 8)
	check_equal(session.stage, PlaySession.Stage.FALLING, "falling half-way onto the square")
	check_equal(session.fall_cell, Vector2i(0, 1), "where")
	check_equal(heard, [true], "said it was fake floor")
	_run(session, Vector2i.ZERO, 36 * 6)
	check_equal(session.stage, PlaySession.Stage.LOST, "lost once the fall is over")
	check_equal(heard, [true, "lost"], "said so once")


func test_the_clock_stops_during_the_fall() -> void:
	var session := _new_session()
	_run(session, Vector2i.DOWN, 8)
	var seconds_at_fall := session.score.seconds
	_run(session, Vector2i.ZERO, 30)
	check_equal(session.score.seconds, seconds_at_fall, "time at the fall")


func test_each_time_the_mask_goes_on_is_counted() -> void:
	var session := _new_session()
	session.toggle_mask()
	session.toggle_mask()
	session.toggle_mask()
	check_equal(session.score.mask_uses, 1, "one use: on, off, and refused while recharging")


func test_the_shortcut_to_the_exit_wins() -> void:
	var session := _new_session()
	session.jump_to_exit()
	_run(session, Vector2i.ZERO, 1)
	check_equal(session.stage, PlaySession.Stage.WON, "won")


func test_nothing_moves_once_the_attempt_is_over() -> void:
	var session := _new_session()
	session.jump_to_exit()
	_run(session, Vector2i.ZERO, 1)
	session.toggle_mask()
	_run(session, Vector2i.LEFT, 30)
	check_equal(session.player.walker.cell, Vector2i(2, 0), "still on the exit")
	check(not session.player.mask.is_on, "the mask stays off")
