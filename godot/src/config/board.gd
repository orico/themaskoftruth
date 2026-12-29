class_name Board
extends RefCounted
## Where the squares of the playing board are on the screen.

const SQUARE_SIZE := 80
const SQUARE := Vector2(SQUARE_SIZE, SQUARE_SIZE)


## The top-left corner of a square.
static func corner_of(cell: Vector2i) -> Vector2:
	return Vector2(cell * SQUARE_SIZE)


static func centre_of(cell: Vector2i) -> Vector2:
	return corner_of(cell) + SQUARE / 2.0


static func rect_of(cell: Vector2i) -> Rect2:
	return Rect2(corner_of(cell), SQUARE)


## The square a point on the screen is in.
static func cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point / SQUARE_SIZE).floor())
