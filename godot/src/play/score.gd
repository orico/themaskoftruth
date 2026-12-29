class_name Score
extends RefCounted
## Keeps the time and the number of mask uses of one attempt at a level, and
## turns them into stars.

const MAX_STARS := 3
const _SECONDS_PER_MINUTE := 60
## What the player is told for 0, 1, 2 and 3 stars.
const _RATINGS: Array[String] = ["Try again!", "OK", "Good!", "Perfect!"]

var seconds := 0.0
var mask_uses := 0
var is_complete := false
## Stars earned; zero until the level is complete.
var stars := 0

var _settings: LevelSettings


func _init(settings: LevelSettings) -> void:
	_settings = settings


func update(delta: float) -> void:
	if not is_complete:
		seconds += delta


func count_mask_use() -> void:
	mask_uses += 1


## Stops the clock and works out the stars.
func complete() -> void:
	is_complete = true
	stars = MAX_STARS
	for star_time in _settings.star_times:
		if seconds > star_time:
			stars -= 1
	if mask_uses > _settings.mask_uses_allowed:
		stars -= 1
	stars = clampi(stars, 0, MAX_STARS)


func rating() -> String:
	return _RATINGS[stars]


## The time as minutes and seconds, for example "01:25".
func time_text() -> String:
	var whole_seconds := int(seconds)
	@warning_ignore("integer_division")
	return "%02d:%02d" % [whole_seconds / _SECONDS_PER_MINUTE, whole_seconds % _SECONDS_PER_MINUTE]
