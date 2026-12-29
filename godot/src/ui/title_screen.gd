class_name TitleScreen
extends Control
## The first screen: the game's title and an invitation to start.

## How far above the bottom of the stage the invitation sits, on the green
## button painted into the title picture.
const _INVITATION_FROM_BOTTOM := 275.0
const _INVITATION_HEIGHT := 40.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiStyle.centred_picture(Pictures.MAIN_MENU))
	var invitation := RainbowLabel.new("Push Any Key")
	invitation.position = Vector2(0, Layout.STAGE_SIZE.y - _INVITATION_FROM_BOTTOM)
	invitation.size = Vector2(Layout.STAGE_SIZE.x, _INVITATION_HEIGHT)
	add_child(invitation)
