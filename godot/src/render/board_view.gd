class_name BoardView
extends Node2D
## Draws the squares of a level.

const _COLOURS := {
	Tile.Kind.EMPTY: Color8(50, 50, 70),
	Tile.Kind.REAL: Color8(100, 150, 100),
	Tile.Kind.FAKE: Color8(150, 100, 100),
	Tile.Kind.START: Color8(100, 100, 200),
	Tile.Kind.EXIT: Color8(200, 200, 100),
}
const _PICTURES := {
	Tile.Kind.REAL: Pictures.TILE_REAL,
	Tile.Kind.FAKE: Pictures.TILE_FAKE,
	Tile.Kind.START: Pictures.TILE_START,
	Tile.Kind.EXIT: Pictures.TILE_EXIT,
}
const _LINE_COLOUR := Color8(60, 60, 80)

var level: Level:
	set(value):
		level = value
		queue_redraw()

## Whether fake squares show as what they are, as they do through the mask.
var is_revealed := false:
	set(value):
		if is_revealed != value:
			is_revealed = value
			queue_redraw()

## One square that shows as what it is even without the mask: the one the
## player fell through.
var exposed_cell := Level.NO_CELL:
	set(value):
		if exposed_cell != value:
			exposed_cell = value
			queue_redraw()


## The colour a kind of square has under its picture.
static func colour_of(kind: Tile.Kind) -> Color:
	return _COLOURS[kind]


## Draws the level again after its squares were changed.
func refresh() -> void:
	queue_redraw()


func _draw() -> void:
	if level == null:
		return
	for y in level.size.y:
		for x in level.size.x:
			_draw_square(Vector2i(x, y))


func _draw_square(cell: Vector2i) -> void:
	var kind := Tile.seen_as(level.kind_at(cell), is_revealed or cell == exposed_cell)
	var rect := Board.rect_of(cell)
	draw_rect(rect, _COLOURS[kind])
	if _PICTURES.has(kind):
		draw_texture_rect(Pictures.texture(_PICTURES[kind]), rect, false)
	draw_rect(rect, _LINE_COLOUR, false, 1.0)
