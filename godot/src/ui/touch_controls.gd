class_name TouchControls
extends Control
## The buttons shown on a touch screen while a level is played: arrows to
## move, a large mask button, and small buttons for the other keys.

## Where things go inside the strip to the right of the board, in stage pixels.
const _SMALL_KEYS_TOP := 118.0
const _SMALL_KEY_SIZE := Vector2(96, 40)
const _SMALL_KEY_GAP := 6.0
const _SMALL_KEYS_PER_ROW := 3
const _PAD_TOP_IN_STRIP := 215.0
const _MASK_RECT_WITH_PAD := Rect2(900, 540, 280, 160)
## The mask button is larger when the arrows are not in the strip with it.
const _MASK_RECT_ALONE := Rect2(900, 300, 280, 280)
const _STRIP_MARGIN := 10.0
const _SMALL_FONT_SIZE := 17
const _MASK_FONT_SIZE := 40
## How far above the bottom of the screen the arrows sit when they are in
## the space to the left of the stage.
const _PAD_FROM_BOTTOM := 120.0
const _SMALL_KEYS := {
	"Restart": InputActions.RESTART,
	"Editor": InputActions.EDITOR,
	"Music": InputActions.PAUSE_MUSIC,
	"Mute": InputActions.MUTE_MUSIC,
	"Skip": InputActions.SKIP_LEVEL,
}

var _pad := DirectionPad.new()
var _mask_key := TouchKey.new("MASK", InputActions.MASK, _MASK_FONT_SIZE)
var _small_keys: Array[TouchKey] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_pad)
	add_child(_mask_key)
	for text: String in _SMALL_KEYS:
		var key := TouchKey.new(text, _SMALL_KEYS[text], _SMALL_FONT_SIZE)
		_small_keys.append(key)
		add_child(key)


## Places the buttons for a stage at `stage` on a screen of `screen_size`.
## On a screen wide enough the arrows go left of the stage, for the left
## thumb, and the mask button stays on the right; otherwise both share the
## strip to the right of the board.
func lay_out(stage: Rect2, screen_size: Vector2) -> void:
	var strip_left := stage.position.x + Layout.SIDE_COLUMN.position.x + _STRIP_MARGIN
	for index in _small_keys.size():
		@warning_ignore("integer_division")
		var place := Vector2(index % _SMALL_KEYS_PER_ROW, index / _SMALL_KEYS_PER_ROW)
		_small_keys[index].size = _SMALL_KEY_SIZE
		_small_keys[index].position = (
			Vector2(strip_left, stage.position.y + _SMALL_KEYS_TOP)
			+ place * (_SMALL_KEY_SIZE + Vector2(_SMALL_KEY_GAP, _SMALL_KEY_GAP))
		)
	var pad_fits_left := stage.position.x >= DirectionPad.SIZE.x
	if pad_fits_left:
		_pad.position = Vector2(
			(stage.position.x - DirectionPad.SIZE.x) / 2.0,
			screen_size.y - _PAD_FROM_BOTTOM - DirectionPad.SIZE.y
		)
	else:
		_pad.position = stage.position + Vector2(Layout.SIDE_COLUMN.position.x + _STRIP_MARGIN, _PAD_TOP_IN_STRIP)
	var mask_rect := _MASK_RECT_ALONE if pad_fits_left else _MASK_RECT_WITH_PAD
	_mask_key.position = stage.position + mask_rect.position
	_mask_key.size = mask_rect.size
