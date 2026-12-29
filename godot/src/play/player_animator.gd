class_name PlayerAnimator
extends RefCounted
## Chooses which of the player's animations is playing, from what the player
## is doing: standing, setting off, running, stopping, handling the mask or falling.

enum State {
	IDLE,
	TRANSITIONING_TO_RUN,
	RUNNING,
	TRANSITIONING_TO_IDLE,
	MASK_ACTIVATING,
	MASK_ACTIVE,
	MASK_DEACTIVATING,
	DEATH,
}

## The way the player last headed. Sideways running has its own setting-off
## and stopping animation; walking up and down does not.
enum Heading { NONE, SIDEWAYS, UP, DOWN }

var state := State.IDLE
var heading := Heading.NONE
var playback := ClipPlayback.new(PlayerClips.idle)


## True while the player puts the mask on, holds it or takes it off; the
## player stands still for all three.
func is_handling_mask() -> bool:
	return state in [State.MASK_ACTIVATING, State.MASK_ACTIVE, State.MASK_DEACTIVATING]


## The mask animation only plays when the mask goes on while standing.
func mask_switched_on() -> void:
	if state == State.IDLE:
		_enter(State.MASK_ACTIVATING, PlayerClips.mask)


func mask_switched_off() -> void:
	if state == State.MASK_ACTIVE:
		_enter(State.MASK_DEACTIVATING, PlayerClips.mask, true)


func start_falling() -> void:
	_enter(State.DEATH, PlayerClips.fall)


func has_finished_falling() -> bool:
	return state == State.DEATH and playback.is_finished


## Moves the mask animation along: on, held while the mask is on, then off.
func update_mask_handling(mask_is_on: bool) -> void:
	match state:
		State.MASK_ACTIVATING:
			if playback.is_finished:
				state = State.MASK_ACTIVE
		State.MASK_ACTIVE:
			if not mask_is_on:
				mask_switched_off()
		State.MASK_DEACTIVATING:
			if playback.is_finished:
				_enter(State.IDLE, PlayerClips.idle)


## Moves between standing and running. `on_the_move` is true while the player
## moves, has only just stopped, or holds a direction.
func update_moving(on_the_move: bool) -> void:
	match state:
		State.IDLE:
			if on_the_move:
				_set_off()
		State.TRANSITIONING_TO_RUN:
			if playback.is_finished:
				_enter(State.RUNNING, PlayerClips.run)
			elif not on_the_move:
				_enter(State.TRANSITIONING_TO_IDLE, PlayerClips.to_run, true)
		State.RUNNING:
			if on_the_move:
				_follow_heading()
			else:
				_stop()
		State.TRANSITIONING_TO_IDLE:
			if playback.is_finished:
				_stand()
			elif on_the_move:
				_enter(State.TRANSITIONING_TO_RUN, PlayerClips.to_run)


func advance(delta: float) -> void:
	playback.update(delta)


func _set_off() -> void:
	if _is_heading_up_or_down():
		_enter(State.RUNNING, _moving_clip())
	else:
		_enter(State.TRANSITIONING_TO_RUN, PlayerClips.to_run)


## Swaps the moving animation when the player turns between sideways, up and down.
func _follow_heading() -> void:
	if playback.spec != _moving_clip():
		playback = ClipPlayback.new(_moving_clip())


func _stop() -> void:
	if _is_heading_up_or_down():
		_stand()
	else:
		_enter(State.TRANSITIONING_TO_IDLE, PlayerClips.to_run, true)


func _stand() -> void:
	heading = Heading.NONE
	_enter(State.IDLE, PlayerClips.idle)


func _is_heading_up_or_down() -> bool:
	return heading == Heading.UP or heading == Heading.DOWN


func _moving_clip() -> ClipSpec:
	match heading:
		Heading.UP:
			return PlayerClips.walk_up
		Heading.DOWN:
			return PlayerClips.walk_down
	return PlayerClips.run


func _enter(new_state: State, clip: ClipSpec, reversed := false) -> void:
	state = new_state
	playback = ClipPlayback.new(clip, reversed)
