class_name PlayerClips
extends RefCounted
## The player's animations.

const _SHEET_SIDE := 6
const _TRANSITION_SHEET_SIDE := 4
## The walking sheets are shown one frame in six, so one step of the cycle
## lasts about as long as crossing one square.
const _WALK_FRAME_STEP := 6
const _MASK_SECONDS := 0.5

static var idle := _whole_sheet(Pictures.PLAYER_IDLE, _SHEET_SIDE, 0.08, true)
## Played forwards from standing to running, and backwards from running to standing.
static var to_run := _whole_sheet(Pictures.PLAYER_TRANSITION, _TRANSITION_SHEET_SIDE, 0.015625, false)
static var run := _whole_sheet(Pictures.PLAYER_RUNNING, _SHEET_SIDE, 0.04, true)
static var walk_down := _walk(Pictures.PLAYER_WALK_FORWARD)
static var walk_up := _walk(Pictures.PLAYER_WALK_BACKWARD)
## Played forwards to put the mask on, and backwards to take it off.
static var mask := _whole_sheet(
	Pictures.PLAYER_MASK, _SHEET_SIDE, _MASK_SECONDS / (_SHEET_SIDE * _SHEET_SIDE), false
)
static var fall := _whole_sheet(Pictures.PLAYER_DEATH, _SHEET_SIDE, 0.08, false)


static func _whole_sheet(sheet: StringName, side: int, seconds_per_frame: float, loops: bool) -> ClipSpec:
	return ClipSpec.new(sheet, side, side, PackedInt32Array(range(side * side)), seconds_per_frame, loops)


static func _walk(sheet: StringName) -> ClipSpec:
	var frames := PackedInt32Array(range(0, _SHEET_SIDE * _SHEET_SIDE, _WALK_FRAME_STEP))
	return ClipSpec.new(sheet, _SHEET_SIDE, _SHEET_SIDE, frames, 0.033, true)
