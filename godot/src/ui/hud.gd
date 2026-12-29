class_name Hud
extends Control
## The readouts beside the board: the time, the state of the mask and how
## often it was used, and a line saying which keys do what.

const _READOUT_SIZE := Vector2(200, 30)
const _READOUT_X := 990.0
const _TIME_Y := 10.0
const _MASK_Y := 40.0
const _MASK_USES_Y := 70.0
const _KEYS_RECT := Rect2(10, 790, 1180, 50)
const _KEYS := "Arrows: Move | M: Mask | R: Restart | E: Level Editor | B: Pause Music | U: Mute Music"
## The picture of the mask shown beside its readout while the mask is ready.
const _ICON_BOX := Rect2(970, 23, 64, 64)

## Whether the line about the keys shows. It is left out on a touch screen.
var shows_keys := true:
	set(value):
		shows_keys = value
		_keys.visible = value

var _time := UiStyle.small_label("", Rect2(Vector2(_READOUT_X, _TIME_Y), _READOUT_SIZE))
var _mask := UiStyle.small_label("", Rect2(Vector2(_READOUT_X, _MASK_Y), _READOUT_SIZE))
var _mask_uses := UiStyle.small_label("", Rect2(Vector2(_READOUT_X, _MASK_USES_Y), _READOUT_SIZE))
var _keys := UiStyle.small_label(_KEYS, _KEYS_RECT)
var _icon := TextureRect.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.texture = Pictures.texture(Pictures.MASK)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_rect := Layout.fit_inside(_icon.texture.get_size(), _ICON_BOX)
	_icon.position = icon_rect.position
	_icon.size = icon_rect.size
	for part: Control in [_icon, _time, _mask, _mask_uses, _keys]:
		add_child(part)


## Shows where an attempt stands.
func refresh(session: PlaySession) -> void:
	_time.text = "Time: %s" % session.score.time_text()
	_mask.text = mask_text(session.player.mask)
	_mask_uses.text = "Mask Uses: %d" % session.score.mask_uses
	_icon.visible = session.player.mask.is_ready


static func mask_text(mask: Mask) -> String:
	if mask.is_on:
		return "Mask: Active (%.1fs)" % mask.seconds_left
	if not mask.is_ready:
		return "Mask: Recharging (%.1fs)" % mask.recharge_left
	return "Mask: Ready"
