class_name GameOverScreen
extends Control
## Shown after a fall: try the level again, or start over from the first level.

signal try_again_chosen
signal start_over_chosen

## Where the two buttons painted into the game-over picture are on the stage.
const _TRY_AGAIN_RECT := Rect2(383, 545, 130, 40)
const _START_OVER_RECT := Rect2(678, 545, 150, 40)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiStyle.centred_picture(Pictures.GAME_OVER))
	_add_button("Try Again", _TRY_AGAIN_RECT, try_again_chosen)
	_add_button("Restart", _START_OVER_RECT, start_over_chosen)


func _add_button(text: String, rect: Rect2, chosen: Signal) -> void:
	var button := UiStyle.text_button(text, rect)
	button.pressed.connect(chosen.emit)
	add_child(button)
