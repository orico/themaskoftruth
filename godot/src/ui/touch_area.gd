class_name TouchArea
extends Control
## A part of a touch screen that follows one finger from the moment it lands
## on it until it lifts. Buttons build on it by saying what a touch does.

const _NO_FINGER := -1

var _finger := _NO_FINGER
## The frame in which this area last came into view. A touch in that same
## frame is the one that brought it up, for example the tap that started the
## level, and is not meant for it.
var _frame_shown := -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_touched() -> bool:
	return _finger != _NO_FINGER


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _can_take(event.position):
			_finger = event.index
			_touched(event.position)
		elif not event.pressed and event.index == _finger:
			_let_go()
	elif event is InputEventScreenDrag and event.index == _finger:
		_dragged(event.position)


func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED:
		return
	if is_visible_in_tree():
		_frame_shown = Engine.get_process_frames()
	elif is_touched():
		_let_go()


func _can_take(touch: Vector2) -> bool:
	return (
		not is_touched()
		and Engine.get_process_frames() != _frame_shown
		and get_global_rect().has_point(touch)
	)


func _let_go() -> void:
	_finger = _NO_FINGER
	_lifted()


## A finger landed on the area, at this place on the screen.
func _touched(_touch: Vector2) -> void:
	pass


## The finger moved, to this place on the screen.
func _dragged(_touch: Vector2) -> void:
	pass


## The finger lifted, or the area went out of view under it.
func _lifted() -> void:
	pass
