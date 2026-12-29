class_name Player
extends RefCounted
## The player: walks the board square by square and carries the mask.

const SPEED := 400.0
## How long after stopping the player still counts as on the move, so that a
## pause between two steps does not start the stopping animation.
const _STILL_MOVING_SECONDS := 0.15
## How far above the middle of the square the player is drawn while falling.
const _FALL_LIFT := 12.0

var walker: GridWalker
var mask: Mask
var animator := PlayerAnimator.new()
var faces_right := true

var _holds_direction := false
var _seconds_standing := 0.0


func _init(start: Vector2i, settings: LevelSettings) -> void:
	walker = GridWalker.new(start, SPEED)
	mask = Mask.new(settings.mask_seconds, settings.recharge_seconds)
	mask.switched_on.connect(animator.mask_switched_on)
	mask.switched_off.connect(animator.mask_switched_off)


func update(delta: float) -> void:
	animator.update_mask_handling(mask.is_on)
	walker.update(delta)
	_seconds_standing = 0.0 if walker.is_moving else _seconds_standing + delta
	animator.update_moving(
		walker.is_moving or _holds_direction or _seconds_standing < _STILL_MOVING_SECONDS
	)
	animator.advance(delta)
	mask.update(delta)


## Takes the direction the player holds, as one step on the grid or zero for
## none, and starts a step that way when the square there can be walked on.
func steer(direction: Vector2i, level: Level) -> void:
	if animator.is_handling_mask():
		_holds_direction = false
		return
	_holds_direction = direction != Vector2i.ZERO
	if not _holds_direction:
		return
	_face(direction)
	var target := walker.cell + direction
	if walker.is_ready_for_step and level.is_walkable(target):
		walker.step_to(target)


## Puts the player on a square at once, without walking there.
func jump_to(cell: Vector2i) -> void:
	walker.place_at(cell)


func fall_into(cell: Vector2i) -> void:
	walker.place_at(cell)
	walker.position.y -= _FALL_LIFT
	animator.start_falling()


func _face(direction: Vector2i) -> void:
	if direction.x != 0:
		faces_right = direction.x > 0
		animator.heading = PlayerAnimator.Heading.SIDEWAYS
	elif direction.y < 0:
		animator.heading = PlayerAnimator.Heading.UP
	else:
		animator.heading = PlayerAnimator.Heading.DOWN
