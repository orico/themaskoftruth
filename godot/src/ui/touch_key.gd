class_name TouchKey
extends TouchArea
## A button on a touch screen that stands in for one key: touching it presses
## the key's action once.

const _FILL := Color(1, 1, 1, 0.15)
const _FILL_PRESSED := Color(1, 1, 1, 0.5)
const _EDGE := Color(1, 1, 1, 0.6)
const _TEXT := Color(1, 1, 1, 0.9)
const _CORNER := 12

var _action: StringName
var _label: Label


func _init(text: String, action: StringName, font_size: int) -> void:
	super()
	_action = action
	_label = UiStyle.small_label(text, Rect2())
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", _TEXT)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_label)


func _touched(_touch: Vector2) -> void:
	InputActions.tap(_action)
	queue_redraw()


func _lifted() -> void:
	queue_redraw()


func _draw() -> void:
	draw_style_box(box(_FILL_PRESSED if is_touched() else _FILL), Rect2(Vector2.ZERO, size))


## The rounded, outlined shape the touch buttons are drawn as.
static func box(fill: Color) -> StyleBoxFlat:
	var shape := StyleBoxFlat.new()
	shape.bg_color = fill
	shape.border_color = _EDGE
	shape.set_border_width_all(2)
	shape.set_corner_radius_all(_CORNER)
	return shape
