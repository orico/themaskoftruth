class_name LevelClearScreen
extends Control
## Shown after reaching the exit: the time, the mask uses, the rating and the
## stars, and what to do next.

signal try_again_chosen
signal continue_chosen
signal editor_chosen

const _RESULTS_TOP := 385.0
## Space between the lines of the results, on top of the height of the text.
const _LINE_GAP := 0
const _STAR_GAP := 10
const _STAR_SIZE := 40.0
const _INVITATION_RECT := Rect2(0, 617, 1200, 40)
const _BUTTON_Y := 650.0
const _BUTTON_SIZE := Vector2(180, 40)
## The middles of the three buttons, left to right.
const _BUTTON_MIDDLES: Array[float] = [330.0, 600.0, 870.0]


func _init(score: Score) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiStyle.centred_picture(Pictures.LEVEL_CLEAR))
	add_child(_results(score))
	var invitation := RainbowLabel.new("Push The Any Key")
	invitation.position = _INVITATION_RECT.position
	invitation.size = _INVITATION_RECT.size
	add_child(invitation)
	var choices: Array[Signal] = [try_again_chosen, continue_chosen, editor_chosen]
	var texts: Array[String] = ["Try Again", "Continue", "Level Editor"]
	for index in choices.size():
		var corner := Vector2(_BUTTON_MIDDLES[index] - _BUTTON_SIZE.x / 2.0, _BUTTON_Y)
		var button := UiStyle.text_button(texts[index], Rect2(corner, _BUTTON_SIZE))
		button.pressed.connect(choices[index].emit)
		add_child(button)


func _results(score: Score) -> Control:
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", _LINE_GAP)
	lines.add_child(UiStyle.big_label("Time: %s" % score.time_text()))
	lines.add_child(UiStyle.big_label("Mask Uses: %d" % score.mask_uses))
	lines.add_child(UiStyle.big_label("Rating: %s" % score.rating()))
	if score.stars > 0:
		lines.add_child(_star_line(score.stars))
	lines.position = Vector2(0, _RESULTS_TOP)
	lines.size.x = Layout.STAGE_SIZE.x
	return lines


func _star_line(stars: int) -> Control:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", _STAR_GAP)
	line.add_child(UiStyle.big_label("Stars:"))
	for star in stars:
		line.add_child(_star())
	return line


## The star picture has a black background, so it is added to what is under
## it as light: black adds nothing and leaves the star.
func _star() -> TextureRect:
	var star := TextureRect.new()
	star.texture = Pictures.texture(Pictures.STAR)
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.custom_minimum_size = Vector2(_STAR_SIZE, _STAR_SIZE)
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var as_light := CanvasItemMaterial.new()
	as_light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	star.material = as_light
	return star
