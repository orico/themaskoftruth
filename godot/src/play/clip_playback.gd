class_name ClipPlayback
extends RefCounted
## Plays one animation: keeps track of which of its frames is showing.
##
## It moves on by at most one frame per update, the way the Python version of
## the game does, so that both show the same frame at the same moment.

var spec: ClipSpec
## Which of the animation's frames is showing, counted from zero.
var position := 0
var is_playing := true
## Set once an animation that does not loop has reached its end.
var is_finished := false

var _is_reversed: bool
var _seconds_on_frame := 0.0


## Starts the animation from its first frame, or from its last when played backwards.
func _init(clip: ClipSpec, reversed := false) -> void:
	spec = clip
	_is_reversed = reversed
	position = _last() if reversed else 0


func update(delta: float) -> void:
	if not is_playing:
		return
	_seconds_on_frame += delta
	if _seconds_on_frame < spec.seconds_per_frame:
		return
	_seconds_on_frame = 0.0
	var next := position + (-1 if _is_reversed else 1)
	if next >= 0 and next <= _last():
		position = next
	elif spec.loops:
		position = _last() if _is_reversed else 0
	else:
		is_playing = false
		is_finished = true


## The frame of the sheet that is showing.
func sheet_frame() -> int:
	return spec.frames[position]


func _last() -> int:
	return spec.frames.size() - 1
