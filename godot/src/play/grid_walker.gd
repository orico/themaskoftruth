class_name GridWalker
extends RefCounted
## Moves a point over the board one square at a time, at a steady speed.

## Closer than this, in pixels, the walker counts as arrived and snaps to the
## middle of the square.
const _ARRIVAL_DISTANCE := 5.0

## Where the walker is on the screen, in pixels.
var position: Vector2
## The square the walker is over. It changes half-way through a step.
var cell: Vector2i
var is_moving := false
## False from the start of a step until the walker arrives.
var is_ready_for_step := true

var _speed: float
var _goal := Level.NO_CELL


func _init(start: Vector2i, pixels_per_second: float) -> void:
	_speed = pixels_per_second
	place_at(start)


## Puts the walker in the middle of a square and cancels any step under way.
func place_at(target: Vector2i) -> void:
	cell = target
	position = Board.centre_of(target)
	is_moving = false
	_goal = Level.NO_CELL


func step_to(target: Vector2i) -> void:
	_goal = target
	is_moving = true
	is_ready_for_step = false


func update(delta: float) -> void:
	if _goal == Level.NO_CELL:
		if not is_moving:
			is_ready_for_step = true
		return
	var goal_point := Board.centre_of(_goal)
	if position.distance_to(goal_point) < _ARRIVAL_DISTANCE:
		place_at(_goal)
		is_ready_for_step = true
	else:
		position = position.move_toward(goal_point, _speed * delta)
		cell = Board.cell_at(position)
