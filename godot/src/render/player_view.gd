class_name PlayerView
extends Node2D
## Draws the player: the showing frame of the playing animation, where the player is.

## The player is drawn as large as fits in a box of this many pixels a side.
const _SIZE := 77.0

var player: Player


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if player == null:
		return
	var playback := player.animator.playback
	var clip := playback.spec
	var sheet := Pictures.texture(clip.sheet)
	var frame_size := Vector2(Vector2i(sheet.get_size()) / Vector2i(clip.columns, clip.rows))
	var frame := playback.sheet_frame()
	@warning_ignore("integer_division")
	var frame_place := Vector2i(frame % clip.columns, frame / clip.columns)
	var source := Rect2(Vector2(frame_place) * frame_size, frame_size)
	var box := Rect2(player.walker.position - Vector2(_SIZE, _SIZE) / 2.0, Vector2(_SIZE, _SIZE))
	draw_texture_rect_region(sheet, _facing(Layout.fit_inside(frame_size, box)), source)


## Godot mirrors a picture drawn into a rectangle of negative width.
func _facing(rect: Rect2) -> Rect2:
	if player.faces_right:
		return rect
	return Rect2(rect.position, Vector2(-rect.size.x, rect.size.y))
