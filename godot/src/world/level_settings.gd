class_name LevelSettings
extends RefCounted
## The numbers a level file may set for itself: how long the mask lasts and
## how the stars are earned.

const DEFAULT_MASK_SECONDS := 2.0
const DEFAULT_RECHARGE_SECONDS := 5.0
## Finishing slower than each of these times, in seconds, costs one star.
const DEFAULT_STAR_TIMES: Array[float] = [30.0, 60.0, 120.0]
## Using the mask more often than this costs one star.
const DEFAULT_MASK_USES_ALLOWED := 5

const _MASK_SECONDS_KEY := "mask_duration"
const _RECHARGE_SECONDS_KEY := "mask_cooldown"
const _STAR_TIMES_KEY := "time_thresholds"
const _MASK_USES_ALLOWED_KEY := "mask_threshold"

var mask_seconds := DEFAULT_MASK_SECONDS
var recharge_seconds := DEFAULT_RECHARGE_SECONDS
var star_times: Array[float] = DEFAULT_STAR_TIMES.duplicate()
var mask_uses_allowed := DEFAULT_MASK_USES_ALLOWED


## Reads the "config" part of a level file; anything it leaves out keeps its default.
static func from_dictionary(data: Dictionary) -> LevelSettings:
	var settings := LevelSettings.new()
	settings.mask_seconds = data.get(_MASK_SECONDS_KEY, DEFAULT_MASK_SECONDS)
	settings.recharge_seconds = data.get(_RECHARGE_SECONDS_KEY, DEFAULT_RECHARGE_SECONDS)
	settings.star_times.assign(data.get(_STAR_TIMES_KEY, DEFAULT_STAR_TIMES))
	settings.mask_uses_allowed = int(data.get(_MASK_USES_ALLOWED_KEY, DEFAULT_MASK_USES_ALLOWED))
	return settings


func to_dictionary() -> Dictionary:
	return {
		_MASK_SECONDS_KEY: mask_seconds,
		_RECHARGE_SECONDS_KEY: recharge_seconds,
		_STAR_TIMES_KEY: star_times,
		_MASK_USES_ALLOWED_KEY: mask_uses_allowed,
	}
