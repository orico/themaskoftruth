extends TestCase
## The score: time, mask uses and stars.


func _finished(seconds: float, mask_uses: int) -> Score:
	var score := Score.new(LevelSettings.new())
	score.update(seconds)
	for use in mask_uses:
		score.count_mask_use()
	score.complete()
	return score


func test_stars_fall_with_time() -> void:
	check_equal(_finished(25.0, 0).stars, 3, "under 30 seconds")
	check_equal(_finished(30.0, 0).stars, 3, "exactly 30 seconds")
	check_equal(_finished(45.0, 0).stars, 2, "under a minute")
	check_equal(_finished(90.0, 0).stars, 1, "under two minutes")
	check_equal(_finished(150.0, 0).stars, 0, "over two minutes")


func test_too_many_mask_uses_cost_a_star() -> void:
	check_equal(_finished(25.0, 5).stars, 3, "five uses are allowed")
	check_equal(_finished(25.0, 6).stars, 2, "six uses cost a star")
	check_equal(_finished(150.0, 6).stars, 0, "stars never go below zero")


func test_no_stars_before_the_level_is_complete() -> void:
	var score := Score.new(LevelSettings.new())
	score.update(10.0)
	check_equal(score.stars, 0, "no stars yet")


func test_the_clock_stops_when_the_level_is_complete() -> void:
	var score := _finished(25.0, 0)
	score.update(10.0)
	check_equal(score.seconds, 25.0, "time stays")


func test_ratings() -> void:
	check_equal(_finished(25.0, 0).rating(), "Perfect!", "3 stars")
	check_equal(_finished(45.0, 0).rating(), "Good!", "2 stars")
	check_equal(_finished(90.0, 0).rating(), "OK", "1 star")
	check_equal(_finished(150.0, 0).rating(), "Try again!", "no stars")


func test_time_is_shown_as_minutes_and_seconds() -> void:
	check_equal(_finished(0.0, 0).time_text(), "00:00", "zero")
	check_equal(_finished(65.4, 0).time_text(), "01:05", "over a minute")
