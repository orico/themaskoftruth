class_name MaskOverlay
extends Node2D
## What the mask puts over the screen while it is on: everything darkens, and
## a large picture of the mask fades away over the first half of its time.

const _DARKENING := Color(0, 0, 0, 0.5)
## How far past the edges of the stage the darkening reaches, so that it also
## covers the margins of a screen wider than the stage.
const _BEYOND_THE_STAGE := 2000.0

var mask: Mask


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if mask == null or not mask.is_on:
		return
	draw_rect(Layout.STAGE.grow(_BEYOND_THE_STAGE), _DARKENING)
	var fade_seconds := mask.seconds_on / 2.0
	var fade_left := mask.seconds_left - fade_seconds
	if fade_left <= 0.0:
		return
	var picture := Pictures.texture(Pictures.MASK)
	var rect := Layout.fit_inside(picture.get_size(), Layout.STAGE)
	draw_texture_rect(picture, rect, false, Color(1, 1, 1, fade_left / fade_seconds))
