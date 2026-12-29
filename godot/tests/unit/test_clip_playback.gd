extends TestCase
## Playing one animation frame by frame.

const _FRAME := 0.1


func _clip(loops: bool) -> ClipSpec:
	return ClipSpec.new(&"sheet", 2, 2, PackedInt32Array([0, 2, 3]), _FRAME, loops)


func _positions(playback: ClipPlayback, updates: int) -> Array[int]:
	var seen: Array[int] = []
	for update in updates:
		playback.update(_FRAME)
		seen.append(playback.position)
	return seen


func test_a_looping_clip_starts_over() -> void:
	var playback := ClipPlayback.new(_clip(true))
	check_equal(_positions(playback, 4), [1, 2, 0, 1] as Array[int], "frames")
	check(not playback.is_finished, "never finishes")


func test_a_clip_played_once_stops_on_its_last_frame() -> void:
	var playback := ClipPlayback.new(_clip(false))
	check_equal(_positions(playback, 4), [1, 2, 2, 2] as Array[int], "frames")
	check(playback.is_finished, "finished")


func test_a_clip_played_backwards_stops_on_its_first_frame() -> void:
	var playback := ClipPlayback.new(_clip(false), true)
	check_equal(playback.position, 2, "starts on the last frame")
	check_equal(_positions(playback, 3), [1, 0, 0] as Array[int], "frames")
	check(playback.is_finished, "finished")


func test_a_frame_shows_for_its_whole_time() -> void:
	var playback := ClipPlayback.new(_clip(true))
	playback.update(_FRAME / 2.0)
	check_equal(playback.position, 0, "half a frame's time")


func test_the_position_picks_the_frame_of_the_sheet() -> void:
	var playback := ClipPlayback.new(_clip(true))
	playback.update(_FRAME)
	check_equal(playback.sheet_frame(), 2, "second shown frame is sheet frame 2")
