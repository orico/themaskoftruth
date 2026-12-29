class_name ClipSpec
extends RefCounted
## Describes one animation: which sheet of frames it is cut from, which of
## the frames it shows and how fast.

## The picture holding the frames, laid out as a grid.
var sheet: StringName
var columns: int
var rows: int
## The frames to show, in order, counted along the sheet's rows from zero.
var frames: PackedInt32Array
var seconds_per_frame: float
## Whether the animation starts over at its end or stops there.
var loops: bool


func _init(
	sheet_picture: StringName,
	sheet_columns: int,
	sheet_rows: int,
	shown_frames: PackedInt32Array,
	frame_seconds: float,
	repeats: bool
) -> void:
	sheet = sheet_picture
	columns = sheet_columns
	rows = sheet_rows
	frames = shown_frames
	seconds_per_frame = frame_seconds
	loops = repeats
