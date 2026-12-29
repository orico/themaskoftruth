class_name TouchKey
extends Control
## A button on a touch screen that stands in for one key: touching it presses
## the key's action once.

const _FILL := Color(1, 1, 1, 0.15)
const _FILL_PRESSED := Color(1, 1, 1, 0.5)
const _EDGE := Color(1, 1, 1, 0.6)
const _TEXT := Color(1, 1, 1, 0.9)
const _CORNER := 12
const _NO_FINGER := -1

var _action: StringName
var _label: Label
var _finger := _NO_FINGER


func _init(text: String, action: StringName, font_size: int) -> void:
	_action = action
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = UiStyle.small_label(text, Rect2())
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", _TEXT)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_label)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventScreenTouch:
		return
	if event.pressed and _finger == _NO_FINGER and get_global_rect().has_point(event.position):
		_finger = event.index
		InputActions.tap(_action)
		queue_redraw()
	elif not event.pressed and event.index == _finger:
		_finger = _NO_FINGER
		queue_redraw()


func _draw() -> void:
	draw_style_box(box(_FILL_PRESSED if _finger != _NO_FINGER else _FILL), Rect2(Vector2.ZERO, size))


## The rounded, outlined shape the touch buttons are drawn as.
static func box(fill: Color) -> StyleBoxFlat:
	var shape := StyleBoxFlat.new()
	shape.bg_color = fill
	shape.border_color = _EDGE
	shape.set_border_width_all(2)
	shape.set_corner_radius_all(_CORNER)
	return shape
