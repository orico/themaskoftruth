class_name PlaySession
extends RefCounted
## One attempt at one level, from the first step until the player reaches
## the exit or falls.

## The player stepped on a square that does not hold. `through_fake_floor` is
## true when it was a fake square and false when there was no floor at all.
signal fell(through_fake_floor: bool)
signal won
## The fall is over.
signal lost

enum Stage { PLAYING, FALLING, WON, LOST }

var level: Level
var player: Player
var score: Score
var stage := Stage.PLAYING
## The square the player fell through, once that has happened.
var fall_cell := Level.NO_CELL


func _init(played_level: Level) -> void:
	level = played_level
	player = Player.new(level.start, level.settings)
	score = Score.new(level.settings)
	player.mask.switched_on.connect(score.count_mask_use)


## Moves the attempt on by one step of time. `steering` is the direction the
## player holds, as one step on the grid, or zero for none.
func update(delta: float, steering: Vector2i) -> void:
	match stage:
		Stage.PLAYING:
			_play(delta, steering)
		Stage.FALLING:
			player.update(delta)
			if player.animator.has_finished_falling():
				stage = Stage.LOST
				lost.emit()


func toggle_mask() -> void:
	if stage == Stage.PLAYING:
		player.mask.toggle()


## A shortcut for testing: puts the player on the exit.
func jump_to_exit() -> void:
	if stage == Stage.PLAYING and level.has(level.exit):
		player.jump_to(level.exit)


func _play(delta: float, steering: Vector2i) -> void:
	player.update(delta)
	player.steer(steering, level)
	score.update(delta)
	var cell := player.walker.cell
	if cell == level.exit:
		score.complete()
		stage = Stage.WON
		won.emit()
	elif level.is_deadly(cell):
		fall_cell = cell
		stage = Stage.FALLING
		player.fall_into(cell)
		fell.emit(level.kind_at(cell) == Tile.Kind.FAKE)
