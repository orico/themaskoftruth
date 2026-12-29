class_name Level
extends RefCounted
## One level: its grid of squares, where the player starts and where the exit is.

## Stands for "no square", for example the exit of a level that has none.
const NO_CELL := Vector2i(-1, -1)

const _NAME_KEY := "name"
const _GRID_KEY := "grid"
const _SETTINGS_KEY := "config"
const _UNNAMED := "Unnamed Level"

var name := _UNNAMED
var settings := LevelSettings.new()
## How many squares wide and tall the level is.
var size := Vector2i.ZERO
var start := Vector2i.ZERO
var exit := NO_CELL

## One row of square kinds per line of the board, top to bottom.
var _rows: Array[PackedInt32Array] = []


## Builds a level from the contents of a level file, or returns null when the
## contents have no grid.
static func from_dictionary(data: Dictionary) -> Level:
	if not data.get(_GRID_KEY) is Array:
		return null
	var level := Level.new()
	level.name = data.get(_NAME_KEY, _UNNAMED)
	level.settings = LevelSettings.from_dictionary(data.get(_SETTINGS_KEY, {}))
	for row_texts: Array in data[_GRID_KEY]:
		var row := PackedInt32Array()
		for text: String in row_texts:
			row.append(Tile.from_text(text))
		level._rows.append(row)
	level._measure()
	level._find_start_and_exit()
	return level


func to_dictionary() -> Dictionary:
	var grid := []
	for row in _rows:
		var row_texts := []
		for kind in row:
			row_texts.append(Tile.to_text(kind))
		grid.append(row_texts)
	return {_NAME_KEY: name, _GRID_KEY: grid, _SETTINGS_KEY: settings.to_dictionary()}


func has(cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < _rows.size() and cell.x >= 0 and cell.x < _rows[cell.y].size()


## The kind of a square. Anything off the board counts as empty.
func kind_at(cell: Vector2i) -> Tile.Kind:
	if not has(cell):
		return Tile.Kind.EMPTY
	return _rows[cell.y][cell.x] as Tile.Kind


## Changes one square. A level has one start and one exit, so placing a new
## one turns the old one into ordinary floor.
func set_kind(cell: Vector2i, kind: Tile.Kind) -> void:
	if not has(cell):
		return
	if kind == Tile.Kind.START and kind_at(start) == Tile.Kind.START:
		_rows[start.y][start.x] = Tile.Kind.REAL
	if kind == Tile.Kind.EXIT and has(exit):
		_rows[exit.y][exit.x] = Tile.Kind.REAL
	_rows[cell.y][cell.x] = kind
	_find_start_and_exit()


func is_walkable(cell: Vector2i) -> bool:
	return Tile.is_walkable(kind_at(cell))


func is_deadly(cell: Vector2i) -> bool:
	return Tile.is_deadly(kind_at(cell))


func _measure() -> void:
	var width := 0
	for row in _rows:
		width = maxi(width, row.size())
	size = Vector2i(width, _rows.size())


## When a file marks several squares as the start or the exit, the last one
## in reading order is the one that counts.
func _find_start_and_exit() -> void:
	start = Vector2i.ZERO
	exit = NO_CELL
	for y in _rows.size():
		for x in _rows[y].size():
			match _rows[y][x]:
				Tile.Kind.START:
					start = Vector2i(x, y)
				Tile.Kind.EXIT:
					exit = Vector2i(x, y)
