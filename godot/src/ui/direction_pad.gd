class_name DirectionPad
extends Control
## Four arrow buttons for one thumb. The thumb may slide from one arrow to
## another without lifting. Each arrow holds the same action its arrow key does.

const SIZE := Vector2(300, 300)

const _FILL := Color(1, 1, 1, 0.15)
const _FILL_PRESSED := Color(1, 1, 1, 0.5)
const _ARROW := Color(1, 1, 1, 0.9)
## How far from the pad's middle the thumb must be before it counts, as a
## share of half the pad's width.
const _DEAD_ZONE := 0.2
const _NO_FINGER := -1
## Each arrow's action and which third of the pad it is in, column then row.
const _ARROWS := {
	InputActions.MOVE_UP: Vector2i(1, 0),
	InputActions.MOVE_LEFT: Vector2i(0, 1),
	InputActions.MOVE_RIGHT: Vector2i(2, 1),
	InputActions.MOVE_DOWN: Vector2i(1, 2),
}
const _THIRDS := 3.0
## The arrow shape, pointing up, in a square from -1 to 1.
const _ARROW_SHAPE: PackedVector2Array = [Vector2(0, -0.45), Vector2(0.45, 0.35), Vector2(-0.45, 0.35)]

var _finger := _NO_FINGER
## The action being held, or empty for none.
var _held := &""


func _init() -> void:
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _finger == _NO_FINGER and get_global_rect().has_point(event.position):
			_finger = event.index
			_hold(action_towards(event.position - get_global_rect().get_center()))
		elif not event.pressed and event.index == _finger:
			_finger = _NO_FINGER
			_hold(&"")
	elif event is InputEventScreenDrag and event.index == _finger:
		_hold(action_towards(event.position - get_global_rect().get_center()))


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_finger = _NO_FINGER
		_hold(&"")


func _draw() -> void:
	var third := size / _THIRDS
	for action: StringName in _ARROWS:
		var place: Vector2i = _ARROWS[action]
		var rect := Rect2(Vector2(place) * third, third)
		draw_style_box(TouchKey.box(_FILL_PRESSED if action == _held else _FILL), rect)
		var turn := Vector2(place - Vector2i.ONE).angle() + PI / 2.0
		draw_colored_polygon(
			Transform2D(turn, third / 2.0, 0.0, rect.get_center()) * _ARROW_SHAPE, _ARROW
		)


## The direction action for a thumb this far from the pad's middle: the way
## it leans most, or none when it is near the middle.
func action_towards(from_middle: Vector2) -> StringName:
	if from_middle.length() < _DEAD_ZONE * size.x / 2.0:
		return &""
	if absf(from_middle.x) > absf(from_middle.y):
		return InputActions.MOVE_LEFT if from_middle.x < 0.0 else InputActions.MOVE_RIGHT
	return InputActions.MOVE_UP if from_middle.y < 0.0 else InputActions.MOVE_DOWN


func _hold(action: StringName) -> void:
	if action == _held:
		return
	if _held != &"":
		Input.action_release(_held)
	if action != &"":
		Input.action_press(action)
	_held = action
	queue_redraw()
