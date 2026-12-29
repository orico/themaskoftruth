class_name Layout
extends RefCounted
## The fixed 1200 by 850 area the game is laid out in, and how things fit into it.

const STAGE_SIZE := Vector2(1200, 850)
const STAGE := Rect2(Vector2.ZERO, STAGE_SIZE)
## The strip to the right of the board, which holds the readouts.
const SIDE_COLUMN := Rect2(880, 0, 320, 850)


## The largest rectangle of the same shape as `size` that fits inside `box`,
## in whole pixels and placed in the middle of it.
static func fit_inside(size: Vector2, box: Rect2) -> Rect2:
	var scale := minf(box.size.x / size.x, box.size.y / size.y)
	var fitted := (size * scale).floor()
	return Rect2((box.position + (box.size - fitted) / 2.0).floor(), fitted)
