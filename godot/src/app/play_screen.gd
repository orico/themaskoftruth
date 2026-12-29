class_name PlayScreen
extends Control
## Shows an attempt at a level while it is played: the board, the player,
## what the mask puts over them, and the readouts.

var hud := Hud.new()

var _session: PlaySession
var _board := BoardView.new()
var _player := PlayerView.new()
var _mask_overlay := MaskOverlay.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part: Node in [_board, _player, _mask_overlay, hud]:
		add_child(part)


func show_session(session: PlaySession) -> void:
	_session = session
	_board.level = session.level
	_player.player = session.player
	_mask_overlay.mask = session.player.mask
	_show_state()


## Moves the attempt on by one step of time, steered by the keys or buttons held.
func advance(delta: float) -> void:
	_session.update(delta, InputActions.steering())
	_show_state()


func _show_state() -> void:
	_board.is_revealed = _session.player.mask.is_on
	_board.exposed_cell = _session.fall_cell
	hud.refresh(_session)
